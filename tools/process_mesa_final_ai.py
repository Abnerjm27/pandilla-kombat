"""Procesa las capas generadas por IA (Nano Banana) con fondo verde #00FF00 para el escenario Mesa Final:
- Usa flood-fill desde los bordes exteriores y huecos superiores para quitar únicamente el fondo #00FF00,
  protegiendo verdes internos (como el tapete esmeralda del casino en floor.png).
- Redimensiona a 1376x768 manteniendo las proporciones de campus_cafe/root_access.

Uso:
  python tools/process_mesa_final_ai.py --mid <ruta> --floor <ruta> --fg <ruta>
"""
import argparse
import os
import sys
from collections import deque
import numpy as np
from PIL import Image

OUT_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\stages\mesa_final"
TARGET_W, TARGET_H = 1376, 768


def remove_green_bg_flood(img_path: str, out_path: str, is_floor: bool = False) -> None:
    im = Image.open(img_path).convert("RGB").resize((TARGET_W, TARGET_H), Image.LANCZOS)
    rgb = np.asarray(im)
    h, w, _ = rgb.shape
    r, g, b = rgb[..., 0].astype(np.int32), rgb[..., 1].astype(np.int32), rgb[..., 2].astype(np.int32)
    is_green = (g - np.maximum(r, b) > 30) & (g > 85)

    bg = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        if is_green[0, x]:
            bg[0, x] = True
            q.append((0, x))
        if not is_floor and is_green[h - 1, x]:
            bg[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(h):
        if is_green[y, 0] and not bg[y, 0]:
            bg[y, 0] = True
            q.append((y, 0))
        if is_green[y, w - 1] and not bg[y, w - 1]:
            bg[y, w - 1] = True
            q.append((y, w - 1))

    # También sembrar puntos interiores que sean verde chroma puro (g > 200, r < 60, b < 60)
    # para limpiar huecos cerrados (ej. entre columnas o arcos en mid.png)
    if not is_floor:
        pure_chroma = (g > 190) & (r < 65) & (b < 65)
        ys_c, xs_c = np.where(pure_chroma & (~bg))
        for cy, cx in zip(ys_c[::4], xs_c[::4]):
            if not bg[cy, cx]:
                bg[cy, cx] = True
                q.append((int(cy), int(cx)))

    while q:
        cy, cx = q.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx] and is_green[ny, nx]:
                bg[ny, nx] = True
                q.append((ny, nx))

    alpha = np.where(bg, 0, 255).astype(np.uint8)
    p = np.pad(bg, 1, constant_values=True)
    near_bg = (~bg) & (p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:])
    out_rgb = rgb.copy()
    limit = np.maximum(rgb[..., 0], rgb[..., 2]).astype(np.int32) + 8
    out_rgb[..., 1] = np.where(near_bg, np.minimum(rgb[..., 1], limit), rgb[..., 1]).astype(np.uint8)
    alpha = np.where(near_bg & (g - np.maximum(r, b) > 18), 128, alpha)

    Image.fromarray(np.dstack([out_rgb, alpha]), "RGBA").save(out_path, "PNG")
    print(f"Processed {out_path} (opaque fraction: {(alpha > 20).mean():.3f})")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--mid", default="")
    ap.add_argument("--floor", default="")
    ap.add_argument("--fg", default="")
    args = ap.parse_args()

    os.makedirs(OUT_DIR, exist_ok=True)
    if args.mid and os.path.exists(args.mid):
        remove_green_bg_flood(args.mid, os.path.join(OUT_DIR, "mid.png"), is_floor=False)
    if args.floor and os.path.exists(args.floor):
        remove_green_bg_flood(args.floor, os.path.join(OUT_DIR, "floor.png"), is_floor=True)
    if args.fg and os.path.exists(args.fg):
        remove_green_bg_flood(args.fg, os.path.join(OUT_DIR, "fg.png"), is_floor=False)
    return 0


if __name__ == "__main__":
    sys.exit(main())
