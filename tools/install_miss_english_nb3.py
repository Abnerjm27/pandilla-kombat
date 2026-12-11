"""Install regenerated Nano Banana 3 native-alpha spritesheets for miss_english and miss_english_domain.

Reuses native-alpha extraction from install_fabian_domain_nb3 and uniform
scaling/alignment from upgrade_character_quality (BASELINE=488, TARGET_STAND_H=445).
"""

from __future__ import annotations

import glob
import os
import sys

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(PROJECT_ROOT, "tools"))

from install_fabian_domain_nb3 import ALIAS_COPIES, TARGET_STAND_H, extract_sheet_native_alpha
from install_wilson_nb3 import copy_alias_anim, save_anim_frames
from upgrade_character_quality import (
    FULL_BOT_ANIMS,
    core_body_mask,
    fit_unclipped_frames,
    mask_bbox,
)

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\miss english"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

CHARACTER_SETS: dict[str, list[tuple[str, str]]] = {
    "miss_english": [
        ("idle", "*5694e7a0_2K.png"),
        ("walk", "*1a8f342e_2K.png"),
        ("crouch", "*ac65189c_2K.png"),
        ("jump", "*e24cfefa.png"),
        ("l1", "*5cd1adfd.png"),
        ("l2", "*f7afb674.png"),
        ("l3", "*149e44a5.png"),
        ("heavy", "*5af7e398.png"),
        ("sweep", "*60a19172.png"),
        ("air", "*1d55aaaf.png"),
        ("block", "*f289f0f8.png"),
        ("hitstun", "*4b193681.png"),
        ("ko", "*8c39bc9c.png"),
        ("espresso", "*8b480f32.png"),
        ("cast_sudo", "*797669da.png"),
        ("throw", "*e61eaf74.png"),
    ],
    "miss_english_domain": [
        ("idle", "*14234eaf.png"),
        ("walk", "*6433fb2b.png"),
        ("crouch", "*be33c852.png"),
        ("jump", "*9949c907.png"),
        ("l1", "*2d98fcd3.png"),
        ("l2", "*7ee4361d.png"),
        ("l3", "*fea2cbf0.png"),
        ("heavy", "*d7145f33.png"),
        ("sweep", "*6a2d43af.png"),
        ("air", "*d0e615fa.png"),
        ("block", "*bfb8d3a4.png"),
        ("hitstun", "*db30895d.png"),
        ("ko", "*aab87017.png"),
        ("espresso", "*f37d674b.png"),
        ("cast_sudo", "*8987630f.png"),
        ("throw", "*e91b8abd.png"),
    ],
}


def resolve_raw_file(pattern: str) -> str:
    """Resolve a single raw NB3 spritesheet path inside SRC_DIR."""
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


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
