import os
from PIL import Image
import numpy as np

src = r"C:\Users\abner\.gemini\antigravity\scratch\juls_sheets"
im = Image.open(os.path.join(src, "juls_idle.png"))
W, H = im.size
cw, ch = W // 4, H // 2
for i in range(8):
    r, c = divmod(i, 4)
    cell = im.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
    rgb = np.asarray(cell.convert("RGB"))
    r_c, g_c, b_c = [rgb[..., i].astype(np.float32) for i in range(3)]
    dominance = g_c - np.maximum(r_c, b_c)
    alpha = 1.0 - np.clip((dominance - 30.0) / 60.0, 0.0, 1.0)
    alpha[(g_c < 90)] = 1.0
    ys, xs = np.where(alpha > 0.5)
    print(f"idle frame {i}: y_min={ys.min()}, y_max={ys.max()}, h={ys.max()-ys.min()}")
