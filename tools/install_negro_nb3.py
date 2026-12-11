"""Install regenerated Nano Banana 3 native-alpha spritesheets for negro and negro_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\negro"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

CHARACTER_SETS: dict[str, list[tuple[str, str]]] = {
    "negro": [
        ("idle", "Gemini_Generated_Image_3o9pj13o9pj13o9p.png"),
        ("walk", "Gemini_Generated_Image_o6hctpo6hctpo6hc.png"),
        ("crouch", "Gemini_Generated_Image_51i4kz51i4kz51i4.png"),
        ("jump", "Gemini_Generated_Image_v717chv717chv717.png"),
        ("l1", "Gemini_Generated_Image_i4myfwi4myfwi4my.png"),
        ("l2", "Gemini_Generated_Image_v877rjv877rjv877.png"),
        ("l3", "Gemini_Generated_Image_jsu5bgjsu5bgjsu5.png"),
        ("heavy", "Gemini_Generated_Image_7lf8lp7lf8lp7lf8.png"),
        ("sweep", "Gemini_Generated_Image_zdz7dgzdz7dgzdz7.png"),
        ("air", "Gemini_Generated_Image_ad2d0tad2d0tad2d.png"),
        ("block", "Gemini_Generated_Image_nkoi94nkoi94nkoi.png"),
        ("hitstun", "Gemini_Generated_Image_mw9f4hmw9f4hmw9f.png"),
        ("ko", "Gemini_Generated_Image_u4yl7nu4yl7nu4yl.png"),
        ("espresso", "Gemini_Generated_Image_9ve1eo9ve1eo9ve1.png"),
        ("cast_sudo", "Gemini_Generated_Image_ozrx5ozrx5ozrx5o.png"),
        ("throw", "Gemini_Generated_Image_4ost4t4ost4t4ost.png"),
    ],
    "negro_domain": [
        ("idle", "Gemini_Generated_Image_qy8tbvqy8tbvqy8t.png"),
        ("walk", "Gemini_Generated_Image_nz9ts6nz9ts6nz9t.png"),
        ("crouch", "Gemini_Generated_Image_xddsyyxddsyyxdds.png"),
        ("jump", "Gemini_Generated_Image_7fj27g7fj27g7fj2.png"),
        ("l1", "Gemini_Generated_Image_c9lxbvc9lxbvc9lx.png"),
        ("l2", "Gemini_Generated_Image_snruw8snruw8snru.png"),
        ("l3", "Gemini_Generated_Image_ngwrxungwrxungwr.png"),
        ("heavy", "Gemini_Generated_Image_b0p2azb0p2azb0p2.png"),
        ("sweep", "Gemini_Generated_Image_fgj5pjfgj5pjfgj5.png"),
        ("air", "Gemini_Generated_Image_lw21fllw21fllw21.png"),
        ("block", "Gemini_Generated_Image_v4zzv4zzv4zzv4zz.png"),
        ("hitstun", "Gemini_Generated_Image_3pty5p3pty5p3pty.png"),
        ("ko", "Gemini_Generated_Image_1sbsg11sbsg11sbs.png"),
        ("espresso", "Gemini_Generated_Image_qxpad9qxpad9qxpa.png"),
        ("cast_sudo", "Gemini_Generated_Image_jknuyyjknuyyjknu.png"),
        ("throw", "Gemini_Generated_Image_mr8ew3mr8ew3mr8e.png"),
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
