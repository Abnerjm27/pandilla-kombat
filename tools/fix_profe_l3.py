import os
import numpy as np
from PIL import Image
from collections import deque

SRC = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1795098052818_dab363d0.jpg"
OUT_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\profe\l3"
PREVIEW_OUT = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\scratch\profe_l3_fixed_preview.png"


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
    """Conserva únicamente el componente conectado opaco más grande (elimina restos en bordes)."""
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


def extract_kick_frame3(rgba: np.ndarray) -> Image.Image:
    """Extrae el frame 3 (fila 0, col 2) con toda su pierna extendida y estela azul-blanca,
    filtrando la camisa de rayas de Frame 4 en la zona de solapamiento."""
    H, W, _ = rgba.shape
    row_h = H // 2
    x0 = int(W * 0.505)
    x1 = int(W * 0.912)
    sub = rgba[0:row_h, x0:x1].copy()
    sh, sw, _ = sub.shape
    cut_f4_x = int(W * 0.770) - x0
    # 1. Borrar por encima de la línea diagonal exacta de la pierna extendida
    for x in range(cut_f4_x, sw):
        t = float(x - cut_f4_x) / float(max(1, sw - cut_f4_x))
        y_top = int(round((0.365 - 0.085 * t) * sh))
        # El zapato sube un poco en la punta (últimos 22% de la zona)
        if t > 0.72:
            y_top = int(round(0.20 * sh))
        sub[:y_top, x, 3] = 0
    # 2. En la zona de F4, conservar únicamente el pantalón/zapato oscuro (sin camisa de rayas)
    roi = sub[:, cut_f4_x:]
    bright = (roi[..., 0].astype(np.int32) + roi[..., 1].astype(np.int32) + roi[..., 2].astype(np.int32)) // 3
    roi[..., 3] = np.where(bright < 88, roi[..., 3], 0)
    sub[int(sh * 0.42):, cut_f4_x:, 3] = 0
    sub = keep_largest_component(sub)
    return Image.fromarray(sub, "RGBA")


def center_on_canvas(im: Image.Image, target_w: int = 384, target_h: int = 448) -> Image.Image:
    arr = np.asarray(im)
    ys, xs = np.where(arr[..., 3] > 20)
    if len(xs) == 0:
        return Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    crop = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    scale = min((target_w - 20) / float(crop.width), (target_h - 24) / float(crop.height))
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
    src = Image.open(SRC).convert("RGB")
    rgba = remove_magenta(np.asarray(src))
    H, W, _ = rgba.shape
    row_h = H // 2
    col_w = W // 4

    def cell(r: int, c: int, pad_r: int = 0) -> Image.Image:
        y0 = r * row_h
        y1 = (r + 1) * row_h
        x0 = c * col_w
        x1 = min(W, (c + 1) * col_w + pad_r)
        clean = keep_largest_component(rgba[y0:y1, x0:x1].copy())
        return Image.fromarray(clean, "RGBA")

    f0 = cell(0, 0)
    f1 = cell(0, 1)
    f2 = extract_kick_frame3(rgba)
    f5 = cell(1, 1, 55)
    f6 = cell(1, 2)
    f7 = cell(1, 3)

    seq = [f0, f1, f2, f2, f5, f6, f7, f0]
    norm_frames = [center_on_canvas(fr) for fr in seq]
    for i, fr in enumerate(norm_frames):
        fr.save(os.path.join(OUT_DIR, f"l3_{i:02d}.png"), "PNG")

    pw, ph = 384, 448
    prev = Image.new("RGBA", (pw * 4, ph * 2), (24, 20, 42, 255))
    for i, fr in enumerate(norm_frames):
        r, c = divmod(i, 4)
        prev.alpha_composite(fr, (c * pw, r * ph))
    prev.save(PREVIEW_OUT, "PNG")
    print(f"Saved 8 clean l3 frames to {OUT_DIR} and preview to {PREVIEW_OUT}")


if __name__ == "__main__":
    main()
