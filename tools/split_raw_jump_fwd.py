import os
from PIL import Image

src = r"C:\Users\abner\.gemini\antigravity\scratch\juls_sheets"
im = Image.open(os.path.join(src, "juls_jump_fwd.png"))
W, H = im.size
cw, ch = W // 4, H // 2

# Save each of the 8 raw cells to scratch/inspect_jump_fwd/
out_test = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\tools\test_cells"
os.makedirs(out_test, exist_ok=True)
for i in range(8):
    r, c = divmod(i, 4)
    cell = im.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
    cell.save(os.path.join(out_test, f"cell_{i}.png"))
print("Saved 8 cells to", out_test)
