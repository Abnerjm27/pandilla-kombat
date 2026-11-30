import os
import sys
from PIL import Image
import numpy as np

sys.path.append(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\tools")
from process_sheet import chroma_alpha, despill, keep_main_blob

src_dir = r"C:\Users\abner\.gemini\antigravity\scratch\juls_sheets"
out_base = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls"

CELL = 512
BASELINE = 488
FIXED_SCALE = 445.0 / 425.0 # 1.0470588

ANIMS = [
    # (sheet_name, anim_folder, n_frames, is_jump)
    ("juls_idle.png", "idle", 8, False),
    ("juls_walk.png", "walk", 8, False),
    ("juls_crouch.png", "crouch", 4, False), # 4 frames for crouch
    ("juls_jump.png", "jump", 8, True),
    ("juls_jump_fwd.png", "jump_fwd", 8, True),
    ("juls_jump_back.png", "jump_back", 8, True),
    ("juls_l1.png", "l1", 8, False),
    ("juls_l2.png", "l2", 8, False),
    ("juls_l3.png", "l3", 8, False),
    ("juls_heavy.png", "heavy", 8, False),
    ("juls_block.png", "block", 8, False),
    ("juls_cast_code.png", "cast_code", 8, False),
    ("juls_espresso.png", "espresso", 8, False),
]

def reprocess():
    cols, rows = 4, 2
    for sheet_file, anim_name, n_frames, is_jump in ANIMS:
        sheet_path = os.path.join(src_dir, sheet_file)
        if not os.path.exists(sheet_path):
            print(f"MISSING: {sheet_path}")
            continue
            
        dest_dir = os.path.join(out_base, anim_name)
        os.makedirs(dest_dir, exist_ok=True)
        
        # Clean existing files
        for f in os.listdir(dest_dir):
            if f.startswith(f"{anim_name}_") and (f.endswith(".png") or f.endswith(".import")):
                try:
                    os.remove(os.path.join(dest_dir, f))
                except Exception:
                    pass

        im = Image.open(sheet_path).convert("RGB")
        W, H = im.size
        cw, ch = W // cols, H // rows
        
        finals = []
        for i in range(n_frames):
            r, c = divmod(i, cols)
            cell = im.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
            rgb = np.asarray(cell)
            alpha = keep_main_blob(chroma_alpha(rgb))
            clean = despill(rgb, alpha)
            out_arr = np.dstack([clean, (alpha * 255).astype(np.uint8)])
            f_img = Image.fromarray(out_arr, "RGBA")
            
            bb = f_img.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
            if not bb:
                bb = (0, 0, cw, ch)
            crop = f_img.crop(bb)
            nw = max(1, int(crop.width * FIXED_SCALE))
            nh = max(1, int(crop.height * FIXED_SCALE))
            crop = crop.resize((nw, nh), Image.LANCZOS)
            
            canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
            px = (CELL - nw) // 2
            if is_jump:
                raw_ground = 460
                raw_foot = bb[3]
                air_offset = max(0, raw_ground - raw_foot)
                py = BASELINE - nh - int(air_offset * FIXED_SCALE)
                py = max(10, min(BASELINE - nh, py))
            else:
                py = BASELINE - nh
                
            canvas.paste(crop, (px, py), crop)
            frame_path = os.path.join(dest_dir, f"{anim_name}_{i:02d}.png")
            canvas.save(frame_path)
            finals.append(canvas)
            
        # Preview gif and contact sheet
        if finals:
            prev = []
            for fr in finals:
                bg = Image.new("RGBA", (CELL, CELL), (70, 70, 80, 255))
                bg.alpha_composite(fr)
                prev.append(bg.convert("P", palette=Image.ADAPTIVE))
            prev[0].save(os.path.join(dest_dir, f"{anim_name}_preview.gif"), save_all=True,
                         append_images=prev[1:], duration=int(1000 / 14), loop=0)
                         
            grid_cols = min(4, len(finals))
            grid_rows = (len(finals) + grid_cols - 1) // grid_cols
            contact = Image.new("RGBA", (grid_cols * 256, grid_rows * 256), (70, 70, 80, 255))
            for i, fr in enumerate(finals):
                contact.alpha_composite(fr.resize((256, 256), Image.LANCZOS),
                                       ((i % grid_cols) * 256, (i // grid_cols) * 256))
            contact.save(os.path.join(dest_dir, f"{anim_name}_contact.png"))
            print(f"OK: {anim_name} -> {len(finals)} frames processed in {dest_dir}")

if __name__ == "__main__":
    reprocess()
