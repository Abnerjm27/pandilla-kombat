from __future__ import annotations

from collections import deque
from pathlib import Path
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import install_ui_nb3 as nb3

ROOT = Path(__file__).resolve().parent.parent
UP_DIR = Path(
    r"C:\Users\abner\.gemini\antigravity\brain\52ea50af-1c18-46e7-aa9d-df36a19175b6\.user_uploaded"
)
OUT_DIR = ROOT / "assets" / "ui"
VERIFY_PATH = Path(
    r"C:\Users\abner\.gemini\antigravity\brain\52ea50af-1c18-46e7-aa9d-df36a19175b6\scratch\installed_ui_polish_verify.png"
)


def remove_outer_white(im: Image.Image, thresh: int = 240) -> Image.Image:
    rgba = im.convert("RGBA")
    arr = np.array(rgba)
    h, w = arr.shape[:2]
    mn = arr[:, :, :3].min(axis=2)

    visited = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()

    for x in range(w):
        if mn[0, x] >= thresh:
            visited[0, x] = True
            q.append((0, x))
        if mn[h - 1, x] >= thresh and not visited[h - 1, x]:
            visited[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(h):
        if mn[y, 0] >= thresh and not visited[y, 0]:
            visited[y, 0] = True
            q.append((y, 0))
        if mn[y, w - 1] >= thresh and not visited[y, w - 1]:
            visited[y, w - 1] = True
            q.append((y, w - 1))

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx] and mn[ny, nx] >= thresh:
                visited[ny, nx] = True
                q.append((ny, nx))

    arr[visited, 3] = 0
    edge = np.zeros((h, w), dtype=bool)
    edge[1:, :] |= visited[:-1, :]
    edge[:-1, :] |= visited[1:, :]
    edge[:, 1:] |= visited[:, :-1]
    edge[:, :-1] |= visited[:, 1:]
    edge &= ~visited
    bright_edge = edge & (mn > thresh - 30)
    arr[bright_edge, 3] = np.clip((255 - mn[bright_edge].astype(np.int32)) * 6, 0, 255).astype(np.uint8)

    out = Image.fromarray(arr, "RGBA")
    bbox = out.getbbox()
    if bbox:
        out = out.crop(bbox)
    return out


def tint_cyan_to_crimson(im: Image.Image) -> Image.Image:
    arr = np.array(im.convert("RGBA"), dtype=np.float32)
    r, g, b, a = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2], arr[:, :, 3]
    cyan_mask = (b > r + 22.0) & (g > r + 10.0) & (a > 10.0)
    new_r = np.where(cyan_mask, np.clip(b * 1.05 + 20.0, 0, 255), r)
    new_g = np.where(cyan_mask, np.clip(r * 0.65 + g * 0.12, 0, 255), g)
    new_b = np.where(cyan_mask, np.clip(r * 0.70 + 18.0, 0, 255), b)
    arr[:, :, 0] = new_r
    arr[:, :, 1] = new_g
    arr[:, :, 2] = new_b
    return Image.fromarray(arr.astype(np.uint8), "RGBA")


def main() -> None:
    # 1. HUD Portraits (P1 cyan, P2 crimson)
    port_raw = Image.open(UP_DIR / "media_1797037563445_97a26261.png")
    port_p1 = nb3.fit_on_canvas(remove_outer_white(port_raw, 238), (160, 160), pad=2)
    port_p2 = tint_cyan_to_crimson(port_p1)
    port_p1.save(OUT_DIR / "hud_portrait_p1.png", optimize=True)
    port_p2.save(OUT_DIR / "hud_portrait_p2.png", optimize=True)

    # 2. HUD Gems (128x128 for crisp scaling)
    gem_off = nb3.fit_on_canvas(
        remove_outer_white(Image.open(UP_DIR / "media_1797037563426_e7214e40.png"), 238),
        (128, 128),
        pad=4,
    )
    gem_on = nb3.fit_on_canvas(
        remove_outer_white(Image.open(UP_DIR / "media_1797037563508_3aea034b.png"), 238),
        (128, 128),
        pad=4,
    )
    gem_off.save(OUT_DIR / "hud_gem_off.png", optimize=True)
    gem_on.save(OUT_DIR / "hud_gem_on.png", optimize=True)

    # 3. Arrows (4 variants from 1 left arrow)
    arr_left_p1 = nb3.fit_on_canvas(
        nb3.remove_outer_black(Image.open(UP_DIR / "media_1797037563577_b28e1cab.jpg"), 24),
        (160, 112),
        pad=4,
    )
    arr_right_p1 = arr_left_p1.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    arr_left_p2 = tint_cyan_to_crimson(arr_left_p1)
    arr_right_p2 = arr_left_p2.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    arr_left_p1.save(OUT_DIR / "btn_arrow_p1_left.png", optimize=True)
    arr_right_p1.save(OUT_DIR / "btn_arrow_p1_right.png", optimize=True)
    arr_left_p2.save(OUT_DIR / "btn_arrow_p2_left.png", optimize=True)
    arr_right_p2.save(OUT_DIR / "btn_arrow_p2_right.png", optimize=True)

    # 4. Slider knob (keep 38x38 so HSlider grabber proportions stay exact)
    knob = nb3.fit_on_canvas(
        remove_outer_white(Image.open(UP_DIR / "media_1797037563626_bec9ba08.png"), 238),
        (38, 38),
        pad=1,
    )
    knob.save(OUT_DIR / "slider_knob.png", optimize=True)

    # 5. Labels (704x284 approx aspect)
    lbl_mus = remove_outer_white(Image.open(UP_DIR / "media_1797037563437_e2ed12c2.png"), 238)
    lbl_mus.thumbnail((760, 260), Image.Resampling.LANCZOS)
    lbl_mus.save(OUT_DIR / "label_musica.png", optimize=True)

    lbl_sfx = remove_outer_white(Image.open(UP_DIR / "media_1797037563411_62ac1add.png"), 238)
    lbl_sfx.thumbnail((760, 260), Image.Resampling.LANCZOS)
    lbl_sfx.save(OUT_DIR / "label_efectos.png", optimize=True)

    # 6. Warning banner
    warn = remove_outer_white(Image.open(UP_DIR / "media_1797037563570_19afab62.png"), 238)
    warn.thumbnail((960, 480), Image.Resampling.LANCZOS)
    warn.save(OUT_DIR / "advertencia_reset.png", optimize=True)

    # 7. Story cloud
    cloud = nb3.remove_outer_black(Image.open(UP_DIR / "media_1797037563537_e707eb88.jpg"), 20)
    cloud.thumbnail((512, 384), Image.Resampling.LANCZOS)
    cloud.save(OUT_DIR / "story_cloud.png", optimize=True)

    # Verification sheet
    names = [
        "hud_portrait_p1.png",
        "hud_portrait_p2.png",
        "hud_gem_on.png",
        "hud_gem_off.png",
        "btn_arrow_p1_left.png",
        "btn_arrow_p1_right.png",
        "btn_arrow_p2_left.png",
        "btn_arrow_p2_right.png",
        "slider_knob.png",
        "label_musica.png",
        "label_efectos.png",
        "advertencia_reset.png",
        "story_cloud.png",
    ]
    sheet = Image.new("RGBA", (1200, 720), (20, 24, 34, 255))
    x, y, row_h = 20, 20, 0
    for n in names:
        im = Image.open(OUT_DIR / n).convert("RGBA")
        thumb = im.copy()
        thumb.thumbnail((260, 150), Image.Resampling.LANCZOS)
        if x + thumb.width + 20 > 1200:
            x = 20
            y += row_h + 20
            row_h = 0
        sheet.alpha_composite(thumb, (x, y))
        x += thumb.width + 20
        row_h = max(row_h, thumb.height)
        print(f"OK {n}: {im.size}")
    VERIFY_PATH.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(VERIFY_PATH)


if __name__ == "__main__":
    main()
