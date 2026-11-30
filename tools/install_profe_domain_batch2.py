import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
import install_profe_batch1 as b1
import install_profe_domain_batch1 as d1

BASE = b1.BASE
OUT_DOMAIN = d1.OUT_DOMAIN

STD_SHEETS = {
    "sweep": "media_1795100799623_b87b6d2e.jpg",
    "block": "media_1795100799632_a7a15cbf.jpg",
    "air": "media_1795100799657_69865c8f.jpg",
    "heavy": "media_1795100799687_0f0811f1.jpg",
    "espresso": "media_1795100799710_3f009fa0.jpg",
    "hitstun": "media_1795100799872_388fe535.jpg",
    "l3": "media_1795100825074_16edf2d5.jpg",
}


def install_domain_cast_sudo() -> None:
    """En cast_sudo la fila inferior tiene el Kamehameha de Haki gigante (ocupa 0..0.63*W)."""
    path = os.path.join(BASE, "media_1795100799651_eb71b0d6.jpg")
    src = Image.open(path).convert("RGB")
    rgba = b1.remove_magenta(np.asarray(src))
    H, W, _ = rgba.shape
    rh, cw = H // 2, W // 4
    f0 = rgba[0:rh, 0:cw].copy()
    ys0, _ = np.where(f0[..., 3] > 20)
    ref_h = float(ys0.max() - ys0.min() + 1) if len(ys0) > 0 else float(rh)

    cells = []
    # Fila superior: 4 celdas
    for c in range(4):
        cells.append(rgba[0:rh, c * cw:(c + 1) * cw].copy())
    # Fila inferior: Kamehameha gigante (0..0.63*W), + 2 celdas de retorno (0.63..0.815, 0.815..1.0)
    cells.append(rgba[rh:H, 0:int(W * 0.63)].copy())
    cells.append(rgba[rh:H, 0:int(W * 0.63)].copy())
    cells.append(rgba[rh:H, int(W * 0.63):int(W * 0.815)].copy())
    cells.append(rgba[rh:H, int(W * 0.815):W].copy())

    out_dir = os.path.join(OUT_DOMAIN, "cast_sudo")
    os.makedirs(out_dir, exist_ok=True)
    for i, cell in enumerate(cells):
        norm = b1.normalize_to_canvas(Image.fromarray(cell, "RGBA"), target_w=520, target_h=456, ref_h=ref_h)
        norm.save(os.path.join(out_dir, f"cast_sudo_{i:02d}.png"), "PNG")
    print(f"Installed domain cast_sudo (wide Kamehameha preserved): 8 frames -> {out_dir}")


def install_domain_ko() -> None:
    path = os.path.join(BASE, "media_1795100799697_470f3133.jpg")
    src = Image.open(path).convert("RGB")
    rgba = b1.remove_magenta(np.asarray(src))
    H, W, _ = rgba.shape
    rh, cw = H // 2, W // 4
    out_dir = os.path.join(OUT_DOMAIN, "ko")
    os.makedirs(out_dir, exist_ok=True)
    scale = 416.0 / (float(rh) * 0.88)
    tw, th = 460, 456
    for i in range(8):
        r, c = divmod(i, 4)
        cell = rgba[r * rh:(r + 1) * rh, c * cw:(c + 1) * cw].copy()
        ys, xs = np.where(cell[..., 3] > 20)
        if len(xs) == 0:
            Image.new("RGBA", (tw, th), (0, 0, 0, 0)).save(os.path.join(out_dir, f"ko_{i:02d}.png"), "PNG")
            continue
        crop = Image.fromarray(cell, "RGBA").crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
        sc = min(scale, (tw - 16) / float(crop.width), (th - 16) / float(crop.height))
        nw, nh = max(1, int(round(crop.width * sc))), max(1, int(round(crop.height * sc)))
        res = crop.resize((nw, nh), Image.LANCZOS)
        can = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
        can.alpha_composite(res, ((tw - nw) // 2, th - 12 - nh))
        can.save(os.path.join(out_dir, f"ko_{i:02d}.png"), "PNG")
    print(f"Installed domain ko: 8 frames -> {out_dir}")


def main() -> None:
    for anim, fn in STD_SHEETS.items():
        d1.install_domain_sheet(anim, fn)
    install_domain_cast_sudo()
    install_domain_ko()


if __name__ == "__main__":
    main()
