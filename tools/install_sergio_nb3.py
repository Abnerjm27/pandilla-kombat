"""Install regenerated Nano Banana 3 native-alpha spritesheets for sergio & sergio_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\sergio"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

SERGIO_BASE_ANIMS: list[tuple[str, str]] = [
    ("idle", "*_18d2c5d7.png"),
    ("walk", "*_29cbc16b.png"),
    ("crouch", "*_87104234.png"),
    ("jump", "*_1ca2e3cf.png"),
    ("l1", "*_0cd5c9b0.png"),
    ("l2", "*_0be9313a.png"),
    ("l3", "*_f1d5d4db.png"),
    ("heavy", "*_412015eb.png"),
    ("sweep", "*_0ee10735.png"),
    ("air", "*_cd771d85.png"),
    ("block", "*_e56017c9.png"),
    ("hitstun", "*_ddf43b5a.png"),
    ("ko", "*_511a0da3.png"),
    ("espresso", "*_655ab825.png"),
    ("cast_sudo", "*_3395f306.png"),
    ("throw", "*_871d66d2.png"),
]

SERGIO_DOMAIN_ANIMS: list[tuple[str, str]] = [
    ("idle", "*_ba24a176.png"),
    ("walk", "*_5ecd3e44.png"),
    ("crouch", "*_e3803a5a.png"),
    ("jump", "*_863a14f1.png"),
    ("l1", "*_19abc33b.png"),
    ("l2", "*_d53ff102.png"),
    ("l3", "*_1329138f.png"),
    ("heavy", "*_bb908047.png"),
    ("sweep", "*_068803ab.png"),
    ("air", "*_d6ab0b6f.png"),
    ("block", "*_fd05d4af.png"),
    ("hitstun", "*_b39b013a.png"),
    ("ko", "*_bae34535.png"),
    ("espresso", "*_be258baa.png"),
    ("cast_sudo", "*_0db5076a.png"),
    ("throw", "*_65b911b1.png"),
]


def resolve_raw_file(pattern: str) -> str:
    """Resolve a single raw NB3 spritesheet path inside SRC_DIR."""
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def install_form(form_dir: str, anim_map: list[tuple[str, str]]) -> None:
    """Extract, scale, and install all 16 animations + aliases for a Sergio form."""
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
    install_form("sergio", SERGIO_BASE_ANIMS)
    install_form("sergio_domain", SERGIO_DOMAIN_ANIMS)


if __name__ == "__main__":
    main()
