"""Remove leftover chroma magenta from throwable cafe_chair prop and ronald_studio/mid.png."""

from __future__ import annotations

import glob
import os

import numpy as np
from PIL import Image
from scipy import ndimage

PROJECT_ROOT = r"c:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
CHAIR_DIR = os.path.join(PROJECT_ROOT, "assets", "props", "cafe_chair")
DISCO_MID = os.path.join(PROJECT_ROOT, "assets", "stages", "ronald_studio", "mid.png")


def clean_chair_png(path: str) -> int:
    img = Image.open(path).convert("RGBA")
    arr = np.array(img, dtype=np.float32)
    r, g, b, a = arr[..., 0], arr[..., 1], arr[..., 2], arr[..., 3]
    mag_excess = np.minimum(r, b) - g
    # Bright/medium chroma magenta pockets inside backrest, under-seat ring, and leg contour
    is_mag = (a > 12.0) & (r > 105.0) & (b > 105.0) & (mag_excess > 26.0) & (np.abs(r - b) < 95.0)
    # Also remove very bright nearly-white inner core enclosed inside magenta glow rings
    # by dilating magenta pockets inside interior bounds and removing isolated bright blobs surrounded by magenta
    mag_hole_lbl, n_mag = ndimage.label(is_mag)
    arr_u8 = np.array(img, dtype=np.uint8)
    removed = int(is_mag.sum())
    if removed == 0:
        return 0
    # Clear chroma magenta pixels
    a_out = a.copy()
    a_out[is_mag] = 0.0
    # Any tiny white spec surrounded by cleared magenta inside the chair rings
    bright_spec = (a_out > 12.0) & (r > 205.0) & (g > 180.0) & (b > 195.0)
    lbl_s, n_s = ndimage.label(bright_spec)
    dil_mag = ndimage.binary_dilation(is_mag, iterations=3)
    for sid in range(1, n_s + 1):
        m = lbl_s == sid
        if int(m.sum()) < 25000 and bool((m & dil_mag).any()):
            a_out[m] = 0.0
            is_mag |= m

    # 2px contour despill on remaining chair outline/legs
    near = ndimage.binary_dilation(is_mag, iterations=2) & (a_out > 12.0) & (~is_mag)
    desp = near & (mag_excess > 6.0)
    r_out, g_out, b_out = r.copy(), g.copy(), b.copy()
    r_out[desp] = np.minimum(r_out[desp], g_out[desp] + 10.0)
    b_out[desp] = np.minimum(b_out[desp], g_out[desp] + 10.0)
    soft = desp & (mag_excess > 18.0)
    a_out[soft] = np.minimum(a_out[soft], np.clip(255.0 - (mag_excess[soft] - 18.0) * 5.0, 40.0, 220.0))

    rgba = np.dstack([
        np.clip(r_out, 0, 255).astype(np.uint8),
        np.clip(g_out, 0, 255).astype(np.uint8),
        np.clip(b_out, 0, 255).astype(np.uint8),
        np.clip(a_out, 0, 255).astype(np.uint8),
    ])
    Image.fromarray(rgba, "RGBA").save(path, "PNG")
    return removed


def clean_disco_mid(path: str) -> int:
    img = Image.open(path).convert("RGBA")
    arr = np.array(img, dtype=np.float32)
    h, w, _ = arr.shape
    r, g, b, a = arr[..., 0], arr[..., 1], arr[..., 2], arr[..., 3]
    mag_excess = np.minimum(r, b) - g

    # Preserve bright cyan neon tubes (g>150 & b>165), warm yellow/orange neon (r>190 & g>140 & b<145), white cores
    is_cyan_neon = (g > 145.0) & (b > 160.0) & (g > r * 0.85)
    is_yellow_neon = (r > 185.0) & (g > 135.0) & (b < r - 35.0)
    is_white_core = (r > 215.0) & (g > 205.0) & (b > 205.0) & (mag_excess < 18.0)
    keep_neon = is_cyan_neon | is_yellow_neon | is_white_core

    # 1) Remove large bright magenta/pink halo behind the right neon lamp (x > 62% width, high B & R vs G)
    #    and purple-magenta ground shadow wedges under boombox & bench (bottom band y > 58% height)
    yy, xx = np.mgrid[0:h, 0:w]
    right_lamp_zone = (xx > int(w * 0.60)) & (yy > int(h * 0.36)) & (yy < int(h * 0.68))
    halo_mag = right_lamp_zone & (a > 10.0) & (~keep_neon) & (mag_excess > 24.0) & (b > g + 30.0) & (r > g + 25.0)

    # Also ground shadow wedges under boombox & bench (dark/medium purple-magenta flat mats at y > 58% height)
    floor_shadow_zone = yy > int(h * 0.58)
    shadow_mag = floor_shadow_zone & (a > 10.0) & (~keep_neon) & (mag_excess > 20.0) & (b > r * 0.72) & (b > g + 22.0)

    # Flood-grow connected pink halo/shadow regions cleanly without entering jacket red (where r >> b)
    seed_remove = halo_mag | shadow_mag
    grow_cand = (a > 10.0) & (~keep_neon) & (mag_excess > 16.0) & (b > g + 16.0) & (b >= r * 0.68)
    lbl, n_comp = ndimage.label(grow_cand)
    to_remove = np.zeros_like(seed_remove)
    for cid in range(1, n_comp + 1):
        m = lbl == cid
        if bool((m & seed_remove).any()) and float(m.sum()) >= 12.0:
            to_remove |= m

    # Despill 2px contour around removed magenta onto neon tubes / bench / jacket
    a_out = a.copy()
    a_out[to_remove] = 0.0
    near = ndimage.binary_dilation(to_remove, iterations=2) & (a_out > 10.0) & (~to_remove) & (~keep_neon)
    desp = near & (mag_excess > 8.0)
    r_out, g_out, b_out = r.copy(), g.copy(), b.copy()
    r_out[desp] = np.minimum(r_out[desp], g_out[desp] + 14.0)
    b_out[desp] = np.minimum(b_out[desp], g_out[desp] + 14.0)

    rgba = np.dstack([
        np.clip(r_out, 0, 255).astype(np.uint8),
        np.clip(g_out, 0, 255).astype(np.uint8),
        np.clip(b_out, 0, 255).astype(np.uint8),
        np.clip(a_out, 0, 255).astype(np.uint8),
    ])
    Image.fromarray(rgba, "RGBA").save(path, "PNG")
    return int(to_remove.sum())


def main() -> None:
    total_chair = 0
    for fp in sorted(glob.glob(os.path.join(CHAIR_DIR, "*.png"))):
        n = clean_chair_png(fp)
        total_chair += 1
        print(f"Cleaned chair {os.path.basename(fp)}: removed {n} magenta px")
    n_disco = clean_disco_mid(DISCO_MID)
    print(f"Cleaned disco mid.png ({total_chair} chair frames done): removed {n_disco} magenta px")


if __name__ == "__main__":
    main()
