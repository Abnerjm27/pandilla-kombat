"""Installs the 4 parallax layers for El Parcial's domain stage ('Aula 404 · Corte Final').

Uses bright chroma-green (#00FF00) keying with border/arch flood-fill so crimson flames,
gold clockwork, obsidian slate, and dark olive chalkboards remain 100% intact.
"""

from __future__ import annotations

import os
from collections import deque

import numpy as np
from PIL import Image
from scipy import ndimage

PROJECT_ROOT = r"c:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
OUT_STAGE = os.path.join(PROJECT_ROOT, "assets", "stages", "el_parcial_domain")

RAW_SKY = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\aula_404_sky_bg_1796516673565.jpg"
RAW_FAR = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\aula_404_far_bg_landmark_final_1796516711396.jpg"
RAW_MID = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\aula_404_midground_v3_1796516714726.jpg"
RAW_FLOOR = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\aula_404_floor_v2_1796516694943.jpg"


def green_key_rgba(rgb_arr: np.ndarray, clear_enclosed: bool = True) -> np.ndarray:
    """Remove solid #00FF00 chroma green without eating dark-green chalkboards or crimson tones."""
    h, w, _ = rgb_arr.shape
    r = rgb_arr[..., 0].astype(np.float32)
    g = rgb_arr[..., 1].astype(np.float32)
    b = rgb_arr[..., 2].astype(np.float32)

    rb_max = np.maximum(r, b)
    green_excess = g - rb_max

    is_seed = (g > 175.0) & (green_excess > 85.0)
    is_grow = (g > 125.0) & (green_excess > 48.0)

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
    # Seed center column too in case upper/lower edges touch arches
    for y in range(h):
        try_seed(y, w // 2)

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg_mask[ny, nx] and is_grow[ny, nx]:
                bg_mask[ny, nx] = True
                q.append((ny, nx))

    if clear_enclosed:
        pockets = (~bg_mask) & (g > 115.0) & (green_excess > 40.0)
        lbl, n_enc = ndimage.label(pockets)
        if n_enc > 0:
            sizes = ndimage.sum(pockets, lbl, range(1, n_enc + 1))
            for cid in range(1, n_enc + 1):
                if float(sizes[cid - 1]) >= 3.0:
                    bg_mask[lbl == cid] = True

    alpha = np.where(bg_mask, 0, 255).astype(np.uint8)
    # Despill 3px green contour halo cleanly (especially inside intricate clock filigree & flying papers)
    bg_near = ndimage.binary_dilation(bg_mask, iterations=3) & (~bg_mask)
    despill = bg_near & (green_excess > 4.0)

    r_out = r.copy()
    g_out = g.copy()
    b_out = b.copy()
    soft = despill & (green_excess > 28.0)
    alpha[soft] = np.clip(255.0 - (green_excess[soft] - 28.0) * 3.5, 20.0, 220.0).astype(np.uint8)
    g_out[despill] = np.minimum(g_out[despill], 0.55 * r_out[despill] + 0.45 * b_out[despill])

    rgba = np.dstack([
        np.clip(r_out, 0, 255).astype(np.uint8),
        np.clip(g_out, 0, 255).astype(np.uint8),
        np.clip(b_out, 0, 255).astype(np.uint8),
        alpha,
    ])
    return rgba


def pad_center_wide(img_1280: Image.Image, total_w: int = 1640, feather_px: int = 0) -> Image.Image:
    """Place a 1280x720 layer at center of total_w x 720; optionally feather outer vertical borders to transparent sky."""
    if feather_px > 0:
        arr = np.array(img_1280.convert("RGBA"), dtype=np.float32)
        w = arr.shape[1]
        ramp = np.linspace(0.0, 1.0, feather_px, dtype=np.float32)
        ramp = ramp * ramp * (3.0 - 2.0 * ramp)
        arr[:, :feather_px, 3] *= ramp[None, :]
        arr[:, w - feather_px :, 3] *= ramp[::-1][None, :]
        img_1280 = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")
    pad = (total_w - img_1280.width) // 2
    out = Image.new("RGBA", (total_w, img_1280.height), (0, 0, 0, 0))
    out.paste(img_1280, (pad, 0))
    return out


def spread_mid_wings(mid_rgba: Image.Image, total_w: int = 2240, left_x: int = 240, right_x: int = 1360) -> Image.Image:
    """Split 1280x720 mid wings across a 2240x720 canvas and extend pure dark stone masonry outside both chalkboards."""
    h = mid_rgba.height
    left_wing = mid_rgba.crop((0, 0, 640, h))
    right_wing = mid_rgba.crop((640, 0, 1280, h))
    # Sample pure dark-slate stone column patch (no chalkboard, no banner, no desk legs: y=210..500, x=138..178)
    stone_patch = mid_rgba.crop((138, 210, 178, 500))  # 40x290 pure dark slate masonry
    stone_vflip = stone_patch.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    # Build one 40x720 clean vertical stone column strip
    col_strip = Image.new("RGBA", (stone_patch.width, h), (0, 0, 0, 0))
    y = 0
    vstep = 0
    while y < h:
        st = stone_patch if (vstep % 2 == 0) else stone_vflip
        hp = min(st.height, h - y)
        col_strip.paste(st.crop((0, 0, st.width, hp)), (0, y))
        y += hp
        vstep += 1
    col_flip = col_strip.transpose(Image.Transpose.FLIP_LEFT_RIGHT)

    out = Image.new("RGBA", (total_w, h), (0, 0, 0, 0))
    for side_start, side_end in ((0, left_x), (right_x + right_wing.width, total_w)):
        x = side_start
        step = 0
        while x < side_end:
            tile = col_strip if (step % 2 == 0) else col_flip
            w_paste = min(tile.width, side_end - x)
            out.paste(tile.crop((0, 0, w_paste, h)), (x, 0))
            x += w_paste
            step += 1
    out.paste(left_wing, (left_x, 0))
    out.paste(right_wing, (right_x, 0))
    # Paint clean 10px dark-slate trim seam over chalkboard outer cutoff at left_x and right_x+640
    trim_arr = np.array(out)
    trim_col = np.array([28, 33, 40, 255], dtype=np.uint8)
    trim_arr[:, left_x - 5 : left_x + 5] = trim_col
    trim_arr[:, right_x + right_wing.width - 5 : right_x + right_wing.width + 5] = trim_col
    return Image.fromarray(trim_arr, "RGBA")


def main() -> None:
    os.makedirs(OUT_STAGE, exist_ok=True)

    # 1. Sky (1280x720 RGB)
    sky = Image.open(RAW_SKY).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
    sky.save(os.path.join(OUT_STAGE, "sky.png"), "PNG")
    print("Installed sky.png (1280x720)")

    # 2. Far landmark (1640x720 centered with clean open sky margins)
    far_raw = Image.open(RAW_FAR).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
    far_rgba = Image.fromarray(green_key_rgba(np.asarray(far_raw), clear_enclosed=True), "RGBA")
    far_wide = pad_center_wide(far_rgba, total_w=1640, feather_px=0)
    far_wide.save(os.path.join(OUT_STAGE, "far.png"), "PNG")
    print("Installed far.png (1640x720)")

    # 3. Midground arches/desks (2240x720 wide wings + solid outer stone extension, zero difuminado)
    mid_raw = Image.open(RAW_MID).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
    mid_rgba = Image.fromarray(green_key_rgba(np.asarray(mid_raw), clear_enclosed=True), "RGBA")
    mid_wide = spread_mid_wings(mid_rgba, total_w=2240, left_x=240, right_x=1360)
    mid_wide.save(os.path.join(OUT_STAGE, "mid.png"), "PNG")
    print("Installed mid.png (2240x720)")

    # 4. Floor (symmetric crop [175..1105] excluding seam-edge papers -> seamless 1280x720 obsidian/hourglass tiles)
    fl_src = Image.open(RAW_FLOOR).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
    fl_raw = fl_src.crop((175, 0, 1105, 720)).resize((1280, 720), Image.Resampling.LANCZOS)
    fl_rgba = green_key_rgba(np.asarray(fl_raw), clear_enclosed=False)
    opaque_row_frac = (fl_rgba[..., 3] > 20).mean(axis=1)
    floor_rows = np.where(opaque_row_frac > 0.85)[0]
    horizon_y = int(floor_rows[0]) if len(floor_rows) > 0 else 360
    fl_rgba[:horizon_y, :, 3] = 0
    fl_rgba[horizon_y + 2 :, :, 3] = 255
    Image.fromarray(fl_rgba, "RGBA").save(os.path.join(OUT_STAGE, "floor.png"), "PNG")
    print(f"Installed floor.png (1280x720, horizon_y={horizon_y})")


if __name__ == "__main__":
    main()
