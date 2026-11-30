import os
from PIL import Image
import numpy as np

base_juls = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls"
for d in sorted(os.listdir(base_juls)):
    p = os.path.join(base_juls, d)
    if os.path.isdir(p):
        frames = sorted([f for f in os.listdir(p) if f.endswith(".png") and not f.endswith("_contact.png")])
        if frames:
            f0 = frames[0]
            im = Image.open(os.path.join(p, f0))
            bb = im.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
            print(f"{d:12s}: frame0={f0}, size={im.size}, bbox={bb}")
