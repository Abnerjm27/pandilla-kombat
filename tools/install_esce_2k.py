"""Install 4 fixed interior far.png layers, el_parcial_domain/far.png, and 13 2K Story stages."""

from __future__ import annotations

import glob
import os
import shutil
import sys

from PIL import Image

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(PROJECT_ROOT, "tools"))

from install_stages_2k import measure_alpha_bounds, measure_floor_top_frac

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\esce"
STAGES_ROOT = os.path.join(PROJECT_ROOT, "assets", "stages")

ESCE_MAP: dict[str, dict[str, str]] = {
    "el_parcial_domain": {"far": "*x28km7*.png"},
    "carito_cafe": {"far": "*x07m4f*.png"},
    "profe_lab": {"far": "*dzgle6*.png"},
    "cetina_cantina": {"far": "*yjqo0c*.png"},
    "ronald_studio": {"far": "*j8lw85*.png"},
    "story_abner_cap1": {"far": "*gkm784*.png", "mid": "*vkz4zg*.png", "floor": "*h7dord*.png"},
    "story_abner_cap2": {"sky": "*xmmyup*.*", "far": "*v7gopx*.png", "mid": "*vm14o7*.png", "floor": "*ia1u01*.png"},
    "story_abner_cap3": {"sky": "*hmgbcm*.*", "far": "*g7am4y*.png", "mid": "*3g0jf0*.png", "floor": "*dlli5i*.png"},
    "story_abner_cap4": {"sky": "*8dcxa4*.*", "far": "*gbscyn*.png", "mid": "*v1loeb*.png", "floor": "*p3j7oh*.png"},
    "story_abner_cap5": {"sky": "*oq4xqq*.*", "far": "*46su64*.png", "mid": "*8yw5vf*.png", "floor": "*hmdgxn*.png"},
    "story_abner_cap6": {"sky": "*b1qoio*.*", "far": "*x3l2mx*.png", "mid": "*4e89gg*.png", "floor": "*kp349d*.png"},
    "story_abner_cap7": {"sky": "*h6ddol*.*", "far": "*pig93y*.png", "mid": "*sfhodg*.png", "floor": "*g3q80h*.png"},
    "story_abner_cap8": {"sky": "*2viyjc*.*", "far": "*wcvg21*.png", "mid": "*un1ekk*.png", "floor": "*f1ax1t*.png"},
    "story_abner_cap9": {"sky": "*5mxbg8*.*", "far": "*e3ksq2*.png", "mid": "*m39m3a*.png", "floor": "*t35tpb*.png"},
    "story_abner_cap10": {"sky": "*z2usmq*.*", "mid": "*gm8ego*.png", "floor": "*g579bt*.png"},
    "story_abner_cap11": {"sky": "*87pkiu*.*", "far": "*nlgg45*.png", "mid": "*6ayazk*.png", "floor": "*eo43yp*.png"},
    "story_abner_cap12": {"sky": "*ek1bk4*.*", "mid": "*ulyt5a*.png", "floor": "*jxb6rs*.png"},
    "story_abner_p2_entrega": {"sky": "*2gtyj6*.*", "far": "*ed4xi3*.png", "mid": "*ldlcoc*.png", "floor": "*m8vcyp*.png"},
}


def resolve(pattern: str) -> str:
    matches = sorted(glob.glob(os.path.join(SRC_DIR, pattern)))
    if not matches:
        raise FileNotFoundError(f"Missing {pattern!r} in {SRC_DIR!r}")
    return matches[0]


def main() -> None:
    floor_fracts: dict[str, float] = {}
    mid_bounds: dict[str, list[float]] = {}
    far_bounds: dict[str, list[float]] = {}

    for stage_name, layers in ESCE_MAP.items():
        out_dir = os.path.join(STAGES_ROOT, stage_name)
        os.makedirs(out_dir, exist_ok=True)
        if stage_name.startswith("story_"):
            for stale in ("sky.png", "fg.png"):
                sp = os.path.join(out_dir, stale)
                if os.path.exists(sp):
                    os.remove(sp)

        for layer, pat in layers.items():
            src_path = resolve(pat)
            if layer == "sky":
                dst = os.path.join(out_dir, "sky.jpg")
                if src_path.lower().endswith((".jpg", ".jpeg")):
                    shutil.copy2(src_path, dst)
                else:
                    Image.open(src_path).convert("RGB").save(dst, "JPEG", quality=94)
            else:
                dst = os.path.join(out_dir, f"{layer}.png")
                shutil.copy2(src_path, dst)
                if layer == "floor":
                    floor_fracts[stage_name] = measure_floor_top_frac(dst)
                elif layer == "mid":
                    t, b = measure_alpha_bounds(dst)
                    mid_bounds[stage_name] = [t, b]
                elif layer == "far":
                    t, b = measure_alpha_bounds(dst)
                    far_bounds[stage_name] = [t, b]
        print(f"Installed 2K: {stage_name} ({', '.join(layers.keys())})")

    print("\n=== FLOOR_TOP_FRACS ===")
    for k in sorted(floor_fracts):
        print(f'"{k}": {floor_fracts[k]:.3f},')
    print("\n=== MID_BOUNDS ===")
    for k in sorted(mid_bounds):
        print(f'"{k}": [{mid_bounds[k][0]:.3f}, {mid_bounds[k][1]:.3f}],')
    print("\n=== FAR_BOUNDS ===")
    for k in sorted(far_bounds):
        print(f'"{k}": [{far_bounds[k][0]:.3f}, {far_bounds[k][1]:.3f}],')


if __name__ == "__main__":
    main()
