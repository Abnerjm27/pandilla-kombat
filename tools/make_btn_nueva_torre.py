"""Genera assets/ui/btn_nueva_torre.png manteniendo el estilo cómic-arcade de btn_torre.png."""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

BASE_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
SRC_PATH = os.path.join(BASE_DIR, "assets", "ui", "btn_torre.png")
OUT_PATH = os.path.join(BASE_DIR, "assets", "ui", "btn_nueva_torre.png")
FONT_PATH = r"C:\Windows\Fonts\seguibl.ttf"
FALLBACK_FONT = r"C:\Windows\Fonts\ariblk.ttf"


def clean_old_word(arr: np.ndarray) -> np.ndarray:
    out = arr.copy()
    h, w, _ = arr.shape
    r = arr[..., 0].astype(np.int32)
    g = arr[..., 1].astype(np.int32)
    b = arr[..., 2].astype(np.int32)
    xs = np.arange(w)[None, :]
    ys = np.arange(h)[:, None]

    in_roi = (xs >= 186) & (xs <= 488) & (ys >= 78) & (ys <= 170)
    is_white = (r > 195) & (g > 185) & (b > 195)
    is_dark = (r < 68) & (g < 45) & (b < 80)
    mask = in_roi & (is_white | is_dark)

    mask_img = Image.fromarray((mask.astype(np.uint8) * 255), "L").filter(ImageFilter.MaxFilter(7))
    mask = (np.asarray(mask_img) > 0) & (xs >= 184) & (xs <= 489) & (ys >= 75) & (ys <= 173)

    clean_rgb = out[..., :3].astype(np.float32)
    _, xs_all = np.where(mask)
    for x in np.unique(xs_all):
        col_mask = mask[:, x]
        y = 74
        while y <= 174:
            if not col_mask[y]:
                y += 1
                continue
            y_start = y
            while y <= 174 and col_mask[y]:
                y += 1
            y_end = y - 1
            y_top = max(72, y_start - 1)
            y_bot = min(182, y_end + 1)
            c_top = np.median(clean_rgb[max(70, y_top - 2):y_top + 1, x], axis=0)
            c_bot = np.median(clean_rgb[y_bot:min(185, y_bot + 3), x], axis=0)
            span = float(max(1, y_end - y_start + 2))
            for yy in range(y_start, y_end + 1):
                t = (yy - y_start + 1) / span
                out[yy, x, :3] = np.clip(np.round((1.0 - t) * c_top + t * c_bot), 0, 255).astype(np.uint8)
    return out


def render_two_line_text(w: int, h: int, line1: str, line2: str, outline_col: tuple) -> Image.Image:
    ss = 4
    W, H = w * ss, h * ss
    font_file = FONT_PATH if os.path.exists(FONT_PATH) else FALLBACK_FONT
    probe = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    pd = ImageDraw.Draw(probe)

    box_x0, box_x1 = 192 * ss, 476 * ss
    box_y0, box_y1 = 56 * ss, 188 * ss
    max_w = box_x1 - box_x0
    max_h = box_y1 - box_y0

    font_size = 56 * ss
    stroke_w = 5 * ss
    font = ImageFont.truetype(font_file, font_size)
    while font_size > 24 * ss:
        font = ImageFont.truetype(font_file, font_size)
        b1 = pd.textbbox((0, 0), line1, font=font, stroke_width=stroke_w)
        b2 = pd.textbbox((0, 0), line2, font=font, stroke_width=stroke_w)
        w1, h1 = b1[2] - b1[0], b1[3] - b1[1]
        w2, h2 = b2[2] - b2[0], b2[3] - b2[1]
        if max(w1, w2) <= max_w and (h1 + h2 + 8 * ss) <= max_h:
            break
        font_size -= 2 * ss

    b1 = pd.textbbox((0, 0), line1, font=font, stroke_width=stroke_w)
    b2 = pd.textbbox((0, 0), line2, font=font, stroke_width=stroke_w)
    h1, h2 = b1[3] - b1[1], b2[3] - b2[1]
    gap = 6 * ss
    total_h = h1 + h2 + gap
    cx = (box_x0 + box_x1) // 2
    y1 = (box_y0 + box_y1 - total_h) // 2
    y2 = y1 + h1 + gap

    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    for txt, bbox, yy in [(line1, b1, y1), (line2, b2, y2)]:
        tw = bbox[2] - bbox[0]
        tx = cx - tw // 2 - bbox[0]
        ty = yy - bbox[1]
        for dy in range(4 * ss, 0, -2):
            draw.text((tx, ty + dy), txt, font=font, fill=outline_col, stroke_width=stroke_w, stroke_fill=outline_col)
        draw.text((tx, ty), txt, font=font, fill=outline_col, stroke_width=stroke_w, stroke_fill=outline_col)
        draw.text((tx, ty), txt, font=font, fill=(255, 255, 255, 255))

    return layer.resize((w, h), Image.Resampling.LANCZOS)


def main() -> None:
    src = Image.open(SRC_PATH).convert("RGBA")
    arr = clean_old_word(np.asarray(src))
    base = Image.fromarray(arr, "RGBA")
    w, h = base.size
    txt_layer = render_two_line_text(w, h, "NUEVA", "TORRE", (28, 12, 42, 255))
    out = Image.alpha_composite(base, txt_layer)
    out.save(OUT_PATH)
    print(f"OK -> {OUT_PATH} ({w}x{h})")


if __name__ == "__main__":
    main()
