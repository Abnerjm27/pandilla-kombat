"""Install regenerated Nano Banana 3 native-alpha floor traps and 14 personalized teleport VFX bursts.

Slices 4x2 grids uniformly into centered RGBA frames (preserving natural
expansion/dissipation across frames 0..7 without blowing up small spark frames).
"""

from __future__ import annotations

import os
import sys

import numpy as np
from PIL import Image

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
VFX_ROOT = os.path.join(PROJECT_ROOT, "assets", "vfx")
SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\trampas y teletrasportes"

TRAPS: list[tuple[str, str, int, str]] = [
    ("fabian", "var_trap", 320, "Gemini_Generated_Image_gjl19qgjl19qgjl1.png"),
    ("sergio", "synth_trap", 320, "Gemini_Generated_Image_qcis3fqcis3fqcis.png"),
    ("profe", "quiz_trap", 512, "Gemini_Generated_Image_3lhsj43lhsj43lhs.png"),
    ("borrego", "halo_trap", 320, "Gemini_Generated_Image_wfyrtbwfyrtbwfyr.png"),
]

TELEPORTS: list[tuple[str, str]] = [
    ("cetina", "Gemini_Generated_Image_gfdxlmgfdxlmgfdx.png"),
    ("profe", "Gemini_Generated_Image_7i928q7i928q7i92.png"),
    ("carito", "Gemini_Generated_Image_bt093obt093obt09.png"),
    ("ronald", "Gemini_Generated_Image_snil17snil17snil.png"),
    ("fabian", "Gemini_Generated_Image_j0ug8dj0ug8dj0ug.png"),
    ("santiago", "Gemini_Generated_Image_85v3dv85v3dv85v3.png"),
    ("borrego", "Gemini_Generated_Image_91jrcv91jrcv91jr.png"),
    ("wilson", "Gemini_Generated_Image_14a414a414a414a4.png"),
    ("sergio", "Gemini_Generated_Image_ieyzo3ieyzo3ieyz.png"),
    ("miss_english", "Gemini_Generated_Image_hefd47hefd47hefd.png"),
    ("rrota", "Gemini_Generated_Image_5x3fgm5x3fgm5x3f.png"),
    ("el_parcial", "Gemini_Generated_Image_skvkvoskvkvoskvk.png"),
    ("el_bug", "Gemini_Generated_Image_4nb9w34nb9w34nb9.png"),
    ("entrega_final", "Gemini_Generated_Image_3xmnib3xmnib3xmn.png"),
]


def slice_4x2_uniform(raw_path: str, out_size: int, bottom_pad: int = 0) -> list[Image.Image]:
    """Slice a 4x2 native-alpha sheet into 8 centered out_size x out_size frames."""
    im = Image.open(raw_path).convert("RGBA")
    arr = np.asarray(im).copy()
    arr[arr[..., 3] < 6, 3] = 0
    im = Image.fromarray(arr, "RGBA")

    w, h = im.size
    cw = w / 4.0
    rh = h / 2.0

    # Fit the largest cell dimension cleanly into out_size with ~6% margin
    scale = min((out_size * 0.94) / cw, (out_size * 0.94) / rh)
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(rh * scale)))

    frames: list[Image.Image] = []
    for idx in range(8):
        r, c = divmod(idx, 4)
        x0 = int(round(c * cw))
        y0 = int(round(r * rh))
        x1 = int(round((c + 1) * cw))
        y1 = int(round((r + 1) * rh))
        cell = im.crop((x0, y0, x1, y1)).resize((nw, nh), Image.Resampling.LANCZOS)
        canvas = Image.new("RGBA", (out_size, out_size), (0, 0, 0, 0))
        px = (out_size - nw) // 2
        py = (out_size - nh - bottom_pad) if bottom_pad > 0 else (out_size - nh) // 2
        canvas.alpha_composite(cell, (px, max(0, py)))
        frames.append(canvas)
    return frames


def install_set(out_dir: str, prefix: str, src_name: str, out_size: int, bottom_pad: int = 0) -> None:
    src_path = os.path.join(SRC_DIR, src_name)
    if not os.path.exists(src_path):
        raise FileNotFoundError(f"Missing {src_path}")
    os.makedirs(out_dir, exist_ok=True)
    for fname in os.listdir(out_dir):
        if fname.startswith(f"{prefix}_") and fname.endswith(".png"):
            os.remove(os.path.join(out_dir, fname))
    frames = slice_4x2_uniform(src_path, out_size, bottom_pad=bottom_pad)
    for i, fr in enumerate(frames):
        fr.save(os.path.join(out_dir, f"{prefix}_{i:02d}.png"))
    print(f"Installed {prefix}_00..07.png ({out_size}x{out_size}) -> {os.path.relpath(out_dir, PROJECT_ROOT)}")


def main() -> None:
    print("=== Installing Traps ===")
    for folder, prefix, size, fname in TRAPS:
        install_set(os.path.join(VFX_ROOT, folder), prefix, fname, size, bottom_pad=10)

    print("\n=== Installing Teleports ===")
    for key, fname in TELEPORTS:
        install_set(os.path.join(VFX_ROOT, "teleports", key), "tp", fname, 320, bottom_pad=0)


if __name__ == "__main__":
    main()
