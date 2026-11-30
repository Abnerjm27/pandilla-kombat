import os
from PIL import Image
import numpy as np

src = r"C:\Users\abner\.gemini\antigravity\scratch\juls_sheets"
cols, rows = 4, 2
for name in ["juls_jump.png", "juls_jump_fwd.png", "juls_jump_back.png"]:
    im = Image.open(os.path.join(src, name))
    W, H = im.size
    cw, ch = W // cols, H // rows
    print(f"=== {name} ===")
    for i in range(cols * rows):
        r, c = divmod(i, cols)
        cell = im.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
        rgb = np.asarray(cell.convert("RGB"))
        r_c, g_c, b_c = [rgb[..., i].astype(np.float32) for i in range(3)]
        dominance = g_c - np.maximum(r_c, b_c)
        alpha = 1.0 - np.clip((dominance - 30.0) / 60.0, 0.0, 1.0)
        alpha[(g_c < 90)] = 1.0
        mask = alpha > 0.5
        ys, xs = np.where(mask)
        if len(ys):
            print(f"  frame {i}: y_min={ys.min()}, y_max={ys.max()}, h={ys.max()-ys.min()}, x_min={xs.min()}, x_max={xs.max()}")
