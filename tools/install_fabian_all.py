import glob
import os
import shutil
import subprocess
import sys
from collections import deque

import numpy as np
from PIL import Image
from scipy import ndimage

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\profe fabian"
UPLOAD_DIR = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded"
ART_DIR = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534"
PROJ = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"

OUT_BASE = os.path.join(PROJ, "assets", "characters", "fabian")
OUT_DOMAIN = os.path.join(PROJ, "assets", "characters", "fabian_domain")
OUT_VFX = os.path.join(PROJ, "assets", "vfx", "fabian")
OUT_STAGE = os.path.join(PROJ, "assets", "stages", "fabian_domain")
OUT_INTRO_VIDEO = os.path.join(PROJ, "assets", "intros", "fabian", "intro.ogv")
OUT_DOMAIN_VIDEO = os.path.join(PROJ, "assets", "domains", "fabian", "domain.ogv")
OUT_FAT_BASE_VIDEO = os.path.join(PROJ, "assets", "fatalities", "fabian", "fatality.ogv")
OUT_FAT_DOMAIN_VIDEO = os.path.join(PROJ, "assets", "fatalities", "fabian", "fatality_domain.ogv")

CELL = 512
BASELINE = 488
TARGET_STAND_H = 446.0

BASE_SHEETS = [
    ("idle", os.path.join(UPLOAD_DIR, "media_1795490348433_391c2f71.jpg"), False),
    ("walk", "Man_walking_in_fighting_game_71b5428b.jpg", False),
    ("crouch", "Character_performing_crouch_defe*c5bad195.jpg", False),
    ("jump", "Man_jumping_sprite_sheet_animation_308eadff.jpg", False),
    ("jump_fwd", "Man_jumping_forward_sprite_sheet_12a38a66.jpg", False),
    ("jump_back", "Man_performing_backward_hop_anim*4671bd3d.jpg", False),
    ("l1", "Man_performing_left_jab_animation_3cf84dc9.jpg", False),
    ("l2", "Fighting_game_sprite_sheet_anima*82f9debc.jpg", False),
    ("l3", "Man_executing_roundhouse_kick_79c612e4.jpg", False),
    ("heavy", "Man_performing_heavy_palm_strike_ebbad5a1.jpg", False),
    ("sweep", "Man_performing_sweep_kick_animation_e3d114d1.jpg", False),
    ("air", "Man_executing_flying_side_kick_b6334e88.jpg", False),
    ("block", "Man_executing_defensive_block_st*d030e9d0.jpg", False),
    ("hitstun", "Character_hitstun_animation_spri*6aa12283.jpg", False),
    ("ko", "Man_falling_backward_knockout_an*37a37c9d.jpg", False),
    ("intro", "Man_performing_battle_intro_anim*707d9fef.jpg", False),
    ("cast_sudo", "Character_performing_throwing_an*852f8c0b.jpg", False),
    ("espresso", "Character_animation_sprite_sheet*66d8f884.jpg", False),
]

DOMAIN_SHEETS = [
    ("idle", os.path.join(UPLOAD_DIR, "media_1795490761228_014d6cfd.jpg"), False),
    ("walk", "Character_walking_sprite_sheet_l*8d9f1785.jpg", False),
    ("crouch", "Character_crouching_guard_sprite*465258f8.jpg", False),
    ("jump", "Character_jump_animation_sprite_*a0c9fc74.jpg", False),
    ("jump_fwd", "Character_sprite_sheet_animation_5b4ed709.jpg", False),
    ("l1", "Character_slashing_animation_spr*764257b3.jpg", False),
    ("l2", "Character_performing_diagonal_sl*f804e9a0.jpg", False),
    ("l3", "Character_performing_roundhouse_*7fa63b62.jpg", False),
    ("heavy", "Character_fighting_game_sprite_s*90d54ae9.jpg", False),
    ("sweep", "Character_performing_sweep_kick_*5e9eab3a.jpg", False),
    ("air", os.path.join(ART_DIR, "fabian_dom_air_v3_1795492853167.jpg"), False),
    ("block", "Character_sprite_sheet_defensive*c75e8244.jpg", False),
    ("hitstun", "Character_hitstun_animation_spri*4bf35b5d.jpg", False),
    ("ko", "Character_knockout_sprite_sheet_*414f321a.jpg", False),
    ("cast_sudo", "Character_sprite_sheet_animation*612faf30.jpg", False),
    ("espresso", os.path.join(ART_DIR, "fabian_dom_espresso_1795492863683.jpg"), False),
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


def extract_intro_5x4(sheet_path: str, strip_grid: bool = False) -> list[Image.Image]:
    """Handle intro sheet whose top row generated 5 poses and bottom row generated 4 poses."""
    src = Image.open(sheet_path).convert("RGB")
    arr = floodfill_remove_magenta(np.asarray(src), strip_grid=strip_grid, enclosed_cut=True)
    H, W, _ = arr.shape
    alpha = arr[..., 3] > 20
    nom_y = H // 2
    win_y = int(H * 0.08)
    row_ink = alpha[nom_y - win_y : nom_y + win_y, :].sum(axis=1)
    min_y = int(row_ink.min())
    best_ys = np.where(row_ink == min_y)[0] + (nom_y - win_y)
    split_y = int(best_ys[np.argmin(np.abs(best_ys - nom_y))])
    top = extract_row_smart(arr[:split_y, :], 5)
    bot = extract_row_smart(arr[split_y:, :], 4)
    return [top[0], top[1], top[2], top[3], top[4], bot[1], bot[2], bot[3]]


def _frame_scales_for(form: str, anim: str, hs: list[int]) -> list[float]:
    if anim in ("ko", "crouch"):
        s = TARGET_STAND_H / float(max(hs))
        return [s] * len(hs)

    if form == "fabian_domain":
        if anim == "heavy":
            # Row 0 was drawn ~18% smaller with overhead flame in 01..02; anchor standing scale per row.
            s_row0 = TARGET_STAND_H / float(hs[0]) if hs[0] > 0 else TARGET_STAND_H / float(max(hs))
            s_row1 = TARGET_STAND_H / float(hs[7]) if hs[7] > 0 else TARGET_STAND_H / float(max(hs))
            return [s_row0] * 4 + [s_row1] * (len(hs) - 4)
        if anim == "block":
            s_row0 = TARGET_STAND_H / float(np.median(hs[:4]))
            s_row1 = TARGET_STAND_H / float(np.median(hs[4:]))
            return [s_row0] * 4 + [s_row1] * (len(hs) - 4)
        if anim == "l2":
            # Frames 0..1 were drawn smaller at start of windup; keep body scale matched without clipping 02..07.
            s0 = 415.0 / float(np.median([hs[0], hs[1]]))
            s1 = TARGET_STAND_H / float(np.median([hs[3], hs[6], hs[7]]))
            return [s0, s0] + [s1] * (len(hs) - 2)
        ref_map = {
            "sweep": [hs[5], hs[6], hs[7]],
            "jump": [max(hs)],
            "l1": [hs[6], hs[7]],
            "hitstun": [hs[5], hs[6], hs[7]],
            "air": [max(hs[5], hs[7])],
            "jump_fwd": [hs[7]],
            "walk": hs,
        }
        if anim in ref_map:
            vals = [v for v in ref_map[anim] if v > 0]
            ref_h = float(np.median(vals)) if vals else float(max(hs))
            s = TARGET_STAND_H / ref_h
            return [s] * len(hs)

    if form == "fabian":
        ref_map_base = {
            "sweep": [hs[6], hs[7]],
            "air": [hs[6]],
        }
        if anim in ref_map_base:
            vals = [v for v in ref_map_base[anim] if v > 0]
            ref_h = float(np.median(vals)) if vals else float(max(hs))
            s = TARGET_STAND_H / ref_h
            return [s] * len(hs)

    ref_hs = [hs[i] for i in (0, 1, 7) if hs[i] > 0]
    ref_h = float(np.median(ref_hs)) if ref_hs else float(max(hs))
    s = TARGET_STAND_H / ref_h
    return [s] * len(hs)


def install_character_anim(out_root: str, anim: str, pattern: str, strip_grid: bool) -> None:
    form = os.path.basename(out_root)
    if form == "fabian" and anim == "intro":
        raw_frames = extract_intro_5x4(resolve_src(pattern), strip_grid=strip_grid)
    else:
        raw_frames = extract_sheet_8(resolve_src(pattern), strip_grid=strip_grid)
    frames = [clean_stray_far(f) for f in raw_frames]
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
    """Slice 4x2 VFX/aura sheet strictly by quadrants (after grid-line strip) so hollow auras keep exact alignment."""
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
    extract_grid_vfx_fixed(resolve_src("Glowing_energy_orb_projectile_sp*7952abba.jpg"), False, 256, "center", "matrix_proj")
    extract_grid_vfx_fixed(resolve_src("Holographic_mathematical_archite*e30aa064.jpg"), False, 320, "bottom", "var_trap")
    extract_grid_vfx_fixed(resolve_src("Energy_wave_projectile_sprite_sheet_39bcde01.jpg"), True, 320, "center", "mugetsu_proj")
    extract_grid_vfx_fixed(resolve_src("Anime_fighting_game_aura_sprite_ccac8f5d.jpg"), True, 512, "bottom", "aura_buff")
    extract_grid_vfx_fixed(resolve_src("Dark_aura_sprite_sheet_animation_6bf67f0e.jpg"), True, 512, "bottom", "aura_mugetsu")


def extract_mid_pillar_rgba(rgb_arr: np.ndarray) -> np.ndarray:
    """Remove pure #FF00FF while un-mixing obsidian smoke and preserving translucent cyan holograms."""
    rgb = rgb_arr.astype(np.float32)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    mag = np.minimum(r, b) - g

    bg = (r > 155.0) & (b > 155.0) & (g < 52.0) & (np.abs(r - b) < 55.0) & (mag > 105.0)
    a = np.where(bg, 0.0, 255.0)

    active = (a > 0.0) & (mag > 14.0) & (np.abs(r - b) < 95.0)

    # Dark obsidian smoke/wisps over #FF00FF -> clean translucent black/charcoal smoke
    smoke = active & (g < 52.0)
    k_s = np.clip(mag / 200.0, 0.0, 1.0)
    a = np.where(smoke, np.clip(255.0 * (1.0 - k_s), 0.0, 255.0), a)
    r = np.where(smoke, np.minimum(r, g + 8.0), r)
    b = np.where(smoke, np.minimum(b, g + 14.0), b)

    # Translucent cyan holographic panels over #FF00FF -> un-mix lavender tint back to crisp cyan glass
    holo = active & (g >= 52.0)
    k_h = np.clip((mag - 12.0) / 180.0, 0.0, 0.78)
    a_h = np.clip(255.0 * (1.0 - k_h * 0.85), 55.0, 255.0)
    r_h = np.minimum(r, np.clip(g * 0.48, 0.0, 255.0))
    g_h = np.clip(g * (1.0 + k_h * 0.65), 0.0, 255.0)
    b_h = np.clip(np.maximum(b - k_h * 110.0, g_h * 1.05), 0.0, 255.0)
    r = np.where(holo, r_h, r)
    g = np.where(holo, g_h, g)
    b = np.where(holo, b_h, b)
    a = np.where(holo, a_h, a)

    return np.stack(
        [np.clip(r, 0.0, 255.0), np.clip(g, 0.0, 255.0), np.clip(b, 0.0, 255.0), np.clip(a, 0.0, 255.0)],
        axis=-1,
    ).astype(np.uint8)


def clean_stage_magenta_bleed(rgba: np.ndarray) -> np.ndarray:
    """Remove residual magenta bleed on far obsidian monoliths."""
    out = rgba.astype(np.float32).copy()
    r, g, b, a = out[..., 0], out[..., 1], out[..., 2], out[..., 3]
    mag_excess = np.minimum(r, b) - g
    active = (a > 0.0) & (np.abs(r - b) < 85.0)
    bright_mag = active & (r > 145.0) & (b > 145.0) & (g < 105.0) & (mag_excess > 45.0)
    a = np.where(bright_mag, 0.0, a)
    case_a = active & (g < 75.0) & (mag_excess > 12.0) & (~bright_mag)
    new_a_a = np.minimum(a, np.clip(255.0 * (1.0 - np.maximum(0.0, mag_excess - 22.0) / 135.0), 0.0, 255.0))
    a = np.where(case_a, new_a_a, a)
    r = np.where(case_a, np.minimum(r, g + 10.0), r)
    b = np.where(case_a, np.minimum(b, g + 16.0), b)
    out[..., 0] = np.clip(r, 0.0, 255.0)
    out[..., 1] = np.clip(g, 0.0, 255.0)
    out[..., 2] = np.clip(b, 0.0, 255.0)
    out[..., 3] = np.clip(a, 0.0, 255.0)
    return out.astype(np.uint8)


def install_stage() -> None:
    if os.path.isdir(OUT_STAGE):
        shutil.rmtree(OUT_STAGE)
    os.makedirs(OUT_STAGE, exist_ok=True)
    sky = Image.open(resolve_src("Anime_fighting_game_sky_background_3196212a.jpg")).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
    sky.save(os.path.join(OUT_STAGE, "sky.png"), "PNG")

    for out_name, pat, is_floor in (
        ("far.png", "Distant_monoliths_and_bridges_5bd72f8c.jpg", False),
        ("mid.png", "Obsidian_pillars_and_holographic*bdaefd51.jpg", False),
        ("floor.png", "Fighting_game_floor_layout_a911236a.jpg", True),
    ):
        im = Image.open(resolve_src(pat)).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
        arr = np.asarray(im).copy()
        if out_name == "mid.png":
            rgba = extract_mid_pillar_rgba(arr)
        else:
            if is_floor:
                # Ensure top 65% has zero stray non-magenta artifacts
                arr[:470, :, :] = [255, 0, 255]
            rgba = floodfill_remove_magenta(arr, strip_grid=False, enclosed_cut=True)
            if not is_floor:
                rgba = clean_stage_magenta_bleed(rgba)
        Image.fromarray(rgba, "RGBA").save(os.path.join(OUT_STAGE, out_name), "PNG")
    print(f"Installed stage fabian_domain -> {OUT_STAGE}")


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
        convert_video("Professor_closes_laptop_and_stands_58b87dd8_1080p.mp4", OUT_INTRO_VIDEO)
        convert_video("Fabian_undergoing_dark_energy_tr*9f2d92b4_1080p.mp4", OUT_DOMAIN_VIDEO)
        convert_video("Fabian_defeats_rival_with_geometry_81e571d4_1080p.mp4", OUT_FAT_BASE_VIDEO)
        convert_video("Fabian_swings_black_reiatsu_blade_15f80e06_1080p.mp4", OUT_FAT_DOMAIN_VIDEO)
    print("ALL FABIAN ASSETS INSTALLED!")


if __name__ == "__main__":
    main()
