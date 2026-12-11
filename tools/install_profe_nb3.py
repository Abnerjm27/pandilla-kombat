"""Install regenerated Nano Banana 3 native-alpha spritesheets for profe and profe_domain.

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

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\cristian"
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")

CHARACTER_SETS: dict[str, list[tuple[str, str]]] = {
    "profe": [
        ("idle", "*2d238c25.png"),
        ("walk", "*a0ce67a7.png"),
        ("crouch", "*5e7dd552.png"),
        ("jump", "*093cc52c.png"),
        ("l1", "*5d13ebeb.png"),
        ("l2", "*syfwimsyfw.png"),
        ("l3", "*vo2r4kvo2r.png"),
        ("heavy", "*715bvm715b.png"),
        ("sweep", "*3bpjo43bpj.png"),
        ("air", "*6sat226sat.png"),
        ("block", "*ndequfndeq.png"),
        ("hitstun", "*ob9elpob9e.png"),
        ("ko", "*nkud33nkud.png"),
        ("espresso", "*a9eomna9eo.png"),
        ("cast_sudo", "*s40ikws40i.png"),
        ("throw", "*lmnarclmna.png"),
    ],
    "profe_domain": [
        ("idle", "*tpxhe3tpxh.png"),
        ("walk", "*ujap2mujap.png"),
        ("crouch", "*fu94mofu94.png"),
        ("jump", "*yea6xyyea6.png"),
        ("l1", "*3bpb5w3bpb.png"),
        ("l2", "*6otrs56otr.png"),
        ("l3", "*jqrnz7jqrn.png"),
        ("heavy", "*l2f3kll2f3.png"),
        ("sweep", "*xp6vytxp6v.png"),
        ("air", "*fqvfttfqvf.png"),
        ("block", "*hrz6xvhrz6.png"),
        ("hitstun", "*13ujkk13uj.png"),
        ("ko", "*rjx0arrjx0.png"),
        ("espresso", "*ebm7mcebm7.png"),
        ("cast_sudo", "*a4nxcya4nx.png"),
        ("throw", "*n6z8rdn6z8.png"),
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
