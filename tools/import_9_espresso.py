"""Importa, limpia fondo #FF00FF, recorta 4x2 y normaliza segun Regla 7 los 9 spritesheets de espresso."""
import math
import os
import sys
from collections import deque
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

sys.path.insert(0, os.path.dirname(__file__))
import audit_character_scale as acs

CHARS_ROOT = acs.CHARS_ROOT
BASELINE = acs.BASELINE
CELL_H = acs.CELL_H
PREVIEW_OUT = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\scratch\new_9_espresso_preview.png"

MAPPINGS = [
    ("fabian", r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\.user_uploaded\media_1796554239058_a80d92c3.jpg"),
    ("negro_domain", r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\.user_uploaded\media_1796554239117_159c76ef.jpg"),
    ("miguel", r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\.user_uploaded\media_1796554239126_f2c718a5.jpg"),
    ("profe_domain", r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\.user_uploaded\media_1796554239142_88300c4f.jpg"),
    ("miguel_domain", r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\.user_uploaded\media_1796554239144_233a8cdc.jpg"),
    ("david", r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\.user_uploaded\media_1796554239150_ec13dbab.jpg"),
    ("david_domain", r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\.user_uploaded\media_1796554239160_f340216c.jpg"),
    ("wilson_domain", r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\.user_uploaded\media_1796554749115_3f069931.jpg"),
    ("abner_domain", r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\.user_uploaded\media_1796554749146_7b0b1b0d.jpg"),
]


def _is_chroma_magenta(rgb: np.ndarray, strict: bool = False) -> np.ndarray:
    r = rgb[:, :, 0].astype(np.int16)
    g = rgb[:, :, 1].astype(np.int16)
    b = rgb[:, :, 2].astype(np.int16)
    if strict:
        # Magenta puro para huecos cerrados internos (piernas/brazos) sin tocar morados de llama
        return (r > 195) & (b > 195) & (g < 95) & (np.abs(r - b) < 55) & ((np.minimum(r, b) - g) > 115)
    # Fondo exterior + bordes comprimidos JPG conectados al exterior
    return (r > 165) & (b > 165) & (g < 130) & (np.abs(r - b) < 70) & ((np.minimum(r, b) - g) > 65)


def remove_magenta_bg(cell_rgb: np.ndarray, char_name: str) -> Image.Image:
    H, W = cell_rgb.shape[:2]
    rgba = np.zeros((H, W, 4), dtype=np.uint8)
    rgba[:, :, :3] = cell_rgb
    rgba[:, :, 3] = 255

    # Para negro_domain (llamas moradas), mantener detector más conservador en el umbral general
    if char_name == "negro_domain":
        r = cell_rgb[:, :, 0].astype(np.int16)
        g = cell_rgb[:, :, 1].astype(np.int16)
        b = cell_rgb[:, :, 2].astype(np.int16)
        cand = (r > 190) & (b > 185) & (g < 105) & (r >= b - 35) & ((np.minimum(r, b) - g) > 95)
    else:
        cand = _is_chroma_magenta(cell_rgb, strict=False)

    # 1) Flood-fill desde todos los bordes de la celda
    bg = np.zeros((H, W), dtype=bool)
    # Semillas en los 4 bordes
    seeds = np.zeros((H, W), dtype=bool)
    seeds[0, :] = cand[0, :]
    seeds[H - 1, :] = cand[H - 1, :]
    seeds[:, 0] = cand[:, 0]
    seeds[:, W - 1] = cand[:, W - 1]
    bg = ndimage.binary_propagation(seeds, mask=cand)

    # 2) También eliminar huecos cerrados internos (entre piernas/brazos/cintura) que sean magenta puro
    inner_magenta = _is_chroma_magenta(cell_rgb, strict=True) & (~bg)
    bg |= inner_magenta

    # 3) Dilatar 1px sobre residuos magenta muy fuertes en la frontera (artefactos JPG)
    edge1 = ndimage.binary_dilation(bg, iterations=1) & (~bg)
    r = rgba[:, :, 0].astype(np.int16)
    g = rgba[:, :, 1].astype(np.int16)
    b = rgba[:, :, 2].astype(np.int16)
    if char_name == "negro_domain":
        jpg_fringe = edge1 & (r > 185) & (b > 180) & (g < 110) & ((np.minimum(r, b) - g) > 85)
    else:
        jpg_fringe = edge1 & (r > 150) & (b > 150) & ((np.minimum(r, b) - g) > 55)
    bg |= jpg_fringe

    rgba[bg, 3] = 0

    # 4) Despill suave en el borde 2px restante donde haya contaminación magenta
    border = ndimage.binary_dilation(bg, iterations=2) & (~bg)
    by, bx = np.where(border)
    for y, x in zip(by, bx):
        rv, gv, bv = int(rgba[y, x, 0]), int(rgba[y, x, 1]), int(rgba[y, x, 2])
        if min(rv, bv) > gv + 25 and abs(rv - bv) < 75:
            # Neutro hacia gris/verde según vecindario o bajar R y B hacia G
            if char_name == "negro_domain" and bv > rv + 25:
                continue  # respetar borde azulado-morado propio de las llamas
            rgba[y, x, 0] = min(rv, int(gv + 18))
            rgba[y, x, 2] = min(bv, int(gv + 18))
            # Suavizar alpha en el borde para antialiasing limpio
            spill = min(rv, bv) - gv
            if spill > 45:
                rgba[y, x, 3] = max(64, int(255 - (spill - 45) * 1.4))

    # 5) Limpiar motitas aisladas de < 8 px en el espacio transparente
    fg = rgba[:, :, 3] > 20
    lbl, n = ndimage.label(fg)
    if n > 0:
        sizes = ndimage.sum(fg, lbl, range(1, n + 1))
        for cid, sz in enumerate(sizes, 1):
            if sz < 8:
                rgba[lbl == cid, 3] = 0

    return Image.fromarray(rgba, "RGBA")


def find_grid_cuts(arr_rgb: np.ndarray) -> tuple[list[int], list[int]]:
    """Encuentra los mejores cortes 4x2 minimizando densidad de píxeles no-magenta cerca de los tercios/medios."""
    H, W = arr_rgb.shape[:2]
    fg = ~_is_chroma_magenta(arr_rgb, strict=False)

    # 1 corte horizontal cerca de 0.5*H
    y_search = range(int(H * 0.43), int(H * 0.57))
    row_dens = fg.sum(axis=1)
    y_mid = min(y_search, key=lambda y: int(row_dens[y]))

    # 3 cortes verticales cerca de 0.25, 0.50, 0.75 * W
    col_dens = fg.sum(axis=0)
    x_cuts = [0]
    for frac in (0.25, 0.50, 0.75):
        xs = range(int(W * (frac - 0.05)), int(W * (frac + 0.05)))
        x_cuts.append(min(xs, key=lambda x: int(col_dens[x])))
    x_cuts.append(W)

    y_cuts = [0, y_mid, H]
    return x_cuts, y_cuts


def process_character(char_name: str, src_path: str) -> tuple[list[Image.Image], str]:
    sheet = np.array(Image.open(src_path).convert("RGB"))
    x_cuts, y_cuts = find_grid_cuts(sheet)

    raw_frames: list[Image.Image] = []
    for r in range(2):
        for c in range(4):
            cell = sheet[y_cuts[r]:y_cuts[r + 1], x_cuts[c]:x_cuts[c + 1]]
            raw_frames.append(remove_magenta_bg(cell, char_name))

    # Quitar motas huérfanas que hayan quedado pegadas al borde superior/inferior por sangrado de otra fila
    cleaned: list[Image.Image] = []
    for fr in raw_frames:
        arr = np.array(fr)
        fg = arr[:, :, 3] > 20
        lbl, n = ndimage.label(ndimage.binary_dilation(fg, iterations=2))
        if n > 1:
            sizes = ndimage.sum(fg, lbl, range(1, n + 1))
            max_s = max(sizes)
            for cid, sz in enumerate(sizes, 1):
                if sz < 120 and sz < max_s * 0.03:
                    ys_c = np.where(lbl == cid)[0]
                    if ys_c.min() <= 3 or ys_c.max() >= arr.shape[0] - 4:
                        arr[lbl == cid, 3] = 0
        cleaned.append(Image.fromarray(arr, "RGBA"))

    # Referencia Regla 7 desde idle_00.png
    idle0_path = os.path.join(CHARS_ROOT, char_name, "idle", "idle_00.png")
    idle0 = Image.open(idle0_path).convert("RGBA")
    idle_bb = acs.mask_bbox(acs.core_body_mask(idle0))
    if idle_bb is None:
        raise RuntimeError(f"Sin idle_bb para {char_name}")
    ref_h = float(idle_bb[3] - idle_bb[1])
    ref_head_y = idle_bb[1]

    f0_core = acs.mask_bbox(acs.core_body_mask(cleaned[0]))
    if f0_core is None:
        raise RuntimeError(f"Frame 00 vacio en {char_name}")
    f0_h = float(f0_core[3] - f0_core[1])
    scale = ref_h / f0_h

    # Asegurar que ningún cuerpo ni aura pierda pies ni se corte por arriba
    raw_full_bbs = [f.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox() for f in cleaned]
    raw_core_bbs = [acs.mask_bbox(acs.core_body_mask(f)) for f in cleaned]

    # Verificar que si hay aura arriba sobre BASELINE, escale limpio sin recortar cuerpo
    for cb in raw_core_bbs:
        if cb is not None and (cb[3] - cb[1]) > 10:
            scale = min(scale, float(BASELINE - 10) / float(cb[3] - cb[1]))

    req_half_w = 256.0
    placed: list[tuple[Image.Image, float, float] | None] = []
    for f, bb, cb in zip(cleaned, raw_full_bbs, raw_core_bbs):
        if bb is None:
            placed.append(None)
            continue
        crop = f.crop(bb)
        nw = max(1, int(round(crop.width * scale)))
        nh = max(1, int(round(crop.height * scale)))
        resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
        if cb is not None:
            cx = ((cb[0] + cb[2]) * 0.5 - bb[0]) * scale
            bot = (cb[3] - bb[1]) * scale
        else:
            cx = nw * 0.5
            bot = float(nh)
        req_half_w = max(req_half_w, cx + 8.0, (nw - cx) + 8.0)
        placed.append((resized, cx, bot))

    w_out = max(512, int(math.ceil((req_half_w * 2.0) / 16.0)) * 16)
    out_dir = os.path.join(CHARS_ROOT, char_name, "espresso")
    os.makedirs(out_dir, exist_ok=True)
    out_frames: list[Image.Image] = []
    for idx, item in enumerate(placed):
        canvas = Image.new("RGBA", (w_out, CELL_H), (0, 0, 0, 0))
        if item is not None:
            resized, cx, bot = item
            x = int(round(w_out * 0.5 - cx))
            # Mantener pies en BASELINE=488; solo subir ligeramente si punta de aura excede y=0
            y = int(round(BASELINE - bot))
            if y < 2:
                y = 2
            if y + resized.height > CELL_H:
                y = max(2, CELL_H - resized.height)
            canvas.paste(resized, (x, y), resized)
        canvas.save(os.path.join(out_dir, f"espresso_{idx:02d}.png"))
        out_frames.append(canvas)

    info = f"scale={scale:.3f} W={w_out} ref_h={ref_h:.0f}(head={ref_head_y}) f0_raw_h={f0_h:.0f}"
    return out_frames, info


def build_preview(results: list[tuple[str, list[Image.Image]]]) -> None:
    cols, rows = 3, 3
    cw, ch = 260, 280
    sheet = Image.new("RGBA", (cols * cw, rows * ch), (22, 24, 34, 255))
    draw = ImageDraw.Draw(sheet)
    v_sc = (ch - 26) / float(CELL_H)
    green_y = int(round(BASELINE * v_sc))

    for idx, (char_name, frames) in enumerate(results):
        r, c = idx // cols, idx % cols
        x0, y0 = c * cw, r * ch
        # Mostrar frame pico 04
        fr = frames[4]
        nw = int(round(fr.width * v_sc))
        nh = int(round(fr.height * v_sc))
        rim = fr.resize((nw, nh), Image.Resampling.LANCZOS)
        if nw > cw - 8:
            cx0 = (nw - (cw - 8)) // 2
            rim = rim.crop((cx0, 0, cx0 + cw - 8, nh))
            px = 4
        else:
            px = (cw - nw) // 2
        sheet.paste(rim, (x0 + px, y0), rim)

        # Línea roja HEAD_TOP_Y desde idle_00 y verde BASELINE
        idle0 = Image.open(os.path.join(CHARS_ROOT, char_name, "idle", "idle_00.png")).convert("RGBA")
        ibb = acs.mask_bbox(acs.core_body_mask(idle0))
        if ibb:
            ry = int(round(ibb[1] * v_sc))
            draw.line((x0, y0 + ry, x0 + cw - 1, y0 + ry), fill=(255, 70, 70, 210), width=1)
        draw.line((x0, y0 + green_y, x0 + cw - 1, y0 + green_y), fill=(70, 255, 130, 210), width=1)
        draw.rectangle((x0, y0, x0 + cw - 1, y0 + ch - 1), outline=(70, 82, 104, 255))
        draw.text((x0 + 8, y0 + ch - 20), f"{char_name} (f04, {fr.width}x{fr.height})", fill=(225, 240, 255, 255))

    os.makedirs(os.path.dirname(PREVIEW_OUT), exist_ok=True)
    sheet.save(PREVIEW_OUT)
    print(f"Preview guardado en {PREVIEW_OUT}")


def main() -> None:
    results = []
    for char_name, src in MAPPINGS:
        frames, info = process_character(char_name, src)
        print(f"OK {char_name:15s} -> {info}")
        results.append((char_name, frames))
    build_preview(results)


if __name__ == "__main__":
    main()
