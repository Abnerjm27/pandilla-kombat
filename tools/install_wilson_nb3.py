"""Install regenerated Nano Banana 3 native-alpha spritesheets for wilson and wilson_domain.

Reuses native-alpha extraction from install_fabian_domain_nb3 and uniform
scaling/alignment from upgrade_character_quality (BASELINE=488, TARGET_STAND_H=445).
"""

from __future__ import annotations

import glob
import os
import shutil
import sys

from PIL import Image

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(PROJECT_ROOT, "tools"))

from install_fabian_domain_nb3 import ALIAS_COPIES, TARGET_STAND_H, extract_sheet_native_alpha
from upgrade_character_quality import (
    FULL_BOT_ANIMS,
    core_body_mask,
    fit_unclipped_frames,
    mask_bbox,
)

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\wilson"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

CHARACTER_SETS: dict[str, list[tuple[str, str]]] = {
    "wilson": [
        ("idle", "*_a84a9088.png"),
        ("walk", "*_42fc9216.png"),
        ("crouch", "*_d365bbfe.png"),
        ("jump", "*_884c25f8.png"),
        ("l1", "*_c3e92cae.png"),
        ("l2", "*_4e8981a6.png"),
        ("l3", "*_99afaec5.png"),
        ("heavy", "*_1aa13398.png"),
        ("sweep", "*_9aab90fc.png"),
        ("air", "*_fb12eb36.png"),
        ("block", "*_a7b44f65.png"),
        ("hitstun", "*_549d700a.png"),
        ("ko", "*_674ee9e4.png"),
        ("espresso", "*_2cdd5c28.png"),
        ("cast_sudo", "*_af490a64.png"),
        ("throw", "*_e56cbbe5.png"),
    ],
    "wilson_domain": [
        ("idle", "*_51dd3e2e.png"),
        ("walk", "*_d18b1c83.png"),
        ("crouch", "*_a885d900.png"),
        ("jump", "*_8dfbd4af.png"),
        ("l1", "*_41be9778.png"),
        ("l2", "*_c3fe044b.png"),
        ("l3", "*_ed0185d9.png"),
        ("heavy", "*_7b52142a.png"),
        ("sweep", "*_5f96658e.png"),
        ("air", "*_15844d79.png"),
        ("block", "*_b141db03.png"),
        ("hitstun", "*_f5a1342a.png"),
        ("ko", "*_9da701e0.png"),
        ("espresso", "*_d836fb96.png"),
        ("cast_sudo", "*_0f03b7fd.png"),
        ("throw", "*_f1969b0b.png"),
    ],
}


def resolve_raw_file(pattern: str) -> str:
    """Resolve a single raw NB3 spritesheet path inside SRC_DIR."""
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def save_anim_frames(out_dir: str, anim: str, canvases: list[Image.Image]) -> None:
    """Save 8 PNG frames for an animation, clearing stale PNGs first."""
    anim_dir = os.path.join(out_dir, anim)
    os.makedirs(anim_dir, exist_ok=True)
    for fname in os.listdir(anim_dir):
        if fname.endswith(".png"):
            os.remove(os.path.join(anim_dir, fname))
    for idx, frame in enumerate(canvases):
        frame.save(os.path.join(anim_dir, f"{anim}_{idx:02d}.png"))


def copy_alias_anim(out_dir: str, src_anim: str, dst_anim: str) -> None:
    """Copy PNG frames from src_anim to alias dst_anim."""
    src_dir = os.path.join(out_dir, src_anim)
    dst_dir = os.path.join(out_dir, dst_anim)
    os.makedirs(dst_dir, exist_ok=True)
    for fname in os.listdir(dst_dir):
        if fname.endswith(".png"):
            os.remove(os.path.join(dst_dir, fname))
    for idx, fp in enumerate(sorted(glob.glob(os.path.join(src_dir, "*.png")))):
        shutil.copy2(fp, os.path.join(dst_dir, f"{dst_anim}_{idx:02d}.png"))


def install_character(char_name: str, anim_patterns: list[tuple[str, str]]) -> None:
    """Extract, scale, and install all 16 animations + aliases for one character form."""
    out_dir = os.path.join(CHARS_ROOT, char_name)
    idle_path = resolve_raw_file(dict(anim_patterns)["idle"])
    idle_frames, idle_sheet_h = extract_sheet_native_alpha(idle_path, strip_back_wrap=False)
    idle_f0_bb = mask_bbox(core_body_mask(idle_frames[0]))
    if idle_f0_bb is None:
        raise RuntimeError(f"Empty frame 0 in {idle_path}")
    idle_sheet_ratio = float(idle_f0_bb[3] - idle_f0_bb[1]) / float(idle_sheet_h)

    print(f"\n=== Installing {char_name} ===")
    for anim, pattern in anim_patterns:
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
        save_anim_frames(out_dir, anim, canvases)
        widths = sorted({c.width for c in canvases})
        print(f"  {anim:<10s} ({len(canvases)} frames, W={widths}) <- {os.path.basename(raw_path)}")

    for src_anim, dst_anim in ALIAS_COPIES:
        copy_alias_anim(out_dir, src_anim, dst_anim)
        print(f"  alias {src_anim} -> {dst_anim}")


def main() -> None:
    for char_name, anim_patterns in CHARACTER_SETS.items():
        install_character(char_name, anim_patterns)


if __name__ == "__main__":
    main()
