import os
import sys
from PIL import Image
import numpy as np

sys.path.append(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\tools")
from process_sheet import chroma_alpha, despill, keep_main_blob

src = r"C:\Users\abner\.gemini\antigravity\scratch\juls_sheets"
CELL = 512
BASELINE = 488
FIXED_SCALE = 445.0 / 425.0

def process_test(sheet_name):
    im = Image.open(os.path.join(src, sheet_name))
    W, H = im.size
    cols, rows = 4, 2
    cw, ch = W // cols, H // rows
    
    results = []
    for i in range(cols * rows):
        r, c = divmod(i, cols)
        cell = im.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
        rgb = np.asarray(cell.convert("RGB"))
        alpha = keep_main_blob(chroma_alpha(rgb))
        clean = despill(rgb, alpha)
        out = np.dstack([clean, (alpha * 255).astype(np.uint8)])
        f = Image.fromarray(out, "RGBA")
        
        bb = f.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
        if not bb:
            continue
        crop = f.crop(bb)
        nw, nh = int(crop.width * FIXED_SCALE), int(crop.height * FIXED_SCALE)
        crop = crop.resize((nw, nh), Image.LANCZOS)
        
        raw_ground = 460
        raw_foot = bb[3]
        air_offset = max(0, raw_ground - raw_foot)
        py = BASELINE - nh - int(air_offset * FIXED_SCALE)
        py = max(10, min(BASELINE - nh, py))
        px = (CELL - nw) // 2
        
        canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        canvas.paste(crop, (px, py), crop)
        c_bb = canvas.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
        results.append((c_bb, nh, nw))
        
    print(f"=== {sheet_name} ===")
    for idx, (c_bb, nh, nw) in enumerate(results):
        print(f"  frame {idx}: canvas_bbox={c_bb}, height={nh}, width={nw}")

process_test("juls_jump_fwd.png")
process_test("juls_jump_back.png")
