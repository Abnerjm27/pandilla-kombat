"""Clean HD installer for Miguel Base (assets/characters/miguel/) from 1376x768 #FF00FF sheets.

Features:
- Full clean wipe option (--wipe) removing every old PNG/.import trace before installing.
- Strict duplicate exclusion (e.g. skips '* (1).jpg' hitstun copy).
- Grid line erasure (+-5px at W/4, 2W/4, 3W/4, H/2 + 4px outer borders) for l3 & espresso.
- Flood-fill #FF00FF removal + 2px edge despill + smart ink-valley slicing + debris cleanup.
- Anatomical uniform scaling (~445 px standing height, BASELINE=488, H=512, dynamic even W >= 512).
- Exports single-frame HD reference to referencias_personajes/miguel_base_referencia.png.
- Supports --ko <path> to install Nano Banana KO sheet at exact matching scale.
"""

from __future__ import annotations

import argparse
import glob
import math
import os
import shutil
import sys
from collections import deque

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

PROJ = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\miguel_base_nuevo"
OUT_MIGUEL = os.path.join(PROJ, "assets", "characters", "miguel")
REF_OUT = os.path.join(PROJ, "referencias_personajes", "miguel_base_referencia.png")
AUDIT_DIR = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\scratch"

CELL_H = 512
BASELINE = 488
TARGET_STAND_H = 445.0

SHEETS: list[tuple[str, str, bool]] = [
    ("idle", "Man_in_fighting_stance_8adb3925.jpg", False),
    ("walk", "Man_walking_forward_animation_sp*1bad3a33.jpg", False),
    ("crouch", "Character_sprite_sheet_animation_7f13e92d.jpg", False),
    ("jump", "Character_jump_animation_sprite_*fff1796e.jpg", False),
    ("jump_fwd", "Character_jumping_animation_spri*85059f03.jpg", False),
    ("jump_back", "Character_animation_sprite_sheet*84032986.jpg", False),
    ("l1", "Character_punching_sprite_sheet_*a0425010.jpg", False),
    ("l2", "Man_throwing_right_cross_punch_9f463757.jpg", False),
    ("l3", "Man_performing_soccer_volley_kick_28968a27.jpg", True),
    ("heavy", "Man_performing_uppercut_animation_87ecb3a9.jpg", False),
    ("sweep", "Man_performing_soccer_slide-tackle_709eba94.jpg", False),
    ("air", "Man_performing_flying_drop_kick_8f272815.jpg", False),
    ("block", "Character_blocking_defensive_ani*0ad251a1.jpg", False),
    ("hitstun", "Character_hitstun_animation_spri*d21706fc.jpg", False),
    ("cast_code", "Character_launching_rhetorical_s*023e05a2.jpg", False),
    ("cast_sudo", "Man_performing_attack_animation_*4f7910c2.jpg", False),
    ("espresso", "Man_pushing_up_eyeglasses_sprite*eb7f6c0c.jpg", True),
    ("coldbrew", "Character_snapping_fingers_anima*58b41fef.jpg", False),
    ("throw", "Character_sprite_sheet_throwing_*3a056c26.jpg", False),
]

UPRIGHT_ANIMS = {
    "idle", "walk", "l1", "l2", "l3", "heavy", "block",
    "hitstun", "cast_code", "cast_sudo", "espresso", "coldbrew", "throw",
}


def resolve_src(pattern: str) -> str:
    if os.path.isabs(pattern) and os.path.exists(pattern):
        return pattern
    matches = sorted(
        m for m in glob.glob(os.path.join(SRC_DIR, pattern))
        if "(1)" not in os.path.basename(m)
    )
    if not matches:
        raise FileNotFoundError(f"Missing {pattern} in {SRC_DIR}")
    return matches[0]


def remove_magenta_miguel(rgb: np.ndarray, strip_grid: bool = False) -> np.ndarray:
    """Flood-fill #FF00FF background + optional grid lines + 2px edge despill."""
    h, w, _ = rgb.shape
    work = rgb.copy()
    if strip_grid:
        for gx in (w // 4, w // 2, (3 * w) // 4):
            work[:, max(0, gx - 5) : min(w, gx + 6)] = [255, 0, 255]
        gy = h // 2
        work[max(0, gy - 5) : min(h, gy + 6), :] = [255, 0, 255]
        work[:4, :] = [255, 0, 255]
        work[-4:, :] = [255, 0, 255]
        work[:, :4] = [255, 0, 255]
        work[:, -4:] = [255, 0, 255]

    r = work[..., 0].astype(np.float32)
    g = work[..., 1].astype(np.float32)
    b = work[..., 2].astype(np.float32)
    mag_excess = np.minimum(r, b) - g

    is_bg_cand = (r > 130.0) & (b > 130.0) & (g < 120.0) & (np.abs(r - b) < 85.0) & (mag_excess > 45.0)
    bg = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()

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

    enclosed_mag = (r > 175.0) & (b > 175.0) & (g < 75.0) & (np.abs(r - b) < 50.0) & (mag_excess > 78.0)
    bg |= enclosed_mag

    ring1 = ndimage.binary_dilation(bg, iterations=1) & (~bg)
    ring2 = ndimage.binary_dilation(bg, iterations=2) & (~bg) & (~ring1)
    alpha = np.where(bg, 0.0, 255.0)

    k1 = ring1 & (mag_excess > 12.0) & (np.abs(r - b) < 85.0)
    alpha = np.where(k1, np.clip(255.0 * (1.0 - (mag_excess - 12.0) / 52.0), 0.0, 220.0), alpha)
    k2 = ring2 & (mag_excess > 18.0) & (np.abs(r - b) < 80.0)
    alpha = np.where(k2, np.clip(255.0 * (1.0 - (mag_excess - 18.0) / 68.0), 85.0, 255.0), alpha)

    despill = (ring1 | ring2) & (mag_excess > 8.0) & (np.abs(r - b) < 90.0)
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

    lbl_pre, n_pre = ndimage.label(alpha)
    if n_pre > 0:
        slices_pre = ndimage.find_objects(lbl_pre)
        for sl in slices_pre:
            if sl is None:
                continue
            x0_c, x1_c = sl[1].start, sl[1].stop
            for k in range(1, n_cols):
                sx = splits[k]
                if x0_c < sx - int(cw * 0.22) and x1_c > sx + int(cw * 0.22):
                    lo_n = max(x0_c + int(cw * 0.18), int((k - 1) * cw + cw * 0.55))
                    hi_n = min(x1_c - int(cw * 0.10), int(k * cw + cw * 0.45))
                    if hi_n > lo_n + 4:
                        col_ink_n = alpha[:, lo_n:hi_n].sum(axis=0)
                        min_ink = int(col_ink_n.min())
                        best_xs = np.where(col_ink_n == min_ink)[0] + lo_n
                        cut_x = int(best_xs[-1])
                    else:
                        cut_x = sx
                    alpha[:, max(0, cut_x - 1) : min(w, cut_x + 2)] = False
                    splits[k] = cut_x

    lbl, n_comp = ndimage.label(alpha)
    if n_comp == 0:
        return [Image.new("RGBA", (int(cw), h), (0, 0, 0, 0)) for _ in range(n_cols)]

    sizes = ndimage.sum(alpha, lbl, range(1, n_comp + 1))
    slices = ndimage.find_objects(lbl)
    cell_centers = [(splits[k] + splits[k + 1]) * 0.5 for k in range(n_cols)]
    main_cx = list(cell_centers)
    main_cid = [-1] * n_cols
    main_bbox = [(0, 0, 0, 0)] * n_cols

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
        comp_info.append((cid, area, ys, xs, cx, int(xs.start), int(xs.stop), int(ys.start), int(ys.stop)))

    for k in range(n_cols):
        best_a = -1.0
        for cid, area, ys, xs, cx, x0c, x1c, y0c, y1c in comp_info:
            if splits[k] <= cx < splits[k + 1] and area > best_a:
                best_a = area
                main_cx[k] = cx
                main_cid[k] = cid
                main_bbox[k] = (x0c, y0c, x1c, y1c)

    frame_masks = [np.zeros((h, w), dtype=bool) for _ in range(n_cols)]
    for cid, area, ys, xs, cx, x0c, x1c, y0c, y1c in comp_info:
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

        if cid != main_cid[k_owner]:
            mx0, my0, mx1, my1 = main_bbox[k_owner]
            if area < 2200 and x1c < mx0 - 30:
                continue
            if area < 350 and x0c > mx1 + 95 and y0c > my0 + 20:
                continue

        sub = lbl[ys, xs] == cid
        frame_masks[k_owner][ys, xs] |= sub

    frames: list[Image.Image] = []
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
    rgba = remove_magenta_miguel(np.asarray(src), strip_grid=strip_grid)
    h, _, _ = rgba.shape
    alpha = rgba[..., 3] > 20
    nom_y = h // 2
    win_y = int(h * 0.10)
    row_ink = alpha[nom_y - win_y : nom_y + win_y, :].sum(axis=1)
    min_y = int(row_ink.min())
    best_ys = np.where(row_ink == min_y)[0] + (nom_y - win_y)
    split_y = int(best_ys[np.argmin(np.abs(best_ys - nom_y))])

    return extract_row_smart(rgba[:split_y, :], 4) + extract_row_smart(rgba[split_y:, :], 4)


def core_body_bbox(f_img: Image.Image) -> tuple[int, int, int, int] | None:
    arr = np.asarray(f_img)
    r = arr[..., 0].astype(np.int16)
    g = arr[..., 1].astype(np.int16)
    b = arr[..., 2].astype(np.int16)
    op = arr[..., 3] > 35
    lum = (r + g + b) / 3.0
    sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
    # Exclude bright golden/white/cyan glowing energy aura/rings; keep blue jersey, jeans, skin, hair, shoes
    is_fx = ((lum > 185) & (sat > 55)) | ((r > 235) & (g > 220) & (b < 140)) | ((r > 240) & (g > 240) & (b > 240))
    body = op & (~is_fx)
    lbl, n = ndimage.label(ndimage.binary_dilation(body, iterations=2))
    if n > 0:
        sizes = ndimage.sum(body, lbl, range(1, n + 1))
        max_s = max(sizes)
        keep = np.zeros_like(body)
        for cid, s in enumerate(sizes, 1):
            if s >= max(80.0, max_s * 0.12):
                keep |= (lbl == cid) & body
        body = keep
    ys, xs = np.where(body)
    if len(xs) < 150:
        ys, xs = np.where(op)
    if len(xs) == 0:
        return None
    return (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)


def strip_detached_back_wrap(f_img: Image.Image) -> Image.Image:
    cb = core_body_bbox(f_img)
    if cb is None:
        return f_img
    arr = np.array(f_img).copy()
    a = arr[..., 3] > 20
    lbl, n = ndimage.label(a)
    if n <= 1:
        return f_img
    bx0, _, bx1, _ = cb
    sizes = ndimage.sum(a, lbl, range(1, n + 1))
    main_cid = int(np.argmax(sizes)) + 1
    for cid in range(1, n + 1):
        if cid == main_cid:
            continue
        area = float(sizes[cid - 1])
        _, xs = np.where(lbl == cid)
        x0, x1 = int(xs.min()), int(xs.max())
        if x1 < bx0 - 20 and area < 9000:
            arr[lbl == cid] = 0
        elif area < 400 and x0 > bx1 + 80:
            arr[lbl == cid] = 0
    return Image.fromarray(arr, "RGBA")


def fit_miguel_frames(
    frames: list[Image.Image],
    anim: str,
    idle_ref_h: float,
) -> list[Image.Image]:
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    cores = [core_body_bbox(f) for f in frames]
    raw_hs = [b[3] - b[1] if b else 0 for b in boxes]
    core_hs = [c[3] - c[1] if c else h for c, h in zip(cores, raw_hs)]
    valid_core = [h for h in core_hs if h > 0]
    if not valid_core:
        return [Image.new("RGBA", (512, CELL_H), (0, 0, 0, 0)) for _ in frames]

    if anim == "idle":
        raw_ref = float(max(core_hs[0], core_hs[-1])) if core_hs[0] > 0 else float(max(valid_core))
    elif anim in UPRIGHT_ANIMS:
        cands = [core_hs[i] for i in (0, 7) if i < len(core_hs) and core_hs[i] > 0]
        cand = float(max(cands)) if cands else float(max(valid_core))
        raw_ref = max(idle_ref_h * 0.92, min(idle_ref_h * 1.08, cand))
    else:
        cands = [core_hs[i] for i in (0, 7) if i < len(core_hs) and core_hs[i] > 0]
        mx_cand = float(max(cands)) if cands else 0.0
        if idle_ref_h * 0.90 <= mx_cand <= idle_ref_h * 1.12:
            raw_ref = mx_cand
        else:
            raw_ref = idle_ref_h

    scale = TARGET_STAND_H / max(1.0, raw_ref)

    for bb, cb in zip(boxes, cores):
        if not bb:
            continue
        bot_rel = float((cb[3] - bb[1]) if cb else (bb[3] - bb[1]))
        if bot_rel > 1.0:
            scale = min(scale, float(BASELINE - 6) / bot_rel)

    req_half_w = 256.0
    placements: list[tuple[Image.Image, float, float] | None] = []
    for f_img, bb, cb in zip(frames, boxes, cores):
        if not bb:
            placements.append(None)
            continue
        crop = f_img.crop(bb)
        nw = max(1, int(round(crop.width * scale)))
        nh = max(1, int(round(crop.height * scale)))
        resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
        if cb is not None:
            core_cx = ((cb[0] + cb[2]) * 0.5 - bb[0]) * scale
            core_bot = (cb[3] - bb[1]) * scale
        else:
            core_cx = nw * 0.5
            core_bot = float(nh)
        req_half_w = max(req_half_w, core_cx + 6.0, (nw - core_cx) + 6.0)
        placements.append((resized, core_cx, core_bot))

    W = max(512, int(math.ceil((req_half_w * 2.0) / 16.0)) * 16)
    if W % 2 != 0:
        W += 1

    out_frames: list[Image.Image] = []
    for item in placements:
        canvas = Image.new("RGBA", (W, CELL_H), (0, 0, 0, 0))
        if item is not None:
            resized, core_cx, core_bot = item
            x = int(round(W * 0.5 - core_cx))
            y = int(round(BASELINE - core_bot))
            if y + resized.height > CELL_H:
                y = max(0, CELL_H - resized.height)
            if y < 0:
                y = 0
            canvas.paste(resized, (x, y), resized)
        out_frames.append(canvas)
    return out_frames


def get_idle_raw_ref_h() -> float:
    idle_frames = extract_sheet_8(resolve_src("Man_in_fighting_stance_8adb3925.jpg"), strip_grid=False)
    cores = [core_body_bbox(f) for f in idle_frames]
    hs = [c[3] - c[1] for c in cores if c]
    if not hs:
        return 300.0
    return float(max(hs[0], hs[-1]))


def install_one_anim(anim: str, src_path: str, strip_grid: bool, idle_ref_h: float) -> tuple[tuple[int, int], list[int]]:
    frames = [strip_detached_back_wrap(f) for f in extract_sheet_8(src_path, strip_grid=strip_grid)]
    canvases = fit_miguel_frames(frames, anim, idle_ref_h)

    out_dir = os.path.join(OUT_MIGUEL, anim)
    os.makedirs(out_dir, exist_ok=True)
    for fn in os.listdir(out_dir):
        if fn.endswith(".png") or fn.endswith(".import"):
            os.remove(os.path.join(out_dir, fn))

    hs: list[int] = []
    for i, c in enumerate(canvases):
        c.save(os.path.join(out_dir, f"{anim}_{i:02d}.png"))
        bb = c.getchannel("A").getbbox()
        hs.append(bb[3] - bb[1] if bb else 0)
    return canvases[0].size, hs


def wipe_old_miguel() -> None:
    if os.path.exists(OUT_MIGUEL):
        shutil.rmtree(OUT_MIGUEL)
    os.makedirs(OUT_MIGUEL, exist_ok=True)
    print(f"Wiped clean: {OUT_MIGUEL}")


def build_audit_sheet() -> None:
    os.makedirs(AUDIT_DIR, exist_ok=True)
    anims = sorted(d for d in os.listdir(OUT_MIGUEL) if os.path.isdir(os.path.join(OUT_MIGUEL, d)))
    row_h = 115
    rows_img: list[Image.Image] = []
    for anim in anims:
        pngs = sorted(glob.glob(os.path.join(OUT_MIGUEL, anim, "*.png")))
        if not pngs:
            continue
        w0, h0 = Image.open(pngs[0]).size
        col_w = int(round(w0 * (row_h / float(h0))))
        r_img = Image.new("RGBA", (8 * col_w, row_h), (28, 32, 42, 255))
        draw = ImageDraw.Draw(r_img)
        base_y = int(round(BASELINE * (row_h / 512.0)))
        for i, p in enumerate(pngs[:8]):
            im = Image.open(p).convert("RGBA").resize((col_w, row_h), Image.Resampling.LANCZOS)
            r_img.alpha_composite(im, (i * col_w, 0))
            draw.line([(i * col_w, base_y), ((i + 1) * col_w, base_y)], fill=(0, 255, 110, 255), width=1)
            draw.text((i * col_w + 2, 2), f"{anim}_{i}", fill=(255, 255, 0, 255))
        rows_img.append(r_img)
    max_w = max(r.width for r in rows_img)
    sheet = Image.new("RGBA", (max_w, len(rows_img) * row_h), (20, 24, 32, 255))
    for i, r_im in enumerate(rows_img):
        sheet.alpha_composite(r_im, (0, i * row_h))
    out_p = os.path.join(AUDIT_DIR, "miguel_hd_audit.png")
    sheet.save(out_p)
    print("Saved Miguel HD audit sheet:", out_p)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--wipe", action="store_true", help="Wipe old Miguel files and install all 19 HD sheets + ref.")
    parser.add_argument("--ko", type=str, help="Path to generated Miguel KO sheet (installs into miguel/ko).")
    args = parser.parse_args()

    idle_ref_h = get_idle_raw_ref_h()
    print(f"Miguel HD idle_raw_ref_h = {idle_ref_h:.1f}")

    if args.wipe:
        wipe_old_miguel()
        for anim, pat, sgrid in SHEETS:
            src = resolve_src(pat)
            sz, hs = install_one_anim(anim, src, sgrid, idle_ref_h)
            print(f"  miguel/{anim:10s} -> size={sz} h={min(hs)}..{max(hs)}")
        idle0 = os.path.join(OUT_MIGUEL, "idle", "idle_00.png")
        shutil.copy2(idle0, REF_OUT)
        print(f"Saved HD single-frame reference: {REF_OUT}")
        build_audit_sheet()
        return 0

    if args.ko:
        sz, hs = install_one_anim("ko", args.ko, False, idle_ref_h)
        print(f"  miguel/ko         -> size={sz} h={min(hs)}..{max(hs)}")
        build_audit_sheet()
        return 0

    print("Pass --wipe or --ko <path>")
    return 1


if __name__ == "__main__":
    sys.exit(main())
