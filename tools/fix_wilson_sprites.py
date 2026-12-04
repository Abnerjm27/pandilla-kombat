"""Fix Wilson base & Wilson domain shrinking and edge clipping without modifying .tscn files.

Reuses extract_sheet_smart() from install_wilson_all.py, detects true fighter body
bounds (ignoring glowing green/gold/cyan VFX wisps), scales to match uniform 445 px
standing body height while preventing TOP clipping (y0 >= 4), and expands canvas
width symmetrically (even W >= 512, centered on body core_cx) so wide bursts never
clip LEFT/RIGHT.
"""

from __future__ import annotations

import glob
import math
import os
import shutil
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

import install_wilson_all as iw

CELL_H = 512
BASELINE = 488
TARGET_STAND_H = 445.0
AUDIT_DIR = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\scratch"


def true_body_bbox(f_img: Image.Image) -> tuple[int, int, int, int] | None:
    """Return bounding box of Wilson's actual body/limbs, ignoring glowing VFX wisps."""
    rgba = np.asarray(f_img)
    a = rgba[..., 3] > 30
    r = rgba[..., 0].astype(np.int16)
    g = rgba[..., 1].astype(np.int16)
    b = rgba[..., 2].astype(np.int16)
    is_skin = a & (r > 115) & (g > 60) & (g < 190) & (b > 25) & (b < 145) & (r > g + 15) & (g > b + 5)
    is_dark = a & (r < 95) & (g < 100) & (b < 105)
    body = is_skin | is_dark
    lbl, n = ndimage.label(ndimage.binary_dilation(body, iterations=2))
    if n > 0:
        sizes = ndimage.sum(body, lbl, range(1, n + 1))
        max_s = max(sizes)
        keep = np.zeros_like(body)
        for cid, s in enumerate(sizes, 1):
            if s >= max(80.0, max_s * 0.15):
                keep |= (lbl == cid) & body
        body = keep
    ys, xs = np.where(body)
    if len(xs) < 150:
        ys, xs = np.where(a)
    if len(xs) == 0:
        return None
    return (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)


def fit_unclipped_frames(
    frames: list[Image.Image],
    raw_ref_h: float,
    anchor_mode: str = "body_bot",
    max_top_margin: int = 6,
) -> list[Image.Image]:
    """Scale frames by TARGET_STAND_H / raw_ref_h cleanly and fit into even W x 512."""
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    core_boxes = [true_body_bbox(f) for f in frames]

    scale = TARGET_STAND_H / max(1.0, raw_ref_h)

    # First pass: compute vertical headroom so no frame exceeds y0 < max_top_margin
    # Note: for body_bot anchoring, top_above_bot is (core_bot - bb[1]) * scale.
    # If any frame overflows top edge, clamp scale slightly so BASELINE - top_above_bot >= max_top_margin.
    max_req_scale = scale
    for f_img, bb, cb in zip(frames, boxes, core_boxes):
        if not bb:
            continue
        if anchor_mode == "full_bot" or cb is None:
            above_bot = float(bb[3] - bb[1])
        else:
            above_bot = float(cb[3] - bb[1])
        if above_bot > 1.0:
            allowed_h = float(BASELINE - max_top_margin)
            max_req_scale = min(max_req_scale, allowed_h / above_bot)
    scale = max_req_scale

    # Second pass: compute required even canvas width W >= 512 so left/right never clip
    req_half_w = 256.0
    placements: list[tuple[Image.Image, float, float] | None] = []
    for f_img, bb, cb in zip(frames, boxes, core_boxes):
        if not bb:
            placements.append(None)
            continue
        crop = f_img.crop(bb)
        nw = max(1, int(round(crop.width * scale)))
        nh = max(1, int(round(crop.height * scale)))
        resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)

        if cb is not None:
            core_cx = ((cb[0] + cb[2]) * 0.5 - bb[0]) * scale
            core_bot = (cb[3] - bb[1]) * scale if anchor_mode == "body_bot" else float(nh)
        else:
            core_cx = nw * 0.5
            core_bot = float(nh)

        left_reach = core_cx
        right_reach = nw - core_cx
        req_half_w = max(req_half_w, left_reach + 6.0, right_reach + 6.0)
        placements.append((resized, core_cx, core_bot))

    # Even multiple of 16 >= 512
    W = max(512, int(math.ceil((req_half_w * 2.0) / 16.0)) * 16)
    if W % 2 != 0:
        W += 1

    canvases: list[Image.Image] = []
    for item in placements:
        canvas = Image.new("RGBA", (W, CELL_H), (0, 0, 0, 0))
        if item is not None:
            resized, core_cx, core_bot = item
            x = int(round(W * 0.5 - core_cx))
            y = int(round(BASELINE - core_bot))
            # Clamp vertically into [0..CELL_H-nh] safely if bottom VFX extends > 24px below core_bot
            if y + resized.height > CELL_H:
                y = max(0, CELL_H - resized.height)
            if y < 0:
                y = 0
            canvas.paste(resized, (x, y), resized)
        canvases.append(canvas)
    return canvases


def strip_detached_left_fx(f_img: Image.Image) -> Image.Image:
    """Remove detached FX crescent wrapping from previous cell strictly behind body."""
    cb = true_body_bbox(f_img)
    if cb is None:
        return f_img
    arr = np.array(f_img).copy()
    alpha = arr[..., 3] > 20
    lbl, n = ndimage.label(alpha)
    if n <= 1:
        return f_img
    body_x0 = cb[0]
    for cid in range(1, n + 1):
        ys, xs = np.where(lbl == cid)
        if len(xs) > 0 and int(xs.max()) < body_x0 - 6:
            # Verify it contains no dark body pixels (pure glowing FX arc)
            sub_r = arr[ys, xs, 0]
            sub_g = arr[ys, xs, 1]
            sub_b = arr[ys, xs, 2]
            dark_cnt = int(((sub_r < 80) & (sub_g < 85) & (sub_b < 90)).sum())
            if dark_cnt < 100:
                arr[lbl == cid] = 0
    return Image.fromarray(arr, "RGBA")


def process_target(
    char_dir: str,
    anim: str,
    pat: str,
    strip_back_wrap: bool,
    raw_ref_fn,
    anchor_mode: str = "body_bot",
    max_top_margin: int = 6,
    clones: list[str] | None = None,
) -> tuple[list[int], tuple[int, int]]:
    src = iw.resolve_raw(pat)
    frames = iw.extract_sheet_smart(src, has_grid_lines=False, strip_back_wrap=strip_back_wrap)
    if anim == "throw":
        frames = [strip_detached_left_fx(f) for f in frames]
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    cbs = [true_body_bbox(f) for f in frames]
    raw_ref_h = float(raw_ref_fn(boxes, cbs))
    canvases = fit_unclipped_frames(
        frames,
        raw_ref_h=raw_ref_h,
        anchor_mode=anchor_mode,
        max_top_margin=max_top_margin,
    )

    out_root = os.path.join(iw.PROJECT_ROOT, "assets", "characters", char_dir)
    out_dir = os.path.join(out_root, anim)
    os.makedirs(out_dir, exist_ok=True)
    for fn in os.listdir(out_dir):
        if fn.endswith(".png"):
            os.remove(os.path.join(out_dir, fn))

    hs: list[int] = []
    for i, c in enumerate(canvases):
        c.save(os.path.join(out_dir, f"{anim}_{i:02d}.png"))
        bb = c.getchannel("A").getbbox()
        hs.append(bb[3] - bb[1] if bb else 0)

    if clones:
        for dst in clones:
            iw.copy_anim(out_root, anim, dst)

    return hs, canvases[0].size


def main() -> int:
    jobs = [
        # 1. wilson base cast_sudo (+ clones): F7 body = 339, avoid L/R clipping at F4
        ("wilson", "cast_sudo", "Character_sprite_sheet_launching*bd5902a1.jpg", True,
         lambda _b, cbs: cbs[7][3] - cbs[7][1], "body_bot", 6, ["cast_code", "coldbrew"]),
        # 2. wilson_domain idle: top hair clipped on idle_05 (285px). Use max body/full F0=260..285 with top margin >= 6
        ("wilson_domain", "idle", os.path.join(iw.SHEETS_DIR, "domain_idle.jpg"), False,
         lambda _b, cbs: cbs[0][3] - cbs[0][1], "body_bot", 6, None),
        # 3. wilson_domain cast_sudo (+ clones): F7 body = 333 (previous 344 clamp shrunk it)
        ("wilson_domain", "cast_sudo", "Character_launching_mountain_gal*212d3aa8.jpg", True,
         lambda _b, cbs: cbs[7][3] - cbs[7][1], "body_bot", 6, ["cast_code", "coldbrew"]),
        # 4. wilson_domain espresso: F7 body = 345, prevent espresso_03 top flame clip
        ("wilson_domain", "espresso", "Character_performing_animation_s*22fbf291.jpg", False,
         lambda _b, cbs: cbs[7][3] - cbs[7][1], "body_bot", 4, None),
        # 5. wilson_domain heavy: F7 body = 342, anchor by core body so tornado bottom doesn't shove feet up
        ("wilson_domain", "heavy", "Character_executing_heavy_summit*10609aec.jpg", True,
         lambda _b, cbs: cbs[7][3] - cbs[7][1], "body_bot", 4, None),
        # 6. wilson_domain air: tucked F0/F7 (255/266), use raw_ref=305 so airborne body/face matches idle scale
        ("wilson_domain", "air", "Character_performing_drop_kick_a*2fa442d0.jpg", False,
         lambda _b, _cbs: 305.0, "body_bot", 6, None),
        # 7. wilson_domain jump: tucked F7=292, use raw_ref=320 (clamped gently at F2 peak so top >= 6)
        ("wilson_domain", "jump", "Character_sprite_sheet_jumping_a*6da46c34.jpg", False,
         lambda _b, _cbs: 320.0, "body_bot", 6, None),
        # 8. wilson_domain sweep: F7 body = 356, expand canvas width for F2 slide
        ("wilson_domain", "sweep", "Character_performing_trail_slide*99aad6cb.jpg", True,
         lambda _b, cbs: cbs[7][3] - cbs[7][1], "body_bot", 6, None),
        # 9. wilson_domain throw: F7 body = 347, strip back wrap from F5 arc leaking into F6
        ("wilson_domain", "throw", "Character_sprite_sheet_animation_2b251569.jpg", True,
         lambda _b, cbs: cbs[7][3] - cbs[7][1], "body_bot", 6, None),
    ]

    os.makedirs(AUDIT_DIR, exist_ok=True)
    # Build 1 visual verification sheet (9 rows x 8 frames scaled cleanly to 160px tall)
    row_h = 160
    sheet_rows: list[Image.Image] = []

    for ch, anim, pat, strip_bw, ref_fn, mode, margin, clones in jobs:
        hs, size = process_target(ch, anim, pat, strip_bw, ref_fn, mode, margin, clones)
        out_dir = os.path.join(iw.PROJECT_ROOT, "assets", "characters", ch, anim)
        pngs = sorted(glob.glob(os.path.join(out_dir, "*.png")))
        clips = []
        for idx, p in enumerate(pngs):
            arr = np.array(Image.open(p).convert("RGBA"))
            a = arr[..., 3] > 20
            ys, xs = np.where(a)
            if len(ys):
                if ys.min() <= 1:
                    clips.append(f"f{idx}:T")
                if xs.min() <= 1:
                    clips.append(f"f{idx}:L")
                if xs.max() >= arr.shape[1] - 2:
                    clips.append(f"f{idx}:R")
        print(f"Fixed {ch}/{anim} -> size={size} h={min(hs)}..{max(hs)} f7={hs[7]} clips={clips} clones={clones}")

        # Add row to audit image
        col_w = int(round(size[0] * (row_h / float(CELL_H))))
        row_img = Image.new("RGBA", (8 * col_w, row_h), (28, 32, 42, 255))
        draw = ImageDraw.Draw(row_img)
        base_y = int(round(BASELINE * (row_h / float(CELL_H))))
        top_y = int(round((BASELINE - TARGET_STAND_H) * (row_h / float(CELL_H))))
        for idx, p in enumerate(pngs[:8]):
            im = Image.open(p).convert("RGBA").resize((col_w, row_h), Image.Resampling.LANCZOS)
            row_img.alpha_composite(im, (idx * col_w, 0))
            draw.line([(idx * col_w, base_y), ((idx + 1) * col_w, base_y)], fill=(0, 255, 110, 255), width=1)
            draw.line([(idx * col_w, top_y), ((idx + 1) * col_w, top_y)], fill=(0, 225, 255, 255), width=1)
            draw.text((idx * col_w + 4, 3), f"{ch}/{anim}_{idx}", fill=(255, 255, 0, 255))
        sheet_rows.append(row_img)

    max_w = max(r.width for r in sheet_rows)
    full_sheet = Image.new("RGBA", (max_w, len(sheet_rows) * row_h), (20, 24, 32, 255))
    for r_i, r_img in enumerate(sheet_rows):
        full_sheet.alpha_composite(r_img, (0, r_i * row_h))
    audit_path = os.path.join(AUDIT_DIR, "wilson_fixed_audit.png")
    full_sheet.save(audit_path)
    print("Saved audit sheet:", audit_path)
    return 0


if __name__ == "__main__":
    sys.exit(main())
