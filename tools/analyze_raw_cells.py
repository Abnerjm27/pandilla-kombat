import os
from PIL import Image
import numpy as np

src = r"C:\Users\abner\.gemini\antigravity\scratch\juls_sheets"
cols, rows = 4, 2
for f in sorted(os.listdir(src)):
    if not f.endswith(".png"): continue
    im = Image.open(os.path.join(src, f))
    W, H = im.size
    cw, ch = W // cols, H // rows
    # Take first cell
    cell = im.crop((0, 0, cw, ch))
    rgb = np.asarray(cell.convert("RGB"))
    # Chroma alpha
    r, g, b = [rgb[..., i].astype(np.float32) for i in range(3)]
    dominance = g - np.maximum(r, b)
    alpha = 1.0 - np.clip((dominance - 30.0) / 60.0, 0.0, 1.0)
    alpha[(g < 90)] = 1.0
    mask = alpha > 0.5
    ys, xs = np.where(mask)
    if len(ys):
        char_h = ys.max() - ys.min()
        char_w = xs.max() - xs.min()
        print(f"{f:18s}: raw cell size=({cw},{ch}), char bbox height={char_h}, char width={char_w}")
