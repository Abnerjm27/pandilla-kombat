"""Comprehensive roster sprite cleanup (Batch 1: Borrego, Batch 2: Carito, Batch 3: Roster clips/debris).

Preserves every character's palette:
- Borrego & Borrego Domain: zero-pink/zero-magenta neutralizer + unclipped dynamic canvas + halo keeper.
- Carito Domain: ear-safe flood-fill (keeps pink inner cat ears 100% solid) + dynamic width + debris strip.
- Fabian Domain / Juls: crimson-safe chroma removal so dark-red/scarlet slashes stay rich.
- Ronald Domain / Abner Domain: purple-safe threshold so purple outfits/visors stay solid.
Never modifies .tscn files or assets/characters/miguel/.
"""

from __future__ import annotations

import argparse
import glob
import math
import os
import shutil
import sys
from collections import deque

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

PROJ = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
VIDEOS = r"C:\Users\abner\Desktop\juegos hechos\videos"
OUT_CHARS = os.path.join(PROJ, "assets", "characters")
AUDIT_DIR = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\scratch"

BORREGO_IDLE = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\borrego_idle_stylish_1795545999576.jpg"
CARITO_IDLE = os.path.join(PROJ, "referencias_personajes", "carito_sheets", "01_base_idle.jpg")
PROFE_L3 = r"C:\Users\abner\Desktop\juegos hechos\videos\cristian\Gemini_Generated_Image_ihbh1eihbh1eihbh.jpg"

CELL_H = 512
BASELINE = 488


def resolve_src(folder: str, pattern: str) -> str:
    if os.path.isabs(pattern) and os.path.exists(pattern):
        return pattern
    matches = sorted(glob.glob(os.path.join(folder, pattern)))
    if not matches:
        raise FileNotFoundError(f"Missing {pattern} in {folder}")
    return matches[0]


def copy_anim(char_dir: str, src_anim: str, dst_anim: str) -> None:
    sdir = os.path.join(OUT_CHARS, char_dir, src_anim)
    ddir = os.path.join(OUT_CHARS, char_dir, dst_anim)
    os.makedirs(ddir, exist_ok=True)
    for fn in os.listdir(ddir):
        if fn.endswith(".png"):
            os.remove(os.path.join(ddir, fn))
    for i, fp in enumerate(sorted(glob.glob(os.path.join(sdir, "*.png")))):
        shutil.copy2(fp, os.path.join(ddir, f"{dst_anim}_{i:02d}.png"))


def remove_magenta(
    rgb: np.ndarray,
    mode: str = "standard",
    strip_grid: bool = False,
) -> np.ndarray:
    """Remove #FF00FF background using palette-aware chroma rules."""
    h, w, _ = rgb.shape
    work = rgb.copy()
    if strip_grid:
        for gx in (w // 4, w // 2, (3 * w) // 4):
            work[:, max(0, gx - 5) : min(w, gx + 6)] = [255, 0, 255]
        gy = h // 2
        work[max(0, gy - 5) : min(h, gy + 6), :] = [255, 0, 255]

    r = work[..., 0].astype(np.float32)
    g = work[..., 1].astype(np.float32)
    b = work[..., 2].astype(np.float32)
    mag_excess = np.minimum(r, b) - g

    if mode == "crimson_safe":
        # Preserve red/crimson slashes (r high, b low) while removing bright magenta
        is_bg_cand = (
            (mag_excess > 45.0)
            & (r > 135.0)
            & (b > 135.0)
            & (np.abs(r - b) < 75.0)
        )
        bg = np.zeros((h, w), dtype=bool)
        q: deque[tuple[int, int]] = deque()

        def try_seed_cs(y: int, x: int) -> None:
            if 0 <= y < h and 0 <= x < w and not bg[y, x] and is_bg_cand[y, x]:
                bg[y, x] = True
                q.append((y, x))

        for x in range(w):
            try_seed_cs(0, x)
            try_seed_cs(h - 1, x)
            try_seed_cs(h // 2, x)
        for y in range(h):
            try_seed_cs(y, 0)
            try_seed_cs(y, w - 1)
            for col in (1, 2, 3):
                try_seed_cs(y, (w * col) // 4)
        while q:
            cy, cx = q.popleft()
            for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                ny, nx = cy + dy, cx + dx
                if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx] and is_bg_cand[ny, nx]:
                    bg[ny, nx] = True
                    q.append((ny, nx))
        strict_enc = (mag_excess > 85.0) & (r > 175.0) & (b > 175.0) & (np.abs(r - b) < 60.0)
        bg |= strict_enc

        ring1 = ndimage.binary_dilation(bg, iterations=1) & (~bg)
        ring2 = ndimage.binary_dilation(bg, iterations=2) & (~bg) & (~ring1)
        alpha = np.where(bg, 0.0, 255.0)
        k1 = ring1 & (mag_excess > 16.0) & (b > g + 22.0) & (np.abs(r - b) < 85.0)
        alpha = np.where(k1, np.clip(255.0 * (1.0 - (mag_excess - 16.0) / 55.0), 0.0, 220.0), alpha)
        k2 = ring2 & (mag_excess > 24.0) & (b > g + 26.0) & (np.abs(r - b) < 80.0)
        alpha = np.where(k2, np.clip(255.0 * (1.0 - (mag_excess - 24.0) / 65.0), 80.0, 255.0), alpha)

        despill = (ring1 | ring2) & (mag_excess > 10.0) & (b > g + 14.0) & (np.abs(r - b) < 90.0)
        clean_r = np.where(despill, np.minimum(r, g + 20.0), r)
        clean_b = np.where(despill, np.minimum(b, g + 14.0), b)
        out = np.zeros((h, w, 4), dtype=np.uint8)
        out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
        out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
        out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
        out[..., 3] = np.clip(alpha, 0, 255).astype(np.uint8)
        return out

    # Standard flood-fill seed
    if mode == "borrego":
        is_bg_cand = (r > 110.0) & (b > 110.0) & (np.abs(r - b) < 105.0) & (mag_excess > 34.0)
    elif mode == "carito_domain":
        is_bg_cand = (r > 140.0) & (b > 140.0) & (g < 110.0) & (np.abs(r - b) < 80.0) & (mag_excess > 58.0)
    else:
        is_bg_cand = (r > 135.0) & (b > 135.0) & (g < 115.0) & (np.abs(r - b) < 75.0) & (mag_excess > 50.0)

    bg = np.zeros((h, w), dtype=bool)
    q = deque()

    def try_seed(y: int, x: int) -> None:
        if 0 <= y < h and 0 <= x < w and not bg[y, x] and is_bg_cand[y, x]:
            bg[y, x] = True
            q.append((y, x))

    for x in range(w):
        try_seed(0, x)
        try_seed(h - 1, x)
        try_seed(h // 2, x)
    for y in range(h):
        try_seed(y, 0)
        try_seed(y, w - 1)
        for col in (1, 2, 3):
            try_seed(y, (w * col) // 4)

    while q:
        cy, cx = q.popleft()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx] and is_bg_cand[ny, nx]:
                bg[ny, nx] = True
                q.append((ny, nx))

    if mode == "carito_domain":
        # Protect upper 38% of each row (cat ears) from interior deletion; clear gaps only below shoulder height
        row_h = h // 2
        ear_safe = np.zeros((h, w), dtype=bool)
        ear_safe[: int(row_h * 0.42), :] = True
        ear_safe[row_h : row_h + int(row_h * 0.42), :] = True
        enclosed_lower = (
            (~ear_safe)
            & (r > 210.0)
            & (b > 210.0)
            & (g < 45.0)
            & (np.abs(r - b) < 35.0)
        )
        bg |= enclosed_lower
    elif mode == "purple_safe":
        bg |= (r > 222.0) & (b > 220.0) & (g < 45.0) & (np.abs(r - b) < 35.0)
    elif mode == "borrego":
        bg |= (r > 135.0) & (b > 135.0) & (np.abs(r - b) < 90.0) & (mag_excess > 45.0)
    else:
        bg |= (r > 180.0) & (b > 180.0) & (g < 85.0) & (np.abs(r - b) < 55.0) & (mag_excess > 80.0)

    ring1 = ndimage.binary_dilation(bg, iterations=1) & (~bg)
    ring2 = ndimage.binary_dilation(bg, iterations=2) & (~bg) & (~ring1)
    alpha = np.where(bg, 0.0, 255.0)

    if mode == "borrego":
        ring3 = ndimage.binary_dilation(bg, iterations=3) & (~bg) & (~ring1) & (~ring2)
        near = ring1 | ring2 | ring3
        k_near = near & (mag_excess > 12.0) & (np.abs(r - b) < 100.0)
        alpha = np.where(k_near, np.clip(255.0 * (1.0 - (mag_excess - 12.0) / 30.0), 0.0, 220.0), alpha)

        # Global translucent pink veil & wing-glow cleanup (Borrego has 0 magenta in palette)
        pink_veil = (alpha > 0.0) & (mag_excess > 28.0) & (r > g + 20.0) & (b > g + 20.0) & (np.abs(r - b) < 105.0)
        alpha = np.where(pink_veil, alpha * np.clip(1.0 - (mag_excess - 28.0) / 22.0, 0.0, 1.0), alpha)

        pink_tint = (alpha > 0.0) & (mag_excess > 5.0) & (r > g + 4.0) & (b > g + 4.0)
        clean_r = np.where(pink_tint, np.minimum(r, np.maximum(g + 8.0, r - mag_excess * 0.85)), r)
        clean_b = np.where(pink_tint, np.minimum(b, g + 3.0), b)
    elif mode == "carito_domain":
        # Despill ONLY immediate 1px outer ring so pink ears never get desaturated
        k1 = ring1 & (mag_excess > 18.0) & (np.abs(r - b) < 80.0)
        alpha = np.where(k1, np.clip(255.0 * (1.0 - (mag_excess - 18.0) / 55.0), 0.0, 220.0), alpha)
        despill = ring1 & (mag_excess > 12.0) & (np.abs(r - b) < 80.0)
        clean_r = np.where(despill, np.minimum(r, g + 16.0), r)
        clean_b = np.where(despill, np.minimum(b, g + 16.0), b)
    else:
        k1 = ring1 & (mag_excess > 12.0) & (np.abs(r - b) < 85.0)
        alpha = np.where(k1, np.clip(255.0 * (1.0 - (mag_excess - 12.0) / 55.0), 0.0, 220.0), alpha)
        k2 = ring2 & (mag_excess > 16.0) & (np.abs(r - b) < 80.0)
        alpha = np.where(k2, np.clip(255.0 * (1.0 - (mag_excess - 16.0) / 70.0), 80.0, 255.0), alpha)
        despill = (ring1 | ring2) & (mag_excess > 8.0)
        clean_r = np.where(despill, np.minimum(r, g + 14.0), r)
        clean_b = np.where(despill, np.minimum(b, g + 14.0), b)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha, 0, 255).astype(np.uint8)
    return out


def extract_row_smart(row_rgba: np.ndarray, n_cols: int = 4, strip_debris: bool = True) -> list[Image.Image]:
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

    # Sever thin VFX bridges crossing cell boundary at minimum-ink neck
    lbl_pre, n_pre = ndimage.label(alpha)
    if n_pre > 0:
        slices_pre = ndimage.find_objects(lbl_pre)
        for sl in slices_pre:
            if sl is None:
                continue
            x0_c, x1_c = sl[1].start, sl[1].stop
            for k in range(1, n_cols):
                sx = splits[k]
                if x0_c < sx - int(cw * 0.22) and x1_c > sx + int(cw * 0.22):
                    lo_n = max(x0_c + int(cw * 0.18), int((k - 1) * cw + cw * 0.55))
                    hi_n = min(x1_c - int(cw * 0.10), int(k * cw + cw * 0.45))
                    if hi_n > lo_n + 4:
                        col_ink_n = alpha[:, lo_n:hi_n].sum(axis=0)
                        min_ink = int(col_ink_n.min())
                        best_xs = np.where(col_ink_n == min_ink)[0] + lo_n
                        cut_x = int(best_xs[-1])
                    else:
                        cut_x = sx
                    alpha[:, max(0, cut_x - 1) : min(w, cut_x + 2)] = False
                    splits[k] = cut_x

    lbl, n_comp = ndimage.label(alpha)
    if n_comp == 0:
        return [Image.new("RGBA", (int(cw), h), (0, 0, 0, 0)) for _ in range(n_cols)]

    sizes = ndimage.sum(alpha, lbl, range(1, n_comp + 1))
    slices = ndimage.find_objects(lbl)
    cell_centers = [(splits[k] + splits[k + 1]) * 0.5 for k in range(n_cols)]
    main_cx = list(cell_centers)
    main_cid = [-1] * n_cols
    main_bbox = [(0, 0, 0, 0)] * n_cols

    comp_info = []
    for cid in range(1, n_comp + 1):
        area = float(sizes[cid - 1])
        if area < 20:
            continue
        sl = slices[cid - 1]
        if sl is None:
            continue
        ys, xs = sl
        sub = lbl[ys, xs] == cid
        xs_idx = np.where(sub)[1] + xs.start
        ys_idx = np.where(sub)[0] + ys.start
        cx = float(xs_idx.mean())
        cy = float(ys_idx.mean())
        comp_info.append((cid, area, ys, xs, cx, cy, int(xs.start), int(xs.stop), int(ys.start), int(ys.stop)))

    for k in range(n_cols):
        best_a = -1.0
        for cid, area, ys, xs, cx, cy, x0c, x1c, y0c, y1c in comp_info:
            if splits[k] <= cx < splits[k + 1] and area > best_a:
                best_a = area
                main_cx[k] = cx
                main_cid[k] = cid
                main_bbox[k] = (x0c, y0c, x1c, y1c)

    frame_masks = [np.zeros((h, w), dtype=bool) for _ in range(n_cols)]
    for cid, area, ys, xs, cx, cy, x0c, x1c, y0c, y1c in comp_info:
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

        # Keep overhead floating halo above character head; drop stray back/edge wrap debris
        if strip_debris and cid != main_cid[k_owner]:
            mx0, my0, mx1, my1 = main_bbox[k_owner]
            is_halo = (y1c <= my0 + 25) and (abs(cx - main_cx[k_owner]) < cw * 0.28)
            if not is_halo:
                if area < 2000 and x1c < mx0 - 38:
                    continue
                if area < 350 and x0c > mx1 + 95 and y0c > my0 + 20:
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


def extract_sheet_8(
    sheet_path: str,
    mode: str = "standard",
    strip_grid: bool = False,
    strip_debris: bool = True,
) -> list[Image.Image]:
    src = Image.open(sheet_path).convert("RGB")
    rgba = remove_magenta(np.asarray(src), mode=mode, strip_grid=strip_grid)
    h, _, _ = rgba.shape
    alpha = rgba[..., 3] > 20
    nom_y = h // 2
    win_y = int(h * 0.10)
    row_ink = alpha[nom_y - win_y : nom_y + win_y, :].sum(axis=1)
    min_y = int(row_ink.min())
    best_ys = np.where(row_ink == min_y)[0] + (nom_y - win_y)
    split_y = int(best_ys[np.argmin(np.abs(best_ys - nom_y))])

    top_f = extract_row_smart(rgba[:split_y, :], 4, strip_debris=strip_debris)
    bot_f = extract_row_smart(rgba[split_y:, :], 4, strip_debris=strip_debris)
    return top_f + bot_f


def core_body_bbox(f_img: Image.Image) -> tuple[int, int, int, int] | None:
    """Measure core character bounds (excluding bright neon/glow VFX swirls)."""
    arr = np.asarray(f_img)
    r = arr[..., 0].astype(np.int16)
    g = arr[..., 1].astype(np.int16)
    b = arr[..., 2].astype(np.int16)
    op = arr[..., 3] > 35
    lum = (r + g + b) / 3.0
    sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
    # Exclude bright saturated VFX glow (bright flames/sparks/wisps)
    is_fx = ((lum > 185) & (sat > 55)) | ((r > 235) & (g > 235) & (b > 200))
    body = op & (~is_fx)
    lbl, n = ndimage.label(ndimage.binary_dilation(body, iterations=2))
    if n > 0:
        sizes = ndimage.sum(body, lbl, range(1, n + 1))
        max_s = max(sizes)
        keep = np.zeros_like(body)
        for cid, s in enumerate(sizes, 1):
            if s >= max(80.0, max_s * 0.12):
                keep |= (lbl == cid) & body
        body = keep
    ys, xs = np.where(body)
    if len(xs) < 150:
        ys, xs = np.where(op)
    if len(xs) == 0:
        return None
    return (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)


def strip_detached_edge_debris(f_img: Image.Image) -> Image.Image:
    """Remove small detached wrap-around smears left far behind or beside the body."""
    cb = core_body_bbox(f_img)
    if cb is None:
        return f_img
    arr = np.array(f_img).copy()
    a = arr[..., 3] > 20
    lbl, n = ndimage.label(a)
    if n <= 1:
        return f_img
    bx0, by0, bx1, by1 = cb
    cx_b = (bx0 + bx1) * 0.5
    sizes = ndimage.sum(a, lbl, range(1, n + 1))
    main_cid = int(np.argmax(sizes)) + 1
    for cid in range(1, n + 1):
        if cid == main_cid:
            continue
        area = float(sizes[cid - 1])
        ys, xs = np.where(lbl == cid)
        x0, x1 = int(xs.min()), int(xs.max())
        y0, y1 = int(ys.min()), int(ys.max())
        cx = (x0 + x1) * 0.5
        # Protect angel halo directly over head
        if y1 <= by0 + 25 and abs(cx - cx_b) < 70:
            continue
        if area < 2200 and x1 < bx0 - 28:
            arr[lbl == cid] = 0
        elif area < 450 and (x0 > bx1 + 80 or x1 < bx0 - 20):
            arr[lbl == cid] = 0
    return Image.fromarray(arr, "RGBA")


def fit_unclipped_frames(
    frames: list[Image.Image],
    anim: str,
    target_h: float,
    ref_override: float | None = None,
    max_top_margin: int = 6,
) -> list[Image.Image]:
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    cores = [core_body_bbox(f) for f in frames]
    raw_hs = [b[3] - b[1] if b else 0 for b in boxes]
    core_hs = [c[3] - c[1] if c else h for c, h in zip(cores, raw_hs)]
    valid_raw = [h for h in raw_hs if h > 0]
    valid_core = [h for h in core_hs if h > 0]
    if not valid_raw:
        return [Image.new("RGBA", (512, CELL_H), (0, 0, 0, 0)) for _ in frames]

    if ref_override is not None:
        raw_ref = ref_override
    elif anim == "crouch":
        f0 = core_hs[0] if core_hs[0] > 0 else max(valid_core)
        mx = max(valid_core)
        raw_ref = mx if (f0 >= mx * 0.90 and mx > min(valid_core) * 1.12) else (mx / 0.84)
    elif anim == "ko":
        raw_ref = max(core_hs[0] if core_hs[0] > 0 else 0, max(valid_core))
    else:
        cands = [core_hs[i] for i in (0, 7) if i < len(core_hs) and core_hs[i] > 0]
        raw_ref = float(max(cands)) if cands else float(max(valid_core))

    scale = target_h / max(1.0, raw_ref)

    # Cap scale if any standing/jumping frame would clip top (y0 < max_top_margin)
    for bb, cb in zip(boxes, cores):
        if not bb:
            continue
        bot_rel = float((cb[3] - bb[1]) if cb else (bb[3] - bb[1]))
        if bot_rel > 1.0:
            scale = min(scale, float(BASELINE - max_top_margin) / bot_rel)

    req_half_w = 256.0
    placements: list[tuple[Image.Image, float, float] | None] = []
    for f_img, bb, cb in zip(frames, boxes, cores):
        if not bb:
            placements.append(None)
            continue
        crop = f_img.crop(bb)
        nw = max(1, int(round(crop.width * scale)))
        nh = max(1, int(round(crop.height * scale)))
        resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)

        if cb is not None:
            core_cx = ((cb[0] + cb[2]) * 0.5 - bb[0]) * scale
            core_bot = (cb[3] - bb[1]) * scale
        else:
            core_cx = nw * 0.5
            core_bot = float(nh)

        req_half_w = max(req_half_w, core_cx + 6.0, (nw - core_cx) + 6.0)
        placements.append((resized, core_cx, core_bot))

    W = max(512, int(math.ceil((req_half_w * 2.0) / 16.0)) * 16)
    if W % 2 != 0:
        W += 1

    out_frames: list[Image.Image] = []
    for item in placements:
        canvas = Image.new("RGBA", (W, CELL_H), (0, 0, 0, 0))
        if item is not None:
            resized, core_cx, core_bot = item
            x = int(round(W * 0.5 - core_cx))
            y = int(round(BASELINE - core_bot))
            if y + resized.height > CELL_H:
                y = max(0, CELL_H - resized.height)
            if y < 0:
                y = 0
            canvas.paste(resized, (x, y), resized)
        out_frames.append(canvas)
    return out_frames


def process_anim(
    char_dir: str,
    anim: str,
    src_path: str,
    mode: str,
    target_h: float,
    strip_grid: bool = False,
    strip_debris: bool = True,
    ref_override: float | None = None,
    clones: list[str] | None = None,
) -> tuple[tuple[int, int], list[int]]:
    frames = extract_sheet_8(src_path, mode=mode, strip_grid=strip_grid, strip_debris=strip_debris)
    if strip_debris:
        frames = [strip_detached_edge_debris(f) for f in frames]
    canvases = fit_unclipped_frames(frames, anim, target_h, ref_override=ref_override, max_top_margin=6)

    out_dir = os.path.join(OUT_CHARS, char_dir, anim)
    os.makedirs(out_dir, exist_ok=True)
    for fn in os.listdir(out_dir):
        if fn.endswith(".png"):
            os.remove(os.path.join(out_dir, fn))

    hs: list[int] = []
    for i, c in enumerate(canvases):
        c.save(os.path.join(out_dir, f"{anim}_{i:02d}.png"))
        bb = c.getchannel("A").getbbox()
        hs.append(bb[3] - bb[1] if bb else 0)

    if clones:
        for dst in clones:
            copy_anim(char_dir, anim, dst)

    return canvases[0].size, hs


def despill_borrego_existing(char_dir: str, skip_anims: set[str]) -> int:
    """In-place pink/magenta despill for remaining Borrego base animations."""
    ch_path = os.path.join(OUT_CHARS, char_dir)
    cleaned_files = 0
    for anim in sorted(os.listdir(ch_path)):
        if anim in skip_anims:
            continue
        adir = os.path.join(ch_path, anim)
        if not os.path.isdir(adir):
            continue
        for p in sorted(glob.glob(os.path.join(adir, "*.png"))):
            im = Image.open(p).convert("RGBA")
            arr = np.array(im).copy()
            r = arr[..., 0].astype(np.float32)
            g = arr[..., 1].astype(np.float32)
            b = arr[..., 2].astype(np.float32)
            al = arr[..., 3].astype(np.float32)
            mag = np.minimum(r, b) - g
            mask_kill = (al > 0) & (mag > 38.0) & (r > g + 25.0) & (b > g + 25.0) & (np.abs(r - b) < 100.0)
            mask_tint = (al > 0) & (~mask_kill) & (mag > 8.0) & (r > g + 6.0) & (b > g + 6.0)
            if mask_kill.any() or mask_tint.any():
                al = np.where(mask_kill, 0.0, al)
                r = np.where(mask_tint, np.minimum(r, np.maximum(g + 8.0, r - mag * 0.85)), r)
                b = np.where(mask_tint, np.minimum(b, g + 3.0), b)
                arr[..., 0] = np.clip(r, 0, 255).astype(np.uint8)
                arr[..., 2] = np.clip(b, 0, 255).astype(np.uint8)
                arr[..., 3] = np.clip(al, 0, 255).astype(np.uint8)
                Image.fromarray(arr, "RGBA").save(p)
                cleaned_files += 1
    return cleaned_files


def save_audit_grid(entries: list[tuple[str, str]], out_name: str) -> None:
    row_h = 136
    rows_img: list[Image.Image] = []
    for ch, anim in entries:
        pngs = sorted(glob.glob(os.path.join(OUT_CHARS, ch, anim, "*.png")))
        if not pngs:
            continue
        w0, h0 = Image.open(pngs[0]).size
        col_w = int(round(w0 * (row_h / float(h0))))
        r_img = Image.new("RGBA", (8 * col_w, row_h), (28, 32, 42, 255))
        draw = ImageDraw.Draw(r_img)
        base_y = int(round(BASELINE * (row_h / 512.0)))
        for i, p in enumerate(pngs[:8]):
            im = Image.open(p).convert("RGBA").resize((col_w, row_h), Image.Resampling.LANCZOS)
            r_img.alpha_composite(im, (i * col_w, 0))
            draw.line([(i * col_w, base_y), ((i + 1) * col_w, base_y)], fill=(0, 255, 110, 255), width=1)
            draw.text((i * col_w + 3, 2), f"{ch}/{anim}_{i}", fill=(255, 255, 0, 255))
        rows_img.append(r_img)
    max_w = max(r.width for r in rows_img)
    sheet = Image.new("RGBA", (max_w, len(rows_img) * row_h), (20, 24, 32, 255))
    for i, r_im in enumerate(rows_img):
        sheet.alpha_composite(r_im, (0, i * row_h))
    out_p = os.path.join(AUDIT_DIR, out_name)
    sheet.save(out_p)
    print(f"Saved audit sheet: {out_p}")


def run_batch1_borrego() -> None:
    print("=== BATCH 1: BORREGO & BORREGO_DOMAIN ===")
    v_bor = os.path.join(VIDEOS, "borrego")
    v_thr = os.path.join(VIDEOS, "throww")

    base_targets = [
        ("idle", BORREGO_IDLE, None),
        ("air", resolve_src(v_bor, "Character_performing_flying_kick*967eaedd.jpg"), None),
        ("heavy", resolve_src(v_bor, "Character_sprite_sheet_animation_d6bee8be.jpg"), None),
        ("l2", resolve_src(v_bor, "Man_performing_palm_thrust_anima*6e23003b.jpg"), None),
        ("l3", resolve_src(v_bor, "Character_sprite_sheet_high_kick_eb9a184e.jpg"), None),
        ("hitstun", resolve_src(v_bor, "Character_hitstun_animation_spri*96c518ce.jpg"), None),
        ("sweep", resolve_src(v_bor, "Character_performing_sweep_kick_5874cca5.jpg"), None),
        ("throw", resolve_src(v_thr, "Man_performing_throwing_animatio*6b880763.jpg"), None),
    ]
    processed_base = set()
    for anim, src, clones in base_targets:
        sz, hs = process_anim("borrego", anim, src, mode="borrego", target_h=446.0, clones=clones)
        processed_base.add(anim)
        print(f"  borrego/{anim:10s} -> size={sz} h={min(hs)}..{max(hs)}")
    n_cln = despill_borrego_existing("borrego", processed_base)
    print(f"  borrego remaining animations pink-despilled: {n_cln} PNGs")

    dom_targets = [
        ("idle", resolve_src(v_bor, "Character_fighting_game_sprite_s*a4af78ea.jpg"), None),
        ("walk", resolve_src(v_bor, "Character_walk_cycle_sprite_sheet_39ed5071.jpg"), None),
        ("crouch", resolve_src(v_bor, "Character_sprite_sheet_animation*5e715c9a.jpg"), None),
        ("jump", resolve_src(v_bor, "Angel_character_jump_cycle_sprite_0b0ee99a.jpg"), ["jump_back"]),
        ("jump_fwd", resolve_src(v_bor, "Angel_character_vaulting_animati*fb95e4df.jpg"), None),
        ("l1", resolve_src(v_bor, "Character_animation_sprite_sheet*34b38116.jpg"), None),
        ("l2", resolve_src(v_bor, "Character_sprite_sheet_animation_93876314.jpg"), None),
        ("l3", resolve_src(v_bor, "Angel_character_performing_round*1d3c76e9.jpg"), None),
        ("heavy", resolve_src(v_bor, "Angel_character_fighting_game_sp*541d4ae9.jpg"), None),
        ("sweep", resolve_src(v_bor, "Character_performing_sweep_kick_*80457ee7.jpg"), None),
        ("air", resolve_src(v_bor, "Character_performing_celestial_d*4c4651a9.jpg"), None),
        ("block", resolve_src(v_bor, "Angel_Borrego_defensive_block_an*71424083.jpg"), None),
        ("hitstun", resolve_src(v_bor, "Character_animation_hitstun_spri*9828db85.jpg"), None),
        ("ko", resolve_src(v_bor, "Character_knockout_sprite_sheet_*b47f4a98.jpg"), None),
        ("cast_sudo", resolve_src(v_bor, "Character_sprite_sheet_animation*80d691d5.jpg"), ["cast_code", "coldbrew"]),
        ("espresso", resolve_src(v_bor, "Angel_awakening_sprite_sheet_ani*1ab3ae7a.jpg"), None),
        ("throw", resolve_src(v_thr, "Seraphim_character_picking_up_ob*7945fdc5.jpg"), None),
    ]
    for anim, src, clones in dom_targets:
        sz, hs = process_anim("borrego_domain", anim, src, mode="borrego", target_h=446.0, clones=clones)
        print(f"  borrego_domain/{anim:10s} -> size={sz} h={min(hs)}..{max(hs)} clones={clones}")

    save_audit_grid(
        [
            ("borrego", "idle"),
            ("borrego", "air"),
            ("borrego", "heavy"),
            ("borrego", "l2"),
            ("borrego", "throw"),
            ("borrego_domain", "idle"),
            ("borrego_domain", "air"),
            ("borrego_domain", "heavy"),
            ("borrego_domain", "l1"),
            ("borrego_domain", "l3"),
            ("borrego_domain", "cast_sudo"),
            ("borrego_domain", "espresso"),
        ],
        "borrego_fixed_audit.png",
    )


def run_batch2_carito() -> None:
    print("=== BATCH 2: CARITO & CARITO_DOMAIN ===")
    v_car = os.path.join(VIDEOS, "caro")
    v_thr = os.path.join(VIDEOS, "throww")

    car_base = [
        ("cast_sudo", resolve_src(v_car, "Gemini_Generated_Image_dhywredhywredhyw.jpg"), ["cast_code", "coldbrew"]),
        ("air", resolve_src(v_car, "Gemini_Generated_Image_i1ortbi1ortbi1or.jpg"), None),
        ("l3", resolve_src(v_car, "Gemini_Generated_Image_gr4ms3gr4ms3gr4m.jpg"), None),
        ("heavy", resolve_src(v_car, "Gemini_Generated_Image_4v13za4v13za4v13.jpg"), None),
        ("sweep", resolve_src(v_car, "Gemini_Generated_Image_w70hwnw70hwnw70h.jpg"), None),
    ]
    for anim, src, clones in car_base:
        sz, hs = process_anim("carito", anim, src, mode="standard", target_h=440.0, clones=clones)
        print(f"  carito/{anim:10s} -> size={sz} h={min(hs)}..{max(hs)} clones={clones}")

    car_dom = [
        ("idle", resolve_src(v_car, "Gemini_Generated_Image_tsiujhtsiujhtsiu.jpg"), None),
        ("walk", resolve_src(v_car, "Gemini_Generated_Image_ymi0wmymi0wmymi0.jpg"), None),
        ("crouch", resolve_src(v_car, "Gemini_Generated_Image_rdrslrdrslrdrslr.jpg"), None),
        ("jump", resolve_src(v_car, "Gemini_Generated_Image_k3igthk3igthk3ig.jpg"), None),
        ("jump_fwd", resolve_src(v_car, "Gemini_Generated_Image_ivw3t7ivw3t7ivw3.jpg"), None),
        ("jump_back", resolve_src(v_car, "Gemini_Generated_Image_x6qswvx6qswvx6qs.jpg"), None),
        ("block", resolve_src(v_car, "Gemini_Generated_Image_ik945dik945dik94.jpg"), None),
        ("hitstun", resolve_src(v_car, "Gemini_Generated_Image_okipieokipieokip.jpg"), None),
        ("ko", resolve_src(v_car, "Gemini_Generated_Image_7fzf497fzf497fzf.jpg"), None),
        ("l1", resolve_src(v_car, "Gemini_Generated_Image_g2jkb3g2jkb3g2jk.jpg"), None),
        ("l2", resolve_src(v_car, "Gemini_Generated_Image_di1pj1di1pj1di1p.jpg"), None),
        ("l3", resolve_src(v_car, "Gemini_Generated_Image_b26infb26infb26i.jpg"), ["heavy", "air"]),
        ("sweep", resolve_src(v_car, "Gemini_Generated_Image_neyngsneyngsneyn.jpg"), None),
        ("espresso", resolve_src(v_car, "Gemini_Generated_Image_lystjulystjulyst.jpg"), None),
        ("cast_sudo", resolve_src(v_car, "Gemini_Generated_Image_ivhu89ivhu89ivhu.jpg"), ["cast_code", "coldbrew"]),
        ("throw", resolve_src(v_thr, "Neko_barista_character_sprite_sheet_49c54aee.jpg"), None),
    ]
    for anim, src, clones in car_dom:
        sz, hs = process_anim("carito_domain", anim, src, mode="carito_domain", target_h=450.0, clones=clones)
        print(f"  carito_domain/{anim:10s} -> size={sz} h={min(hs)}..{max(hs)} clones={clones}")

    save_audit_grid(
        [
            ("carito", "cast_sudo"),
            ("carito", "l3"),
            ("carito", "air"),
            ("carito_domain", "idle"),
            ("carito_domain", "walk"),
            ("carito_domain", "cast_sudo"),
            ("carito_domain", "l2"),
            ("carito_domain", "l3"),
            ("carito_domain", "sweep"),
            ("carito_domain", "block"),
        ],
        "carito_fixed_audit.png",
    )

    # Zoomed carito_domain head/ears check on bright magenta to verify zero holes in pink inner ears
    cell = 130
    ear_anims = ["idle", "walk", "cast_sudo", "l2", "l3", "block", "espresso", "throw"]
    ear_sheet = Image.new("RGBA", (4 * cell, len(ear_anims) * cell), (255, 0, 255, 255))
    draw = ImageDraw.Draw(ear_sheet)
    for r_i, anim in enumerate(ear_anims):
        pngs = sorted(glob.glob(os.path.join(OUT_CHARS, "carito_domain", anim, "*.png")))
        for c_i, p in enumerate(pngs[:4]):
            im = Image.open(p).convert("RGBA")
            bb = im.getchannel("A").getbbox()
            if bb:
                x0, y0, x1, y1 = bb
                top = im.crop((x0, y0, x1, min(im.height, y0 + 130)))
                tbb = top.getchannel("A").getbbox()
                if tbb:
                    cx = x0 + (tbb[0] + tbb[2]) // 2
                    cy = y0 + 62
                    crop = im.crop((cx - 60, cy - 60, cx + 60, cy + 60)).resize((cell, cell), Image.Resampling.NEAREST)
                    ear_sheet.alpha_composite(crop, (c_i * cell, r_i * cell))
            draw.text((c_i * cell + 3, r_i * cell + 2), f"{anim}_{c_i}", fill=(255, 255, 0, 255))
    ear_p = os.path.join(AUDIT_DIR, "carito_domain_ears_audit.png")
    ear_sheet.save(ear_p)
    print("Saved audit sheet:", ear_p)


def run_batch3_roster() -> None:
    print("=== BATCH 3: REMAINING ROSTER CLIPS & DEBRIS ===")
    jobs = [
        ("ronald", "cast_sudo", resolve_src(os.path.join(VIDEOS, "nuevos"), "Man_summoning_neon_soundwave_burst_ce34d8d6.jpg"),
         "standard", 442.0, True, ["cast_code", "coldbrew"]),
        ("ronald_domain", "cast_sudo", resolve_src(os.path.join(VIDEOS, "nuevos"), "Disco_dancer_launching_laser_ball_76c3ed3c.jpg"),
         "purple_safe", 440.0, True, ["cast_code", "coldbrew"]),
        ("fabian_domain", "heavy", resolve_src(os.path.join(VIDEOS, "profe fabian"), "Character_fighting_game_sprite_s*90d54ae9.jpg"),
         "crimson_safe", 447.0, False, None),
        ("fabian_domain", "l3", resolve_src(os.path.join(VIDEOS, "profe fabian"), "Character_performing_roundhouse_*7fa63b62.jpg"),
         "crimson_safe", 447.0, False, None),
        ("santiago_domain", "heavy", resolve_src(os.path.join(VIDEOS, "santiago"), "Muscular_character_punching_spri*253c3cd7.jpg"),
         "standard", 450.0, False, None),
        ("santiago_domain", "throw", resolve_src(os.path.join(VIDEOS, "throww"), "Muscular_man_deadlifting_and_thr*3691f2da.jpg"),
         "standard", 450.0, False, None),
        ("david_domain", "idle", resolve_src(os.path.join(VIDEOS, "david nuevos"), "Character_transformation_fightin*dc5c4aeb.jpg"),
         "standard", 460.0, False, None),
        ("david_domain", "espresso", resolve_src(os.path.join(VIDEOS, "david nuevos"), "Biker_roaring_with_hellfire_94844609.jpg"),
         "standard", 460.0, False, None),
        ("david_domain", "l2", resolve_src(os.path.join(VIDEOS, "david nuevos"), "Biker_character_hellfire_cross_p*0260b6d0.jpg"),
         "standard", 460.0, False, None),
        ("profe", "l3", PROFE_L3,
         "standard", 427.0, False, None),
        ("abner_domain", "throw", resolve_src(os.path.join(VIDEOS, "throww"), "Cyber_hacker_lifting_and_throwing_b8caceee.jpg"),
         "purple_safe", 455.0, False, None),
        ("juls", "sweep", resolve_src(os.path.join(VIDEOS, "nuevos"), "Man_performing_sweep_kick_sprite*11cdceb6.jpg"),
         "crimson_safe", 440.0, False, None),
    ]
    for ch, anim, src, mode, th, sgrid, clones in jobs:
        sz, hs = process_anim(ch, anim, src, mode=mode, target_h=th, strip_grid=sgrid, clones=clones)
        print(f"  {ch}/{anim:10s} -> size={sz} h={min(hs)}..{max(hs)} clones={clones}")

    # Clean tiny detached edge stray dots in negro_domain/jump if present
    for p in sorted(glob.glob(os.path.join(OUT_CHARS, "negro_domain", "jump", "*.png"))):
        im = Image.open(p).convert("RGBA")
        arr = np.array(im).copy()
        a = arr[..., 3] > 20
        lbl, n = ndimage.label(a)
        if n > 1:
            sizes = ndimage.sum(a, lbl, range(1, n + 1))
            main_cid = int(np.argmax(sizes)) + 1
            mys, mxs = np.where(lbl == main_cid)
            mx0, mx1 = int(mxs.min()), int(mxs.max())
            changed = False
            for cid, s in enumerate(sizes, 1):
                if cid == main_cid:
                    continue
                _, xs = np.where(lbl == cid)
                if s < 160 and (int(xs.max()) < mx0 - 30 or int(xs.min()) > mx1 + 30):
                    arr[lbl == cid] = 0
                    changed = True
            if changed:
                Image.fromarray(arr, "RGBA").save(p)

    save_audit_grid(
        [(ch, anim) for ch, anim, *_ in jobs],
        "roster_batch3_fixed_audit.png",
    )


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--batch", choices=["1", "2", "3", "all"], default="all")
    args = parser.parse_args()
    os.makedirs(AUDIT_DIR, exist_ok=True)
    if args.batch in ("1", "all"):
        run_batch1_borrego()
    if args.batch in ("2", "all"):
        run_batch2_carito()
    if args.batch in ("3", "all"):
        run_batch3_roster()
    return 0


if __name__ == "__main__":
    sys.exit(main())
