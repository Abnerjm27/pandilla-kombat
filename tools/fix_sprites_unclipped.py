"""Re-procesa animaciones con recortes o encogimiento desde las hojas crudas originales:
- Evita cabezas cortadas (TOP_CLIP) ajustando el encuadre vertical en [4..508].
- Evita cortes laterales (LEFT/RIGHT_CLIP) expandiendo simétricamente el ancho (W >= 512, múltiplo de 16)
  centrado en la base/piernas del personaje.
- Preserva la escala anatómica en crouch (cetina_domain) y saltos.
- Suaviza la punta del rayo en goddess/cast si ya venía cortada en la celda cruda de IA.
"""
import glob
import math
import os
import shutil
from collections import deque

import numpy as np
from PIL import Image
from scipy import ndimage

PROJ = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
VIDEOS = r"C:\Users\abner\Desktop\juegos hechos\videos"

CELL_H = 512
BASELINE = 488


def resolve_src(src_dir: str, pattern: str) -> str:
    matches = sorted(glob.glob(os.path.join(src_dir, pattern)))
    if not matches:
        raise FileNotFoundError(f"Missing {pattern} in {src_dir}")
    return matches[0]


def remove_magenta(rgb: np.ndarray, strip_grid: bool = False, preserve_crimson: bool = False, purple_safe: bool = False) -> np.ndarray:
    h, w, _ = rgb.shape
    work = rgb.copy()
    if strip_grid:
        for gx in (w // 4, w // 2, (3 * w) // 4):
            work[:, max(0, gx - 5) : min(w, gx + 6)] = [255, 0, 255]
        gy = h // 2
        work[max(0, gy - 5) : min(h, gy + 6), :] = [255, 0, 255]

    r = work[..., 0].astype(np.float32)
    g = work[..., 1].astype(np.float32)
    b = work[..., 2].astype(np.float32)

    if preserve_crimson:
        mag_excess = np.minimum(r, b) - g
        is_magenta_hue = (np.abs(r - b) < 60.0) & (r > g + 25.0) & (b > g + 25.0)
        alpha = np.where(
            is_magenta_hue & (mag_excess > 65.0),
            0.0,
            np.where(
                is_magenta_hue & (mag_excess > 28.0),
                1.0 - (mag_excess - 28.0) / 37.0,
                1.0,
            ),
        )
        fringe = is_magenta_hue & (alpha > 0.0) & (alpha < 0.98) & (mag_excess > 12.0)
        clean_r = np.where(fringe, np.minimum(r, g + 22.0), r)
        clean_b = np.where(fringe, np.minimum(b, g + 22.0), b)
        out = np.zeros((h, w, 4), dtype=np.uint8)
        out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
        out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
        out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
        out[..., 3] = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
        return out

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


def extract_row_smart(row_rgba: np.ndarray, n_cols: int = 4) -> list[tuple[Image.Image, bool]]:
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

    # Si un rayo o aura toca el frame vecino, buscar el cuello de mínima tinta entre ambos centros y cortar ahí
    lbl_pre, n_pre = ndimage.label(alpha)
    if n_pre > 0:
        slices_pre = ndimage.find_objects(lbl_pre)
        for sl in slices_pre:
            if sl is None:
                continue
            x0_c, x1_c = sl[1].start, sl[1].stop
            for k in range(1, n_cols):
                sx = splits[k]
                if x0_c < sx - int(cw * 0.22) and x1_c > sx + int(cw * 0.22):
                    lo_n = max(x0_c + int(cw * 0.18), int((k - 1) * cw + cw * 0.55))
                    hi_n = min(x1_c - int(cw * 0.10), int(k * cw + cw * 0.45))
                    if hi_n > lo_n + 4:
                        col_ink_n = alpha[:, lo_n:hi_n].sum(axis=0)
                        min_ink = int(col_ink_n.min())
                        best_xs = np.where(col_ink_n == min_ink)[0] + lo_n
                        cut_x = int(best_xs[-1])
                    else:
                        cut_x = sx
                    alpha[:, max(0, cut_x - 1) : min(w, cut_x + 2)] = False
                    splits[k] = cut_x

    lbl, n_comp = ndimage.label(alpha)
    if n_comp == 0:
        return [(Image.new("RGBA", (int(cw), h), (0, 0, 0, 0)), False) for _ in range(n_cols)]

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

    frames: list[tuple[Image.Image, bool]] = []
    for k in range(n_cols):
        m = frame_masks[k]
        ys_nz, xs_nz = np.where(m)
        if len(xs_nz) == 0:
            frames.append((Image.new("RGBA", (int(cw), h), (0, 0, 0, 0)), False))
            continue
        x0, x1 = int(xs_nz.min()), int(xs_nz.max()) + 1
        y0, y1 = int(ys_nz.min()), int(ys_nz.max()) + 1
        right_edge_lim = splits[k + 1] - 3
        touched_right = x1 >= right_edge_lim and int(m[:, max(0, right_edge_lim):min(w, splits[k + 1] + 1)].sum()) >= 8
        out = np.zeros((y1 - y0, x1 - x0, 4), dtype=np.uint8)
        sub_m = m[y0:y1, x0:x1]
        out[sub_m] = row_rgba[y0:y1, x0:x1][sub_m]
        frames.append((Image.fromarray(out, "RGBA"), touched_right))
    return frames


def clean_stray_far(f_img: Image.Image, max_dist: float = 220.0) -> Image.Image:
    arr = np.array(f_img)
    a = arr[..., 3] > 20
    lbl, n = ndimage.label(a)
    if n <= 1:
        return f_img
    sizes = ndimage.sum(a, lbl, range(1, n + 1))
    main_id = int(np.argmax(sizes)) + 1
    ys_m, xs_m = np.where(lbl == main_id)
    mx0, mx1, my0, my1 = xs_m.min(), xs_m.max(), ys_m.min(), ys_m.max()
    slices = ndimage.find_objects(lbl)
    keep = (lbl == main_id)
    for cid in range(1, n + 1):
        if cid == main_id or sizes[cid - 1] < 40:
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


def extract_goddess_cast_row1(row_rgba: np.ndarray) -> list[tuple[Image.Image, bool]]:
    """Separa cast_04 y cast_05 sin cortar ni el rayo de cast_04 ni la cinta azul de cast_05."""
    h, w, _ = row_rgba.shape
    base = extract_row_smart(row_rgba, 4)
    # Reconstruir cast_04 (k=0) y cast_05 (k=1) usando costura escalonada en (y<198 -> x=492, y>=198 -> x=424)
    a = row_rgba[..., 3] > 20
    # Buscar inicio real de cast_06 (cerca de w*0.5)
    nom2 = w // 2
    col_ink2 = a[:, nom2 - 80 : nom2 + 80].sum(axis=0)
    split2 = int(np.where(col_ink2 == col_ink2.min())[0][0] + (nom2 - 80))

    r_c = row_rgba[..., 0].astype(np.int16)
    b_c = row_rgba[..., 2].astype(np.int16)
    is_blue_ribbon = b_c > r_c + 12

    m4 = np.zeros((h, w), dtype=bool)
    m4[:168, :450] = a[:168, :450]
    m4[:168, 450:493] = a[:168, 450:493] & (~is_blue_ribbon[:168, 450:493])
    m4[168:, :438] = a[168:, :438]

    m5 = np.zeros((h, w), dtype=bool)
    m5[:, 493:split2] = a[:, 493:split2]
    m5[168:, 439:493] = a[168:, 439:493]
    m5[:168, 450:493] = a[:168, 450:493] & is_blue_ribbon[:168, 450:493]

    out = []
    for m, tr in ((m4, False), (m5, False)):
        ys_nz, xs_nz = np.where(m)
        x0, x1 = int(xs_nz.min()), int(xs_nz.max()) + 1
        y0, y1 = int(ys_nz.min()), int(ys_nz.max()) + 1
        crop_arr = np.zeros((y1 - y0, x1 - x0, 4), dtype=np.uint8)
        sub_m = m[y0:y1, x0:x1]
        crop_arr[sub_m] = row_rgba[y0:y1, x0:x1][sub_m]
        out.append((clean_stray_far(Image.fromarray(crop_arr, "RGBA"), max_dist=260.0), tr))
    return [out[0], out[1], base[2], base[3]]


def extract_sheet_8(sheet_path: str, strip_grid: bool = False, preserve_crimson: bool = False, purple_safe: bool = False, goddess_cast_seam: bool = False) -> list[tuple[Image.Image, bool]]:
    src = Image.open(sheet_path).convert("RGB")
    arr = remove_magenta(np.asarray(src), strip_grid=strip_grid, preserve_crimson=preserve_crimson, purple_safe=purple_safe)
    h, _, _ = arr.shape
    alpha = arr[..., 3] > 20
    nom_y = h // 2
    win_y = int(h * 0.08)
    row_ink = alpha[nom_y - win_y : nom_y + win_y, :].sum(axis=1)
    min_y = int(row_ink.min())
    best_ys = np.where(row_ink == min_y)[0] + (nom_y - win_y)
    split_y = int(best_ys[np.argmin(np.abs(best_ys - nom_y))])
    row0 = extract_row_smart(arr[:split_y, :], 4)
    row1 = extract_goddess_cast_row1(arr[split_y:, :]) if goddess_cast_seam else extract_row_smart(arr[split_y:, :], 4)
    return [(clean_stray_far(img), tr) for img, tr in (row0 + row1)]


def apply_right_fade(im: Image.Image, fade_w: int = 32) -> Image.Image:
    arr = np.array(im, dtype=np.float32)
    w = arr.shape[1]
    fw = min(fade_w, max(4, w // 4))
    ramp = np.linspace(1.0, 0.0, fw, dtype=np.float32)
    arr[:, w - fw :, 3] *= ramp[None, :]
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def place_unclipped_frames(
    extracted: list[tuple[Image.Image, bool]],
    anim: str,
    target_stand_h: float,
    fade_right_if_clipped: bool = False,
) -> list[Image.Image]:
    frames = [f for f, _ in extracted]
    raw_right_flags = [tr for _, tr in extracted]
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    hs = [b[3] - b[1] if b else 0 for b in boxes]
    pos_hs = [h for h in hs if h > 0]
    if not pos_hs:
        return [Image.new("RGBA", (512, CELL_H), (0, 0, 0, 0)) for _ in frames]

    if anim == "crouch":
        med_h = float(np.median(pos_hs))
        if hs[0] > 0 and hs[0] >= med_h * 1.05:
            ref_h = float(hs[0])
        else:
            ref_h = float(max(pos_hs))
    elif anim in ("jump", "jump_fwd", "jump_back"):
        if len(hs) > 7 and hs[7] > 0 and (hs[0] == 0 or hs[7] > hs[0] * 1.10):
            ref_h = float(hs[7])
        elif hs[0] > 0 or (len(hs) > 7 and hs[7] > 0):
            ref_h = float(max(hs[0], hs[7] if len(hs) > 7 else 0))
        else:
            ref_h = float(max(pos_hs))
    elif anim == "ko":
        ref_h = float(max(pos_hs))
    else:
        ref_hs = [hs[i] for i in (0, 1, 7) if i < len(hs) and hs[i] > 0]
        ref_h = float(np.median(ref_hs)) if ref_hs else float(max(pos_hs))

    scale = target_stand_h / max(1.0, ref_h)

    prepared: list[tuple[Image.Image, float, int]] = []
    max_half_w = 256
    for i, f_img in enumerate(frames):
        bb = boxes[i]
        if not bb:
            prepared.append((Image.new("RGBA", (1, 1), (0, 0, 0, 0)), 0.5, BASELINE - 1))
            continue
        crop = f_img.crop(bb)
        adj_scale = scale
        nh = max(1, int(round(crop.height * adj_scale)))
        if nh > 504:
            adj_scale = 504.0 / float(crop.height)
            nh = 504
        nw = max(1, int(round(crop.width * adj_scale)))
        resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
        if fade_right_if_clipped and raw_right_flags[i]:
            resized = apply_right_fade(resized, 32)

        y_pos = (BASELINE - nh) if nh <= 484 else max(4, 508 - nh)

        a_arr = np.asarray(resized)[:, :, 3] > 25
        stance_band = a_arr[int(nh * 0.58) :, :]
        xs_st = np.where(stance_band)[1]
        if len(xs_st) >= 10:
            anchor_x = float(np.median(xs_st))
        else:
            xs_all = np.where(a_arr)[1]
            anchor_x = float(np.median(xs_all)) if len(xs_all) > 0 else nw * 0.5

        need_half = int(math.ceil(max(anchor_x, nw - anchor_x))) + 16
        if need_half > max_half_w:
            max_half_w = need_half
        prepared.append((resized, anchor_x, y_pos))

    canvas_w = ((max_half_w * 2 + 15) // 16) * 16
    out_frames: list[Image.Image] = []
    for resized, anchor_x, y_pos in prepared:
        canvas = Image.new("RGBA", (canvas_w, CELL_H), (0, 0, 0, 0))
        if resized.width > 1 or resized.height > 1:
            x_pos = (canvas_w // 2) - int(round(anchor_x))
            x_pos = max(0, min(canvas_w - resized.width, x_pos))
            y_clamped = max(0, min(CELL_H - resized.height, y_pos))
            canvas.paste(resized, (x_pos, y_clamped), resized)
        out_frames.append(canvas)
    return out_frames


def write_anim(out_dir: str, anim: str, frames: list[Image.Image], prefix: str = "") -> None:
    anim_prefix = prefix if prefix else anim
    os.makedirs(out_dir, exist_ok=True)
    for fn in os.listdir(out_dir):
        if fn.endswith(".png"):
            os.remove(os.path.join(out_dir, fn))
    for i, im in enumerate(frames):
        im.save(os.path.join(out_dir, f"{anim_prefix}_{i:02d}.png"))


def copy_anim(char_root: str, src_anim: str, dst_anim: str) -> None:
    sdir = os.path.join(char_root, src_anim)
    ddir = os.path.join(char_root, dst_anim)
    os.makedirs(ddir, exist_ok=True)
    for fn in os.listdir(ddir):
        if fn.endswith(".png"):
            os.remove(os.path.join(ddir, fn))
    for i in range(8):
        src_p = os.path.join(sdir, f"{src_anim}_{i:02d}.png")
        if os.path.exists(src_p):
            shutil.copyfile(src_p, os.path.join(ddir, f"{dst_anim}_{i:02d}.png"))


TASKS = [
    # (out_root, anim, src_dir, pattern, target_h, strip_grid, preserve_crimson, purple_safe, fade_right, clones)
    ("characters/david_domain", "jump", "david nuevos", "Character_jumping_sprite_sheet_grid_8b174aeb.jpg", 455.0, True, False, False, False, ["jump_back"]),
    ("characters/david_domain", "l3", "david nuevos", "Character_performing_high_roundh*137e6472.jpg", 455.0, False, False, False, False, []),
    ("characters/david_domain", "heavy", "david nuevos", "Biker_slamming_fiery_chain_whip_f56b006e.jpg", 455.0, False, False, False, False, []),
    ("characters/david_domain", "cast_sudo", "david nuevos", "Biker_summoning_hellfire_flames_c873aa82.jpg", 455.0, False, False, False, False, ["cast_code", "coldbrew"]),
    ("characters/david", "jump", "david nuevos", "Man_jumping_sprite_sheet_7f54bed2.jpg", 446.0, False, False, False, False, []),
    ("vfx/miguel/goddess", "cast", "miguel trasformacion", "Character_casting_celestial_ener*887d49af.jpg", 430.0, False, False, False, True, []),
    ("characters/cetina_domain", "crouch", "cetina trasformacion", "Character_crouching_and_swaying_*a3a34b2d.jpg", 462.0, False, False, True, False, []),
    ("characters/cetina_domain", "jump", "cetina trasformacion", "Character_jumping_animation_spri*167e104f.jpg", 462.0, False, False, True, False, ["jump_back"]),
    ("characters/cetina_domain", "espresso", "cetina trasformacion", "Character_sprite_sheet_animation*8ac37e0b.jpg", 462.0, False, False, True, False, []),
    ("characters/juls_domain", "cast_sudo", "nuevos", "Character_launching_energy_wave_*c24ed94a.jpg", 440.0, False, True, False, False, ["cast_code", "coldbrew"]),
    ("characters/juls_domain", "l1", "nuevos", "Anime_character_katana_slash_ani*80a453a3.jpg", 440.0, False, True, False, False, []),
    ("characters/juls_domain", "l2", "nuevos", "Character_sprite_sheet_slashing_*491ae1f8.jpg", 440.0, False, True, False, False, []),
    ("characters/juls_domain", "l3", "nuevos", "Spinning_kick_animation_sprite_*b2df1158.jpg", 440.0, False, True, False, False, []),
    ("characters/juls_domain", "heavy", "nuevos", "Anime_character_swinging_sword_*b50f68ff.jpg", 440.0, False, True, False, False, []),
    ("characters/juls_domain", "air", "nuevos", "Anime_character_performing_divin*2b2a466f.jpg", 440.0, False, True, False, False, []),
    ("characters/juls_domain", "espresso", "nuevos", "Anime_character_glowing_cards_*235feffe.jpg", 440.0, False, True, False, False, []),
    ("characters/juls_domain", "jump", "nuevos", "Character_jumping_anime_sprite_*572f14b5.jpg", 440.0, False, True, False, False, ["jump_back"]),
    ("characters/juls_domain", "jump_fwd", "nuevos", "Animated_anime_sprite_sheet_layout_64b57864.jpg", 440.0, True, True, False, False, []),
    ("characters/juls_domain", "sweep", "nuevos", "Anime_character_performing_sweep*3e9b6fb2.jpg", 440.0, False, True, False, False, []),
    ("characters/abner_domain", "jump", "abner trasformacion", "Character_sprite_sheet_jump_anim*c874d7f6.jpg", 454.0, False, False, False, False, ["jump_back"]),
    ("characters/abner_domain", "air", "abner trasformacion", "Assassin_airborne_diving_kick_sp*560ebeb5.jpg", 454.0, False, False, False, False, []),
    ("characters/abner_domain", "cast_sudo", "abner trasformacion", "Assassin_throwing_digital_energy*19d437da.jpg", 454.0, False, False, False, False, ["cast_code", "coldbrew"]),
    ("characters/negro_domain", "jump", "negro trasformacion", "Purple_demon_jump_sprite_sheet_15ed2fde.jpg", 447.0, False, False, True, False, ["jump_back"]),
    ("characters/negro_domain", "air", "negro trasformacion", "Purple_demon_performing_flying_kick_3011957a.jpg", 447.0, False, False, True, False, []),
    ("characters/negro_domain", "espresso", "negro trasformacion", "Purple_demon_powers_up_5098ae1b.jpg", 447.0, False, False, True, False, []),
    ("characters/borrego_domain", "heavy", "borrego", "Angel_character_fighting_game_sp*541d4ae9.jpg", 447.0, False, False, False, False, []),
    ("characters/borrego_domain", "air", "borrego", "Character_performing_celestial_d*4c4651a9.jpg", 447.0, False, False, False, False, []),
    ("characters/miguel_domain", "cast_sudo", "miguel trasformacion", "Character_spellcasting_animation*ae3eb7a2.jpg", 442.0, False, False, False, False, ["cast_code", "coldbrew"]),
]


def main() -> None:
    resolved = []
    for t in TASKS:
        src_path = resolve_src(os.path.join(VIDEOS, t[2]), t[3])
        resolved.append((t, src_path))

    raw_edge_warnings = []
    for t, src_path in resolved:
        out_rel, anim, _, _, target_h, strip_grid, preserve_crimson, purple_safe, fade_right, clones = t
        extracted = extract_sheet_8(
            src_path,
            strip_grid=strip_grid,
            preserve_crimson=preserve_crimson,
            purple_safe=purple_safe,
            goddess_cast_seam=(out_rel == "vfx/miguel/goddess" and anim == "cast"),
        )
        raw_hits = [idx for idx, (_, tr) in enumerate(extracted) if tr]
        if raw_hits:
            raw_edge_warnings.append(f"{out_rel}/{anim}: raw AI cell edge touched on frames {raw_hits}")
        out_frames = place_unclipped_frames(extracted, anim, target_h, fade_right_if_clipped=fade_right)
        char_root = os.path.join(PROJ, "assets", out_rel)
        anim_dir = os.path.join(char_root, anim)
        write_anim(anim_dir, anim, out_frames)
        for cl in clones:
            copy_anim(char_root, anim, cl)
        w, h = out_frames[0].size
        hs = [im.getbbox()[3] - im.getbbox()[1] for im in out_frames if im.getbbox()]
        print(f"OK {out_rel}/{anim:10s} -> {w}x{h}, h={min(hs)}..{max(hs)}" + (f" (+{clones})" if clones else ""))

    if raw_edge_warnings:
        print("\n=== RAW AI CELL EDGE REPORT ===")
        for w_msg in raw_edge_warnings:
            print(" ", w_msg)


if __name__ == "__main__":
    main()
