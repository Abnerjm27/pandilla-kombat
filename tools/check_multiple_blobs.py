import os
from PIL import Image
import numpy as np

base = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls"

def get_components(mask):
    h, w = mask.shape
    seen = np.zeros_like(mask)
    comps = []
    for y in range(h):
        for x in range(w):
            if mask[y, x] and not seen[y, x]:
                stack = [(y, x)]
                seen[y, x] = True
                comp = []
                while stack:
                    cy, cx = stack.pop()
                    comp.append((cy, cx))
                    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                            seen[ny, nx] = True
                            stack.append((ny, nx))
                comps.append(comp)
    return comps

for anim in sorted(os.listdir(base)):
    p = os.path.join(base, anim)
    if os.path.isdir(p):
        for f in sorted(os.listdir(p)):
            if f.endswith(".png") and not f.endswith("_contact.png"):
                im = Image.open(os.path.join(p, f))
                a = np.array(im)[..., 3]
                mask = a > 30
                comps = get_components(mask)
                big_comps = [c for c in comps if len(c) > 300]
                if len(big_comps) > 1:
                    sizes = sorted([len(c) for c in big_comps], reverse=True)
                    print(f"MULTIPLE BLOBS in {anim}/{f}: sizes={sizes}")
