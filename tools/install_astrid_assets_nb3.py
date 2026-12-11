"""Install Astrid's 2D aura, VFX sheets, Domain stage layers, and .ogv videos."""

from __future__ import annotations

import glob
import os
import shutil
import subprocess
import sys

import numpy as np
from PIL import Image

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(PROJECT_ROOT, "tools"))

from install_fabian_domain_nb3 import extract_sheet_native_alpha

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\astrid"


def resolve_src(pattern: str) -> str:
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def fit_aura_frame(frame: Image.Image, size: int = 512, margin_frac: float = 0.16, baseline: int = 492) -> Image.Image:
    """Place an aura frame into 512x512 RGBA with >=16% top/side margin and fixed bottom."""
    arr = np.asarray(frame.convert("RGBA"))
    ys, xs = np.where(arr[..., 3] > 20)
    if len(ys) == 0:
        return Image.new("RGBA", (size, size), (0, 0, 0, 0))
    crop = frame.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    max_w = int(size * (1.0 - 2.0 * margin_frac))
    max_h = int(baseline - size * margin_frac)
    scale = min(max_w / crop.width, max_h / crop.height)
    nw = max(1, int(round(crop.width * scale)))
    nh = max(1, int(round(crop.height * scale)))
    resized = crop.resize((nw, nh), Image.LANCZOS)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.alpha_composite(resized, ((size - nw) // 2, baseline - nh))
    return canvas


def install_vfx_seq(pattern: str, out_dir: str, prefix: str, size: int = 256, pad_frac: float = 0.08, align_bot: bool = False) -> None:
    os.makedirs(out_dir, exist_ok=True)
    raw = resolve_src(pattern)
    frames, _ = extract_sheet_native_alpha(raw, strip_back_wrap=False)
    # Compute global bounding box across all 8 frames so relative scale/position stays consistent.
    boxes = []
    for f in frames:
        arr = np.asarray(f.convert("RGBA"))
        ys, xs = np.where(arr[..., 3] > 20)
        if len(ys):
            boxes.append((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    gx0 = min(b[0] for b in boxes)
    gy0 = min(b[1] for b in boxes)
    gx1 = max(b[2] for b in boxes)
    gy1 = max(b[3] for b in boxes)
    gw, gh = max(1, gx1 - gx0), max(1, gy1 - gy0)
    usable = int(size * (1.0 - 2.0 * pad_frac))
    scale = min(usable / gw, usable / gh)

    for i, f in enumerate(frames):
        crop = f.crop((gx0, gy0, gx1, gy1))
        nw, nh = max(1, int(round(gw * scale))), max(1, int(round(gh * scale)))
        resized = crop.resize((nw, nh), Image.LANCZOS)
        canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        dx = (size - nw) // 2
        dy = (int(size * (1.0 - pad_frac)) - nh) if align_bot else (size - nh) // 2
        canvas.alpha_composite(resized, (dx, dy))
        canvas.save(os.path.join(out_dir, f"{prefix}_{i:02d}.png"), "PNG")
    print(f"VFX {prefix}_00..07 ({size}x{size}) -> {out_dir}")


def install_aura() -> None:
    out_dir = os.path.join(PROJECT_ROOT, "assets", "vfx", "astrid")
    os.makedirs(out_dir, exist_ok=True)
    raw = resolve_src("*_967d4dd4.png")
    frames, _ = extract_sheet_native_alpha(raw, strip_back_wrap=False)
    for i, f in enumerate(frames):
        out = fit_aura_frame(f, size=512, margin_frac=0.16, baseline=492)
        out.save(os.path.join(out_dir, f"domain_aura_{i:02d}.png"), "PNG")
    print(f"Aura domain_aura_00..07 (512x512) -> {out_dir}")


def install_stage() -> None:
    out_dir = os.path.join(PROJECT_ROOT, "assets", "stages", "astrid_domain")
    os.makedirs(out_dir, exist_ok=True)

    sky = Image.open(resolve_src("*_caca688a.jpg")).convert("RGB").resize((1600, 900), Image.LANCZOS)
    sky.save(os.path.join(out_dir, "sky.jpg"), "JPEG", quality=92)

    for pat, name in [("*_bf25297f.png", "far.png"), ("*_00b40939.png", "mid.png")]:
        im = Image.open(resolve_src(pat)).convert("RGBA").resize((1600, 900), Image.LANCZOS)
        im.save(os.path.join(out_dir, name), "PNG")

    floor_im = Image.open(resolve_src("*_2e6ca826.png")).convert("RGBA").resize((1600, 900), Image.LANCZOS)
    arr = np.asarray(floor_im)
    ys, _ = np.where(arr[..., 3] > 20)
    if len(ys) > 0:
        band = floor_im.crop((0, int(ys.min()), 1600, int(ys.max()) + 1))
        target_h = int(round(900.0 * 0.38))
        resized = band.resize((1600, target_h), Image.LANCZOS)
        canvas = Image.new("RGBA", (1600, 900), (0, 0, 0, 0))
        canvas.alpha_composite(resized, (0, 900 - target_h))
        canvas.save(os.path.join(out_dir, "floor.png"), "PNG")
    else:
        floor_im.save(os.path.join(out_dir, "floor.png"), "PNG")
    print(f"Stage astrid_domain (4 layers 1600x900) -> {out_dir}")


def convert_videos() -> None:
    ff = shutil.which("ffmpeg")
    if not ff:
        raise RuntimeError("ffmpeg not found in PATH")
    vf = "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2:color=black,fps=30"
    videos = [
        ("*_d41a14f4_1080p.mp4", os.path.join("assets", "intros", "astrid", "intro.ogv")),
        ("*_5570a128_1080p.mp4", os.path.join("assets", "domains", "astrid", "domain.ogv")),
        ("*_4bde49cd_1080p.mp4", os.path.join("assets", "fatalities", "astrid", "fatality.ogv")),
    ]
    for pat, dst_rel in videos:
        src = resolve_src(pat)
        dst = os.path.join(PROJECT_ROOT, dst_rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        subprocess.run(
            [ff, "-y", "-loglevel", "error", "-i", src, "-vf", vf, "-c:v", "libtheora", "-q:v", "8", "-c:a", "libvorbis", "-q:a", "5", dst],
            check=True,
        )
        print(f"Video -> {dst} (from {os.path.basename(src)})")


def main() -> None:
    install_aura()
    vfx_dir = os.path.join(PROJECT_ROOT, "assets", "vfx", "astrid")
    install_vfx_seq("*_de1146d0.png", vfx_dir, "domain_proj", size=256, pad_frac=0.06)
    install_vfx_seq("*_b191a01b.png", vfx_dir, "heavy_proj", size=256, pad_frac=0.06)
    install_vfx_seq("*_ef53b060.png", vfx_dir, "trap", size=512, pad_frac=0.06, align_bot=True)
    install_vfx_seq("*_bcaa4423.png", vfx_dir, "teleport", size=512, pad_frac=0.06, align_bot=True)
    install_stage()
    convert_videos()


if __name__ == "__main__":
    main()
