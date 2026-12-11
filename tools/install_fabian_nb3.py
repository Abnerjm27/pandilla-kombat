"""Install regenerated Nano Banana 3 native-alpha spritesheets for fabian and el_parcial l2.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\fabian"
PARCIAL_IDLE_RAW = (
    r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\parcial\Gemini_Generated_Image_l08qh9l08qh9l08q.png"
)
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

FABIAN_ANIMS: list[tuple[str, str]] = [
    ("idle", "Gemini_Generated_Image_l0g3fkl0g3fkl0g3.png"),
    ("walk", "Gemini_Generated_Image_b0kgwpb0kgwpb0kg.png"),
    ("crouch", "Gemini_Generated_Image_5btrag5btrag5btr.png"),
    ("jump", "Gemini_Generated_Image_9qvpdt9qvpdt9qvp.png"),
    ("l1", "Gemini_Generated_Image_rer6ngrer6ngrer6.png"),
    ("l2", "Gemini_Generated_Image_5ptbxe5ptbxe5ptb.png"),
    ("l3", "Gemini_Generated_Image_ycze3sycze3sycze.png"),
    ("heavy", "Gemini_Generated_Image_nlhnqynlhnqynlhn.png"),
    ("sweep", "Gemini_Generated_Image_d35ntyd35ntyd35n.png"),
    ("air", "Gemini_Generated_Image_amru9vamru9vamru.png"),
    ("block", "Gemini_Generated_Image_i5cw5hi5cw5hi5cw.png"),
    ("hitstun", "Gemini_Generated_Image_jsrsa3jsrsa3jsrs.png"),
    ("ko", "Gemini_Generated_Image_tx1d81tx1d81tx1d.png"),
    ("espresso", "Gemini_Generated_Image_oukdipoukdipoukd.png"),
    ("cast_sudo", "Gemini_Generated_Image_fjhg7qfjhg7qfjhg.png"),
    ("throw", "Gemini_Generated_Image_s5r7r5s5r7r5s5r7.png"),
]


def resolve_raw_file(pattern: str) -> str:
    """Resolve a single raw NB3 spritesheet path inside SRC_DIR."""
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def install_fabian() -> None:
    """Extract, scale, and install all 16 animations + aliases for fabian Base."""
    out_dir = os.path.join(CHARS_ROOT, "fabian")
    idle_path = resolve_raw_file(dict(FABIAN_ANIMS)["idle"])
    idle_frames, idle_sheet_h = extract_sheet_native_alpha(idle_path, strip_back_wrap=False)
    idle_f0_bb = mask_bbox(core_body_mask(idle_frames[0]))
    if idle_f0_bb is None:
        raise RuntimeError(f"Empty frame 0 in {idle_path}")
    idle_sheet_ratio = float(idle_f0_bb[3] - idle_f0_bb[1]) / float(idle_sheet_h)

    print("\n=== Installing fabian ===")
    for anim, pattern in FABIAN_ANIMS:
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


def install_parcial_l2() -> None:
    """Extract, scale, and install parciall2.png into el_parcial/l2."""
    out_dir = os.path.join(CHARS_ROOT, "el_parcial")
    idle_frames, idle_sheet_h = extract_sheet_native_alpha(PARCIAL_IDLE_RAW, strip_back_wrap=False)
    idle_f0_bb = mask_bbox(core_body_mask(idle_frames[0]))
    if idle_f0_bb is None:
        raise RuntimeError(f"Empty frame 0 in {PARCIAL_IDLE_RAW}")
    idle_sheet_ratio = float(idle_f0_bb[3] - idle_f0_bb[1]) / float(idle_sheet_h)

    raw_l2 = resolve_raw_file("parciall2.png")
    frames, sheet_h = extract_sheet_native_alpha(raw_l2, strip_back_wrap=True)
    canvases, _ = fit_unclipped_frames(
        frames,
        "l2",
        target_stand_h=TARGET_STAND_H,
        anchor_mode="body_bot",
        idle_sheet_ratio=idle_sheet_ratio,
        sheet_h=sheet_h,
    )
    save_anim_frames(out_dir, "l2", canvases)
    widths = sorted({c.width for c in canvases})
    print(f"\n=== Installing el_parcial l2 ===\n  l2         ({len(canvases)} frames, W={widths}) <- {os.path.basename(raw_l2)}")


def main() -> None:
    install_fabian()
    install_parcial_l2()


if __name__ == "__main__":
    main()
