"""Procesa una hoja de sprites generada por IA (fondo verde #00FF00):
  1. Corta la cuadrícula en cuadros.
  2. Quita el fondo verde (chroma key + despill) y, opcionalmente, refina con rembg.
  3. Alinea los pies en una línea base común y exporta PNG con alfa + GIF de vista previa.

Uso:
  python tools/process_sheet.py <hoja.jpg> <nombre> <cols> <filas> [--n 10] [--rembg] [--out assets/characters/abner]
"""
import argparse
import os
import sys

import numpy as np
from PIL import Image

CELL = 512
BASELINE = 488


def chroma_alpha(rgb: np.ndarray) -> np.ndarray:
    """Alfa suave: 0 donde el píxel es verde de fondo, 1 en el personaje."""
    r, g, b = [rgb[..., i].astype(np.float32) for i in range(3)]
    dominance = g - np.maximum(r, b)          # cuánto domina el verde
    alpha = 1.0 - np.clip((dominance - 30.0) / 60.0, 0.0, 1.0)
    alpha[(g < 90)] = 1.0                      # verdes oscuros (efectos/contornos) se conservan
    return alpha


def despill(rgb: np.ndarray, alpha: np.ndarray) -> np.ndarray:
    out = rgb.astype(np.float32).copy()
    r, g, b = out[..., 0], out[..., 1], out[..., 2]
    limit = np.maximum(r, b) + 12.0
    edge = (alpha < 0.999) | (g > limit)
    # solo atenuar halos verdes cerca del borde (no el brillo del reloj en el interior)
    near_edge = _dilate(alpha < 0.5, 3) & edge
    out[..., 1] = np.where(near_edge, np.minimum(g, limit), g)
    return out.clip(0, 255).astype(np.uint8)


def _dilate(mask: np.ndarray, it: int) -> np.ndarray:
    m = mask.copy()
    for _ in range(it):
        p = np.pad(m, 1)
        m = (p[1:-1, 1:-1] | p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:])
    return m


def keep_main_blob(alpha: np.ndarray) -> np.ndarray:
    """Elimina motas sueltas pequeñas (ruido JPEG)."""
    mask = alpha > 0.5
    h, w = mask.shape
    seen = np.zeros_like(mask)
    keep = np.zeros_like(mask)
    for y in range(0, h, 2):
        for x in range(0, w, 2):
            if mask[y, x] and not seen[y, x]:
                stack = [(y, x)]
                comp = []
                seen[y, x] = True
                while stack:
                    cy, cx = stack.pop()
                    comp.append((cy, cx))
                    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                            seen[ny, nx] = True
                            stack.append((ny, nx))
                if len(comp) > 400:
                    for cy, cx in comp:
                        keep[cy, cx] = True
    keep = _dilate(keep, 2) & (alpha > 0.0) | keep
    return np.where(keep, alpha, 0.0)


def rembg_alpha(img: Image.Image):
    try:
        from rembg import new_session, remove
    except ImportError:
        return None
    if not hasattr(rembg_alpha, "session"):
        rembg_alpha.session = new_session("isnet-general-use")
    cut = remove(img, session=rembg_alpha.session)
    return np.asarray(cut.split()[-1]).astype(np.float32) / 255.0


def process_cell(cell: Image.Image, use_rembg: bool) -> Image.Image:
    rgb = np.asarray(cell.convert("RGB"))
    alpha = chroma_alpha(rgb)
    if use_rembg:
        ra = rembg_alpha(cell.convert("RGB"))
        if ra is not None:
            # donde rembg está seguro de que es fondo, forzar transparencia
            alpha = np.where(ra < 0.05, np.minimum(alpha, ra), alpha)
    alpha = keep_main_blob(alpha)
    clean = despill(rgb, alpha)
    out = np.dstack([clean, (alpha * 255).astype(np.uint8)])
    return Image.fromarray(out, "RGBA")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("sheet")
    ap.add_argument("name")
    ap.add_argument("cols", type=int)
    ap.add_argument("rows", type=int)
    ap.add_argument("--n", type=int, default=0, help="cuadros reales (si sobran celdas)")
    ap.add_argument("--target-h", type=int, default=0, help="altura fija objetivo (ej. 440) para igualar escala con idle")
    ap.add_argument("--head-w", type=int, default=0, help="ancho de cabeza objetivo (ej. 113) para igualar escala exactamente")
    ap.add_argument("--scale", type=float, default=0.0, help="factor de escala multiplicador directo")
    ap.add_argument("--inset", type=int, default=0, help="margen a recortar en cada celda para evitar líneas divisorias")
    ap.add_argument("--center-y", action="store_true", help="centrar verticalmente (para salto en el aire)")
    ap.add_argument("--rembg", action="store_true")
    ap.add_argument("--out", default=r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\abner")
    a = ap.parse_args()

    sheet = Image.open(a.sheet).convert("RGB")
    W, H = sheet.size
    cw, ch = W // a.cols, H // a.rows
    total = a.n or a.cols * a.rows
    frames = []
    ins = a.inset
    for i in range(total):
        r, c = divmod(i, a.cols)
        x_left = c * cw + ins
        y_top = r * ch + ins
        x_right = (c + 1) * cw - ins
        y_bottom = (r + 1) * ch - ins
        cell = sheet.crop((x_left, y_top, x_right, y_bottom))
        frames.append(process_cell(cell, a.rembg))

    # caja unión horizontal + escala común
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox() for f in frames]
    boxes = [b for b in boxes if b]
    if not boxes:
        print("No se detectó personaje")
        return 1
    x0 = min(b[0] for b in boxes)
    x1 = max(b[2] for b in boxes)
    top = min(b[1] for b in boxes)
    bottoms = [b[3] for b in boxes]
    max_h = max(b[3] for b in boxes) - top
    if a.scale > 0.0:
        scale = a.scale
        print(f"Escala manual directa: {scale:.4f}")
    elif a.head_w > 0:
        hw_list = []
        for f, bb in zip(frames, boxes):
            arr = np.array(f)
            h = bb[3] - bb[1]
            head_slice = arr[bb[1]:bb[1]+int(h*0.22), bb[0]:bb[2], 3]
            if len(head_slice) > 0:
                hw_list.append(max(np.sum(head_slice > 10, axis=1)))
        if hw_list:
            hw_list.sort()
            med_hw = hw_list[len(hw_list) // 2]
            scale = min(float(a.head_w) / max(1, med_hw), (CELL - 24) / max(1, x1 - x0))
            print(f"Escala calibrada por cabeza ({med_hw} -> {a.head_w} px): {scale:.4f}")
        else:
            scale = (CELL - 40) / max(max_h, x1 - x0)
    elif a.target_h > 0:
        heights = sorted(b[3] - b[1] for b in boxes)
        med_h = heights[len(heights) // 2]
        scale = min(float(a.target_h) / max(1, med_h), (CELL - 24) / max(1, x1 - x0))
    else:
        scale = (CELL - 40) / max(max_h, x1 - x0)

    out_dir = os.path.join(a.out, a.name)
    os.makedirs(out_dir, exist_ok=True)
    for old in os.listdir(out_dir):
        if old.startswith(f"{a.name}_") and old.endswith((".png", ".png.import")):
            os.remove(os.path.join(out_dir, old))
    finals = []
    for i, f in enumerate(frames):
        bb = f.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox() or (0, 0, 1, 1)
        crop = f.crop((x0, top, x1, bb[3])) if not a.center_y else f.crop((x0, bb[1], x1, bb[3]))
        nw, nh = max(1, int(crop.width * scale)), max(1, int(crop.height * scale))
        crop = crop.resize((nw, nh), Image.LANCZOS)
        canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        py = (CELL - nh) // 2 if a.center_y else (BASELINE - nh)
        canvas.paste(crop, ((CELL - nw) // 2, py), crop)
        path = os.path.join(out_dir, f"{a.name}_{i:02d}.png")
        canvas.save(path)
        finals.append(canvas)

    # vista previa (GIF sobre fondo gris) y hoja de contacto
    prev = []
    for fr in finals:
        bg = Image.new("RGBA", (CELL, CELL), (70, 70, 80, 255))
        bg.alpha_composite(fr)
        prev.append(bg.convert("P", palette=Image.ADAPTIVE))
    prev[0].save(os.path.join(out_dir, f"{a.name}_preview.gif"), save_all=True,
                 append_images=prev[1:], duration=int(1000 / 14), loop=0)
    contact = Image.new("RGBA", (a.cols * 256, ((total + a.cols - 1) // a.cols) * 256), (70, 70, 80, 255))
    for i, fr in enumerate(finals):
        contact.alpha_composite(fr.resize((256, 256), Image.LANCZOS), ((i % a.cols) * 256, (i // a.cols) * 256))
    contact.save(os.path.join(out_dir, f"{a.name}_contact.png"))
    print(f"OK {total} cuadros -> {out_dir}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
