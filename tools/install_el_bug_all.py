"""Complete high-quality extractor, verifier, and installer for El Bug (c18, Kernel Panic 0x00).

Handles:
- Antialiased visor/neon-safe #FF00FF chroma key + 2px smooth contour despill across all 19 Base & 18 Domain 4x2 sheets (without jump_fwd, matching SpriteRig's adapted forward jump).
- Core-body height normalization (BASELINE = 488, matching idle_00 HEAD_TOP_Y and zero clipped limbs/sword/halo).
- Subtle cel-line crispness preservation (no jagged black silhouette edges).
- FFmpeg conversion of all 4 .mp4 cinematics -> 1280x720 .ogv (intro, domain, fatality, fatality_domain).
"""

from __future__ import annotations

import glob
import math
import os
import subprocess
from collections import deque

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

PROJECT_ROOT = r"c:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
RAW_SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\bug"
OUT_BASE = os.path.join(PROJECT_ROOT, "assets", "characters", "el_bug")
OUT_DOMAIN = os.path.join(PROJECT_ROOT, "assets", "characters", "el_bug_domain")
AUDIT_DIR = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\scratch"

CELL_H = 512
BASELINE = 488
TARGET_BASE_STAND_H = 432.0
# In Domain form, El Bug has a semicircular code halo above his head; 458px total (body ~428 + halo ~30)
# keeps halo+body fitting comfortably inside 512px and matches physical head/torso scale with Base.
TARGET_DOM_STAND_H = 458.0

# Tuple: (anim_name, glob_pattern, has_grid_lines, anchor_mode)
BASE_SHEETS: list[tuple[str, str, bool, str]] = [
    ("idle", "*_9aab2e29.jpg", False, "body_bot"),
    ("walk", "*_8c70e92b.jpg", False, "body_bot"),
    ("crouch", "*_a6841708.jpg", False, "body_bot"),
    ("jump", "*_489411a1.jpg", False, "full_bot"),
    ("jump_back", "*_c55478d7.jpg", False, "full_bot"),
    ("air", "*_f139b042.jpg", False, "full_bot"),
    ("l1", "*_3e90685e.jpg", False, "body_bot"),
    ("l2", "*_55d7ab0c.jpg", False, "body_bot"),
    ("l3", "*_965ddc6f.jpg", False, "body_bot"),
    ("heavy", "*_908795f7.jpg", False, "body_bot"),
    ("sweep", "*_6de9aff9.jpg", False, "body_bot"),
    ("block", "*_7fcd206b.jpg", False, "body_bot"),
    ("hitstun", "*_cc3decd2.jpg", False, "body_bot"),
    ("ko", "*_35bb2b46.jpg", False, "full_bot"),
    ("cast_code", "*_711d37a4.jpg", False, "body_bot"),
    ("cast_sudo", "*_61e7543b.jpg", False, "body_bot"),
    ("espresso", "*_4a72eadd.jpg", False, "body_bot"),
    ("coldbrew", "*_76a66e3b.jpg", False, "body_bot"),
    ("throw", "*_2a55a1cc.jpg", False, "body_bot"),
]

DOMAIN_SHEETS: list[tuple[str, str, bool, str]] = [
    ("idle", "*_ec689d8d.jpg", False, "body_bot"),
    ("walk", "*_0764ae93.jpg", False, "body_bot"),
    ("crouch", "*_29c36a38.jpg", False, "body_bot"),
    ("jump", "*_7c2e6f3c.jpg", False, "full_bot"),
    ("jump_back", "*_88db3912.jpg", False, "full_bot"),
    ("air", "*_a6960b86.jpg", False, "full_bot"),
    ("l1", "*_50bee110.jpg", True, "body_bot"),
    ("l2", "*_a2fead1e.jpg", False, "body_bot"),
    ("l3", "*_3f2b1805.jpg", False, "body_bot"),
    ("heavy", "*_ee5454c5.jpg", False, "body_bot"),
    ("sweep", "*_19fcc2a8.jpg", False, "body_bot"),
    ("block", "*_23724c16.jpg", False, "body_bot"),
    ("hitstun", "*_b9740ceb.jpg", False, "body_bot"),
    ("ko", "*_7be249db.jpg", False, "full_bot"),
    ("cast_code", "*_3a50f924.jpg", False, "body_bot"),
    ("cast_sudo", "*_e90f42d7.jpg", False, "body_bot"),
    ("espresso", "*_8ea23abd.jpg", False, "body_bot"),
    ("throw", "*_0f5b2b94.jpg", False, "body_bot"),
]

VIDEO_MAP = [
    ("*_3f2a3c99_1080p.mp4", os.path.join(PROJECT_ROOT, "assets", "intros", "el_bug", "intro.ogv")),
    ("*_af81269a_1080p.mp4", os.path.join(PROJECT_ROOT, "assets", "domains", "el_bug", "domain.ogv")),
    ("*_40660377_1080p.mp4", os.path.join(PROJECT_ROOT, "assets", "fatalities", "el_bug", "fatality.ogv")),
    ("*_220a6d5a_1080p.mp4", os.path.join(PROJECT_ROOT, "assets", "fatalities", "el_bug", "fatality_domain.ogv")),
]


def resolve_raw(pat: str) -> str:
    hits = sorted(glob.glob(os.path.join(RAW_SRC_DIR, pat)))
    if not hits:
        raise FileNotFoundError(f"No raw match for {pat} in {RAW_SRC_DIR}")
    return hits[0]


def chroma_key_bug_safe(rgb_arr: np.ndarray, grid_lines: bool = False) -> np.ndarray:
    """High-precision antialiased #FF00FF chroma key preserving dark outlines and neon/purple eyes."""
    h, w, _ = rgb_arr.shape
    r = rgb_arr[..., 0].astype(np.float32)
    g = rgb_arr[..., 1].astype(np.float32)
    b = rgb_arr[..., 2].astype(np.float32)

    rb_min = np.minimum(r, b)
    mag_excess = rb_min - g

    is_seed = (mag_excess > 72.0) & (r > 165.0) & (b > 160.0) & (g < 105.0)
    is_grow = (mag_excess > 36.0) & (r > 105.0) & (b > 100.0)

    if grid_lines:
        cw_nom = w / 4.0
        ch_nom = h / 2.0
        is_grid = np.zeros((h, w), dtype=bool)
        lum_all = (r + g + b) / 3.0
        dark_neutral = (lum_all < 130.0) & ((np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)) < 45.0)
        for col_k in (1, 2, 3):
            gx = int(round(col_k * cw_nom))
            is_grid[:, max(0, gx - 5) : min(w, gx + 6)] |= dark_neutral[:, max(0, gx - 5) : min(w, gx + 6)]
        gy = int(round(ch_nom))
        is_grid[max(0, gy - 5) : min(h, gy + 6), :] |= dark_neutral[max(0, gy - 5) : min(h, gy + 6), :]
        is_grow = is_grow | is_grid

    bg_mask = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()

    def try_seed(y: int, x: int) -> None:
        if not bg_mask[y, x] and is_seed[y, x]:
            bg_mask[y, x] = True
            q.append((y, x))

    for x in range(w):
        try_seed(0, x)
        try_seed(h - 1, x)
    for y in range(h):
        try_seed(y, 0)
        try_seed(y, w - 1)
    for c in range(4):
        cx = int((c + 0.5) * w / 4.0)
        for y in (4, h // 2 - 4, h // 2 + 4, h - 5):
            try_seed(y, cx)
    for r_i in range(2):
        cy = int((r_i + 0.5) * h / 2.0)
        for x in (4, int(w * 0.25), int(w * 0.5), int(w * 0.75), w - 5):
            try_seed(cy, x)

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg_mask[ny, nx] and is_grow[ny, nx]:
                bg_mask[ny, nx] = True
                q.append((ny, nx))

    # Clear enclosed magenta pockets (between legs, arms, coat hem, sword guard)
    pockets = (~bg_mask) & (mag_excess > 72.0) & (r > 175.0) & (b > 170.0) & (g < 95.0)
    lbl, n_enc = ndimage.label(pockets)
    if n_enc > 0:
        sizes = ndimage.sum(pockets, lbl, range(1, n_enc + 1))
        for cid in range(1, n_enc + 1):
            if float(sizes[cid - 1]) >= 12.0:
                bg_mask[lbl == cid] = True

    if grid_lines:
        cw_nom = w / 4.0
        ch_nom = h / 2.0
        border_strip = np.zeros((h, w), dtype=bool)
        for col_k in (1, 2, 3):
            gx = int(round(col_k * cw_nom))
            border_strip[:, max(0, gx - 5) : min(w, gx + 6)] = True
        gy = int(round(ch_nom))
        border_strip[max(0, gy - 5) : min(h, gy + 6), :] = True
        border_strip[:, :4] = True
        border_strip[:, -4:] = True
        border_strip[:4, :] = True
        border_strip[-4:, :] = True
        bg_mask |= border_strip

    # Smooth antialiased alpha on the 2px exterior frontier (even dark outlines!) so edges never look jagged
    edge1 = ndimage.binary_dilation(bg_mask, iterations=1) & (~bg_mask)
    edge2 = ndimage.binary_dilation(bg_mask, iterations=2) & (~bg_mask) & (~edge1)

    alpha = np.where(bg_mask, 0.0, 255.0)
    # Any 1px contour pixel with partial magenta blend gets smooth proportional alpha
    m1 = np.clip((mag_excess - 8.0) / 145.0, 0.0, 1.0)
    has_mag1 = edge1 & (mag_excess > 8.0)
    alpha = np.where(has_mag1, np.clip(255.0 * (1.0 - m1 * 0.85), 24.0, 240.0), alpha)
    # Dark outer edge anti-alias slight soften only where chroma touched it
    alpha = np.where(edge1 & (~has_mag1) & ((r + b) > g * 2.0 + 18.0), 215.0, alpha)

    m2 = np.clip((mag_excess - 16.0) / 170.0, 0.0, 1.0)
    has_mag2 = edge2 & (mag_excess > 16.0)
    alpha = np.where(has_mag2, np.minimum(alpha, np.clip(255.0 * (1.0 - m2 * 0.65), 80.0, 248.0)), alpha)

    # Neutralize residual magenta fringe on outer 3px contour
    edge3 = ndimage.binary_dilation(bg_mask, iterations=3) & (~bg_mask)
    despill = edge3 & (mag_excess > 6.0) & (r > g + 6.0) & (b > g + 6.0)
    clean_r = np.where(despill, np.minimum(r, g + 14.0), r)
    clean_b = np.where(despill & (b > r + 28.0), b, np.where(despill, np.minimum(b, g + 18.0), b))

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha, 0, 255).astype(np.uint8)
    return out


def core_body_mask(img: Image.Image) -> np.ndarray:
    """Match audit_character_scale.py core_body_mask logic so F0_TOP and HEAD_TOP_Y stay aligned."""
    rgba = np.asarray(img)
    alpha = rgba[..., 3] > 30
    r = rgba[..., 0].astype(np.int16)
    g = rgba[..., 1].astype(np.int16)
    b = rgba[..., 2].astype(np.int16)
    is_glow_vfx = (g > r + 28) & (b > r + 20) & ((g + b) > 250)
    mask = alpha & (~is_glow_vfx)
    lbl, n = ndimage.label(ndimage.binary_dilation(mask, iterations=2))
    if n > 0:
        sizes = ndimage.sum(mask, lbl, range(1, n + 1))
        max_s = max(sizes)
        keep = np.zeros_like(mask)
        for cid, s in enumerate(sizes, 1):
            if s >= max(80.0, max_s * 0.12):
                keep |= (lbl == cid) & mask
        mask = keep
    if not mask.any():
        mask = alpha
    return mask


def mask_bbox(mask: np.ndarray) -> tuple[int, int, int, int] | None:
    ys, xs = np.where(mask)
    if len(xs) == 0:
        return None
    return (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)


def extract_row_frames_smart(row_rgba: np.ndarray, n_cols: int = 4) -> list[Image.Image]:
    h, w, _ = row_rgba.shape
    cw = w / float(n_cols)
    alpha = row_rgba[..., 3] > 20

    splits = [0]
    for k in range(1, n_cols):
        nominal = int(round(k * cw))
        win = int(round(cw * 0.14))
        lo = max(splits[-1] + 20, nominal - win)
        hi = min(w - 20, nominal + win)
        col_ink = alpha[:, lo:hi].sum(axis=0)
        min_val = int(col_ink.min())
        best_idxs = np.where(col_ink == min_val)[0] + lo
        best_x = int(best_idxs[np.argmin(np.abs(best_idxs - nominal))])
        splits.append(best_x)
    splits.append(w)

    lbl, n_comp = ndimage.label(alpha)
    if n_comp == 0:
        return [Image.new("RGBA", (int(cw), h), (0, 0, 0, 0)) for _ in range(n_cols)]

    sizes = ndimage.sum(alpha, lbl, range(1, n_comp + 1))
    slices = ndimage.find_objects(lbl)
    cell_centers = [(splits[k] + splits[k + 1]) * 0.5 for k in range(n_cols)]
    main_cx = list(cell_centers)
    main_cid = [-1] * n_cols

    comp_info = []
    for cid in range(1, n_comp + 1):
        area = float(sizes[cid - 1])
        if area < 22:
            continue
        sl = slices[cid - 1]
        if sl is None:
            continue
        ys, xs = sl
        sub = lbl[ys, xs] == cid
        xs_idx = np.where(sub)[1] + xs.start
        cx = float(xs_idx.mean())
        comp_info.append((cid, area, ys, xs, cx))

    for k in range(n_cols):
        c_lo, c_hi = splits[k], splits[k + 1]
        best_c = None
        best_area = 0.0
        for cid, area, ys, xs, cx in comp_info:
            if c_lo - 28 <= cx <= c_hi + 28 and area > best_area:
                best_area = area
                best_c = (cid, cx)
        if best_c is not None:
            main_cid[k] = best_c[0]
            main_cx[k] = best_c[1]

    buckets: list[np.ndarray] = [np.zeros((h, w, 4), dtype=np.uint8) for _ in range(n_cols)]
    for cid, area, ys, xs, cx in comp_info:
        owner = -1
        for k in range(n_cols):
            if cid == main_cid[k]:
                owner = k
                break
        if owner == -1:
            dists = [abs(cx - main_cx[k]) for k in range(n_cols)]
            owner = int(np.argmin(dists))
            if dists[owner] > cw * 0.52 and area < 850.0:
                continue
        sub_mask = lbl[ys, xs] == cid
        buckets[owner][ys, xs] = np.where(sub_mask[..., None], row_rgba[ys, xs], buckets[owner][ys, xs])

    frames: list[Image.Image] = []
    for k in range(n_cols):
        f_arr = buckets[k]
        ys_nz, xs_nz = np.where(f_arr[..., 3] > 15)
        if len(xs_nz) == 0:
            frames.append(Image.new("RGBA", (int(cw), h), (0, 0, 0, 0)))
            continue
        x0 = max(0, int(xs_nz.min()) - 4)
        x1 = min(w, int(xs_nz.max()) + 5)
        y0 = max(0, int(ys_nz.min()) - 4)
        y1 = min(h, int(ys_nz.max()) + 5)
        frames.append(Image.fromarray(f_arr[y0:y1, x0:x1], mode="RGBA"))
    return frames


def extract_sheet_smart(raw_path: str, has_grid_lines: bool = False) -> list[Image.Image]:
    img = Image.open(raw_path).convert("RGB")
    arr = chroma_key_bug_safe(np.array(img), grid_lines=has_grid_lines)
    h, w, _ = arr.shape
    row_proj = (arr[..., 3] > 20).sum(axis=1)
    y_mid_nom = h // 2
    lo = max(40, y_mid_nom - int(h * 0.12))
    hi = min(h - 40, y_mid_nom + int(h * 0.12))
    min_r = int(row_proj[lo:hi].min())
    best_ys = np.where(row_proj[lo:hi] == min_r)[0] + lo
    split_y = int(best_ys[np.argmin(np.abs(best_ys - y_mid_nom))])
    return extract_row_frames_smart(arr[:split_y], 4) + extract_row_frames_smart(arr[split_y:], 4)


def sharpen_rgba(img: Image.Image) -> Image.Image:
    """Gentle cel-shaded line sharpening after upscale (keeps outlines crisp without ringing)."""
    r, g, b, a = img.split()
    rgb = Image.merge("RGB", (r, g, b)).filter(ImageFilter.UnsharpMask(radius=0.75, percent=36, threshold=4))
    sr, sg, sb = rgb.split()
    return Image.merge("RGBA", (sr, sg, sb, a))


def _compute_row2_correction(
    anim: str,
    raw_core_bbs: list[tuple[int, int, int, int] | None],
    ref_h: float,
) -> float:
    """Detect and cancel systematic Row 2 (frames 4..7) zoom inflation in 4x2 AI sprite sheets."""
    hs = [float(cb[3] - cb[1]) if cb is not None else 0.0 for cb in raw_core_bbs]
    if len(hs) < 8 or min(hs) < 20.0:
        return 1.0
    if anim == "crouch":
        r1, r2 = hs[3], hs[4]
    elif anim in ("idle", "walk", "block", "hitstun", "cast_code", "cast_sudo", "espresso", "coldbrew"):
        r1 = float(np.median(hs[0:4]))
        r2 = float(np.median(hs[4:8]))
    elif anim in ("l1", "l2", "l3"):
        r1 = float(np.median([hs[0], hs[1]]))
        r2 = float(np.median([hs[6], hs[7]]))
    elif anim in ("heavy", "sweep", "throw"):
        r1 = ref_h
        r2 = hs[7]
    else:
        return 1.0

    if r1 <= 1.0 or r2 <= 1.0:
        return 1.0
    ratio = r1 / r2
    if abs(1.0 - ratio) < 0.025:
        return 1.0
    return float(max(0.82, min(1.18, ratio)))


def fit_unclipped_frames(
    frames: list[Image.Image],
    anim: str,
    target_stand_h: float,
    anchor_mode: str = "body_bot",
    raw_ref_h_override: float | None = None,
) -> list[Image.Image]:
    """Scale uniformly against idle_00 core height (with Row 2 zoom compensation), keeping BASELINE=488."""
    raw_full_bbs = [f.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox() for f in frames]
    raw_core_bbs = [mask_bbox(core_body_mask(f)) for f in frames]

    f0_cb = raw_core_bbs[0]
    if raw_ref_h_override is not None and raw_ref_h_override > 40.0:
        ref_h = raw_ref_h_override
    elif f0_cb is not None and (f0_cb[3] - f0_cb[1]) > 40:
        ref_h = float(f0_cb[3] - f0_cb[1])
    else:
        heights = [float(cb[3] - cb[1]) for cb in raw_core_bbs if cb is not None]
        ref_h = max(heights) if heights else 280.0

    base_scale = target_stand_h / max(1.0, ref_h)
    row2_corr = _compute_row2_correction(anim, raw_core_bbs, ref_h)
    per_frame_scales = [base_scale * (row2_corr if idx >= 4 else 1.0) for idx in range(len(frames))]

    # For heavy/ko/jump/air: verify full visible bbox height never clips top y=6 when resting on BASELINE
    max_body_span = BASELINE - 8
    global_cap = 1.0
    for idx, (bb, cb) in enumerate(zip(raw_full_bbs, raw_core_bbs)):
        sc_i = per_frame_scales[idx]
        if cb is not None and (cb[3] - cb[1]) > 10:
            global_cap = min(global_cap, (float(max_body_span) / float(cb[3] - cb[1])) / max(1e-6, sc_i))
        if bb is not None and (anchor_mode == "full_bot" or anim in ("heavy", "l2", "l3", "espresso", "cast_sudo", "cast_code")):
            global_cap = min(global_cap, (float(BASELINE - 8) / float(bb[3] - bb[1])) / max(1e-6, sc_i))
    per_frame_scales = [sc * global_cap for sc in per_frame_scales]

    req_half_w = 256.0
    placements: list[tuple[Image.Image, float, float, tuple[int, int, int, int] | None, tuple[int, int, int, int], float] | None] = []
    for idx, (f, bb, cb) in enumerate(zip(frames, raw_full_bbs, raw_core_bbs)):
        if bb is None:
            placements.append(None)
            continue
        scale = per_frame_scales[idx]
        crop = f.crop(bb)
        nw = max(1, int(round(crop.width * scale)))
        nh = max(1, int(round(crop.height * scale)))
        resized = sharpen_rgba(crop.resize((nw, nh), Image.Resampling.LANCZOS))
        if cb is not None:
            core_cx = ((cb[0] + cb[2]) * 0.5 - bb[0]) * scale
            core_bot = (cb[3] - bb[1]) * scale if anchor_mode == "body_bot" else float(nh)
        else:
            core_cx = nw * 0.5
            core_bot = float(nh)
        req_half_w = max(req_half_w, core_cx + 10.0, (nw - core_cx) + 10.0)
        placements.append((resized, core_cx, core_bot, cb, bb, scale))

    W = max(512, int(math.ceil((req_half_w * 2.0) / 16.0)) * 16)
    if W % 2 != 0:
        W += 1

    canvases: list[Image.Image] = []
    for item in placements:
        canvas = Image.new("RGBA", (W, CELL_H), (0, 0, 0, 0))
        if item is not None:
            resized, core_cx, core_bot, cb, bb, scale = item
            x = max(2, min(W - resized.width - 2, int(round(W * 0.5 - core_cx))))
            if anchor_mode == "body_bot":
                y = int(round(BASELINE - core_bot))
                if y < 6:
                    y = 6
                if y + resized.height > 498:
                    y = max(6, 498 - resized.height)
            else:
                if anim == "ko" and cb is not None:
                    # Anchor KO body bottom right onto BASELINE (488) so the defeated character rests cleanly on the ground
                    y = max(6, int(round(BASELINE - ((cb[3] - bb[1]) * scale))))
                    if y + resized.height > 504:
                        y = max(6, 504 - resized.height)
                else:
                    y = int(round(BASELINE - resized.height))
                    y = max(6, min(CELL_H - 6 - resized.height, y))
            canvas.alpha_composite(resized, (x, y))
        canvases.append(canvas)
    return canvases


def save_anim_dir(out_root: str, anim: str, frames: list[Image.Image]) -> None:
    d = os.path.join(out_root, anim)
    os.makedirs(d, exist_ok=True)
    for fn in os.listdir(d):
        if fn.endswith(".png"):
            os.remove(os.path.join(d, fn))
    for i, fr in enumerate(frames):
        fr.save(os.path.join(d, f"{anim}_{i:02d}.png"))


def install_character_block(sheets: list[tuple[str, str, bool, str]], out_root: str, target_stand_h: float) -> None:
    os.makedirs(out_root, exist_ok=True)
    # Remove any legacy jump_fwd directory if present
    legacy_jf = os.path.join(out_root, "jump_fwd")
    if os.path.isdir(legacy_jf):
        import shutil
        shutil.rmtree(legacy_jf)

    idle_raw = resolve_raw(sheets[0][1])
    idle_frames = extract_sheet_smart(idle_raw, sheets[0][2])
    idle_cb = mask_bbox(core_body_mask(idle_frames[0]))
    ref_raw_h = float(idle_cb[3] - idle_cb[1]) if idle_cb is not None else 280.0
    print(f"[{os.path.basename(out_root)}] idle_00 raw core_h={ref_raw_h:.1f} -> target={target_stand_h:.1f}")

    for anim, pat, has_grid, anchor_mode in sheets:
        raw_p = resolve_raw(pat)
        frames = idle_frames if anim == "idle" else extract_sheet_smart(raw_p, has_grid)
        # Keep crouch aligned by frame 00 to standing idle height (so 00 matches idle, 03..07 stay crouched)
        # while for ko / jump / air allow each sequence's own frame-0 or ref_raw_h
        if anim == "crouch":
            cb0 = mask_bbox(core_body_mask(frames[0]))
            crouch_h0 = float(cb0[3] - cb0[1]) if cb0 is not None else ref_raw_h
            override_h = crouch_h0 if abs(crouch_h0 - ref_raw_h) / ref_raw_h <= 0.14 else ref_raw_h
            fitted = fit_unclipped_frames(frames, anim, target_stand_h, anchor_mode, raw_ref_h_override=override_h)
        elif anim in ("heavy", "throw", "ko"):
            # Maintain the standing character's physical head/body scale even when frame 0 starts bent low
            fitted = fit_unclipped_frames(frames, anim, target_stand_h, anchor_mode, raw_ref_h_override=ref_raw_h)
        else:
            fitted = fit_unclipped_frames(frames, anim, target_stand_h, anchor_mode)
        save_anim_dir(out_root, anim, fitted)
        if out_root == OUT_DOMAIN and anim == "cast_code":
            save_anim_dir(out_root, "coldbrew", fitted)
        print(f"  installed {anim:10s} ({len(fitted)} frames, {fitted[0].size[0]}x{fitted[0].size[1]})")


def convert_videos() -> None:
    for pat, dst in VIDEO_MAP:
        src = resolve_raw(pat)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        cmd = [
            "ffmpeg", "-y", "-i", src,
            "-vf", "scale=1280:720:flags=lanczos",
            "-c:v", "libtheora", "-q:v", "8",
            "-c:a", "libvorbis", "-q:a", "5",
            dst,
        ]
        subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT)
        print(f"Video converted -> {dst}")


def main() -> None:
    install_character_block(BASE_SHEETS, OUT_BASE, TARGET_BASE_STAND_H)
    install_character_block(DOMAIN_SHEETS, OUT_DOMAIN, TARGET_DOM_STAND_H)
    convert_videos()
    print("El Bug complete installation finished.")


if __name__ == "__main__":
    main()
