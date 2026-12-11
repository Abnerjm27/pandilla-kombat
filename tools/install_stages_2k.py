"""Install all 2K (2720x1530) stage layers and measure exact bounds for Stage.gd."""

from __future__ import annotations

import glob
import os
import shutil

import numpy as np
from PIL import Image

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\escenarios"
ASTRID_SRC = r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\astrid"
STAGES_ROOT = os.path.join(PROJECT_ROOT, "assets", "stages")

# stage_name -> {layer: (src_dir, glob_pattern)}
STAGES_MAP: dict[str, dict[str, tuple[str, str]]] = {
    "root_access": {
        "sky": (SRC_DIR, "*_38f4657b.jpg"),
        "far": (SRC_DIR, "*_a5531252.png"),
        "mid": (SRC_DIR, "*_8908c22d.png"),
        "floor": (SRC_DIR, "*_f2b6a9cc.png"),
    },
    "miguel_debate": {
        "sky": (SRC_DIR, "*_ea7aaf91.jpg"),
        "far": (SRC_DIR, "*_5811e34c.png"),
        "mid": (SRC_DIR, "*_a0251c07.png"),
        "floor": (SRC_DIR, "*_f4e6530b.png"),
    },
    "negro_stress": {
        "sky": (SRC_DIR, "*_b23a9f28.jpg"),
        "far": (SRC_DIR, "*_08105da3.png"),
        "mid": (SRC_DIR, "*_4b726a7a.png"),
        "floor": (SRC_DIR, "*_25ca0fcf.png"),
    },
    "david_fury": {
        "sky": (SRC_DIR, "*_d8558746.jpg"),
        "far": (SRC_DIR, "*_10ee7aef.png"),
        "mid": (SRC_DIR, "*_050fb8ba.png"),
        "floor": (SRC_DIR, "*_64cff688.png"),
    },
    "fabian_domain": {
        "sky": (SRC_DIR, "*_08963f55.jpg"),
        "far": (SRC_DIR, "*_21e12e6d.png"),
        "mid": (SRC_DIR, "*_749d696d.png"),
        "floor": (SRC_DIR, "*_b258d147.png"),
    },
    "santiago_domain": {
        "sky": (SRC_DIR, "*_0939f6ca.jpg"),
        "far": (SRC_DIR, "*_cc0772dd.png"),
        "mid": (SRC_DIR, "*_c900ac28.png"),
        "floor": (SRC_DIR, "*_89f1b117.png"),
    },
    "borrego_domain": {
        "sky": (SRC_DIR, "*_475236da.jpg"),
        "far": (SRC_DIR, "*_bb45451f.png"),
        "mid": (SRC_DIR, "*_97eafa7b.png"),
        "floor": (SRC_DIR, "*_ca8b418c.png"),
    },
    "wilson_domain": {
        "sky": (SRC_DIR, "*_46d84578.jpg"),
        "far": (SRC_DIR, "*fzip3v*.png"),
        "mid": (SRC_DIR, "*v69dnk*.png"),
        "floor": (SRC_DIR, "*muje5i*.png"),
    },
    "sergio_domain": {
        "sky": (SRC_DIR, "*4fqrbn*.*"),
        "far": (SRC_DIR, "*gnr2n9*.png"),
        "mid": (SRC_DIR, "*s55n4v*.png"),
        "floor": (SRC_DIR, "*9pyq4t*.png"),
    },
    "rrota_domain": {
        "sky": (SRC_DIR, "*syzdf2*.*"),
        "far": (SRC_DIR, "*ifb54r*.png"),
        "mid": (SRC_DIR, "*cc4w9l*.png"),
        "floor": (SRC_DIR, "*2lwsm5*.png"),
    },
    "mesa_final": {
        "sky": (SRC_DIR, "*hprnhi*.*"),
        "far": (SRC_DIR, "*5z29vw*.png"),
        "mid": (SRC_DIR, "*kno1ev*.png"),
        "floor": (SRC_DIR, "*82esqe*.png"),
    },
    "miss_english_domain": {
        "sky": (SRC_DIR, "*axhjf9*.*"),
        "far": (SRC_DIR, "*ozhqfg*.png"),
        "mid": (SRC_DIR, "*kmaqj3*.png"),
        "floor": (SRC_DIR, "*9kpqft*.png"),
    },
    "el_parcial_domain": {
        "sky": (SRC_DIR, "*y4gcdf*.*"),
        "mid": (SRC_DIR, "*1nsufg*.png"),
        "floor": (SRC_DIR, "*gyc3e8*.png"),
    },
    "el_bug_domain": {
        "sky": (SRC_DIR, "*ftghx7*.*"),
        "far": (SRC_DIR, "*eivdc8*.png"),
        "mid": (SRC_DIR, "*za9qf8*.png"),
        "floor": (SRC_DIR, "*f52wsv*.png"),
    },
    "campus_cafe": {
        "sky": (SRC_DIR, "*r15ukh*.*"),
        "far": (SRC_DIR, "*hbwsg2*.png"),
        "mid": (SRC_DIR, "*3btb3b*.png"),
        "floor": (SRC_DIR, "*q3gokk*.png"),
    },
    "juls_campus": {
        "sky": (SRC_DIR, "*242ag9*.*"),
        "far": (SRC_DIR, "*e2ne5i*.png"),
        "mid": (SRC_DIR, "*clypjm*.png"),
        "floor": (SRC_DIR, "*3ky1ai*.png"),
    },
    "carito_cafe": {
        "sky": (SRC_DIR, "*aaxa1a*.*"),
        "far": (SRC_DIR, "*cqzly5*.png"),
        "mid": (SRC_DIR, "*3f4zse*.png"),
        "floor": (SRC_DIR, "*1h6u2b*.png"),
    },
    "carito_domain": {
        "sky": (SRC_DIR, "*2lg43n*.*"),
        "far": (SRC_DIR, "*fv058g*.png"),
        "mid": (SRC_DIR, "*lnu9ah*.png"),
        "floor": (SRC_DIR, "*ppwuby*.png"),
    },
    "profe_lab": {
        "sky": (SRC_DIR, "*y00uwi*.*"),
        "far": (SRC_DIR, "*hk490e*.png"),
        "mid": (SRC_DIR, "*vm518w*.png"),
        "floor": (SRC_DIR, "*nrqzwu*.png"),
    },
    "profe_domain": {
        "sky": (SRC_DIR, "*mntg2z*.*"),
        "far": (SRC_DIR, "*2jov6j*.png"),
        "mid": (SRC_DIR, "*vcci95*.png"),
        "floor": (SRC_DIR, "*m794xz*.png"),
    },
    "ronald_studio": {
        "sky": (SRC_DIR, "*4eozmh*.*"),
        "far": (SRC_DIR, "*arhwh3*.png"),
        "mid": (SRC_DIR, "*igrs9l*.png"),
        "floor": (SRC_DIR, "*khvnf8*.png"),
    },
    "ronald_domain": {
        "sky": (SRC_DIR, "*xayn99*.*"),
        "far": (SRC_DIR, "*qtr6k0*.png"),
        "mid": (SRC_DIR, "*t4r37f*.png"),
        "floor": (SRC_DIR, "*hzwsc5*.png"),
    },
    "entrega_final_domain": {
        "sky": (SRC_DIR, "*xgrlf7*.*"),
        "far": (SRC_DIR, "*xma1qr*.png"),
        "mid": (SRC_DIR, "*fszv53*.png"),
        "floor": (SRC_DIR, "*iw8yi9*.png"),
    },
    "cetina_cantina": {
        "sky": (SRC_DIR, "*p20gbn*.*"),
        "far": (SRC_DIR, "*nw3kvg*.png"),
        "mid": (SRC_DIR, "*6s4fqf*.png"),
        "floor": (SRC_DIR, "*xrfr0r*.png"),
    },
    "astrid_domain": {
        "sky": (ASTRID_SRC, "*_caca688a.jpg"),
        "far": (ASTRID_SRC, "*_bf25297f.png"),
        "mid": (ASTRID_SRC, "*_00b40939.png"),
        "floor": (ASTRID_SRC, "*_2e6ca826.png"),
    },
}


def resolve(src_dir: str, pattern: str) -> str:
    matches = sorted(glob.glob(os.path.join(src_dir, pattern)))
    if not matches:
        raise FileNotFoundError(f"Missing {pattern!r} in {src_dir!r}")
    return matches[0]


def measure_alpha_bounds(png_path: str) -> tuple[float, float]:
    im = Image.open(png_path).convert("RGBA")
    arr = np.asarray(im)
    alpha = arr[..., 3] > 38
    row_cov = alpha.mean(axis=1)
    ys = np.where(row_cov > 0.02)[0]
    if len(ys) == 0:
        return (0.0, 1.0)
    return (round(float(ys[0]) / im.height, 3), round(float(ys[-1] + 1) / im.height, 3))


def measure_floor_top_frac(png_path: str) -> float:
    im = Image.open(png_path).convert("RGBA")
    arr = np.asarray(im)
    alpha = arr[..., 3] > 38
    row_cov = alpha.mean(axis=1)
    ys = np.where(row_cov >= 0.50)[0]
    if len(ys) == 0:
        return 0.50
    return round(float(ys[0]) / im.height, 3)


def main() -> None:
    floor_fracts: dict[str, float] = {}
    mid_bounds: dict[str, list[float]] = {}
    far_bounds: dict[str, list[float]] = {}

    for stage_name, layers in STAGES_MAP.items():
        out_dir = os.path.join(STAGES_ROOT, stage_name)
        os.makedirs(out_dir, exist_ok=True)
        # Remove stale sky.png / fg.png so Stage.gd loads the crisp 2K sky.jpg + 4-layer stack
        for stale in ("sky.png", "fg.png"):
            sp = os.path.join(out_dir, stale)
            if os.path.exists(sp):
                os.remove(sp)

        for layer, (src_dir, pat) in layers.items():
            src_path = resolve(src_dir, pat)
            if layer == "sky":
                dst = os.path.join(out_dir, "sky.jpg")
                if src_path.lower().endswith(".jpg") or src_path.lower().endswith(".jpeg"):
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
        print(f"Installed 2K stage: {stage_name} ({len(layers)} layers)")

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
