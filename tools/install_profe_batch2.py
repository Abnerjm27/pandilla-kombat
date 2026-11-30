import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
import install_profe_batch1 as b1

BASE = b1.BASE
OUT_CHAR = b1.OUT_ROOT
OUT_VFX = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\vfx\profe"

CHAR_SHEETS = {
    "cast_sudo": "media_1795106467186_9e50255a.jpg",
    "espresso": "media_1795099358327_bac51e64.jpg",
    "ko": "media_1795099358331_9ecee42b.jpg",
    "hitstun": "media_1795099358343_4b3367cb.jpg",
    "block": "media_1795099358348_f4e46f11.jpg",
    "jump_back": "media_1795099358353_9e99b189.jpg",
}


def install_ko_scaled(filename: str) -> None:
    """En KO mantenemos una escala consistente usando el ancho/torso para que el cuerpo tumbado
    no se agrande desproporcionadamente respecto al luchador de pie."""
    path = os.path.join(BASE, filename)
    src = Image.open(path).convert("RGB")
    rgba = b1.remove_magenta(np.asarray(src))
    H, W, _ = rgba.shape
    rh, cw = H // 2, W // 4
    out_dir = os.path.join(OUT_CHAR, "ko")
    os.makedirs(out_dir, exist_ok=True)
    # Usar escala fija basada en altura de celda (~1.05x) para conservar proporción realista al caer
    scale = 416.0 / (float(rh) * 0.88)
    tw, th = 440, 448
    for i in range(8):
        r, c = divmod(i, 4)
        cell = b1.keep_largest_component(rgba[r * rh:(r + 1) * rh, c * cw:(c + 1) * cw].copy())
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
    print(f"Installed ko: 8 frames -> {out_dir}")


def install_vfx_quiz_trap() -> None:
    path = os.path.join(BASE, "media_1795099358310_6877464d.jpg")
    src = Image.open(path).convert("RGB")
    rgba = b1.remove_magenta(np.asarray(src))
    H, W, _ = rgba.shape
    rh, cw = H // 2, W // 4
    pad = 8
    os.makedirs(OUT_VFX, exist_ok=True)
    for i in range(8):
        r, c = divmod(i, 4)
        sub = rgba[r * rh + pad:(r + 1) * rh - pad, c * cw + pad:(c + 1) * cw - pad].copy()
        im = Image.fromarray(sub, "RGBA").resize((256, 256), Image.LANCZOS)
        im.save(os.path.join(OUT_VFX, f"quiz_trap_{i:02d}.png"), "PNG")
    print(f"Installed quiz_trap_00..07 -> {OUT_VFX}")


def install_vfx_error_proj() -> None:
    path = os.path.join(BASE, "media_1795099358338_9aea6ac2.jpg")
    src = Image.open(path).convert("RGB")
    rgba = b1.remove_magenta(np.asarray(src))
    H, W, _ = rgba.shape
    rh = H // 2
    pad = 8
    os.makedirs(OUT_VFX, exist_ok=True)
    frames = []
    # Fila superior: 4 celdas iguales
    cw_top = W // 4
    for c in range(4):
        sub = rgba[pad:rh - pad, c * cw_top + pad:(c + 1) * cw_top - pad].copy()
        frames.append(Image.fromarray(sub, "RGBA"))
    # Fila inferior: 3 celdas (cols en ~0..0.25, 0.25..0.50, 0.50..1.00)
    boxes_bot = [(0.0, 0.25), (0.25, 0.50), (0.50, 1.00)]
    for x0f, x1f in boxes_bot:
        x0 = int(W * x0f) + pad
        x1 = int(W * x1f) - pad
        sub = rgba[rh + pad:H - pad, x0:x1].copy()
        frames.append(Image.fromarray(sub, "RGBA"))
    # Frame 7 (8vo): copia desvanecida del estallido final (frame 6)
    f7 = frames[-1].copy()
    arr7 = np.asarray(f7).copy()
    arr7[..., 3] = (arr7[..., 3].astype(np.float32) * 0.45).astype(np.uint8)
    frames.append(Image.fromarray(arr7, "RGBA"))

    for i, fr in enumerate(frames):
        # Centrar en 192x192
        arr = np.asarray(fr)
        ys, xs = np.where(arr[..., 3] > 20)
        can = Image.new("RGBA", (192, 192), (0, 0, 0, 0))
        if len(xs) > 0:
            crop = fr.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
            sc = min(176.0 / crop.width, 176.0 / crop.height)
            res = crop.resize((max(1, int(crop.width * sc)), max(1, int(crop.height * sc))), Image.LANCZOS)
            can.alpha_composite(res, ((192 - res.width) // 2, (192 - res.height) // 2))
        can.save(os.path.join(OUT_VFX, f"error_proj_{i:02d}.png"), "PNG")
    print(f"Installed error_proj_00..07 -> {OUT_VFX}")


def main() -> None:
    for anim, fn in CHAR_SHEETS.items():
        if anim == "ko":
            install_ko_scaled(fn)
        else:
            b1.install_sheet(anim, fn)
    install_vfx_quiz_trap()
    install_vfx_error_proj()


if __name__ == "__main__":
    main()
