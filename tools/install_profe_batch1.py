import os
import numpy as np
from PIL import Image
from collections import deque

BASE = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded"
OUT_ROOT = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\profe"

SHEETS = {
    "intro": "media_1795098744449_5f43f983.jpg",
    "walk": "media_1795098743968_14957eec.jpg",
    "jump": "media_1795098743930_cc81a898.jpg",
    "jump_fwd": "media_1795098743918_c3d41cc8.jpg",
    "l1": "media_1795098744421_1cc339c0.jpg",
    "l2": "media_1795098743912_728d49a4.jpg",
    "l3": "media_1795098850281_1c5f5c38.jpg",
    "heavy": "media_1795098744411_0e1326e8.jpg",
    "air": "media_1795098743895_eb64929c.jpg",
}


def remove_magenta(rgb: np.ndarray) -> np.ndarray:
    r = rgb[..., 0].astype(np.float32)
    g = rgb[..., 1].astype(np.float32)
    b = rgb[..., 2].astype(np.float32)
    mag_excess = np.minimum(r, b) - g
    alpha = np.where(mag_excess > 60.0, 0.0,
            np.where(mag_excess > 20.0, 1.0 - (mag_excess - 20.0) / 40.0, 1.0))
    out = np.zeros((rgb.shape[0], rgb.shape[1], 4), dtype=np.uint8)
    clean_r = np.where((mag_excess > 5.0) & (alpha > 0.0), np.minimum(r, g + 18.0), r)
    clean_b = np.where((mag_excess > 5.0) & (alpha > 0.0), np.minimum(b, g + 18.0), b)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    return out


def keep_largest_component(arr: np.ndarray) -> np.ndarray:
    h, w, _ = arr.shape
    vis = np.zeros((h, w), dtype=bool)
    solid = arr[..., 3] > 25
    best_comp = []
    for y in range(h):
        for x in range(w):
            if solid[y, x] and not vis[y, x]:
                q = deque([(y, x)])
                vis[y, x] = True
                comp = []
                while q:
                    cy, cx = q.popleft()
                    comp.append((cy, cx))
                    for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < h and 0 <= nx < w and solid[ny, nx] and not vis[ny, nx]:
                            vis[ny, nx] = True
                            q.append((ny, nx))
                if len(comp) > len(best_comp):
                    best_comp = comp
    out = np.zeros_like(arr)
    if best_comp:
        ys, xs = zip(*best_comp)
        out[ys, xs] = arr[ys, xs]
    return out


def normalize_to_canvas(im: Image.Image, target_w: int = 440, target_h: int = 448, ref_h: float = 0.0) -> Image.Image:
    arr = np.asarray(im)
    ys, xs = np.where(arr[..., 3] > 20)
    if len(xs) == 0:
        return Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    crop = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    base_scale = (416.0 / ref_h) if ref_h > 0.0 else ((target_h - 24) / float(crop.height))
    scale = min((target_w - 20) / float(crop.width), (target_h - 20) / float(crop.height), base_scale)
    nw = max(1, int(round(crop.width * scale)))
    nh = max(1, int(round(crop.height * scale)))
    resized = crop.resize((nw, nh), Image.LANCZOS)
    canvas = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    px = (target_w - nw) // 2
    py = target_h - 12 - nh
    canvas.alpha_composite(resized, (px, py))
    return canvas


def install_sheet(anim: str, filename: str) -> None:
    path = os.path.join(BASE, filename)
    src = Image.open(path).convert("RGB")
    rgba = remove_magenta(np.asarray(src))
    H, W, _ = rgba.shape
    rh, cw = H // 2, W // 4
    # Usar frame 0 como altura de referencia para mantener escala consistente en saltos/air
    f0_arr = keep_largest_component(rgba[0:rh, 0:cw].copy())
    ys0, _ = np.where(f0_arr[..., 3] > 20)
    ref_h = float(ys0.max() - ys0.min() + 1) if len(ys0) > 0 else float(rh)

    out_dir = os.path.join(OUT_ROOT, anim)
    os.makedirs(out_dir, exist_ok=True)
    for i in range(8):
        r, c = divmod(i, 4)
        cell = keep_largest_component(rgba[r * rh:(r + 1) * rh, c * cw:(c + 1) * cw].copy())
        norm = normalize_to_canvas(Image.fromarray(cell, "RGBA"), ref_h=ref_h)
        norm.save(os.path.join(out_dir, f"{anim}_{i:02d}.png"), "PNG")
    print(f"Installed {anim}: 8 frames -> {out_dir}")


def install_idle() -> None:
    path = os.path.join(BASE, "media_1795095914830_6b1bbf5b.jpg")
    src = Image.open(path).convert("RGB")
    rgba = remove_magenta(np.asarray(src))
    H, W, _ = rgba.shape
    rh, cw = H // 2, W // 4
    # Frames 3 y 4 (fila 0, cols 2 y 3) en bucle suave de respiración
    f2 = Image.fromarray(keep_largest_component(rgba[0:rh, cw * 2:cw * 3].copy()), "RGBA")
    f3 = Image.fromarray(keep_largest_component(rgba[0:rh, cw * 3:cw * 4].copy()), "RGBA")
    n2 = normalize_to_canvas(f2)
    n3 = normalize_to_canvas(f3)
    seq = [n2, n2, n3, n3, n3, n3, n2, n2]
    out_dir = os.path.join(OUT_ROOT, "idle")
    os.makedirs(out_dir, exist_ok=True)
    for i, fr in enumerate(seq):
        fr.save(os.path.join(out_dir, f"idle_{i:02d}.png"), "PNG")
    print(f"Installed idle: 8 frames -> {out_dir}")


def main() -> None:
    install_idle()
    for anim, fn in SHEETS.items():
        install_sheet(anim, fn)


if __name__ == "__main__":
    main()
