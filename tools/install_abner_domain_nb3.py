"""Install regenerated Nano Banana 3 native-alpha spritesheets for abner_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\abner domain"
OUT_DIR = os.path.join(PROJECT_ROOT, "assets", "characters", "abner_domain")

ANIM_PATTERNS: list[tuple[str, str]] = [
    ("idle", "*_eebde662.png"),
    ("walk", "*_8cd8ebaf.png"),
    ("crouch", "*_463f81ea.png"),
    ("jump", "*_12df3aa0.png"),
    ("l1", "*_40db4ca2.png"),
    ("l2", "*_5aa970d5.png"),
    ("l3", "*_5bbf1ec5.png"),
    ("heavy", "*_d6d75e5b.png"),
    ("sweep", "*_a1e3a0a0.png"),
    ("air", "*_efe3930f.png"),
    ("block", "*_6ced7859.png"),
    ("hitstun", "*_ec4c642c.png"),
    ("ko", "*_613f3915.png"),
    ("espresso", "*_4a6e8cb2.png"),
    ("cast_sudo", "*_72139454.png"),
    ("throw", "*_7e3c0004.png"),
]


def resolve_raw_file(pattern: str) -> str:
    """Resolve a single raw NB3 spritesheet path inside SRC_DIR."""
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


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
        anchor_mode = "full_bot" if (anim in FULL_BOT_ANIMS or anim == "espresso") else "body_bot"
        canvases, _ = fit_unclipped_frames(
            frames,
            anim,
            target_stand_h=TARGET_STAND_H,
            anchor_mode=anchor_mode,
            idle_sheet_ratio=idle_sheet_ratio,
            sheet_h=sheet_h,
        )
        save_anim_frames(OUT_DIR, anim, canvases)
        widths = sorted({c.width for c in canvases})
        print(f"Installed {anim:<10s} ({len(canvases)} frames, W={widths}) <- {os.path.basename(raw_path)}")

    for src_anim, dst_anim in ALIAS_COPIES:
        copy_alias_anim(OUT_DIR, src_anim, dst_anim)
        print(f"Copied alias {src_anim} -> {dst_anim}")


if __name__ == "__main__":
    main()
