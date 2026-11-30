#!/usr/bin/env python3
"""Procesa VFX, proyectiles, auras, escenarios y videos cinemáticos de Carito para Parche Fighter."""

from collections import deque
import glob
import os
import shutil
import subprocess
import sys

import numpy as np
from PIL import Image

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\caro"
PROJECT_ROOT = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"

OUT_VFX = os.path.join(PROJECT_ROOT, "assets", "vfx", "carito")
OUT_CAFE = os.path.join(PROJECT_ROOT, "assets", "stages", "carito_cafe")
OUT_DOMAIN_STAGE = os.path.join(PROJECT_ROOT, "assets", "stages", "carito_domain")


def sample_cell_corners_rgb(cell_rgb: np.ndarray, patch: int = 10) -> np.ndarray:
    """Muestrea las 4 esquinas de una celda y devuelve la mediana RGB del fondo."""
    h, w, _ = cell_rgb.shape
    p = min(patch, h // 4, w // 4)
    corners = np.concatenate(
        [
            cell_rgb[:p, :p].reshape(-1, 3),
            cell_rgb[:p, w - p :].reshape(-1, 3),
            cell_rgb[h - p :, :p].reshape(-1, 3),
            cell_rgb[h - p :, w - p :].reshape(-1, 3),
        ],
        axis=0,
    )
    return np.median(corners, axis=0).astype(np.float32)


def key_pure_magenta_preserve_pink(cell_rgb: np.ndarray) -> np.ndarray:
    """Chroma-key por flood-fill desde los bordes + distancia al magenta puro, preservando destellos rosa."""
    h, w, _ = cell_rgb.shape
    rgb_f = cell_rgb.astype(np.float32)
    bg = sample_cell_corners_rgb(cell_rgb)
    dist = np.linalg.norm(rgb_f - bg[None, None, :], axis=-1)

    r, g, b = rgb_f[..., 0], rgb_f[..., 1], rgb_f[..., 2]
    # Fondo magenta puro: cercano al color de esquina, verde muy bajo y R~B altos
    bg_candidate = (dist < 62.0) & (g < 48.0) & (r > 175.0) & (b > 175.0) & (np.abs(r - b) < 48.0)

    # Flood-fill desde todos los bordes de la celda
    visited = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        if bg_candidate[0, x]:
            visited[0, x] = True
            q.append((0, x))
        if bg_candidate[h - 1, x] and not visited[h - 1, x]:
            visited[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(1, h - 1):
        if bg_candidate[y, 0] and not visited[y, 0]:
            visited[y, 0] = True
            q.append((y, 0))
        if bg_candidate[y, w - 1] and not visited[y, w - 1]:
            visited[y, w - 1] = True
            q.append((y, w - 1))

    while q:
        cy, cx = q.popleft()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx] and bg_candidate[ny, nx]:
                visited[ny, nx] = True
                q.append((ny, nx))

    # También limpiar huecos interiores que sean magenta puro indiscutible
    interior_bg = (dist < 38.0) & (g < 35.0) & (r > 195.0) & (b > 195.0)
    bg_mask = visited | interior_bg

    alpha = np.where(bg_mask, 0.0, 1.0).astype(np.float32)

    # Suavizado en el borde inmediato (1px adyacente al fondo) para evitar dientes de sierra
    dilated_bg = bg_mask.copy()
    dilated_bg[1:, :] |= bg_mask[:-1, :]
    dilated_bg[:-1, :] |= bg_mask[1:, :]
    dilated_bg[:, 1:] |= bg_mask[:, :-1]
    dilated_bg[:, :-1] |= bg_mask[:, 1:]
    fringe = dilated_bg & (~bg_mask)

    fringe_alpha = np.clip((dist - 35.0) / 55.0, 0.0, 1.0)
    # No bajar alpha de píxeles rosa brillante / blanco / dorado en el borde
    bright_keep = (g > 55.0) | ((r > 215.0) & (b < 200.0)) | (np.minimum(r, np.minimum(g, b)) > 160.0)
    alpha = np.where(fringe & (~bright_keep), np.minimum(alpha, fringe_alpha), alpha)

    # Despill sutil únicamente en píxeles de borde semitransparentes
    despill = (alpha > 0.0) & (alpha < 0.85) & (np.minimum(r, b) - g > 30.0) & (g < 45.0)
    clean_r = np.where(despill, np.minimum(r, g + 35.0), r)
    clean_b = np.where(despill, np.minimum(b, g + 35.0), b)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    return out


def key_dark_magenta_base_aura(cell_rgb: np.ndarray) -> np.ndarray:
    """Chroma-key para base_aura (fondo magenta oscuro ~158, 28, 121) conservando dorado/blanco/rosa brillante."""
    h, w, _ = cell_rgb.shape
    rgb_f = cell_rgb.astype(np.float32)
    bg = sample_cell_corners_rgb(cell_rgb)
    dist = np.linalg.norm(rgb_f - bg[None, None, :], axis=-1)

    r, g, b = rgb_f[..., 0], rgb_f[..., 1], rgb_f[..., 2]

    # Rampa por distancia al color de fondo muestreado
    alpha = np.where(
        dist <= 24.0,
        0.0,
        np.where(dist < 54.0, (dist - 24.0) / 30.0, 1.0),
    ).astype(np.float32)

    # Conservación explícita de dorado, blanco y rosa brillante
    is_gold = (r > 155.0) & (g > 95.0) & (r > b + 28.0)
    is_white = np.minimum(r, np.minimum(g, b)) > 165.0
    is_bright_pink = (r > 188.0) & (b > 135.0) & ((g > 55.0) | (r > 218.0))
    keep = is_gold | is_white | is_bright_pink
    alpha = np.where(keep, np.maximum(alpha, np.clip((dist - 16.0) / 22.0, 0.0, 1.0)), alpha)

    # Despill suave en bordes semitransparentes para quitar tinte magenta oscuro
    despill = (alpha > 0.0) & (alpha < 0.75) & (~keep)
    clean_r = np.where(despill, np.clip(r * 0.85 + 20.0, 0, 255), r)
    clean_b = np.where(despill, np.clip(b * 0.85 + 15.0, 0, 255), b)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    return out


def export_vfx_sheet(src_name: str, out_prefix: str, key_fn, size: int = 512) -> None:
    """Extrae 8 celdas (4x2) de un sheet, aplica chroma-key y guarda frames 512x512 con escala uniforme."""
    path = os.path.join(SRC_DIR, src_name)
    src = Image.open(path).convert("RGB")
    arr = np.asarray(src)
    H, W, _ = arr.shape
    rh, cw = H // 2, W // 4

    cells_rgba = []
    bboxes = []
    for i in range(8):
        r, c = divmod(i, 4)
        cell = arr[r * rh : (r + 1) * rh, c * cw : (c + 1) * cw]
        rgba = key_fn(cell)
        cells_rgba.append(rgba)
        ys, xs = np.where(rgba[..., 3] > 20)
        if len(xs) > 0:
            bboxes.append((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))

    # Escala común basada en el bounding box unión de los 8 frames para mantener consistencia de animación
    if bboxes:
        ux0 = min(b[0] for b in bboxes)
        uy0 = min(b[1] for b in bboxes)
        ux1 = max(b[2] for b in bboxes)
        uy1 = max(b[3] for b in bboxes)
        uw, uh = max(1, ux1 - ux0), max(1, uy1 - uy0)
        pad = 24
        sc = min((size - pad) / float(uw), (size - pad) / float(uh))
    else:
        ux0, uy0, uw, uh, sc = 0, 0, cw, rh, 1.0

    nw = max(1, int(round(uw * sc)))
    nh = max(1, int(round(uh * sc)))
    ox = (size - nw) // 2
    oy = (size - nh) // 2

    os.makedirs(OUT_VFX, exist_ok=True)
    for i, rgba in enumerate(cells_rgba):
        crop = Image.fromarray(rgba, "RGBA").crop((ux0, uy0, ux0 + uw, uy0 + uh))
        resized = crop.resize((nw, nh), Image.LANCZOS)
        canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        canvas.alpha_composite(resized, (ox, oy))
        out_path = os.path.join(OUT_VFX, f"{out_prefix}_{i:02d}.png")
        canvas.save(out_path, "PNG")
    print(f"VFX {out_prefix}_00..07.png ({size}x{size}) -> {OUT_VFX}")


def remove_magenta_stage(rgb: np.ndarray) -> np.ndarray:
    """Chroma-key para capas de escenario con fondo #FF00FF."""
    r = rgb[..., 0].astype(np.float32)
    g = rgb[..., 1].astype(np.float32)
    b = rgb[..., 2].astype(np.float32)
    mag_excess = np.minimum(r, b) - g
    alpha = np.where(
        mag_excess > 60.0,
        0.0,
        np.where(mag_excess > 20.0, 1.0 - (mag_excess - 20.0) / 40.0, 1.0),
    )
    out = np.zeros((rgb.shape[0], rgb.shape[1], 4), dtype=np.uint8)
    clean_r = np.where((mag_excess > 5.0) & (alpha > 0.0), np.minimum(r, g + 18.0), r)
    clean_b = np.where((mag_excess > 5.0) & (alpha > 0.0), np.minimum(b, g + 18.0), b)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    return out


def save_sky(src_name: str, out_dir: str) -> None:
    os.makedirs(out_dir, exist_ok=True)
    im = Image.open(os.path.join(SRC_DIR, src_name)).convert("RGB").resize((1600, 900), Image.LANCZOS)
    out_path = os.path.join(out_dir, "sky.jpg")
    im.save(out_path, "JPEG", quality=92)
    print(f"Stage sky -> {out_path}")


def save_stage_rgba(
    src_name: str,
    out_dir: str,
    out_name: str,
    clear_center_range: tuple[int, int] | None = None,
    clear_top_frac: float = 0.0,
    use_pink_safe_key: bool = False,
) -> None:
    os.makedirs(out_dir, exist_ok=True)
    im = Image.open(os.path.join(SRC_DIR, src_name)).convert("RGB").resize((1600, 900), Image.LANCZOS)
    arr = np.asarray(im)
    rgba = key_pure_magenta_preserve_pink(arr) if use_pink_safe_key else remove_magenta_stage(arr)
    if clear_center_range is not None:
        x0, x1 = clear_center_range
        rgba[:, x0:x1, :] = 0
    if clear_top_frac > 0.0:
        cutoff = int(round(900.0 * clear_top_frac))
        rgba[:cutoff, :, :] = 0
    out_path = os.path.join(out_dir, out_name)
    Image.fromarray(rgba, "RGBA").save(out_path, "PNG")
    print(f"Stage {out_name} -> {out_path}")


def save_floor_layer(
    src_name: str,
    out_dir: str,
    top_frac: float = 0.62,
    clear_top_frac: float = 0.0,
    use_pink_safe_key: bool = False,
) -> None:
    os.makedirs(out_dir, exist_ok=True)
    im = Image.open(os.path.join(SRC_DIR, src_name)).convert("RGB").resize((1600, 900), Image.LANCZOS)
    arr = np.asarray(im)
    rgba = key_pure_magenta_preserve_pink(arr) if use_pink_safe_key else remove_magenta_stage(arr)
    if clear_top_frac > 0.0:
        cutoff = int(round(900.0 * clear_top_frac))
        rgba[:cutoff, :, :] = 0
    ys, _ = np.where(rgba[..., 3] > 20)
    out_path = os.path.join(out_dir, "floor.png")
    if len(ys) > 0:
        band = Image.fromarray(rgba, "RGBA").crop((0, int(ys.min()), 1600, 900))
        target_floor_h = int(round(900.0 * (1.0 - top_frac)))
        resized_band = band.resize((1600, target_floor_h), Image.LANCZOS)
        canvas = Image.new("RGBA", (1600, 900), (0, 0, 0, 0))
        canvas.alpha_composite(resized_band, (0, 900 - target_floor_h))
        canvas.save(out_path, "PNG")
    else:
        Image.fromarray(rgba, "RGBA").save(out_path, "PNG")
    print(f"Stage floor.png (top_frac={top_frac:.2f}) -> {out_path}")


def convert_video(src_glob: str, dst_rel: str) -> None:
    ff = shutil.which("ffmpeg")
    if not ff:
        sys.exit("Error: ffmpeg no está en PATH.")
    matches = sorted(glob.glob(os.path.join(SRC_DIR, src_glob)))
    if not matches:
        sys.exit(f"Error: no se encontró video para patrón {src_glob}")
    src = matches[0]
    dst = os.path.join(PROJECT_ROOT, dst_rel)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    vf = "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2:color=black,fps=30"
    cmd = [
        ff, "-y", "-i", src,
        "-vf", vf,
        "-c:v", "libtheora", "-q:v", "8",
        "-c:a", "libvorbis", "-q:a", "5",
        dst,
    ]
    subprocess.run(cmd, check=True)
    print(f"Video -> {dst} (from {os.path.basename(src)})")


def main() -> None:
    # 1. VFX y Proyectiles (8 frames 512x512 RGBA)
    export_vfx_sheet("Gemini_Generated_Image_eehyy8eehyy8eehy.jpg", "michi_trap", key_pure_magenta_preserve_pink, 512)
    export_vfx_sheet("Gemini_Generated_Image_pnhtxppnhtxppnht.jpg", "latte_proj", key_pure_magenta_preserve_pink, 512)
    export_vfx_sheet("Gemini_Generated_Image_fd43rxfd43rxfd43.jpg", "domain_proj", key_pure_magenta_preserve_pink, 512)

    # 2. Auras animadas (8 frames 512x512 RGBA)
    export_vfx_sheet("Gemini_Generated_Image_b26xdbb26xdbb26x.jpg", "base_aura", key_dark_magenta_base_aura, 512)
    export_vfx_sheet("Gemini_Generated_Image_c9m6m4c9m6m4c9m6.jpg", "neko_aura", key_pure_magenta_preserve_pink, 512)

    # 3. Escenario carito_cafe (1600x900)
    save_sky("Gemini_Generated_Image_p9kevzp9kevzp9ke.jpg", OUT_CAFE)
    # Limpiar zona central (50% central x=400..1200; las estanterías quedan intactas a los lados)
    save_stage_rgba("Gemini_Generated_Image_by8qzfby8qzfby8q.jpg", OUT_CAFE, "far.png", clear_center_range=(420, 1135))
    save_stage_rgba("Gemini_Generated_Image_u8gu1ku8gu1ku8gu.jpg", OUT_CAFE, "mid.png")
    save_floor_layer("Gemini_Generated_Image_dw9j6pdw9j6pdw9j.jpg", OUT_CAFE, top_frac=0.62)

    # 4. Escenario carito_domain (1600x900)
    save_sky("Gemini_Generated_Image_efz7kjefz7kjefz7.jpg", OUT_DOMAIN_STAGE)
    save_stage_rgba("Gemini_Generated_Image_fkmr3afkmr3afkmr.jpg", OUT_DOMAIN_STAGE, "far.png", use_pink_safe_key=True)
    save_stage_rgba("Gemini_Generated_Image_6yqpdn6yqpdn6yqp.jpg", OUT_DOMAIN_STAGE, "mid.png", use_pink_safe_key=True)
    # Limpiar 48% superior del reflejo magenta antes de recortar el piso
    save_floor_layer("Gemini_Generated_Image_lqokialqokialqok.jpg", OUT_DOMAIN_STAGE, top_frac=0.64, clear_top_frac=0.48, use_pink_safe_key=True)

    # 5. 3 Videos cinemáticos .ogv (Ogg Theora + Vorbis)
    convert_video("gemini_generated_video_28e4bcba.mp4", os.path.join("assets", "intros", "carito", "intro.ogv"))
    convert_video("*transformation*.mp4", os.path.join("assets", "domains", "carito", "domain.ogv"))
    convert_video("*performing*.mp4", os.path.join("assets", "fatalities", "carito", "fatality.ogv"))


if __name__ == "__main__":
    main()
