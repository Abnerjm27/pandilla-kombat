"""Install regenerated Nano Banana 3 native-alpha spritesheets for miguel & miguel_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\miguel"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

MIGUEL_BASE_ANIMS: list[tuple[str, str]] = [
    ("idle", "*_44881bb7.png"),
    ("walk", "*_7de96675.png"),
    ("crouch", "*_1ed9cdc2.png"),
    ("jump", "*_3dc81135.png"),
    ("l1", "*_de35315d.png"),
    ("l2", "*_14056758.png"),
    ("l3", "*_19c59713.png"),
    ("heavy", "*_9dbb86c4.png"),
    ("sweep", "*_055b38ca.png"),
    ("air", "*_e110bc32.png"),
    ("block", "*_bff83c21.png"),
    ("hitstun", "*_f45b29c8.png"),
    ("ko", "*_e7433209.png"),
    ("espresso", "*_0c63be26.png"),
    ("cast_sudo", "*_22619b5e.png"),
    ("throw", "*_f19d1808.png"),
]

MIGUEL_DOMAIN_ANIMS: list[tuple[str, str]] = [
    ("idle", "*_63f56871.png"),
    ("walk", "*_a08be64a.png"),
    ("crouch", "*_5443338c.png"),
    ("jump", "*_f4094e0e.png"),
    ("l1", "*_666c67f1.png"),
    ("l2", "*_1cc3af38.png"),
    ("l3", "*_9b0357d4.png"),
    ("heavy", "*_4100b344.png"),
    ("sweep", "*_a31415b5.png"),
    ("air", "*_7f737800.png"),
    ("block", "*_cfd00bd9.png"),
    ("hitstun", "*_667b410f.png"),
    ("ko", "*_517b7c06.png"),
    ("espresso", "*_e0c8e120.png"),
    ("cast_sudo", "*_10c899a4.png"),
    ("throw", "*_13a0cfab.png"),
]


def resolve_raw_file(pattern: str) -> str:
    """Resolve a single raw NB3 spritesheet path inside SRC_DIR."""
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def install_form(form_dir: str, anim_map: list[tuple[str, str]]) -> None:
    """Extract, scale, and install all 16 animations + aliases for a Miguel form."""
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
    install_form("miguel", MIGUEL_BASE_ANIMS)
    install_form("miguel_domain", MIGUEL_DOMAIN_ANIMS)


if __name__ == "__main__":
    main()
