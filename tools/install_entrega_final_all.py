"""Complete high-quality extractor, verifier, and installer for La Entrega Final (c19).

Installs:
- assets/characters/entrega_final/ (16 canonical anims + cast_code/coldbrew aliases)
- assets/characters/entrega_final_domain/ (16 canonical anims + cast_code/coldbrew aliases, purple_safe)
- assets/vfx/entrega_final/ (Rule-6 aura_00..07, aura_domain_00..07, proj_archivo_00..07, trap_cierre_00..07)
- assets/intros/entrega_final/intro.ogv
- assets/domains/entrega_final/domain.ogv
- assets/fatalities/entrega_final/fatality.ogv & fatality_domain.ogv
- assets/stages/entrega_final_domain/{sky.jpg, mid.png, floor.png, fg.png}
- assets/stages/story_abner_p2_entrega/{sky.jpg, mid.png, floor.png, fg.png}
"""

from __future__ import annotations

import argparse
import glob
import os
import shutil
import subprocess
import sys
import tempfile
from collections import deque

import numpy as np
from PIL import Image
from scipy import ndimage

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RAW_SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\entrega_final"
RAW_V2_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\entrega nuevo"
OUT_BASE = os.path.join(PROJECT_ROOT, "assets", "characters", "entrega_final")
OUT_DOMAIN = os.path.join(PROJECT_ROOT, "assets", "characters", "entrega_final_domain")
OUT_VFX = os.path.join(PROJECT_ROOT, "assets", "vfx", "entrega_final")
OUT_STAGE_DOMAIN = os.path.join(PROJECT_ROOT, "assets", "stages", "entrega_final_domain")
OUT_STAGE_STORY = os.path.join(PROJECT_ROOT, "assets", "stages", "story_abner_p2_entrega")

sys.path.insert(0, os.path.join(PROJECT_ROOT, "tools"))
import upgrade_character_quality as ucq  # noqa: E402

TARGET_BASE_STAND_H = 442.0
TARGET_DOM_STAND_H = 442.0

# Tuple: (anim_name, glob_pattern, grid_lines, anchor_mode)
BASE_SHEETS: list[tuple[str, str, bool, str]] = [
    ("idle", "*16afef88.jpg", False, "body_bot"),
    ("walk", "entrega_final_walk_base_v3.jpg", False, "body_bot"),
    ("crouch", "*d6d7dca7.jpg", False, "body_bot"),
    ("jump", "*847cf306.jpg", False, "full_bot"),
    ("l1", "*eb5dd477.jpg", False, "body_bot"),
    ("l2", "*abed1d99.jpg", False, "body_bot"),
    ("l3", "*12a988f9.jpg", False, "body_bot"),
    ("heavy", "*bfd1c5ae.jpg", False, "body_bot"),
    ("sweep", "*8849d930.jpg", False, "body_bot"),
    ("air", "*11e9e3eb.jpg", False, "full_bot"),
    ("block", "*cc961e5a.jpg", False, "body_bot"),
    ("hitstun", "*bad220f4.jpg", False, "body_bot"),
    ("ko", "*3a1341b1.jpg", False, "full_bot"),
    ("espresso", "*87aeedbc.jpg", False, "body_bot"),
    ("cast_sudo", "*5b860ed1.jpg", False, "body_bot"),
    ("throw", "*0b36d91f.jpg", False, "body_bot"),
]

DOMAIN_SHEETS: list[tuple[str, str, bool, str]] = [
    ("idle", "*89f184b4.jpg", False, "body_bot"),
    ("walk", "entrega_final_walk_domain_v3.jpg", False, "body_bot"),
    ("crouch", "*9d8a4622.jpg", False, "body_bot"),
    ("jump", "*46838e61.jpg", False, "full_bot"),
    ("l1", "*a38d0b4e.jpg", False, "body_bot"),
    ("l2", "*23b6eb23.jpg", False, "body_bot"),
    ("l3", "*e19a18d9.jpg", False, "body_bot"),
    ("heavy", "*4ba03640.jpg", False, "body_bot"),
    ("sweep", "*4b64972b.jpg", False, "body_bot"),
    ("air", "*c1da0bb9.jpg", False, "full_bot"),
    ("block", "*fabad2d1.jpg", False, "body_bot"),
    ("hitstun", "*ab67d3c5.jpg", False, "body_bot"),
    ("ko", "*2c34f76d.jpg", False, "full_bot"),
    ("espresso", "*f0f9249e.jpg", False, "body_bot"),
    ("cast_sudo", "*30c8f4f3.jpg", False, "body_bot"),
    ("throw", "*09ba0a99.jpg", False, "body_bot"),
]

VIDEO_MAP = [
    ("*4bdb1d61_1080p.mp4", os.path.join(PROJECT_ROOT, "assets", "intros", "entrega_final", "intro.ogv")),
    ("*354ef2df_1080p.mp4", os.path.join(PROJECT_ROOT, "assets", "domains", "entrega_final", "domain.ogv")),
    ("*473b8181_1080p.mp4", os.path.join(PROJECT_ROOT, "assets", "fatalities", "entrega_final", "fatality.ogv")),
    ("*f787449c_1080p.mp4", os.path.join(PROJECT_ROOT, "assets", "fatalities", "entrega_final", "fatality_domain.ogv")),
]

BASE_SHEETS_V2: list[tuple[str, str, bool, str]] = [
    ("idle", "*ef0df829.jpg", False, "body_bot"),
    ("walk", "*c94dd142.jpg", False, "body_bot"),
    ("crouch", "*5b0a8e1d.jpg", False, "body_bot"),
    ("jump", "*26f13caf.jpg", False, "full_bot"),
    ("l1", "*2f03ef14.jpg", False, "body_bot"),
    ("l2", "*61bc1a5b.jpg", False, "body_bot"),
    ("l3", "*58b40b7d.jpg", False, "body_bot"),
    ("heavy", "*e039d36e.jpg", False, "body_bot"),
    ("sweep", "*3096085a.jpg", False, "body_bot"),
    ("air", "*5a30c93e.jpg", False, "full_bot"),
    ("block", "*07156ba2.jpg", False, "body_bot"),
    ("hitstun", "*dd165e49.jpg", False, "body_bot"),
    ("ko", "*156a89b9.jpg", False, "full_bot"),
    ("espresso", "*e49b702f.jpg", False, "body_bot"),
    ("cast_sudo", "*892a3f90.jpg", False, "body_bot"),
    ("throw", "*56346ecd.jpg", False, "body_bot"),
]

DOMAIN_SHEETS_V2: list[tuple[str, str, bool, str]] = [
    ("idle", "*be4b0915.jpg", False, "body_bot"),
    ("walk", "*6cdd5160.jpg", False, "body_bot"),
    ("crouch", "*d85283cb.jpg", False, "body_bot"),
    ("jump", "*ffe5915b.jpg", False, "full_bot"),
    ("l1", "*337f170f.jpg", False, "body_bot"),
    ("l2", "*69ab5cab.jpg", False, "body_bot"),
    ("l3", "*0bfb832a.jpg", False, "body_bot"),
    ("heavy", "*561589be.jpg", False, "body_bot"),
    ("sweep", "*b864a9bb.jpg", False, "body_bot"),
    ("air", "*42276d12.jpg", False, "full_bot"),
    ("block", "*9ca22029.jpg", False, "body_bot"),
    ("hitstun", "*e04ffbb0.jpg", False, "body_bot"),
    ("ko", "*6c48179d.jpg", False, "full_bot"),
    ("espresso", "*9b66774c.jpg", False, "body_bot"),
    ("cast_sudo", "*f2856214.jpg", False, "body_bot"),
    ("throw", "*bd9ced8b.jpg", False, "body_bot"),
]

VIDEO_MAP_V2 = [
    ("*8cefc3c0_1080p.mp4", os.path.join(PROJECT_ROOT, "assets", "intros", "entrega_final", "intro.ogv")),
    ("*6cbeb07a_1080p.mp4", os.path.join(PROJECT_ROOT, "assets", "domains", "entrega_final", "domain.ogv")),
    ("*0e7dfbdb_1080p.mp4", os.path.join(PROJECT_ROOT, "assets", "fatalities", "entrega_final", "fatality.ogv")),
    ("*d4d124a9_1080p.mp4", os.path.join(PROJECT_ROOT, "assets", "fatalities", "entrega_final", "fatality_domain.ogv")),
]


def resolve_raw(pattern: str, raw_dir: str = RAW_SRC_DIR) -> str:
    hits = sorted(glob.glob(os.path.join(raw_dir, pattern)))
    if not hits:
        raise FileNotFoundError(f"Missing raw file matching {pattern} in {raw_dir}")
    return hits[0]


def save_anim_dir(out_root: str, anim: str, frames: list[Image.Image]) -> None:
    d = os.path.join(out_root, anim)
    os.makedirs(d, exist_ok=True)
    for fn in os.listdir(d):
        if fn.endswith(".png"):
            os.remove(os.path.join(d, fn))
    for idx, fr in enumerate(frames):
        fr.save(os.path.join(d, f"{anim}_{idx:02d}.png"))


def extract_sheet_green_hq(raw_path: str) -> tuple[list[Image.Image], int]:
    """Extract 8 frames (4x2) from #00FF00 chroma green sprite sheet with zero halo or orphan specks."""
    img = Image.open(raw_path).convert("RGB")
    arr = chroma_key_stage_green(np.asarray(img))
    # Warm glow green-despill on semi-transparent sparks/flames/sheen
    r = arr[..., 0].astype(np.float32)
    g = arr[..., 1].astype(np.float32)
    b = arr[..., 2].astype(np.float32)
    a = arr[..., 3].astype(np.float32)
    g_excess = g - np.maximum(r, b)
    # Remove any isolated pale green fringe specks
    faint = (a > 0) & (g_excess > 14.0) & (r < 205.0)
    a = np.where(faint, np.clip(a * (1.0 - (g_excess - 14.0) / 28.0), 0.0, 255.0), a)
    # Neutralize green cast on bright warm amber/crimson edge highlights
    warm_tint = (a > 0) & (g > r * 0.86) & (r > b + 16.0)
    g = np.where(warm_tint, np.minimum(g, r * 0.80), g)
    arr[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    arr[..., 3] = np.clip(a, 0, 255).astype(np.uint8)

    h, w, _ = arr.shape
    row_proj = (arr[..., 3] > 20).sum(axis=1)
    y_mid_nom = h // 2
    lo = max(32, y_mid_nom - int(h * 0.12))
    hi = min(h - 32, y_mid_nom + int(h * 0.12))
    min_r = int(row_proj[lo:hi].min())
    if min_r > 22:
        raw_frames = ucq._extract_8cell_components(arr)
    else:
        best_ys = np.where(row_proj[lo:hi] == min_r)[0] + lo
        split_y = int(best_ys[np.argmin(np.abs(best_ys - y_mid_nom))])
        top = ucq.extract_row_frames_smart(arr[:split_y], 4, strip_back_wrap=True)
        bot = ucq.extract_row_frames_smart(arr[split_y:], 4, strip_back_wrap=True)
        raw_frames = top + bot

    # Purge tiny orphan specks (<35px) far outside main character cluster so zero extra fragments survive
    cleaned: list[Image.Image] = []
    for fr in raw_frames:
        fa = np.array(fr, dtype=np.uint8)
        mask = fa[..., 3] > 20
        lbl, n = ndimage.label(ndimage.binary_dilation(mask, iterations=2))
        if n > 1:
            sizes = ndimage.sum(mask, lbl, range(1, n + 1))
            max_s = max(sizes)
            for cid, s in enumerate(sizes, 1):
                if s < 35.0 and s < max_s * 0.015:
                    fa[lbl == cid, 3] = 0
        cleaned.append(Image.fromarray(fa, "RGBA"))
    return cleaned, h


def _fit_idle_single_pass(frames: list[Image.Image], target_stand_h: float) -> list[Image.Image]:
    """Scale each idle frame in a SINGLE LANCZOS + sharpen pass locked to target_stand_h (+-1px span)."""
    out: list[Image.Image] = []
    w_out = 512
    for fr in frames:
        bb = fr.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox()
        cb = ucq.mask_bbox(ucq.core_body_mask(fr))
        if bb is None:
            out.append(Image.new("RGBA", (w_out, ucq.CELL_H), (0, 0, 0, 0)))
            continue
        ref_h = float(cb[3] - cb[1]) if (cb is not None and (cb[3] - cb[1]) > 40) else float(bb[3] - bb[1])
        sc = target_stand_h / max(1.0, ref_h)
        crop = fr.crop(bb)
        nw = max(1, int(round(crop.width * sc)))
        nh = max(1, int(round(crop.height * sc)))
        if nh > 504:
            sc = 504.0 / float(crop.height)
            nw = max(1, int(round(crop.width * sc)))
            nh = max(1, int(round(crop.height * sc)))
        resized = ucq.sharpen_rgba(crop.resize((nw, nh), Image.Resampling.LANCZOS))
        if cb is not None:
            core_cx = ((cb[0] + cb[2]) * 0.5 - bb[0]) * sc
            core_bot = (cb[3] - bb[1]) * sc
        else:
            core_cx = nw * 0.5
            core_bot = float(nh)
        canv = Image.new("RGBA", (w_out, ucq.CELL_H), (0, 0, 0, 0))
        x = max(2, min(w_out - nw - 2, int(round(w_out * 0.5 - core_cx))))
        y = max(6, min(ucq.CELL_H - 6 - nh, int(round(ucq.BASELINE - core_bot))))
        canv.alpha_composite(resized, (x, y))
        out.append(canv)
    return out


def _match_crouch_row2(frames: list[Image.Image]) -> list[Image.Image]:
    """Fix crouch sheets where row 2 (frames 4..7) was drawn smaller than frame 3's crouched height."""
    if len(frames) < 8:
        return frames
    bbs = [ucq.mask_bbox(ucq.core_body_mask(f)) for f in frames]
    hs = [float(b[3] - b[1]) if b is not None else 0.0 for b in bbs]
    h3 = hs[3]
    r2 = float(np.median(hs[4:8]))
    if h3 < 40.0 or r2 < 40.0 or abs(h3 - r2) / h3 <= 0.06:
        return frames
    sc = min(1.38, max(0.82, h3 / r2))
    out = list(frames[:4])
    for f in frames[4:]:
        nw = max(1, int(round(f.width * sc)))
        nh = max(1, int(round(f.height * sc)))
        out.append(f.resize((nw, nh), Image.Resampling.LANCZOS))
    return out


def install_character_v2(sheets: list[tuple[str, str, bool, str]], out_root: str, target_stand_h: float) -> None:
    os.makedirs(out_root, exist_ok=True)
    for legacy in ("jump_fwd", "win"):
        legacy_dir = os.path.join(out_root, legacy)
        if os.path.isdir(legacy_dir):
            shutil.rmtree(legacy_dir)

    idle_raw = resolve_raw(sheets[0][1], RAW_V2_DIR)
    idle_frames, idle_sh = extract_sheet_green_hq(idle_raw)
    idle_cb = ucq.mask_bbox(ucq.core_body_mask(idle_frames[0]))
    idle_h = float(idle_cb[3] - idle_cb[1]) if idle_cb is not None else 280.0
    idle_ratio = idle_h / float(max(1, idle_sh))
    print(f"[{os.path.basename(out_root)} v2] idle_00 core_h={idle_h:.1f} ratio={idle_ratio:.3f} -> target={target_stand_h:.1f}")

    for anim, pat, _grid, anchor_mode in sheets:
        raw_path = resolve_raw(pat, RAW_V2_DIR)
        frames, sh = (idle_frames, idle_sh) if anim == "idle" else extract_sheet_green_hq(raw_path)
        if anim == "idle":
            fitted = _fit_idle_single_pass(frames, target_stand_h)
        else:
            if anim == "crouch":
                frames = _match_crouch_row2(frames)
            fitted, _ = ucq.fit_unclipped_frames(
                frames,
                anim,
                target_stand_h,
                anchor_mode=anchor_mode,
                idle_sheet_ratio=idle_ratio,
                sheet_h=sh,
            )
        save_anim_dir(out_root, anim, fitted)
        if anim == "cast_sudo":
            save_anim_dir(out_root, "cast_code", fitted)
            save_anim_dir(out_root, "coldbrew", fitted)
        print(f"  installed {anim:10s} ({len(fitted)} frames, {fitted[0].size[0]}x{fitted[0].size[1]})")


def clean_entrega_chroma(fr: Image.Image) -> Image.Image:
    """Clear enclosed magenta pockets in clocks/gears/rings and neutralize pink chroma fringe."""
    arr = np.array(fr, dtype=np.uint8)
    r = arr[..., 0].astype(np.float32)
    g = arr[..., 1].astype(np.float32)
    b = arr[..., 2].astype(np.float32)
    a = arr[..., 3].astype(np.float32)

    mag_excess = np.minimum(r, b) - g
    opaque = a > 20.0
    pockets = opaque & (r > 145.0) & (b > 115.0) & (g < 95.0) & (mag_excess > 48.0)
    lbl, n_enc = ndimage.label(pockets)
    if n_enc > 0:
        sizes = ndimage.sum(pockets, lbl, range(1, n_enc + 1))
        for cid in range(1, n_enc + 1):
            if float(sizes[cid - 1]) >= 4.0:
                a[lbl == cid] = 0.0

    # Despill outer 4px contour around transparent pixels (including newly cleared gear holes)
    trans = a <= 20.0
    edge2 = ndimage.binary_dilation(trans, iterations=2) & (~trans)
    edge4 = ndimage.binary_dilation(trans, iterations=4) & (~trans)

    soft_mag = edge2 & (mag_excess > 30.0) & (b > g + 22.0)
    a = np.where(soft_mag, np.clip(a * (1.0 - (mag_excess - 30.0) / 140.0), 0.0, 225.0), a)

    fringe = edge4 & (mag_excess > 22.0) & (b > g + 16.0)
    clean_b = np.where(fringe, np.minimum(b, g + 10.0), b)
    clean_r = np.where(fringe & (b <= r + 15.0), np.where(r > g + 35.0, r, np.minimum(r, g + 18.0)), r)

    out = np.zeros_like(arr)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(a, 0, 255).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def install_character_block(
    sheets: list[tuple[str, str, bool, str]],
    out_root: str,
    target_stand_h: float,
    is_domain: bool,
) -> None:
    os.makedirs(out_root, exist_ok=True)
    for legacy in ("jump_fwd", "win"):
        legacy_dir = os.path.join(out_root, legacy)
        if os.path.isdir(legacy_dir):
            shutil.rmtree(legacy_dir)

    idle_raw = resolve_raw(sheets[0][1])
    idle_frames_raw, idle_sh = ucq.extract_sheet_hq(idle_raw, grid_lines=sheets[0][2], purple_safe=False)
    idle_frames = [clean_entrega_chroma(f) for f in idle_frames_raw]
    idle_cb = ucq.mask_bbox(ucq.core_body_mask(idle_frames[0]))
    idle_h = float(idle_cb[3] - idle_cb[1]) if idle_cb is not None else 280.0
    idle_ratio = idle_h / float(max(1, idle_sh))
    print(f"[{os.path.basename(out_root)}] idle_00 core_h={idle_h:.1f} ratio={idle_ratio:.3f} -> target={target_stand_h:.1f}")

    for anim, pat, grid_lines, anchor_mode in sheets:
        raw_path = resolve_raw(pat)
        if anim == "idle":
            frames, sh = idle_frames, idle_sh
        else:
            use_inset = 2 if (is_domain and anim in ("espresso", "throw")) else 0
            raw_frames, sh = ucq.extract_sheet_hq(raw_path, grid_lines=grid_lines, inset=use_inset, purple_safe=False)
            frames = [clean_entrega_chroma(f) for f in raw_frames]
        fitted, _ = ucq.fit_unclipped_frames(
            frames,
            anim,
            target_stand_h,
            anchor_mode=anchor_mode,
            idle_sheet_ratio=idle_ratio,
            sheet_h=sh,
        )
        save_anim_dir(out_root, anim, fitted)
        if anim == "cast_sudo":
            save_anim_dir(out_root, "cast_code", fitted)
            save_anim_dir(out_root, "coldbrew", fitted)
        print(f"  installed {anim:10s} ({len(fitted)} frames, {fitted[0].size[0]}x{fitted[0].size[1]})")


def split_4x2_magenta(raw_path: str, purple_safe: bool = False, trim_px: int = 4) -> list[Image.Image]:
    sheet = Image.open(raw_path).convert("RGB")
    arr = ucq.chroma_key_hq(np.asarray(sheet), grid_lines=False, purple_safe=purple_safe)
    # Also ensure enclosed magenta pockets inside closed rings (clocks/gears/flames) are cleared
    r = arr[..., 0].astype(np.float32)
    g = arr[..., 1].astype(np.float32)
    b = arr[..., 2].astype(np.float32)
    opaque = arr[..., 3] > 20
    extra_pockets = opaque & ((np.minimum(r, b) - g) > 85.0) & (r > 180.0) & (b > 175.0) & (g < 85.0)
    lbl, n_enc = ndimage.label(extra_pockets)
    if n_enc > 0:
        sizes = ndimage.sum(extra_pockets, lbl, range(1, n_enc + 1))
        for cid in range(1, n_enc + 1):
            if float(sizes[cid - 1]) >= 8.0:
                arr[lbl == cid, 3] = 0

    h, w, _ = arr.shape
    cw, ch = w / 4.0, h / 2.0
    out: list[Image.Image] = []
    for row in range(2):
        for col in range(4):
            x0 = int(round(col * cw)) + trim_px
            y0 = int(round(row * ch)) + trim_px
            x1 = int(round((col + 1) * cw)) - trim_px
            y1 = int(round((row + 1) * ch)) - trim_px
            out.append(Image.fromarray(arr[y0:y1, x0:x1], "RGBA"))
    return out


def feather_bottom(rgba: Image.Image, fade_rows: int = 22) -> Image.Image:
    arr = np.array(rgba, dtype=np.float32)
    ys = np.where(arr[:, :, 3] > 25)[0]
    if len(ys) == 0:
        return rgba
    bot = int(ys.max())
    top_fade = max(0, bot - fade_rows + 1)
    for y in range(top_fade, bot + 1):
        t = (bot - y) / float(max(1, fade_rows - 1))
        arr[y, :, 3] *= np.clip(0.18 + 0.82 * t, 0.0, 1.0)
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def _clean_aura_pink_haze(fr: Image.Image) -> Image.Image:
    """Purge pastel pink/magenta smoke blotches & inner chroma rims on warm flame auras."""
    fr = clean_entrega_chroma(fr)
    arr = np.array(fr, dtype=np.uint8)
    r = arr[..., 0].astype(np.float32)
    g = arr[..., 1].astype(np.float32)
    b = arr[..., 2].astype(np.float32)
    a = arr[..., 3].astype(np.float32)
    # Pastel pink/magenta haze & purple shadow mist (warm red/orange/gold flames always have r >> b)
    pink_haze = (a > 0.0) & (b > g + 6.0) & (r > g + 8.0) & ((r - b) < 62.0)
    a = np.where(pink_haze, 0.0, a)
    # Also remove subtle magenta inner halo along flame outline
    inner_rim = (a > 0.0) & (b > g + 14.0) & ((r - b) < 90.0)
    b = np.where(inner_rim, np.minimum(b, g + 8.0), b)
    out = np.zeros_like(arr)
    out[..., 0] = np.clip(r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(a, 0, 255).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def _layout_aura_cells(cells: list[Image.Image], prefix: str, add_wave_if_low_motion: bool = False) -> None:
    bbs = []
    for c in cells:
        arr = np.array(c)
        ys, xs = np.where(arr[:, :, 3] > 22)
        if len(ys):
            bbs.append((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    max_w = max(b[2] - b[0] for b in bbs)
    max_h = max(b[3] - b[1] for b in bbs)
    # Rule 6: >= 15% headroom (y >= 78) and >= 15% side margin (x in 78..434), steady bottom around y=490
    scale = min(352.0 / max(1, max_w), 406.0 / max(1, max_h))
    frames: list[np.ndarray] = []
    for c in cells:
        arr = np.array(c)
        ys, xs = np.where(arr[:, :, 3] > 22)
        sub = c.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
        sub = feather_bottom(sub, 24)
        nw = max(1, int(round(sub.width * scale)))
        nh = max(1, int(round(sub.height * scale)))
        sub_r = ucq.sharpen_rgba(sub.resize((nw, nh), Image.Resampling.LANCZOS))
        canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        ox = (512 - nw) // 2
        oy = max(78, 490 - nh)
        canvas.alpha_composite(sub_r, (ox, oy))
        out_arr = np.array(canvas)
        out_arr[:4, :, :] = 0
        out_arr[:, :4, :] = 0
        out_arr[:, -4:, :] = 0
        frames.append(out_arr)

    if add_wave_if_low_motion and len(frames) == 8:
        def _calc_motion(seq: list[np.ndarray]) -> float:
            diffs = []
            for idx in range(len(seq) - 1):
                a = seq[idx].astype(np.float32)
                b = seq[idx + 1].astype(np.float32)
                union = int(((a[..., 3] > 20) | (b[..., 3] > 20)).sum())
                if union > 0:
                    diffs.append(float(np.abs(a - b).mean(axis=2).sum() / union))
            return float(np.mean(diffs)) if diffs else 0.0

        if _calc_motion(frames) < 60.0:
            base_frames = [f.astype(np.float32) for f in frames]
            ys_grid = np.arange(512, dtype=np.float32)[:, None]
            xs_grid = np.arange(512, dtype=np.float32)[None, :]
            bot_t = np.clip((492.0 - ys_grid) / 414.0, 0.0, 1.0)
            # Symmetric inward/outward & rising flame flicker with smooth bilinear sampling (no jagged scanlines)
            side_sign = np.where(xs_grid < 256.0, -1.0, 1.0)
            for amp in (14.0, 18.0, 22.0, 26.0, 30.0):
                warped_seq: list[np.ndarray] = []
                for idx in range(len(base_frames)):
                    phase = idx * (2.0 * np.pi / 4.0)
                    shift_x = np.sin(ys_grid * 0.024 + phase) * amp * bot_t * side_sign
                    shift_y = np.cos(ys_grid * 0.018 + phase) * (amp * 0.30) * bot_t
                    src_y = ys_grid - shift_y + np.zeros_like(xs_grid)
                    src_x = xs_grid - shift_x
                    valid = (src_x >= 8.0) & (src_x < 504.0) & (src_y >= 6.0) & (src_y < 508.0)
                    f_src = base_frames[idx]
                    # Sample premultiplied RGB + Alpha to avoid dark fringes during bilinear interpolation
                    a_src = f_src[..., 3:4] / 255.0
                    pre_rgb = f_src[..., :3] * a_src
                    out_pre = np.zeros_like(pre_rgb)
                    for ch in range(3):
                        out_pre[..., ch] = ndimage.map_coordinates(
                            pre_rgb[..., ch], [src_y, src_x], order=1, mode="constant", cval=0.0
                        )
                    out_a = ndimage.map_coordinates(
                        f_src[..., 3], [src_y, src_x], order=1, mode="constant", cval=0.0
                    )
                    out_a = np.where(valid, out_a, 0.0)
                    out_a_norm = np.maximum(out_a[..., None] / 255.0, 1e-4)
                    out_rgb = np.where(out_a[..., None] > 1.0, out_pre / out_a_norm, 0.0)
                    warped = np.zeros((512, 512, 4), dtype=np.uint8)
                    warped[..., :3] = np.clip(out_rgb, 0.0, 255.0).astype(np.uint8)
                    warped[..., 3] = np.clip(out_a, 0.0, 255.0).astype(np.uint8)
                    warped[:4, :, :] = 0
                    warped[:, :4, :] = 0
                    warped[:, -4:, :] = 0
                    warped_seq.append(warped)
                frames = warped_seq
                if _calc_motion(frames) >= 59.0:
                    break

    for i, out_arr in enumerate(frames):
        Image.fromarray(out_arr, "RGBA").save(os.path.join(OUT_VFX, f"{prefix}_{i:02d}.png"))
    print(f"  installed aura {prefix}_00..07.png")


def black_key_rgba(cell: Image.Image) -> Image.Image:
    """Luminance-key luminous VFX drawn over pure #000000 with pure flame edge un-premultiplication."""
    arr = np.asarray(cell.convert("RGB"), dtype=np.float32)
    lum = np.max(arr, axis=2)
    min_c = np.min(arr, axis=2)
    bg_lum = float(np.percentile(lum, 25))
    thresh = max(24.0, bg_lum + 16.0)
    alpha = np.clip((lum - thresh) / 72.0, 0.0, 1.0)
    gray_noise = (lum < thresh + 14.0) & ((lum - min_c) < 16.0)
    alpha = np.where(gray_noise, 0.0, alpha)
    alpha = np.power(alpha, 0.88)
    # Recover pure straight RGB (divide by normalized luminance so edges glow crimson/gold with zero dark soot)
    lum_norm = np.maximum(lum[..., None] / 255.0, 0.14)
    rgb = np.clip(arr / lum_norm, 0.0, 255.0)
    out = np.zeros((arr.shape[0], arr.shape[1], 4), dtype=np.uint8)
    out[..., :3] = rgb.astype(np.uint8)
    out[..., 3] = np.clip(alpha * 255.0, 0.0, 255.0).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def install_aura_black(raw_path: str, prefix: str) -> None:
    im = Image.open(raw_path).convert("RGB")
    w, h = im.size
    cw, ch = w // 4, h // 2
    trim_px = 6
    cells: list[Image.Image] = []
    for row in range(2):
        for col in range(4):
            box = (
                col * cw + trim_px,
                row * ch + trim_px,
                (col + 1) * cw - trim_px,
                (row + 1) * ch - trim_px,
            )
            cells.append(black_key_rgba(im.crop(box)))
    _layout_aura_cells(cells, prefix, add_wave_if_low_motion=True)


def install_aura(pattern: str, prefix: str, purple_safe: bool = False) -> None:
    cells = [_clean_aura_pink_haze(c) for c in split_4x2_magenta(resolve_raw(pattern), purple_safe=False, trim_px=4)]
    _layout_aura_cells(cells, prefix, add_wave_if_low_motion=False)


def split_4x2_green(raw_path: str, trim_px: int = 4, vfx_amber_despill: bool = False) -> list[Image.Image]:
    sheet = Image.open(raw_path).convert("RGB")
    arr = chroma_key_stage_green(np.asarray(sheet))
    if vfx_amber_despill:
        r = arr[..., 0].astype(np.float32)
        g = arr[..., 1].astype(np.float32)
        b = arr[..., 2].astype(np.float32)
        a = arr[..., 3].astype(np.float32)
        g_excess = g - np.maximum(r, b)
        # Purge subtle green tint on semi-transparent golden/orange glow pixels and faint green specks
        faint_speck = (a > 0) & (g_excess > 18.0) & (r < 190.0)
        a = np.where(faint_speck, np.clip(a * (1.0 - (g_excess - 18.0) / 36.0), 0.0, 255.0), a)
        glow_green = (a > 0) & (g > r * 0.85) & (r > b + 20.0)
        g = np.where(glow_green, np.minimum(g, r * 0.78), g)
        arr[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
        arr[..., 3] = np.clip(a, 0, 255).astype(np.uint8)
    h, w, _ = arr.shape
    cw, ch = w / 4.0, h / 2.0
    out: list[Image.Image] = []
    for row in range(2):
        for col in range(4):
            x0 = int(round(col * cw)) + trim_px
            y0 = int(round(row * ch)) + trim_px
            x1 = int(round((col + 1) * cw)) - trim_px
            y1 = int(round((row + 1) * ch)) - trim_px
            cell = arr[y0:y1, x0:x1].copy()
            if row == 0 and vfx_amber_despill:
                # Clear bottom 28px margin in row 0 if a tall flame tip from row 1 crosses upwards
                cell[-28:, :, :] = 0
            out.append(Image.fromarray(cell, "RGBA"))
    return out


def install_vfx_sheet(
    pattern: str, prefix: str, target_sz: int, floor_anchor: bool = False, green_bg: bool = False
) -> None:
    cells = split_4x2_green(resolve_raw(pattern), trim_px=4, vfx_amber_despill=True) if green_bg else split_4x2_magenta(
        resolve_raw(pattern), purple_safe=True, trim_px=4
    )
    bboxes = []
    for c in cells:
        arr = np.array(c)
        ys, xs = np.where(arr[:, :, 3] > 20)
        if len(ys):
            bboxes.append((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    max_w = max((b[2] - b[0] for b in bboxes), default=target_sz)
    max_h = max((b[3] - b[1] for b in bboxes), default=target_sz)
    inner = int(target_sz * 0.86)
    scale = min(inner / max(1, max_w), inner / max(1, max_h))

    for i, c in enumerate(cells):
        arr = np.array(c)
        ys, xs = np.where(arr[:, :, 3] > 20)
        canvas = Image.new("RGBA", (target_sz, target_sz), (0, 0, 0, 0))
        if len(ys):
            sub = c.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
            nw = max(1, int(round(sub.width * scale)))
            nh = max(1, int(round(sub.height * scale)))
            sub_r = ucq.sharpen_rgba(sub.resize((nw, nh), Image.Resampling.LANCZOS))
            ox = (target_sz - nw) // 2
            if floor_anchor:
                sub_a = np.asarray(sub_r)[..., 3]
                core_ys = np.where(sub_a > 120)[0]
                core_bot = int(core_ys.max()) + 1 if len(core_ys) else nh
                oy = max(4, min(target_sz - 4 - nh, (target_sz - 16) - core_bot))
            else:
                oy = (target_sz - nh) // 2
            canvas.alpha_composite(sub_r, (ox, oy))
        canvas.save(os.path.join(OUT_VFX, f"{prefix}_{i:02d}.png"))
    print(f"  installed VFX {prefix}_00..07.png ({target_sz}x{target_sz})")


def chroma_key_stage_green(rgb_arr: np.ndarray) -> np.ndarray:
    """Clean #00FF00 chroma key + enclosed pockets + 3px green despill for HD stage layers."""
    h, w, _ = rgb_arr.shape
    r = rgb_arr[..., 0].astype(np.float32)
    g = rgb_arr[..., 1].astype(np.float32)
    b = rgb_arr[..., 2].astype(np.float32)

    rb_max = np.maximum(r, b)
    g_excess = g - rb_max

    is_seed = (g > 165.0) & (g_excess > 75.0)
    is_grow = (g > 115.0) & (g_excess > 38.0)

    bg_mask = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()

    def try_seed(y: int, x: int) -> None:
        if 0 <= y < h and 0 <= x < w and not bg_mask[y, x] and is_seed[y, x]:
            bg_mask[y, x] = True
            q.append((y, x))

    for x in range(w):
        try_seed(0, x)
        try_seed(h - 1, x)
    for y in range(h):
        try_seed(y, 0)
        try_seed(y, w - 1)
    for x in (w // 4, w // 2, (3 * w) // 4):
        try_seed(8, x)

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg_mask[ny, nx] and is_grow[ny, nx]:
                bg_mask[ny, nx] = True
                q.append((ny, nx))

    pockets = (~bg_mask) & (g > 140.0) & (g_excess > 55.0)
    lbl, n_enc = ndimage.label(pockets)
    if n_enc > 0:
        sizes = ndimage.sum(pockets, lbl, range(1, n_enc + 1))
        for cid in range(1, n_enc + 1):
            if float(sizes[cid - 1]) >= 4.0:
                bg_mask[lbl == cid] = True

    edge1 = ndimage.binary_dilation(bg_mask, iterations=1) & (~bg_mask)
    edge2 = ndimage.binary_dilation(bg_mask, iterations=2) & (~bg_mask) & (~edge1)

    alpha = np.where(bg_mask, 0.0, 255.0)
    g1 = np.clip((g_excess - 8.0) / 115.0, 0.0, 1.0)
    has_g1 = edge1 & (g_excess > 8.0)
    alpha = np.where(has_g1, np.clip(255.0 * (1.0 - g1 * 0.88), 16.0, 236.0), alpha)
    alpha = np.where(edge1 & (~has_g1), 220.0, alpha)

    g2 = np.clip((g_excess - 14.0) / 140.0, 0.0, 1.0)
    has_g2 = edge2 & (g_excess > 14.0)
    alpha = np.where(has_g2, np.minimum(alpha, np.clip(255.0 * (1.0 - g2 * 0.65), 80.0, 246.0)), alpha)

    edge3 = ndimage.binary_dilation(bg_mask, iterations=3) & (~bg_mask)
    despill = edge3 & (g_excess > 4.0)
    clean_g = np.where(despill, np.minimum(g, rb_max + 6.0), g)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = np.clip(r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(clean_g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha, 0, 255).astype(np.uint8)
    return out


STAGE_DOMAIN_SPEC = {
    "sky": "*80930173.jpg",
    "mid": "*e68e5b52.jpg",
    "floor": "*236f3b8f.jpg",
    "fg": "*18c634b3.jpg",
}
STAGE_STORY_SPEC = {
    "sky": "*3a04845a.jpg",
    "mid": "*f2c51ba0.jpg",
    "floor": "*7c2c3320.jpg",
    "fg": "*5bad6d97.jpg",
}


def extract_stage_from_images(spec: dict[str, str], out_dir: str) -> None:
    os.makedirs(out_dir, exist_ok=True)
    target_sz = (1536, 864)
    metrics: dict[str, object] = {}
    for layer, pat in spec.items():
        img = Image.open(resolve_raw(pat)).convert("RGB")
        if layer == "sky":
            img.resize(target_sz, Image.Resampling.LANCZOS).save(
                os.path.join(out_dir, "sky.jpg"), quality=92, subsampling=0
            )
        else:
            arr = chroma_key_stage_green(np.asarray(img))
            out_im = Image.fromarray(arr, "RGBA").resize(target_sz, Image.Resampling.LANCZOS)
            out_im.save(os.path.join(out_dir, f"{layer}.png"))
            a = np.asarray(out_im)[..., 3] > 38
            if layer == "floor":
                row_frac = a.mean(axis=1)
                hits = np.where(row_frac >= 0.50)[0]
                if len(hits):
                    metrics["floor_top_frac"] = float(hits[0]) / float(target_sz[1])
            elif layer == "mid":
                ys = np.where(a)[0]
                if len(ys):
                    metrics["mid_bounds"] = [float(ys.min()) / float(target_sz[1]), float(ys.max()) / float(target_sz[1])]
    print(f"Stage installed -> {out_dir} | {metrics}")


def convert_videos(video_map: list[tuple[str, str]] = VIDEO_MAP, raw_dir: str = RAW_SRC_DIR) -> None:
    for pat, dst in video_map:
        src = resolve_raw(pat, raw_dir)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        subprocess.run(
            [
                "ffmpeg", "-y", "-i", src,
                "-vf", "scale=1280:720:flags=lanczos",
                "-c:v", "libtheora", "-q:v", "8",
                "-c:a", "libvorbis", "-q:a", "5",
                dst,
            ],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.STDOUT,
        )
        print(f"Video converted -> {dst}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--skip-videos", action="store_true")
    parser.add_argument("--refresh-new", action="store_true")
    parser.add_argument("--only-trap", action="store_true")
    parser.add_argument("--install-v2", action="store_true")
    parser.add_argument("--fix-domain-polish", action="store_true")
    parser.add_argument("--only-domain-aura", action="store_true")
    args = parser.parse_args()

    os.makedirs(OUT_VFX, exist_ok=True)
    if args.only_domain_aura:
        install_aura_black(resolve_raw("aura_domain_v2_black.jpg", RAW_V2_DIR), "aura_domain")
        return
    if args.fix_domain_polish:
        install_character_v2(BASE_SHEETS_V2[:1], OUT_BASE, TARGET_BASE_STAND_H)
        install_character_v2(DOMAIN_SHEETS_V2[:1], OUT_DOMAIN, TARGET_DOM_STAND_H)
        install_aura("*1cd667fa.jpg", "aura", purple_safe=False)
        dom_black = os.path.join(RAW_V2_DIR, "aura_domain_v2_black.jpg")
        if os.path.exists(dom_black):
            install_aura_black(dom_black, "aura_domain")
        else:
            install_aura("*4f32fed4.jpg", "aura_domain", purple_safe=False)
        print("Polish for idle single-pass + clean auras finished.")
        return
    if args.install_v2:
        install_character_v2(BASE_SHEETS_V2, OUT_BASE, TARGET_BASE_STAND_H)
        install_character_v2(DOMAIN_SHEETS_V2, OUT_DOMAIN, TARGET_DOM_STAND_H)
        dom_black = os.path.join(RAW_V2_DIR, "aura_domain_v2_black.jpg")
        if os.path.exists(dom_black):
            install_aura_black(dom_black, "aura_domain")
        if not args.skip_videos:
            convert_videos(VIDEO_MAP_V2, RAW_V2_DIR)
        print("La Entrega Final v2 installation finished.")
        return
    if args.only_trap:
        install_vfx_sheet("trap_cierre_v2_green.jpg", "trap_cierre", 320, floor_anchor=True, green_bg=True)
        return
    if args.refresh_new:
        install_character_block(
            [s for s in BASE_SHEETS if s[0] in ("idle", "walk", "jump", "throw")],
            OUT_BASE,
            TARGET_BASE_STAND_H,
            is_domain=False,
        )
        install_character_block(
            [s for s in DOMAIN_SHEETS if s[0] in ("idle", "walk", "jump", "throw", "ko", "hitstun")],
            OUT_DOMAIN,
            TARGET_DOM_STAND_H,
            is_domain=True,
        )
        extract_stage_from_images(STAGE_DOMAIN_SPEC, OUT_STAGE_DOMAIN)
        extract_stage_from_images(STAGE_STORY_SPEC, OUT_STAGE_STORY)
        return

    install_character_block(BASE_SHEETS, OUT_BASE, TARGET_BASE_STAND_H, is_domain=False)
    install_character_block(DOMAIN_SHEETS, OUT_DOMAIN, TARGET_DOM_STAND_H, is_domain=True)
    install_aura("*1cd667fa.jpg", "aura", purple_safe=False)
    install_aura("*4f32fed4.jpg", "aura_domain", purple_safe=True)
    install_vfx_sheet("*b7b0340a.jpg", "proj_archivo", 256, floor_anchor=False)
    install_vfx_sheet("trap_cierre_v2_green.jpg", "trap_cierre", 320, floor_anchor=True, green_bg=True)
    extract_stage_from_images(STAGE_DOMAIN_SPEC, OUT_STAGE_DOMAIN)
    extract_stage_from_images(STAGE_STORY_SPEC, OUT_STAGE_STORY)
    if not args.skip_videos:
        convert_videos()
    print("La Entrega Final complete installation finished.")
    print("La Entrega Final complete installation finished.")


if __name__ == "__main__":
    main()
