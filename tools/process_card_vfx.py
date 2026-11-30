import os
import sys
from collections import deque
import numpy as np
from PIL import Image

src_sheet = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\casino_card_vfx_asset_sheet_1794893652083.jpg"
out_dir = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\vfx\cards"
os.makedirs(out_dir, exist_ok=True)

names = [
    "card_10s.png", "card_6h.png", "card_9d.png", "card_7c.png",
    "card_as.png", "card_back.png", "casino_chip.png", "casino_vortex.png",
]

im = Image.open(src_sheet).convert("RGB")
W, H = im.size
cw, ch = W // 4, H // 2

for idx, name in enumerate(names):
    r_idx, c_idx = divmod(idx, 4)
    cell = im.crop((c_idx * cw, r_idx * ch, (c_idx + 1) * cw, (r_idx + 1) * ch))
    rgb = np.asarray(cell)
    h, w, _ = rgb.shape
    rr, gg, bb = rgb[..., 0].astype(np.int32), rgb[..., 1].astype(np.int32), rgb[..., 2].astype(np.int32)
    is_green = (gg - np.maximum(rr, bb) > 30) & (gg > 85)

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

    # Sembrar el centro del vórtice para vaciar el agujero interior
    if name == "casino_vortex.png" and is_green[h // 2, w // 2]:
        bg[h // 2, w // 2] = True
        q.append((h // 2, w // 2))

    while q:
        cy, cx = q.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx] and is_green[ny, nx]:
                bg[ny, nx] = True
                q.append((ny, nx))

    alpha = np.where(bg, 0, 255).astype(np.uint8)
    p = np.pad(bg, 1, constant_values=True)
    near_bg = (~bg) & (p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:])
    out_rgb = rgb.copy()
    limit = np.maximum(rgb[..., 0], rgb[..., 2]).astype(np.int32) + 8
    out_rgb[..., 1] = np.where(near_bg, np.minimum(rgb[..., 1], limit), rgb[..., 1]).astype(np.uint8)
    alpha = np.where(near_bg & (gg - np.maximum(rr, bb) > 18), 128, alpha)

    rgba = Image.fromarray(np.dstack([out_rgb, alpha]), "RGBA")
    box = rgba.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox()
    if box:
        rgba = rgba.crop(box)
    out_path = os.path.join(out_dir, name)
    rgba.save(out_path, "PNG")
    print(f"Saved {name}: size={rgba.size}")
