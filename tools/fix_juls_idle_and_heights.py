import os
from PIL import Image
import numpy as np

base_juls = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls"
CELL = 512
BASELINE = 488
TARGET_STANDING_H = 445.0

# 1. Fix idle_01.png (swollen shoulder glitch) using idle_00 shifted 1px down/clean breathing transition
idle_dir = os.path.join(base_juls, "idle")
f0 = Image.open(os.path.join(idle_dir, "idle_00.png"))
f2 = Image.open(os.path.join(idle_dir, "idle_02.png"))
# Create a clean intermediate frame from f0 with 1px subtle vertical compression for smooth breathing
bb0 = f0.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
if bb0:
    crop0 = f0.crop(bb0)
    nw, nh = crop0.width, max(1, crop0.height - 2)
    crop_mid = crop0.resize((nw, nh), Image.LANCZOS)
    canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    canvas.paste(crop_mid, ((CELL - nw) // 2, BASELINE - nh), crop_mid)
    canvas.save(os.path.join(idle_dir, "idle_01.png"))
    print("Fixed idle_01.png (removed shoulder glitch)")

# 2. Per-animation scale calibration for standing poses so avg height == 445px
standing_anims = ["idle", "walk", "block", "l1", "l2", "l3", "heavy", "cast_code", "espresso"]

for anim in standing_anims:
    adir = os.path.join(base_juls, anim)
    if not os.path.isdir(adir):
        continue
    frames = sorted([f for f in os.listdir(adir) if f.endswith(".png") and not f.endswith("_contact.png")])
    if not frames:
        continue
        
    heights = []
    imgs = []
    for f in frames:
        im = Image.open(os.path.join(adir, f))
        bb = im.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
        imgs.append((f, im, bb))
        if bb:
            heights.append(bb[3] - bb[1])
            
    if not heights:
        continue
        
    # Use median height of the animation to avoid outliers
    sorted_h = sorted(heights)
    med_h = sorted_h[len(sorted_h) // 2]
    scale_factor = TARGET_STANDING_H / float(med_h)
    
    # Only rescale if off by more than 1%
    if abs(scale_factor - 1.0) > 0.01:
        finals = []
        for f, im, bb in imgs:
            if not bb:
                finals.append(im)
                continue
            crop = im.crop(bb)
            nw = min(CELL - 16, max(1, int(crop.width * scale_factor)))
            nh = min(BASELINE - 10, max(1, int(crop.height * scale_factor)))
            crop_resized = crop.resize((nw, nh), Image.LANCZOS)
            canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
            px = (CELL - nw) // 2
            py = BASELINE - nh
            canvas.paste(crop_resized, (px, py), crop_resized)
            canvas.save(os.path.join(adir, f))
            finals.append(canvas)
        print(f"Rescaled {anim:10s}: med_h {med_h} -> {TARGET_STANDING_H:.0f} (factor {scale_factor:.3f})")
    else:
        finals = [im for _, im, _ in imgs]
        print(f"Kept     {anim:10s}: med_h {med_h}")
        
    # Update preview gif & contact sheet
    if finals:
        prev = []
        for fr in finals:
            bg = Image.new("RGBA", (CELL, CELL), (70, 70, 80, 255))
            bg.alpha_composite(fr)
            prev.append(bg.convert("P", palette=Image.ADAPTIVE))
        prev[0].save(os.path.join(adir, f"{anim}_preview.gif"), save_all=True,
                     append_images=prev[1:], duration=int(1000 / 14), loop=0)
                     
        grid_cols = min(4, len(finals))
        grid_rows = (len(finals) + grid_cols - 1) // grid_cols
        contact = Image.new("RGBA", (grid_cols * 256, grid_rows * 256), (70, 70, 80, 255))
        for i, fr in enumerate(finals):
            contact.alpha_composite(fr.resize((256, 256), Image.LANCZOS), ((i % grid_cols) * 256, (i // grid_cols) * 256))
        contact.save(os.path.join(adir, f"{anim}_contact.png"))
