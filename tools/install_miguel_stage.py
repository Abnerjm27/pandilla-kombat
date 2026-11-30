import os
from collections import deque
import numpy as np
from PIL import Image

BASE_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
OUT_DIR = os.path.join(BASE_DIR, "assets", "stages", "miguel_debate")
os.makedirs(OUT_DIR, exist_ok=True)

SKY_SRC = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1794971287550_c9e7b516.jpg"
MID_SRC = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1794971287543_e7203e62.jpg"
FLOOR_SRC = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1794971287528_2d2bd595.jpg"
FG_SRC = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1794971287523_ea2de506.jpg"


def chroma_to_png(src_path: str, out_path: str, flood_center: bool = False) -> None:
    im = Image.open(src_path).convert("RGB")
    rgb = np.asarray(im)
    h, w, _ = rgb.shape
    r, g, b = rgb[..., 0].astype(np.int32), rgb[..., 1].astype(np.int32), rgb[..., 2].astype(np.int32)
    dom = g - np.maximum(r, b)
    is_green = (dom > 24) & (g > 75)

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
    if flood_center and is_green[h // 2, w // 2] and not bg[h // 2, w // 2]:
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
    limit = np.maximum(r, b) + 12
    out_rgb[..., 1] = np.where(near_bg | (dom > 18), np.minimum(g, limit), g).astype(np.uint8)
    alpha = np.where(near_bg & (dom > 14), 128, alpha).astype(np.uint8)

    out_im = Image.fromarray(np.dstack([out_rgb, alpha]), "RGBA")
    out_im.save(out_path, "PNG")
    print(f"Saved {out_path} ({out_im.size[0]}x{out_im.size[1]})")


def main() -> None:
    sky = Image.open(SKY_SRC).convert("RGB")
    sky_path = os.path.join(OUT_DIR, "sky.jpg")
    sky.save(sky_path, "JPEG", quality=92)
    print(f"Saved {sky_path} ({sky.size[0]}x{sky.size[1]})")

    chroma_to_png(MID_SRC, os.path.join(OUT_DIR, "mid.png"), False)
    chroma_to_png(FLOOR_SRC, os.path.join(OUT_DIR, "floor.png"), False)
    chroma_to_png(FG_SRC, os.path.join(OUT_DIR, "fg.png"), True)


if __name__ == "__main__":
    main()
