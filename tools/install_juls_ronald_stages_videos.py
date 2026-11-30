#!/usr/bin/env python3
"""Procesa escenarios de 4 capas (1600x900) y videos cinemáticos .ogv (1280x720, 30fps) para Juls y Ronald."""

from collections import deque
import glob
import os
import shutil
import subprocess
import sys

import numpy as np
from PIL import Image

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\nuevos"
PROJECT_ROOT = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"


def resolve_src(pattern: str) -> str:
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        sys.exit(f"Error: no se encontró archivo para patrón '{pattern}' en {SRC_DIR}")
    return matches[0]


def sample_top_magenta_rgb(rgb: np.ndarray, patch: int = 10) -> np.ndarray:
    """Muestrea esquinas superiores (donde siempre está el fondo magenta) y devuelve la mediana RGB."""
    h, w, _ = rgb.shape
    p = min(patch, h // 4, w // 4)
    corners = np.concatenate(
        [
            rgb[:p, :p].reshape(-1, 3),
            rgb[:p, w - p :].reshape(-1, 3),
        ],
        axis=0,
    )
    med = np.median(corners, axis=0).astype(np.float32)
    # Fallback a magenta puro si alguna esquina superior no fuera magenta
    if med[1] > 60.0 or med[0] < 160.0 or med[2] < 160.0:
        return np.array([252.0, 2.0, 249.0], dtype=np.float32)
    return med


def key_pure_magenta_preserve_pink(rgb: np.ndarray) -> np.ndarray:
    """Chroma-key por flood-fill desde los bordes + limpieza de huecos magenta, preservando neón/rosa."""
    h, w, _ = rgb.shape
    rgb_f = rgb.astype(np.float32)
    bg = sample_top_magenta_rgb(rgb)
    dist = np.linalg.norm(rgb_f - bg[None, None, :], axis=-1)

    r, g, b = rgb_f[..., 0], rgb_f[..., 1], rgb_f[..., 2]
    bg_candidate = (dist < 62.0) & (g < 48.0) & (r > 175.0) & (b > 175.0) & (np.abs(r - b) < 48.0)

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

    interior_bg = (dist < 42.0) & (g < 38.0) & (r > 190.0) & (b > 190.0)
    bg_mask = visited | interior_bg

    alpha = np.where(bg_mask, 0.0, 1.0).astype(np.float32)

    # Suavizado en el borde inmediato (1px adyacente al fondo)
    dilated_bg = bg_mask.copy()
    dilated_bg[1:, :] |= bg_mask[:-1, :]
    dilated_bg[:-1, :] |= bg_mask[1:, :]
    dilated_bg[:, 1:] |= bg_mask[:, :-1]
    dilated_bg[:, :-1] |= bg_mask[:, 1:]
    fringe = dilated_bg & (~bg_mask)

    fringe_alpha = np.clip((dist - 35.0) / 55.0, 0.0, 1.0)
    bright_keep = (g > 55.0) | ((r > 215.0) & (b < 200.0)) | (np.minimum(r, np.minimum(g, b)) > 160.0)
    alpha = np.where(fringe & (~bright_keep), np.minimum(alpha, fringe_alpha), alpha)

    despill = (alpha > 0.0) & (alpha < 0.85) & (np.minimum(r, b) - g > 30.0) & (g < 45.0)
    clean_r = np.where(despill, np.minimum(r, g + 35.0), r)
    clean_b = np.where(despill, np.minimum(b, g + 35.0), b)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    return out


def save_sky(src_pattern: str, out_dir: str) -> str:
    os.makedirs(out_dir, exist_ok=True)
    src_path = resolve_src(src_pattern)
    im = Image.open(src_path).convert("RGB").resize((1600, 900), Image.LANCZOS)
    out_path = os.path.join(out_dir, "sky.jpg")
    im.save(out_path, "JPEG", quality=92)
    print(f"Stage sky.jpg -> {out_path} (from {os.path.basename(src_path)})")
    return out_path


def save_stage_rgba(src_pattern: str, out_dir: str, out_name: str) -> str:
    os.makedirs(out_dir, exist_ok=True)
    src_path = resolve_src(src_pattern)
    im = Image.open(src_path).convert("RGB").resize((1600, 900), Image.LANCZOS)
    rgba = key_pure_magenta_preserve_pink(np.asarray(im))
    out_path = os.path.join(out_dir, out_name)
    Image.fromarray(rgba, "RGBA").save(out_path, "PNG")
    print(f"Stage {out_name} -> {out_path} (from {os.path.basename(src_path)})")
    return out_path


def save_floor_layer(src_pattern: str, out_dir: str, top_frac: float = 0.62) -> str:
    os.makedirs(out_dir, exist_ok=True)
    src_path = resolve_src(src_pattern)
    im = Image.open(src_path).convert("RGB").resize((1600, 900), Image.LANCZOS)
    rgba = key_pure_magenta_preserve_pink(np.asarray(im))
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
    print(f"Stage floor.png (top_frac={top_frac:.2f}) -> {out_path} (from {os.path.basename(src_path)})")
    return out_path


def convert_video(src_pattern: str, dst_rel: str) -> str:
    ff = shutil.which("ffmpeg")
    if not ff:
        sys.exit("Error: ffmpeg no está en PATH.")
    src_path = resolve_src(src_pattern)
    dst_path = os.path.join(PROJECT_ROOT, dst_rel)
    os.makedirs(os.path.dirname(dst_path), exist_ok=True)
    vf = "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2:color=black,fps=30"
    cmd = [
        ff, "-y", "-loglevel", "error", "-i", src_path,
        "-vf", vf,
        "-c:v", "libtheora", "-q:v", "8",
        "-c:a", "libvorbis", "-q:a", "5",
        dst_path,
    ]
    subprocess.run(cmd, check=True)
    print(f"Video -> {dst_path} (from {os.path.basename(src_path)})")
    return dst_path


def main() -> None:
    stages = {
        "juls_campus": {
            "sky": "University_campus_courtyard_at_*da4983d3.jpg",
            "far": "Fighting_game_background_prop_layer_fb3e3c90.jpg",
            "mid": "Fighting_game_prop_layer_background_2ed4bef9.jpg",
            "floor": "Fighting_game_courtyard_floor_strip_ce634cc7.jpg",
        },
        "ronald_studio": {
            "sky": "Urban_street_dance_studio_interior_97e64162.jpg",
            "far": "Fighting_game_parallax_prop_layer_e5b8ca6e.jpg",
            "mid": "Fighting_game_background_props_*4728aed4.jpg",
            "floor": "Wooden_floor_perspective_strip_6f09df29.jpg",
        },
        "ronald_domain": {
            "sky": "Neon_disco_ball_in_space_5ceebf92.jpg",
            "far": "Neon_music_elements_floating_on_7436fd5d.jpg",
            "mid": "Neon_pillars_and_laser_projectors_67e19841.jpg",
            "floor": "Glowing_checkerboard_dance_floor*3b5c7f3f.jpg",
        },
    }

    for stage_name, files in stages.items():
        out_dir = os.path.join(PROJECT_ROOT, "assets", "stages", stage_name)
        save_sky(files["sky"], out_dir)
        save_stage_rgba(files["far"], out_dir, "far.png")
        save_stage_rgba(files["mid"], out_dir, "mid.png")
        save_floor_layer(files["floor"], out_dir, top_frac=0.62)

    videos = [
        ("Man_shuffles_playing_cards_266bd9b6_1080p.mp4", os.path.join("assets", "intros", "juls", "intro.ogv")),
        ("Man_transforming_and_fighting_ce653b11_1080p.mp4", os.path.join("assets", "domains", "juls", "domain.ogv")),
        ("Character_unleashing_finishing_*8d8d467d_1080p.mp4", os.path.join("assets", "fatalities", "juls", "fatality.ogv")),
        ("Dancer_posing_in_dance_studio_4614d151_1080p.mp4", os.path.join("assets", "intros", "ronald", "intro.ogv")),
        ("Character_transformation_and_fig*cdf60ce5_1080p.mp4", os.path.join("assets", "domains", "ronald", "domain.ogv")),
        ("Dancer_defeats_opponent_in_match_b1f5d312_1080p.mp4", os.path.join("assets", "fatalities", "ronald", "fatality.ogv")),
    ]

    for src_pat, dst_rel in videos:
        convert_video(src_pat, dst_rel)


if __name__ == "__main__":
    main()
