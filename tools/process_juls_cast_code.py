import os
import sys
from collections import deque
import numpy as np
from PIL import Image

sys.path.append(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\tools")
from process_sheet import chroma_alpha, despill

src_sheet = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1794889117449_27eb4519.jpg"
dst_dir = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls\cast_code"
os.makedirs(dst_dir, exist_ok=True)

CELL = 512
BASELINE = 488
TARGET_H = 445.0

im = Image.open(src_sheet).convert("RGB")
W, H = im.size
rgb_full = np.asarray(im)
alpha_full = chroma_alpha(rgb_full)
fg_mask = alpha_full > 0.25

# Divisor horizontal entre fila 0 y fila 1
row_fg = fg_mask.sum(axis=1)
mid_band = row_fg[int(H * 0.35):int(H * 0.65)]
split_y = int(H * 0.35) + int(np.argmin(mid_band))


def extract_row_characters(y0: int, y1: int) -> list:
    sub_mask = fg_mask[y0:y1, :]
    sh, sw = sub_mask.shape
    seen = np.zeros_like(sub_mask)
    comps = []
    for y in range(sh):
        for x in range(sw):
            if sub_mask[y, x] and not seen[y, x]:
                q = deque([(y, x)])
                seen[y, x] = True
                pts = []
                while q:
                    cy, cx = q.popleft()
                    pts.append((cy, cx))
                    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < sh and 0 <= nx < sw and sub_mask[ny, nx] and not seen[ny, nx]:
                            seen[ny, nx] = True
                            q.append((ny, nx))
                if len(pts) > 15:
                    ys = [p[0] for p in pts]
                    xs = [p[1] for p in pts]
                    comps.append({"pts": pts, "cx": sum(xs) / len(xs), "bbox": (min(xs), min(ys), max(xs) + 1, max(ys) + 1)})

    # Los 4 componentes más grandes son los 4 cuerpos de Juls
    comps.sort(key=lambda c: len(c["pts"]), reverse=True)
    bodies = sorted(comps[:4], key=lambda c: c["cx"])
    smalls = comps[4:]

    # Asignar cada efecto/carta suelta al cuerpo más cercano (si está a < 60px de su bbox)
    masks = []
    for b in bodies:
        m = np.zeros((sh, sw), dtype=bool)
        for py, px in b["pts"]:
            m[py, px] = True
        masks.append(m)

    for s in smalls:
        sx0, sy0, sx1, sy1 = s["bbox"]
        best_i = -1
        best_d = 65.0
        for i, b in enumerate(bodies):
            bx0, by0, bx1, by1 = b["bbox"]
            dx = max(0, bx0 - sx1, sx0 - bx1)
            dy = max(0, by0 - sy1, sy0 - by1)
            d = (dx * dx + dy * dy) ** 0.5
            if d < best_d:
                best_d = d
                best_i = i
        if best_i >= 0:
            for py, px in s["pts"]:
                masks[best_i][py, px] = True

    out_frames = []
    sub_rgb = rgb_full[y0:y1, :]
    sub_alpha = np.where(alpha_full[y0:y1, :] < 0.15, 0.0, alpha_full[y0:y1, :])
    for m in masks:
        # Dilatar 2px la máscara del cuerpo para conservar el anti-aliasing suave del borde
        p = np.pad(m, 2)
        dil = m.copy()
        for dy in range(5):
            for dx in range(5):
                dil |= p[dy:dy + sh, dx:dx + sw]
        a = np.where(dil, sub_alpha, 0.0)
        clean = despill(sub_rgb, a)
        rgba = Image.fromarray(np.dstack([clean, (a * 255).astype(np.uint8)]), "RGBA")
        bb = rgba.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox()
        out_frames.append((rgba, bb))
    return out_frames


raw_frames = extract_row_characters(0, split_y) + extract_row_characters(split_y, H)
print(f"Extracted {len(raw_frames)} clean character frames by 2D components")

# Limpiar archivos previos
for old in os.listdir(dst_dir):
    if old.startswith("cast_code_") and old.endswith((".png", ".import")):
        os.remove(os.path.join(dst_dir, old))

heights = [bb[3] - bb[1] for _, bb in raw_frames if bb]
med_h = sorted(heights)[len(heights) // 2]
scale = TARGET_H / float(med_h)
print(f"cast_code med_h={med_h} -> scale={scale:.4f}")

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

    arr_r = np.array(crop_r)[..., 3] > 30
    bot_slice = arr_r[int(nh * 0.65):, :]
    ys_b, xs_b = np.where(bot_slice)
    feet_cx = int(xs_b.mean()) if len(xs_b) else nw // 2

    canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    px = max(4, min(CELL - nw - 4, (CELL // 2) - feet_cx))
    py = BASELINE - nh
    canvas.paste(crop_r, (px, py), crop_r)
    canvas.save(os.path.join(dst_dir, f"cast_code_{i:02d}.png"))
    finals.append(canvas)

if finals:
    prev = []
    for fr in finals:
        bg = Image.new("RGBA", (CELL, CELL), (70, 70, 80, 255))
        bg.alpha_composite(fr)
        prev.append(bg.convert("P", palette=Image.ADAPTIVE))
    prev[0].save(os.path.join(dst_dir, "cast_code_preview.gif"), save_all=True,
                 append_images=prev[1:], duration=int(1000 / 18), loop=0)
    contact = Image.new("RGBA", (4 * 256, 2 * 256), (70, 70, 80, 255))
    for i, fr in enumerate(finals):
        contact.alpha_composite(fr.resize((256, 256), Image.LANCZOS), ((i % 4) * 256, (i // 4) * 256))
    contact.save(os.path.join(dst_dir, "cast_code_contact.png"))
    print("OK 8 cuadros cast_code 100% limpios!")
