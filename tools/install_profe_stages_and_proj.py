import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
import install_profe_batch1 as b1

BASE = b1.BASE
OUT_VFX = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\vfx\profe"
OUT_LAB = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\stages\profe_lab"
OUT_DOM = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\stages\profe_domain"


def install_domain_proj() -> None:
    path = os.path.join(BASE, "media_1795101502984_b9231d47.jpg")
    src = Image.open(path).convert("RGB")
    rgba = b1.remove_magenta(np.asarray(src))
    H, W, _ = rgba.shape
    rh, cw = H // 2, W // 4
    os.makedirs(OUT_VFX, exist_ok=True)
    for i in range(8):
        r, c = divmod(i, 4)
        cell = rgba[r * rh:(r + 1) * rh, c * cw:(c + 1) * cw].copy()
        im = Image.fromarray(cell, "RGBA")
        ys, xs = np.where(cell[..., 3] > 20)
        can = Image.new("RGBA", (192, 192), (0, 0, 0, 0))
        if len(xs) > 0:
            crop = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
            sc = min(176.0 / crop.width, 176.0 / crop.height)
            res = crop.resize((max(1, int(crop.width * sc)), max(1, int(crop.height * sc))), Image.LANCZOS)
            can.alpha_composite(res, ((192 - res.width) // 2, (192 - res.height) // 2))
        can.save(os.path.join(OUT_VFX, f"domain_proj_{i:02d}.png"), "PNG")
    print(f"Installed domain_proj_00..07 -> {OUT_VFX}")


def save_sky(src_name: str, out_dir: str) -> None:
    os.makedirs(out_dir, exist_ok=True)
    im = Image.open(os.path.join(BASE, src_name)).convert("RGB").resize((1600, 900), Image.LANCZOS)
    im.save(os.path.join(out_dir, "sky.jpg"), "JPEG", quality=92)
    print(f"Saved {out_dir}\\sky.jpg")


def save_rgba_layer(src_name: str, out_dir: str, out_name: str, clean_horizon: bool = False, feather_edges: int = 0) -> None:
    os.makedirs(out_dir, exist_ok=True)
    im = Image.open(os.path.join(BASE, src_name)).convert("RGB").resize((1600, 900), Image.LANCZOS)
    rgba = b1.remove_magenta(np.asarray(im))
    if clean_horizon:
        # Eliminar halo/brillo blanco residual en la mitad superior del piso
        rgba[:int(900 * 0.44), :, 3] = 0
    if feather_edges > 0:
        w = rgba.shape[1]
        ramp = np.linspace(0.0, 1.0, feather_edges, dtype=np.float32)
        rgba[:, :feather_edges, 3] = (rgba[:, :feather_edges, 3].astype(np.float32) * ramp[None, :]).astype(np.uint8)
        rgba[:, w - feather_edges:, 3] = (rgba[:, w - feather_edges:, 3].astype(np.float32) * ramp[::-1][None, :]).astype(np.uint8)
    Image.fromarray(rgba, "RGBA").save(os.path.join(out_dir, out_name), "PNG")
    print(f"Saved {out_dir}\\{out_name}")


def save_floor_layer(src_name: str, out_dir: str, top_frac: float = 0.64, clean_horizon: bool = False) -> None:
    os.makedirs(out_dir, exist_ok=True)
    im = Image.open(os.path.join(BASE, src_name)).convert("RGB").resize((1600, 900), Image.LANCZOS)
    rgba = b1.remove_magenta(np.asarray(im))
    if clean_horizon:
        # Eliminar halo/brillo blanco residual en la mitad superior del piso
        rgba[:int(900 * 0.44), :, 3] = 0
    ys, _ = np.where(rgba[..., 3] > 20)
    if len(ys) > 0:
        band = Image.fromarray(rgba, "RGBA").crop((0, int(ys.min()), 1600, 900))
        target_floor_h = int(round(900.0 * (1.0 - top_frac)))
        resized_band = band.resize((1600, target_floor_h), Image.LANCZOS)
        canvas = Image.new("RGBA", (1600, 900), (0, 0, 0, 0))
        canvas.alpha_composite(resized_band, (0, 900 - target_floor_h))
        canvas.save(os.path.join(out_dir, "floor.png"), "PNG")
    else:
        Image.fromarray(rgba, "RGBA").save(os.path.join(out_dir, "floor.png"), "PNG")
    print(f"Saved {out_dir}\\floor.png (top_frac={top_frac:.2f})")


def main() -> None:
    install_domain_proj()
    # Escenario normal: Laboratorio del Profe
    save_sky("media_1795101503030_4d74d850.jpg", OUT_LAB)
    save_rgba_layer("media_1795101503004_1117d68e.jpg", OUT_LAB, "mid.png")
    save_floor_layer("media_1795101502988_194549f6.jpg", OUT_LAB, top_frac=0.62, clean_horizon=True)
    # Escenario Dominio: Sustentación Final (Gear 5 + Super Saiyajin)
    save_sky("media_1795101503231_79a8bf70.jpg", OUT_DOM)
    save_rgba_layer("media_1795101502977_5997b0a2.jpg", OUT_DOM, "mid.png", feather_edges=28)
    save_floor_layer("media_1795101503014_8cba250e.jpg", OUT_DOM, top_frac=0.64, clean_horizon=False)
    save_rgba_layer("media_1795101502997_b77c69a1.jpg", OUT_DOM, "fg.png")


if __name__ == "__main__":
    main()
