"""Reprocess character sprite sheets with high-precision chroma key, sharpening, and Row-2 scale fix.

Uses the quality pipeline proven on El Bug & Rrota:
1. Antialiased 2px exterior contour flood-fill #FF00FF chroma key + 3px despill
   (with purple_safe pocket preservation when needed).
2. Subtle cel-line sharpening (UnsharpMask radius=0.75, percent=38, threshold=4) on RGB after LANCZOS.
3. Systematic Row-2 zoom compensation (_compute_row2_correction) eliminating frame 4..7 inflation.
4. Dynamic canvas width W >= 512 with BASELINE = 488 and zero top/side clips (TOP_CLIP = SIDE_CLIP = 0).
5. Preserves videos, Rule-6 auras, stages, portraits, and untouched animation folders (e.g. block/throw).
"""

from __future__ import annotations

import argparse
import glob
import math
import os
import shutil
import sys
from collections import deque
from dataclasses import dataclass

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")
VIDEOS_ROOT = r"C:\Users\abner\Desktop\juegos hechos\videos"
THROW_RAW_DIR = os.path.join(VIDEOS_ROOT, "throww")

CELL_H = 512
BASELINE = 488

FULL_BOT_ANIMS = {"ko", "jump", "jump_fwd", "jump_back", "air", "sweep"}

sys.path.insert(0, os.path.join(PROJECT_ROOT, "tools"))


@dataclass
class AnimJob:
    anim: str
    raw_path: str
    grid_lines: bool = False
    inset: int = 0
    anchor_mode: str = "body_bot"


def resolve_pattern(raw_dir: str, pattern: str) -> str:
    if os.path.isabs(pattern) and os.path.exists(pattern):
        return pattern
    hits = sorted(
        m for m in glob.glob(os.path.join(raw_dir, pattern))
        if "(1)" not in os.path.basename(m)
    )
    if not hits:
        hits = sorted(glob.glob(os.path.join(raw_dir, pattern)))
    if not hits:
        raise FileNotFoundError(f"Missing raw match for {pattern!r} in {raw_dir!r}")
    return hits[0]


def chroma_key_hq(
    rgb_arr: np.ndarray,
    grid_lines: bool = False,
    purple_safe: bool = False,
) -> np.ndarray:
    """High-precision antialiased #FF00FF chroma key removing jagged outlines and magenta fringe."""
    h, w, _ = rgb_arr.shape
    r = rgb_arr[..., 0].astype(np.float32)
    g = rgb_arr[..., 1].astype(np.float32)
    b = rgb_arr[..., 2].astype(np.float32)

    rb_min = np.minimum(r, b)
    mag_excess = rb_min - g

    is_seed = (mag_excess > 72.0) & (r > 165.0) & (b > 160.0) & (g < 105.0)
    if purple_safe:
        is_grow = (mag_excess > 68.0) & (r > 155.0) & (b > 150.0) & (g < 105.0) & (np.abs(r - b) < 62.0)
    else:
        is_grow = (mag_excess > 32.0) & (r > 100.0) & (b > 95.0) & (np.abs(r - b) < 110.0)

    lum_all = (r + g + b) / 3.0
    max_c = np.maximum(np.maximum(r, g), b)
    min_c = np.minimum(np.minimum(r, g), b)
    dark_grid_px = (r < 118.0) & (g < 90.0) & (b < 118.0)
    white_line = (lum_all > 185.0) & ((max_c - min_c) < 45.0)
    grid_cand = dark_grid_px | white_line

    if not grid_lines:
        gy0, gy1 = max(0, h // 2 - 6), min(h, h // 2 + 7)
        row_hit = float(grid_cand[gy0:gy1, :].mean(axis=1).max()) > 0.55
        col_hit = any(
            float(grid_cand[:, max(0, int(round(k * w / 4.0)) - 6) : min(w, int(round(k * w / 4.0)) + 7)].mean(axis=0).max()) > 0.55
            for k in (1, 2, 3)
        )
        if row_hit and col_hit:
            grid_lines = True

    if grid_lines:
        cw_nom = w / 4.0
        ch_nom = h / 2.0
        is_grid = np.zeros((h, w), dtype=bool)
        line_cand = grid_cand | (mag_excess > 18.0)
        for col_k in (1, 2, 3):
            gx = int(round(col_k * cw_nom))
            is_grid[:, max(0, gx - 5) : min(w, gx + 6)] |= line_cand[:, max(0, gx - 5) : min(w, gx + 6)]
            is_grid[:, max(0, gx - 3) : min(w, gx + 4)] = True
        gy = int(round(ch_nom))
        is_grid[max(0, gy - 5) : min(h, gy + 6), :] |= line_cand[max(0, gy - 5) : min(h, gy + 6), :]
        is_grid[max(0, gy - 3) : min(h, gy + 4), :] = True
        is_grow = is_grow | is_grid

    bg_mask = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()

    def try_seed(y: int, x: int) -> None:
        if 0 <= y < h and 0 <= x < w and not bg_mask[y, x] and is_seed[y, x]:
            bg_mask[y, x] = True
            q.append((y, x))

    for x in range(w):
        try_seed(0, x)
        try_seed(h - 1, x)
        if grid_lines:
            try_seed(h // 2 - 4, x)
            try_seed(h // 2 + 4, x)
    for y in range(h):
        try_seed(y, 0)
        try_seed(y, w - 1)
        if grid_lines:
            for col_k in (1, 2, 3):
                gx = int(round(col_k * w / 4.0))
                try_seed(y, gx - 4)
                try_seed(y, gx + 4)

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

    if purple_safe:
        pockets = (~bg_mask) & (mag_excess > 120.0) & (r > 192.0) & (b > 188.0) & (g < 45.0) & (np.abs(r - b) < 42.0)
    else:
        pockets = (~bg_mask) & (mag_excess > 64.0) & (r > 165.0) & (b > 160.0) & (g < 100.0) & (np.abs(r - b) < 85.0)
    lbl, n_enc = ndimage.label(pockets)
    if n_enc > 0:
        sizes = ndimage.sum(pockets, lbl, range(1, n_enc + 1))
        for cid in range(1, n_enc + 1):
            if float(sizes[cid - 1]) >= 10.0:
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
        border_strip[:, :6] = True
        border_strip[:, -6:] = True
        border_strip[:6, :] = True
        border_strip[-6:, :] = True
        bg_mask |= border_strip

    # Smooth 2px antialiased exterior contour so outlines never show staircase aliasing (JAG%)
    edge1 = ndimage.binary_dilation(bg_mask, iterations=1) & (~bg_mask)
    edge2 = ndimage.binary_dilation(bg_mask, iterations=2) & (~bg_mask) & (~edge1)

    alpha = np.where(bg_mask, 0.0, 255.0)
    m1 = np.clip((mag_excess - 8.0) / 145.0, 0.0, 1.0)
    has_mag1 = edge1 & (mag_excess > 8.0)
    alpha = np.where(has_mag1, np.clip(255.0 * (1.0 - m1 * 0.85), 24.0, 236.0), alpha)
    # Anti-alias hard dark/chromatic 1px outer border against background
    alpha = np.where(edge1 & (~has_mag1), 215.0, alpha)

    m2 = np.clip((mag_excess - 16.0) / 170.0, 0.0, 1.0)
    has_mag2 = edge2 & (mag_excess > 16.0)
    alpha = np.where(has_mag2, np.minimum(alpha, np.clip(255.0 * (1.0 - m2 * 0.65), 80.0, 246.0)), alpha)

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
    """Match tools/audit_character_scale.py core_body_mask logic."""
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


def extract_row_frames_smart(row_rgba: np.ndarray, n_cols: int = 4, strip_back_wrap: bool = False) -> list[Image.Image]:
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
            if c_lo - 24 <= cx <= c_hi + 24 and area > best_area:
                best_area = area
                best_c = (cid, cx)
        if best_c is not None:
            main_cid[k] = best_c[0]
            main_cx[k] = best_c[1]

    buckets = [np.zeros((h, w, 4), dtype=np.uint8) for _ in range(n_cols)]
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
        if strip_back_wrap and cid != main_cid[owner] and area < 1800 and cx < main_cx[owner] - cw * 0.34:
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
        x0 = max(0, int(xs_nz.min()) - 2)
        x1 = min(w, int(xs_nz.max()) + 3)
        y0 = max(0, int(ys_nz.min()) - 2)
        y1 = min(h, int(ys_nz.max()) + 3)
        frames.append(Image.fromarray(f_arr[y0:y1, x0:x1], mode="RGBA"))

    # Fallback to fixed column slicing if an extreme wide VFX merged poses or left a sliver frame
    bad_split = False
    for f in frames:
        bb = f.getbbox()
        if bb is None or (bb[2] - bb[0]) < cw * 0.28 or (bb[3] - bb[1]) < h * 0.25 or (bb[2] - bb[0]) > cw * 1.65:
            bad_split = True
            break
    if bad_split:
        frames = []
        for k in range(n_cols):
            ux0 = int(round(k * cw))
            ux1 = w if k == n_cols - 1 else int(round((k + 1) * cw))
            sub_rgba = row_rgba[:, ux0:ux1]
            ys_nz, xs_nz = np.where(sub_rgba[..., 3] > 15)
            if len(xs_nz) == 0:
                frames.append(Image.new("RGBA", (max(1, ux1 - ux0), h), (0, 0, 0, 0)))
                continue
            y0 = max(0, int(ys_nz.min()) - 2)
            y1 = min(h, int(ys_nz.max()) + 3)
            x0 = max(0, int(xs_nz.min()) - 2)
            x1 = min(ux1 - ux0, int(xs_nz.max()) + 3)
            frames.append(Image.fromarray(sub_rgba[y0:y1, x0:x1], mode="RGBA"))
    return frames


def _extract_8cell_components(arr: np.ndarray) -> list[Image.Image]:
    """Fallback when top/bottom rows overlap slightly in a 4x2 sheet."""
    h, w, _ = arr.shape
    cw = w / 4.0
    rh = h / 2.0
    alpha = arr[..., 3] > 20
    lbl, n_comp = ndimage.label(alpha)
    sizes = ndimage.sum(alpha, lbl, range(1, n_comp + 1)) if n_comp > 0 else []
    slices = ndimage.find_objects(lbl) if n_comp > 0 else []
    centers = [((c + 0.5) * cw, (r + 0.5) * rh) for r in range(2) for c in range(4)]
    cell_masks = [np.zeros((h, w), dtype=bool) for _ in range(8)]
    for cid in range(1, n_comp + 1):
        area = float(sizes[cid - 1])
        if area < 22:
            continue
        sl = slices[cid - 1]
        if sl is None:
            continue
        ys, xs = sl
        sub = lbl[ys, xs] == cid
        wy, wx = np.where(sub)
        cy = float(wy.mean() + ys.start)
        cx = float(wx.mean() + xs.start)
        owner = int(np.argmin([(cx - px) ** 2 + (cy - py) ** 2 for px, py in centers]))
        cell_masks[owner][ys, xs] |= sub

    frames: list[Image.Image] = []
    for k in range(8):
        m = cell_masks[k]
        ys_nz, xs_nz = np.where(m)
        if len(xs_nz) == 0:
            frames.append(Image.new("RGBA", (int(cw), int(rh)), (0, 0, 0, 0)))
            continue
        y0 = max(0, int(ys_nz.min()) - 2)
        y1 = min(h, int(ys_nz.max()) + 3)
        x0 = max(0, int(xs_nz.min()) - 2)
        x1 = min(w, int(xs_nz.max()) + 3)
        out = np.zeros((y1 - y0, x1 - x0, 4), dtype=np.uint8)
        sub_m = m[y0:y1, x0:x1]
        out[sub_m] = arr[y0:y1, x0:x1][sub_m]
        frames.append(Image.fromarray(out, "RGBA"))
    return frames


def extract_sheet_hq(
    raw_path: str,
    grid_lines: bool = False,
    inset: int = 0,
    purple_safe: bool = False,
    strip_back_wrap: bool = False,
) -> tuple[list[Image.Image], int]:
    """Extract 8 frames (4x2) from raw sprite sheet; returns (frames, sheet_height)."""
    img = Image.open(raw_path).convert("RGB")
    arr = chroma_key_hq(np.asarray(img), grid_lines=grid_lines, purple_safe=purple_safe)
    h, w, _ = arr.shape

    if inset > 0:
        cw_f, rh_f = w / 4.0, h / 2.0
        frames: list[Image.Image] = []
        for idx in range(8):
            r, c = divmod(idx, 4)
            x0 = int(round(c * cw_f)) + inset
            y0 = int(round(r * rh_f)) + inset
            x1 = int(round((c + 1) * cw_f)) - inset
            y1 = int(round((r + 1) * rh_f)) - inset
            sub = arr[y0:y1, x0:x1]
            ys_nz, xs_nz = np.where(sub[..., 3] > 15)
            if len(xs_nz) == 0:
                frames.append(Image.new("RGBA", (max(1, x1 - x0), max(1, y1 - y0)), (0, 0, 0, 0)))
            else:
                fx0, fx1 = int(xs_nz.min()), int(xs_nz.max()) + 1
                fy0, fy1 = int(ys_nz.min()), int(ys_nz.max()) + 1
                frames.append(Image.fromarray(sub[fy0:fy1, fx0:fx1], "RGBA"))
        return frames, h

    row_proj = (arr[..., 3] > 20).sum(axis=1)
    y_mid_nom = h // 2
    lo = max(32, y_mid_nom - int(h * 0.12))
    hi = min(h - 32, y_mid_nom + int(h * 0.12))
    min_r = int(row_proj[lo:hi].min())
    if min_r > 22 and not grid_lines:
        return _extract_8cell_components(arr), h
    best_ys = np.where(row_proj[lo:hi] == min_r)[0] + lo
    split_y = int(best_ys[np.argmin(np.abs(best_ys - y_mid_nom))])
    top = extract_row_frames_smart(arr[:split_y], 4, strip_back_wrap=strip_back_wrap)
    bot = extract_row_frames_smart(arr[split_y:], 4, strip_back_wrap=strip_back_wrap)
    return top + bot, h


def sharpen_rgba(img: Image.Image) -> Image.Image:
    """Gentle cel-shaded line sharpening after resize (preserves alpha exactly)."""
    r, g, b, a = img.split()
    rgb = Image.merge("RGB", (r, g, b)).filter(ImageFilter.UnsharpMask(radius=0.75, percent=38, threshold=4))
    sr, sg, sb = rgb.split()
    return Image.merge("RGBA", (sr, sg, sb, a))


def _compute_row2_correction(
    anim: str,
    raw_core_bbs: list[tuple[int, int, int, int] | None],
    ref_h: float,
    expected_raw_h: float | None = None,
) -> float:
    """Detect and cancel systematic Row 2 (frames 4..7) zoom inflation in 4x2 AI sprite sheets."""
    hs = [float(cb[3] - cb[1]) if cb is not None else 0.0 for cb in raw_core_bbs]
    if len(hs) < 8 or min(hs) < 20.0:
        return 1.0
    if anim == "crouch":
        return 1.0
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
    # Do not shrink Row 2 when recovery is already at normal idle height and Row 1 started crouched.
    if anim in ("l1", "l2", "l3", "heavy", "sweep", "throw") and ratio < 1.0:
        if expected_raw_h is not None and r2 <= expected_raw_h * 1.06:
            return 1.0
    if abs(1.0 - ratio) < 0.025:
        return 1.0
    return float(max(0.76, min(1.24, ratio)))


def fit_unclipped_frames(
    frames: list[Image.Image],
    anim: str,
    target_stand_h: float,
    anchor_mode: str = "body_bot",
    idle_sheet_ratio: float | None = None,
    sheet_h: int = 768,
) -> tuple[list[Image.Image], float]:
    """Scale uniformly against idle/frame-0 core height with Row-2 zoom fix and zero edge clips."""
    raw_full_bbs = [f.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox() for f in frames]
    raw_core_bbs = [mask_bbox(core_body_mask(f)) for f in frames]

    # Guard crouch where intermediate/row-2 frames stand back up prematurely
    if anim == "crouch" and len(raw_core_bbs) == 8:
        hs_tmp = [float(cb[3] - cb[1]) if cb is not None else 0.0 for cb in raw_core_bbs]
        h0 = hs_tmp[0]
        if h0 > 40.0:
            low_idxs = [i for i in range(1, 8) if 20.0 < hs_tmp[i] < h0 * 0.94]
            # Sort non-standing crouch frames cleanly into descent + held deep crouch
            if low_idxs and (hs_tmp[-1] >= h0 * 0.90 or any(hs_tmp[i] >= h0 * 0.92 for i in range(2, 7))):
                # Keep frame 0 as standing start, then sequential crouched frames, holding deepest at end
                seq = low_idxs[:5]
                deepest = min(seq, key=lambda idx: hs_tmp[idx])
                order = [0] + seq
                while len(order) < 8:
                    order.append(deepest)
                order = order[:8]
                frames = [frames[i].copy() for i in order]
                raw_full_bbs = [raw_full_bbs[i] for i in order]
                raw_core_bbs = [raw_core_bbs[i] for i in order]

    core_hs = [float(cb[3] - cb[1]) for cb in raw_core_bbs if cb is not None]
    f0_cb = raw_core_bbs[0]
    f0_h = float(f0_cb[3] - f0_cb[1]) if f0_cb is not None else 0.0
    max_h = max(core_hs) if core_hs else 280.0

    expected_raw_h = (idle_sheet_ratio * float(sheet_h)) if idle_sheet_ratio else None
    if anim == "ko":
        if f0_h > 40.0 and expected_raw_h and f0_h >= expected_raw_h * 0.72:
            ref_h = f0_h
        elif expected_raw_h:
            ref_h = max(max_h, expected_raw_h * 0.88)
        else:
            ref_h = max_h
    elif anim in ("jump", "jump_fwd", "jump_back", "air"):
        stand_cands = [float(raw_core_bbs[i][3] - raw_core_bbs[i][1]) for i in (0, 7) if raw_core_bbs[i] is not None]
        cand = max(stand_cands) if stand_cands else max_h
        if expected_raw_h and cand < expected_raw_h * 0.78:
            ref_h = expected_raw_h * 0.90
        else:
            ref_h = cand
    elif anim == "crouch":
        if f0_h > 40.0 and (not expected_raw_h or f0_h >= expected_raw_h * 0.80):
            ref_h = f0_h
        elif max_h > 40.0 and (not expected_raw_h or max_h >= expected_raw_h * 0.80):
            ref_h = max_h
        else:
            ref_h = expected_raw_h if expected_raw_h else (max_h / 0.84)
    else:
        f_last_h = float(raw_core_bbs[-1][3] - raw_core_bbs[-1][1]) if raw_core_bbs and raw_core_bbs[-1] is not None else 0.0
        if expected_raw_h and f0_h < expected_raw_h * 0.88 and f_last_h >= expected_raw_h * 0.90:
            ref_h = expected_raw_h
        elif f0_h > 40.0 and (not expected_raw_h or f0_h >= expected_raw_h * 0.76):
            ref_h = f0_h
        elif expected_raw_h:
            ref_h = expected_raw_h
        else:
            ref_h = f0_h if f0_h > 40.0 else max_h

    base_scale = target_stand_h / max(1.0, ref_h)
    row2_corr = _compute_row2_correction(anim, raw_core_bbs, ref_h, expected_raw_h=expected_raw_h)
    per_frame_scales = [base_scale * (row2_corr if idx >= 4 else 1.0) for idx in range(len(frames))]

    max_body_span = BASELINE - 4
    global_cap = 1.0
    for idx, (bb, cb) in enumerate(zip(raw_full_bbs, raw_core_bbs)):
        sc_i = per_frame_scales[idx]
        if cb is not None and (cb[3] - cb[1]) > 10:
            global_cap = min(global_cap, (float(max_body_span) / float(cb[3] - cb[1])) / max(1e-6, sc_i))
        if bb is not None and (anchor_mode == "full_bot" or anim in ("heavy", "l1", "l2", "l3", "espresso", "cast_sudo", "cast_code", "coldbrew")):
            global_cap = min(global_cap, (float(BASELINE - 4) / float(bb[3] - bb[1])) / max(1e-6, sc_i))
    # Never shrink the entire animation more than 6% due to one tall weapon/slash peak frame
    global_cap = max(0.94, global_cap)
    per_frame_scales = [sc * global_cap for sc in per_frame_scales]

    req_half_w = 256.0
    placements = []
    for idx, (f, bb, cb) in enumerate(zip(frames, raw_full_bbs, raw_core_bbs)):
        if bb is None:
            placements.append(None)
            continue
        scale = per_frame_scales[idx]
        crop = f.crop(bb)
        nw = max(1, int(round(crop.width * scale)))
        nh = max(1, int(round(crop.height * scale)))
        if nh > 504:
            # Cap only this extreme single peak frame so TOP_CLIP == 0 without shrinking the whole animation
            peak_sc = 504.0 / float(crop.height)
            nw = max(1, int(round(crop.width * peak_sc)))
            nh = max(1, int(round(crop.height * peak_sc)))
            scale = peak_sc
        resized = sharpen_rgba(crop.resize((nw, nh), Image.Resampling.LANCZOS))
        if cb is not None:
            core_cx = ((cb[0] + cb[2]) * 0.5 - bb[0]) * scale
            core_bot = (cb[3] - bb[1]) * scale if anchor_mode == "body_bot" else float(nh)
        else:
            core_cx = nw * 0.5
            core_bot = float(nh)
        req_half_w = max(req_half_w, core_cx + 10.0, (nw - core_cx) + 10.0)
        placements.append((resized, core_cx, core_bot, cb, bb, scale))

    w_out = max(512, int(math.ceil((req_half_w * 2.0) / 16.0)) * 16)
    if w_out % 2 != 0:
        w_out += 1

    canvases: list[Image.Image] = []
    for item in placements:
        canvas = Image.new("RGBA", (w_out, CELL_H), (0, 0, 0, 0))
        if item is not None:
            resized, core_cx, core_bot, cb, bb, scale = item
            x = max(2, min(w_out - resized.width - 2, int(round(w_out * 0.5 - core_cx))))
            if anchor_mode == "body_bot":
                y = int(round(BASELINE - core_bot))
                if y < 2:
                    y = 2
                if y + resized.height > 508:
                    y = max(2, 508 - resized.height)
            else:
                if anim == "ko" and cb is not None:
                    y = max(2, int(round(BASELINE - ((cb[3] - bb[1]) * scale))))
                    if y + resized.height > 506:
                        y = max(2, 506 - resized.height)
                else:
                    y = int(round(BASELINE - resized.height))
                    y = max(2, min(CELL_H - 4 - resized.height, y))
            canvas.alpha_composite(resized, (x, y))
        canvases.append(canvas)

    used_ratio = ref_h / max(1.0, float(sheet_h))
    return canvases, used_ratio


def save_anim_dir(out_root: str, anim: str, frames: list[Image.Image]) -> None:
    d = os.path.join(out_root, anim)
    os.makedirs(d, exist_ok=True)
    for fn in os.listdir(d):
        if fn.endswith(".png"):
            os.remove(os.path.join(d, fn))
    for i, f in enumerate(frames):
        f.save(os.path.join(d, f"{anim}_{i:02d}.png"), "PNG")


def copy_anim_dir(out_root: str, src_anim: str, dst_anim: str) -> None:
    sdir = os.path.join(out_root, src_anim)
    ddir = os.path.join(out_root, dst_anim)
    os.makedirs(ddir, exist_ok=True)
    for fn in os.listdir(ddir):
        if fn.endswith(".png"):
            os.remove(os.path.join(ddir, fn))
    for i, fp in enumerate(sorted(glob.glob(os.path.join(sdir, "*.png")))):
        shutil.copy2(fp, os.path.join(ddir, f"{dst_anim}_{i:02d}.png"))


def polish_anim_dir_hq(
    anim_dir: str,
    anim: str,
    purple_safe: bool = False,
    fix_row2: bool = True,
) -> None:
    """In-place HQ edge antialias, magenta halo despill, sharpening, and Row-2 zoom fix."""
    pngs = sorted(glob.glob(os.path.join(anim_dir, "*.png")))
    if not pngs:
        return
    frames = [Image.open(fp).convert("RGBA") for fp in pngs]

    if fix_row2 and anim in ("idle", "walk", "block", "hitstun", "l1", "l2", "l3") and len(frames) == 8:
        cbs = [mask_bbox(core_body_mask(im)) for im in frames]
        hs = [float(cb[3] - cb[1]) if cb is not None else 0.0 for cb in cbs]
        row2_corr = _compute_row2_correction(anim, cbs, hs[0]) if hs[0] > 40.0 else 1.0
        if abs(1.0 - row2_corr) >= 0.035:
            # Clamp scale so top stays >= 6
            bbs = [im.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox() for im in frames]
            for idx in range(4, 8):
                cb = cbs[idx]
                bb = bbs[idx]
                if bb is None:
                    continue
                cur_h = float(bb[3] - bb[1])
                if cur_h * row2_corr > float(BASELINE - 8):
                    row2_corr = min(row2_corr, float(BASELINE - 8) / max(1.0, cur_h))
                f_img = frames[idx]
                crop = f_img.crop(bb)
                nw = max(1, int(round(crop.width * row2_corr)))
                nh = max(1, int(round(crop.height * row2_corr)))
                resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
                w_out = f_img.width
                if nw + 4 > w_out:
                    w_out = int(math.ceil((nw + 16) / 16.0)) * 16
                if cb is not None:
                    core_cx = ((cb[0] + cb[2]) * 0.5 - bb[0]) * row2_corr
                    core_bot = (cb[3] - bb[1]) * row2_corr
                else:
                    core_cx = nw * 0.5
                    core_bot = float(nh)
                x = max(2, min(w_out - nw - 2, int(round(w_out * 0.5 - core_cx))))
                y = max(6, int(round(BASELINE - core_bot)))
                if y + nh > 508:
                    y = max(6, 508 - nh)
                canvas = Image.new("RGBA", (w_out, CELL_H), (0, 0, 0, 0))
                canvas.alpha_composite(resized, (x, y))
                frames[idx] = canvas

        # Match uniform width across all 8 frames if Row 2 expanded
        max_w = max(im.width for im in frames)
        if any(im.width != max_w for im in frames):
            for idx, im in enumerate(frames):
                if im.width != max_w:
                    c = Image.new("RGBA", (max_w, CELL_H), (0, 0, 0, 0))
                    c.alpha_composite(im, ((max_w - im.width) // 2, 0))
                    frames[idx] = c

    for fp, im in zip(pngs, frames):
        arr = np.asarray(im).astype(np.float32)
        r, g, b, a = arr[..., 0], arr[..., 1], arr[..., 2], arr[..., 3]
        bg = a <= 12.0
        edge1 = ndimage.binary_dilation(bg, iterations=1) & (~bg)
        edge2 = ndimage.binary_dilation(bg, iterations=2) & (~bg) & (~edge1)
        edge3 = ndimage.binary_dilation(bg, iterations=3) & (~bg)
        mag_excess = np.minimum(r, b) - g

        if purple_safe:
            pure_mag = (r > 205.0) & (b > 205.0) & (g < 55.0) & (np.abs(r - b) < 38.0)
            a = np.where((edge1 | edge2) & pure_mag, 0.0, a)
            despill = edge1 & (mag_excess > 55.0) & (np.abs(r - b) < 55.0)
            r = np.where(despill, np.minimum(r, g + 16.0), r)
            b = np.where(despill, np.minimum(b, g + 18.0), b)
        else:
            fringe = (edge1 | edge2) & (mag_excess > 30.0) & (r > 125.0) & (b > 125.0) & (np.abs(r - b) < 82.0)
            a = np.where(fringe, np.clip(255.0 * (1.0 - (mag_excess - 20.0) / 90.0), 16.0, 220.0), a)
            despill = edge3 & (mag_excess > 6.0) & (r > g + 6.0) & (b > g + 6.0)
            r = np.where(despill, np.minimum(r, g + 14.0), r)
            b = np.where(despill & (b > r + 28.0), b, np.where(despill, np.minimum(b, g + 18.0), b))

        a = np.where(edge1 & (a > 235.0), 215.0, a)
        out = np.zeros_like(arr, dtype=np.uint8)
        out[..., 0] = np.clip(r, 0, 255).astype(np.uint8)
        out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
        out[..., 2] = np.clip(b, 0, 255).astype(np.uint8)
        out[..., 3] = np.clip(a, 0, 255).astype(np.uint8)
        polished = sharpen_rgba(Image.fromarray(out, "RGBA"))
        polished.save(fp, "PNG")


def polish_form_hq(form_dir_name: str, purple_safe: bool = False, fix_row2: bool = True) -> None:
    """Apply in-place HQ edge antialias, despill, sharpening, and Row-2 fix across an existing form folder."""
    out_root = os.path.join(CHARS_ROOT, form_dir_name)
    if not os.path.isdir(out_root):
        raise FileNotFoundError(f"Missing character folder: {out_root}")
    print(f"=== Polishing in-place {form_dir_name} (purple_safe={purple_safe}, fix_row2={fix_row2}) ===")
    for entry in sorted(os.listdir(out_root)):
        full = os.path.join(out_root, entry)
        if os.path.isdir(full):
            polish_anim_dir_hq(full, entry, purple_safe=purple_safe, fix_row2=fix_row2)
            print(f"  {entry:10s} <- polished HQ")


def polish_existing_anim_dir(anim_dir: str) -> None:
    """In-place gentle exterior alpha antialias + UnsharpMask for folders lacking a separate raw sheet."""
    polish_anim_dir_hq(anim_dir, os.path.basename(anim_dir), purple_safe=True, fix_row2=False)


def _jobs_from_tuple_installer(
    mod: object,
    raw_dir: str,
    sheet_attr: str,
    throw_key: str | None = None,
    use_third_as_grid: bool = True,
) -> list[AnimJob]:
    from install_throw_all import THROW_MAP

    jobs: list[AnimJob] = []
    for anim, pat, flag in getattr(mod, sheet_attr):
        if anim == "intro":
            continue
        am = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
        jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), bool(flag) if use_third_as_grid else False, 0, am))
    if throw_key and throw_key in THROW_MAP:
        jobs.append(AnimJob("throw", resolve_pattern(THROW_RAW_DIR, THROW_MAP[throw_key]), False, 0, "body_bot"))
    return jobs


def build_jobs_for_fighter(char_key: str) -> tuple[list[AnimJob], list[AnimJob], float, list[tuple[str, str]], list[tuple[str, str]]]:
    """Return (base_jobs, domain_jobs, target_stand_h, base_copies, domain_copies)."""
    from install_throw_all import THROW_MAP

    if char_key in ("david", "santiago"):
        mod_map = {
            "david": "install_david_all",
            "santiago": "install_santiago_all",
        }
        mod = __import__(mod_map[char_key])
        raw_dir = mod.SRC_DIR
        base_jobs = _jobs_from_tuple_installer(mod, raw_dir, "BASE_SHEETS", throw_key=char_key)
        dom_jobs = _jobs_from_tuple_installer(mod, raw_dir, "DOMAIN_SHEETS", throw_key=f"{char_key}_domain")
        base_copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew")]
        dom_copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew"), ("jump", "jump_back")]
        return base_jobs, dom_jobs, float(mod.TARGET_STAND_H), base_copies, dom_copies

    if char_key == "abner":
        import install_abner_domain_all as mod

        dom_jobs = _jobs_from_tuple_installer(mod, mod.SRC_DIR, "DOMAIN_SHEETS", throw_key="abner_domain")
        dom_copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew"), ("jump", "jump_back")]
        return [], dom_jobs, float(mod.TARGET_STAND_H), [], dom_copies

    if char_key == "miguel":
        import install_miguel_hd as mod

        base_jobs = _jobs_from_tuple_installer(mod, mod.SRC_DIR, "SHEETS", throw_key=None)
        return base_jobs, [], float(mod.TARGET_STAND_H), [], []

    if char_key == "negro":
        import install_negro_domain_all as mod

        raw_dir = mod.SRC_DIR
        dom_jobs = []
        for anim, pat in mod.DOMAIN_SHEETS:
            am = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
            dom_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), False, 0, am))
        dom_jobs.append(AnimJob("throw", resolve_pattern(THROW_RAW_DIR, THROW_MAP["negro_domain"]), False, 0, "body_bot"))
        dom_copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew"), ("jump", "jump_back")]
        return [], dom_jobs, float(mod.TARGET_STAND_H), [], dom_copies

    if char_key == "carito":
        caro_src = os.path.join(VIDEOS_ROOT, "caro")
        base_map = {
            "idle": os.path.join(PROJECT_ROOT, "referencias_personajes", "carito_sheets", "01_base_idle.jpg"),
            "walk": "Gemini_Generated_Image_figqaafigqaafigq.jpg",
            "crouch": "Gemini_Generated_Image_cipf1cipf1cipf1c.jpg",
            "jump": "Gemini_Generated_Image_crid5jcrid5jcrid.jpg",
            "jump_fwd": "Gemini_Generated_Image_b28j94b28j94b28j.jpg",
            "jump_back": "Gemini_Generated_Image_kag8sbkag8sbkag8.jpg",
            "block": "Gemini_Generated_Image_5g0n1o5g0n1o5g0n.jpg",
            "hitstun": "Gemini_Generated_Image_skgzveskgzveskgz.jpg",
            "ko": "Gemini_Generated_Image_nc5flync5flync5f.jpg",
            "l1": "Gemini_Generated_Image_4s95cg4s95cg4s95.jpg",
            "l2": "Gemini_Generated_Image_pef3hipef3hipef3.jpg",
            "l3": "Gemini_Generated_Image_gr4ms3gr4ms3gr4m.jpg",
            "heavy": "Gemini_Generated_Image_4v13za4v13za4v13.jpg",
            "sweep": "Gemini_Generated_Image_w70hwnw70hwnw70h.jpg",
            "air": "Gemini_Generated_Image_i1ortbi1ortbi1or.jpg",
            "espresso": "Gemini_Generated_Image_dvhdxkdvhdxkdvhd.jpg",
            "cast_sudo": "Gemini_Generated_Image_dhywredhywredhyw.jpg",
        }
        dom_map = {
            "idle": "Gemini_Generated_Image_tsiujhtsiujhtsiu.jpg",
            "walk": "Gemini_Generated_Image_ymi0wmymi0wmymi0.jpg",
            "crouch": "Gemini_Generated_Image_rdrslrdrslrdrslr.jpg",
            "jump": "Gemini_Generated_Image_k3igthk3igthk3ig.jpg",
            "jump_fwd": "Gemini_Generated_Image_ivw3t7ivw3t7ivw3.jpg",
            "jump_back": "Gemini_Generated_Image_x6qswvx6qswvx6qs.jpg",
            "block": "Gemini_Generated_Image_ik945dik945dik94.jpg",
            "hitstun": "Gemini_Generated_Image_okipieokipieokip.jpg",
            "ko": "Gemini_Generated_Image_7fzf497fzf497fzf.jpg",
            "l1": "Gemini_Generated_Image_g2jkb3g2jkb3g2jk.jpg",
            "l2": "Gemini_Generated_Image_di1pj1di1pj1di1p.jpg",
            "l3": "Gemini_Generated_Image_b26infb26infb26i.jpg",
            "sweep": "Gemini_Generated_Image_neyngsneyngsneyn.jpg",
            "espresso": "Gemini_Generated_Image_lystjulystjulyst.jpg",
            "cast_sudo": "Gemini_Generated_Image_ivhu89ivhu89ivhu.jpg",
        }
        base_jobs = [
            AnimJob(a, resolve_pattern(caro_src, p), False, 0, "full_bot" if a in FULL_BOT_ANIMS else "body_bot")
            for a, p in base_map.items()
        ]
        base_jobs.append(AnimJob("throw", resolve_pattern(THROW_RAW_DIR, THROW_MAP["carito"]), False, 0, "body_bot"))
        dom_jobs = [
            AnimJob(a, resolve_pattern(caro_src, p), False, 0, "full_bot" if a in FULL_BOT_ANIMS else "body_bot")
            for a, p in dom_map.items()
        ]
        dom_jobs.append(AnimJob("throw", resolve_pattern(THROW_RAW_DIR, THROW_MAP["carito_domain"]), False, 0, "body_bot"))
        copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew")]
        return base_jobs, dom_jobs, 440.0, copies, copies

    if char_key == "ronald":
        import install_ronald_sprites as mod

        raw_dir = mod.SRC_DIR
        base_jobs = _jobs_from_tuple_installer(mod, raw_dir, "RONALD_BASE", throw_key="ronald", use_third_as_grid=False)
        dom_jobs = _jobs_from_tuple_installer(mod, raw_dir, "RONALD_DOMAIN", throw_key="ronald_domain", use_third_as_grid=False)
        copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew")]
        return base_jobs, dom_jobs, float(mod.STAND_H), copies, copies

    if char_key == "wilson":
        import install_wilson_all as mod

        raw_dir = os.path.join(VIDEOS_ROOT, "wilson")
        base_jobs = [
            AnimJob("idle", os.path.join(PROJECT_ROOT, "referencias_personajes", "wilson_sheets", "idle.jpg"), False, 0, "body_bot")
        ]
        for anim, pat, sg in mod.BASE_SHEETS:
            if anim == "intro":
                continue
            am = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
            base_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), sg, 0, am))
        dom_jobs = [
            AnimJob("idle", os.path.join(PROJECT_ROOT, "referencias_personajes", "wilson_sheets", "domain_idle.jpg"), False, 0, "body_bot")
        ]
        for anim, pat, sg in mod.DOMAIN_SHEETS:
            if anim == "intro":
                continue
            am = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
            dom_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), sg, 0, am))
        copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew")]
        return base_jobs, dom_jobs, float(mod.TARGET_STAND_H), copies, copies

    if char_key == "fabian":
        import install_fabian_all as mod

        raw_dir = mod.SRC_DIR
        base_jobs = []
        for anim, pat, sg in mod.BASE_SHEETS:
            if anim == "intro":
                continue
            am = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
            base_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), sg, 0, am))
        base_jobs.append(AnimJob("throw", resolve_pattern(THROW_RAW_DIR, THROW_MAP["fabian"]), False, 0, "body_bot"))

        dom_jobs = []
        for anim, pat, sg in mod.DOMAIN_SHEETS:
            if anim == "intro":
                continue
            am = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
            dom_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), sg, 0, am))
        dom_jobs.append(AnimJob("throw", resolve_pattern(THROW_RAW_DIR, THROW_MAP["fabian_domain"]), False, 0, "body_bot"))

        base_copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew")]
        dom_copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew"), ("jump", "jump_back")]
        return base_jobs, dom_jobs, float(mod.TARGET_STAND_H), base_copies, dom_copies

    if char_key == "el_parcial":
        import install_el_parcial_all as mod

        raw_dir = os.path.join(VIDEOS_ROOT, "parcial")
        base_jobs = []
        for anim, pat, sg, am in mod.BASE_SHEETS:
            if anim == "intro":
                continue
            base_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), sg, 0, am))
        dom_jobs = []
        for anim, pat, sg, am in mod.DOMAIN_SHEETS:
            if anim == "intro":
                continue
            dom_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), sg, 0, am))
        return base_jobs, dom_jobs, float(mod.TARGET_STAND_H), [], []

    if char_key == "miss_english":
        import install_miss_english_all as mod

        raw_dir = os.path.join(VIDEOS_ROOT, "miss")
        base_jobs = []
        for anim, pat, sg in mod.BASE_SHEETS:
            if anim == "intro":
                continue
            am = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
            base_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), sg, 0, am))
        dom_jobs = []
        for anim, pat, sg in mod.DOMAIN_SHEETS:
            if anim == "intro":
                continue
            am = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
            dom_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), sg, 0, am))
        copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew")]
        return base_jobs, dom_jobs, 434.0, copies, copies

    if char_key == "sergio":
        import install_sergio_all as mod

        raw_dir = os.path.join(VIDEOS_ROOT, "sergio")
        base_jobs = []
        for anim, pat, sg in mod.BASE_SHEETS:
            if anim == "intro":
                continue
            am = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
            base_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), sg, 0, am))
        dom_jobs = []
        for anim, pat, sg in mod.DOMAIN_SHEETS:
            if anim == "intro":
                continue
            am = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
            dom_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), sg, 0, am))
        copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew")]
        return base_jobs, dom_jobs, 444.0, copies, copies

    if char_key == "juls":
        import install_juls_all as mod

        raw_dir = mod.SRC_DIR
        base_jobs = []
        for anim, pat, ins in mod.BASE_SHEETS:
            if anim == "intro":
                continue
            am = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
            base_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), False, ins, am))
        base_jobs.append(AnimJob("throw", resolve_pattern(THROW_RAW_DIR, THROW_MAP["juls"]), False, 0, "body_bot"))

        dom_jobs = []
        for anim, pat, ins in mod.DOMAIN_SHEETS:
            if anim == "intro":
                continue
            am = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
            dom_jobs.append(AnimJob(anim, resolve_pattern(raw_dir, pat), False, ins, am))
        dom_jobs.append(AnimJob("throw", resolve_pattern(THROW_RAW_DIR, THROW_MAP["juls_domain"]), False, 0, "body_bot"))

        base_copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew")]
        dom_copies = [("cast_sudo", "cast_code"), ("cast_sudo", "coldbrew"), ("jump", "jump_back")]
        return base_jobs, dom_jobs, float(mod.TARGET_STAND_H), base_copies, dom_copies

    raise ValueError(f"Unknown fighter: {char_key}")


def process_form(
    form_dir_name: str,
    jobs: list[AnimJob],
    target_stand_h: float,
    copies: list[tuple[str, str]],
    purple_safe: bool = False,
) -> None:
    out_root = os.path.join(CHARS_ROOT, form_dir_name)
    os.makedirs(out_root, exist_ok=True)
    # Process idle first to record idle_sheet_ratio
    ordered = sorted(jobs, key=lambda j: (0 if j.anim == "idle" else 1, j.anim))
    idle_ratio: float | None = None
    processed_anims: set[str] = set()

    print(f"=== Processing {form_dir_name} (target_h={target_stand_h}, purple_safe={purple_safe}) ===")
    for job in ordered:
        strip_bw = job.anim in ("l1", "l2", "l3", "heavy", "sweep", "cast_sudo", "cast_code", "coldbrew")
        raw_frames, sheet_h = extract_sheet_hq(
            job.raw_path,
            grid_lines=job.grid_lines,
            inset=job.inset,
            purple_safe=purple_safe,
            strip_back_wrap=strip_bw,
        )
        canvases, used_ratio = fit_unclipped_frames(
            raw_frames,
            job.anim,
            target_stand_h=target_stand_h,
            anchor_mode=job.anchor_mode,
            idle_sheet_ratio=idle_ratio,
            sheet_h=sheet_h,
        )
        if job.anim == "idle":
            idle_ratio = used_ratio
        save_anim_dir(out_root, job.anim, canvases)
        processed_anims.add(job.anim)
        hs = [c.getchannel("A").getbbox()[3] - c.getchannel("A").getbbox()[1] for c in canvases if c.getchannel("A").getbbox()]
        print(f"  {job.anim:10s} W={canvases[0].width} h={min(hs)}..{max(hs)}px f0={hs[0]}")

    for src_a, dst_a in copies:
        if os.path.isdir(os.path.join(out_root, src_a)):
            copy_anim_dir(out_root, src_a, dst_a)
            processed_anims.add(dst_a)
            print(f"  {dst_a:10s} <- copied from {src_a}")

    # Polish any remaining existing anim dirs (e.g. juls_domain/block) so nothing gets left pixelated/jagged
    for entry in sorted(os.listdir(out_root)):
        full = os.path.join(out_root, entry)
        if os.path.isdir(full) and entry not in processed_anims:
            polish_existing_anim_dir(full)
            print(f"  {entry:10s} <- polished existing PNGs in-place")


def rebuild_abner_domain_hitstun() -> None:
    """Replace static abner_domain hitstun sheet with dynamic recoil derived from abner_domain/ko."""
    ko_dir = os.path.join(CHARS_ROOT, "abner_domain", "ko")
    hit_dir = os.path.join(CHARS_ROOT, "abner_domain", "hitstun")
    ko_frames = [Image.open(os.path.join(ko_dir, f"ko_{i:02d}.png")).convert("RGBA") for i in range(3)]
    seq = [(0, 0), (1, -4), (2, -10), (2, -12), (1, -6), (1, -2), (0, 0), (0, 0)]
    os.makedirs(hit_dir, exist_ok=True)
    for fn in os.listdir(hit_dir):
        if fn.endswith(".png"):
            os.remove(os.path.join(hit_dir, fn))
    for i, (ki, shift_x) in enumerate(seq):
        src = ko_frames[ki]
        canvas = Image.new("RGBA", src.size, (0, 0, 0, 0))
        bb = src.getchannel("A").getbbox()
        if bb:
            crop = src.crop(bb)
            px = max(2, min(src.width - crop.width - 2, bb[0] + shift_x))
            canvas.alpha_composite(crop, (px, bb[1]))
        canvas.save(os.path.join(hit_dir, f"hitstun_{i:02d}.png"), "PNG")
    print("  hitstun    <- rebuilt dynamically from abner_domain/ko recoil frames [0,1,2,2,1,1,0,0]")


def upgrade_fighter(char_key: str) -> None:
    if char_key in ("borrego", "cetina", "profe"):
        base_ps = False
        dom_ps = char_key == "cetina"
        polish_form_hq(char_key, purple_safe=base_ps, fix_row2=True)
        polish_form_hq(f"{char_key}_domain", purple_safe=dom_ps, fix_row2=True)
        return

    if char_key == "abner":
        polish_form_hq("abner", purple_safe=False, fix_row2=True)
        _, dom_jobs, target_h, _, dom_copies = build_jobs_for_fighter("abner")
        process_form("abner_domain", dom_jobs, target_h, dom_copies, purple_safe=True)
        return

    if char_key == "miguel":
        base_jobs, _, target_h, base_copies, _ = build_jobs_for_fighter("miguel")
        process_form("miguel", base_jobs, target_h, base_copies, purple_safe=False)
        polish_form_hq("miguel_domain", purple_safe=True, fix_row2=True)
        return

    if char_key == "negro":
        polish_form_hq("negro", purple_safe=False, fix_row2=True)
        _, dom_jobs, target_h, _, dom_copies = build_jobs_for_fighter("negro")
        process_form("negro_domain", dom_jobs, target_h, dom_copies, purple_safe=True)
        return

    base_jobs, dom_jobs, target_h, base_copies, dom_copies = build_jobs_for_fighter(char_key)
    base_purple_safe = char_key in ("miss_english", "juls")
    dom_purple_safe = char_key in ("juls", "miss_english", "el_parcial", "ronald", "carito")
    process_form(char_key, base_jobs, target_h, base_copies, purple_safe=base_purple_safe)
    process_form(f"{char_key}_domain", dom_jobs, target_h, dom_copies, purple_safe=dom_purple_safe)


def main() -> int:
    parser = argparse.ArgumentParser(description="Upgrade fighter sprite sharpness, edges, and Row-2 scale.")
    parser.add_argument("--chars", nargs="+", default=[], help="Character folder names (base form, e.g. wilson fabian)")
    parser.add_argument("--all-top6", action="store_true", help="Process all top 6 blurry/jagged fighters (12 folders)")
    parser.add_argument("--all-batch2", action="store_true", help="Process Batch 2 fighters (david santiago carito ronald)")
    parser.add_argument("--all-batch3", action="store_true", help="Polish NEW Borrego + process Batch 3 (borrego abner miguel negro cetina profe)")
    args = parser.parse_args()

    if args.all_top6:
        targets = ["wilson", "fabian", "el_parcial", "miss_english", "sergio", "juls"]
    elif args.all_batch2:
        targets = ["david", "santiago", "carito", "ronald"]
    elif args.all_batch3:
        targets = ["borrego", "abner", "miguel", "negro", "cetina", "profe"]
    else:
        targets = args.chars
    if not targets:
        parser.print_help()
        return 1

    for ck in targets:
        upgrade_fighter(ck)
    print("DONE upgrading:", targets)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
