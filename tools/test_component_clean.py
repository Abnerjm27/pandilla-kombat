import os
from PIL import Image
import numpy as np

def clean_only_largest_component(img_rgba):
    arr = np.array(img_rgba)
    a = arr[..., 3]
    mask = a > 25
    h, w = mask.shape
    seen = np.zeros_like(mask)
    comps = []
    
    # Quick connected components
    for y in range(0, h, 2):
        for x in range(0, w, 2):
            if mask[y, x] and not seen[y, x]:
                stack = [(y, x)]
                seen[y, x] = True
                comp = []
                while stack:
                    cy, cx = stack.pop()
                    comp.append((cy, cx))
                    for dy, dx in ((2, 0), (-2, 0), (0, 2), (0, -2)):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                            seen[ny, nx] = True
                            stack.append((ny, nx))
                comps.append(comp)
                
    if not comps:
        return img_rgba
        
    # Find the largest component (main character)
    comps.sort(key=lambda c: len(c), reverse=True)
    largest = comps[0]
    
    # Create mask of only the largest component (and any subcomponents within 30px of it)
    main_mask = np.zeros_like(mask)
    for y, x in largest:
        main_mask[max(0, y-1):min(h, y+2), max(0, x-1):min(w, x+2)] = True
        
    # Check if other comps are cards or effects close to main character (not touching edges)
    for c in comps[1:]:
        c_ys = [p[0] for p in c]
        c_xs = [p[1] for p in c]
        min_x, max_x = min(c_xs), max(c_xs)
        min_y, max_y = min(c_ys), max(c_ys)
        # If it touches cell boundary (x < 10 or x > w-10), it is a spill from another frame!
        if min_x < 10 or max_x > w - 10 or min_y < 5 or max_y > h - 5:
            continue # Drop boundary bleed!
        # If it's close to the main body (e.g. within 40px), keep it (e.g. floating cards)
        # Otherwise discard it!
        l_min_x = min(p[1] for p in largest)
        l_max_x = max(p[1] for p in largest)
        if min_x >= l_min_x - 60 and max_x <= l_max_x + 60:
            for y, x in c:
                main_mask[max(0, y-1):min(h, y+2), max(0, x-1):min(w, x+2)] = True
                
    out_arr = arr.copy()
    out_arr[..., 3] = np.where(main_mask & (a > 25), a, 0)
    return Image.fromarray(out_arr, "RGBA")

p = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls\cast_code\cast_code_02.png"
im = Image.open(p)
cleaned = clean_only_largest_component(im)
bb_old = im.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
bb_new = cleaned.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
print("cast_code_02 bbox before:", bb_old, "w=", bb_old[2]-bb_old[0])
print("cast_code_02 bbox after :", bb_new, "w=", bb_new[2]-bb_new[0])
