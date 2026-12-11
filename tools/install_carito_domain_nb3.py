"""Install regenerated Nano Banana 3 native-alpha spritesheets for carito_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\caritodomain"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

CARITO_DOMAIN_ANIMS: list[tuple[str, str]] = [
    ("idle", "*739ca25b.png"),
    ("walk", "*18808818.png"),
    ("crouch", "*fe27a13f.png"),
    ("jump", "*c5a48412.png"),
    ("l1", "*4c2d5f05.png"),
    ("l2", "*07d58bc9.png"),
    ("l3", "*2b78ecc6.png"),
    ("heavy", "*4decedab.png"),
    ("sweep", "*7d84c787.png"),
    ("air", "*b3147603.png"),
    ("block", "*3ad1af30.png"),
    ("hitstun", "*1758adb3.png"),
    ("ko", "*c86f0c52.png"),
    ("espresso", "*349dd124.png"),
    ("cast_sudo", "*6bff9769.png"),
    ("throw", "*391b7a6f.png"),
]


def resolve_raw_file(pattern: str) -> str:
    """Resolve a single raw NB3 spritesheet path inside SRC_DIR."""
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def install_carito_domain() -> None:
    """Extract, scale, and install all 16 animations + aliases for carito_domain."""
    out_dir = os.path.join(CHARS_ROOT, "carito_domain")
    idle_path = resolve_raw_file(dict(CARITO_DOMAIN_ANIMS)["idle"])
    idle_frames, idle_sheet_h = extract_sheet_native_alpha(idle_path, strip_back_wrap=False)
    idle_f0_bb = mask_bbox(core_body_mask(idle_frames[0]))
    if idle_f0_bb is None:
        raise RuntimeError(f"Empty frame 0 in {idle_path}")
    idle_sheet_ratio = float(idle_f0_bb[3] - idle_f0_bb[1]) / float(idle_sheet_h)

    print("\n=== Installing carito_domain ===")
    for anim, pattern in CARITO_DOMAIN_ANIMS:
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
    install_carito_domain()


if __name__ == "__main__":
    main()
