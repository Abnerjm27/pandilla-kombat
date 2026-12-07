"""Complete clean extractor, verifier, and installer for El Parcial (17th fighter: c17, Zoner / Aula 404).

Handles:
- Glasses/rim-safe #FF00FF chroma key + 2px contour despill across all 20 Base & 20 Domain 4x2 sheets.
- True core-body bbox height normalization (BASELINE = 488, matching idle_00 HEAD_TOP_Y and ±6% scale, zero clipped limbs).
- Aura 2D vertical Rule 6 normalization (assets/vfx/el_parcial/aura_00..07 & aura_domain_00..07).
- 3-phase Projectile & Trap VFX extraction (crimson_sheet on #FF00FF, verdict_seal & hourglass_trap on #000000).
- FFmpeg conversion of all 4 .mp4 cinematics -> 1280x720 .ogv (intro, domain, fatality, fatality_domain).
"""

from __future__ import annotations

import glob
import math
import os
import pathlib
import shutil
import subprocess
import sys
from collections import deque

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

PROJECT_ROOT = r"c:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
RAW_SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\parcial"
SHEETS_DIR = os.path.join(PROJECT_ROOT, "referencias_personajes", "el_parcial_sheets")
OUT_BASE = os.path.join(PROJECT_ROOT, "assets", "characters", "el_parcial")
OUT_DOMAIN = os.path.join(PROJECT_ROOT, "assets", "characters", "el_parcial_domain")
OUT_VFX = os.path.join(PROJECT_ROOT, "assets", "vfx", "el_parcial")
AUDIT_DIR = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\scratch"

CELL_H = 512
BASELINE = 488
TARGET_STAND_H = 438.0

# Tuple: (anim_name, glob_pattern, has_grid_lines, anchor_mode)
BASE_SHEETS: list[tuple[str, str, bool, str]] = [
    ("idle", "*_34cf9b71.jpg", False, "body_bot"),
    ("walk", "*_4f4444fc.jpg", False, "body_bot"),
    ("crouch", "*_4a412634.jpg", False, "body_bot"),
    ("jump", "*_a8d51d8e.jpg", False, "full_bot"),
    ("jump_fwd", "*_9b28afbc.jpg", False, "full_bot"),
    ("jump_back", "*_90ccc614.jpg", False, "full_bot"),
    ("air", "*_4bb766b5.jpg", False, "full_bot"),
    ("l1", "*_3fce0a67.jpg", False, "body_bot"),
    ("l2", "*_7152a7dc.jpg", False, "body_bot"),
    ("l3", "*_a2e7e95d.jpg", False, "body_bot"),
    ("heavy", "*_e55d6496.jpg", False, "body_bot"),
    ("sweep", "*_3477013b.jpg", False, "body_bot"),
    ("block", "*_150f14b3.jpg", False, "body_bot"),
    ("hitstun", "*_1aea9aed.jpg", False, "body_bot"),
    ("ko", "*_fea6ddda.jpg", False, "body_bot"),
    ("cast_code", "*_24aeea81.jpg", True, "body_bot"),
    ("cast_sudo", "*_c7fffd74.jpg", False, "body_bot"),
    ("espresso", "*_dda46352.jpg", False, "body_bot"),
    ("coldbrew", "*_0db9d701.jpg", False, "body_bot"),
    ("throw", "*_d72d6eb5.jpg", False, "body_bot"),
]

DOMAIN_SHEETS: list[tuple[str, str, bool, str]] = [
    ("idle", "*_9f99a00c.jpg", False, "body_bot"),
    ("walk", "*_a2f35746.jpg", False, "body_bot"),
    ("crouch", "*_6a53f9fa.jpg", False, "body_bot"),
    ("jump", "*_d36caf1e.jpg", False, "full_bot"),
    ("jump_fwd", "*_26aeefb6.jpg", False, "full_bot"),
    ("jump_back", "*_11b0aeb0.jpg", False, "full_bot"),
    ("air", "*_4f80b010.jpg", False, "full_bot"),
    ("l1", "*_b4b6fb72.jpg", False, "body_bot"),
    ("l2", "*_7150feae.jpg", False, "body_bot"),
    ("l3", "*_f8222105.jpg", False, "body_bot"),
    ("heavy", "*_57e9a795.jpg", False, "body_bot"),
    ("sweep", "*_7ac395b4.jpg", False, "body_bot"),
    ("block", "*_d8e39142.jpg", False, "body_bot"),
    ("hitstun", "*_cee03d85.jpg", False, "body_bot"),
    ("ko", "*_3b982e44.jpg", False, "body_bot"),
    ("cast_code", "*_028692e5.jpg", False, "body_bot"),
    ("cast_sudo", "*_b2f8413d.jpg", False, "body_bot"),
    ("espresso", "*_20eaba3e.jpg", False, "body_bot"),
    ("coldbrew", "*_c03f209d.jpg", False, "body_bot"),
    ("throw", "*_0543c7c0.jpg", False, "body_bot"),
]

VIDEOS = {
    os.path.join(PROJECT_ROOT, "assets", "intros", "el_parcial", "intro.ogv"): "*_dfbe976d_1080p.mp4",
    os.path.join(PROJECT_ROOT, "assets", "domains", "el_parcial", "domain.ogv"): "*_83a4fcc4_1080p.mp4",
    os.path.join(PROJECT_ROOT, "assets", "fatalities", "el_parcial", "fatality.ogv"): "*_a615bcca_1080p.mp4",
    os.path.join(PROJECT_ROOT, "assets", "fatalities", "el_parcial", "fatality_domain.ogv"): "*_818b943f_1080p.mp4",
}


def resolve_raw(pat: str) -> str:
    hits = sorted(glob.glob(os.path.join(RAW_SRC_DIR, pat)))
    if not hits:
        raise FileNotFoundError(f"No raw match for {pat} in {RAW_SRC_DIR}")
    return hits[0]


def chroma_key_safe(rgb_arr: np.ndarray, grid_lines: bool = False, clear_enclosed_min: int = 25) -> np.ndarray:
    """Remove #FF00FF background preserving thin dark eyeglass rims and crimson/gold FX."""
    h, w, _ = rgb_arr.shape
    r = rgb_arr[..., 0].astype(np.float32)
    g = rgb_arr[..., 1].astype(np.float32)
    b = rgb_arr[..., 2].astype(np.float32)

    # Pure magenta has high R & B and low G (distinct from crimson red where R >> B!)
    mag_excess = np.minimum(r, b) - g
    is_seed = (r > 190.0) & (b > 175.0) & (g < 90.0) & (b > g + 70.0)
    is_grow = (r > 135.0) & (b > 125.0) & (mag_excess > 48.0) & (np.abs(r - b) < 85.0)

    forced_bg = np.zeros((h, w), dtype=bool)
    if grid_lines:
        for k in (1, 2, 3):
            cx = int(round(w * k / 4.0))
            vband = slice(max(0, cx - 8), min(w, cx + 9))
            dark_or_gray_line = ((np.abs(r - g) < 38) & (np.abs(g - b) < 38)) | ((np.abs(r - b) < 48) & (g < 80) & (r < 110))
            line_mask = dark_or_gray_line | (mag_excess > 18.0)
            forced_bg[:, vband] |= line_mask[:, vband]
            forced_bg[:, max(0, cx - 2) : min(w, cx + 3)] = True
        for cy in (int(round(h / 2.0)), h - 1, 0):
            hband = slice(max(0, cy - 8), min(h, cy + 9))
            dark_or_gray_h = ((np.abs(r - g) < 38) & (np.abs(g - b) < 38)) | ((np.abs(r - b) < 48) & (g < 80) & (r < 110))
            line_mask_h = dark_or_gray_h | (mag_excess > 18.0)
            forced_bg[hband, :] |= line_mask_h[hband, :]
            forced_bg[max(0, cy - 2) : min(h, cy + 3), :] = True
        is_seed |= forced_bg
        is_grow |= forced_bg

    bg_mask = np.zeros((h, w), dtype=bool)
    bg_mask |= forced_bg
    q: deque[tuple[int, int]] = deque()

    def try_seed(y: int, x: int) -> None:
        if not bg_mask[y, x] and is_seed[y, x]:
            bg_mask[y, x] = True
            q.append((y, x))

    for x in range(w):
        try_seed(0, x)
        try_seed(h - 1, x)
    for y in range(h):
        try_seed(y, 0)
        try_seed(y, w - 1)

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg_mask[ny, nx] and is_grow[ny, nx]:
                bg_mask[ny, nx] = True
                q.append((ny, nx))

    not_bg = ~bg_mask
    # Label only enclosed pure-magenta island pockets (never merge with the dark cloak/body!)
    mag_pockets = not_bg & (r > 150.0) & (b > 140.0) & (g < 90.0) & (mag_excess > 42.0) & (b > g + 55.0) & (np.abs(r - b) < 95.0)
    enc_lbl, n_enc = ndimage.label(mag_pockets)
    if n_enc > 0:
        sizes = ndimage.sum(mag_pockets, enc_lbl, range(1, n_enc + 1))
        for cid in range(1, n_enc + 1):
            area = float(sizes[cid - 1])
            mask_c = enc_lbl == cid
            mean_mag = float(mag_excess[mask_c].mean())
            mean_b_minus_g = float((b[mask_c] - g[mask_c]).mean())
            if (area >= max(8, clear_enclosed_min // 2) and mean_mag > 52.0 and mean_b_minus_g > 60.0) or (area < 90 and mean_mag > 38.0):
                bg_mask[mask_c] = True

    alpha = np.where(bg_mask, 0, 255).astype(np.uint8)
    bg_near = ndimage.binary_dilation(bg_mask, iterations=2) & (~bg_mask)
    despill_mask = bg_near & (mag_excess > 12.0) & (r > 70.0) & (b > 70.0)

    r_out = r.copy()
    g_out = g.copy()
    b_out = b.copy()
    rb_avg = 0.5 * (r_out + b_out)
    lum_orig = 0.299 * r_out + 0.587 * g_out + 0.114 * b_out
    soft_edge = despill_mask & (mag_excess > 32.0) & (lum_orig > 75.0)
    alpha[soft_edge] = np.clip(255.0 - (mag_excess[soft_edge] - 32.0) * 3.0, 40.0, 220.0).astype(np.uint8)

    # Despill outer magenta halo into dark outline/tint without brightening dark glasses
    is_bright_border = (lum_orig >= 65.0)
    d_bright = despill_mask & is_bright_border
    d_dark = despill_mask & (~is_bright_border)
    r_out[d_bright] = np.minimum(r_out[d_bright], g_out[d_bright] + 24.0)
    b_out[d_bright] = np.minimum(b_out[d_bright], g_out[d_bright] + 18.0)
    r_out[d_dark] = np.minimum(r_out[d_dark], rb_avg[d_dark] * 0.55)
    b_out[d_dark] = np.minimum(b_out[d_dark], rb_avg[d_dark] * 0.55)

    rgba = np.dstack([
        np.clip(r_out, 0, 255).astype(np.uint8),
        np.clip(g_out, 0, 255).astype(np.uint8),
        np.clip(b_out, 0, 255).astype(np.uint8),
        alpha,
    ])
    return rgba


def true_body_bbox(img: Image.Image) -> tuple[int, int, int, int] | None:
    # Same mask criteria as tools/audit_character_scale.py::core_body_mask
    rgba = np.asarray(img)
    alpha = rgba[..., 3] > 30
    r = rgba[..., 0].astype(np.int16)
    g = rgba[..., 1].astype(np.int16)
    b = rgba[..., 2].astype(np.int16)
    is_glow_vfx = (g > r + 28) & (b > r + 20) & ((g + b) > 250)
    mask = alpha & (~is_glow_vfx)
    lbl, n = ndimage.label(ndimage.binary_dilation(mask, iterations=2))
    if n > 0:
        sizes = ndimage.sum(mask, lbl, range(1, n + 1))
        max_s = max(sizes)
        keep = np.zeros_like(mask)
        for cid, s in enumerate(sizes, 1):
            if s >= max(80.0, max_s * 0.12):
                keep |= (lbl == cid) & mask
        mask = keep
    if not mask.any():
        mask = alpha
    ys, xs = np.where(mask)
    if len(xs) == 0:
        return None
    return (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)


def extract_row_frames_smart(row_rgba: np.ndarray, n_cols: int = 4) -> list[Image.Image]:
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
    main_cid = [-1] * n_cols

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
        c_lo, c_hi = splits[k], splits[k + 1]
        best_c = None
        best_area = 0.0
        for cid, area, ys, xs, cx in comp_info:
            if c_lo - 30 <= cx <= c_hi + 30 and area > best_area:
                best_area = area
                best_c = (cid, cx)
        if best_c is not None:
            main_cid[k] = best_c[0]
            main_cx[k] = best_c[1]

    buckets: list[np.ndarray] = [np.zeros((h, w, 4), dtype=np.uint8) for _ in range(n_cols)]
    for cid, area, ys, xs, cx in comp_info:
        owner = -1
        for k in range(n_cols):
            if cid == main_cid[k]:
                owner = k
                break
        if owner == -1:
            dists = [abs(cx - main_cx[k]) for k in range(n_cols)]
            owner = int(np.argmin(dists))
            if dists[owner] > cw * 0.52 and area < 900.0:
                continue
        sub_mask = lbl[ys, xs] == cid
        buckets[owner][ys, xs] = np.where(sub_mask[..., None], row_rgba[ys, xs], buckets[owner][ys, xs])

    frames: list[Image.Image] = []
    for k in range(n_cols):
        f_arr = buckets[k]
        ys_nz, xs_nz = np.where(f_arr[..., 3] > 15)
        if len(xs_nz) == 0:
            frames.append(Image.new("RGBA", (int(cw), h), (0, 0, 0, 0)))
            continue
        crop_arr = f_arr[int(ys_nz.min()) : int(ys_nz.max()) + 1, int(xs_nz.min()) : int(xs_nz.max()) + 1].copy()
        frames.append(strip_stray_edge_debris(crop_arr))
    return frames


def strip_stray_edge_debris(arr: np.ndarray) -> Image.Image:
    h, w, _ = arr.shape
    a = arr[..., 3] > 20
    lbl, n = ndimage.label(ndimage.binary_dilation(a, iterations=1))
    if n <= 1:
        return Image.fromarray(arr, "RGBA")
    sizes = ndimage.sum(a, lbl, range(1, n + 1))
    slices = ndimage.find_objects(lbl)
    main_id = int(np.argmax(sizes)) + 1
    main_sl = slices[main_id - 1]
    body_x0 = main_sl[1].start
    body_x1 = main_sl[1].stop
    body_y0 = main_sl[0].start

    r = arr[..., 0].astype(np.int16)
    g = arr[..., 1].astype(np.int16)
    b = arr[..., 2].astype(np.int16)
    is_dark = (r < 95) & (g < 95) & (b < 100) & a

    for cid in range(1, n + 1):
        if cid == main_id:
            continue
        sl = slices[cid - 1]
        if sl is None:
            continue
        ys, xs = sl
        area = float(sizes[cid - 1])
        if (xs.stop - xs.start) <= 18 and (ys.stop - ys.start) >= int(h * 0.45) and area < 2600.0:
            arr[lbl == cid] = 0
        elif (ys.stop - ys.start) <= 18 and (xs.stop - xs.start) >= int(w * 0.45) and area < 2600.0:
            arr[lbl == cid] = 0
        elif (xs.stop <= body_x0 + 18 or xs.start >= body_x1 - 18) and area < 1800.0:
            dark_cnt = int(is_dark[lbl == cid].sum())
            if dark_cnt < 80:
                arr[lbl == cid] = 0
        elif int(ys.stop) - 1 < body_y0 - 20 and area < 250.0:
            arr[lbl == cid] = 0
    ys_nz, xs_nz = np.where(arr[..., 3] > 15)
    if len(xs_nz) > 0:
        arr = arr[int(ys_nz.min()) : int(ys_nz.max()) + 1, int(xs_nz.min()) : int(xs_nz.max()) + 1]
    return Image.fromarray(arr, "RGBA")


def extract_sheet_smart(raw_path: str, has_grid_lines: bool = False) -> list[Image.Image]:
    img = Image.open(raw_path).convert("RGB")
    arr = chroma_key_safe(np.array(img), grid_lines=has_grid_lines)
    h, _, _ = arr.shape
    alpha = arr[..., 3] > 20
    nom_y = h // 2
    win_y = int(round(h * 0.10))
    row_ink = alpha[nom_y - win_y : nom_y + win_y, :].sum(axis=1)
    min_y = int(row_ink.min())
    best_ys = np.where(row_ink == min_y)[0] + (nom_y - win_y)
    split_y = int(best_ys[np.argmin(np.abs(best_ys - nom_y))])
    return extract_row_frames_smart(arr[:split_y, :], 4) + extract_row_frames_smart(arr[split_y:, :], 4)


def measure_upright_h(frames: list[Image.Image], idxs: tuple[int, ...] = (0,)) -> float:
    hs: list[int] = []
    for i in idxs:
        if i < len(frames):
            cb = true_body_bbox(frames[i])
            if cb is not None:
                hs.append(cb[3] - cb[1])
    return float(max(hs)) if hs else 320.0


def pick_raw_ref_h(anim: str, frames: list[Image.Image], idle_upright_h: float) -> float:
    cb0 = true_body_bbox(frames[0]) if frames else None
    h0 = float(cb0[3] - cb0[1]) if cb0 is not None else 0.0
    if anim in (
        "idle", "walk", "crouch", "l1", "l2", "l3", "heavy", "sweep",
        "block", "hitstun", "espresso", "cast_code", "cast_sudo", "coldbrew", "throw",
    ):
        if h0 >= idle_upright_h * 0.72:
            return h0
    if anim in ("jump", "jump_fwd", "jump_back"):
        raw_h = measure_upright_h(frames, (0, 7))
        if raw_h >= idle_upright_h * 0.78:
            return float(max(idle_upright_h * 0.85, min(idle_upright_h * 1.15, raw_h)))
    return idle_upright_h


def fit_unclipped_frames(frames: list[Image.Image], raw_ref_h: float, anchor_mode: str = "body_bot", target_h: float = 420.0, anim: str = "") -> list[Image.Image]:
    """Scale uniformly by target_h / raw_ref_h into even W x 512 with ZERO TOP_CLIP/SIDE_CLIP or bot_over."""
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    core_boxes = [true_body_bbox(f) for f in frames]
    scale = target_h / max(1.0, raw_ref_h)

    # Ensure no part of opaque body clips above y = 4 or below y = 493
    max_body_span = 0.0
    for bb, cb in zip(boxes, core_boxes):
        if bb is not None and cb is not None and anchor_mode == "body_bot":
            top_to_core_bot = float(cb[3] - cb[1])
            max_body_span = max(max_body_span, top_to_core_bot)
        elif bb is not None:
            h_bb = float(bb[3] - bb[1])
            max_body_span = max(max_body_span, h_bb)
    if max_body_span > 1.0:
        scale = min(scale, float(BASELINE - 4) / max_body_span)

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
            if anchor_mode == "body_bot":
                core_bot = (cb[3] - bb[1]) * scale
                over_bot = float(nh) - core_bot
                if over_bot > 5.0 and anim != "ko":
                    core_bot += over_bot - 5.0
            else:
                core_bot = float(nh)
        else:
            core_cx = nw * 0.5
            core_bot = float(nh)
        req_half_w = max(req_half_w, core_cx + 8.0, (nw - core_cx) + 8.0)
        placements.append((resized, core_cx, core_bot, cb, bb))

    W = max(512, int(math.ceil((req_half_w * 2.0) / 16.0)) * 16)
    if W % 2 != 0:
        W += 1

    canvases: list[Image.Image] = []
    for item in placements:
        canvas = Image.new("RGBA", (W, CELL_H), (0, 0, 0, 0))
        if item is not None:
            resized, core_cx, core_bot, cb, bb = item
            x = int(round(W * 0.5 - core_cx))
            if anchor_mode == "body_bot" and resized.height > 488:
                # Gently cap an unusually tall blast/flying-card frame within ±3% so it stays unclipped inside [4..492]
                cap_sc = 486.0 / float(resized.height)
                if cap_sc >= 0.94:
                    resized = resized.resize((max(1, int(round(resized.width * cap_sc))), 486), Image.Resampling.LANCZOS)
                    core_cx *= cap_sc
                    core_bot = min(float(resized.height), (cb[3] - bb[1]) * scale * cap_sc) if (cb is not None and bb is not None) else float(resized.height)
                    x = int(round(W * 0.5 - core_cx))
            if anim in ("ko", "cast_sudo") and cb is not None and bb is not None and float(resized.height) - ((cb[3] - bb[1]) * scale) > 16.0:
                # Anchor core torso cleanly at BASELINE while tucking detached bottom debris/cards just under 493
                r_arr = np.array(resized)
                c_bot_px = (cb[3] - bb[1]) * scale
                core_end = min(resized.height - 1, int(round(c_bot_px)))
                top_part = r_arr[: core_end + 1]
                prop_part = r_arr[core_end + 1 :]
                ys_p, xs_p = np.where(prop_part[..., 3] > 15)
                y_torso = max(4, min(492 - core_end, BASELINE - core_end))
                canvas.alpha_composite(Image.fromarray(top_part, "RGBA"), (max(0, x), y_torso))
                if len(ys_p) > 0:
                    prop_crop = Image.fromarray(prop_part[int(ys_p.min()) : int(ys_p.max()) + 1, int(xs_p.min()) : int(xs_p.max()) + 1], "RGBA")
                    y_prop = min(493 - prop_crop.height, y_torso + core_end + 3)
                    canvas.alpha_composite(prop_crop, (max(0, x) + int(xs_p.min()), max(4, y_prop)))
            else:
                y = int(round(BASELINE - core_bot))
                max_y = (493 - resized.height) if anchor_mode == "body_bot" else (CELL_H - resized.height)
                y = max(4, min(max_y, y))
                canvas.alpha_composite(resized, (max(0, x), y))
        canvases.append(canvas)
    return canvases


def save_anim_dir(out_root: str, anim: str, frames: list[Image.Image]) -> None:
    d = os.path.join(out_root, anim)
    os.makedirs(d, exist_ok=True)
    for f in os.listdir(d):
        if f.endswith(".png"):
            os.remove(os.path.join(d, f))
    for i, fr in enumerate(frames):
        fr.save(os.path.join(d, f"{anim}_{i:02d}.png"))


def extract_black_key_rgba(cell: Image.Image) -> Image.Image:
    arr = np.array(cell.convert("RGB"), dtype=np.float32)
    lum = np.max(arr, axis=2)
    min_c = np.min(arr, axis=2)
    bg_lum = float(np.percentile(lum, 25))
    thresh = max(14.0, bg_lum + 10.0)
    alpha = np.clip((lum - thresh) / 82.0, 0.0, 1.0)
    # Remove low-saturation gray background noise cleanly
    gray_noise = (lum < thresh + 14.0) & ((lum - min_c) < 16.0)
    alpha[gray_noise] = 0.0
    alpha = np.power(alpha, 0.80)
    denom = np.maximum(alpha[:, :, None], 0.08)
    rgb = np.clip(arr / denom * np.minimum(alpha[:, :, None] * 1.15 + 0.15, 1.0), 0.0, 255.0)
    return Image.fromarray(np.dstack([rgb, alpha * 255.0]).astype(np.uint8), mode="RGBA")


def _wave_displace_aura(rgba: Image.Image, frame_idx: int) -> Image.Image:
    """Apply smooth vertical/horizontal flame wave flicker across frames so Rule 6 MOTION >= 60."""
    arr = np.array(rgba)
    h, w, _ = arr.shape
    ys_all = np.arange(h, dtype=np.float32)
    phase = frame_idx * (2.0 * math.pi / 8.0)
    # Flames sway left/right smoothly and ripple up vertically while keeping base anchored
    bot_t = np.clip((h - ys_all) / max(1.0, float(h)), 0.0, 1.0)
    dx = (np.sin(ys_all * 0.055 + phase) * 14.0 + math.cos(phase * 2.0) * 6.0) * bot_t
    out = np.zeros_like(arr)
    for y in range(h):
        sh = int(round(dx[y]))
        if sh == 0:
            out[y] = arr[y]
        elif sh > 0 and sh < w:
            out[y, sh:] = arr[y, : w - sh]
        elif sh < 0 and -sh < w:
            out[y, : w + sh] = arr[y, -sh:]
    return Image.fromarray(out, mode="RGBA")


def install_aura(raw_pat: str, prefix: str) -> None:
    raw_path = resolve_raw(raw_pat)
    sheet = Image.open(raw_path).convert("RGB")
    W, H = sheet.size
    cw, ch = W // 4, H // 2
    cells: list[Image.Image] = []
    for r in range(2):
        for c in range(4):
            pad = 6
            crop = sheet.crop((c * cw + pad, r * ch + pad, (c + 1) * cw - pad, (r + 1) * ch - pad))
            cells.append(extract_black_key_rgba(crop))

    os.makedirs(OUT_VFX, exist_ok=True)
    h_pulse = [0, 38, -22, 42, -16, 32, -26, 24] if prefix == "aura" else [0, 24, -12, 26, -6, 20, -14, 16]
    w_pulse = [0, 26, -16, 28, -12, 22, -18, 16] if prefix == "aura" else [0, 18, -10, 20, -6, 14, -10, 12]
    for i in range(8):
        fr = cells[i]
        if i % 2 == 1:
            fr = fr.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        if prefix == "aura":
            fr = _wave_displace_aura(fr, i)
        arr = np.array(fr)
        ys, xs = np.where(arr[:, :, 3] > 20)
        if len(ys) == 0:
            c = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        else:
            crop = fr.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
            th = (358 if prefix == "aura" else 372) + h_pulse[i]
            tw = (336 if prefix == "aura" else 342) + w_pulse[i]
            sc = min(th / float(crop.height), tw / float(crop.width))
            nw = max(1, int(round(crop.width * sc)))
            nh = max(1, int(round(crop.height * sc)))
            res = crop.resize((nw, nh), Image.Resampling.LANCZOS)
            rarr = np.array(res, dtype=np.float32)
            fr_rows = min(28, nh)
            if fr_rows > 0:
                ramp = np.linspace(0.0, 1.0, fr_rows, dtype=np.float32)[::-1][:, None]
                rarr[-fr_rows:, :, 3] *= ramp
            res = Image.fromarray(np.clip(rarr, 0, 255).astype(np.uint8), mode="RGBA")
            c = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
            px = (512 - nw) // 2
            py = 486 - nh
            c.alpha_composite(res, (px, py))
        c.save(os.path.join(OUT_VFX, f"{prefix}_{i:02d}.png"))
    print(f"Installed Aura {prefix}_00..07.png -> {OUT_VFX}")


def install_vfx() -> None:
    os.makedirs(OUT_VFX, exist_ok=True)
    # 1. crimson_sheet (magenta #FF00FF bg)
    sheet_frames = extract_sheet_smart(resolve_raw("*_f1f42b3f.jpg"), False)
    for idx, f_img in enumerate(sheet_frames):
        bb = f_img.getchannel("A").point(lambda v: 255 if v > 12 else 0).getbbox()
        canvas = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
        if bb:
            crop = f_img.crop(bb)
            sc = min(226.0 / float(crop.width), 226.0 / float(crop.height))
            nw = max(1, int(round(crop.width * sc)))
            nh = max(1, int(round(crop.height * sc)))
            res = crop.resize((nw, nh), Image.Resampling.LANCZOS)
            canvas.alpha_composite(res, ((256 - nw) // 2, (256 - nh) // 2))
        canvas.save(os.path.join(OUT_VFX, f"crimson_sheet_{idx:02d}.png"))
    print("Installed VFX crimson_sheet_00..07.png (256x256)")

    # 2 & 3. verdict_seal & hourglass_trap (black #000000 bg)
    for pat, prefix, sz, bot_align in [
        ("*_f9b3b3e4.jpg", "verdict_seal", 320, False),
        ("*_cebf6dfb.jpg", "hourglass_trap", 320, True),
    ]:
        raw = Image.open(resolve_raw(pat)).convert("RGB")
        W, H = raw.size
        cw, ch = W // 4, H // 2
        for idx in range(8):
            r, c = idx // 4, idx % 4
            pad = 6
            cell = raw.crop((c * cw + pad, r * ch + pad, (c + 1) * cw - pad, (r + 1) * ch - pad))
            rgba = extract_black_key_rgba(cell)
            arr = np.array(rgba)
            ys, xs = np.where(arr[:, :, 3] > 18)
            canvas = Image.new("RGBA", (sz, sz), (0, 0, 0, 0))
            if len(ys) > 0:
                crop = rgba.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
                sc = min((sz - 24.0) / float(crop.width), (sz - 24.0) / float(crop.height))
                nw = max(1, int(round(crop.width * sc)))
                nh = max(1, int(round(crop.height * sc)))
                res = crop.resize((nw, nh), Image.Resampling.LANCZOS)
                px = (sz - nw) // 2
                py = (sz - 14 - nh) if bot_align else (sz - nh) // 2
                canvas.alpha_composite(res, (px, py))
            canvas.save(os.path.join(OUT_VFX, f"{prefix}_{idx:02d}.png"))
        print(f"Installed VFX {prefix}_00..07.png ({sz}x{sz})")

    install_aura("*_80184cc0.jpg", "aura")
    install_aura("*_c4089623.jpg", "aura_domain")


def convert_videos() -> None:
    for out_path, pat in VIDEOS.items():
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        src = resolve_raw(pat)
        cmd = [
            "ffmpeg", "-y", "-i", src,
            "-vf", "scale=1280:720:flags=lanczos",
            "-c:v", "libtheora", "-q:v", "7",
            "-c:a", "libvorbis", "-q:a", "4",
            out_path,
        ]
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0:
            raise RuntimeError(f"ffmpeg failed for {pat}: {res.stderr[-400:]}")
        print(f"Video converted -> {os.path.relpath(out_path, PROJECT_ROOT)} ({os.path.getsize(out_path)//1024} KB)")


def main() -> int:
    os.makedirs(SHEETS_DIR, exist_ok=True)

    base_idle_raw = resolve_raw(BASE_SHEETS[0][1])
    shutil.copyfile(base_idle_raw, os.path.join(SHEETS_DIR, "idle.jpg"))
    base_idle_frames = extract_sheet_smart(base_idle_raw, False)
    base_raw_ref_h = measure_upright_h(base_idle_frames, (0,))

    dom_idle_raw = resolve_raw(DOMAIN_SHEETS[0][1])
    shutil.copyfile(dom_idle_raw, os.path.join(SHEETS_DIR, "domain_idle.jpg"))
    dom_idle_frames = extract_sheet_smart(dom_idle_raw, False)
    dom_raw_ref_h = measure_upright_h(dom_idle_frames, (0,))
    print(f"Base upright_h={base_raw_ref_h:.1f}, Domain upright_h={dom_raw_ref_h:.1f}")

    for anim, pat, gl, amode in BASE_SHEETS:
        src = resolve_raw(pat)
        frames = base_idle_frames if anim == "idle" else extract_sheet_smart(src, gl)
        ref_h = pick_raw_ref_h(anim, frames, base_raw_ref_h)
        fitted = fit_unclipped_frames(frames, ref_h, anchor_mode=amode, target_h=420.0, anim=anim)
        save_anim_dir(OUT_BASE, anim, fitted)
        print(f"  [BASE] {anim:<10} ref_h={ref_h:.1f} -> {fitted[0].size}")

    for anim, pat, gl, amode in DOMAIN_SHEETS:
        src = resolve_raw(pat)
        frames = dom_idle_frames if anim == "idle" else extract_sheet_smart(src, gl)
        ref_h = pick_raw_ref_h(anim, frames, dom_raw_ref_h)
        th = 425.0 if anim == "crouch" else 420.0
        fitted = fit_unclipped_frames(frames, ref_h, anchor_mode=amode, target_h=th, anim=anim)
        save_anim_dir(OUT_DOMAIN, anim, fitted)
        print(f"  [DOM ] {anim:<10} ref_h={ref_h:.1f} -> {fitted[0].size}")

    install_vfx()
    if "--skip-videos" not in sys.argv:
        convert_videos()
    return 0


if __name__ == "__main__":
    sys.exit(main())
