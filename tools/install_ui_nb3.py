from __future__ import annotations

from collections import deque
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
UP_DIR = Path(
    r"C:\Users\abner\.gemini\antigravity\brain\52ea50af-1c18-46e7-aa9d-df36a19175b6\.user_uploaded"
)
OUT_DIR = ROOT / "assets" / "ui"
SCRATCH_VERIFY = Path(
    r"C:\Users\abner\.gemini\antigravity\brain\52ea50af-1c18-46e7-aa9d-df36a19175b6\scratch\installed_ui_verify.png"
)

BG_JPEGS = {
    "menu_bg.jpg": "media_1797036617798_d5be867c.jpg",
    "select_bg_futuristic.jpg": "media_1797036617787_1f3ab0b5.jpg",
    "arcade_tower_bg.jpg": "media_1797036617753_9eda773d.jpg",
    "tournament_bg.jpg": "media_1797036617034_7b5f3dbe.jpg",
}

NATIVE_RGBA_PNGS = {
    "title_logo.png": ("media_1797036618106_783cc285.png", None),
    "hud_hp_frame_p1.png": ("media_1797036617965_7737af5e.png", None),
    "hud_timer_plaque.png": ("media_1797036618012_1bcfe2fa.png", None),
    "tower_pedestal.png": ("media_1797036618056_0bff280e.png", (720, 240)),
}

BLACK_BG_TO_RGBA = {
    "vs_badge.png": ("media_1797036618089_be7be1f7.jpg", (512, 512), 20),
    "story_book_cover.png": ("media_1797036618053_4dac7153.jpg", (680, 880), 22),
    "icono_candado.png": ("media_1797036617974_0a688a07.jpg", (384, 384), 20),
    "chapter_node_active.png": ("media_1797036618083_08064744.jpg", (256, 256), 22),
    "chapter_node_done.png": ("media_1797036617853_f873f0e8.jpg", (256, 256), 22),
}


def remove_outer_black(im: Image.Image, thresh: int = 20) -> Image.Image:
    rgba = im.convert("RGBA")
    arr = np.array(rgba)
    h, w = arr.shape[:2]
    mx = arr[:, :, :3].max(axis=2)

    visited = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()

    for x in range(w):
        if mx[0, x] <= thresh:
            visited[0, x] = True
            q.append((0, x))
        if mx[h - 1, x] <= thresh and not visited[h - 1, x]:
            visited[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(h):
        if mx[y, 0] <= thresh and not visited[y, 0]:
            visited[y, 0] = True
            q.append((y, 0))
        if mx[y, w - 1] <= thresh and not visited[y, w - 1]:
            visited[y, w - 1] = True
            q.append((y, w - 1))

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx] and mx[ny, nx] <= thresh:
                visited[ny, nx] = True
                q.append((ny, nx))

    arr[visited, 3] = 0
    # Soft 1px edge feather where neighboring background
    edge = np.zeros((h, w), dtype=bool)
    edge[1:, :] |= visited[:-1, :]
    edge[:-1, :] |= visited[1:, :]
    edge[:, 1:] |= visited[:, :-1]
    edge[:, :-1] |= visited[:, 1:]
    edge &= ~visited
    dark_edge = edge & (mx < thresh + 24)
    arr[dark_edge, 3] = np.clip((mx[dark_edge].astype(np.int32) - thresh // 2) * 8, 0, 255).astype(np.uint8)

    out = Image.fromarray(arr, "RGBA")
    bbox = out.getbbox()
    if bbox:
        out = out.crop(bbox)
    return out


def fit_on_canvas(im: Image.Image, target_size: tuple[int, int], pad: int = 8) -> Image.Image:
    tw, th = target_size
    copy = im.copy()
    copy.thumbnail((tw - pad * 2, th - pad * 2), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
    canvas.alpha_composite(copy, ((tw - copy.width) // 2, (th - copy.height) // 2))
    return canvas


def make_p2_hp_frame(p1: Image.Image) -> Image.Image:
    flipped = p1.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    arr = np.array(flipped, dtype=np.float32)
    r, g, b, a = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2], arr[:, :, 3]
    # Shift cyan/blue glow pixels (b > r + 25) to crimson/red
    cyan_mask = (b > r + 25.0) & (a > 10.0)
    new_r = np.where(cyan_mask, np.minimum(255.0, b * 1.05), r)
    new_g = np.where(cyan_mask, g * 0.32, g)
    new_b = np.where(cyan_mask, r * 0.45 + 35.0, b)
    arr[:, :, 0] = np.clip(new_r, 0, 255)
    arr[:, :, 1] = np.clip(new_g, 0, 255)
    arr[:, :, 2] = np.clip(new_b, 0, 255)
    return Image.fromarray(arr.astype(np.uint8), "RGBA")


def main() -> None:
    thumbs: list[tuple[str, Image.Image]] = []

    for out_name, src_name in BG_JPEGS.items():
        im = Image.open(UP_DIR / src_name).convert("RGB")
        im.save(OUT_DIR / out_name, quality=92, optimize=True)
        print(f"Installed BG {out_name}: {im.size}")

    for out_name, (src_name, target) in NATIVE_RGBA_PNGS.items():
        im = Image.open(UP_DIR / src_name).convert("RGBA")
        bbox = im.getbbox()
        if bbox:
            im = im.crop(bbox)
        if target is not None:
            im = fit_on_canvas(im, target, pad=6)
        im.save(OUT_DIR / out_name)
        thumbs.append((out_name, im))
        print(f"Installed PNG {out_name}: {im.size}")

    p1 = Image.open(OUT_DIR / "hud_hp_frame_p1.png").convert("RGBA")
    p2 = make_p2_hp_frame(p1)
    p2.save(OUT_DIR / "hud_hp_frame_p2.png")
    thumbs.append(("hud_hp_frame_p2.png", p2))
    print(f"Installed PNG hud_hp_frame_p2.png: {p2.size}")

    for out_name, (src_name, target, thresh) in BLACK_BG_TO_RGBA.items():
        im = Image.open(UP_DIR / src_name)
        cleaned = remove_outer_black(im, thresh=thresh)
        final = fit_on_canvas(cleaned, target, pad=6)
        final.save(OUT_DIR / out_name)
        thumbs.append((out_name, final))
        print(f"Installed RGBA {out_name}: {final.size}")

    # Verification grid for alpha-extracted/installed UI pieces
    cols = 3
    rows = (len(thumbs) + cols - 1) // cols
    cw, ch = 420, 260
    sheet = Image.new("RGBA", (cols * cw, rows * ch), (34, 38, 52, 255))
    for i, (name, im) in enumerate(thumbs):
        r, c = divmod(i, cols)
        t = im.copy()
        t.thumbnail((cw - 20, ch - 20), Image.Resampling.LANCZOS)
        sheet.alpha_composite(t, (c * cw + (cw - t.width) // 2, r * ch + (ch - t.height) // 2))
    SCRATCH_VERIFY.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(SCRATCH_VERIFY)
    print(f"Verify sheet: {SCRATCH_VERIFY}")


if __name__ == "__main__":
    main()
