import os
from PIL import Image

src = r"C:\Users\abner\.gemini\antigravity\scratch\juls_sheets"
for f in sorted(os.listdir(src)):
    if f.endswith(".png"):
        p = os.path.join(src, f)
        im = Image.open(p)
        print(f"{f:18s}: size={im.size}, mode={im.mode}")
