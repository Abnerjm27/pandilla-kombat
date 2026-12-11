"""Install 17 regenerated 2D auras and 9 VFX objects from objetos_auras."""

from __future__ import annotations

import glob
import os
import sys

import numpy as np
from PIL import Image

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(PROJECT_ROOT, "tools"))

from install_astrid_assets_nb3 import fit_aura_frame

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\objetos_auras"
VFX_ROOT = os.path.join(PROJECT_ROOT, "assets", "vfx")

AURAS: list[tuple[str, str, str]] = [
    ("*n8pmvy*.png", "abner", "aura"),
    ("*mwkoaf*.png", "moto", "aura"),
    ("*ivgkew*.png", "moto", "aura_infernal"),
    ("*env5wd*.png", "cetina", "domain_aura"),
    ("*hmz0dn*.png", "fabian", "aura_mugetsu"),
    ("*e5do56*.png", "entrega_final", "aura_domain"),
    ("*3bvkjc*.png", "rrota", "aura_domain"),
    ("*vp55wv*.png", "carito", "neko_aura"),
    ("*wftgl8*.png", "santiago", "aura_buff"),
    ("*lp0bi5*.png", "santiago", "aura_titan"),
    ("*6rwoih*.png", "ronald", "aura"),
    ("*h3fn1v*.png", "el_parcial", "aura"),
    ("*jxguvf*.png", "profe", "aura"),
    ("*ah6hri*.png", "cards", "aura"),
    ("*9c7vs7*.png", "fabian", "aura_buff"),
    ("*5h4qsq*.png", "stress", "aura_base"),
    ("*kmy9so*.png", "miguel", "domain_aura"),
]

# (pattern, rel_dir, prefix, (w, h), align_bot)
VFX_OBJECTS: list[tuple[str, str, str, tuple[int, int], bool]] = [
    ("*2p5yw7*.png", "el_parcial", "verdict_seal", (320, 320), True),
    ("*mlk9n8*.png", "santiago", "gym_trap", (320, 320), True),
    ("*dgfybz*.png", "el_parcial", "crimson_sheet", (256, 256), False),
    ("*lzku5o*.png", os.path.join("teleports", "borrego"), "tp", (320, 320), True),
    ("*dioshg*.png", "carito", "latte_proj", (512, 512), False),
    ("*i1c1s6*.png", "carito", "michi_trap", (512, 512), True),
    ("*i0gygo*.png", "rrota", "ice_lance", (384, 256), False),
    ("*9s323k*.png", "cards", "getsuga16", (512, 512), False),
    ("*m7k247*.png", "abner", "coldbrew", (512, 512), True),
]


def resolve_src(pattern: str) -> str:
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"Missing {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def extract_grid_4x2(path: str, border_trim: int = 5) -> list[Image.Image]:
    """Slice 4x2 grid and trim outer border_trim px per cell to remove any thin grid lines."""
    im = Image.open(path).convert("RGBA")
    cw = im.width // 4
    ch = im.height // 2
    frames: list[Image.Image] = []
    for row in range(2):
        for col in range(4):
            x0 = col * cw + border_trim
            y0 = row * ch + border_trim
            x1 = (col + 1) * cw - border_trim
            y1 = (row + 1) * ch - border_trim
            frames.append(im.crop((x0, y0, x1, y1)))
    return frames


def install_auras() -> None:
    for pat, subdir, prefix in AURAS:
        raw = resolve_src(pat)
        out_dir = os.path.join(VFX_ROOT, subdir)
        os.makedirs(out_dir, exist_ok=True)
        frames = extract_grid_4x2(raw, border_trim=6)
        for i, f in enumerate(frames):
            out = fit_aura_frame(f, size=512, margin_frac=0.16, baseline=492)
            out.save(os.path.join(out_dir, f"{prefix}_{i:02d}.png"), "PNG")
        print(f"Aura {subdir}/{prefix}_00..07 <- {os.path.basename(raw)}")


def install_objects() -> None:
    for pat, subdir, prefix, (tw, th), align_bot in VFX_OBJECTS:
        raw = resolve_src(pat)
        out_dir = os.path.join(VFX_ROOT, subdir)
        os.makedirs(out_dir, exist_ok=True)
        frames = extract_grid_4x2(raw, border_trim=6)
        boxes = []
        for f in frames:
            arr = np.asarray(f)
            ys, xs = np.where(arr[..., 3] > 20)
            if len(ys):
                boxes.append((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
        gx0 = min(b[0] for b in boxes)
        gy0 = min(b[1] for b in boxes)
        gx1 = max(b[2] for b in boxes)
        gy1 = max(b[3] for b in boxes)
        gw, gh = max(1, gx1 - gx0), max(1, gy1 - gy0)
        pad = 0.06
        scale = min((tw * (1.0 - 2.0 * pad)) / gw, (th * (1.0 - 2.0 * pad)) / gh)
        nw, nh = max(1, int(round(gw * scale))), max(1, int(round(gh * scale)))

        for i, f in enumerate(frames):
            crop = f.crop((gx0, gy0, gx1, gy1)).resize((nw, nh), Image.LANCZOS)
            canvas = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
            dx = (tw - nw) // 2
            dy = (int(th * (1.0 - pad)) - nh) if align_bot else (th - nh) // 2
            canvas.alpha_composite(crop, (dx, dy))
            canvas.save(os.path.join(out_dir, f"{prefix}_{i:02d}.png"), "PNG")
        print(f"VFX {subdir}/{prefix}_00..07 ({tw}x{th}) <- {os.path.basename(raw)}")


def main() -> None:
    install_auras()
    install_objects()


if __name__ == "__main__":
    main()
