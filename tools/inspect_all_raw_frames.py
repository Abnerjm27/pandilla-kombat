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
    heights = []
    widths = []
    for r in range(rows):
        for c in range(cols):
            cell = im.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
            rgb = np.asarray(cell.convert("RGB"))
            r_c, g_c, b_c = [rgb[..., i].astype(np.float32) for i in range(3)]
            dominance = g_c - np.maximum(r_c, b_c)
            alpha = 1.0 - np.clip((dominance - 30.0) / 60.0, 0.0, 1.0)
            alpha[(g_c < 90)] = 1.0
            mask = alpha > 0.5
            ys, xs = np.where(mask)
            if len(ys):
                heights.append(ys.max() - ys.min())
                widths.append(xs.max() - xs.min())
    if heights:
        print(f"{f:18s}: heights={heights}")
