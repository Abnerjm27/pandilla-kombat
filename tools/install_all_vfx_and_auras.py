"""Procesa e instala las 6 Auras de 8 frames y 11 Objetos/Trampas/Proyectiles animados (17 sheets = 136 PNGs)."""

import os
import numpy as np
from PIL import Image
from scipy import ndimage

SRC = r"C:\Users\abner\Desktop\juegos hechos\videos\objetos y auras"
PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VFX_ROOT = os.path.join(PROJ, "assets", "vfx")

SHEETS = [
    # (archivo, subcarpeta, prefijo, has_grid_lines, per_cell_bg_sample, is_aura)
    ("Gemini_Generated_Image_11man211man211ma.jpg", "abner", "code_proj", True, False, False),
    ("Gemini_Generated_Image_98m23098m23098m2.jpg", "abner", "coldbrew", False, False, False),
    ("Gemini_Generated_Image_fmgigxfmgigxfmgi.jpg", "abner", "aura", False, False, True),
    ("Gemini_Generated_Image_9rcct49rcct49rcc.jpg", "cards", "card_trap", False, False, False),
    ("Gemini_Generated_Image_rpcma4rpcma4rpcm.jpg", "cards", "aura", False, False, True),
    ("Gemini_Generated_Image_aldo5aaldo5aaldo.jpg", "moto", "chip_mine", False, False, False),
    ("Gemini_Generated_Image_niqt35niqt35niqt.jpg", "moto", "aura", False, False, True),
    ("Gemini_Generated_Image_bfjsf6bfjsf6bfjs.jpg", "eloquence", "speech_proj", True, False, False),
    ("Gemini_Generated_Image_k26ibpk26ibpk26i.jpg", "eloquence", "amor_trap", True, False, False),
    ("Gemini_Generated_Image_chdy9jchdy9jchdy.jpg", "eloquence", "aura", False, False, True),
    ("Gemini_Generated_Image_7ysn3w7ysn3w7ysn.jpg", "stress", "ball", False, False, False),
    ("Gemini_Generated_Image_pu7beupu7beupu7b.jpg", "stress", "redcard_trap", False, True, False),
    ("Gemini_Generated_Image_cijmpecijmpecijm.jpg", "cetina", "bottle", True, False, False),
    ("Gemini_Generated_Image_db0ya2db0ya2db0y.jpg", "cetina", "visto", False, False, False),
    ("Gemini_Generated_Image_rl1mmqrl1mmqrl1m.jpg", "cetina", "aura", False, False, True),
    ("Gemini_Generated_Image_35cz7w35cz7w35cz.jpg", "profe", "quiz_trap", False, False, False),
    ("Gemini_Generated_Image_sos82qsos82qsos8.jpg", "profe", "aura", True, False, True),
]


def extract_cell_rgba(cell_rgb: np.ndarray, sample_corners: bool = False) -> np.ndarray:
    h, w = cell_rgb.shape[:2]
    arr = cell_rgb.astype(np.int32)
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]

    if sample_corners:
        # Muestrear color de fondo de las 4 esquinas de la celda (soporta tonos distintos como pu7b)
        corners = np.concatenate([
            arr[0:6, 0:6].reshape(-1, 3),
            arr[0:6, -6:].reshape(-1, 3),
            arr[-6:, 0:6].reshape(-1, 3),
            arr[-6:, -6:].reshape(-1, 3),
        ], axis=0)
        bg_col = np.median(corners, axis=0)
        dist = np.sqrt(np.sum((arr - bg_col) ** 2, axis=2))
        is_bg = (dist < 42.0) | ((r > 130) & (b > 110) & (g < 85) & ((r - g) > 45) & ((b - g) > 35))
    else:
        # Magenta #FF00FF estándar + bordes comprimidos JPEG
        is_bg = (
            ((r > 155) & (b > 140) & (g < 105) & ((r - g) > 45) & ((b - g) > 35))
            | ((r > 180) & (b > 170) & (g < 130))
        )

    # Flood-fill desde los 4 bordes de la celda para no tocar detalles internos
    labeled, _ = ndimage.label(is_bg)
    border_labels = set()
    border_labels.update(labeled[0, :].tolist())
    border_labels.update(labeled[-1, :].tolist())
    border_labels.update(labeled[:, 0].tolist())
    border_labels.update(labeled[:, -1].tolist())
    border_labels.discard(0)

    bg_mask = np.isin(labeled, list(border_labels))

    # También limpiar islotes internos de magenta puro
    pure_mag = (r > 200) & (b > 185) & (g < 65)
    bg_mask = bg_mask | pure_mag

    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[:, :, :3] = cell_rgb
    rgba[:, :, 3] = np.where(bg_mask, 0, 255).astype(np.uint8)

    # Despill de halos magenta en píxeles semiborde adyacentes al fondo
    dilated_bg = ndimage.binary_dilation(bg_mask, iterations=2)
    halo = dilated_bg & (~bg_mask) & (r > 130) & (b > 120) & (g < 95) & ((r - g) > 35)
    rgba[halo, 3] = 0
    return rgba


def process_sheet(fn: str, subdir: str, prefix: str, has_grid: bool, sample_corners: bool, is_aura: bool) -> None:
    fp = os.path.join(SRC, fn)
    im = Image.open(fp).convert("RGB")
    arr = np.array(im)
    H, W = arr.shape[:2]
    cw, ch = W // 4, H // 2
    pad = 10 if has_grid else 3

    crops = []
    for row in range(2):
        for col in range(4):
            y0 = row * ch + pad
            y1 = (row + 1) * ch - pad
            x0 = col * cw + pad
            x1 = (col + 1) * cw - pad
            cell = arr[y0:y1, x0:x1]
            rgba = extract_cell_rgba(cell, sample_corners=sample_corners)
            # Limpiar motas diminutas aisladas (<10 px)
            alpha = rgba[:, :, 3] > 0
            lbl, n_comp = ndimage.label(alpha)
            if n_comp > 1:
                counts = np.bincount(lbl.ravel())
                keep = counts >= 10
                keep[0] = False
                rgba[~keep[lbl]] = [0, 0, 0, 0]
            crops.append(Image.fromarray(rgba))

    # Calcular bounding box global para escala uniforme entre los 8 frames
    bboxes = [c.getbbox() for c in crops]
    valid_boxes = [b for b in bboxes if b is not None]
    max_bw = max((b[2] - b[0]) for b in valid_boxes) if valid_boxes else 1
    max_bh = max((b[3] - b[1]) for b in valid_boxes) if valid_boxes else 1

    target_size = 460.0 if is_aura else 440.0
    scale = min(target_size / float(max_bw), target_size / float(max_bh))

    out_dir = os.path.join(VFX_ROOT, subdir)
    os.makedirs(out_dir, exist_ok=True)

    for i, c in enumerate(crops):
        canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        bb = c.getbbox()
        if bb is not None:
            cropped = c.crop(bb)
            nw = max(1, int(round(cropped.width * scale)))
            nh = max(1, int(round(cropped.height * scale)))
            resized = cropped.resize((nw, nh), Image.Resampling.LANCZOS)
            ox = (512 - nw) // 2
            oy = (512 - 24 - nh) if is_aura else ((512 - nh) // 2)
            canvas.paste(resized, (ox, oy), resized)
        out_p = os.path.join(out_dir, f"{prefix}_{i:02d}.png")
        canvas.save(out_p)
    print(f"OK {subdir}/{prefix}_00..07.png (scale={scale:.3f}, max={max_bw}x{max_bh})")


def main() -> None:
    for item in SHEETS:
        process_sheet(*item)
    print("\nALL 17 SHEETS (136 PNGs) INSTALLED CLEANLY!")


if __name__ == "__main__":
    main()
