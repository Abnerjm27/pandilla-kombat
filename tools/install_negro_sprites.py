import os
from collections import deque
import numpy as np
from PIL import Image

BASE_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
ART_DIR = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534"
UP_DIR = os.path.join(ART_DIR, ".user_uploaded")

CELL = 512
BASELINE = 488
TARGET_STAND_H = 446.0

SHEETS = [
    ("idle", 3, 2, "stand", os.path.join(ART_DIR, "negro_idle_sheet_v2_1795020749923.jpg")),
    ("walk", 4, 2, "stand", os.path.join(ART_DIR, "negro_walk_sheet_v2_1795021065590.jpg")),
    ("jump", 4, 2, "air", os.path.join(ART_DIR, "negro_jump_spritesheet_1795020964910.jpg")),
    ("crouch", 4, 2, "low", os.path.join(ART_DIR, "negro_crouch_guard_sheet_v2_1795021077244.jpg")),
    ("block", 4, 2, "stand", os.path.join(ART_DIR, "negro_block_spritesheet_v2_1795021078048.jpg")),
    ("hitstun", 2, 2, "stand", os.path.join(ART_DIR, "negro_hitstun_sheet_v2_1795021077004.jpg")),
    ("ko", 4, 2, "ko", os.path.join(ART_DIR, "negro_ko_defeat_sheet_v2_1795021083651.jpg")),
    ("l1", 4, 2, "stand", os.path.join(ART_DIR, "negro_light_jab_sheet_v2_1795021074803.jpg")),
    ("l2", 4, 2, "stand", os.path.join(ART_DIR, "negro_l2_header_sheet_1795021041179.jpg")),
    ("l3", 4, 2, "stand", os.path.join(UP_DIR, "media_1795021820042_90612746.jpg")),
    ("heavy", 4, 2, "stand", os.path.join(UP_DIR, "media_1795021820035_2ce8f83e.jpg")),
    ("sweep", 4, 2, "chat_low", os.path.join(UP_DIR, "media_1795021820027_05051ee9.jpg")),
    ("air", 4, 2, "chat_air", os.path.join(UP_DIR, "media_1795021820049_f0aa35bf.jpg")),
    ("cast_code", 4, 2, "stand", os.path.join(UP_DIR, "media_1795021820006_32d29ea5.jpg")),
    ("espresso", 4, 2, "stand", os.path.join(UP_DIR, "media_1795021819977_767ce25b.jpg")),
    ("coldbrew", 4, 2, "stand", os.path.join(UP_DIR, "media_1795021820059_f4529552.jpg")),
]

VFX_ITEMS = [
    ("negro_ball_proj.png", os.path.join(UP_DIR, "media_1795021820002_7cb91814.jpg"), 256, False),
    ("negro_redcard_trap.png", os.path.join(UP_DIR, "media_1795021819961_3ada2704.jpg"), 256, False),
    ("negro_stress_vortex.png", os.path.join(UP_DIR, "media_1795021820027_9a9d5b0e.jpg"), 512, True),
]


def flood_chroma(im: Image.Image, clean_interior_green: bool = True) -> Image.Image:
    rgb = np.asarray(im.convert("RGB"))
    h, w, _ = rgb.shape
    r = rgb[:, :, 0].astype(np.int16)
    g = rgb[:, :, 1].astype(np.int16)
    b = rgb[:, :, 2].astype(np.int16)

    green_dom = g - np.maximum(r, b)
    is_green = (g > 120) & (green_dom > 28)

    visited = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if is_green[y, x] and not visited[y, x]:
                visited[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if is_green[y, x] and not visited[y, x]:
                visited[y, x] = True
                q.append((y, x))

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx] and is_green[ny, nx]:
                visited[ny, nx] = True
                q.append((ny, nx))

    bg = visited
    if clean_interior_green:
        interior_green = (g > 155) & (green_dom > 55) & (r < 140) & (b < 140)
        bg = bg | interior_green

    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[:, :, :3] = rgb
    rgba[:, :, 3] = np.where(bg, 0, 255)

    edge_halo = (~bg) & (green_dom > 14) & (g > 105)
    if np.any(edge_halo):
        rgba[edge_halo, 1] = np.minimum(rgba[edge_halo, 1], np.maximum(r[edge_halo], b[edge_halo])).astype(np.uint8)
        soft_halo = edge_halo & (green_dom > 40)
        rgba[soft_halo, 3] = 150

    return Image.fromarray(rgba, "RGBA")


def find_valley(profile: np.ndarray, nominal: int, search_rad: int) -> int:
    lo = max(1, nominal - search_rad)
    hi = min(len(profile) - 2, nominal + search_rad)
    sub = profile[lo : hi + 1]
    min_val = np.min(sub)
    candidates = np.where(sub == min_val)[0] + lo
    return int(candidates[np.argmin(np.abs(candidates - nominal))])


def slice_sheet_smart(path: str, cols: int, rows: int) -> list:
    im = Image.open(path).convert("RGBA")
    clean = flood_chroma(im)
    alpha = np.asarray(clean)[:, :, 3] > 25
    h, w = alpha.shape

    row_proj = alpha.sum(axis=1)
    y_splits = [0]
    for r in range(1, rows):
        y_splits.append(find_valley(row_proj, (r * h) // rows, int(h * 0.04)))
    y_splits.append(h)

    frames = []
    for r in range(rows):
        y0, y1 = y_splits[r], y_splits[r + 1]
        band_alpha = alpha[y0:y1, :]
        col_proj = band_alpha.sum(axis=0)
        x_splits = [0]
        for c in range(1, cols):
            x_splits.append(find_valley(col_proj, (c * w) // cols, int(w * 0.04)))
        x_splits.append(w)

        for c in range(cols):
            x0, x1 = x_splits[c], x_splits[c + 1]
            cell = clean.crop((x0, y0, x1, y1))
            bb = cell.getchannel("A").point(lambda v: 255 if v > 25 else 0).getbbox()
            if bb:
                frames.append(cell.crop(bb))
    return frames


def normalize_and_save(anim_name: str, frames: list, mode: str, walk_ref_h: float, chat_ref_h: float) -> tuple:
    out_dir = os.path.join(BASE_DIR, "assets", "characters", "negro", anim_name)
    os.makedirs(out_dir, exist_ok=True)
    if not frames:
        return walk_ref_h, chat_ref_h

    hs = np.array([f.height for f in frames], dtype=np.float32)
    ws = np.array([f.width for f in frames], dtype=np.float32)
    med_h = float(np.median(hs))
    max_h = float(np.max(hs))
    max_w = float(np.max(ws))

    if mode == "stand":
        scale = TARGET_STAND_H / max(1.0, med_h)
    elif mode in ("chat_low", "chat_air"):
        scale = TARGET_STAND_H / max(1.0, chat_ref_h)
    else:
        scale = TARGET_STAND_H / max(1.0, walk_ref_h)

    scale = min(scale, 474.0 / max(1.0, max_h), 498.0 / max(1.0, max_w))

    for idx, fr in enumerate(frames):
        nw = max(1, int(round(fr.width * scale)))
        nh = max(1, int(round(fr.height * scale)))
        resized = fr.resize((nw, nh), Image.LANCZOS)
        canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        px = (CELL - nw) // 2
        if mode in ("air", "chat_air"):
            py = max(12, min(BASELINE - nh, (CELL - nh) // 2 + 18))
        else:
            py = max(8, BASELINE - nh)
        canvas.alpha_composite(resized, (px, py))
        canvas.save(os.path.join(out_dir, f"{anim_name}_{idx:02d}.png"))

    print(f"[negro/{anim_name}] {len(frames)}f | scale={scale:.3f} | max=({int(round(max_w * scale))}x{int(round(max_h * scale))})")
    if anim_name == "walk":
        walk_ref_h = med_h
    if anim_name == "l3":
        chat_ref_h = med_h
    return walk_ref_h, chat_ref_h


def install_vfx() -> None:
    vfx_dir = os.path.join(BASE_DIR, "assets", "vfx", "stress")
    os.makedirs(vfx_dir, exist_ok=True)
    for out_name, src, size, clean_in in VFX_ITEMS:
        im = Image.open(src).convert("RGBA")
        clean = flood_chroma(im, clean_interior_green=clean_in)
        bb = clean.getchannel("A").point(lambda v: 255 if v > 25 else 0).getbbox()
        if bb:
            clean = clean.crop(bb)
        clean.thumbnail((size - 16, size - 16), Image.LANCZOS)
        canv = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        canv.alpha_composite(clean, ((size - clean.width) // 2, (size - clean.height) // 2))
        canv.save(os.path.join(vfx_dir, out_name))
        print(f"[vfx/{out_name}] {clean.size}")


def main() -> None:
    walk_ref_h = 345.0
    chat_ref_h = 248.0
    for anim_name, cols, rows, mode, src in SHEETS:
        frames = slice_sheet_smart(src, cols, rows)
        walk_ref_h, chat_ref_h = normalize_and_save(anim_name, frames, mode, walk_ref_h, chat_ref_h)
    install_vfx()


if __name__ == "__main__":
    main()
