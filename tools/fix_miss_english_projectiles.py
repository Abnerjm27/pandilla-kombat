"""Limpia chispas perdidas en bordes y re-encuadra verb_proj y exam_proj de Miss English."""
import os
from collections import deque
from PIL import Image
import numpy as np


BASE_DIR = "assets/vfx/miss_english"


def clean_stray_components(arr: np.ndarray, min_area: int = 35, max_dist_from_main: float = 160.0) -> np.ndarray:
    """Elimina islas diminutas lejos del núcleo principal del proyectil."""
    out = arr.copy()
    H, W = out.shape[:2]
    fg = out[:, :, 3] > 20
    visited = np.zeros((H, W), dtype=bool)
    comps = []
    for y in range(H):
        for x in range(W):
            if fg[y, x] and not visited[y, x]:
                q = deque([(y, x)])
                visited[y, x] = True
                pts = []
                while q:
                    cy, cx = q.popleft()
                    pts.append((cy, cx))
                    for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (-1, 1), (1, -1), (1, 1)):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < H and 0 <= nx < W and fg[ny, nx] and not visited[ny, nx]:
                            visited[ny, nx] = True
                            q.append((ny, nx))
                comps.append(pts)
    if not comps:
        return out
    main_comp = max(comps, key=len)
    mys = [p[0] for p in main_comp]
    mxs = [p[1] for p in main_comp]
    x0_m, x1_m = min(mxs), max(mxs)
    y0_m, y1_m = min(mys), max(mys)
    cy_main = (y0_m + y1_m) * 0.5
    cx_main = (x0_m + x1_m) * 0.5

    for pts in comps:
        if pts is main_comp:
            continue
        pys = [p[0] for p in pts]
        pxs = [p[1] for p in pts]
        cy = (min(pys) + max(pys)) * 0.5
        cx = (min(pxs) + max(pxs)) * 0.5
        dist = ((cy - cy_main) ** 2 + (cx - cx_main) ** 2) ** 0.5
        dx_box = max(0, x0_m - max(pxs), min(pxs) - x1_m)
        dy_box = max(0, y0_m - max(pys), min(pys) - y1_m)
        gap_box = (dx_box ** 2 + dy_box ** 2) ** 0.5
        near_edge = min(pxs) <= 28 or max(pxs) >= W - 29 or min(pys) <= 18 or max(pys) >= H - 19
        if len(pts) < min_area or (near_edge and len(pts) < 160) or (gap_box > 18 and len(pts) < 140) or dist > max_dist_from_main:
            for py, px in pts:
                out[py, px] = [0, 0, 0, 0]
    return out


def reframe_sprite(path: str, fill_frac: float) -> tuple[int, int, int, int]:
    im = Image.open(path).convert("RGBA")
    W, H = im.size
    arr = clean_stray_components(np.array(im))
    a = arr[:, :, 3] > 20
    ys, xs = np.where(a)
    if len(ys) == 0:
        return (W, H, 0, 0)
    x0, x1 = int(xs.min()), int(xs.max()) + 1
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    crop = Image.fromarray(arr[y0:y1, x0:x1], "RGBA")
    cw, ch = crop.size
    target_max = int(round(min(W, H) * fill_frac))
    scale = target_max / max(cw, ch)
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(ch * scale)))
    resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = (W - nw) // 2
    py = (H - nh) // 2
    canvas.paste(resized, (px, py), resized)
    canvas.save(path)
    return (W, H, nw, nh)


def main() -> None:
    targets = {
        "verb_proj": {0: 0.72, 1: 0.88, 2: 0.88, 3: 0.88, 4: 0.88, 5: 0.88, 6: 0.90, 7: 0.90},
        "exam_proj": {0: 0.74, 1: 0.88, 2: 0.88, 3: 0.88, 4: 0.88, 5: 0.88, 6: 0.90, 7: 0.90},
    }
    for pref, frac_map in targets.items():
        for i in range(8):
            p = os.path.join(BASE_DIR, f"{pref}_{i:02d}.png")
            if not os.path.exists(p):
                continue
            W, H, nw, nh = reframe_sprite(p, frac_map[i])
            print(f"{pref}_{i:02d}: {nw}x{nh} inside {W}x{H} ({nw/W*100:.0f}%x{nh/H*100:.0f}%)")


if __name__ == "__main__":
    main()
