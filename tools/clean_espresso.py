from PIL import Image
import numpy as np
import os

p = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls\espresso\espresso_02.png"
im = Image.open(p)
arr = np.array(im)
a = arr[..., 3]
mask = a > 25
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

comps.sort(key=lambda c: len(c), reverse=True)
print("Comps in espresso_02:", [len(c) for c in comps[:3]])

# Keep ONLY largest component
largest = comps[0]
main_mask = np.zeros_like(mask)
for y, x in largest:
    main_mask[y, x] = True

out_arr = arr.copy()
out_arr[..., 3] = np.where(main_mask, a, 0)
Image.fromarray(out_arr, "RGBA").save(p)
print("Cleaned espresso_02 to single largest component!")
