"""Install regenerated Nano Banana 3 native-alpha spritesheets for el_parcial and el_parcial_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\parcial"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

CHARACTER_SETS: dict[str, list[tuple[str, str]]] = {
    "el_parcial": [
        ("idle", "Gemini_Generated_Image_l08qh9l08qh9l08q.png"),
        ("walk", "Gemini_Generated_Image_34vnby34vnby34vn.png"),
        ("crouch", "Gemini_Generated_Image_ffp0pqffp0pqffp0.png"),
        ("jump", "Gemini_Generated_Image_vd8f5svd8f5svd8f.png"),
        ("l1", "Gemini_Generated_Image_aygv9oaygv9oaygv.png"),
        ("l3", "Gemini_Generated_Image_vy2gi2vy2gi2vy2g.png"),
        ("heavy", "Gemini_Generated_Image_21qtf21qtf21qtf2.png"),
        ("sweep", "Gemini_Generated_Image_xxm83txxm83txxm8.png"),
        ("air", "Gemini_Generated_Image_do7jxjdo7jxjdo7j.png"),
        ("block", "Gemini_Generated_Image_12c16k12c16k12c1.png"),
        ("hitstun", "Gemini_Generated_Image_5kjbqs5kjbqs5kjb.png"),
        ("ko", "Gemini_Generated_Image_st0lgyst0lgyst0l.png"),
        ("espresso", "Gemini_Generated_Image_3q0xek3q0xek3q0x.png"),
        ("cast_sudo", "Gemini_Generated_Image_f0ml53f0ml53f0ml.png"),
        ("throw", "Gemini_Generated_Image_g5edpqg5edpqg5ed.png"),
    ],
    "el_parcial_domain": [
        ("idle", "Gemini_Generated_Image_1xm2r81xm2r81xm2.png"),
        ("walk", "Gemini_Generated_Image_cqhm7bcqhm7bcqhm.png"),
        ("crouch", "Gemini_Generated_Image_x60ivnx60ivnx60i.png"),
        ("jump", "Gemini_Generated_Image_d3cnrtd3cnrtd3cn.png"),
        ("l1", "Gemini_Generated_Image_156fpg156fpg156f.png"),
        ("l2", "Gemini_Generated_Image_f1dntwf1dntwf1dn.png"),
        ("l3", "Gemini_Generated_Image_cggfk8cggfk8cggf.png"),
        ("heavy", "Gemini_Generated_Image_8lfj2w8lfj2w8lfj.png"),
        ("sweep", "Gemini_Generated_Image_xyc4rbxyc4rbxyc4.png"),
        ("air", "Gemini_Generated_Image_1b7pp51b7pp51b7p.png"),
        ("block", "Gemini_Generated_Image_r06kmfr06kmfr06k.png"),
        ("hitstun", "Gemini_Generated_Image_tfi56qtfi56qtfi5.png"),
        ("ko", "Gemini_Generated_Image_4uuq194uuq194uuq.png"),
        ("espresso", "Gemini_Generated_Image_31msy131msy131ms.png"),
        ("cast_sudo", "Gemini_Generated_Image_ctducdctducdctdu.png"),
        ("throw", "Gemini_Generated_Image_u9m8qmu9m8qmu9m8.png"),
    ],
}


def resolve_raw_file(pattern: str) -> str:
    """Resolve a single raw NB3 spritesheet path inside SRC_DIR."""
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def install_character(char_name: str, anim_patterns: list[tuple[str, str]]) -> None:
    """Extract, scale, and install all animations + aliases for one character form."""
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
