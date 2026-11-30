import os
import sys
from PIL import Image
import numpy as np

sys.path.append(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\tools")
from process_sheet import chroma_alpha, despill, keep_main_blob

src_sheet = r"C:\Users\abner\.gemini\antigravity\scratch\juls_sheets\juls_jump_fwd.png"
dst_dir = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls\jump_fwd"

CELL = 512
BASELINE = 488
FIXED_SCALE = 445.0 / 425.0

im_sheet = Image.open(src_sheet).convert("RGB")
W, H = im_sheet.size
cols, rows = 4, 2
cw, ch = W // cols, H // rows

# Extract and clean all 8 raw cells
raw_cells = []
for i in range(8):
    r, c = divmod(i, cols)
    cell = im_sheet.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
    rgb = np.asarray(cell)
    alpha = keep_main_blob(chroma_alpha(rgb))
    clean = despill(rgb, alpha)
    out_arr = np.dstack([clean, (alpha * 255).astype(np.uint8)])
    f_img = Image.fromarray(out_arr, "RGBA")
    
    # Filter boundary bleeds
    a = out_arr[..., 3]
    mask = a > 25
    ys, xs = np.where(mask)
    if len(xs):
        bb = (xs.min(), ys.min(), xs.max(), ys.max())
    else:
        bb = (0, 0, cw, ch)
    raw_cells.append((f_img, bb))

# Proper 8-frame jump sequence mapping:
# (cell_index, target_feet_y)
# Takeoff -> Launch -> Rising -> Peak Apex -> Float Apex -> Descend -> Near Ground -> Touchdown
jump_sequence = [
    (0, BASELINE),        # Frame 0: Takeoff crouch (on ground)
    (1, BASELINE - 45),   # Frame 1: Launch upward
    (5, BASELINE - 95),   # Frame 2: Rising arc
    (2, BASELINE - 148),  # Frame 3: Peak Apex tuck (max height!)
    (6, BASELINE - 142),  # Frame 4: Float Apex tuck
    (3, BASELINE - 85),   # Frame 5: Descending through air
    (7, BASELINE - 35),   # Frame 6: Near ground contact
    (4, BASELINE),        # Frame 7: Touchdown landing compression (on ground)
]

final_frames = []
for frame_idx, (cell_idx, feet_y) in enumerate(jump_sequence):
    f_img, bb = raw_cells[cell_idx]
    crop = f_img.crop(bb)
    nw = max(1, int(crop.width * FIXED_SCALE))
    nh = max(1, int(crop.height * FIXED_SCALE))
    crop = crop.resize((nw, nh), Image.LANCZOS)
    
    canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    px = (CELL - nw) // 2
    py = feet_y - nh
    py = max(10, min(BASELINE - nh, py))
    
    canvas.paste(crop, (px, py), crop)
    out_path = os.path.join(dst_dir, f"jump_fwd_{frame_idx:02d}.png")
    canvas.save(out_path)
    final_frames.append(canvas)
    print(f"jump_fwd_{frame_idx:02d}.png: from cell_{cell_idx}, feet_y={feet_y}, nh={nh}, nw={nw}")

# Save preview and contact
prev = []
for fr in final_frames:
    bg = Image.new("RGBA", (CELL, CELL), (70, 70, 80, 255))
    bg.alpha_composite(fr)
    prev.append(bg.convert("P", palette=Image.ADAPTIVE))
prev[0].save(os.path.join(dst_dir, "jump_fwd_preview.gif"), save_all=True,
             append_images=prev[1:], duration=int(1000 / 14), loop=0)

contact = Image.new("RGBA", (4 * 256, 2 * 256), (70, 70, 80, 255))
for i, fr in enumerate(final_frames):
    contact.alpha_composite(fr.resize((256, 256), Image.LANCZOS), ((i % 4) * 256, (i // 4) * 256))
contact.save(os.path.join(dst_dir, "jump_fwd_contact.png"))
print("Successfully rebuilt jump_fwd!")
