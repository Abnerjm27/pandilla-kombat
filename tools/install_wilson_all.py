"""Complete clean extractor and installer for Wilson (13th fighter: base, domain, VFX, stage).

Follows INTEGRATION_RULES.md:
- Grid line cleaning (+-5px at W/4, 2W/4, 3W/4, H/2) when present.
- Flood-fill #FF00FF chroma key from borders + splits + 1px contour despill.
- Smart ink-valley cuts + connected-component ownership + wrap-around cleanup.
- Uniform 445 px standing height anchored at BASELINE = 488 inside 512x512.
- 4-layer 1280x720 stage extraction (sky RGB, far/mid/floor RGBA).
"""

from __future__ import annotations

import argparse
import glob
import os
import shutil
import sys
from collections import deque

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

PROJECT_ROOT = r"c:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
RAW_SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\wilson"
SHEETS_DIR = os.path.join(PROJECT_ROOT, "referencias_personajes", "wilson_sheets")
OUT_BASE = os.path.join(PROJECT_ROOT, "assets", "characters", "wilson")
OUT_DOMAIN = os.path.join(PROJECT_ROOT, "assets", "characters", "wilson_domain")
OUT_VFX = os.path.join(PROJECT_ROOT, "assets", "vfx", "wilson")
OUT_STAGE = os.path.join(PROJECT_ROOT, "assets", "stages", "wilson_domain")
REF_BASE_PATH = os.path.join(PROJECT_ROOT, "referencias_personajes", "wilson_base_referencia.png")
REF_DOMAIN_PATH = os.path.join(PROJECT_ROOT, "referencias_personajes", "wilson_domain_base_referencia.png")

CELL = 512
BASELINE = 488
TARGET_STAND_H = 445.0

# Exact visually verified mapping (see contact_1..4.png):
# Tuple: (anim_name, glob_pattern, has_grid_lines)
BASE_SHEETS: list[tuple[str, str, bool]] = [
    ("walk", "Man_walking_forward_sprite_sheet_2d592cb5.jpg", False),
    ("crouch", "Character_sprite_sheet_animation*611a1a3c.jpg", False),
    ("jump", "Character_jumping_animation_spri*67645f73.jpg", False),
    ("jump_fwd", "Character_parkour_vault_sprite_s*fcd967f9.jpg", False),
    ("jump_back", "Man_performing_backward_hop_anim*400069dc.jpg", False),
    ("l1", "Character_performing_left_jab_an*739acb58.jpg", False),
    ("l2", "Character_punching_right_sprite_*d78819f5.jpg", False),
    ("l3", "Character_performing_roundhouse_*85a9baa5.jpg", False),
    ("heavy", "Man_performing_heavy_uppercut_an*721d9042.jpg", False),
    ("sweep", "Character_soccer_slide-tackle_sp*63fc439f.jpg", False),
    ("air", "Character_performing_flying_kick*f7d134d8.jpg", False),
    ("block", "Character_blocking_animation_spr*cc44a248.jpg", False),
    ("hitstun", "Character_hitstun_animation_spri*f29fac4f.jpg", False),
    ("ko", "Knockout_sprite_sheet_animation_27ed95cf.jpg", True),
    ("intro", os.path.join(SHEETS_DIR, "intro_base.jpg"), False),
    ("espresso", "Character_sprite_sheet_animation*bdd32c7d.jpg", False),
    ("cast_sudo", "Character_sprite_sheet_launching*bd5902a1.jpg", False),
    ("throw", "Character_throwing_object_sprite*75c6e540.jpg", False),
]

DOMAIN_SHEETS: list[tuple[str, str, bool]] = [
    ("walk", "Anime_sprite_sheet_sprinting_right_711e53db.jpg", False),
    ("crouch", "Character_sprite_sheet_animation*c69d6f82.jpg", False),
    ("jump", "Character_sprite_sheet_jumping_a*6da46c34.jpg", False),
    ("jump_fwd", "Character_vault_flip_sprite_sheet_e41655b8.jpg", False),
    ("jump_back", "Character_sprite_sheet_backward_*084f33ba.jpg", False),
    ("l1", "Character_punching_sprite_sheet_*79b536e3.jpg", False),
    ("l2", "Character_punch_sprite_sheet_ani*5bf3cc3d.jpg", False),
    ("l3", "Character_executing_roundhouse_k*8d67dbfd.jpg", False),
    ("heavy", "Character_executing_heavy_summit*10609aec.jpg", False),
    ("sweep", "Character_performing_trail_slide*99aad6cb.jpg", False),
    ("air", "Character_performing_drop_kick_a*2fa442d0.jpg", False),
    ("block", "Anime_character_blocking_animati*854ee5c6.jpg", True),
    ("hitstun", "Anime_sprite_sheet_hitstun_anima*2e4d14d1.jpg", False),
    ("ko", "Character_knocked_out_animation_*f3ebdf80.jpg", True),
    ("espresso", "Character_performing_animation_s*22fbf291.jpg", False),
    ("cast_sudo", "Character_launching_mountain_gal*212d3aa8.jpg", False),
    ("throw", "Character_sprite_sheet_animation_2b251569.jpg", False),
]

VFX_SHEETS: list[tuple[str, str, int]] = [
    ("aura", "Anime_fighting_game_aura_sprite_ebcb1ce9.jpg", 512),
    ("wind_proj", "Energy_projectile_sprite_sheet_a*572efa07.jpg", 256),
    ("summit_proj", "Emerald_gold_projectile_sprite_s*0416fabd.jpg", 320),
    ("trail_trap", "Emerald_ground_trap_VFX_sprite_268ce3b1.jpg", 320),
]

STAGE_LAYERS = {
    "sky": "Sunrise_over_Andean_mountain_summit_9231da30.jpg",
    "far": "FAR_LAYER_fighting_game_background_37e7853d.jpg",
    "mid": "Signposts_and_prayer_flags_on_5c5f8c01.jpg",
    "floor": "Rocky_mountain_summit_floor_layer_fddf64e3.jpg",
}


def resolve_raw(pattern: str) -> str:
    if os.path.isabs(pattern) and os.path.exists(pattern):
        return pattern
    matches = glob.glob(os.path.join(RAW_SRC_DIR, pattern))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern} in {RAW_SRC_DIR}")
    return matches[0]


def flood_fill_magenta(
    rgb: np.ndarray,
    grid_lines: bool = False,
    clear_enclosed: bool = True,
    preserve_bright_fx: bool = False,
) -> np.ndarray:
    """Remove solid #FF00FF background via border/split flood-fill + 1px despill."""
    h, w, _ = rgb.shape
    r = rgb[..., 0].astype(np.float32)
    g = rgb[..., 1].astype(np.float32)
    b = rgb[..., 2].astype(np.float32)

    mag_excess = np.minimum(r, b) - g
    is_bg_seed = (mag_excess > 45.0) & (r > 120.0) & (b > 120.0) & (np.abs(r - b) < 95.0)
    is_bg_grow = (mag_excess > 24.0) & (r > g + 20.0) & (b > g + 20.0) & (np.abs(r - b) < 110.0)

    # Erase dividing grid lines before flood-fill if sheet has cell borders
    forced_bg = np.zeros((h, w), dtype=bool)
    if grid_lines:
        for k in (1, 2, 3):
            cx = int(round(w * k / 4.0))
            band = slice(max(0, cx - 5), min(w, cx + 6))
            # Only remove grid line pixels that look bright/gray/white/magenta (not dark outlines/clothes if crossed)
            # Check column pixels near background or thin gray border
            line_mask = ((np.abs(r - g) < 40) & (np.abs(g - b) < 40) & (r > 140)) | (mag_excess > 18.0)
            forced_bg[:, band] |= line_mask[:, band]
            # Strictly clear the center 3px column of the grid line
            forced_bg[:, max(0, cx - 1) : min(w, cx + 2)] = True
        cy = int(round(h / 2.0))
        hband = slice(max(0, cy - 5), min(h, cy + 6))
        line_mask_h = ((np.abs(r - g) < 40) & (np.abs(g - b) < 40) & (r > 140)) | (mag_excess > 18.0)
        forced_bg[hband, :] |= line_mask_h[hband, :]
        forced_bg[max(0, cy - 1) : min(h, cy + 2), :] = True
        is_bg_seed |= forced_bg
        is_bg_grow |= forced_bg

    bg_mask = np.zeros((h, w), dtype=bool)
    bg_mask |= forced_bg
    q: deque[tuple[int, int]] = deque()

    def try_seed(y: int, x: int) -> None:
        if not bg_mask[y, x] and is_bg_seed[y, x]:
            bg_mask[y, x] = True
            q.append((y, x))

    for x in range(w):
        try_seed(0, x)
        try_seed(h - 1, x)
    for y in range(h):
        try_seed(y, 0)
        try_seed(y, w - 1)

    if grid_lines:
        for k in (1, 2, 3):
            cx = int(round(w * k / 4.0))
            for y in range(h):
                for dx in (-4, 0, 4):
                    nx = min(w - 1, max(0, cx + dx))
                    try_seed(y, nx)
        cy = int(round(h / 2.0))
        for x in range(w):
            for dy in (-4, 0, 4):
                ny = min(h - 1, max(0, cy + dy))
                try_seed(ny, x)

    while q:
        cy_q, cx_q = q.popleft()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = cy_q + dy, cx_q + dx
            if 0 <= ny < h and 0 <= nx < w and not bg_mask[ny, nx] and is_bg_grow[ny, nx]:
                bg_mask[ny, nx] = True
                q.append((ny, nx))

    if clear_enclosed:
        enclosed_mag = (~bg_mask) & (mag_excess > 32.0) & (r > g + 26.0) & (b > g + 26.0) & (np.abs(r - b) < 110.0)
        lbl_enc, n_enc = ndimage.label(enclosed_mag)
        if n_enc > 0:
            for cid in range(1, n_enc + 1):
                bg_mask[lbl_enc == cid] = True

    dilated = ndimage.binary_dilation(bg_mask, iterations=1)
    edge = dilated & (~bg_mask)

    alpha = np.where(bg_mask, 0.0, 255.0)
    if not preserve_bright_fx:
        soft_edge = edge & (mag_excess > 18.0) & (r > g + 14.0) & (b > g + 14.0)
        alpha = np.where(
            soft_edge,
            np.clip(255.0 * (1.0 - (mag_excess - 18.0) / 52.0), 32.0, 235.0),
            alpha,
        )

    despill = (edge | preserve_bright_fx) & (mag_excess > 8.0) & (r > g + 10.0) & (b > g + 10.0)
    clean_r = np.where(despill, np.minimum(r, g + 18.0), r)
    clean_b = np.where(despill, np.minimum(b, g + 18.0), b)
    if preserve_bright_fx:
        # Remove any remaining semi-magenta veil inside translucent green/gold energy rings
        rem_mag = (mag_excess > 24.0) & (r > g + 18.0) & (b > g + 18.0) & (np.abs(r - b) < 110.0)
        alpha = np.where(rem_mag, 0.0, alpha)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha, 0, 255).astype(np.uint8)
    return out


def extract_row_frames_smart(
    row_rgba: np.ndarray,
    n_cols: int = 4,
    strip_back_wrap: bool = False,
) -> list[Image.Image]:
    """Extract n_cols frames from a row using ink-valley cuts and connected components."""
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
        if area < 24:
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
        best_a = -1.0
        for cid, area, ys, xs, cx in comp_info:
            if splits[k] <= cx < splits[k + 1] and area > best_a:
                best_a = area
                main_cx[k] = cx
                main_cid[k] = cid

    frame_masks = [np.zeros((h, w), dtype=bool) for _ in range(n_cols)]
    for cid, area, ys, xs, cx in comp_info:
        k_split = 0
        for k in range(n_cols):
            if splits[k] <= cx < splits[k + 1]:
                k_split = k
                break
        if area > 2500:
            k_owner = int(np.argmin([abs(cx - m) for m in main_cx]))
        else:
            dist_self = abs(cx - main_cx[k_split])
            k_owner = k_split
            for kn in (k_split - 1, k_split + 1):
                if 0 <= kn < n_cols:
                    dist_n = abs(cx - main_cx[kn])
                    if kn == k_split - 1 and (cx - splits[k_split]) < cw * 0.22 and dist_n < dist_self * 1.15:
                        k_owner = kn
                    elif kn == k_split + 1 and (splits[k_split + 1] - cx) < cw * 0.16 and dist_n < dist_self * 0.85:
                        k_owner = kn

        # Audit rule 8.2: remove stray detached projectile/VFX fragments left far behind fighter back
        if strip_back_wrap and cid != main_cid[k_owner] and area < 1800 and cx < main_cx[k_owner] - cw * 0.34:
            continue

        sub = lbl[ys, xs] == cid
        frame_masks[k_owner][ys, xs] |= sub

    frames: list[Image.Image] = []
    for k in range(n_cols):
        m = frame_masks[k]
        ys_nz, xs_nz = np.where(m)
        if len(xs_nz) == 0:
            frames.append(Image.new("RGBA", (int(cw), h), (0, 0, 0, 0)))
            continue
        x0, x1 = int(xs_nz.min()), int(xs_nz.max()) + 1
        y0, y1 = int(ys_nz.min()), int(ys_nz.max()) + 1
        out = np.zeros((y1 - y0, x1 - x0, 4), dtype=np.uint8)
        sub_m = m[y0:y1, x0:x1]
        out[sub_m] = row_rgba[y0:y1, x0:x1][sub_m]
        frames.append(Image.fromarray(out, "RGBA"))
    return frames


def extract_sheet_smart(
    sheet_path: str,
    has_grid_lines: bool = False,
    strip_back_wrap: bool = False,
    preserve_bright_fx: bool = False,
) -> list[Image.Image]:
    """Extract 8 frames (4x2) cleanly from a magenta sprite sheet."""
    src = Image.open(sheet_path).convert("RGB")
    arr = flood_fill_magenta(
        np.asarray(src),
        grid_lines=has_grid_lines,
        clear_enclosed=True,
        preserve_bright_fx=preserve_bright_fx,
    )
    h, _, _ = arr.shape
    alpha = arr[..., 3] > 20
    nom_y = h // 2
    win_y = int(h * 0.10)
    row_ink = alpha[nom_y - win_y : nom_y + win_y, :].sum(axis=1)
    min_y = int(row_ink.min())
    best_ys = np.where(row_ink == min_y)[0] + (nom_y - win_y)
    split_y = int(best_ys[np.argmin(np.abs(best_ys - nom_y))])

    top_frames = extract_row_frames_smart(arr[:split_y, :], 4, strip_back_wrap=strip_back_wrap)
    bot_frames = extract_row_frames_smart(arr[split_y:, :], 4, strip_back_wrap=strip_back_wrap)
    return top_frames + bot_frames


def fit_frames_to_canvas(
    frames: list[Image.Image],
    anim: str,
    target_stand_h: float = TARGET_STAND_H,
) -> list[Image.Image]:
    """Scale extracted fighter frames to 512x512 without shrinking due to VFX."""
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    heights = [b[3] - b[1] if b else 0 for b in boxes]
    valid_h = [hv for hv in heights if hv > 0]
    if not valid_h:
        return [Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0)) for _ in frames]

    # Measure core body height (excluding pure green/yellow bright VFX swirls on outer silhouette)
    def body_core_bbox(f_img: Image.Image) -> tuple[int, int, int, int] | None:
        rgba = np.asarray(f_img)
        a = rgba[..., 3] > 30
        r = rgba[..., 0].astype(np.int16)
        g = rgba[..., 1].astype(np.int16)
        b = rgba[..., 2].astype(np.int16)
        # Exclude glowing cyan/emerald/gold VFX wisps
        is_glow = ((g > 180) & (r < 120) & (b > 90)) | ((g > 200) & (r > 200) & (b < 110))
        core = a & (~is_glow)
        ys, xs = np.where(core)
        if len(xs) < 200:
            ys, xs = np.where(a)
        if len(xs) == 0:
            return None
        return (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)

    core_boxes = [body_core_bbox(f) for f in frames]
    core_hs = [cb[3] - cb[1] if cb else 0 for cb in core_boxes]
    valid_core = [ch for ch in core_hs if ch > 0]

    if anim == "crouch":
        f0 = core_hs[0] if core_hs[0] > 0 else max(valid_core)
        max_c = max(valid_core)
        # Rule 3.2: if Frame 0 is standing (~92%+ of max), use standing height; if all crouched, use ~84%
        if f0 >= max_c * 0.92 and max_c > min(valid_core) * 1.12:
            scale = target_stand_h / float(max_c)
        else:
            scale = (target_stand_h * 0.84) / float(max_c)
    elif anim in ("jump", "jump_fwd", "jump_back", "air"):
        # Frame 0/7 may be tucked or crouching; never upscale tiny mid-air frames bigger than standing body
        stand_candidates = [core_hs[i] for i in (0, 7) if i < len(core_hs) and core_hs[i] > 0]
        raw_ref = float(max(stand_candidates)) if stand_candidates else float(max(valid_core))
        ref_h = max(342.0, min(362.0, raw_ref))
        scale = target_stand_h / ref_h
    elif anim == "ko":
        ref_h = max(338.0, float(max(valid_core)))
        scale = target_stand_h / ref_h
    elif anim in ("sweep", "throw", "heavy", "espresso", "cast_sudo"):
        # F0/F1 coil or squat in throw/heavy/sweep/espresso; F7 returns cleanly upright (~342-356 px)
        stand_candidates = [core_hs[i] for i in (0, 7) if i < len(core_hs) and core_hs[i] > 0]
        raw_ref = float(max(stand_candidates)) if stand_candidates else float(max(valid_core))
        ref_h = max(344.0, min(362.0, raw_ref))
        scale = target_stand_h / ref_h
    else:
        # Standing & normal strikes (idle, walk, l1, l2, l3, block, hitstun)
        stand_candidates = [core_hs[i] for i in (0, 1, 7) if i < len(core_hs) and core_hs[i] > 0]
        raw_ref = float(max(stand_candidates)) if stand_candidates else float(max(valid_core))
        ref_h = max(342.0, min(362.0, raw_ref))
        scale = target_stand_h / ref_h

    canvases: list[Image.Image] = []
    for i, f_img in enumerate(frames):
        bb = boxes[i]
        cb = core_boxes[i]
        canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        if bb:
            crop = f_img.crop(bb)
            nw = max(1, int(round(crop.width * scale)))
            nh = max(1, int(round(crop.height * scale)))
            resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)

            # Anchor by core feet bottom so glowing sparks below shoes don't lift Wilson into the air
            core_cx = ((cb[0] + cb[2]) * 0.5 - bb[0]) * scale if cb else nw * 0.5
            core_bot = (cb[3] - bb[1]) * scale if cb else float(nh)
            x = int(round(CELL * 0.5 - core_cx))
            y = int(round(BASELINE - core_bot))

            src_x0 = max(0, -x)
            src_y0 = max(0, -y)
            dst_x0 = max(0, x)
            dst_y0 = max(0, y)
            cw_clip = min(nw - src_x0, CELL - dst_x0)
            ch_clip = min(nh - src_y0, CELL - dst_y0)
            if cw_clip > 0 and ch_clip > 0:
                piece = resized.crop((src_x0, src_y0, src_x0 + cw_clip, src_y0 + ch_clip))
                canvas.paste(piece, (dst_x0, dst_y0), piece)
        canvases.append(canvas)
    return canvases


def install_anim(out_root: str, anim: str, src_path: str, has_grid_lines: bool = False) -> list[int]:
    """Extract, scale, and save 8 frames for one animation."""
    strip_back = anim in ("l1", "l2", "l3", "heavy", "sweep", "cast_sudo")
    frames = extract_sheet_smart(src_path, has_grid_lines=has_grid_lines, strip_back_wrap=strip_back)
    canvases = fit_frames_to_canvas(frames, anim, TARGET_STAND_H)

    out_dir = os.path.join(out_root, anim)
    os.makedirs(out_dir, exist_ok=True)
    for fname in os.listdir(out_dir):
        if fname.endswith(".png"):
            os.remove(os.path.join(out_dir, fname))

    hs: list[int] = []
    for i, c in enumerate(canvases):
        c.save(os.path.join(out_dir, f"{anim}_{i:02d}.png"))
        bb = c.getchannel("A").getbbox()
        hs.append(bb[3] - bb[1] if bb else 0)
    return hs


def copy_anim(root: str, src_anim: str, dst_anim: str) -> None:
    sdir = os.path.join(root, src_anim)
    ddir = os.path.join(root, dst_anim)
    os.makedirs(ddir, exist_ok=True)
    for fname in os.listdir(ddir):
        if fname.endswith(".png"):
            os.remove(os.path.join(ddir, fname))
    for i, fp in enumerate(sorted(glob.glob(os.path.join(sdir, "*.png")))):
        shutil.copy2(fp, os.path.join(ddir, f"{dst_anim}_{i:02d}.png"))


def install_vfx() -> None:
    """Extract aura, wind projectile (sa), summit projectile (sb), and ground trap (sd)."""
    os.makedirs(OUT_VFX, exist_ok=True)
    for name, pat, size in VFX_SHEETS:
        src = resolve_raw(pat)
        frames = extract_sheet_smart(src, has_grid_lines=False, preserve_bright_fx=(name != "aura"))
        boxes = [f.getchannel("A").point(lambda v: 255 if v > 12 else 0).getbbox() for f in frames]
        valid = [b for b in boxes if b]
        max_dim = max(max(b[2] - b[0], b[3] - b[1]) for b in valid)
        target_dim = size * 0.90
        scale = target_dim / float(max_dim)

        for i, f_img in enumerate(frames):
            bb = boxes[i]
            canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
            if bb:
                crop = f_img.crop(bb)
                nw = max(1, int(round(crop.width * scale)))
                nh = max(1, int(round(crop.height * scale)))
                resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
                x = (size - nw) // 2
                y = (size - nh - 8) if name in ("aura", "trail_trap") else (size - nh) // 2
                canvas.paste(resized, (x, y), resized)
            canvas.save(os.path.join(OUT_VFX, f"{name}_{i:02d}.png"))
        print(f"Installed VFX {name}_00..07.png ({size}x{size})")


def install_domain_stage() -> None:
    """Install 4-layer 1280x720 Andean summit domain stage (assets/stages/wilson_domain)."""
    os.makedirs(OUT_STAGE, exist_ok=True)
    for layer, fname in STAGE_LAYERS.items():
        src_p = os.path.join(RAW_SRC_DIR, fname)
        im = Image.open(src_p).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
        out_p = os.path.join(OUT_STAGE, f"{layer}.png")
        if layer == "sky":
            im.save(out_p, "PNG")
        else:
            rgba = flood_fill_magenta(np.asarray(im), grid_lines=False, clear_enclosed=True)
            # Strip any disconnected magenta haze near top of floor layer
            if layer == "floor":
                a = rgba[..., 3]
                # Keep top 35% strictly clean if stray dots exist
                a[: int(720 * 0.35), :] = 0
                rgba[..., 3] = a
            Image.fromarray(rgba, "RGBA").save(out_p, "PNG")
        print(f"Installed stage layer {out_p}")


def build_audit_sheet(out_root: str, title: str, audit_out: str) -> None:
    """Build 1:1 512px comparison strip showing idle + F0 & peak frame of every animation."""
    anims = sorted(d for d in os.listdir(out_root) if os.path.isdir(os.path.join(out_root, d)))
    # Show 2 columns per animation (F0 and F4) -> grid of 6 columns x rows
    tiles: list[tuple[str, Image.Image]] = []
    for anim in anims:
        for fi in (0, 4):
            fp = os.path.join(out_root, anim, f"{anim}_{fi:02d}.png")
            if os.path.exists(fp):
                tiles.append((f"{anim}_{fi:02d}", Image.open(fp).convert("RGBA")))
    cols = 6
    rows = (len(tiles) + cols - 1) // cols
    sheet = Image.new("RGBA", (cols * CELL, rows * CELL), (26, 30, 38, 255))
    draw = ImageDraw.Draw(sheet)
    top_ref = BASELINE - int(TARGET_STAND_H)
    for idx, (label, im) in enumerate(tiles):
        r = idx // cols
        c = idx % cols
        x0, y0 = c * CELL, r * CELL
        sheet.alpha_composite(im, (x0, y0))
        draw.line([(x0, y0 + BASELINE), (x0 + CELL, y0 + BASELINE)], fill=(0, 255, 110, 255), width=2)
        draw.line([(x0, y0 + top_ref), (x0 + CELL, y0 + top_ref)], fill=(0, 225, 255, 255), width=2)
        bb = im.getchannel("A").getbbox()
        hv = (bb[3] - bb[1]) if bb else 0
        draw.text((x0 + 12, y0 + 10), f"{title}: {label} (h={hv}px)", fill=(255, 255, 255, 255))
    # Resize 50% for crisp fast inspection while preserving exact alignment guides
    sheet.thumbnail((cols * 256, rows * 256), Image.Resampling.LANCZOS)
    sheet.save(audit_out)
    print(f"Saved 1:1 audit grid: {audit_out}")


def install_idle_and_ref(src_path: str, domain: bool = False) -> None:
    """Install idle sheet and export clean single-frame reference PNG."""
    os.makedirs(SHEETS_DIR, exist_ok=True)
    sheet_name = "domain_idle.jpg" if domain else "idle.jpg"
    dst_sheet = os.path.join(SHEETS_DIR, sheet_name)
    if os.path.normcase(os.path.abspath(src_path)) != os.path.normcase(os.path.abspath(dst_sheet)):
        shutil.copy2(src_path, dst_sheet)

    frames = extract_sheet_smart(dst_sheet, has_grid_lines=False)
    canvases = fit_frames_to_canvas(frames, "idle", TARGET_STAND_H)

    out_root = OUT_DOMAIN if domain else OUT_BASE
    out_dir = os.path.join(out_root, "idle")
    os.makedirs(out_dir, exist_ok=True)
    for fname in os.listdir(out_dir):
        if fname.endswith(".png"):
            os.remove(os.path.join(out_dir, fname))

    for i, c in enumerate(canvases):
        c.save(os.path.join(out_dir, f"idle_{i:02d}.png"))

    ref_out = REF_DOMAIN_PATH if domain else REF_BASE_PATH
    canvases[0].save(ref_out)
    print(f"Installed {'domain' if domain else 'base'} idle & reference {ref_out}")


def install_all_full() -> None:
    """Install all remaining base/domain animations, VFX, stage, and audit images."""
    os.makedirs(SHEETS_DIR, exist_ok=True)
    print("=== Extracting BASE animations ===")
    for anim, pat, has_grid in BASE_SHEETS:
        src = resolve_raw(pat)
        hs = install_anim(OUT_BASE, anim, src, has_grid_lines=has_grid)
        print(f"  base/{anim:10s}: h={min(hs)}..{max(hs)}px  f0={hs[0]}")
    copy_anim(OUT_BASE, "cast_sudo", "cast_code")
    copy_anim(OUT_BASE, "cast_sudo", "coldbrew")

    print("=== Extracting DOMAIN animations ===")
    for anim, pat, has_grid in DOMAIN_SHEETS:
        src = resolve_raw(pat)
        hs = install_anim(OUT_DOMAIN, anim, src, has_grid_lines=has_grid)
        print(f"  dom/{anim:10s}: h={min(hs)}..{max(hs)}px  f0={hs[0]}")
    copy_anim(OUT_DOMAIN, "cast_sudo", "cast_code")
    copy_anim(OUT_DOMAIN, "cast_sudo", "coldbrew")

    print("=== Extracting VFX & Stage ===")
    install_vfx()
    install_domain_stage()

    print("=== Generating Visual Audit Grids ===")
    build_audit_sheet(OUT_BASE, "BASE", os.path.join(SHEETS_DIR, "audit_all_base.png"))
    build_audit_sheet(OUT_DOMAIN, "DOM", os.path.join(SHEETS_DIR, "audit_all_domain.png"))


def main() -> int:
    parser = argparse.ArgumentParser(description="Extract and install Wilson sprites cleanly.")
    parser.add_argument("--idle-src", type=str, help="Path to Wilson idle sheet image.")
    parser.add_argument("--domain", action="store_true", help="Install idle into wilson_domain.")
    parser.add_argument("--all", action="store_true", help="Install all base, domain, VFX, and stage assets.")
    args = parser.parse_args()

    if args.idle_src:
        install_idle_and_ref(args.idle_src, domain=args.domain)
        return 0
    if args.all:
        install_all_full()
        return 0

    print("Pass --all or --idle-src <path>.")
    return 1


if __name__ == "__main__":
    sys.exit(main())
