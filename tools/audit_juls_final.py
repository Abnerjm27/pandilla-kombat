import os
from PIL import Image
import numpy as np

base = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls"

ground_anims = {
    "block", "cast_code", "cast_sudo", "coldbrew", "crouch", 
    "espresso", "heavy", "hitstun", "idle", "ko", "l1", "l2", "l3", "sweep", "walk"
}

summary = []

for anim in sorted(os.listdir(base)):
    p = os.path.join(base, anim)
    if not os.path.isdir(p):
        continue
    files = sorted(os.listdir(p))
    pngs = [f for f in files if f.endswith(".png")]
    imports = [f for f in files if f.endswith(".import")]
    orphans = [f for f in files if not (f.endswith(".png") or f.endswith(".import"))]
    
    heights = []
    bots = []
    clips = []
    green_spills = 0
    
    for f in pngs:
        im = Image.open(os.path.join(p, f))
        arr = np.array(im)
        alpha = arr[..., 3]
        mask = alpha > 15
        ys, xs = np.where(mask)
        if len(ys) == 0:
            clips.append(f + ":EMPTY")
            continue
        min_y, max_y = ys.min(), ys.max()
        min_x, max_x = xs.min(), xs.max()
        heights.append(max_y - min_y + 1)
        bots.append(max_y)
        if min_y == 0 or max_y == 511 or min_x == 0 or max_x == 511:
            clips.append(f + ":CLIP")
        
        rgb = arr[..., :3].astype(float)
        g_dom = rgb[..., 1] - np.maximum(rgb[..., 0], rgb[..., 2])
        spill = np.sum((rgb[..., 1] > 140) & (g_dom > 40) & mask)
        green_spills += spill

    is_ground = anim in ground_anims
    ground_ok = all(b == 487 for b in bots) if is_ground else "N/A"
    
    status = "PASS (487)" if ground_ok is True else ("AIR" if ground_ok == "N/A" else "FAIL")
    summary.append((anim, len(pngs), len(imports), len(orphans), f"{np.median(heights):.1f}", status, len(clips), green_spills))

header = f"| {'Animacion':12s} | {'Frames':6s} | {'Imports':7s} | {'Huerfanos':9s} | {'Alt. Med':8s} | {'Anclaje bot':14s} | {'Recortes':8s} | {'Chroma':6s} |"
sep = "|" + "-"*14 + "|" + "-"*8 + "|" + "-"*9 + "|" + "-"*11 + "|" + "-"*10 + "|" + "-"*16 + "|" + "-"*10 + "|" + "-"*8 + "|"
print(header)
print(sep)
for s in summary:
    print(f"| {s[0]:12s} | {s[1]:6d} | {s[2]:7d} | {s[3]:9d} | {s[4]:8s} | {s[5]:14s} | {s[6]:8d} | {s[7]:6d} |")
