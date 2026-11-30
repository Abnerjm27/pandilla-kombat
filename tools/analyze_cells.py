import os
from PIL import Image
import numpy as np

# Compare cells 0, 1, 2, 3 with 4, 5, 6, 7 in test_cells
for i in range(8):
    p = os.path.join(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\tools\test_cells", f"cell_{i}.png")
    im = Image.open(p).convert("RGB")
    rgb = np.asarray(im)
    r, g, b = [rgb[..., i].astype(np.float32) for i in range(3)]
    dominance = g - np.maximum(r, b)
    mask = dominance < 20
    ys, xs = np.where(mask)
    print(f"cell_{i}: y_min={ys.min()}, y_max={ys.max()}, h={ys.max()-ys.min()}, x_min={xs.min()}, x_max={xs.max()}")
