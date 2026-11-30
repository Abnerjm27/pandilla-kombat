import os
import sys
from PIL import Image
import numpy as np

# Import chroma_alpha, despill, keep_main_blob from process_sheet
sys.path.append(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\tools")
from process_sheet import chroma_alpha, despill, keep_main_blob

src = r"C:\Users\abner\.gemini\antigravity\scratch\juls_sheets"
im = Image.open(os.path.join(src, "juls_l1.png"))
W, H = im.size
cw, ch = W // 4, H // 2
cell = im.crop((0, 0, cw, ch))
rgb = np.asarray(cell.convert("RGB"))
alpha = chroma_alpha(rgb)
alpha = keep_main_blob(alpha)
clean = despill(rgb, alpha)
out = np.dstack([clean, (alpha * 255).astype(np.uint8)])
img = Image.fromarray(out, "RGBA")
bb = img.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
print("Processed cell bbox:", bb, "w =", bb[2]-bb[0], "h =", bb[3]-bb[1])
