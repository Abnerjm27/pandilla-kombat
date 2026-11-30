import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

BASE_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
SRC_PATH = os.path.join(BASE_DIR, "assets", "ui", "btn_resetear.png")
OUT_PATH = os.path.join(BASE_DIR, "assets", "ui", "btn_revancha.png")
FONT_PATH = r"C:\Windows\Fonts\seguibl.ttf"
FALLBACK_FONT = r"C:\Windows\Fonts\ariblk.ttf"


def clean_old_text(arr: np.ndarray) -> np.ndarray:
    out = arr.copy()
    h, w, _ = arr.shape
    r = arr[..., 0].astype(np.int32)
    g = arr[..., 1].astype(np.int32)
    b = arr[..., 2].astype(np.int32)

    # Detectar únicamente los píxeles del texto anterior ("RESETEAR"): blancos/grises claros o contorno marrón oscuro
    xs = np.arange(w)[None, :]
    ys = np.arange(h)[:, None]
    in_roi = (xs >= 232) & (xs <= 710) & (ys >= 98) & (ys <= 198)
    is_white_stroke = (r > 185) & (g > 185) & (b > 175) & ((r - b) < 55)
    is_dark_stroke = (r < 150) & (g < 95) & (b < 50)
    mask = in_roi & (is_white_stroke | is_dark_stroke)

    # Dilatar ligeramente la máscara para cubrir halos anti-aliased de las letras
    mask_img = Image.fromarray((mask.astype(np.uint8) * 255), "L").filter(ImageFilter.MaxFilter(7))
    mask = (np.asarray(mask_img) > 0) & (xs >= 228) & (xs <= 716) & (ys >= 92) & (ys <= 206)

    # Rellenar cada píxel enmascarado interpolando verticalmente desde los píxeles limpios justo arriba y abajo
    clean_rgb = out[..., :3].astype(np.float32)
    ys_all, xs_all = np.where(mask)
    cols_to_fix = np.unique(xs_all)
    for x in cols_to_fix:
        col_mask = mask[:, x]
        # Buscar segmentos contiguos en la columna x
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
            # Promediar 3px arriba y 3px abajo limpios para evitar ruido de puntos aislados
            top_samples = clean_rgb[max(82, y_top - 2):y_top + 1, x]
            bot_samples = clean_rgb[y_bot:min(216, y_bot + 3), x]
            c_top = np.median(top_samples, axis=0)
            c_bot = np.median(bot_samples, axis=0)
            span = float(max(1, y_end - y_start + 2))
            for yy in range(y_start, y_end + 1):
                t = (yy - y_start + 1) / span
                out[yy, x, :3] = np.clip(np.round((1.0 - t) * c_top + t * c_bot), 0, 255).astype(np.uint8)
    return out


def render_cartoon_text(w: int, h: int, text: str) -> Image.Image:
    ss = 4
    W, H = w * ss, h * ss
    font_file = FONT_PATH if os.path.exists(FONT_PATH) else FALLBACK_FONT

    # Renderizar a altura completa (y=102..192 -> ~90px alto) y comprimir horizontalmente si hace falta para empatar estilo arcade
    box_x0, box_x1 = 232 * ss, 718 * ss
    box_y0, box_y1 = 102 * ss, 192 * ss
    target_w = box_x1 - box_x0
    target_h = box_y1 - box_y0

    probe = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    pd = ImageDraw.Draw(probe)
    font_size = 116 * ss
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

    outline_col = (78, 32, 4, 255)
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
    # Encajar ancho si sobresale ligeramente de target_w conservando toda la altura de las letras
    if text_card.width > target_w:
        text_card = text_card.resize((target_w, text_card.height), Image.LANCZOS)

    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = box_x0 + (target_w - text_card.width) // 2
    py = box_y0 + (target_h - text_card.height) // 2
    canvas.alpha_composite(text_card, (px, py))
    return canvas.resize((w, h), Image.LANCZOS)


def main() -> None:
    base = Image.open(SRC_PATH).convert("RGBA")
    arr = np.asarray(base)
    cleaned = Image.fromarray(clean_old_text(arr), "RGBA")
    text_layer = render_cartoon_text(base.width, base.height, "REVANCHA")
    final_im = Image.alpha_composite(cleaned, text_layer)
    final_im.save(OUT_PATH, "PNG")
    print(f"Saved {OUT_PATH} ({final_im.size[0]}x{final_im.size[1]})")


if __name__ == "__main__":
    main()
