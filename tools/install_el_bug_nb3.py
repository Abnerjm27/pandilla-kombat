"""Install regenerated Nano Banana 3 native-alpha spritesheets for el_bug and el_bug_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\bug"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

CHARACTER_SETS: dict[str, list[tuple[str, str]]] = {
    "el_bug": [
        ("idle", "*49747fb0.png"),
        ("walk", "*f89640bb.png"),
        ("crouch", "*1cea0cc0.png"),
        ("jump", "*55e3b2a5.png"),
        ("l1", "*59592396.png"),
        ("l2", "*5cc5b9ea.png"),
        ("l3", "*680c2628.png"),
        ("heavy", "*72fda654.png"),
        ("sweep", "*faf3bf64.png"),
        ("air", "*870d09b2.png"),
        ("block", "*43ba0823.png"),
        ("hitstun", "*ba12eb23.png"),
        ("ko", "*f40379d7.png"),
        ("espresso", "*dad9f0ae.png"),
        ("cast_sudo", "*920546e2.png"),
        ("throw", "*95a3ed33.png"),
    ],
    "el_bug_domain": [
        ("idle", "*9b78e7a8.png"),
        ("walk", "*f95ce7e9.png"),
        ("crouch", "*48f2c8b1.png"),
        ("jump", "*ed94e000.png"),
        ("l1", "*29f99ce6.png"),
        ("l2", "*1ff05da2.png"),
        ("l3", "*df4af718.png"),
        ("heavy", "*4d9cb268.png"),
        ("sweep", "*8d249d60.png"),
        ("air", "*3e099056.png"),
        ("block", "*30d3ea81.png"),
        ("hitstun", "*52d7f425.png"),
        ("ko", "*de3a9510.png"),
        ("espresso", "*495cfae2.png"),
        ("cast_sudo", "*9388041f.png"),
        ("throw", "*51f94b99.png"),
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
