"""Instala la animación `throw` (8 frames, 512x512, BASELINE=488) para los 12 luchadores
(forma base y forma *_domain) desde C:\\Users\\abner\\Desktop\\juegos hechos\\videos\\throww,
siguiendo INTEGRATION_RULES.md (flood-fill #FF00FF, corte por valle de tinta, escala 1:1 vs idle_00).
"""
import glob
import os
import shutil
from collections import deque

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\throww"
PROJ = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
AUDIT_OUT = r"C:\Users\abner\.gemini\antigravity\brain\9bda2c47-a95a-45b9-9a16-672f532fe144\scratch\throw_audit_1to1"

CELL = 512
BASELINE = 488

# Mapeo verificado visualmente en throw_contact_sheet.png
THROW_MAP = {
    # Formas Base (12)
    "abner": "Young_man_throwing_heavy_object_7377277f.jpg",
    "juls": "Man_throwing_object_sprite_sheet_f0f2a86c.jpg",
    "david": "Man_throwing_object_sprite_sheet_e3883419.jpg",
    "miguel": "Young_man_lifting_invisible_object_cdc1c326.jpg",
    "negro": "Man_throwing_heavy_object_sprite*fa894010.jpg",
    "cetina": "Young_man_throwing_object_animation_8cd825f8.jpg",
    "profe": "Man_picking_up_and_launching_63130460.jpg",
    "carito": "Woman_tossing_object_sprite_sheet_55382cb3.jpg",
    "ronald": "Young_man_dancing_sprite_sheet_2d1a7e80.jpg",
    "fabian": "Man_lifting_object_sprite_sheet_3900023f.jpg",
    "santiago": "Man_performing_deadlift_sprite_s*7eee55ae.jpg",
    "borrego": "Man_performing_throwing_animatio*6b880763.jpg",
    # Formas Transformadas / Dominio (12)
    "abner_domain": "Cyber_hacker_lifting_and_throwing_b8caceee.jpg",
    "juls_domain": "Swordsman_picking_up_and_hurling_1ed1b7d8.jpg",
    "david_domain": "Character_animation_sprite_sheet*1bbed9cf.jpg",
    "miguel_domain": "Young_man_lifting_object_animation_d06b96fb.jpg",
    "negro_domain": "Demon_ripping_and_slamming_object_d383b2c5.jpg",
    "cetina_domain": "Fighter_animating_stage_object_f*d5e13a18.jpg",
    "profe_domain": "Boss_character_performing_meteor*58de38e9.jpg",
    "carito_domain": "Neko_barista_character_sprite_sheet_49c54aee.jpg",
    "ronald_domain": "Disco_character_sprite_sheet_ani*6803d252.jpg",
    "fabian_domain": "Character_sprite_sheet_animation_c93c3bd3.jpg",
    "santiago_domain": "Muscular_man_deadlifting_and_thr*3691f2da.jpg",
    "borrego_domain": "Seraphim_character_picking_up_ob*7945fdc5.jpg",
}

# Formas con colores morados/rosas: usar corte interno ultra estricto para no tocar ropa/piel
PURPLE_SAFE = {"negro_domain", "cetina", "cetina_domain", "ronald_domain", "juls_domain"}


def resolve_src(pattern: str) -> str:
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"Missing {pattern} in {SRC_DIR}")
    return matches[0]


def floodfill_remove_magenta(rgb: np.ndarray, purple_safe: bool = False) -> np.ndarray:
    h, w, _ = rgb.shape
    r = rgb[..., 0].astype(np.float32)
    g = rgb[..., 1].astype(np.float32)
    b = rgb[..., 2].astype(np.float32)

    mag_excess = np.minimum(r, b) - g
    is_bg_cand = (r > 135.0) & (b > 135.0) & (g < 115.0) & (np.abs(r - b) < 75.0) & (mag_excess > 50.0)

    bg = np.zeros((h, w), dtype=bool)
    q = deque()

    def try_seed(y: int, x: int) -> None:
        if 0 <= y < h and 0 <= x < w and not bg[y, x] and is_bg_cand[y, x]:
            bg[y, x] = True
            q.append((y, x))

    for x in range(w):
        try_seed(0, x)
        try_seed(h - 1, x)
        try_seed(h // 2, x)
    for y in range(h):
        try_seed(y, 0)
        try_seed(y, w - 1)
        for col in (1, 2, 3):
            try_seed(y, (w * col) // 4)

    while q:
        cy, cx = q.popleft()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx] and is_bg_cand[ny, nx]:
                bg[ny, nx] = True
                q.append((ny, nx))

    # Huecos cerrados entre brazos/piernas: umbral muy estricto para no tocar ropa morada
    if purple_safe:
        strict_bg = (r > 222.0) & (b > 220.0) & (g < 45.0) & (np.abs(r - b) < 35.0)
    else:
        strict_bg = (r > 180.0) & (b > 180.0) & (g < 85.0) & (np.abs(r - b) < 55.0) & (mag_excess > 80.0)
    bg |= strict_bg

    ring1 = ndimage.binary_dilation(bg, iterations=1) & (~bg)
    ring2 = ndimage.binary_dilation(bg, iterations=2) & (~bg) & (~ring1)

    alpha = np.where(bg, 0.0, 255.0)
    k1 = ring1 & (mag_excess > 12.0) & (np.abs(r - b) < 85.0)
    alpha = np.where(k1, np.clip(255.0 * (1.0 - (mag_excess - 12.0) / 55.0), 0.0, 220.0), alpha)
    k2 = ring2 & (mag_excess > 16.0) & (np.abs(r - b) < 80.0)
    alpha = np.where(k2, np.clip(255.0 * (1.0 - (mag_excess - 16.0) / 70.0), 80.0, 255.0), alpha)

    despill = (ring1 | ring2) & (mag_excess > 8.0)
    clean_r = np.where(despill, np.minimum(r, g + 14.0), r)
    clean_b = np.where(despill, np.minimum(b, g + 14.0), b)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha, 0, 255).astype(np.uint8)
    return out


def extract_row_smart(row_rgba: np.ndarray, n_cols: int = 4) -> list[Image.Image]:
    h, w, _ = row_rgba.shape
    cw = w / float(n_cols)
    alpha = row_rgba[..., 3] > 20

    splits = [0]
    for k in range(1, n_cols):
        nominal = int(round(k * cw))
        win = int(round(cw * 0.14))
        lo = max(splits[-1] + 20, nominal - win)
        hi = min(w - 20, nominal + win)
        col_ink = alpha[:, lo:hi].sum(axis=0)
        min_val = int(col_ink.min())
        best_idxs = np.where(col_ink == min_val)[0] + lo
        best_x = int(best_idxs[np.argmin(np.abs(best_idxs - nominal))])
        splits.append(best_x)
    splits.append(w)

    lbl, n_comp = ndimage.label(alpha)
    if n_comp == 0:
        return [Image.new("RGBA", (int(cw), h), (0, 0, 0, 0)) for _ in range(n_cols)]

    sizes = ndimage.sum(alpha, lbl, range(1, n_comp + 1))
    slices = ndimage.find_objects(lbl)
    cell_centers = [(splits[k] + splits[k + 1]) * 0.5 for k in range(n_cols)]
    main_cx = list(cell_centers)

    comp_info = []
    for cid in range(1, n_comp + 1):
        area = float(sizes[cid - 1])
        if area < 24:
            continue
        sl = slices[cid - 1]
        if sl is None:
            continue
        ys, xs = sl
        sub = lbl[ys, xs] == cid
        xs_idx = np.where(sub)[1] + xs.start
        cx = float(xs_idx.mean())
        comp_info.append((cid, area, ys, xs, cx))

    for k in range(n_cols):
        best_a = -1.0
        for cid, area, ys, xs, cx in comp_info:
            if splits[k] <= cx < splits[k + 1] and area > best_a:
                best_a = area
                main_cx[k] = cx

    frame_masks = [np.zeros((h, w), dtype=bool) for _ in range(n_cols)]
    for cid, area, ys, xs, cx in comp_info:
        k_split = 0
        for k in range(n_cols):
            if splits[k] <= cx < splits[k + 1]:
                k_split = k
                break
        if area > 2500:
            k_owner = int(np.argmin([abs(cx - m) for m in main_cx]))
        else:
            dist_self = abs(cx - main_cx[k_split])
            k_owner = k_split
            for kn in (k_split - 1, k_split + 1):
                if 0 <= kn < n_cols:
                    dist_n = abs(cx - main_cx[kn])
                    if kn == k_split - 1 and (cx - splits[k_split]) < cw * 0.22 and dist_n < dist_self * 1.15:
                        k_owner = kn
                    elif kn == k_split + 1 and (splits[k_split + 1] - cx) < cw * 0.16 and dist_n < dist_self * 0.85:
                        k_owner = kn
        sub = lbl[ys, xs] == cid
        frame_masks[k_owner][ys, xs] |= sub

    frames = []
    for k in range(n_cols):
        m = frame_masks[k]
        ys_nz, xs_nz = np.where(m)
        if len(xs_nz) == 0:
            frames.append(Image.new("RGBA", (int(cw), h), (0, 0, 0, 0)))
            continue
        x0, x1 = int(xs_nz.min()), int(xs_nz.max()) + 1
        y0, y1 = int(ys_nz.min()), int(ys_nz.max()) + 1
        out = np.zeros((y1 - y0, x1 - x0, 4), dtype=np.uint8)
        sub_m = m[y0:y1, x0:x1]
        out[sub_m] = row_rgba[y0:y1, x0:x1][sub_m]
        frames.append(Image.fromarray(out, "RGBA"))
    return frames


def clean_stray_far(f_img: Image.Image, max_dist: float = 175.0) -> Image.Image:
    arr = np.array(f_img)
    a = arr[..., 3] > 20
    lbl, n = ndimage.label(a, structure=np.ones((3, 3)))
    if n <= 1:
        return f_img
    sizes = ndimage.sum(a, lbl, range(1, n + 1))
    main_id = int(np.argmax(sizes)) + 1
    ys_m, xs_m = np.where(lbl == main_id)
    mx0, mx1, my0, my1 = xs_m.min(), xs_m.max(), ys_m.min(), ys_m.max()
    slices = ndimage.find_objects(lbl)
    keep = (lbl == main_id)
    for cid in range(1, n + 1):
        if cid == main_id or sizes[cid - 1] < 35:
            continue
        sl = slices[cid - 1]
        if sl is None:
            continue
        cy = (sl[0].start + sl[0].stop) * 0.5
        cx = (sl[1].start + sl[1].stop) * 0.5
        dx = max(0.0, mx0 - cx, cx - mx1)
        dy = max(0.0, my0 - cy, cy - my1)
        if (dx * dx + dy * dy) ** 0.5 <= max_dist:
            keep |= (lbl == cid)
    arr[~keep, 3] = 0
    return Image.fromarray(arr, "RGBA")


def extract_sheet_8(sheet_path: str, purple_safe: bool) -> list[Image.Image]:
    src = Image.open(sheet_path).convert("RGB")
    arr = floodfill_remove_magenta(np.asarray(src), purple_safe=purple_safe)
    H, W, _ = arr.shape
    alpha = arr[..., 3] > 20
    nom_y = H // 2
    win_y = int(H * 0.08)
    row_ink = alpha[nom_y - win_y : nom_y + win_y, :].sum(axis=1)
    min_y = int(row_ink.min())
    best_ys = np.where(row_ink == min_y)[0] + (nom_y - win_y)
    split_y = int(best_ys[np.argmin(np.abs(best_ys - nom_y))])
    frames = extract_row_smart(arr[:split_y, :], 4) + extract_row_smart(arr[split_y:, :], 4)
    return [clean_stray_far(f) for f in frames]


def measure_idle_bounds(form: str) -> tuple[int, int, int]:
    idle_p = os.path.join(PROJ, "assets", "characters", form, "idle", "idle_00.png")
    im = Image.open(idle_p).convert("RGBA")
    arr = np.array(im)
    ys = np.where(arr[..., 3] > 20)[0]
    top_y = int(ys.min())
    bot_y = int(ys.max())
    return top_y, bot_y, bot_y - top_y + 1


def process_form(form: str, pattern: str) -> tuple[int, int, int]:
    src_path = resolve_src(pattern)
    frames = extract_sheet_8(src_path, purple_safe=(form in PURPLE_SAFE))
    idle_top, idle_bot, idle_h = measure_idle_bounds(form)

    # Medir altura de los frames extraídos; usar el percentil/mediana de los frames erguidos (típicamente 2, 3, 6, 7)
    hs = []
    for f in frames:
        arr = np.array(f)
        ys = np.where(arr[..., 3] > 20)[0]
        hs.append(int(ys.max() - ys.min() + 1) if len(ys) else 100)

    # Frame 7 (recuperación) y frame 6 (follow-through) y frame 2/3 suelen estar erguidos; usar el mayor de [2, 6, 7] o frame 7
    upright_candidates = [hs[2], hs[6], hs[7]]
    ref_h = float(np.median(upright_candidates))
    # Para Borrego Serafín con alas muy altas, usar frame 7 que tiene alas recogidas como idle_00
    if form == "borrego_domain":
        ref_h = float(hs[7])

    scale = float(idle_h) / max(1.0, ref_h)

    out_dir = os.path.join(PROJ, "assets", "characters", form, "throw")
    if os.path.exists(out_dir):
        shutil.rmtree(out_dir)
    os.makedirs(out_dir, exist_ok=True)

    final_hs = []
    for i, f in enumerate(frames):
        nw = max(1, int(round(f.width * scale)))
        nh = max(1, int(round(f.height * scale)))
        rf = f.resize((nw, nh), Image.LANCZOS)
        # Anclar pies al BASELINE = 488 (o idle_bot para coincidir exacto con el idle de ese personaje)
        foot_y = idle_bot if abs(idle_bot - BASELINE) <= 6 else BASELINE
        paste_x = (CELL - nw) // 2
        paste_y = foot_y - nh
        if paste_y < 0:
            # Si un VFX alto excede arriba, recortar arriba sin encoger al personaje
            rf = rf.crop((0, -paste_y, nw, nh))
            nh = rf.height
            paste_y = 0
        if paste_x < 0:
            crop_l = -paste_x
            crop_r = min(nw, crop_l + CELL)
            rf = rf.crop((crop_l, 0, crop_r, nh))
            nw = rf.width
            paste_x = (CELL - nw) // 2

        canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        canvas.paste(rf, (paste_x, paste_y), rf)
        out_p = os.path.join(out_dir, f"throw_{i:02d}.png")
        canvas.save(out_p)
        ys_out = np.where(np.array(canvas)[..., 3] > 20)[0]
        if len(ys_out):
            final_hs.append(int(ys_out.max() - ys_out.min() + 1))

    return idle_h, min(final_hs), max(final_hs)


def render_audit_batch(forms: list[str], out_path: str) -> None:
    cols = 9  # idle_00 + throw_00..07
    thumb = 256  # escala 1:2 uniforme para que quepan 12 filas x 9 cols legibles
    sheet = Image.new("RGB", (cols * thumb, len(forms) * thumb), (28, 30, 38))
    draw = ImageDraw.Draw(sheet)

    for r_i, form in enumerate(forms):
        idle_top, idle_bot, _ = measure_idle_bounds(form)
        idle_p = os.path.join(PROJ, "assets", "characters", form, "idle", "idle_00.png")
        paths = [idle_p] + [os.path.join(PROJ, "assets", "characters", form, "throw", f"throw_{i:02d}.png") for i in range(8)]
        for c_i, p in enumerate(paths):
            im = Image.open(p).convert("RGBA").resize((thumb, thumb), Image.LANCZOS)
            bg = Image.new("RGBA", (thumb, thumb), (28, 30, 38, 255))
            comp = Image.alpha_composite(bg, im).convert("RGB")
            sheet.paste(comp, (c_i * thumb, r_i * thumb))
        # Líneas guía de coronilla (cian) y pies BASELINE (verde)
        y0 = r_i * thumb
        gy_foot = y0 + int(round(idle_bot * (thumb / 512.0)))
        gy_head = y0 + int(round(idle_top * (thumb / 512.0)))
        draw.line([(0, gy_foot), (cols * thumb, gy_foot)], fill=(0, 255, 110), width=1)
        draw.line([(0, gy_head), (cols * thumb, gy_head)], fill=(0, 220, 255), width=1)
        draw.rectangle([2, y0 + 2, 180, y0 + 20], fill=(0, 0, 0))
        draw.text((6, y0 + 4), form, fill=(255, 230, 100))

    sheet.save(out_path)
    print("Audit sheet saved:", out_path)


def main() -> None:
    for form, pattern in THROW_MAP.items():
        ih, mn, mx = process_form(form, pattern)
        print(f"{form:18s} | idle_h={ih:3d} | throw_h={mn:3d}..{mx:3d}")
    all_forms = list(THROW_MAP.keys())
    render_audit_batch(all_forms[:12], AUDIT_OUT + "_base.png")
    render_audit_batch(all_forms[12:], AUDIT_OUT + "_domain.png")


if __name__ == "__main__":
    main()
