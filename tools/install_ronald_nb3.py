"""Install regenerated Nano Banana 3 native-alpha spritesheets for ronald & ronald_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\ronald"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

RONALD_BASE_ANIMS: list[tuple[str, str]] = [
    ("idle", "*_d8d41d0d.png"),
    ("walk", "*_9a045626.png"),
    ("crouch", "*_b079a3cc.png"),
    ("jump", "*_4452eb2b.png"),
    ("l1", "*_e9d5bbd0.png"),
    ("l2", "*_e9d5bbd0.png"),
    ("l3", "*_3e06f70f.png"),
    ("heavy", "*_a84e5949.png"),
    ("sweep", "*_9c298226.png"),
    ("air", "*_1395c907.png"),
    ("block", "*_fd899d9b.png"),
    ("hitstun", "*_0aab7780.png"),
    ("ko", "*_dd52e70b.png"),
    ("espresso", "*_fe1fccf1.png"),
    ("cast_sudo", "*_ca4236cc.png"),
    ("throw", "*_8b3347aa.png"),
]

RONALD_DOMAIN_ANIMS: list[tuple[str, str]] = [
    ("idle", "*_6637d7ba.png"),
    ("walk", "*_0c0ff87a.png"),
    ("crouch", "*_955da345.png"),
    ("jump", "*_80e2c9c3.png"),
    ("l1", "*_3b838981.png"),
    ("l2", "*_a895dfac.png"),
    ("l3", "*_62f63983.png"),
    ("heavy", "*_8dd0d0db.png"),
    ("sweep", "*_bd41f6c2.png"),
    ("air", "*_301af6fd.png"),
    ("block", "*_b54b7277.png"),
    ("hitstun", "*_31ed6e94.png"),
    ("ko", "*_069d38a1.png"),
    ("espresso", "*_3115d67e.png"),
    ("cast_sudo", "*_17b368a9.png"),
    ("throw", "*_40ed09d1.png"),
]


def resolve_raw_file(pattern: str) -> str:
    """Resolve a single raw NB3 spritesheet path inside SRC_DIR."""
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"No matching file for {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def install_form(form_dir: str, anim_map: list[tuple[str, str]]) -> None:
    """Extract, scale, and install all 16 animations + aliases for a Ronald form."""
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
    install_form("ronald", RONALD_BASE_ANIMS)
    install_form("ronald_domain", RONALD_DOMAIN_ANIMS)


if __name__ == "__main__":
    main()
