"""High-quality green-chroma extractor and scale normalizer for Juls Base idle + Abner Base HD.

Installs:
- assets/characters/juls/idle/ (uniform-scale 8 frames on #00FF00, bare fists, no magenta card)
- assets/characters/abner/ (15 regenerated HD anims + cast_code/coldbrew aliases; keeps existing crouch if absent)
"""

from __future__ import annotations

import argparse
import glob
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import install_el_parcial_v2 as epv2
import install_entrega_final_all as efa

RAW_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\regenerado"
OUT_JULS = os.path.join(efa.PROJECT_ROOT, "assets", "characters", "juls")
OUT_ABNER = os.path.join(efa.PROJECT_ROOT, "assets", "characters", "abner")

TARGET_JULS_STAND_H = 440.0
TARGET_ABNER_STAND_H = 444.0

ABNER_SHEETS: list[tuple[str, str, bool, str]] = [
    ("idle", "*d1a3b3fb.jpg", False, "floor"),
    ("walk", "*22dd5cf5.jpg", False, "floor"),
    ("jump", "*b57d2ccf.jpg", False, "air"),
    ("l1", "*5a8a8bf5.jpg", False, "floor"),
    ("l2", "*56c9914c.jpg", False, "floor"),
    ("l3", "*9433dcdf.jpg", False, "floor"),
    ("heavy", "*9aab6577.jpg", False, "floor"),
    ("sweep", "*e14bca62.jpg", False, "floor"),
    ("air", "*fe051c28.jpg", False, "air"),
    ("block", "*267b8963.jpg", False, "floor"),
    ("hitstun", "*20c432a5.jpg", False, "floor"),
    ("ko", "*64f6a0e8.jpg", False, "ko"),
    ("espresso", "*3ce0b210.jpg", False, "floor"),
    ("cast_sudo", "*5daa0fc7.jpg", False, "floor"),
    ("throw", "*e3734158.jpg", False, "floor"),
]


def _measure_chest_w(img: Image.Image) -> float:
    a = np.asarray(img.convert("RGBA"))[..., 3] > 20
    ys = np.where(a)[0]
    if len(ys) == 0:
        return 1.0
    h = int(ys.max() - ys.min() + 1)
    y0 = int(ys.min() + h * 0.25)
    y1 = max(y0 + 1, int(ys.min() + h * 0.45))
    tx = np.where(a[y0:y1, :])[1]
    return float(tx.max() - tx.min() + 1) if len(tx) else 1.0


def _install_matched_jump(jump_pat: str, idle_dir: str, out_root: str) -> None:
    """Scale all 8 jump frames with ONE uniform factor matching idle torso/chest width so Abner never looks larger mid-jump."""
    idle_paths = sorted(glob.glob(os.path.join(idle_dir, "*.png")))
    idle_chest_w = float(np.median([_measure_chest_w(Image.open(p)) for p in idle_paths]))

    raw_path = efa.resolve_raw(jump_pat, RAW_DIR)
    frames, _ = efa.extract_sheet_green_hq(raw_path)
    raw_chest_ws = [_measure_chest_w(fr) for fr in frames]
    raw_chest_med = float(np.median(raw_chest_ws))
    boxes = [fr.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox() for fr in frames]
    max_h = float(max((b[3] - b[1]) for b in boxes if b is not None))
    max_w = float(max((b[2] - b[0]) for b in boxes if b is not None))

    scale = min(idle_chest_w / max(1.0, raw_chest_med), 480.0 / max(1.0, max_h), 496.0 / max(1.0, max_w))
    out: list[Image.Image] = []
    for fr, bb in zip(frames, boxes):
        if bb is None:
            out.append(Image.new("RGBA", (512, 512), (0, 0, 0, 0)))
            continue
        cropped = fr.crop(bb)
        nw = max(1, int(round(cropped.width * scale)))
        nh = max(1, int(round(cropped.height * scale)))
        resized = efa.ucq.sharpen_rgba(cropped.resize((nw, nh), Image.Resampling.LANCZOS))
        w_out = max(512, nw + 16)
        canvas = Image.new("RGBA", (w_out, 512), (0, 0, 0, 0))
        ox = (w_out - nw) // 2
        oy = max(8, 488 - nh)
        canvas.alpha_composite(resized, (ox, oy))
        out.append(canvas)

    efa.save_anim_dir(out_root, "jump", out)
    print(f"  reinstalled body-matched jump -> {out_root}/jump (idle_chest_w={idle_chest_w:.1f}, scale={scale:.4f})")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--only-abner-jump", action="store_true")
    args = parser.parse_args()

    efa.RAW_V2_DIR = RAW_DIR
    epv2.RAW_DIR = RAW_DIR

    if args.only_abner_jump:
        _install_matched_jump("*b57d2ccf.jpg", os.path.join(OUT_ABNER, "idle"), OUT_ABNER)
        return

    # 1. Juls Base clean uniform idle
    epv2._install_uniform_idle("*d975f5c7.jpg", OUT_JULS, TARGET_JULS_STAND_H)

    # 2. Abner Base HD (15 anims + cast_code/coldbrew aliases, purging legacy jump_fwd/jump_back/win/blockstun)
    epv2._purge_legacy_dirs(OUT_ABNER)
    efa.install_character_v2(ABNER_SHEETS, OUT_ABNER, TARGET_ABNER_STAND_H)
    epv2._install_uniform_idle("*d1a3b3fb.jpg", OUT_ABNER, TARGET_ABNER_STAND_H)
    _install_matched_jump("*b57d2ccf.jpg", os.path.join(OUT_ABNER, "idle"), OUT_ABNER)
    print("Juls Base idle + Abner Base HD installation finished.")


if __name__ == "__main__":
    main()
