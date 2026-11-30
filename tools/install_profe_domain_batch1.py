import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
import install_profe_batch1 as b1

BASE = b1.BASE
OUT_DOMAIN = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\profe_domain"

DOMAIN_SHEETS = {
    "jump_back": "media_1795100256825_95053604.jpg",
    "l2": "media_1795100256836_6f021dde.jpg",
    "l1": "media_1795100256862_6e13bdf8.jpg",
    "jump_fwd": "media_1795100256867_6dfe5675.jpg",
    "jump": "media_1795100256876_12957048.jpg",
    "crouch": "media_1795100256885_4dd1aba6.jpg",
    "walk": "media_1795100256895_989accff.jpg",
}


def install_domain_sheet(anim: str, filename: str) -> None:
    """Instala una hoja 4x2 conservando TODOS los rayos de Haki, chispas y llamas alrededor del personaje."""
    path = os.path.join(BASE, filename)
    src = Image.open(path).convert("RGB")
    rgba = b1.remove_magenta(np.asarray(src))
    H, W, _ = rgba.shape
    rh, cw = H // 2, W // 4

    # Altura de referencia desde la primera celda para mantener escala consistente
    f0 = rgba[0:rh, 0:cw].copy()
    ys0, _ = np.where(f0[..., 3] > 20)
    ref_h = float(ys0.max() - ys0.min() + 1) if len(ys0) > 0 else float(rh)

    out_dir = os.path.join(OUT_DOMAIN, anim)
    os.makedirs(out_dir, exist_ok=True)
    for i in range(8):
        r, c = divmod(i, 4)
        cell = rgba[r * rh:(r + 1) * rh, c * cw:(c + 1) * cw].copy()
        norm = b1.normalize_to_canvas(Image.fromarray(cell, "RGBA"), target_w=460, target_h=456, ref_h=ref_h)
        norm.save(os.path.join(out_dir, f"{anim}_{i:02d}.png"), "PNG")
    print(f"Installed domain {anim} (rays+aura preserved): 8 frames -> {out_dir}")


def install_domain_idle_with_rays() -> None:
    path = os.path.join(BASE, "media_1795099825884_0bba770e.jpg")
    src = Image.open(path).convert("RGB")
    rgba = b1.remove_magenta(np.asarray(src))
    H, W, _ = rgba.shape
    rh, cw = H // 2, W // 4
    f0 = rgba[0:rh, 2 * cw:3 * cw].copy()
    ys0, _ = np.where(f0[..., 3] > 20)
    ref_h = float(ys0.max() - ys0.min() + 1) if len(ys0) > 0 else float(rh)

    cells = []
    for i in range(8):
        r, c = divmod(i, 4)
        cell = rgba[r * rh:(r + 1) * rh, c * cw:(c + 1) * cw].copy()
        cells.append(b1.normalize_to_canvas(Image.fromarray(cell, "RGBA"), target_w=460, target_h=456, ref_h=ref_h))
    seq = [cells[2], cells[3], cells[6], cells[7], cells[5], cells[6], cells[3], cells[2]]
    out_dir = os.path.join(OUT_DOMAIN, "idle")
    os.makedirs(out_dir, exist_ok=True)
    for idx, fr in enumerate(seq):
        fr.save(os.path.join(out_dir, f"idle_{idx:02d}.png"), "PNG")
    print(f"Installed domain idle (rays+aura preserved): 8 frames -> {out_dir}")


def main() -> None:
    install_domain_idle_with_rays()
    for anim, fn in DOMAIN_SHEETS.items():
        install_domain_sheet(anim, fn)


if __name__ == "__main__":
    main()
