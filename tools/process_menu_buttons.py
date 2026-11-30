import os
import sys
from collections import deque
import numpy as np
from PIL import Image

out_dir = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\ui"
os.makedirs(out_dir, exist_ok=True)

buttons = [
    ("btn_volver.png", r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1794886820111_5b81e7e7.jpg"),
    ("btn_salir.png", r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1794886820289_dfcb6fcb.jpg"),
    ("btn_historia.png", r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1794886820287_a381ca64.jpg"),
    ("btn_versus.png", r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1794886820287_a381ca64.jpg".replace("a381ca64", "4e7818f0").replace("820287", "820292")),
]

def flood_chroma_remove(img_path: str, out_path: str) -> None:
    im = Image.open(img_path).convert("RGB")
    rgb = np.asarray(im)
    h, w, _ = rgb.shape
    r, g, b = rgb[..., 0].astype(np.int32), rgb[..., 1].astype(np.int32), rgb[..., 2].astype(np.int32)
    is_green = (g - np.maximum(r, b) > 35) & (g > 90)

    # Flood fill only from outer borders so interior green of btn_versus stays 100% opaque
    bg = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        if is_green[0, x]:
            bg[0, x] = True
            q.append((0, x))
        if is_green[h - 1, x]:
            bg[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(h):
        if is_green[y, 0] and not bg[y, 0]:
            bg[y, 0] = True
            q.append((y, 0))
        if is_green[y, w - 1] and not bg[y, w - 1]:
            bg[y, w - 1] = True
            q.append((y, w - 1))

    while q:
        cy, cx = q.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx] and is_green[ny, nx]:
                bg[ny, nx] = True
                q.append((ny, nx))

    # Soft edge anti-aliasing 1px around the bg boundary
    alpha = np.where(bg, 0, 255).astype(np.uint8)
    # Despill ONLY on pixels adjacent to bg
    p = np.pad(bg, 1, constant_values=True)
    near_bg = (~bg) & (p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:])
    out_rgb = rgb.copy()
    limit = np.maximum(rgb[..., 0], rgb[..., 2]).astype(np.int32) + 8
    out_rgb[..., 1] = np.where(near_bg, np.minimum(rgb[..., 1], limit), rgb[..., 1]).astype(np.uint8)
    alpha = np.where(near_bg & (g - np.maximum(r, b) > 20), 140, alpha)

    rgba = Image.fromarray(np.dstack([out_rgb, alpha]), "RGBA")
    bb = rgba.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox()
    if bb:
        rgba = rgba.crop(bb)
    rgba.save(out_path, "PNG")
    print(f"Saved {out_path} -> size {rgba.size}")

for name, src in buttons:
    flood_chroma_remove(src, os.path.join(out_dir, name))
