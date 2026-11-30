import os
from PIL import Image
import numpy as np

base = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\stages\campus_cafe"
for f in ["sky.jpg", "mid.png", "floor.png", "fg.png"]:
    p = os.path.join(base, f)
    if os.path.exists(p):
        im = Image.open(p)
        print(f"CAMPUS_CAFE {f}: size={im.size}, mode={im.mode}")
        if im.mode == "RGBA":
            a = np.array(im)[..., 3]
            ys, xs = np.where(a > 20)
            if len(ys):
                print(f"   alpha bounds: y=[{ys.min()}, {ys.max()}], x=[{xs.min()}, {xs.max()}], opaque_fraction={(a>20).mean():.3f}")
