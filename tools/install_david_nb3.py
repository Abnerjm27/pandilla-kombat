"""Install regenerated Nano Banana 3 native-alpha spritesheets for david and david_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\david"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

CHARACTER_SETS: dict[str, list[tuple[str, str]]] = {
    "david": [
        ("idle", "*_b4807319_2K.png"),
        ("walk", "*_766bf90b_2K.png"),
        ("crouch", "*_f543043a_2K.png"),
        ("jump", "*_62e26be7_2K.png"),
        ("l1", "*_9c88ba93_2K.png"),
        ("l2", "*_a5d1a84d_2K.png"),
        ("l3", "*_ed98d093_2K.png"),
        ("heavy", "*_e7a0d68b_2K.png"),
        ("sweep", "*_4b3c4fb8_2K.png"),
        ("air", "*_e5c9089f_2K.png"),
        ("block", "*_ccbf0944_2K.png"),
        ("hitstun", "*_e6d576af_2K.png"),
        ("ko", "*_0aeeaf15.png"),
        ("espresso", "*_5eecc1fa_2K.png"),
        ("cast_sudo", "*_aa213732_2K.png"),
        ("throw", "*_975ece31_2K.png"),
    ],
    "david_domain": [
        ("idle", "Gemini_Generated_Image_aoazjaoazjaoazja.png"),
        ("walk", "Gemini_Generated_Image_xdtyq7xdtyq7xdty.png"),
        ("crouch", "*_a5e4ff15_2K.png"),
        ("jump", "Gemini_Generated_Image_dmqnsqdmqnsqdmqn.png"),
        ("l1", "Gemini_Generated_Image_g3x16hg3x16hg3x1.png"),
        ("l2", "*_6c0e81e5_2K.png"),
        ("l3", "Gemini_Generated_Image_3jcf9z3jcf9z3jcf.png"),
        ("heavy", "Gemini_Generated_Image_bycungbycungbycu.png"),
        ("sweep", "Gemini_Generated_Image_juyjzbjuyjzbjuyj.png"),
        ("block", "Gemini_Generated_Image_hizklahizklahizk.png"),
        ("hitstun", "Gemini_Generated_Image_idobtpidobtpidob.png"),
        ("ko", "Gemini_Generated_Image_fly7elfly7elfly7.png"),
        ("espresso", "Gemini_Generated_Image_eqr307eqr307eqr3.png"),
        ("cast_sudo", "Gemini_Generated_Image_o4m3ito4m3ito4m3.png"),
        ("throw", "Gemini_Generated_Image_azza6lazza6lazza.png"),
    ],
}


def resolve_raw_file(pattern: str) -> str:
    """Resolve a single raw NB3 spritesheet path inside SRC_DIR."""
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def install_character(char_name: str, anim_patterns: list[tuple[str, str]]) -> None:
    """Extract, scale, and install animations + aliases for one character form."""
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
