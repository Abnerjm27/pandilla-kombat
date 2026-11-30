import os
import colorsys
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

BASE_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
SRC_PATH = os.path.join(BASE_DIR, "assets", "ui", "btn_resetear.png")
OUT_1V1 = os.path.join(BASE_DIR, "assets", "ui", "btn_1v1.png")
OUT_2V2 = os.path.join(BASE_DIR, "assets", "ui", "btn_2v2.png")
FONT_PATH = r"C:\Windows\Fonts\seguibl.ttf"
FALLBACK_FONT = r"C:\Windows\Fonts\ariblk.ttf"


def clean_old_text(arr: np.ndarray) -> np.ndarray:
    out = arr.copy()
    h, w, _ = arr.shape
    r = arr[..., 0].astype(np.int32)
    g = arr[..., 1].astype(np.int32)
    b = arr[..., 2].astype(np.int32)

    xs = np.arange(w)[None, :]
    ys = np.arange(h)[:, None]
    in_roi = (xs >= 232) & (xs <= 710) & (ys >= 98) & (ys <= 198)
    is_white_stroke = (r > 185) & (g > 185) & (b > 175) & ((r - b) < 55)
    is_dark_stroke = (r < 150) & (g < 95) & (b < 50)
    mask = in_roi & (is_white_stroke | is_dark_stroke)

    mask_img = Image.fromarray((mask.astype(np.uint8) * 255), "L").filter(ImageFilter.MaxFilter(7))
    mask = (np.asarray(mask_img) > 0) & (xs >= 228) & (xs <= 716) & (ys >= 92) & (ys <= 206)

    clean_rgb = out[..., :3].astype(np.float32)
    _, xs_all = np.where(mask)
    for x in np.unique(xs_all):
        col_mask = mask[:, x]
        y = 90
        while y <= 208:
            if not col_mask[y]:
                y += 1
                continue
            y_start = y
            while y <= 208 and col_mask[y]:
                y += 1
            y_end = y - 1
            y_top = max(84, y_start - 1)
            y_bot = min(214, y_end + 1)
            c_top = np.median(clean_rgb[max(82, y_top - 2):y_top + 1, x], axis=0)
            c_bot = np.median(clean_rgb[y_bot:min(216, y_bot + 3), x], axis=0)
            span = float(max(1, y_end - y_start + 2))
            for yy in range(y_start, y_end + 1):
                t = (yy - y_start + 1) / span
                out[yy, x, :3] = np.clip(np.round((1.0 - t) * c_top + t * c_bot), 0, 255).astype(np.uint8)
    return out


def recolor_button_body(arr: np.ndarray, target_hue: float, sat_mult: float = 1.0) -> np.ndarray:
    """Recolorea el cuerpo naranja/rojo manteniendo el contorno oscuro y brillos neutros."""
    out = arr.copy()
    h, w, _ = arr.shape
    for y in range(h):
        for x in range(w):
            a = out[y, x, 3]
            if a < 10:
                continue
            r, g, b = out[y, x, 0] / 255.0, out[y, x, 1] / 255.0, out[y, x, 2] / 255.0
            hh, ss, vv = colorsys.rgb_to_hsv(r, g, b)
            # Solo recolorear tonos cálidos saturados del cuerpo del botón
            if ss > 0.25 and (hh < 0.14 or hh > 0.90) and vv > 0.20:
                new_s = min(1.0, ss * sat_mult)
                nr, ng, nb = colorsys.hsv_to_rgb(target_hue, new_s, vv)
                out[y, x, 0] = int(round(nr * 255.0))
                out[y, x, 1] = int(round(ng * 255.0))
                out[y, x, 2] = int(round(nb * 255.0))
    return out


def render_cartoon_text(w: int, h: int, text: str, outline_col: tuple) -> Image.Image:
    ss = 4
    W, H = w * ss, h * ss
    font_file = FONT_PATH if os.path.exists(FONT_PATH) else FALLBACK_FONT

    box_x0, box_x1 = 222 * ss, 728 * ss
    box_y0, box_y1 = 98 * ss, 196 * ss
    target_w = box_x1 - box_x0
    target_h = box_y1 - box_y0

    probe = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    pd = ImageDraw.Draw(probe)
    font_size = 112 * ss
    font = ImageFont.truetype(font_file, font_size)
    while font_size > 40 * ss:
        font = ImageFont.truetype(font_file, font_size)
        bb = pd.textbbox((0, 0), text, font=font, stroke_width=5 * ss)
        if (bb[3] - bb[1]) <= target_h:
            break
        font_size -= 2 * ss

    bb = pd.textbbox((0, 0), text, font=font, stroke_width=5 * ss)
    nat_w = bb[2] - bb[0] + 12 * ss
    nat_h = bb[3] - bb[1] + 16 * ss

    ox = -bb[0] + 6 * ss
    oy = -bb[1] + 4 * ss

    tmp_outline = Image.new("RGBA", (nat_w, nat_h), (0, 0, 0, 0))
    od = ImageDraw.Draw(tmp_outline)
    for dy in range(4 * ss, 0, -2):
        od.text((ox, oy + dy), text, font=font, fill=outline_col, stroke_width=5 * ss, stroke_fill=outline_col)
    od.text((ox, oy), text, font=font, fill=outline_col, stroke_width=5 * ss, stroke_fill=outline_col)

    mask_img = Image.new("L", (nat_w, nat_h), 0)
    md = ImageDraw.Draw(mask_img)
    md.text((ox, oy), text, font=font, fill=255)

    g_arr = np.full((nat_h, nat_w, 4), 255, dtype=np.uint8)
    ys = np.arange(nat_h, dtype=np.float32)[:, None]
    t = np.clip((ys - oy) / float(max(1, target_h)), 0.0, 1.0)
    shade = np.clip(255.0 - 23.0 * np.maximum(0.0, (t - 0.45) / 0.55), 228.0, 255.0).astype(np.uint8)
    g_arr[..., 0] = shade
    g_arr[..., 1] = shade
    g_arr[..., 2] = shade
    g_arr[..., 3] = np.asarray(mask_img)
    fill_img = Image.fromarray(g_arr, "RGBA")

    text_card = Image.alpha_composite(tmp_outline, fill_img)
    if text_card.width > target_w:
        text_card = text_card.resize((target_w, text_card.height), Image.LANCZOS)

    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = box_x0 + (target_w - text_card.width) // 2
    py = box_y0 + (target_h - text_card.height) // 2
    canvas.alpha_composite(text_card, (px, py))
    return canvas.resize((w, h), Image.LANCZOS)


def main() -> None:
    base = Image.open(SRC_PATH).convert("RGBA")
    cleaned_arr = clean_old_text(np.asarray(base))

    # 1 VS 1: Azul eléctrico arcade
    blue_body = Image.fromarray(recolor_button_body(cleaned_arr, target_hue=0.58, sat_mult=1.05), "RGBA")
    im_1v1 = Image.alpha_composite(blue_body, render_cartoon_text(base.width, base.height, "1 VS 1", (14, 34, 86, 255)))
    im_1v1.save(OUT_1V1, "PNG")
    print(f"Saved {OUT_1V1} ({im_1v1.size[0]}x{im_1v1.size[1]})")

    # 2 VS 2 TAG: Verde esmeralda arcade
    green_body = Image.fromarray(recolor_button_body(cleaned_arr, target_hue=0.36, sat_mult=1.08), "RGBA")
    im_2v2 = Image.alpha_composite(green_body, render_cartoon_text(base.width, base.height, "2 VS 2 TAG", (10, 62, 26, 255)))
    im_2v2.save(OUT_2V2, "PNG")
    print(f"Saved {OUT_2V2} ({im_2v2.size[0]}x{im_2v2.size[1]})")


if __name__ == "__main__":
    main()
