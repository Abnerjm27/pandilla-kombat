import os
import sys
from PIL import Image
import numpy as np

base_juls = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls"
CELL = 512
BASELINE = 488

def clean_frame_blobs(im_rgba):
    arr = np.array(im_rgba)
    a = arr[..., 3]
    mask = a > 25
    h, w = mask.shape
    seen = np.zeros_like(mask)
    comps = []
    
    # 8-connected components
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
        return im_rgba, None
        
    comps.sort(key=lambda c: len(c), reverse=True)
    largest = comps[0]
    
    # Center of mass of the largest component (torso)
    l_ys = [p[0] for p in largest]
    l_xs = [p[1] for p in largest]
    l_min_x, l_max_x = min(l_xs), max(l_xs)
    l_min_y, l_max_y = min(l_ys), max(l_ys)
    l_center_x = (l_min_x + l_max_x) // 2
    
    main_mask = np.zeros_like(mask)
    for y, x in largest:
        main_mask[max(0, y-1):min(h, y+2), max(0, x-1):min(w, x+2)] = True
        
    # Only keep secondary components if they are near the main body and NOT touching canvas borders
    for c in comps[1:]:
        c_ys = [p[0] for p in c]
        c_xs = [p[1] for p in c]
        min_x, max_x = min(c_xs), max(c_xs)
        min_y, max_y = min(c_ys), max(c_ys)
        
        # If it touches the canvas edges (within 15px) or is far away (>85px from body), it is bleed from neighbor!
        if min_x < 15 or max_x > w - 15 or min_y < 10 or max_y > h - 10:
            continue # Drop spill!
        if min_x >= l_min_x - 70 and max_x <= l_max_x + 70 and min_y >= l_min_y - 40 and max_y <= l_max_y + 40:
            for y, x in c:
                main_mask[max(0, y-1):min(h, y+2), max(0, x-1):min(w, x+2)] = True
                
    out_arr = arr.copy()
    out_arr[..., 3] = np.where(main_mask & (a > 25), a, 0)
    cleaned = Image.fromarray(out_arr, "RGBA")
    bb = cleaned.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
    return cleaned, bb

def clean_all():
    for anim in sorted(os.listdir(base_juls)):
        # We will replace jump_fwd with the new generator sheet when it arrives
        anim_dir = os.path.join(base_juls, anim)
        if not os.path.isdir(anim_dir):
            continue
            
        frames = sorted([f for f in os.listdir(anim_dir) if f.endswith(".png") and not f.endswith("_contact.png")])
        if not frames:
            continue
            
        cleaned_frames = []
        is_jump = "jump" in anim
        
        for f in frames:
            f_path = os.path.join(anim_dir, f)
            im = Image.open(f_path)
            cleaned, bb = clean_frame_blobs(im)
            
            if not bb:
                cleaned_frames.append(im)
                continue
                
            crop = cleaned.crop(bb)
            cw, ch = crop.size
            canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
            px = (CELL - cw) // 2
            
            if is_jump:
                # Maintain vertical air offset from the original frame's bottom
                orig_bb = im.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
                py = orig_bb[1] if orig_bb else (BASELINE - ch)
                py = max(10, min(BASELINE - ch, py))
            else:
                py = BASELINE - ch
                
            canvas.paste(crop, (px, py), crop)
            canvas.save(f_path)
            cleaned_frames.append(canvas)
            
        # Re-generate preview gif & contact
        if cleaned_frames:
            prev = []
            for fr in cleaned_frames:
                bg = Image.new("RGBA", (CELL, CELL), (70, 70, 80, 255))
                bg.alpha_composite(fr)
                prev.append(bg.convert("P", palette=Image.ADAPTIVE))
            prev[0].save(os.path.join(anim_dir, f"{anim}_preview.gif"), save_all=True,
                         append_images=prev[1:], duration=int(1000 / 14), loop=0)
                         
            grid_cols = min(4, len(cleaned_frames))
            grid_rows = (len(cleaned_frames) + grid_cols - 1) // grid_cols
            contact = Image.new("RGBA", (grid_cols * 256, grid_rows * 256), (70, 70, 80, 255))
            for i, fr in enumerate(cleaned_frames):
                contact.alpha_composite(fr.resize((256, 256), Image.LANCZOS),
                                       ((i % grid_cols) * 256, (i // grid_cols) * 256))
            contact.save(os.path.join(anim_dir, f"{anim}_contact.png"))
            print(f"CLEANED: {anim} ({len(cleaned_frames)} frames)")

if __name__ == "__main__":
    clean_all()
