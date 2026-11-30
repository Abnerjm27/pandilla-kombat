import os
import sys
import numpy as np
from PIL import Image

sys.path.append(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\tools")
from process_sheet import chroma_alpha, despill, keep_main_blob

src_sheet = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\juls_jump_forward_sheet_1794892801173.jpg"
dst_dir = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls\jump_fwd"
os.makedirs(dst_dir, exist_ok=True)

CELL = 512
BASELINE = 488
TARGET_STANDING_H = 445.0

im = Image.open(src_sheet).convert("RGB")
W, H = im.size
cols, rows = 4, 2
cw, ch = W // cols, H // rows

for old in os.listdir(dst_dir):
    if old.startswith("jump_fwd_") and old.endswith((".png", ".import")):
        os.remove(os.path.join(dst_dir, old))

raw_frames = []
for i in range(8):
    r, c = divmod(i, cols)
    cell = im.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
    rgb = np.asarray(cell)
    alpha = keep_main_blob(chroma_alpha(rgb))
    alpha = np.where(alpha < 0.15, 0.0, alpha)
    clean = despill(rgb, alpha)
    rgba = Image.fromarray(np.dstack([clean, (alpha * 255).astype(np.uint8)]), "RGBA")
    bb = rgba.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox()
    raw_frames.append((rgba, bb))

# Calibrar la escala usando el cuadro 7 (pose de pie en recuperación) -> 445px
stand_bb = raw_frames[7][1]
stand_h = (stand_bb[3] - stand_bb[1]) if stand_bb else 340
scale = TARGET_STANDING_H / float(stand_h)
print(f"jump_fwd frame 7 standing_h={stand_h} -> scale={scale:.4f}")

# Posiciones Y de los pies en la parábola natural de salto (0=suelo, 7=suelo)
feet_offsets = [0, 42, 95, 130, 115, 72, 0, 0]

finals = []
for i, (rgba, bb) in enumerate(raw_frames):
    if not bb:
        continue
    crop = rgba.crop(bb)
    nw = min(CELL - 16, max(1, int(crop.width * scale)))
    nh = min(BASELINE - 10, max(1, int(crop.height * scale)))
    if nh != int(crop.height * scale):
        s_adj = nh / float(crop.height)
        nw = max(1, int(crop.width * s_adj))
    crop_r = crop.resize((nw, nh), Image.LANCZOS)

    canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    px = (CELL - nw) // 2
    py = max(10, min(BASELINE - nh, BASELINE - nh - feet_offsets[i]))
    canvas.paste(crop_r, (px, py), crop_r)
    canvas.save(os.path.join(dst_dir, f"jump_fwd_{i:02d}.png"))
    finals.append(canvas)
    print(f"  jump_fwd_{i:02d}.png: size=({nw},{nh}), pos=({px},{py})")

if finals:
    prev = []
    for fr in finals:
        bg = Image.new("RGBA", (CELL, CELL), (70, 70, 80, 255))
        bg.alpha_composite(fr)
        prev.append(bg.convert("P", palette=Image.ADAPTIVE))
    prev[0].save(os.path.join(dst_dir, "jump_fwd_preview.gif"), save_all=True,
                 append_images=prev[1:], duration=int(1000 / 12), loop=0)
    contact = Image.new("RGBA", (4 * 256, 2 * 256), (70, 70, 80, 255))
    for i, fr in enumerate(finals):
        contact.alpha_composite(fr.resize((256, 256), Image.LANCZOS), ((i % 4) * 256, (i // 4) * 256))
    contact.save(os.path.join(dst_dir, "jump_fwd_contact.png"))
    print("OK jump_fwd v2 procesado!")
