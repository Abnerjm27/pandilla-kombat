import os
import numpy as np
from PIL import Image
from collections import deque

SWEEP_SRC = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1795098441755_73cc2a43.jpg"
BASE_SRC = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1795095914830_6b1bbf5b.jpg"
OUT_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\profe\sweep"
PREVIEW_OUT = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\scratch\profe_sweep_preview.png"
SINGLE_BASE_OUT = r"C:\Users\abner\Desktop\cristian_base_referencia.png"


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


def crop_box(rgba: np.ndarray, x0f: float, y0f: float, x1f: float, y1f: float) -> Image.Image:
    H, W, _ = rgba.shape
    sub = rgba[int(H * y0f):int(H * y1f), int(W * x0f):int(W * x1f)].copy()
    sub = keep_largest_component(sub)
    return Image.fromarray(sub, "RGBA")


def normalize_frame(im: Image.Image, target_w: int = 440, target_h: int = 448, max_h_px: int = 416) -> Image.Image:
    """Normaliza manteniendo la misma escala relativa de altura (barrida baja = más bajita y ancha)."""
    arr = np.asarray(im)
    ys, xs = np.where(arr[..., 3] > 20)
    if len(xs) == 0:
        return Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    crop = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    # Escala fija basada en altura de referencia de pie (~310px en la hoja original -> 416px)
    scale = min((target_w - 20) / float(crop.width), (target_h - 24) / float(crop.height), max_h_px / 315.0)
    nw = max(1, int(round(crop.width * scale)))
    nh = max(1, int(round(crop.height * scale)))
    resized = crop.resize((nw, nh), Image.LANCZOS)
    canvas = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    px = (target_w - nw) // 2
    py = target_h - 12 - nh
    canvas.alpha_composite(resized, (px, py))
    return canvas


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    os.makedirs(os.path.dirname(PREVIEW_OUT), exist_ok=True)

    # 1. Arreglar animación sweep desde los poses limpias de la hoja
    sw_img = Image.open(SWEEP_SRC).convert("RGB")
    rgba = remove_magenta(np.asarray(sw_img))
    # Fila superior: f0 (0..0.25, 0..0.42), f1 (0.25..0.50, 0..0.34), f2 barrida extendida (0.50..1.0, 0..0.33)
    f0 = crop_box(rgba, 0.00, 0.01, 0.255, 0.43)
    f1 = crop_box(rgba, 0.248, 0.02, 0.50, 0.34)
    f2 = crop_box(rgba, 0.495, 0.01, 1.00, 0.325)
    # Fila inferior derecha: postura de guardia limpia
    f_guard = crop_box(rgba, 0.745, 0.52, 1.00, 1.00)

    seq = [f_guard, f0, f1, f2, f2, f1, f0, f_guard]
    norm = [normalize_frame(fr) for fr in seq]
    for i, fr in enumerate(norm):
        fr.save(os.path.join(OUT_DIR, f"sweep_{i:02d}.png"), "PNG")

    pw, ph = 440, 448
    prev = Image.new("RGBA", (pw * 4, ph * 2), (24, 20, 42, 255))
    for i, fr in enumerate(norm):
        r, c = divmod(i, 4)
        prev.alpha_composite(fr, (c * pw, r * ph))
    prev.save(PREVIEW_OUT, "PNG")

    # 2. Exportar 1 sola imagen base limpia (Cristian en guardia shaka) sobre #FF00FF con mucho margen
    base_img = Image.open(BASE_SRC).convert("RGB")
    b_rgba = remove_magenta(np.asarray(base_img))
    BH, BW, _ = b_rgba.shape
    # Frame 3 (fila 0, col 2) de la hoja base
    single = keep_largest_component(b_rgba[0:BH // 2, (BW // 4) * 2:(BW // 4) * 3].copy())
    s_pil = Image.fromarray(single, "RGBA")
    ys, xs = np.where(single[..., 3] > 20)
    s_crop = s_pil.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    wide = Image.new("RGBA", (768, 768), (255, 0, 255, 255))
    sc = min(520.0 / s_crop.width, 620.0 / s_crop.height)
    s_res = s_crop.resize((int(s_crop.width * sc), int(s_crop.height * sc)), Image.LANCZOS)
    wide.alpha_composite(s_res, ((768 - s_res.width) // 2, (768 - s_res.height) // 2))
    wide.convert("RGB").save(SINGLE_BASE_OUT, "PNG")
    print(f"Saved sweep frames to {OUT_DIR}, preview to {PREVIEW_OUT}, and single base to {SINGLE_BASE_OUT}")


if __name__ == "__main__":
    main()
