import glob
import os
import shutil
import subprocess
import sys
from collections import deque

import numpy as np
from PIL import Image
from scipy import ndimage

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\borrego"
ART_DIR = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534"
PROJ = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"

OUT_BASE = os.path.join(PROJ, "assets", "characters", "borrego")
OUT_DOMAIN = os.path.join(PROJ, "assets", "characters", "borrego_domain")
OUT_VFX = os.path.join(PROJ, "assets", "vfx", "borrego")
OUT_STAGE = os.path.join(PROJ, "assets", "stages", "borrego_domain")
OUT_INTRO_VIDEO = os.path.join(PROJ, "assets", "intros", "borrego", "intro.ogv")
OUT_DOMAIN_VIDEO = os.path.join(PROJ, "assets", "domains", "borrego", "domain.ogv")
OUT_FAT_BASE_VIDEO = os.path.join(PROJ, "assets", "fatalities", "borrego", "fatality.ogv")
OUT_FAT_DOMAIN_VIDEO = os.path.join(PROJ, "assets", "fatalities", "borrego", "fatality_domain.ogv")

CELL = 512
BASELINE = 488
TARGET_STAND_H = 446.0

BASE_SHEETS = [
    ("idle", os.path.join(ART_DIR, "borrego_idle_stylish_1795545999576.jpg"), False),
    ("walk", "Man_walking_forward_animation_sp*ba6ab89d.jpg", False),
    ("crouch", "Borrego_crouching_defensive_stan*c9948f11.jpg", False),
    ("jump", "Character_jumping_sprite_sheet_a*43b4ac5f.jpg", False),
    ("jump_fwd", "Character_performing_forward_vau*bd0c3ac9.jpg", False),
    ("jump_back", "Character_hopping_backward_sprit*db106f5d.jpg", False),
    ("l1", "Character_performing_a_jab_attack_dab48dda.jpg", False),
    ("l2", "Man_performing_palm_thrust_anima*6e23003b.jpg", False),
    ("l3", "Character_sprite_sheet_high_kick_eb9a184e.jpg", False),
    ("heavy", "Character_sprite_sheet_animation_d6bee8be.jpg", False),
    ("sweep", "Character_performing_sweep_kick_5874cca5.jpg", False),
    ("air", "Character_performing_flying_kick*967eaedd.jpg", False),
    ("block", "Character_performing_defensive_b*928e73ed.jpg", False),
    ("hitstun", "Character_hitstun_animation_spri*96c518ce.jpg", False),
    ("ko", "Character_falling_backward_sprit*802c61ba.jpg", False),
    ("intro", "Character_battle_intro_sprite_sheet_f8184b2c.jpg", False),
    ("cast_sudo", "Man_performing_dart_throwing_motion_c38ea161.jpg", False),
    ("espresso", "Character_power_up_animation_spr*25c39d2d.jpg", False),
]

DOMAIN_SHEETS = [
    ("idle", "Character_fighting_game_sprite_s*a4af78ea.jpg", False),
    ("walk", "Character_walk_cycle_sprite_sheet_39ed5071.jpg", False),
    ("crouch", "Character_sprite_sheet_animation*5e715c9a.jpg", False),
    ("jump", "Angel_character_jump_cycle_sprite_0b0ee99a.jpg", False),
    ("jump_fwd", "Angel_character_vaulting_animati*fb95e4df.jpg", False),
    ("l1", "Character_animation_sprite_sheet*34b38116.jpg", False),
    ("l2", "Character_sprite_sheet_animation_93876314.jpg", False),
    ("l3", "Angel_character_performing_round*1d3c76e9.jpg", False),
    ("heavy", "Angel_character_fighting_game_sp*541d4ae9.jpg", False),
    ("sweep", "Character_performing_sweep_kick_*80457ee7.jpg", False),
    ("air", "Character_performing_celestial_d*4c4651a9.jpg", False),
    ("block", "Angel_Borrego_defensive_block_an*71424083.jpg", False),
    ("hitstun", "Character_animation_hitstun_spri*9828db85.jpg", False),
    ("ko", "Character_knockout_sprite_sheet_*b47f4a98.jpg", False),
    ("cast_sudo", "Character_sprite_sheet_animation*80d691d5.jpg", False),
    ("espresso", "Angel_awakening_sprite_sheet_ani*1ab3ae7a.jpg", False),
]


def resolve_src(pattern: str) -> str:
    if os.path.isabs(pattern) and os.path.exists(pattern):
        return pattern
    matches = glob.glob(os.path.join(SRC_DIR, pattern))
    if not matches:
        raise FileNotFoundError(f"Missing {pattern} in {SRC_DIR}")
    return matches[0]


def floodfill_remove_magenta(rgb: np.ndarray, strip_grid: bool = False, enclosed_cut: bool = True) -> np.ndarray:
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

    if enclosed_cut:
        strict_bg = (r > 165.0) & (b > 165.0) & (g < 100.0) & (np.abs(r - b) < 65.0) & (mag_excess > 65.0)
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


def extract_sheet_8(sheet_path: str, strip_grid: bool = False, enclosed_cut: bool = True) -> list[Image.Image]:
    src = Image.open(sheet_path).convert("RGB")
    arr = floodfill_remove_magenta(np.asarray(src), strip_grid=strip_grid, enclosed_cut=enclosed_cut)
    H, W, _ = arr.shape
    alpha = arr[..., 3] > 20
    nom_y = H // 2
    win_y = int(H * 0.08)
    row_ink = alpha[nom_y - win_y : nom_y + win_y, :].sum(axis=1)
    min_y = int(row_ink.min())
    best_ys = np.where(row_ink == min_y)[0] + (nom_y - win_y)
    split_y = int(best_ys[np.argmin(np.abs(best_ys - nom_y))])
    return extract_row_smart(arr[:split_y, :], 4) + extract_row_smart(arr[split_y:, :], 4)


def clean_stray_far(f_img: Image.Image, max_dist: float = 210.0) -> Image.Image:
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


def extract_sheet_8_quadrants(sheet_path: str) -> list[Image.Image]:
    """Use smart horizontal row split + equal 4-column quadrants on row 1 for wide lying KO frames."""
    src = Image.open(sheet_path).convert("RGB")
    arr = floodfill_remove_magenta(np.asarray(src), strip_grid=False, enclosed_cut=True)
    H, W, _ = arr.shape
    alpha = arr[..., 3] > 20
    nom_y = H // 2
    win_y = int(H * 0.12)
    row_ink = alpha[nom_y - win_y : nom_y + win_y, :].sum(axis=1)
    best_ys = np.where(row_ink == int(row_ink.min()))[0] + (nom_y - win_y)
    split_y = int(best_ys[np.argmin(np.abs(best_ys - nom_y))])
    top = extract_row_smart(arr[:split_y, :], 4)
    bot_arr = arr[split_y:, :]
    bh, bw, _ = bot_arr.shape
    cw = bw // 4
    bot = [clean_stray_far(Image.fromarray(bot_arr[:, c * cw : (c + 1) * cw], "RGBA"), max_dist=120.0) for c in range(4)]
    return top + bot


def _frame_scales_for(form: str, anim: str, hs: list[int]) -> list[float]:
    if anim in ("ko", "crouch"):
        s = TARGET_STAND_H / float(max(hs))
        return [s] * len(hs)
    if form == "borrego":
        ref_map_base = {
            "jump": [max(hs)],
            "jump_back": [hs[7]],
            "sweep": [hs[7]],
            "air": [max(hs)],
        }
        if anim in ref_map_base:
            vals = [v for v in ref_map_base[anim] if v > 0]
            s = TARGET_STAND_H / float(np.median(vals))
            return [s] * len(hs)
    if form == "borrego_domain":
        ref_map_dom = {
            "jump": [max(hs)],
            "jump_fwd": [hs[7]],
            "l1": [hs[6], hs[7]],
            "heavy": [hs[6], hs[7]],
            "sweep": [hs[7]],
            "air": [max(hs)],
        }
        if anim in ref_map_dom:
            vals = [v for v in ref_map_dom[anim] if v > 0]
            s = TARGET_STAND_H / float(np.median(vals))
            return [s] * len(hs)
    ref_hs = [hs[i] for i in (0, 1, 7) if hs[i] > 0]
    ref_h = float(np.median(ref_hs)) if ref_hs else float(max(hs))
    s = TARGET_STAND_H / ref_h
    return [s] * len(hs)


def install_character_anim(out_root: str, anim: str, pattern: str, strip_grid: bool) -> None:
    form = os.path.basename(out_root)
    if form == "borrego" and anim == "ko":
        raw_frames = extract_sheet_8_quadrants(resolve_src(pattern))
    else:
        raw_frames = extract_sheet_8(resolve_src(pattern), strip_grid=strip_grid)
    frames = [clean_stray_far(f) for f in raw_frames]
    if form == "borrego" and anim == "idle":
        # Row 1 shifts the front leg 12px left/6px taller; ping-pong row 0 keeps feet planted cleanly.
        frames = [frames[0], frames[1], frames[2], frames[3], frames[3], frames[2], frames[1], frames[0]]
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    hs = [b[3] - b[1] if b else 0 for b in boxes]
    scales = _frame_scales_for(form, anim, hs)

    out_dir = os.path.join(out_root, anim)
    if os.path.isdir(out_dir):
        shutil.rmtree(out_dir)
    os.makedirs(out_dir, exist_ok=True)

    for i, f_img in enumerate(frames):
        bb = boxes[i]
        scale = scales[i]
        canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        if bb:
            crop = f_img.crop(bb)
            nw = max(1, int(round(crop.width * scale)))
            nh = max(1, int(round(crop.height * scale)))
            resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
            x = (CELL - nw) // 2
            y = BASELINE - nh
            sx0, sy0 = max(0, -x), max(0, -y)
            dx0, dy0 = max(0, x), max(0, y)
            cw = min(nw - sx0, CELL - dx0)
            ch = min(nh - sy0, CELL - dy0)
            if cw > 0 and ch > 0:
                part = resized.crop((sx0, sy0, sx0 + cw, sy0 + ch))
                canvas.paste(part, (dx0, dy0), part)
        canvas.save(os.path.join(out_dir, f"{anim}_{i:02d}.png"))

    res_hs = [Image.open(os.path.join(out_dir, f"{anim}_{i:02d}.png")).getbbox() for i in range(8)]
    h_vals = [b[3] - b[1] for b in res_hs if b]
    print(f"{form}/{anim:10s}: h={min(h_vals)}..{max(h_vals)}")


def copy_anim(root: str, src_anim: str, dst_anim: str) -> None:
    sdir = os.path.join(root, src_anim)
    ddir = os.path.join(root, dst_anim)
    if os.path.isdir(ddir):
        shutil.rmtree(ddir)
    os.makedirs(ddir, exist_ok=True)
    for i, f in enumerate(sorted(glob.glob(os.path.join(sdir, "*.png")))):
        shutil.copy2(f, os.path.join(ddir, f"{dst_anim}_{i:02d}.png"))


def build_portrait(idle0_path: str, out_path: str) -> None:
    im = Image.open(idle0_path).convert("RGBA")
    arr = np.asarray(im)
    ys, xs = np.where(arr[..., 3] > 20)
    x0, x1 = int(xs.min()), int(xs.max()) + 1
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    bust_y1 = y0 + int(round((y1 - y0) * 0.52))
    bust = im.crop((x0, y0, x1, bust_y1))
    b_arr = np.asarray(bust)
    bys, bxs = np.where(b_arr[..., 3] > 20)
    bust = bust.crop((int(bxs.min()), int(bys.min()), int(bxs.max()) + 1, int(bys.max()) + 1))

    target = 256
    pad = 16
    scale = min((target - 2 * pad) / float(bust.width), (target - pad) / float(bust.height))
    nw = max(1, int(round(bust.width * scale)))
    nh = max(1, int(round(bust.height * scale)))
    resized = bust.resize((nw, nh), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (target, target), (0, 0, 0, 0))
    canvas.alpha_composite(resized, ((target - nw) // 2, target - nh))
    canvas.save(out_path, "PNG")
    print(f"Installed portrait -> {out_path}")


def extract_grid_vfx_fixed(path: str, strip_grid: bool, size: int, anchor: str, out_prefix: str) -> None:
    src = Image.open(path).convert("RGB")
    arr = floodfill_remove_magenta(np.asarray(src), strip_grid=strip_grid, enclosed_cut=True)
    H, W, _ = arr.shape
    cw, rh = W // 4, H // 2
    crops = []
    for idx in range(8):
        r, c = divmod(idx, 4)
        cell = Image.fromarray(arr[r * rh : (r + 1) * rh, c * cw : (c + 1) * cw], "RGBA")
        bb = cell.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox()
        crops.append(cell.crop(bb) if bb else Image.new("RGBA", (1, 1), (0, 0, 0, 0)))

    max_w = max(1, max(c.width for c in crops))
    max_h = max(1, max(c.height for c in crops))
    pad = 24 if anchor == "center" else 20
    scale = min((size - pad) / float(max_w), (size - pad) / float(max_h))

    for idx, crop in enumerate(crops):
        canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        if crop.width > 1 or crop.height > 1:
            nw = max(1, int(round(crop.width * scale)))
            nh = max(1, int(round(crop.height * scale)))
            res = crop.resize((nw, nh), Image.Resampling.LANCZOS)
            px = (size - nw) // 2
            py = (size - nh) // 2 if anchor == "center" else (size - 12 - nh)
            canvas.alpha_composite(res, (px, py))
        canvas.save(os.path.join(OUT_VFX, f"{out_prefix}_{idx:02d}.png"), "PNG")
    print(f"Installed VFX {out_prefix}_00..07.png ({size}x{size}, anchor={anchor})")


def install_vfx() -> None:
    if os.path.isdir(OUT_VFX):
        shutil.rmtree(OUT_VFX)
    os.makedirs(OUT_VFX, exist_ok=True)
    extract_grid_vfx_fixed(resolve_src("White_and_gold_feather_flying_8439a7da.jpg"), False, 256, "center", "feather_proj")
    extract_grid_vfx_fixed(resolve_src("Celestial_magic_seal_VFX_sprite_9d2cdadf.jpg"), False, 320, "bottom", "halo_trap")
    extract_grid_vfx_fixed(resolve_src("Celestial_spear_surging_right_VFX_0014d5a8.jpg"), False, 320, "center", "seraph_proj")
    extract_grid_vfx_fixed(resolve_src("Light_wisps_and_feathers_sprite_b06e698a.jpg"), True, 512, "bottom", "aura_buff")
    hollow_angel = os.path.join(ART_DIR, "borrego_aura_angel_hollow_1795552143900.jpg")
    extract_grid_vfx_fixed(hollow_angel if os.path.exists(hollow_angel) else resolve_src("Seraphim_wing_aura_sprite_sheet_121dd53e.jpg"), False, 512, "bottom", "aura_angel")


def clean_stage_magenta_bleed(rgba: np.ndarray) -> np.ndarray:
    """Remove any magenta fringes on white marble columns and temple arches."""
    out = rgba.astype(np.float32).copy()
    r, g, b, a = out[..., 0], out[..., 1], out[..., 2], out[..., 3]
    mag = np.minimum(r, b) - g
    active = (a > 0.0) & (np.abs(r - b) < 85.0)
    bright_mag = active & (mag > 42.0) & (g < 120.0)
    a = np.where(bright_mag, 0.0, a)
    fringe = active & (~bright_mag) & (mag > 14.0)
    a = np.where(fringe & (g < 95.0), np.minimum(a, np.clip(255.0 * (1.0 - (mag - 14.0) / 36.0), 0.0, 255.0)), a)
    r = np.where(fringe, np.minimum(r, g + 12.0), r)
    b = np.where(fringe, np.minimum(b, g + 14.0), b)
    out[..., 0] = np.clip(r, 0.0, 255.0)
    out[..., 1] = np.clip(g, 0.0, 255.0)
    out[..., 2] = np.clip(b, 0.0, 255.0)
    out[..., 3] = np.clip(a, 0.0, 255.0)
    return out.astype(np.uint8)


def install_stage() -> None:
    if os.path.isdir(OUT_STAGE):
        shutil.rmtree(OUT_STAGE)
    os.makedirs(OUT_STAGE, exist_ok=True)
    sky = Image.open(resolve_src("Celestial_sky_sanctuary_at_golde*1510214a.jpg")).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
    sky.save(os.path.join(OUT_STAGE, "sky.png"), "PNG")

    for out_name, pat, is_floor in (
        ("far.png", "Distant_temple_arches_and_ruins_b34e651e.jpg", False),
        ("mid.png", "Anime_fighting_game_background_l*574bf49b.jpg", False),
        ("floor.png", "Cel-shaded_anime_fighting_game_s*8332c1e3.jpg", True),
    ):
        im = Image.open(resolve_src(pat)).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
        arr = np.asarray(im).copy()
        if is_floor:
            arr[:460, :, :] = [255, 0, 255]
        rgba = floodfill_remove_magenta(arr, strip_grid=False, enclosed_cut=True)
        if not is_floor:
            rgba = clean_stage_magenta_bleed(rgba)
        Image.fromarray(rgba, "RGBA").save(os.path.join(OUT_STAGE, out_name), "PNG")
    print(f"Installed stage borrego_domain -> {OUT_STAGE}")


def convert_video(src_pat: str, dst_path: str) -> None:
    src = resolve_src(src_pat)
    os.makedirs(os.path.dirname(dst_path), exist_ok=True)
    cmd = [
        "ffmpeg", "-y", "-i", src,
        "-vf", "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2",
        "-c:v", "libtheora", "-q:v", "7",
        "-c:a", "libvorbis", "-q:a", "4",
        dst_path,
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        raise RuntimeError(f"ffmpeg failed for {src}: {res.stderr[-400:]}")
    print(f"Converted video -> {dst_path} ({os.path.getsize(dst_path) // 1024} KB)")


def main() -> None:
    if os.path.isdir(OUT_BASE):
        shutil.rmtree(OUT_BASE)
    os.makedirs(OUT_BASE, exist_ok=True)
    for anim, pat, sg in BASE_SHEETS:
        install_character_anim(OUT_BASE, anim, pat, sg)
    copy_anim(OUT_BASE, "cast_sudo", "cast_code")
    copy_anim(OUT_BASE, "cast_sudo", "coldbrew")
    build_portrait(os.path.join(OUT_BASE, "idle", "idle_00.png"), os.path.join(OUT_BASE, "portrait.png"))

    if os.path.isdir(OUT_DOMAIN):
        shutil.rmtree(OUT_DOMAIN)
    os.makedirs(OUT_DOMAIN, exist_ok=True)
    for anim, pat, sg in DOMAIN_SHEETS:
        install_character_anim(OUT_DOMAIN, anim, pat, sg)
    copy_anim(OUT_DOMAIN, "cast_sudo", "cast_code")
    copy_anim(OUT_DOMAIN, "cast_sudo", "coldbrew")
    copy_anim(OUT_DOMAIN, "jump", "jump_back")

    install_vfx()
    install_stage()

    if "--no-videos" not in sys.argv:
        convert_video("Young_man_enters_fighting_stance_19480778_1080p.mp4", OUT_INTRO_VIDEO)
        convert_video("Man_transforming_into_celestial_*f79217a2_1080p.mp4", OUT_DOMAIN_VIDEO)
        convert_video("Man_snapping_fingers_summoning_f*2ee6ae29_1080p.mp4", OUT_FAT_BASE_VIDEO)
        convert_video("Character_calling_down_heavenly_*099ee21a_1080p.mp4", OUT_FAT_DOMAIN_VIDEO)
    print("ALL BORREGO ASSETS INSTALLED!")


if __name__ == "__main__":
    main()
