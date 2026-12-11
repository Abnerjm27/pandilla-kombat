"""Install regenerated Nano Banana 3 native-alpha spritesheets for entrega_final and entrega_final_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\entregafinal"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

CHARACTER_SETS: dict[str, list[tuple[str, str]]] = {
    "entrega_final": [
        ("idle", "*3cfada22.png"),
        ("walk", "*8456f7ff.png"),
        ("crouch", "*8f2046b2.png"),
        ("jump", "*3dde8257.png"),
        ("l1", "*779e3d20.png"),
        ("l2", "*1220b01a.png"),
        ("l3", "*89ee1a05.png"),
        ("heavy", "*b5ec71f0.png"),
        ("sweep", "*5518ca1e.png"),
        ("air", "*366f049c.png"),
        ("block", "*5ce447bd.png"),
        ("hitstun", "*1507764f.png"),
        ("ko", "*b2133323.png"),
        ("espresso", "*d3fd55f6.png"),
        ("cast_sudo", "*34f44f93.png"),
        ("throw", "*070cce36.png"),
    ],
    "entrega_final_domain": [
        ("idle", "*c39bfe2b.png"),
        ("walk", "*70f63e3f.png"),
        ("crouch", "*0c91ab98.png"),
        ("jump", "*9e74fd3c.png"),
        ("l1", "*006e43c5.png"),
        ("l2", "*3bb2e411.png"),
        ("l3", "*493020cb.png"),
        ("heavy", "*34e2e4f8.png"),
        ("sweep", "*794cff85.png"),
        ("air", "*3534880d.png"),
        ("block", "*2fb13ffa.png"),
        ("hitstun", "*50865953.png"),
        ("ko", "*6ac09a8e_2K.png"),
        ("espresso", "*ecf854b1_2K.png"),
        ("cast_sudo", "*opweynopwe*.png"),
        ("throw", "*n7d2nwn7d2*.png"),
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
