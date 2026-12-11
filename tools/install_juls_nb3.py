"""Install regenerated Nano Banana 3 native-alpha spritesheets for juls and juls_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\juls"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

CHARACTER_SETS: dict[str, list[tuple[str, str]]] = {
    "juls": [
        ("idle", "*_006d227a.png"),
        ("walk", "*_eb870dff.png"),
        ("crouch", "*_d80e3fbf.png"),
        ("jump", "*_9bf66b78.png"),
        ("l1", "*_28b93d06.png"),
        ("l2", "*_a544efd1.png"),
        ("l3", "*_f810892e.png"),
        ("heavy", "*_7a21c6c7.png"),
        ("sweep", "*_beb87d79.png"),
        ("air", "*_a5d35f61.png"),
        ("block", "*_7b529262.png"),
        ("hitstun", "*_249c563c.png"),
        ("ko", "*_0e47887f.png"),
        ("espresso", "*_d1c5e2c4.png"),
        ("cast_sudo", "*_bde33891.png"),
        ("throw", "*_2f2825d9.png"),
    ],
    "juls_domain": [
        ("idle", "*_5b96aea7.png"),
        ("walk", "*_61fd1775.png"),
        ("crouch", "*_e0512938.png"),
        ("jump", "*_a805029c.png"),
        ("l1", "*_405dc56f.png"),
        ("l2", "*_d70e0917.png"),
        ("l3", "*_15632507.png"),
        ("heavy", "*_48ce2937.png"),
        ("sweep", "*_fb087571.png"),
        ("air", "*_e69b2027.png"),
        ("block", "*_91c1da7b.png"),
        ("hitstun", "*_2ff80c4f.png"),
        ("ko", "*_690eb85d.png"),
        ("espresso", "*_ba11ab5e.png"),
        ("cast_sudo", "*_4ba73a1b.png"),
        ("throw", "*_96706f8b.png"),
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
