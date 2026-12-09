"""Extractor, scale-normalizer, and video converter for El Parcial v2 (bare-handed Base + Domain).

Installs:
- assets/characters/el_parcial/ (16 canonical anims + cast_code/coldbrew aliases)
- assets/characters/el_parcial_domain/ (16 canonical anims + cast_code/coldbrew aliases)
- assets/intros/el_parcial/intro.ogv
- assets/domains/el_parcial/domain.ogv
- assets/fatalities/el_parcial/fatality.ogv & fatality_domain.ogv
"""

from __future__ import annotations

import argparse
import os
import shutil
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import install_entrega_final_all as efa

RAW_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\nuevo parcial"
OUT_BASE = os.path.join(efa.PROJECT_ROOT, "assets", "characters", "el_parcial")
OUT_DOMAIN = os.path.join(efa.PROJECT_ROOT, "assets", "characters", "el_parcial_domain")

TARGET_BASE_STAND_H = 444.0
TARGET_DOM_STAND_H = 448.0

BASE_SHEETS_V2: list[tuple[str, str, bool, str]] = [
    ("idle", "*e1ecf00a.jpg", False, "floor"),
    ("walk", "*ccacaa43.jpg", False, "floor"),
    ("crouch", "*7daa6678.jpg", False, "floor"),
    ("jump", "*9c8a9175.jpg", False, "air"),
    ("l1", "*0478a94c.jpg", False, "floor"),
    ("l2", "*355fe140.jpg", False, "floor"),
    ("l3", "*f04405af.jpg", False, "floor"),
    ("heavy", "*5f922343.jpg", False, "floor"),
    ("sweep", "*4340fdc2.jpg", False, "floor"),
    ("air", "*d479ca4d.jpg", False, "air"),
    ("block", "*50640cdf.jpg", False, "floor"),
    ("hitstun", "*5c7ca317.jpg", False, "floor"),
    ("ko", "*e0412347.jpg", False, "ko"),
    ("espresso", "*8013f213.jpg", False, "floor"),
    ("cast_sudo", "*bd761a0e.jpg", False, "floor"),
    ("throw", "*e2837b94.jpg", False, "floor"),
]

DOMAIN_SHEETS_V2: list[tuple[str, str, bool, str]] = [
    ("idle", "*59ab6a54.jpg", False, "floor"),
    ("walk", "*7785f8e5.jpg", False, "floor"),
    ("crouch", "*0b79085b.jpg", False, "floor"),
    ("jump", "*13a34f5d.jpg", False, "air"),
    ("l1", "*d2e1b2de.jpg", False, "floor"),
    ("l2", "*afa1edda.jpg", False, "floor"),
    ("l3", "*94c9cea8.jpg", False, "floor"),
    ("heavy", "*7ba8b54d.jpg", False, "floor"),
    ("sweep", "*7f57df38.jpg", False, "floor"),
    ("air", "*a48b5b8f.jpg", False, "air"),
    ("block", "*8ad627cd.jpg", False, "floor"),
    ("hitstun", "*9c016657.jpg", False, "floor"),
    ("ko", "*ea689399.jpg", False, "ko"),
    ("espresso", "*15e64421.jpg", False, "floor"),
    ("cast_sudo", "*74147c5b.jpg", False, "floor"),
    ("throw", "*beb2045a.jpg", False, "floor"),
]

VIDEO_MAP_V2: list[tuple[str, str]] = [
    ("*91ffb8a9_1080p.mp4", os.path.join(efa.PROJECT_ROOT, "assets", "intros", "el_parcial", "intro.ogv")),
    ("*a944bdd2_1080p.mp4", os.path.join(efa.PROJECT_ROOT, "assets", "domains", "el_parcial", "domain.ogv")),
    ("*08fc268d_1080p.mp4", os.path.join(efa.PROJECT_ROOT, "assets", "fatalities", "el_parcial", "fatality.ogv")),
    ("*9115d731_1080p.mp4", os.path.join(efa.PROJECT_ROOT, "assets", "fatalities", "el_parcial", "fatality_domain.ogv")),
]


def _fit_idle_uniform_scale(frames: list[Image.Image], target_stand_h: float) -> list[Image.Image]:
    """Scale all 8 idle frames with ONE uniform factor anchored to idle_00 height so chest width never breathes/zooms."""
    boxes: list[tuple[int, int, int, int] | None] = [
        fr.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox() for fr in frames
    ]
    hs = [(b[3] - b[1]) for b in boxes if b is not None]
    h0 = float(hs[0]) if hs else float(target_stand_h)
    max_h = float(max(hs)) if hs else h0
    # Match idle_00 to target_stand_h while guaranteeing >= 6 px top headroom on the tallest bounce frame
    scale = min(target_stand_h / max(1.0, h0), 482.0 / max(1.0, max_h))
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
        oy = max(4, 488 - nh)
        canvas.alpha_composite(resized, (ox, oy))
        out.append(canvas)
    return out


def _install_uniform_idle(idle_pat: str, out_root: str, target_stand_h: float) -> None:
    raw_path = efa.resolve_raw(idle_pat, RAW_DIR)
    frames, _ = efa.extract_sheet_green_hq(raw_path)
    fitted = _fit_idle_uniform_scale(frames, target_stand_h)
    efa.save_anim_dir(out_root, "idle", fitted)
    print(f"  reinstalled uniform idle -> {out_root}/idle ({len(fitted)} frames, scale anchored cleanly)")


def _purge_legacy_dirs(out_root: str) -> None:
    for legacy in ("jump_fwd", "jump_back", "win", "blockstun"):
        legacy_dir = os.path.join(out_root, legacy)
        if os.path.isdir(legacy_dir):
            shutil.rmtree(legacy_dir)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--skip-videos", action="store_true")
    parser.add_argument("--only-idle", action="store_true")
    args = parser.parse_args()

    efa.RAW_V2_DIR = RAW_DIR
    if args.only_idle:
        _install_uniform_idle(BASE_SHEETS_V2[0][1], OUT_BASE, TARGET_BASE_STAND_H)
        _install_uniform_idle(DOMAIN_SHEETS_V2[0][1], OUT_DOMAIN, TARGET_DOM_STAND_H)
        return
    _purge_legacy_dirs(OUT_BASE)
    _purge_legacy_dirs(OUT_DOMAIN)
    efa.install_character_v2(BASE_SHEETS_V2, OUT_BASE, TARGET_BASE_STAND_H)
    efa.install_character_v2(DOMAIN_SHEETS_V2, OUT_DOMAIN, TARGET_DOM_STAND_H)
    _install_uniform_idle(BASE_SHEETS_V2[0][1], OUT_BASE, TARGET_BASE_STAND_H)
    _install_uniform_idle(DOMAIN_SHEETS_V2[0][1], OUT_DOMAIN, TARGET_DOM_STAND_H)
    if not args.skip_videos:
        efa.convert_videos(VIDEO_MAP_V2, RAW_DIR)
    print("El Parcial v2 installation finished.")


if __name__ == "__main__":
    main()
