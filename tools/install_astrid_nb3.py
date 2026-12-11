"""Install regenerated Nano Banana 3 native-alpha spritesheets for astrid & astrid_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\astrid"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

ASTRID_BASE_ANIMS: list[tuple[str, str]] = [
    ("idle", "*_760525e9.png"),
    ("walk", "*_926e1420.png"),
    ("crouch", "*_cbddb92a.png"),
    ("jump", "*_85fdefd1.png"),
    ("l1", "*_3849baf1.png"),
    ("l2", "*_e9d9cefb.png"),
    ("l3", "*_b2a33993.png"),
    ("heavy", "*_3c912596.png"),
    ("sweep", "*_b021587b.png"),
    ("air", "*_9c9dd6c7.png"),
    ("block", "*_90cdecc2.png"),
    ("hitstun", "*_598eccb1.png"),
    ("ko", "*_0892ed09.png"),
    ("espresso", "*_7b3ded97.png"),
    ("cast_sudo", "*_b25a2f3b.png"),
    ("throw", "*_4a3d866e.png"),
]

ASTRID_DOMAIN_ANIMS: list[tuple[str, str]] = [
    ("idle", "*_7e079ccf.png"),
    ("walk", "*_84621260.png"),
    ("crouch", "*_44e95d31.png"),
    ("jump", "*_2224edee.png"),
    ("l1", "*_e2c14f67.png"),
    ("l2", "*_1573ee31.png"),
    ("l3", "*_a7921fc4.png"),
    ("heavy", "*_5316cae6.png"),
    ("sweep", "*_874ff151.png"),
    ("air", "*_76edf78b.png"),
    ("block", "*_73495b99.png"),
    ("hitstun", "*_6d9b8fe0.png"),
    ("ko", "*_5d7fcfef.png"),
    ("espresso", "*_f6d96f62.png"),
    ("cast_sudo", "*_b59345d2.png"),
    ("throw", "*_c517a1af.png"),
]


def resolve_raw_file(pattern: str) -> str:
    """Resolve a single raw NB3 spritesheet path inside SRC_DIR."""
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def install_form(form_dir: str, anim_map: list[tuple[str, str]]) -> None:
    """Extract, scale, and install all 16 animations + aliases for an Astrid form."""
    out_dir = os.path.join(CHARS_ROOT, form_dir)
    idle_path = resolve_raw_file(dict(anim_map)["idle"])
    idle_frames, idle_sheet_h = extract_sheet_native_alpha(idle_path, strip_back_wrap=False)
    idle_f0_bb = mask_bbox(core_body_mask(idle_frames[0]))
    if idle_f0_bb is None:
        raise RuntimeError(f"Empty frame 0 in {idle_path}")
    idle_sheet_ratio = float(idle_f0_bb[3] - idle_f0_bb[1]) / float(idle_sheet_h)

    print(f"\n=== Installing {form_dir} ===")
    for anim, pattern in anim_map:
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
    install_form("astrid", ASTRID_BASE_ANIMS)
    install_form("astrid_domain", ASTRID_DOMAIN_ANIMS)


if __name__ == "__main__":
    main()
