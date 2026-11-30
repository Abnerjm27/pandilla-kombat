import os
from PIL import Image
import numpy as np

anim_dir = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls\jump_fwd"
frames = sorted([f for f in os.listdir(anim_dir) if f.endswith(".png") and not f.endswith("_contact.png")])
for f in frames:
    im = Image.open(os.path.join(anim_dir, f))
    bb = im.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
    print(f, "bbox=", bb, "w=", bb[2]-bb[0] if bb else 0, "h=", bb[3]-bb[1] if bb else 0)
