"""Integrate Cristian Flash Sprite Sheets into Parche Fighter.

Production-grade pipeline implementing all recommendations from code review:
1. Boundary BFS flood-fill chroma extraction (load_rgba_crimson_safe) preserving 100% of dark body/clothing pixels.
2. Clean VFX preservation for all attack/prop animations (clean_preserve_vfx) so coffee mugs, punch sparks, and slash arcs are kept.
3. Animation-wide uniform scale calculation preventing per-frame clamping jitter in domain & base animations.
4. Accurate ground-contact anchoring (BOT_PAD=24 on TARGET_H=512) and torso horizontal centering.
"""

import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
import rebuild_profe_sprites as r

PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\cristian"
OUT_PROFE = os.path.join(PROJECT_ROOT, "assets", "characters", "profe")
OUT_DOMAIN = os.path.join(PROJECT_ROOT, "assets", "characters", "profe_domain")

TARGET_H = 512
BOT_PAD = 24
MAX_SPRITE_H = TARGET_H - BOT_PAD - 4  # 484

# Mapping of animations to source files in SOURCE_DIR
BASE_SHEETS = {
    "walk": "Gemini_Generated_Image_2pb0vu2pb0vu2pb0.jpg",
    "jump_fwd": "Gemini_Generated_Image_35mpv435mpv435mp.jpg",
    "jump": "Gemini_Generated_Image_73o6a673o6a673o6.jpg",
    "ko": "Gemini_Generated_Image_7vp4du7vp4du7vp4.jpg",
    "crouch": "crouch_real_cristian.jpg",  # sprite real del agachado (usuario confirmó)
    "heavy": "Gemini_Generated_Image_cc7mx6cc7mx6cc7m.jpg",
    "cast_sudo": "Gemini_Generated_Image_dqex86dqex86dqex.jpg",
    "l2": "Gemini_Generated_Image_h2o2sch2o2sch2o2.jpg",
    "espresso": "Gemini_Generated_Image_i1lh8pi1lh8pi1lh.jpg",
    "l3": "Gemini_Generated_Image_ihbh1eihbh1eihbh.jpg",
    "block": "Gemini_Generated_Image_k3tifck3tifck3ti.jpg",
    "hitstun": "Gemini_Generated_Image_ki7qi8ki7qi8ki7q.jpg",
    "idle": "Gemini_Generated_Image_mjv4w0mjv4w0mjv4.jpg",
    "air": "Gemini_Generated_Image_pybf28pybf28pybf.jpg",
    "sweep": "Gemini_Generated_Image_q80s7tq80s7tq80s.jpg",
    "intro": "Gemini_Generated_Image_tiivdltiivdltiiv.jpg",
    "l1": "Gemini_Generated_Image_wegdatwegdatwegd.jpg",
}

DOMAIN_SHEETS = {
    "idle": "Gemini_Generated_Image_68prn568prn568pr.jpg",
    "jump": "Gemini_Generated_Image_1b101a1b101a1b10.jpg",
    "jump_fwd": "Gemini_Generated_Image_1b101a1b101a1b10.jpg",
    "air": "Gemini_Generated_Image_sa8wjxsa8wjxsa8w.jpg",
}

# Animations that feature disconnected attack VFX, coffee mugs, or projectiles
VFX_ANIMATIONS = {
    "cast_sudo", "espresso", "l1", "l2", "l3", "heavy", "sweep", "air"
}


def load_sheet_rgba(filepath: str) -> np.ndarray:
    """Safe boundary flood-fill chroma extraction preserving 100% of dark body/clothing pixels."""
    return r.load_rgba_crimson_safe(filepath)


def process_base_animations() -> None:
    print("=== Processing 18 Base Animations for Cristian ===")
    stand_w = 340.0
    ref_norm_h = 342.0

    for anim, fn in BASE_SHEETS.items():
        fp = os.path.join(SOURCE_DIR, fn)
        if not os.path.exists(fp):
            raise FileNotFoundError(f"Missing sprite sheet: {fp}")

        rgba = load_sheet_rgba(fp)
        H, W = rgba.shape[:2]
        res_factor = 2.0 if H > 1000 else 1.0

        raw_cells = r.slice_by_gaps(rgba)
        if anim in VFX_ANIMATIONS:
            cells = [r.clean_preserve_vfx(c, border_max_area=800) for c in raw_cells]
        else:
            cells = [r.clean_keep_largest(c) for c in raw_cells]

        crops = [r.tight_crop(c) for c in cells]
        max_crop_h = max(c.height for c in crops) if crops else 1

        # Animation-wide uniform scale: ensure no single frame causes jitter by clamping
        target_h_scaled = 446.0 / res_factor
        scale = min(target_h_scaled / ref_norm_h, MAX_SPRITE_H / float(max_crop_h))

        cx_mode = "center" if anim in ("jump", "jump_fwd", "ko") else ("air" if anim == "air" else "ground")

        out_dir = os.path.join(OUT_PROFE, anim)
        aw, ah = r.pack_frames(crops, scale, stand_w, out_dir, anim, cx_mode=cx_mode, widen_x=1.0, arcade_ink=False)
        print(f"  profe/{anim:10s} scale={scale:.4f} canvas={aw}x{ah} cells={len(crops)} max_h={max_crop_h}")

        # Populate jump_back derived from jump so 18/18 directories exist
        if anim == "jump":
            out_jb = os.path.join(OUT_PROFE, "jump_back")
            r.pack_frames(crops, scale, stand_w, out_jb, "jump_back", cx_mode="center", widen_x=1.0, arcade_ink=False)
            print(f"  profe/jump_back  scale={scale:.4f} canvas={aw}x{ah} (derived from jump)")


def process_domain_animations() -> None:
    print("\n=== Processing Domain (SSJ + Gear 5) Animations ===")
    stand_w = 350.0
    ref_norm_h = 350.0

    for anim, fn in DOMAIN_SHEETS.items():
        fp = os.path.join(SOURCE_DIR, fn)
        if not os.path.exists(fp):
            raise FileNotFoundError(f"Missing sprite sheet: {fp}")

        rgba = load_sheet_rgba(fp)
        H, W = rgba.shape[:2]
        res_factor = 2.0 if H > 1000 else 1.0

        raw_cells = r.slice_by_gaps(rgba)
        cells = [r.clean_preserve_vfx(c) for c in raw_cells]
        crops = [r.tight_crop(c) for c in cells]
        max_crop_h = max(c.height for c in crops) if crops else 1

        # Animation-wide uniform scale: clamp uniformly across all 8 frames if max_crop_h is large
        target_h_scaled = 480.0 / res_factor
        scale = min(target_h_scaled / ref_norm_h, MAX_SPRITE_H / float(max_crop_h))

        cx_mode = "center" if anim in ("jump", "jump_fwd") else ("air" if anim == "air" else "ground")
        out_dir = os.path.join(OUT_DOMAIN, anim)
        aw, ah = r.pack_frames(crops, scale, stand_w, out_dir, anim, cx_mode=cx_mode, widen_x=1.0, arcade_ink=False)
        print(f"  dom/{anim:10s}   scale={scale:.4f} canvas={aw}x{ah} cells={len(crops)} max_h={max_crop_h}")


def main() -> None:
    process_base_animations()
    process_domain_animations()
    print("\n[SUCCESS] All sprites processed with review fixes and installed cleanly!")


if __name__ == "__main__":
    main()
