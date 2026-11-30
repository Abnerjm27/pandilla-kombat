import glob
import os
import shutil
import subprocess
from collections import deque

import numpy as np
from PIL import Image
from scipy import ndimage

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\david nuevos"
PROJ = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
OUT_BASE = os.path.join(PROJ, "assets", "characters", "david")
OUT_DOMAIN = os.path.join(PROJ, "assets", "characters", "david_domain")
OUT_VFX = os.path.join(PROJ, "assets", "vfx", "moto")
OUT_STAGE = os.path.join(PROJ, "assets", "stages", "david_fury")
OUT_INTRO_VIDEO = os.path.join(PROJ, "assets", "intros", "david", "intro.ogv")
OUT_DOMAIN_VIDEO = os.path.join(PROJ, "assets", "domains", "david", "domain.ogv")
OUT_FAT_BASE_VIDEO = os.path.join(PROJ, "assets", "fatalities", "david", "fatality.ogv")
OUT_FAT_DOMAIN_VIDEO = os.path.join(PROJ, "assets", "fatalities", "david", "fatality_domain.ogv")

CELL = 512
BASELINE = 488
TARGET_STAND_H = 448.0
TARGET_CROUCH_H = 370.0

BASE_SHEETS = [
    ("idle", "Man_performing_idle_fighting_stance_7d680b9c.jpg", False),
    ("walk", "Man_walking_walk_cycle_sprite_035f3448.jpg", False),
    ("crouch", "Character_performing_crouching_d*83eee821.jpg", False),
    ("jump", "Man_jumping_sprite_sheet_7f54bed2.jpg", False),
    ("jump_fwd", "Character_jumping_forward_sprite*cbcfe41a.jpg", False),
    ("jump_back", "Character_performing_backward_ev*8e5ceff1.jpg", False),
    ("l1", "Character_performing_left_jab_an*88c4ba17.jpg", False),
    ("l2", "Character_sprite_sheet_punching_*d4bbaab5.jpg", False),
    ("l3", "Character_executing_roundhouse_k*f8932edc.jpg", False),
    ("heavy", "Character_performing_heavy_risin*823a13d2.jpg", False),
    ("sweep", "Man_executing_sweep_kick_animation_3289ba28.jpg", False),
    ("air", "Man_performing_flying_kick_073e2688.jpg", False),
    ("block", "Character_blocking_animation_spr*5d5b83e9.jpg", False),
    ("hitstun", "Fighting_game_sprite_sheet_anima*f866f08a.jpg", False),
    ("ko", "Character_knockout_animation_spr*cc3461d1.jpg", False),
    ("intro", "Character_fighting_game_sprite_s*33a1dca7.jpg", False),
    ("espresso", "Character_power-up_sprite_sheet_*60eb5e4a.jpg", False),
    ("cast_sudo", "Character_sprite_sheet_throwing_*46869aa5.jpg", False),
]

DOMAIN_SHEETS = [
    ("idle", "Character_transformation_fightin*dc5c4aeb.jpg", False),
    ("walk", "Biker_walking_animation_sprite_s*378aabf8.jpg", True),
    ("crouch", "Biker_character_crouching_defens*2ab68c7e.jpg", False),
    ("jump", "Character_jumping_sprite_sheet_grid_8b174aeb.jpg", True),
    ("jump_fwd", "Biker_executing_aerial_flip_anim*125abbbe.jpg", False),
    ("l1", "Character_sprite_sheet_animation*4ac8bf6c.jpg", False),
    ("l2", "Biker_character_hellfire_cross_p*0260b6d0.jpg", False),
    ("l3", "Character_performing_high_roundh*137e6472.jpg", False),
    ("heavy", "Biker_slamming_fiery_chain_whip_f56b006e.jpg", False),
    ("sweep", "Biker_performing_sweep_drift_kick_19d4827a.jpg", False),
    ("air", "Character_performing_aerial_flyi*be2cbeed.jpg", False),
    ("block", "Character_blocking_with_fiery_sh*fa9192fc.jpg", False),
    ("hitstun", "Infernal_biker_hitstun_sprite_sheet_f26705e6.jpg", False),
    ("ko", "Biker_knockout_sprite_sheet_anim*9224fb3b.jpg", False),
    ("espresso", "Biker_roaring_with_hellfire_94844609.jpg", False),
    ("cast_sudo", "Biker_summoning_hellfire_flames_c873aa82.jpg", False),
]


def resolve_src(pattern: str) -> str:
    matches = glob.glob(os.path.join(SRC_DIR, pattern))
    if not matches:
        raise FileNotFoundError(f"Missing {pattern} in {SRC_DIR}")
    return matches[0]


def floodfill_remove_magenta(rgb: np.ndarray, strip_grid: bool = False) -> np.ndarray:
    h, w, _ = rgb.shape
    work = rgb.copy()
    if strip_grid:
        for gx in (w // 4, w // 2, (3 * w) // 4):
            work[:, max(0, gx - 4) : min(w, gx + 5)] = [255, 0, 255]
        gy = h // 2
        work[max(0, gy - 4) : min(h, gy + 5), :] = [255, 0, 255]

    r = work[..., 0].astype(np.float32)
    g = work[..., 1].astype(np.float32)
    b = work[..., 2].astype(np.float32)

    mag_excess = np.minimum(r, b) - g
    is_bg_cand = (r > 175.0) & (b > 175.0) & (g < 105.0) & (np.abs(r - b) < 55.0) & (mag_excess > 85.0)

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

    strict_bg = (r > 210.0) & (b > 210.0) & (g < 65.0) & (np.abs(r - b) < 35.0)
    bg |= strict_bg

    dilated_bg = ndimage.binary_dilation(bg, iterations=1)
    edge = dilated_bg & (~bg)
    edge_mag = edge & (mag_excess > 30.0) & (np.abs(r - b) < 60.0)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    alpha = np.where(bg, 0.0, 255.0)
    alpha = np.where(edge_mag, np.clip(255.0 * (1.0 - (mag_excess - 30.0) / 140.0), 40.0, 255.0), alpha)
    clean_r = np.where(edge_mag, np.minimum(r, g + 45.0), r)
    clean_b = np.where(edge_mag, np.minimum(b, g + 45.0), b)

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


def extract_sheet_8(sheet_path: str, strip_grid: bool = False) -> list[Image.Image]:
    src = Image.open(sheet_path).convert("RGB")
    arr = floodfill_remove_magenta(np.asarray(src), strip_grid=strip_grid)
    H, W, _ = arr.shape
    alpha = arr[..., 3] > 20
    nom_y = H // 2
    win_y = int(H * 0.08)
    row_ink = alpha[nom_y - win_y : nom_y + win_y, :].sum(axis=1)
    min_y = int(row_ink.min())
    best_ys = np.where(row_ink == min_y)[0] + (nom_y - win_y)
    split_y = int(best_ys[np.argmin(np.abs(best_ys - nom_y))])
    return extract_row_smart(arr[:split_y, :], 4) + extract_row_smart(arr[split_y:, :], 4)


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


def install_character_anim(out_root: str, anim: str, pattern: str, strip_grid: bool) -> None:
    frames = [clean_stray_far(f) for f in extract_sheet_8(resolve_src(pattern), strip_grid=strip_grid)]
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    hs = [b[3] - b[1] if b else 0 for b in boxes]

    if anim == "ko" or anim == "crouch":
        scale = TARGET_STAND_H / float(max(hs))
    else:
        # Use standing frames (0, 1, 7) so mid-swing VFX or flames never shrink the body!
        ref_hs = [hs[i] for i in (0, 1, 7) if hs[i] > 0]
        ref_h = float(np.median(ref_hs)) if ref_hs else float(max(hs))
        scale = TARGET_STAND_H / ref_h

    out_dir = os.path.join(out_root, anim)
    os.makedirs(out_dir, exist_ok=True)
    for f in os.listdir(out_dir):
        if f.endswith(".png"):
            os.remove(os.path.join(out_dir, f))

    for i, f_img in enumerate(frames):
        bb = boxes[i]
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
    print(f"{os.path.basename(out_root)}/{anim:10s}: h={min(h_vals)}..{max(h_vals)}")


def copy_anim(root: str, src_anim: str, dst_anim: str) -> None:
    sdir = os.path.join(root, src_anim)
    ddir = os.path.join(root, dst_anim)
    os.makedirs(ddir, exist_ok=True)
    for f in os.listdir(ddir):
        if f.endswith(".png"):
            os.remove(os.path.join(ddir, f))
    for i, f in enumerate(sorted(glob.glob(os.path.join(sdir, "*.png")))):
        shutil.copy2(f, os.path.join(ddir, f"{dst_anim}_{i:02d}.png"))


def install_vfx() -> None:
    os.makedirs(OUT_VFX, exist_ok=True)
    moto_frames = extract_sheet_8(resolve_src("Motorcycle_sprite_sheet_animation_2ff32dea.jpg"))
    for i, f_img in enumerate(moto_frames):
        bb = f_img.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox()
        canvas = Image.new("RGBA", (320, 320), (0, 0, 0, 0))
        if bb:
            crop = f_img.crop(bb)
            crop.thumbnail((296, 296), Image.Resampling.LANCZOS)
            canvas.paste(crop, ((320 - crop.width) // 2, (320 - crop.height) // 2), crop)
        canvas.save(os.path.join(OUT_VFX, f"moto_{i:02d}.png"))
    print("Installed new 3-phase moto_00..07.png")

    aura_frames = extract_sheet_8(resolve_src("Infernal_biker_hellfire_aura_spr*6e4ca4c5.jpg"))
    for i, f_img in enumerate(aura_frames):
        bb = f_img.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox()
        canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        if bb:
            crop = f_img.crop(bb)
            crop.thumbnail((496, 496), Image.Resampling.LANCZOS)
            canvas.paste(crop, ((512 - crop.width) // 2, 504 - crop.height), crop)
        canvas.save(os.path.join(OUT_VFX, f"aura_infernal_{i:02d}.png"))
    print("Installed aura_infernal_00..07.png")


def install_stage() -> None:
    os.makedirs(OUT_STAGE, exist_ok=True)
    for old in ("sky.jpg", "sky.jpg.import", "fg.png", "fg.png.import"):
        op = os.path.join(OUT_STAGE, old)
        if os.path.exists(op):
            os.remove(op)
    sky = Image.open(resolve_src("Molten_eclipse_sky_over_city_6b3dec08.jpg")).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
    sky.save(os.path.join(OUT_STAGE, "sky.png"))
    for dst_name, pat in [
        ("far.png", "Highway_overpass_pillars_with_st*ec208507.jpg"),
        ("mid.png", "Game_props_on_magenta_background_d387e4ca.jpg"),
        ("floor.png", "Asphalt_highway_floor_strip_game_29c5b6bd.jpg"),
    ]:
        src = Image.open(resolve_src(pat)).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
        rgba = floodfill_remove_magenta(np.asarray(src))
        Image.fromarray(rgba, "RGBA").save(os.path.join(OUT_STAGE, dst_name))
    print("Installed 4-layer stage in", OUT_STAGE)


def convert_ogv(mp4_pat: str, out_ogv: str) -> None:
    os.makedirs(os.path.dirname(out_ogv), exist_ok=True)
    mp4 = resolve_src(mp4_pat)
    cmd = [
        "ffmpeg", "-y", "-i", mp4,
        "-vf", "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2",
        "-c:v", "libtheora", "-q:v", "8",
        "-c:a", "libvorbis", "-q:a", "5",
        out_ogv,
    ]
    subprocess.run(cmd, check=True)
    print("Converted video:", out_ogv)


def main() -> None:
    # Remove any old leftover animations from david/ so zero old sprites remain
    if os.path.exists(OUT_BASE):
        shutil.rmtree(OUT_BASE)
    for anim, pat, sg in BASE_SHEETS:
        install_character_anim(OUT_BASE, anim, pat, sg)
    copy_anim(OUT_BASE, "cast_sudo", "cast_code")
    copy_anim(OUT_BASE, "cast_sudo", "coldbrew")

    if os.path.exists(OUT_DOMAIN):
        shutil.rmtree(OUT_DOMAIN)
    for anim, pat, sg in DOMAIN_SHEETS:
        install_character_anim(OUT_DOMAIN, anim, pat, sg)
    copy_anim(OUT_DOMAIN, "cast_sudo", "cast_code")
    copy_anim(OUT_DOMAIN, "cast_sudo", "coldbrew")
    copy_anim(OUT_DOMAIN, "jump", "jump_back")

    install_vfx()
    install_stage()
    convert_ogv("Young_man_arrives_on_motorcycle_4309118d.mp4", OUT_INTRO_VIDEO)
    convert_ogv("Character_triggering_fiery_trans*423b8a94_1080p.mp4", OUT_DOMAIN_VIDEO)
    convert_ogv("Biker_riding_flaming_motorcycle_2dde9497_1080p.mp4", OUT_FAT_BASE_VIDEO)
    convert_ogv("Biker_mounting_blazing_motorcycle_880cefb6_1080p.mp4", OUT_FAT_DOMAIN_VIDEO)
    print("ALL DAVID + DAVID DOMAIN ASSETS INSTALLED!")


if __name__ == "__main__":
    main()
