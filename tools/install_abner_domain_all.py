import glob
import os
import shutil
import subprocess
from collections import deque

import numpy as np
from PIL import Image
from scipy import ndimage

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\abner trasformacion"
PROJ = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
OUT_DOMAIN = os.path.join(PROJ, "assets", "characters", "abner_domain")
OUT_VFX = os.path.join(PROJ, "assets", "vfx", "abner")
OUT_STAGE = os.path.join(PROJ, "assets", "stages", "root_access")
OUT_DOMAIN_VIDEO = os.path.join(PROJ, "assets", "domains", "abner", "domain.ogv")
OUT_FAT_VIDEO = os.path.join(PROJ, "assets", "fatalities", "abner", "fatality_domain.ogv")

CELL = 512
BASELINE = 488
TARGET_STAND_H = 448.0  # Matches abner/idle (445..460 px)
TARGET_CROUCH_H = 370.0

DOMAIN_SHEETS = [
    ("idle", "Character_transformation_sprite_*67657060.jpg", True),
    ("walk", "Character_walking_animation_spri*61113eb9.jpg", False),
    ("crouch", "Assassin_crouching_sprite_sheet_*8f67950b.jpg", False),
    ("jump", "Character_sprite_sheet_jump_anim*c874d7f6.jpg", False),
    ("jump_fwd", "Character_sprite_sheet_animation*81384c7b.jpg", False),
    ("l1", "Character_sprite_sheet_slashing_*969707c3.jpg", False),
    ("l2", "Assassin_character_sprite_sheet_*b23ea5c4.jpg", False),
    ("l3", "Character_sprite_sheet_spinning_*60c6810a.jpg", False),
    ("heavy", "Assassin_slashing_glowing_cross-*81fe3706.jpg", False),
    ("sweep", "Assassin_performing_sweep_kick_a*8b3b04d3.jpg", True),
    ("air", "Assassin_airborne_diving_kick_sp*560ebeb5.jpg", False),
    ("block", "Assassin_blocking_with_cyber_shield_3c045a4d.jpg", False),
    ("hitstun", "Character_animation_sprite_sheet*64160e70.jpg", True),
    ("ko", "Character_knockout_animation_spr*d3e77c44.jpg", False),
    ("espresso", "Character_performing_combat_anim*75bf3eb4.jpg", False),
    ("cast_sudo", "Assassin_throwing_digital_energy*19d437da.jpg", False),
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
        # Replace thin white/light-gray grid lines near 1/4, 2/4, 3/4 X and 1/2 Y with pure magenta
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


def install_character_anim(anim: str, pattern: str, strip_grid: bool) -> None:
    frames = [clean_stray_far(f) for f in extract_sheet_8(resolve_src(pattern), strip_grid=strip_grid)]
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    hs = [b[3] - b[1] if b else 0 for b in boxes]

    if anim == "ko" or anim == "crouch":
        scale = TARGET_STAND_H / float(max(hs))
    else:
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
                part = resized.crop((sx0, sy0, sx0 + cw, sy0 + ch))
                canvas.paste(part, (dx0, dy0), part)
        canvas.save(os.path.join(out_dir, f"{anim}_{i:02d}.png"))
    res_hs = [Image.open(os.path.join(out_dir, f"{anim}_{i:02d}.png")).getbbox() for i in range(8)]
    h_vals = [b[3] - b[1] for b in res_hs if b]
    print(f"abner_domain/{anim:10s}: h={min(h_vals)}..{max(h_vals)}")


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
    proj_frames = extract_sheet_8(resolve_src("Cyber_projectile_sprite_sheet_an*e8f27490.jpg"))
    for i, f_img in enumerate(proj_frames):
        bb = f_img.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox()
        canvas = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
        if bb:
            crop = f_img.crop(bb)
            crop.thumbnail((236, 236), Image.Resampling.LANCZOS)
            canvas.paste(crop, ((256 - crop.width) // 2, (256 - crop.height) // 2), crop)
        canvas.save(os.path.join(OUT_VFX, f"proj404_{i:02d}.png"))
    print("Installed proj404_00..07.png")

    aura_frames = extract_sheet_8(resolve_src("Cyber_shadow_aura_sprite_sheet_6ab980a6.jpg"))
    for i, f_img in enumerate(aura_frames):
        bb = f_img.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox()
        canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        if bb:
            crop = f_img.crop(bb)
            crop.thumbnail((496, 496), Image.Resampling.LANCZOS)
            canvas.paste(crop, ((512 - crop.width) // 2, 504 - crop.height), crop)
        canvas.save(os.path.join(OUT_VFX, f"aura404_{i:02d}.png"))
    print("Installed aura404_00..07.png")


def install_stage() -> None:
    os.makedirs(OUT_STAGE, exist_ok=True)
    for old in ("sky.jpg", "sky.jpg.import", "fg.png", "fg.png.import"):
        op = os.path.join(OUT_STAGE, old)
        if os.path.exists(op):
            os.remove(op)
    sky = Image.open(resolve_src("Cyberspace_void_with_data-eclips*1967d022.jpg")).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
    sky.save(os.path.join(OUT_STAGE, "sky.png"))
    for dst_name, pat in [
        ("far.png", "Cyberspace_void_with_data-eclips*5fe60cb1.jpg"),
        ("mid.png", "Hacker_terminal_and_server_pillar_9fa96c69.jpg"),
        ("floor.png", "Fighting_game_floor_strip_4e0d1ec8.jpg"),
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
    for anim, pat, strip_grid in DOMAIN_SHEETS:
        install_character_anim(anim, pat, strip_grid)
    copy_anim("cast_sudo", "cast_code")
    copy_anim("cast_sudo", "coldbrew")
    copy_anim("jump", "jump_back")
    install_vfx()
    install_stage()
    convert_ogv("Abner_activates_digital_domain_t*ee7bdedd_1080p.mp4", OUT_DOMAIN_VIDEO)
    convert_ogv("Character_dashes_and_slashes_arena_694685b0_1080p.mp4", OUT_FAT_VIDEO)
    print("ALL ABNER DOMAIN ASSETS INSTALLED!")


if __name__ == "__main__":
    main()
