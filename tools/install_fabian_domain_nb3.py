"""Install regenerated Nano Banana 3 native-alpha spritesheets for fabian_domain.

Loads 2720x1530 RGBA 4x2 sprite sheets directly without magenta/green chroma keying,
splits frames cleanly, scales uniformly against idle_00 (BASELINE=488, TARGET_STAND_H=445),
and updates alias folders (cast_code, coldbrew, jump_back, jump_fwd).
"""

from __future__ import annotations

import glob
import os
import shutil
import sys

import numpy as np
from PIL import Image

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(PROJECT_ROOT, "tools"))

from upgrade_character_quality import (
    FULL_BOT_ANIMS,
    _extract_8cell_components,
    core_body_mask,
    extract_row_frames_smart,
    fit_unclipped_frames,
    mask_bbox,
)

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\fabian domain"
OUT_DIR = os.path.join(PROJECT_ROOT, "assets", "characters", "fabian_domain")
TARGET_STAND_H = 445.0

ANIM_PATTERNS: list[tuple[str, str]] = [
    ("idle", "*_eaa18860.png"),
    ("walk", "*_4456ae14.png"),
    ("crouch", "*_a666d09d.png"),
    ("jump", "*_8bfc4ef2.png"),
    ("l1", "*_3414d0b0.png"),
    ("l2", "*_329ac74d.png"),
    ("l3", "*_b375cebd.png"),
    ("heavy", "*_7291fc8f.png"),
    ("sweep", "*_468529cc.png"),
    ("air", "*_21a05e49.png"),
    ("block", "*_08604257.png"),
    ("hitstun", "*_464303c4.png"),
    ("ko", "*_48e74771.png"),
    ("espresso", "*_5d4a5563.png"),
    ("cast_sudo", "*_5592f9db.png"),
    ("throw", "*_3c72a5a7.png"),
]

ALIAS_COPIES: list[tuple[str, str]] = [
    ("cast_sudo", "cast_code"),
    ("cast_sudo", "coldbrew"),
    ("jump", "jump_back"),
    ("jump", "jump_fwd"),
]


def resolve_raw_file(pattern: str) -> str:
    """Resolve a single raw NB3 spritesheet path inside SRC_DIR."""
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def extract_sheet_native_alpha(
    raw_path: str,
    strip_back_wrap: bool = False,
) -> tuple[list[Image.Image], int]:
    """Extract 8 frames (4x2) from a native-alpha RGBA sprite sheet."""
    arr = np.asarray(Image.open(raw_path).convert("RGBA")).copy()
    arr[arr[..., 3] < 8, 3] = 0
    h, _, _ = arr.shape

    row_proj = (arr[..., 3] > 20).sum(axis=1)
    y_mid_nom = h // 2
    lo = max(32, y_mid_nom - int(h * 0.12))
    hi = min(h - 32, y_mid_nom + int(h * 0.12))
    min_r = int(row_proj[lo:hi].min())
    if min_r > 22:
        return _extract_8cell_components(arr), h

    best_ys = np.where(row_proj[lo:hi] == min_r)[0] + lo
    split_y = int(best_ys[np.argmin(np.abs(best_ys - y_mid_nom))])
    top = extract_row_frames_smart(arr[:split_y], 4, strip_back_wrap=strip_back_wrap)
    bot = extract_row_frames_smart(arr[split_y:], 4, strip_back_wrap=strip_back_wrap)
    return top + bot, h


def save_anim_frames(anim: str, canvases: list[Image.Image]) -> None:
    """Save 8 PNG frames for an animation, clearing stale PNGs first."""
    anim_dir = os.path.join(OUT_DIR, anim)
    os.makedirs(anim_dir, exist_ok=True)
    for fname in os.listdir(anim_dir):
        if fname.endswith(".png"):
            os.remove(os.path.join(anim_dir, fname))
    for idx, frame in enumerate(canvases):
        frame.save(os.path.join(anim_dir, f"{anim}_{idx:02d}.png"))


def copy_alias_anim(src_anim: str, dst_anim: str) -> None:
    """Copy PNG frames from src_anim to alias dst_anim."""
    src_dir = os.path.join(OUT_DIR, src_anim)
    dst_dir = os.path.join(OUT_DIR, dst_anim)
    os.makedirs(dst_dir, exist_ok=True)
    for fname in os.listdir(dst_dir):
        if fname.endswith(".png"):
            os.remove(os.path.join(dst_dir, fname))
    for idx, fp in enumerate(sorted(glob.glob(os.path.join(src_dir, "*.png")))):
        shutil.copy2(fp, os.path.join(dst_dir, f"{dst_anim}_{idx:02d}.png"))


def main() -> None:
    idle_path = resolve_raw_file(dict(ANIM_PATTERNS)["idle"])
    idle_frames, idle_sheet_h = extract_sheet_native_alpha(idle_path, strip_back_wrap=False)
    idle_f0_bb = mask_bbox(core_body_mask(idle_frames[0]))
    if idle_f0_bb is None:
        raise RuntimeError(f"Empty frame 0 in {idle_path}")
    idle_sheet_ratio = float(idle_f0_bb[3] - idle_f0_bb[1]) / float(idle_sheet_h)

    for anim, pattern in ANIM_PATTERNS:
        raw_path = resolve_raw_file(pattern)
        strip_back = anim in ("l1", "l2", "l3", "heavy", "sweep", "cast_sudo")
        frames, sheet_h = extract_sheet_native_alpha(raw_path, strip_back_wrap=strip_back)
        anchor_mode = "full_bot" if anim in FULL_BOT_ANIMS else "body_bot"
        canvases, _ = fit_unclipped_frames(
            frames,
            anim,
            target_stand_h=TARGET_STAND_H,
            anchor_mode=anchor_mode,
            idle_sheet_ratio=idle_sheet_ratio,
            sheet_h=sheet_h,
        )
        save_anim_frames(anim, canvases)
        widths = sorted({c.width for c in canvases})
        print(f"Installed {anim:<10s} ({len(canvases)} frames, W={widths}) <- {os.path.basename(raw_path)}")

    for src_anim, dst_anim in ALIAS_COPIES:
        copy_alias_anim(src_anim, dst_anim)
        print(f"Copied alias {src_anim} -> {dst_anim}")


if __name__ == "__main__":
    main()
