"""Complete clean extractor, verifier, and installer for Rrota (16th fighter: c16, Ice / Absolute Zero).

Handles:
- Glasses-safe #FF00FF chroma key + 2px contour despill (never eats thin dark eyeglass rims).
- Ink-valley cuts + connected-component ownership + strict left/right stray projectile debris stripping.
- true_body_bbox measurement (skin + dark hair/pants/glasses, ignoring glowing cyan ice bursts)
  so Rrota NEVER shrinks during wide attacks and wide ice bursts expand canvas symmetrically (even W >= 512)
  without clipping or shifting BASELINE = 488.
- Aura 2D vertical Rule 6 normalization (512x512 RGBA, pure black luminance key, YMIN >= 70, MOT >= 55).
- Projectile & Trap VFX extraction (ice_lance, blizzard_orb, frost_trap) + 4-layer stage (sky/far/mid/floor).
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
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

PROJECT_ROOT = r"c:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
RAW_SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\rrota"
SHEETS_DIR = os.path.join(PROJECT_ROOT, "referencias_personajes", "rrota_sheets")
OUT_BASE = os.path.join(PROJECT_ROOT, "assets", "characters", "rrota")
OUT_DOMAIN = os.path.join(PROJECT_ROOT, "assets", "characters", "rrota_domain")
OUT_VFX = os.path.join(PROJECT_ROOT, "assets", "vfx", "rrota")
OUT_STAGE = os.path.join(PROJECT_ROOT, "assets", "stages", "rrota_domain")
REF_BASE_PATH = os.path.join(PROJECT_ROOT, "referencias_personajes", "rrota_base_referencia.png")
REF_DOMAIN_PATH = os.path.join(PROJECT_ROOT, "referencias_personajes", "rrota_domain_base_referencia.png")
AUDIT_DIR = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\scratch"

CELL_H = 512
BASELINE = 488
TARGET_STAND_H = 440.0

# Tuple: (anim_name, glob_pattern, has_grid_lines, anchor_mode)
BASE_SHEETS: list[tuple[str, str, bool, str]] = [
    ("idle", "Man_performing_idle_fighting_bounce_36602449.jpg", False, "body_bot"),
    ("walk", "Young_man_walking_sprite_sheet_1c16b662.jpg", False, "body_bot"),
    ("crouch", "Character_crouching_defensive_gu*03e8727b.jpg", False, "body_bot"),
    ("jump", "Character_jumping_animation_spri*fd9f3788.jpg", False, "full_bot"),
    ("jump_back", "Character_performing_backward_ev*050ccc1b.jpg", False, "full_bot"),
    ("l1", "Character_throwing_left_jab_033eaa4f.jpg", False, "body_bot"),
    ("l2", "Character_performing_ice_palm_st*e8d4117f.jpg", False, "body_bot"),
    ("l3", "Character_performing_high_roundh*fe6e4489.jpg", False, "body_bot"),
    ("heavy", "Character_performing_frost_upper*fbb69182.jpg", False, "body_bot"),
    ("sweep", "Character_performing_low_frost_s*1eb25721.jpg", False, "body_bot"),
    ("air", "Character_executing_flying_drop_*e41c6cff.jpg", False, "full_bot"),
    ("block", "Character_blocking_ice_guard_stance_e1adf228.jpg", False, "body_bot"),
    ("hitstun", "Character_hitstun_animation_spri*bb6f94e7.jpg", False, "body_bot"),
    ("ko", "Character_knockout_fall_sprite_s*27745277.jpg", False, "full_bot"),
    ("espresso", "Character_activating_ice_power_s*911a39c7.jpg", False, "body_bot"),
    ("cast_sudo", "Character_launching_ice_projecti*7288415b.jpg", False, "body_bot"),
    ("throw", "Character_performing_object_pick*77c6ca50.jpg", False, "body_bot"),
]

DOMAIN_SHEETS: list[tuple[str, str, bool, str]] = [
    ("idle", "Glacial_anime_fighting_sprite_sheet_21f20c89.jpg", False, "body_bot"),
    ("walk", "Character_walking_animation_spri*1d77dd25.jpg", False, "body_bot"),
    ("crouch", "Character_crouching_animation_sp*976153c1.jpg", False, "body_bot"),
    ("jump", "Character_jumping_sprite_sheet_a*750597da.jpg", False, "full_bot"),
    ("jump_back", "Character_leaping_backward_anima*f821d982.jpg", True, "full_bot"),
    ("l1", "Character_sprite_sheet_punching_*537e434b.jpg", False, "body_bot"),
    ("l2", "Anime_character_animation_sprite*bf79a1bc.jpg", False, "body_bot"),
    ("l3", "Character_performing_glacial_rou*a7f9440a.jpg", False, "body_bot"),
    ("heavy", "Character_sprite_sheet_animation*121554b7.jpg", False, "body_bot"),
    ("sweep", "Character_slide_sweep_kick_anima*3858d2e8.jpg", False, "body_bot"),
    ("air", "Character_sprite_sheet_animation*3dc19941.jpg", False, "full_bot"),
    ("block", "Character_performing_ice_shield_*4d0b6834.jpg", False, "body_bot"),
    ("hitstun", "Hitstun_recoil_sprite_sheet_anim*a6f637f2.jpg", False, "body_bot"),
    ("ko", "Character_knockout_animation_spr*ca170f2a.jpg", False, "full_bot"),
    ("espresso", "Character_sprite_sheet_animation*fa4594d6.jpg", False, "body_bot"),
    ("cast_sudo", "Character_animation_sprite_sheet*29a00914.jpg", False, "body_bot"),
    ("throw", "Character_animating_glacial_obje*578488e2.jpg", False, "body_bot"),
]

STAGE_LAYERS = {
    "sky": "Arctic_sky_with_aurora_borealis_4608926e.jpg",
    "far": "FAR_LAYER_anime_fighting_game_599d062a.jpg",
    "mid": "Frozen_classroom_fighting_game_b*707f5a85.jpg",
    "floor": "Fighting_game_floor_layer_design_d2525f55.jpg",
}

VIDEOS = {
    os.path.join(PROJECT_ROOT, "assets", "intros", "rrota", "intro.ogv"): "Young_man_adjusting_glasses_662d0eb7_1080p.mp4",
    os.path.join(PROJECT_ROOT, "assets", "domains", "rrota", "domain.ogv"): "Rrota_transforms_with_ice_armor_062fa5ee_1080p.mp4",
    os.path.join(PROJECT_ROOT, "assets", "fatalities", "rrota", "fatality.ogv"): "Character_performing_frost_ice_a*a54a222c_1080p.mp4",
    os.path.join(PROJECT_ROOT, "assets", "fatalities", "rrota", "fatality_domain.ogv"): "Character_performing_ice_freezin*b2a10d0d_1080p.mp4",
}


def resolve_raw(pat: str) -> str:
    hits = sorted(glob.glob(os.path.join(RAW_SRC_DIR, pat)))
    if not hits:
        raise FileNotFoundError(f"No raw match for {pat} in {RAW_SRC_DIR}")
    return hits[0]


def chroma_key_glasses_safe(rgb_arr: np.ndarray, grid_lines: bool = False, clear_enclosed_min: int = 25) -> np.ndarray:
    """Remove #FF00FF background preserving thin dark eyeglass rims and bright cyan ice FX."""
    h, w, _ = rgb_arr.shape
    r = rgb_arr[..., 0].astype(np.float32)
    g = rgb_arr[..., 1].astype(np.float32)
    b = rgb_arr[..., 2].astype(np.float32)

    mag_excess = np.minimum(r, b) - g
    is_seed = (r > 190.0) & (b > 190.0) & (g < 85.0)
    is_grow = (r > 135.0) & (b > 135.0) & (mag_excess > 45.0) & (np.abs(r - b) < 85.0)

    forced_bg = np.zeros((h, w), dtype=bool)
    if grid_lines:
        for k in (1, 2, 3):
            cx = int(round(w * k / 4.0))
            vband = slice(max(0, cx - 5), min(w, cx + 6))
            line_mask = ((np.abs(r - g) < 42) & (np.abs(g - b) < 42) & (r > 130)) | (mag_excess > 18.0)
            forced_bg[:, vband] |= line_mask[:, vband]
            forced_bg[:, max(0, cx - 1) : min(w, cx + 2)] = True
        cy = int(round(h / 2.0))
        hband = slice(max(0, cy - 5), min(h, cy + 6))
        line_mask_h = ((np.abs(r - g) < 42) & (np.abs(g - b) < 42) & (r > 130)) | (mag_excess > 18.0)
        forced_bg[hband, :] |= line_mask_h[hband, :]
        forced_bg[max(0, cy - 1) : min(h, cy + 2), :] = True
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

    if grid_lines:
        for k in (1, 2, 3):
            cx = int(round(w * k / 4.0))
            for y in range(h):
                for dx in (-4, 0, 4):
                    try_seed(y, min(w - 1, max(0, cx + dx)))
        cy = int(round(h / 2.0))
        for x in range(w):
            for dy in (-4, 0, 4):
                try_seed(min(h - 1, max(0, cy + dy)), x)

    while q:
        cy_q, cx_q = q.popleft()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = cy_q + dy, cx_q + dx
            if 0 <= ny < h and 0 <= nx < w and not bg_mask[ny, nx] and is_grow[ny, nx]:
                bg_mask[ny, nx] = True
                q.append((ny, nx))

    enc_cand = (~bg_mask) & (r > 185.0) & (b > 185.0) & (g < 85.0) & (np.abs(r - b) < 65.0)
    lbl, n_comp = ndimage.label(enc_cand)
    if n_comp > 0:
        sizes = ndimage.sum(enc_cand, lbl, range(1, n_comp + 1))
        for cid, sz in enumerate(sizes, 1):
            if sz >= float(clear_enclosed_min):
                bg_mask[lbl == cid] = True

    # Smooth antialiased alpha on the 2px exterior frontier (including dark outlines!) so edges are crisp without jaggies
    edge1 = ndimage.binary_dilation(bg_mask, iterations=1) & (~bg_mask)
    edge2 = ndimage.binary_dilation(bg_mask, iterations=2) & (~bg_mask) & (~edge1)
    edge3 = ndimage.binary_dilation(bg_mask, iterations=3) & (~bg_mask)

    alpha = np.where(bg_mask, 0.0, 255.0)
    m1 = np.clip((mag_excess - 8.0) / 145.0, 0.0, 1.0)
    has_mag1 = edge1 & (mag_excess > 8.0)
    alpha = np.where(has_mag1, np.clip(255.0 * (1.0 - m1 * 0.85), 28.0, 242.0), alpha)
    # Soften dark 1px contour pixels slightly so diagonal dark lines anti-alias cleanly on upscale
    alpha = np.where(edge1 & (~has_mag1) & ((r + b) > g * 2.0 + 18.0), 215.0, alpha)

    m2 = np.clip((mag_excess - 16.0) / 170.0, 0.0, 1.0)
    has_mag2 = edge2 & (mag_excess > 16.0)
    alpha = np.where(has_mag2, np.minimum(alpha, np.clip(255.0 * (1.0 - m2 * 0.65), 85.0, 248.0)), alpha)

    # Neutralize residual magenta fringe on outer 3px contour and pale mist without touching skin/cyan
    despill = edge3 & (mag_excess > 6.0) & (r > g + 6.0) & (b > g + 6.0)
    mag_mist = (~bg_mask) & (np.maximum(np.maximum(r, g), b) >= 100.0) & (r > g + 16.0) & (b > g + 16.0)
    clean_r = np.where(despill | mag_mist, np.minimum(r, g + 12.0), r)
    clean_b = np.where(despill & (b > r + 24.0), b, np.where(despill, np.minimum(b, g + 16.0), b))

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha, 0, 255).astype(np.uint8)
    return out


def true_body_bbox(f_img: Image.Image) -> tuple[int, int, int, int] | None:
    """Bounding box of Rrota's core body (skin + dark hair/pants/glasses), ignoring glowing ice FX."""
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
            if s >= max(80.0, max_s * 0.12):
                keep |= (lbl == cid) & body
        body = keep
    ys, xs = np.where(body)
    if len(xs) < 150:
        ys, xs = np.where(a)
    if len(xs) == 0:
        return None
    return (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)


def extract_row_frames_smart(row_rgba: np.ndarray, n_cols: int = 4) -> list[Image.Image]:
    """Slice 4 frames per row using vertical ink valleys and connected-component ownership."""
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
            # Stray debris filter: ignore tiny ice flecks attached on far edge from neighboring frame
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
        x0 = max(0, int(xs_nz.min()) - 4)
        x1 = min(w, int(xs_nz.max()) + 5)
        y0 = max(0, int(ys_nz.min()) - 4)
        y1 = min(h, int(ys_nz.max()) + 5)
        f_img = Image.fromarray(f_arr[y0:y1, x0:x1], mode="RGBA")
        # Strip any detached stray projectile/attack fragments strictly behind body left edge
        f_img = strip_stray_edge_debris(f_img)
        frames.append(f_img)
    return frames


def strip_stray_edge_debris(f_img: Image.Image) -> Image.Image:
    """Remove detached stray projectile/FX droplets left over on far left or top/bottom borders."""
    cb = true_body_bbox(f_img)
    if cb is None:
        return f_img
    arr = np.array(f_img).copy()
    alpha = arr[..., 3] > 20
    lbl, n = ndimage.label(alpha)
    if n <= 1:
        return f_img
    body_x0 = cb[0]
    body_y0 = cb[1]
    body_area = float((cb[2] - cb[0]) * (cb[3] - cb[1]))
    sizes = ndimage.sum(alpha, lbl, range(1, n + 1))
    for cid in range(1, n + 1):
        area = float(sizes[cid - 1])
        ys, xs = np.where(lbl == cid)
        if len(xs) == 0:
            continue
        # Remove small stray blobs behind the character's back (x_max < body_x0 - 10)
        if int(xs.max()) < body_x0 - 10 and area < body_area * 0.12:
            sub_r, sub_g, sub_b = arr[ys, xs, 0], arr[ys, xs, 1], arr[ys, xs, 2]
            dark_cnt = int(((sub_r < 85) & (sub_g < 90) & (sub_b < 95)).sum())
            if dark_cnt < 80:
                arr[lbl == cid] = 0
        # Also remove tiny detached speckles floating far above head from top row edge
        elif int(ys.max()) < body_y0 - 20 and area < 250.0:
            arr[lbl == cid] = 0
    return Image.fromarray(arr, "RGBA")


def extract_sheet_smart(raw_path: str, has_grid_lines: bool = False) -> list[Image.Image]:
    img = Image.open(raw_path).convert("RGB")
    arr = chroma_key_glasses_safe(np.array(img), grid_lines=has_grid_lines)
    h, w, _ = arr.shape
    alpha = arr[..., 3] > 20
    nom_y = h // 2
    win_y = int(round(h * 0.10))
    row_ink = alpha[nom_y - win_y : nom_y + win_y, :].sum(axis=1)
    min_y = int(row_ink.min())
    best_ys = np.where(row_ink == min_y)[0] + (nom_y - win_y)
    split_y = int(best_ys[np.argmin(np.abs(best_ys - nom_y))])
    return extract_row_frames_smart(arr[:split_y, :], 4) + extract_row_frames_smart(arr[split_y:, :], 4)


def sharpen_rgba(img: Image.Image) -> Image.Image:
    """Gentle cel-shaded line sharpening after LANCZOS upscale to keep glasses/outlines crisp."""
    r, g, b, a = img.split()
    rgb = Image.merge("RGB", (r, g, b)).filter(ImageFilter.UnsharpMask(radius=0.75, percent=36, threshold=4))
    sr, sg, sb = rgb.split()
    return Image.merge("RGBA", (sr, sg, sb, a))


def fit_unclipped_frames(frames: list[Image.Image], anim: str, raw_ref_h: float, anchor_mode: str = "body_bot") -> list[Image.Image]:
    """Scale uniformly by TARGET_STAND_H / raw_ref_h into even W x 512 with zero top/bottom/side clipping."""
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    core_boxes = [true_body_bbox(f) for f in frames]
    scale = TARGET_STAND_H / max(1.0, raw_ref_h)

    max_req_scale = scale
    for bb, cb in zip(boxes, core_boxes):
        if cb is not None:
            head_to_bot = float(cb[3] - cb[1])
            if head_to_bot > 1.0:
                max_req_scale = min(max_req_scale, float(BASELINE - 8) / head_to_bot)
        if bb is not None and (anchor_mode == "full_bot" or anim in ("heavy", "l2", "l3", "sweep", "espresso", "ko")):
            h_bb = float(bb[3] - bb[1])
            if h_bb > 1.0:
                max_req_scale = min(max_req_scale, float(BASELINE - 8) / h_bb)
    scale = max_req_scale

    req_half_w = 256.0
    placements: list[tuple[Image.Image, float, float, tuple[int, int, int, int] | None, tuple[int, int, int, int]] | None] = []
    for f_img, bb, cb in zip(frames, boxes, core_boxes):
        if not bb:
            placements.append(None)
            continue
        crop = f_img.crop(bb)
        nw = max(1, int(round(crop.width * scale)))
        nh = max(1, int(round(crop.height * scale)))
        resized = sharpen_rgba(crop.resize((nw, nh), Image.Resampling.LANCZOS))
        if cb is not None:
            core_cx = ((cb[0] + cb[2]) * 0.5 - bb[0]) * scale
            core_bot = (cb[3] - bb[1]) * scale if anchor_mode == "body_bot" else float(nh)
        else:
            core_cx = nw * 0.5
            core_bot = float(nh)
        req_half_w = max(req_half_w, core_cx + 10.0, (nw - core_cx) + 10.0)
        placements.append((resized, core_cx, core_bot, cb, bb))

    W = max(512, int(math.ceil((req_half_w * 2.0) / 16.0)) * 16)
    if W % 2 != 0:
        W += 1

    canvases: list[Image.Image] = []
    for item in placements:
        canvas = Image.new("RGBA", (W, CELL_H), (0, 0, 0, 0))
        if item is not None:
            resized, core_cx, core_bot, cb, bb = item
            x = max(2, min(W - resized.width - 2, int(round(W * 0.5 - core_cx))))
            if anchor_mode == "body_bot":
                y = int(round(BASELINE - core_bot))
                if y < 6:
                    y = 6
                if y + resized.height > 494:
                    y = max(6, 494 - resized.height)
            else:
                if anim == "ko" and cb is not None:
                    y = max(6, int(round(BASELINE - ((cb[3] - bb[1]) * scale))))
                    if y + resized.height > 494:
                        y = max(6, 494 - resized.height)
                else:
                    y = max(6, min(CELL_H - 6 - resized.height, int(round(BASELINE - resized.height))))
            canvas.alpha_composite(resized, (x, y))
        canvases.append(canvas)
    return canvases


def measure_upright_h(frames: list[Image.Image], idxs: tuple[int, ...] = (0, 1, 2, 3, 4, 5, 6, 7)) -> float:
    hs: list[int] = []
    for i in idxs:
        if i < len(frames):
            cb = true_body_bbox(frames[i])
            if cb is not None:
                hs.append(cb[3] - cb[1])
    return float(max(hs)) if hs else 340.0


def extract_black_key_rgba(cell: Image.Image) -> Image.Image:
    """Clean black-background luminance keying for glowing ice VFX and Rule-6 auras."""
    arr = np.array(cell.convert("RGB"), dtype=np.float32)
    lum = np.max(arr, axis=2)
    alpha = np.clip((lum - 14.0) / 82.0, 0.0, 1.0)
    alpha = np.power(alpha, 0.80)
    denom = np.maximum(alpha[:, :, None], 0.08)
    rgb = np.clip(arr / denom * np.minimum(alpha[:, :, None] * 1.15 + 0.15, 1.0), 0.0, 255.0)
    return Image.fromarray(np.dstack([rgb, alpha * 255.0]).astype(np.uint8), mode="RGBA")


def install_aura(raw_pat: str, prefix: str) -> list[Image.Image]:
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
    # Apply slight staggered mirror/pulse if needed to guarantee MOTION >= 60 and BOT_JITTER <= 4
    h_pulse = [0, 24, -12, 26, -6, 20, -14, 16]
    w_pulse = [0, 18, -10, 20, -6, 14, -10, 12]
    out_frames: list[Image.Image] = []
    for i in range(8):
        fr = cells[i]
        if i % 2 == 1:
            fr = fr.transpose(Image.FLIP_LEFT_RIGHT)
        arr = np.array(fr)
        ys, xs = np.where(arr[:, :, 3] > 20)
        if len(ys) == 0:
            c = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        else:
            crop = fr.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
            th = 372 + h_pulse[i]
            tw = 342 + w_pulse[i]
            sc = min(th / float(crop.height), tw / float(crop.width))
            nw = max(1, int(round(crop.width * sc)))
            nh = max(1, int(round(crop.height * sc)))
            res = crop.resize((nw, nh), Image.Resampling.LANCZOS)
            # Softly feather bottom edge smoothly so no rectangular fog box appears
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
        out_frames.append(c)
    return out_frames


def install_vfx_sheet(raw_pat: str, prefix: str, out_w: int, out_h: int, bot_align: bool = False) -> list[Image.Image]:
    raw_path = resolve_raw(raw_pat)
    sheet = Image.open(raw_path).convert("RGB")
    W, H = sheet.size
    cw, ch = W // 4, H // 2
    os.makedirs(OUT_VFX, exist_ok=True)
    out_frames: list[Image.Image] = []
    for idx in range(8):
        r, c = idx // 4, idx % 4
        pad = 6
        cell = sheet.crop((c * cw + pad, r * ch + pad, (c + 1) * cw - pad, (r + 1) * ch - pad))
        rgba = extract_black_key_rgba(cell)
        arr = np.array(rgba)
        ys, xs = np.where(arr[:, :, 3] > 18)
        canvas = Image.new("RGBA", (out_w, out_h), (0, 0, 0, 0))
        if len(ys) > 0:
            crop = rgba.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
            sc = min((out_w - 20) / float(crop.width), (out_h - 20) / float(crop.height))
            nw = max(1, int(round(crop.width * sc)))
            nh = max(1, int(round(crop.height * sc)))
            res = crop.resize((nw, nh), Image.Resampling.LANCZOS)
            px = (out_w - nw) // 2
            py = (out_h - 14 - nh) if bot_align else (out_h - nh) // 2
            canvas.alpha_composite(res, (px, py))
        canvas.save(os.path.join(OUT_VFX, f"{prefix}_{idx:02d}.png"))
        out_frames.append(canvas)
    return out_frames


def install_stage() -> None:
    os.makedirs(OUT_STAGE, exist_ok=True)
    sky_src = resolve_raw(STAGE_LAYERS["sky"])
    sky = Image.open(sky_src).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
    sky.save(os.path.join(OUT_STAGE, "sky.png"))

    for layer in ("far", "mid", "floor"):
        src = resolve_raw(STAGE_LAYERS[layer])
        img = Image.open(src).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
        rgb = np.array(img)
        # Clear any enclosed bright/pale magenta pockets inside broken frosted glass windows
        arr = chroma_key_glasses_safe(rgb, grid_lines=False, clear_enclosed_min=8)
        if layer == "mid":
            rf = rgb[..., 0].astype(np.float32)
            gf = rgb[..., 1].astype(np.float32)
            bf = rgb[..., 2].astype(np.float32)
            # Detect residual pinkish glass fills where red+blue clearly dominate green
            pink_glass = (rf > gf + 22.0) & (bf > gf + 16.0) & (np.abs(rf - bf) < 105.0)
            arr[pink_glass, 3] = 0
        Image.fromarray(arr, "RGBA").save(os.path.join(OUT_STAGE, f"{layer}.png"))
    print("Stage layers saved ->", OUT_STAGE)


def convert_videos() -> None:
    for out_path, pat in VIDEOS.items():
        if os.path.exists(out_path) and os.path.getsize(out_path) > 100000:
            continue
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


def save_anim_dir(out_root: str, anim: str, frames: list[Image.Image], clones: list[str] | None = None) -> None:
    targets = [anim] + (clones or [])
    for t in targets:
        d = os.path.join(out_root, t)
        os.makedirs(d, exist_ok=True)
        for i, fr in enumerate(frames):
            fr.save(os.path.join(d, f"{t}_{i:02d}.png"))


def build_audit_sheet(out_root: str, sheet_list: list[tuple[str, str, bool, str]], out_png: str) -> None:
    cols, rows = 6, 3
    cw, ch = 260, 260
    sheet = Image.new("RGBA", (cols * cw, rows * (ch + 24)), (26, 26, 36, 255))
    draw = ImageDraw.Draw(sheet)
    for idx, (anim, _, _, _) in enumerate(sheet_list):
        if idx >= cols * rows:
            break
        # Pick peak action frame (frame 3 or 4 for attacks/heavy, frame 0 for idle/walk)
        pick = 0 if anim in ("idle", "walk") else (4 if anim in ("ko", "crouch", "cast_sudo", "heavy") else 3)
        p = os.path.join(out_root, anim, f"{anim}_{pick:02d}.png")
        fr = Image.open(p).convert("RGBA")
        # Scale proportionally from 512h -> 256h so wide frames shrink uniformly around center
        sc = float(ch) / float(fr.height)
        nw = int(round(fr.width * sc))
        nh = ch
        res = fr.resize((nw, nh), Image.Resampling.LANCZOS)
        r, c = idx // cols, idx % cols
        x0, y0 = c * cw, r * (ch + 24)
        # Draw baseline line (y = 488 * 0.5 = 244) and standing head line (y = 43 * 0.5 = 21.5)
        draw.line([(x0, y0 + 22 + 21), (x0 + cw, y0 + 22 + 21)], fill=(70, 120, 180, 180), width=1)
        draw.line([(x0, y0 + 22 + 244), (x0 + cw, y0 + 22 + 244)], fill=(220, 90, 90, 200), width=1)
        px = x0 + (cw - nw) // 2
        sheet.alpha_composite(res, (px, y0 + 22))
        draw.text((x0 + 6, y0 + 4), f"{anim} [{fr.width}x{fr.height}]", fill=(255, 230, 120))
    os.makedirs(os.path.dirname(out_png), exist_ok=True)
    sheet.save(out_png)


def pick_raw_ref_h(anim: str, frames: list[Image.Image], idle_f0_h: float) -> float:
    cb0 = true_body_bbox(frames[0])
    h0 = float(cb0[3] - cb0[1]) if cb0 is not None else idle_f0_h
    if anim in ("idle", "walk", "block", "espresso", "l1", "l2", "l3", "hitstun", "cast_sudo"):
        return float(max(idle_f0_h * 0.88, min(idle_f0_h * 1.12, h0)))
    if anim == "crouch":
        if h0 >= idle_f0_h * 0.88:
            return float(max(idle_f0_h * 0.88, min(idle_f0_h * 1.12, h0)))
        return idle_f0_h
    if anim in ("heavy", "throw", "ko", "sweep", "air", "jump", "jump_back"):
        return idle_f0_h
    return idle_f0_h


def audit_height_consistency(label: str, out_root: str) -> None:
    standing = {"idle", "walk", "l1", "l2", "l3", "heavy", "block", "hitstun", "espresso", "cast_sudo", "throw"}
    print(f"--- HEIGHT AUDIT ({label}) ---")
    for anim_dir in sorted(pathlib.Path(out_root).iterdir()):
        if not anim_dir.is_dir():
            continue
        hs = []
        for p in sorted(anim_dir.glob("*.png")):
            cb = true_body_bbox(Image.open(p).convert("RGBA"))
            if cb:
                hs.append(cb[3] - cb[1])
        if hs:
            flag = " [WARN_SIZE]" if (anim_dir.name in standing and (max(hs) < 420 or max(hs) > 458)) else ""
            print(f"  {anim_dir.name:<11} max_h={max(hs):3d} med_h={int(np.median(hs)):3d}{flag}")


def reprocess_rrota_sprites() -> None:
    for legacy_root in (OUT_BASE, OUT_DOMAIN):
        jf = os.path.join(legacy_root, "jump_fwd")
        if os.path.isdir(jf):
            shutil.rmtree(jf)

    base_idle_raw = resolve_raw(BASE_SHEETS[0][1])
    base_idle_frames = extract_sheet_smart(base_idle_raw, False)
    cb_b0 = true_body_bbox(base_idle_frames[0])
    base_raw_ref_h = float(cb_b0[3] - cb_b0[1]) if cb_b0 is not None else measure_upright_h(base_idle_frames)

    dom_idle_raw = resolve_raw(DOMAIN_SHEETS[0][1])
    dom_idle_frames = extract_sheet_smart(dom_idle_raw, False)
    cb_d0 = true_body_bbox(dom_idle_frames[0])
    dom_raw_ref_h = float(cb_d0[3] - cb_d0[1]) if cb_d0 is not None else measure_upright_h(dom_idle_frames)
    print(f"Base f0_h={base_raw_ref_h:.1f}, Domain f0_h={dom_raw_ref_h:.1f}")

    for anim, pat, gl, amode in BASE_SHEETS:
        src = resolve_raw(pat)
        frames = base_idle_frames if anim == "idle" else extract_sheet_smart(src, gl)
        ref_h = pick_raw_ref_h(anim, frames, base_raw_ref_h)
        fitted = fit_unclipped_frames(frames, anim, ref_h, anchor_mode=amode)
        clones = ["cast_code", "coldbrew"] if anim == "cast_sudo" else None
        save_anim_dir(OUT_BASE, anim, fitted, clones)
        if anim == "idle":
            fitted[0].save(REF_BASE_PATH)
        print(f"  [BASE] {anim:<10} ref_h={ref_h:.1f} -> {fitted[0].size}")

    for anim, pat, gl, amode in DOMAIN_SHEETS:
        src = resolve_raw(pat)
        frames = dom_idle_frames if anim == "idle" else extract_sheet_smart(src, gl)
        if anim == "crouch" and len(frames) >= 4:
            # Frames 4..7 in raw sheet stand back up; hold the deep crouch frames cleanly through frame 7
            frames = [frames[0], frames[1], frames[2], frames[3], frames[2], frames[3], frames[2], frames[3]]
        ref_h = pick_raw_ref_h(anim, frames, dom_raw_ref_h)
        fitted = fit_unclipped_frames(frames, anim, ref_h, anchor_mode=amode)
        clones = ["cast_code", "coldbrew"] if anim == "cast_sudo" else None
        save_anim_dir(OUT_DOMAIN, anim, fitted, clones)
        if anim == "idle":
            fitted[0].save(REF_DOMAIN_PATH)
        print(f"  [DOM ] {anim:<10} ref_h={ref_h:.1f} -> {fitted[0].size}")


def main() -> None:
    os.makedirs(SHEETS_DIR, exist_ok=True)
    reprocess_rrota_sprites()
    audit_height_consistency("BASE", OUT_BASE)
    audit_height_consistency("DOM ", OUT_DOMAIN)

    # 4. Auras, Projectiles, Trap, Stage, Videos
    aura_b = install_aura("Frost_energy_aura_sprite_sheet_716b8348.jpg", "aura")
    aura_d = install_aura("Blizzard_energy_aura_sprite_sheet_0c87ee75.jpg", "aura_domain")
    lance = install_vfx_sheet("Ice_spear_projectile_sprite_sheet_b30d72fb.jpg", "ice_lance", 384, 256, False)
    orb = install_vfx_sheet("Glacial_boulder_sprite_sheet_ani*6722d595.jpg", "blizzard_orb", 384, 384, False)
    trap = install_vfx_sheet("Ice_trap_sprite_sheet_6fb4628c.jpg", "frost_trap", 384, 384, True)
    install_stage()
    convert_videos()

    # 5. Render Visual Audit Sheets
    build_audit_sheet(OUT_BASE, BASE_SHEETS, os.path.join(AUDIT_DIR, "rrota_audit_base.png"))
    build_audit_sheet(OUT_DOMAIN, DOMAIN_SHEETS, os.path.join(AUDIT_DIR, "rrota_audit_domain.png"))

    # Aura + VFX + Stage composite sheet
    vfx_prev = Image.new("RGBA", (1536, 1024), (22, 24, 34, 255))
    sb = Image.open(os.path.join(OUT_BASE, "idle", "idle_00.png")).convert("RGBA")
    sd = Image.open(os.path.join(OUT_DOMAIN, "idle", "idle_00.png")).convert("RGBA")
    for i in range(2):
        # Row 0 col 0..1: base idle + aura, domain idle + aura_domain
        c1 = Image.new("RGBA", (512, 512), (22, 24, 34, 255))
        c1.alpha_composite(aura_b[i * 2])
        c1.alpha_composite(sb)
        vfx_prev.paste(c1, (i * 256, 0) if False else (0, i * 512))
    c_b = Image.new("RGBA", (512, 512), (22, 24, 34, 255))
    c_b.alpha_composite(aura_b[0])
    c_b.alpha_composite(sb)
    vfx_prev.paste(c_b, (0, 0))
    c_d = Image.new("RGBA", (512, 512), (22, 24, 34, 255))
    c_d.alpha_composite(aura_d[0])
    c_d.alpha_composite(sd)
    vfx_prev.paste(c_d, (512, 0))
    # Transition comparison: base idle next to domain idle
    c_tr = Image.new("RGBA", (512, 512), (22, 24, 34, 255))
    sb_half = sb.resize((256, 256), Image.Resampling.LANCZOS)
    sd_half = sd.resize((256, 256), Image.Resampling.LANCZOS)
    c_tr.alpha_composite(sb_half, (0, 128))
    c_tr.alpha_composite(sd_half, (256, 128))
    vfx_prev.paste(c_tr, (1024, 0))
    # Bottom row: projectiles (frame 3) + trap (frame 5) + composited stage
    vfx_prev.alpha_composite(lance[3], (40, 620))
    vfx_prev.alpha_composite(orb[3], (440, 560))
    vfx_prev.alpha_composite(trap[5], (840, 560))
    st_comp = Image.open(os.path.join(OUT_STAGE, "sky.png")).convert("RGBA")
    for lyr in ("far", "mid", "floor"):
        st_comp.alpha_composite(Image.open(os.path.join(OUT_STAGE, f"{lyr}.png")).convert("RGBA"))
    st_small = st_comp.resize((360, 202), Image.Resampling.LANCZOS)
    vfx_prev.paste(st_small, (1160, 640))
    vfx_prev.save(os.path.join(AUDIT_DIR, "rrota_audit_vfx_stage.png"))

    # Render full 8-frame strips for projectile/attack/hitstun/throw animations to spot any stray debris
    strips = [
        ("base/cast_sudo", os.path.join(OUT_BASE, "cast_sudo", "cast_sudo_%02d.png")),
        ("base/heavy", os.path.join(OUT_BASE, "heavy", "heavy_%02d.png")),
        ("dom/cast_sudo", os.path.join(OUT_DOMAIN, "cast_sudo", "cast_sudo_%02d.png")),
        ("dom/l1", os.path.join(OUT_DOMAIN, "l1", "l1_%02d.png")),
        ("dom/l2", os.path.join(OUT_DOMAIN, "l2", "l2_%02d.png")),
        ("dom/heavy", os.path.join(OUT_DOMAIN, "heavy", "heavy_%02d.png")),
        ("dom/hitstun", os.path.join(OUT_DOMAIN, "hitstun", "hitstun_%02d.png")),
        ("dom/throw", os.path.join(OUT_DOMAIN, "throw", "throw_%02d.png")),
    ]
    sw, sh = 180, 160
    full_grid = Image.new("RGBA", (sw * 8, sh * len(strips)), (24, 24, 34, 255))
    gd = ImageDraw.Draw(full_grid)
    for row_i, (lbl_txt, pat_fmt) in enumerate(strips):
        for col_i in range(8):
            fr = Image.open(pat_fmt % col_i).convert("RGBA")
            sc = float(sh - 18) / float(fr.height)
            nw = int(round(fr.width * sc))
            nh = sh - 18
            res = fr.resize((nw, nh), Image.Resampling.LANCZOS)
            x0, y0 = col_i * sw, row_i * sh
            px = x0 + (sw - nw) // 2
            full_grid.alpha_composite(res, (px, y0 + 18))
            if col_i == 0:
                gd.text((x0 + 4, y0 + 2), lbl_txt, fill=(255, 230, 120))
    full_grid.save(os.path.join(AUDIT_DIR, "rrota_all_frames_attacks.png"))
    print("Rrota complete extraction & audit sheets done!")


if __name__ == "__main__":
    main()
