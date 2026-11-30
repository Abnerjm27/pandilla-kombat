import os
from collections import deque
import numpy as np
from PIL import Image, ImageFilter

BASE_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
UPLOAD_DIR = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded"

CELL = 512
BASELINE = 488
TARGET_STAND_H = 444.0

IDLE_LOCAL_SRC = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\miguel_idle_spritesheet_1794973824310.jpg"

SHEETS = [
    ("miguel", "idle", 3, 2, False, "stand", IDLE_LOCAL_SRC),
    ("miguel", "walk", 4, 2, False, "stand", os.path.join(UPLOAD_DIR, "media_1794975620652_0698f1ad.jpg")),
    ("miguel", "jump", 4, 2, False, "air", os.path.join(UPLOAD_DIR, "media_1794975620646_d7096f89.jpg")),
    ("miguel", "crouch", 4, 2, False, "low", os.path.join(UPLOAD_DIR, "media_1794975620640_3de7b66c.jpg")),
    ("miguel", "block", 4, 2, False, "stand", os.path.join(UPLOAD_DIR, "media_1794975620631_de21ba8c.jpg")),
    ("miguel", "hitstun", 2, 2, False, "stand", os.path.join(UPLOAD_DIR, "media_1794975620626_e5bcb4e5.jpg")),
    ("miguel", "ko", 4, 2, False, "ko", os.path.join(UPLOAD_DIR, "media_1794975620616_d025153b.jpg")),
    ("miguel", "l1", 4, 2, False, "stand", os.path.join(UPLOAD_DIR, "media_1794975620611_3b333954.jpg")),
    ("miguel", "l2", 4, 2, False, "stand", os.path.join(UPLOAD_DIR, "media_1794975619616_be82609e.jpg")),
    ("miguel", "l3", 4, 2, False, "stand", os.path.join(UPLOAD_DIR, "media_1794975619609_3c3ac0f2.jpg")),
    ("miguel", "heavy", 4, 2, False, "stand", os.path.join(UPLOAD_DIR, "media_1794975619602_6bcaee66.jpg")),
    ("miguel", "sweep", 4, 2, False, "low", os.path.join(UPLOAD_DIR, "media_1794975619596_7a580b51.jpg")),
    ("miguel", "air", 4, 2, False, "air", os.path.join(UPLOAD_DIR, "media_1794975619588_35f8d0e7.jpg")),
    ("miguel", "cast_code", 4, 2, False, "stand", os.path.join(UPLOAD_DIR, "media_1794975619583_560d488f.jpg")),
    ("miguel", "espresso", 4, 2, False, "stand", os.path.join(UPLOAD_DIR, "media_1794975619576_c566a2ce.jpg")),
    ("miguel", "coldbrew", 4, 2, False, "stand", os.path.join(UPLOAD_DIR, "media_1794975619565_18cbbc3e.jpg")),
]


def flood_chroma(im: Image.Image) -> Image.Image:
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

    interior_green = (g > 165) & (green_dom > 70) & (r < 130) & (b < 130)
    bg = visited | interior_green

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


def slice_sheet_smart(path: str, cols: int, rows: int, square_crop: bool) -> list:
    im = Image.open(path).convert("RGBA")
    if square_crop:
        w, h = im.size
        s = min(w, h)
        left = (w - s) // 2
        top = (h - s) // 2
        im = im.crop((left, top, left + s, top + s))

    clean = flood_chroma(im)
    alpha = np.asarray(clean)[:, :, 3] > 25
    h, w = alpha.shape

    row_proj = alpha.sum(axis=1)
    y_splits = [0]
    for r in range(1, rows):
        y_splits.append(find_valley(row_proj, (r * h) // rows, int(h * 0.03)))
    y_splits.append(h)

    frames = []
    for r in range(rows):
        y0, y1 = y_splits[r], y_splits[r + 1]
        band_alpha = alpha[y0:y1, :]
        col_proj = band_alpha.sum(axis=0)
        x_splits = [0]
        for c in range(1, cols):
            x_splits.append(find_valley(col_proj, (c * w) // cols, int(w * 0.025)))
        x_splits.append(w)

        for c in range(cols):
            x0, x1 = x_splits[c], x_splits[c + 1]
            cell = clean.crop((x0, y0, x1, y1))
            bb = cell.getchannel("A").point(lambda v: 255 if v > 25 else 0).getbbox()
            if bb:
                cropped = cell.crop(bb)
                frames.append(cropped)
    return frames


def normalize_and_save(char_name: str, anim_name: str, frames: list, mode: str, ref_h: float) -> float:
    out_dir = os.path.join(BASE_DIR, "assets", "characters", char_name, anim_name)
    os.makedirs(out_dir, exist_ok=True)
    if not frames:
        return ref_h

    hs = np.array([f.height for f in frames], dtype=np.float32)
    ws = np.array([f.width for f in frames], dtype=np.float32)
    med_h = float(np.median(hs))
    max_h = float(np.max(hs))
    max_w = float(np.max(ws))

    if mode == "stand":
        scale = TARGET_STAND_H / max(1.0, med_h)
    else:
        # Todas las hojas 1024x571 (jump/crouch/sweep/air/ko) comparten escala uniforme con walk (~1.74)
        scale = TARGET_STAND_H / max(1.0, ref_h)

    scale = min(scale, 472.0 / max(1.0, max_h))
    if anim_name != "cast_code":
        scale = min(scale, 496.0 / max(1.0, max_w))

    for idx, fr in enumerate(frames):
        nw = max(1, int(round(fr.width * scale)))
        nh = max(1, int(round(fr.height * scale)))
        resized = fr.resize((nw, nh), Image.LANCZOS)
        canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        if nw > CELL - 16:
            px = 8
        else:
            px = (CELL - nw) // 2
        if mode == "air":
            py = max(12, min(BASELINE - nh, (CELL - nh) // 2 + 18))
        else:
            py = max(8, BASELINE - nh)
        canvas.alpha_composite(resized, (px, py))
        out_path = os.path.join(out_dir, f"{anim_name}_{idx:02d}.png")
        canvas.save(out_path)

    print(f"[{char_name}/{anim_name}] {len(frames)} frames | scale={scale:.3f} | max=({int(round(max_w * scale))}x{int(round(max_h * scale))})")
    if char_name == "miguel" and anim_name == "walk":
        return med_h
    return ref_h


def main() -> None:
    ref_h = 255.0
    for char_name, anim_name, cols, rows, square_crop, mode, src in SHEETS:
        frames = slice_sheet_smart(src, cols, rows, square_crop)
        ref_h = normalize_and_save(char_name, anim_name, frames, mode, ref_h)


if __name__ == "__main__":
    main()
