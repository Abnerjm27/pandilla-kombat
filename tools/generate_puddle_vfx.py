import os
import numpy as np
from PIL import Image, ImageDraw

BASE_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
OUT_PATH = os.path.join(BASE_DIR, "assets", "vfx", "coldbrew_puddle.png")
os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)


def make_puddle(w: int = 320, h: int = 96) -> Image.Image:
    ss = 4
    W, H = w * ss, h * ss
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # Silueta orgánica de charco compuesto (lóbulo principal + salpicaduras laterales)
    lobes = [
        [28 * ss, 18 * ss, 292 * ss, 86 * ss],
        [8 * ss, 34 * ss, 88 * ss, 76 * ss],
        [232 * ss, 32 * ss, 312 * ss, 74 * ss],
        [105 * ss, 12 * ss, 215 * ss, 46 * ss],
    ]
    # 1. Contorno negro cartoon grueso
    pad = 5 * ss
    for bx in lobes:
        d.ellipse([bx[0] - pad, bx[1] - pad, bx[2] + pad, bx[3] + pad], fill=(12, 8, 20, 245))
    # 2. Borde helado azul cian
    pad2 = 2 * ss
    for bx in lobes:
        d.ellipse([bx[0] - pad2, bx[1] - pad2, bx[2] + pad2, bx[3] + pad2], fill=(76, 201, 240, 245))
    # 3. Café Cold Brew oscuro
    for bx in lobes:
        d.ellipse(bx, fill=(52, 26, 11, 245))
    # 4. Remolino crema/caramelo interior
    d.ellipse([52 * ss, 28 * ss, 268 * ss, 76 * ss], fill=(92, 49, 22, 235))
    d.ellipse([84 * ss, 36 * ss, 226 * ss, 68 * ss], fill=(145, 86, 40, 180))

    # 5. Cubitos de hielo estilo cartoon flotando
    cubes = [
        (82 * ss, 36 * ss, 24 * ss, 18 * ss, -0.18),
        (152 * ss, 44 * ss, 28 * ss, 20 * ss, 0.14),
        (220 * ss, 34 * ss, 22 * ss, 16 * ss, -0.10),
    ]
    for cx, cy, cw, ch, ang in cubes:
        cube = Image.new("RGBA", (cw + 12 * ss, ch + 12 * ss), (0, 0, 0, 0))
        cd = ImageDraw.Draw(cube)
        cd.rounded_rectangle([2 * ss, 2 * ss, cw + 6 * ss, ch + 6 * ss], radius=4 * ss,
                             fill=(182, 240, 255, 220), outline=(22, 95, 130, 240), width=2 * ss)
        cd.rounded_rectangle([5 * ss, 4 * ss, cw + 2 * ss, int(ch * 0.48) + 4 * ss], radius=2 * ss,
                             fill=(255, 255, 255, 190))
        rot_c = cube.rotate(np.degrees(ang), resample=Image.BICUBIC, expand=True)
        img.alpha_composite(rot_c, (cx - rot_c.width // 2, cy - rot_c.height // 2))

    # 6. Reflejos brillantes blancos en el charco y gotas escarchadas
    d.ellipse([66 * ss, 24 * ss, 114 * ss, 31 * ss], fill=(235, 250, 255, 195))
    d.ellipse([246 * ss, 54 * ss, 274 * ss, 60 * ss], fill=(220, 245, 255, 160))

    return img.resize((w, h), Image.LANCZOS)


if __name__ == "__main__":
    puddle = make_puddle()
    puddle.save(OUT_PATH, "PNG")
    print(f"Saved {OUT_PATH} ({puddle.size[0]}x{puddle.size[1]})")
