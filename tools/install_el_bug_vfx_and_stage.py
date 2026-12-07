"""Install El Bug's Domain Stage ('Kernel Panic 0x00'), Rule-6 2D Auras, and VFX assets.

Processes:
- assets/stages/el_bug_domain/{sky,far,mid,floor}.png using clean #FF6600 orange chroma key.
- assets/vfx/el_bug/aura_00..07.png and aura_domain_00..07.png (512x512 RGBA, Rule-6 hollow center).
- assets/vfx/el_bug/null_cube_00..07.png (256x256), fatal_window_00..07.png (320x320), memory_leak_00..07.png (320x320).
"""

from __future__ import annotations

import math
import os
from collections import deque

import numpy as np
from PIL import Image
from scipy import ndimage

PROJECT_ROOT = r"c:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
ARTIFACT_DIR = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd"
OUT_STAGE = os.path.join(PROJECT_ROOT, "assets", "stages", "el_bug_domain")
OUT_VFX = os.path.join(PROJECT_ROOT, "assets", "vfx", "el_bug")

RAW_SKY = os.path.join(ARTIFACT_DIR, "el_bug_domain_raw_sky_1796593064829.jpg")
RAW_FAR = os.path.join(ARTIFACT_DIR, "raw_far_1796593065373.jpg")
RAW_MID = os.path.join(ARTIFACT_DIR, "raw_mid_1796593068397.jpg")
RAW_FLOOR = os.path.join(ARTIFACT_DIR, "raw_floor_1796593070269.jpg")

RAW_AURA_BASE = os.path.join(ARTIFACT_DIR, "el_bug_raw_aura_base_1796593070891.jpg")
RAW_AURA_DOM = os.path.join(ARTIFACT_DIR, "raw_aura_domain_1796593066843.jpg")
RAW_NULL_CUBE = os.path.join(ARTIFACT_DIR, "raw_null_cube_1796593078530.jpg")
RAW_FATAL_WIN = os.path.join(ARTIFACT_DIR, "raw_fatal_window_1796593083332.jpg")
RAW_MEM_LEAK = os.path.join(ARTIFACT_DIR, "raw_memory_leak_1796593085368.jpg")


def orange_key_rgba(rgb_arr: np.ndarray, clear_enclosed: bool = True) -> np.ndarray:
    """Remove solid #FF6600 chroma orange while keeping blue BSOD, green neon, and magenta intact."""
    h, w, _ = rgb_arr.shape
    r = rgb_arr[..., 0].astype(np.float32)
    g = rgb_arr[..., 1].astype(np.float32)
    b = rgb_arr[..., 2].astype(np.float32)

    is_seed = (r > 195.0) & (g > 60.0) & (g < 155.0) & (b < 48.0) & ((r - b) > 155.0)
    is_grow = (r > 150.0) & (g > 45.0) & (g < 165.0) & (b < 68.0) & ((r - b) > 105.0)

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
    for y in range(h // 2):
        try_seed(y, w // 2)

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg_mask[ny, nx] and is_grow[ny, nx]:
                bg_mask[ny, nx] = True
                q.append((ny, nx))

    if clear_enclosed:
        pockets = (~bg_mask) & (r > 180.0) & (g > 55.0) & (g < 155.0) & (b < 48.0) & ((r - b) > 140.0)
        lbl, n_enc = ndimage.label(pockets)
        if n_enc > 0:
            sizes = ndimage.sum(pockets, lbl, range(1, n_enc + 1))
            for cid in range(1, n_enc + 1):
                if float(sizes[cid - 1]) >= 4.0:
                    bg_mask[lbl == cid] = True

    alpha = np.where(bg_mask, 0, 255).astype(np.uint8)
    bg_near = ndimage.binary_dilation(bg_mask, iterations=3) & (~bg_mask)
    orange_excess = r - np.maximum(b, g)
    despill = bg_near & ((r - b) > 45.0) & (g < 165.0)

    r_out = r.copy()
    g_out = g.copy()
    b_out = b.copy()
    soft = despill & ((r - b) > 85.0)
    alpha[soft] = np.clip(255.0 - ((r[soft] - b[soft]) - 85.0) * 2.2, 16.0, 220.0).astype(np.uint8)
    r_out[despill] = np.minimum(r_out[despill], np.maximum(b_out[despill], g_out[despill]) + 14.0)
    g_out[despill] = np.minimum(g_out[despill], b_out[despill] + 35.0)

    return np.dstack([
        np.clip(r_out, 0, 255).astype(np.uint8),
        np.clip(g_out, 0, 255).astype(np.uint8),
        np.clip(b_out, 0, 255).astype(np.uint8),
        alpha,
    ])


def install_stage() -> None:
    os.makedirs(OUT_STAGE, exist_ok=True)
    Image.open(RAW_SKY).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS).save(
        os.path.join(OUT_STAGE, "sky.png")
    )

    specs = [
        (RAW_FAR, "far.png", (1640, 720)),
        (RAW_MID, "mid.png", (2240, 720)),
        (RAW_FLOOR, "floor.png", (1280, 720)),
    ]
    for src, dst_name, target_size in specs:
        arr = np.array(Image.open(src).convert("RGB"))
        rgba = orange_key_rgba(arr, clear_enclosed=True)
        Image.fromarray(rgba, "RGBA").resize(target_size, Image.Resampling.LANCZOS).save(
            os.path.join(OUT_STAGE, dst_name)
        )
    print("Stage layers installed in", OUT_STAGE)


def black_key_rgba(cell: Image.Image, thresh_min: float = 16.0) -> Image.Image:
    arr = np.array(cell.convert("RGB"), dtype=np.float32)
    lum = np.max(arr, axis=2)
    min_c = np.min(arr, axis=2)
    bg_lum = float(np.percentile(lum, 25))
    thresh = max(thresh_min, bg_lum + 11.0)
    alpha = np.clip((lum - thresh) / 78.0, 0.0, 1.0)
    gray_noise = (lum < thresh + 14.0) & ((lum - min_c) < 16.0)
    alpha[gray_noise] = 0.0
    alpha = np.power(alpha, 0.80)
    denom = np.maximum(alpha[:, :, None], 0.08)
    rgb = np.clip(arr / denom * np.minimum(alpha[:, :, None] * 1.15 + 0.15, 1.0), 0.0, 255.0)
    return Image.fromarray(np.dstack([rgb, alpha * 255.0]).astype(np.uint8), mode="RGBA")


def split_grid(sheet: Image.Image, cols: int, rows: int, trim_px: int = 4) -> list[Image.Image]:
    w, h = sheet.size
    cw = w / cols
    ch = h / rows
    out: list[Image.Image] = []
    for r in range(rows):
        for c in range(cols):
            x0 = int(round(c * cw)) + trim_px
            y0 = int(round(r * ch)) + trim_px
            x1 = int(round((c + 1) * cw)) - trim_px
            y1 = int(round((r + 1) * ch)) - trim_px
            out.append(sheet.crop((x0, y0, x1, y1)))
    return out


def feather_bottom(rgba: Image.Image, fade_rows: int = 24) -> Image.Image:
    arr = np.array(rgba, dtype=np.float32)
    ys = np.where(arr[:, :, 3] > 25)[0]
    if len(ys) == 0:
        return rgba
    bot = int(ys.max())
    top_fade = max(0, bot - fade_rows + 1)
    for y in range(top_fade, bot + 1):
        t = (bot - y) / float(max(1, fade_rows - 1))
        arr[y, :, 3] *= np.clip(0.15 + 0.85 * t, 0.0, 1.0)
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def wave_glitch_aura(rgba: Image.Image, frame_idx: int) -> Image.Image:
    """Apply smooth vertical energy sway + subtle glitch flicker so Rule 6 MOTION >= 55."""
    arr = np.array(rgba)
    h, w, _ = arr.shape
    ys_all = np.arange(h, dtype=np.float32)
    phase = frame_idx * (2.0 * math.pi / 8.0)
    bot_t = np.clip((h - ys_all) / max(1.0, float(h)), 0.0, 1.0)
    dx = (np.sin(ys_all * 0.065 + phase) * 16.0 + math.cos(phase * 2.0) * 7.0) * bot_t
    out = np.zeros_like(arr)
    for y in range(h):
        sh = int(round(dx[y]))
        if sh == 0:
            out[y] = arr[y]
        elif 0 < sh < w:
            out[y, sh:] = arr[y, : w - sh]
        elif sh < 0 and -sh < w:
            out[y, : w + sh] = arr[y, -sh:]
    return Image.fromarray(out, "RGBA")


def build_base_aura() -> None:
    """Compose 8 hollow-center 512x512 Rule-6 frames from the 8x2 glitch pillar sheet."""
    sheet = Image.open(RAW_AURA_BASE).convert("RGB")
    pillars = [black_key_rgba(c, 18.0) for c in split_grid(sheet, 8, 2, trim_px=4)]
    # Pick high-energy distinct pillars (indices 1..7 & 9..15)
    pool = [pillars[i] for i in (1, 2, 3, 4, 5, 6, 7, 9, 10, 11, 12, 13, 14, 15)]
    for i in range(8):
        left_p = pool[i % len(pool)]
        right_p = pool[(i + 5) % len(pool)].transpose(Image.Transpose.FLIP_LEFT_RIGHT)

        def crop_fit(img: Image.Image) -> Image.Image:
            arr = np.array(img)
            ys, xs = np.where(arr[:, :, 3] > 20)
            if len(ys) == 0:
                return img
            sub = img.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
            sub = feather_bottom(sub, 28)
            th = 365
            tw = max(1, int(round(sub.width * (th / float(sub.height)))))
            return sub.resize((tw, th), Image.Resampling.LANCZOS)

        lp = crop_fit(left_p)
        rp = crop_fit(right_p)
        canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        # Left flank anchored near x=95..165, Right flank near x=345..415 => center 180..330 hollow!
        lx = max(78, min(145 - lp.width // 2, 165 - lp.width))
        rx = min(512 - 78 - rp.width, max(367 - rp.width // 2, 347))
        ly = 490 - lp.height
        ry = 490 - rp.height
        canvas.alpha_composite(lp, (lx, ly))
        canvas.alpha_composite(rp, (rx, ry))
        canvas = wave_glitch_aura(canvas, i)
        # Guarantee zero border clipping and anchored bottom line
        arr = np.array(canvas)
        arr[:4, :, :] = 0
        arr[:, :4, :] = 0
        arr[:, -4:, :] = 0
        Image.fromarray(arr, "RGBA").save(os.path.join(OUT_VFX, f"aura_{i:02d}.png"))


def build_domain_aura() -> None:
    """Install 8 Rule-6 domain aura frames from the twin-pillar 4x2 sheet."""
    sheet = Image.open(RAW_AURA_DOM).convert("RGB")
    cells = [black_key_rgba(c, 18.0) for c in split_grid(sheet, 4, 2, trim_px=6)]
    # Frames 2..7 have rich twin flames without tiny startup wisps
    order = [2, 3, 4, 5, 6, 7, 4, 5]
    for i, idx in enumerate(order):
        fr = cells[idx]
        arr = np.array(fr)
        ys, xs = np.where(arr[:, :, 3] > 22)
        sub = fr.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
        sub = feather_bottom(sub, 26)
        # Fit comfortably inside [x: 78..434, y: 80..490] -> headroom >= 80, side_clip == 0
        scale = min(344.0 / max(1, sub.width), 395.0 / max(1, sub.height))
        nw = max(1, int(round(sub.width * scale)))
        nh = max(1, int(round(sub.height * scale)))
        sub_r = sub.resize((nw, nh), Image.Resampling.LANCZOS)
        canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        canvas.alpha_composite(sub_r, ((512 - nw) // 2, 490 - nh))
        canvas = wave_glitch_aura(canvas, i + 2)
        out_arr = np.array(canvas)
        out_arr[:4, :, :] = 0
        out_arr[:, :4, :] = 0
        out_arr[:, -4:, :] = 0
        Image.fromarray(out_arr, "RGBA").save(os.path.join(OUT_VFX, f"aura_domain_{i:02d}.png"))


def install_vfx_sheet(raw_path: str, prefix: str, target_sz: int, order: list[int] | None = None, bob: bool = False) -> None:
    sheet = Image.open(raw_path).convert("RGB")
    cells = [black_key_rgba(c, 16.0) for c in split_grid(sheet, 4, 2, trim_px=6)]
    seq = order if order is not None else list(range(8))
    # Compute shared bounding box across chosen frames for steady scale
    bboxes = []
    for idx in seq:
        arr = np.array(cells[idx])
        ys, xs = np.where(arr[:, :, 3] > 20)
        if len(ys):
            bboxes.append((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    max_w = max(b[2] - b[0] for b in bboxes)
    max_h = max(b[3] - b[1] for b in bboxes)
    inner = int(target_sz * 0.86)
    scale = min(inner / max(1, max_w), inner / max(1, max_h))

    for i, idx in enumerate(seq):
        fr = cells[idx]
        arr = np.array(fr)
        ys, xs = np.where(arr[:, :, 3] > 20)
        sub = fr.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
        nw = max(1, int(round(sub.width * scale)))
        nh = max(1, int(round(sub.height * scale)))
        sub_r = sub.resize((nw, nh), Image.Resampling.LANCZOS)
        canvas = Image.new("RGBA", (target_sz, target_sz), (0, 0, 0, 0))
        dy = int(round(math.sin(i * math.pi / 4.0) * 5.0)) if bob else 0
        ox = (target_sz - nw) // 2
        oy = max(2, min(target_sz - nh - 2, (target_sz - nh) // 2 + dy))
        canvas.alpha_composite(sub_r, (ox, oy))
        canvas.save(os.path.join(OUT_VFX, f"{prefix}_{i:02d}.png"))


def main() -> None:
    os.makedirs(OUT_VFX, exist_ok=True)
    install_stage()
    build_base_aura()
    build_domain_aura()
    install_vfx_sheet(RAW_NULL_CUBE, "null_cube", 256, bob=True)
    # Frame 7 of raw_fatal_window lost its magenta outer ring -> reuse frame 3 to keep all 8 clean
    install_vfx_sheet(RAW_FATAL_WIN, "fatal_window", 320, order=[0, 1, 2, 3, 4, 5, 6, 3], bob=False)
    install_vfx_sheet(RAW_MEM_LEAK, "memory_leak", 320, bob=False)
    print("All El Bug stage, aura, and VFX sprites installed in", OUT_VFX)


if __name__ == "__main__":
    main()
