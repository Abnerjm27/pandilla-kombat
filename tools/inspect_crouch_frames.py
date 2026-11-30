import os
import sys
from PIL import Image
import numpy as np

sys.path.append(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\tools")
from process_sheet import chroma_alpha, despill, keep_main_blob

src = r"C:\Users\abner\.gemini\antigravity\scratch\juls_sheets"
im = Image.open(os.path.join(src, "juls_crouch.png"))
W, H = im.size
cw, ch = W // 4, H // 2
for i in range(8):
    r, c = divmod(i, 4)
    cell = im.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
    rgb = np.asarray(cell.convert("RGB"))
    alpha = keep_main_blob(chroma_alpha(rgb))
    ys, xs = np.where(alpha > 0.5)
    if len(ys):
        print(f"crouch frame {i}: y_min={ys.min()}, y_max={ys.max()}, h={ys.max()-ys.min()}, x_min={xs.min()}, x_max={xs.max()}")
