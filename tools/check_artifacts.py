import os
from PIL import Image
import numpy as np

base = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls"
for anim in sorted(os.listdir(base)):
    p = os.path.join(base, anim)
    if os.path.isdir(p):
        for f in sorted(os.listdir(p)):
            if f.endswith(".png") and not f.endswith("_contact.png"):
                im = Image.open(os.path.join(p, f))
                a = np.array(im)[..., 3]
                mask = a > 30
                # check connected components
                # simple bounding boxes or disconnected pixels far from center
                ys, xs = np.where(mask)
                if len(xs):
                    # Check if there are pixels at the extreme left or right edge (x < 15 or x > 495)
                    left_edge = np.sum(mask[:, :25])
                    right_edge = np.sum(mask[:, -25:])
                    if left_edge > 0 or right_edge > 0:
                        print(f"EDGE ARTIFACT in {anim}/{f}: left={left_edge}, right={right_edge}")
