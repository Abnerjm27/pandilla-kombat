"""Procesa e instala sprites, portrait, VFX y aura de RONALD (Base + Transformación Disco 80s)
para Parche Fighter en assets/characters/ronald/, assets/characters/ronald_domain/ y assets/vfx/ronald/.
"""
import glob
import os
from collections import deque

import numpy as np
from PIL import Image
from scipy import ndimage

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\nuevos"
PROJ_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
OUT_BASE = os.path.join(PROJ_DIR, "assets", "characters", "ronald")
OUT_DOMAIN = os.path.join(PROJ_DIR, "assets", "characters", "ronald_domain")
OUT_VFX = os.path.join(PROJ_DIR, "assets", "vfx", "ronald")

CANVAS = 512
BOT_PAD = 24
BOT_Y = CANVAS - BOT_PAD  # 488 -> bottom-most pixel at y = 487
STAND_H = 440.0
MAX_W = 504
MAX_H = CANVAS - BOT_PAD - 4  # 484

RONALD_BASE = [
    ("idle",      "Man_performing_idle_dance_bounce_23f62d4a.jpg",       False),
    ("walk",      "Dancer_walking_sprite_sheet_4e826b25.jpg",            False),
    ("crouch",    "Character_crouch_fighting_sprite*058f3b17.jpg",       False),
    ("jump",      "Character_jump_animation_sprite_*1dcab5ed.jpg",       False),
    ("jump_fwd",  "Character_performing_breakdance_*8881a407.jpg",       True),
    ("jump_back", "Character_sprite_sheet_animation*92b95127.jpg",       False),
    ("l1",        "Man_throwing_a_jab_2d019741.jpg",                     True),
    ("l2",        "Man_performing_spinning_backfist*1e22a45c.jpg",       True),
    ("l3",        "Man_performing_high_kick_sprite_37ac3b29.jpg",        True),
    ("heavy",     "Man_performing_breakdance_flare_*f45ab015.jpg",       True),
    ("sweep",     "Breakdance_sprite_sheet_on_magen*725895ff.jpg",       True),
    ("air",       "Man_performing_flying_kick_anima*c993b871.jpg",       True),
    ("block",     "Character_blocking_animation_spr*0ef904f8.jpg",       True),
    ("hitstun",   "Fighting_game_sprite_sheet_anima*4b7a124d.jpg",       False),
    ("ko",        "Character_knocked_out_sprite_sheet_addbe26c.jpg",     False),
    ("intro",     "Man_performing_battle_intro_anim*ab0b621e.jpg",       True),
    ("espresso",  "Character_fighting_game_sprite_*169cfbf4.jpg",       True),
    ("cast_sudo", "Man_summoning_neon_soundwave_burst_ce34d8d6.jpg",     True),
]

RONALD_DOMAIN = [
    ("idle",      "Man_dancing_in_disco_outfit_83ca8ce2.jpg",            True),
    ("walk",      "Disco_dancer_performing_sprite_*93258872.jpg",        True),
    ("crouch",    "Disco_dancer_crouching_sprite_sheet_fe4abeba.jpg",    True),
    ("jump",      "Disco_dancer_performing_star_jump_1deb67d0.jpg",      True),
    ("jump_fwd",  "Disco_dancer_performing_somersau*f387a2e2.jpg",       True),
    ("jump_back", "Retro_disco_dancer_moonwalking_75c78f02.jpg",         True),
    ("l1",        "Retro_dancer_performing_glove_jab_70d86185.jpg",      True),
    ("l2",        "Disco_dancer_performing_backfist*ad33ca99.jpg",       True),
    ("l3",        "Keep_the_EXACT_same_transformed_956504d6.jpg",        True),
    ("sweep",     "Disco_dancer_performing_floor_sweep_c0997455.jpg",    True),
    ("air",       "Disco_dancer_performing_flying_kick_5d88d4e5.jpg",    True),
    ("block",     "Retro_disco_dancer_blocking_attack_07927b22.jpg",     True),
    ("hitstun",   "Disco_dancer_fighting_game_sprite_bd9ca1a3.jpg",      False),
    ("ko",        "Retro_disco_dancer_knockout_anim*04e18875.jpg",       False),
    ("espresso",  "Disco_dancer_animation_sprite_sheet_2e4fe89d.jpg",    True),
    ("cast_sudo", "Disco_dancer_launching_laser_ball_76c3ed3c.jpg",      True),
]

RONALD_VFX = [
    ("sound_proj", "Soundwave_projectile_sprite_sheet_2b2b6690.jpg",  "center"),
    ("disco_proj", "Disco_ball_projectile_sprite_sheet_82ecffb9.jpg", "center"),
    ("aura",       "Anime_fighting_character_aura_VFX_85199989.jpg",  "bottom"),
]


def resolve_source(pattern: str) -> str:
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No match for pattern: {pattern}")
    return matches[0]


def remove_magenta_flood(rgb: np.ndarray, is_vfx: bool = False) -> np.ndarray:
    """Flood-fill magenta background from image borders + high-purity enclosed magenta pockets.
    Preserves interior pink/magenta neon (glasses, disco lights, glow) and despills edges.
    """
    H, W = rgb.shape[:2]
    r = rgb[..., 0].astype(np.float32)
    g = rgb[..., 1].astype(np.float32)
    b = rgb[..., 2].astype(np.float32)
    mag_excess = np.minimum(r, b) - g

    is_pure_mag = (mag_excess > 55.0) & (r > 105.0) & (b > 100.0) & (np.abs(r - b) < 85.0)
    vis = np.zeros((H, W), dtype=bool)
    q = deque()

    for x in range(W):
        for y in (0, H - 1):
            if is_pure_mag[y, x] and not vis[y, x]:
                vis[y, x] = True
                q.append((y, x))
    for y in range(H):
        for x in (0, W - 1):
            if is_pure_mag[y, x] and not vis[y, x]:
                vis[y, x] = True
                q.append((y, x))

    while q:
        cy, cx = q.popleft()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < H and 0 <= nx < W and not vis[ny, nx] and is_pure_mag[ny, nx]:
                vis[ny, nx] = True
                q.append((ny, nx))

    if is_vfx:
        enclosed_mag = (mag_excess > 125.0) & (r > 180.0) & (b > 180.0) & (g < 50.0) & (np.abs(r - b) < 45.0)
    else:
        enclosed_mag = (mag_excess > 105.0) & (r > 175.0) & (b > 175.0) & (g < 65.0) & (np.abs(r - b) < 55.0)

    bg_mask = vis | enclosed_mag
    ring = ndimage.binary_dilation(bg_mask, iterations=2) & (~bg_mask)
    edge_mag = ring & (mag_excess > 18.0) & (np.abs(r - b) < 95.0)

    alpha = np.where(
        bg_mask,
        0.0,
        np.where(edge_mag, np.clip(1.0 - (mag_excess - 18.0) / 55.0, 0.15, 1.0), 1.0),
    )
    clean_r = np.where(edge_mag, np.minimum(r, g + 20.0), r)
    clean_b = np.where(edge_mag, np.minimum(b, g + 20.0), b)

    out = np.zeros((H, W, 4), dtype=np.uint8)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    return out


def find_row_split(fg: np.ndarray) -> int:
    H, _ = fg.shape
    row_cnt = fg.sum(axis=1)
    lo = int(H * 0.42)
    hi = int(H * 0.58)
    return lo + int(np.argmin(row_cnt[lo:hi]))


def find_col_splits(fg_row: np.ndarray, W: int) -> list[int]:
    cc = fg_row.sum(axis=0)
    xs = [0]
    for frac in (0.25, 0.50, 0.75):
        lo = max(xs[-1] + 180, int(W * (frac - 0.08)))
        hi = min(W - 180, int(W * (frac + 0.08)))
        if hi <= lo:
            lo = max(xs[-1] + 60, int(W * frac) - 40)
            hi = min(W - 60, int(W * frac) + 40)
        xs.append(lo + int(np.argmin(cc[lo:hi])))
    xs.append(W)
    return xs


def slice_cells(rgba: np.ndarray, inset: int = 0) -> list[np.ndarray]:
    H, W = rgba.shape[:2]
    if inset > 0:
        cw, ch = W // 4, H // 2
        cells = []
        for r in range(2):
            for c in range(4):
                x0 = c * cw + inset
                x1 = (c + 1) * cw - inset
                y0 = r * ch + inset
                y1 = (r + 1) * ch - inset
                cells.append(rgba[y0:y1, x0:x1].copy())
        return cells

    fg = rgba[..., 3] > 20
    ry = find_row_split(fg)
    cells = []
    for y0, y1 in ((0, ry), (ry, H)):
        xs = find_col_splits(fg[y0:y1, :], W)
        for c in range(4):
            cells.append(rgba[y0:y1, xs[c]:xs[c + 1]].copy())
    return cells


def clean_cell(cell: np.ndarray, has_vfx: bool) -> np.ndarray:
    sub = cell.copy()
    sh, sw = sub.shape[:2]
    mask = sub[..., 3] > 20
    labeled, n = ndimage.label(mask, structure=np.ones((3, 3)))
    if n == 0:
        return sub
    sizes = ndimage.sum(mask, labeled, range(1, n + 1))
    main_lbl = int(np.argmax(sizes)) + 1
    min_area = 15 if has_vfx else 30
    border_max_area = 1200 if has_vfx else 1800

    for lbl_i in range(1, n + 1):
        if lbl_i == main_lbl:
            continue
        area = sizes[lbl_i - 1]
        if area < min_area:
            sub[labeled == lbl_i, 3] = 0
            continue
        ys_i, xs_i = np.where(labeled == lbl_i)
        touches_cut = (xs_i.min() <= 2) or (xs_i.max() >= sw - 3)
        if touches_cut and area < border_max_area:
            sub[labeled == lbl_i, 3] = 0
    return sub


def tight_crop(arr: np.ndarray) -> Image.Image:
    ys, xs = np.where(arr[..., 3] > 20)
    if len(xs) == 0:
        return Image.new("RGBA", (1, 1), (0, 0, 0, 0))
    sub = arr[int(ys.min()):int(ys.max()) + 1, int(xs.min()):int(xs.max()) + 1]
    return Image.fromarray(sub, "RGBA")


def estimate_body_cx(im: Image.Image, mode: str = "ground") -> int:
    nw, nh = im.size
    if mode in ("center", "air"):
        arr = np.asarray(im)
        a = arr[..., 3] > 180
        _, xs_a = np.where(a)
        if len(xs_a) >= 40:
            return int(round(float(np.median(xs_a))))
        return nw // 2
    if nw <= 280:
        return nw // 2
    arr = np.asarray(im)
    bot = arr[int(nh * 0.45):, :, :]
    a = bot[..., 3] > 160
    _, xs = np.where(a)
    if len(xs) >= 40:
        return int(round(float(np.median(xs))))
    return nw // 2


def pack_512(
    crops: list[Image.Image],
    scale: float,
    out_dir: str,
    prefix: str,
    cx_mode: str = "ground",
    anchor: str = "bottom",
) -> float:
    max_cw = max((c.width for c in crops if c.width > 1), default=1)
    max_ch = max((c.height for c in crops if c.height > 1), default=1)

    eff_scale = min(scale, MAX_W / float(max_cw), MAX_H / float(max_ch))

    os.makedirs(out_dir, exist_ok=True)
    for idx, c in enumerate(crops):
        canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
        if c.width > 1 or c.height > 1:
            nw = max(1, int(round(c.width * eff_scale)))
            nh = max(1, int(round(c.height * eff_scale)))
            r_im = c.resize((nw, nh), Image.LANCZOS)
            if anchor == "center":
                px = (CANVAS - nw) // 2
                py = (CANVAS - nh) // 2
            else:
                cx = estimate_body_cx(r_im, mode=cx_mode)
                px = CANVAS // 2 - cx
                px = max(4, min(CANVAS - 4 - nw, px))
                py = BOT_Y - nh
            canvas.alpha_composite(r_im, (px, py))
        canvas.save(os.path.join(out_dir, f"{prefix}_{idx:02d}.png"), "PNG")
    return eff_scale


def process_character(specs: list[tuple[str, str, bool]], out_root: str, label: str) -> None:
    print(f"=== Processing {label} ===")
    idle_scale = None
    for anim, pattern, has_vfx in specs:
        src_path = resolve_source(pattern)
        rgb = np.asarray(Image.open(src_path).convert("RGB"))
        inset = 10 if (label == "RONALD_DOMAIN" and anim == "sweep") else 0
        if inset > 0:
            raw_cells = slice_cells(rgb, inset=inset)
            rgba_cells = [remove_magenta_flood(c, is_vfx=has_vfx) for c in raw_cells]
        else:
            rgba = remove_magenta_flood(rgb, is_vfx=has_vfx)
            rgba_cells = slice_cells(rgba, inset=0)

        cells = [clean_cell(c, has_vfx=has_vfx) for c in rgba_cells]
        crops = [tight_crop(c) for c in cells]
        hs = [c.height for c in crops if c.height > 1]
        f0_h = crops[0].height

        if anim == "ko":
            scale = idle_scale if idle_scale is not None else (STAND_H / float(max(hs)))
        elif anim in ("jump", "jump_fwd", "jump_back", "air"):
            scale = STAND_H / float(max(hs))
        else:
            ref_h = float(f0_h) if f0_h >= 0.88 * float(max(hs)) else float(max(hs))
            scale = STAND_H / ref_h
            if anim == "idle":
                idle_scale = scale

        cx_mode = "center" if anim in ("jump", "jump_fwd", "jump_back", "ko") else ("air" if anim == "air" else "ground")
        out_dir = os.path.join(out_root, anim)
        eff_scale = pack_512(crops, scale, out_dir, anim, cx_mode=cx_mode, anchor="bottom")
        scaled_hs = [int(round(c.height * eff_scale)) for c in crops]
        print(f"  {label}/{anim:10s} scale={eff_scale:.3f} (req={scale:.3f}) h={scaled_hs}")


def build_portrait(idle0_path: str, out_path: str) -> None:
    im = Image.open(idle0_path).convert("RGBA")
    arr = np.asarray(im)
    ys, xs = np.where(arr[..., 3] > 20)
    x0, x1 = int(xs.min()), int(xs.max()) + 1
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    h = y1 - y0
    bust_y1 = y0 + int(round(h * 0.52))
    bust = im.crop((x0, y0, x1, bust_y1))
    b_arr = np.asarray(bust)
    bys, bxs = np.where(b_arr[..., 3] > 20)
    bust = bust.crop((int(bxs.min()), int(bys.min()), int(bxs.max()) + 1, int(bys.max()) + 1))

    target = 256
    pad = 16
    scale = min((target - 2 * pad) / float(bust.width), (target - pad) / float(bust.height))
    nw = max(1, int(round(bust.width * scale)))
    nh = max(1, int(round(bust.height * scale)))
    resized = bust.resize((nw, nh), Image.LANCZOS)
    canvas = Image.new("RGBA", (target, target), (0, 0, 0, 0))
    px = (target - nw) // 2
    py = target - nh
    canvas.alpha_composite(resized, (px, py))
    canvas.save(out_path, "PNG")
    print(f"  portrait -> {out_path} ({canvas.size})")


def process_vfx() -> None:
    print("=== Processing RONALD VFX ===")
    for name, pattern, anchor in RONALD_VFX:
        src_path = resolve_source(pattern)
        rgb = np.asarray(Image.open(src_path).convert("RGB"))
        rgba = remove_magenta_flood(rgb, is_vfx=True)
        raw_cells = slice_cells(rgba, inset=0)
        cells = [clean_cell(c, has_vfx=True) for c in raw_cells]
        crops = [tight_crop(c) for c in cells]
        max_w = max(c.width for c in crops)
        max_h = max(c.height for c in crops)
        if anchor == "bottom":
            scale = min(460.0 / float(max_h), MAX_W / float(max_w))
        else:
            scale = min(460.0 / float(max_w), 460.0 / float(max_h))
        eff_scale = pack_512(crops, scale, OUT_VFX, name, cx_mode="center", anchor=anchor)
        print(f"  vfx/{name:12s} anchor={anchor:6s} scale={eff_scale:.3f}")


def verify_outputs() -> None:
    print("\n=== Verification ===")
    missing = []
    empty = []
    bad_size = []
    total_files = 0

    def check_png(path: str, expected_size: tuple[int, int]) -> None:
        nonlocal total_files
        if not os.path.isfile(path) or os.path.getsize(path) == 0:
            missing.append(path)
            return
        total_files += 1
        im = Image.open(path)
        if im.size != expected_size or im.mode != "RGBA":
            bad_size.append((path, im.size, im.mode))
            return
        arr = np.asarray(im)
        if (arr[..., 3] > 20).sum() == 0:
            empty.append(path)

    for anim, _, _ in RONALD_BASE:
        for i in range(8):
            check_png(os.path.join(OUT_BASE, anim, f"{anim}_{i:02d}.png"), (512, 512))
    check_png(os.path.join(OUT_BASE, "portrait.png"), (256, 256))

    for anim, _, _ in RONALD_DOMAIN:
        for i in range(8):
            check_png(os.path.join(OUT_DOMAIN, anim, f"{anim}_{i:02d}.png"), (512, 512))

    for name, _, _ in RONALD_VFX:
        for i in range(8):
            check_png(os.path.join(OUT_VFX, f"{name}_{i:02d}.png"), (512, 512))

    print(f"Total verified PNGs: {total_files}")
    print(f"Missing/0-byte: {len(missing)} {missing[:5]}")
    print(f"Empty alpha:    {len(empty)} {empty[:5]}")
    print(f"Bad size/mode:  {len(bad_size)} {bad_size[:5]}")
    if missing or empty or bad_size:
        raise RuntimeError("Verification failed!")


def main() -> None:
    process_character(RONALD_BASE, OUT_BASE, "RONALD_BASE")
    build_portrait(
        os.path.join(OUT_BASE, "idle", "idle_00.png"),
        os.path.join(OUT_BASE, "portrait.png"),
    )
    process_character(RONALD_DOMAIN, OUT_DOMAIN, "RONALD_DOMAIN")
    process_vfx()
    verify_outputs()


if __name__ == "__main__":
    main()
