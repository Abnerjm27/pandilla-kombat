import glob
import os
import shutil
import subprocess
from collections import deque

import numpy as np
from PIL import Image
from scipy import ndimage

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\negro trasformacion"
PROJ = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
OUT_DOMAIN = os.path.join(PROJ, "assets", "characters", "negro_domain")
OUT_VFX = os.path.join(PROJ, "assets", "vfx", "stress")
OUT_STAGE = os.path.join(PROJ, "assets", "stages", "negro_stress")
OUT_VIDEO = os.path.join(PROJ, "assets", "domains", "negro", "domain.ogv")

CELL = 512
BASELINE = 488
TARGET_STAND_H = 446.0  # Matches negro/idle_00 (445..448 px)
TARGET_CROUCH_H = 370.0

DOMAIN_SHEETS = [
    ("idle", "Character_transformation_fightin*29e63f61.jpg"),
    ("walk", "Purple_demon_walking_sprite_sheet_13a53930.jpg"),
    ("crouch", "Demon_performing_crouching_defen*e5897fdf.jpg"),
    ("jump", "Purple_demon_jump_sprite_sheet_15ed2fde.jpg"),
    ("jump_fwd", "Purple_demon_performing_forward_*188b9620.jpg"),
    ("l1", "Purple_demon_performing_claw_jab_6dea9a6d.jpg"),
    ("l2", "Purple_demon_punching_sprite_sheet_2910d259.jpg"),
    ("l3", "Purple_demon_executing_kick_anim*19f9cab7.jpg"),
    ("heavy", "Purple_demon_executing_soccer_kick_f9083670.jpg"),
    ("sweep", "Demon_performing_sliding_tackle_*6d7490df.jpg"),
    ("air", "Purple_demon_performing_flying_kick_3011957a.jpg"),
    ("block", "Purple_demon_defensive_block_sprite_ca2211d2.jpg"),
    ("hitstun", "Demon_recoiling_from_hit_e0017621.jpg"),
    ("ko", "Purple_Demon_knockout_sprite_sheet_8e15bef2.jpg"),
    ("espresso", "Purple_demon_powers_up_5098ae1b.jpg"),
    ("cast_sudo", "Demon_kicking_energy_soccer_ball_b1fff17b.jpg"),
]


def resolve_src(pattern: str) -> str:
    matches = glob.glob(os.path.join(SRC_DIR, pattern))
    if not matches:
        raise FileNotFoundError(f"Missing {pattern} in {SRC_DIR}")
    return matches[0]


def floodfill_remove_magenta(rgb: np.ndarray) -> np.ndarray:
    """Remove pure #FF00FF background connected to edges/grid gaps WITHOUT touching interior purple demon colors."""
    h, w, _ = rgb.shape
    r = rgb[..., 0].astype(np.float32)
    g = rgb[..., 1].astype(np.float32)
    b = rgb[..., 2].astype(np.float32)

    # Pure magenta key candidates (bright R & B, low G, R~B)
    mag_excess = np.minimum(r, b) - g
    is_bg_cand = (r > 175.0) & (b > 175.0) & (g < 105.0) & (np.abs(r - b) < 55.0) & (mag_excess > 85.0)

    # Seed flood-fill from image borders + 4x2 grid midlines so enclosed pockets between frames also clear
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

    # Also clear interior enclosed pure-magenta holes (e.g. between arm and torso) with strict threshold
    strict_bg = (r > 210.0) & (b > 210.0) & (g < 65.0) & (np.abs(r - b) < 35.0)
    bg |= strict_bg

    # Soft 1px border feather + magenta despill only on pixels adjacent to bg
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


def extract_sheet_8(sheet_path: str) -> list[Image.Image]:
    src = Image.open(sheet_path).convert("RGB")
    arr = floodfill_remove_magenta(np.asarray(src))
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


def install_character_anim(anim: str, pattern: str) -> None:
    frames = [clean_stray_far(f) for f in extract_sheet_8(resolve_src(pattern))]
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    hs = [b[3] - b[1] if b else 0 for b in boxes]

    if anim == "ko" or anim == "crouch":
        scale = TARGET_STAND_H / float(max(hs))
    else:
        # Use standing frames (0, 1, 7) so mid-swing VFX or aura flares never shrink the demon body!
        ref_hs = [hs[i] for i in (0, 1, 7) if hs[i] > 0]
        ref_h = float(np.median(ref_hs)) if ref_hs else float(max(hs))
        scale = TARGET_STAND_H / ref_h

    out_dir = os.path.join(OUT_DOMAIN, anim)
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
                canvas.paste(resized.crop((sx0, sy0, sx0 + cw, sy0 + ch)), (dx0, dy0), resized.crop((sx0, sy0, sx0 + cw, sy0 + ch)))
        canvas.save(os.path.join(out_dir, f"{anim}_{i:02d}.png"))
    res_hs = [Image.open(os.path.join(out_dir, f"{anim}_{i:02d}.png")).getbbox() for i in range(8)]
    h_vals = [b[3] - b[1] for b in res_hs if b]
    print(f"negro_domain/{anim:10s}: h={min(h_vals)}..{max(h_vals)}")


def copy_anim(src_anim: str, dst_anim: str) -> None:
    sdir = os.path.join(OUT_DOMAIN, src_anim)
    ddir = os.path.join(OUT_DOMAIN, dst_anim)
    os.makedirs(ddir, exist_ok=True)
    for f in os.listdir(ddir):
        if f.endswith(".png"):
            os.remove(os.path.join(ddir, f))
    for i, f in enumerate(sorted(glob.glob(os.path.join(sdir, "*.png")))):
        shutil.copy2(f, os.path.join(ddir, f"{dst_anim}_{i:02d}.png"))


def install_vfx() -> None:
    os.makedirs(OUT_VFX, exist_ok=True)
    # 1. Demon soccer ball (3 phases: 0-1 spawn, 2-5 flight, 6-7 explosion)
    ball_frames = extract_sheet_8(resolve_src("Demonic_soccer_ball_sprite_sheet_a9f3ce83.jpg"))
    for i, f_img in enumerate(ball_frames):
        bb = f_img.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox()
        canvas = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
        if bb:
            crop = f_img.crop(bb)
            crop.thumbnail((236, 236), Image.Resampling.LANCZOS)
            canvas.paste(crop, ((256 - crop.width) // 2, (256 - crop.height) // 2), crop)
        canvas.save(os.path.join(OUT_VFX, f"demon_ball_{i:02d}.png"))
    print("Installed demon_ball_00..07.png")

    # 2. Purple demon aura (8 frames)
    aura_frames = extract_sheet_8(resolve_src("Purple_demon_aura_sprite_sheet_9cdf52ca.jpg"))
    for i, f_img in enumerate(aura_frames):
        bb = f_img.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox()
        canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        if bb:
            crop = f_img.crop(bb)
            crop.thumbnail((496, 496), Image.Resampling.LANCZOS)
            canvas.paste(crop, ((512 - crop.width) // 2, 504 - crop.height), crop)
        canvas.save(os.path.join(OUT_VFX, f"negro_demon_aura_{i:02d}.png"))
    print("Installed negro_demon_aura_00..07.png")


def install_stage() -> None:
    os.makedirs(OUT_STAGE, exist_ok=True)
    for old in ("sky.jpg", "sky.jpg.import", "fg.png", "fg.png.import"):
        op = os.path.join(OUT_STAGE, old)
        if os.path.exists(op):
            os.remove(op)
    # sky.png opaque 1280x720
    sky = Image.open(resolve_src("Demonic_sky_with_purple_moon_3536dbb1.jpg")).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
    sky.save(os.path.join(OUT_STAGE, "sky.png"))

    for dst_name, pat in [
        ("far.png", "Stadium_towers_glowing_with_neon_ccfbd7bf.jpg"),
        ("mid.png", "Demonic_soccer_props_game_backgr*49907128.jpg"),
        ("floor.png", "Stadium_turf_floor_strip_ea6296a4.jpg"),
    ]:
        src = Image.open(resolve_src(pat)).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
        rgba = floodfill_remove_magenta(np.asarray(src))
        Image.fromarray(rgba, "RGBA").save(os.path.join(OUT_STAGE, dst_name))
    print("Installed 4-layer stage in", OUT_STAGE)


def install_domain_video() -> None:
    os.makedirs(os.path.dirname(OUT_VIDEO), exist_ok=True)
    mp4 = resolve_src("Character_transforms_into_demon_*4aa9cdf0_1080p.mp4")
    cmd = [
        "ffmpeg", "-y", "-i", mp4,
        "-vf", "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2",
        "-c:v", "libtheora", "-q:v", "8",
        "-c:a", "libvorbis", "-q:a", "5",
        OUT_VIDEO,
    ]
    subprocess.run(cmd, check=True)
    print("Converted domain video:", OUT_VIDEO)


def main() -> None:
    for anim, pat in DOMAIN_SHEETS:
        install_character_anim(anim, pat)
    copy_anim("cast_sudo", "cast_code")
    copy_anim("cast_sudo", "coldbrew")
    copy_anim("jump", "jump_back")
    install_vfx()
    install_stage()
    install_domain_video()
    print("ALL NEGRO DOMAIN ASSETS INSTALLED!")


if __name__ == "__main__":
    main()
