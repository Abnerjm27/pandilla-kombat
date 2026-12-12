from __future__ import annotations

from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = Path(r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\escenarioyprops")
OUT_ROOT = ROOT / "assets" / "stages"

STAGES = {
    "story_abner_p2_wilson": {
        "sky": "Gemini_Generated_Image_ce60wfce60wfce60.jpeg",
        "far": "Gemini_Generated_Image_n2avofn2avofn2av.png",
        "floor": "Gemini_Generated_Image_l7wnt1l7wnt1l7wn.png",
    },
    "story_abner_p2_sergio": {
        "sky": "Gemini_Generated_Image_eegglfeegglfeegg.jpeg",
        "far": "Gemini_Generated_Image_tvlso3tvlso3tvls.png",
        "floor": "Gemini_Generated_Image_6xj9tn6xj9tn6xj9.png",
    },
    "story_abner_p2_miss_english": {
        "sky": "Gemini_Generated_Image_w8mweow8mweow8mw.jpeg",
        "far": "Gemini_Generated_Image_n37aoen37aoen37a.png",
        "floor": "Gemini_Generated_Image_ewqbimewqbimewqb.png",
    },
    "story_abner_p2_rrota": {
        "sky": "Gemini_Generated_Image_8oytk78oytk78oyt.jpeg",
        "far": "Gemini_Generated_Image_snyazxsnyazxsnya.png",
        "floor": "Gemini_Generated_Image_1wc9db1wc9db1wc9.png",
    },
    "story_abner_p2_parcial": {
        "sky": "Gemini_Generated_Image_akzzeeakzzeeakzz.jpeg",
        "far": "Gemini_Generated_Image_sy69bqsy69bqsy69.png",
        "floor": "Gemini_Generated_Image_fd2sy4fd2sy4fd2s.png",
    },
    "story_abner_p2_bug": {
        "sky": "Gemini_Generated_Image_4lgts64lgts64lgt.jpeg",
        "far": "Gemini_Generated_Image_85kf9x85kf9x85kf.png",
        "floor": "Gemini_Generated_Image_dksu48dksu48dksu.png",
    },
    "story_abner_p2_astrid": {
        "sky": "Gemini_Generated_Image_jj80lsjj80lsjj80.jpeg",
        "far": "Gemini_Generated_Image_767yjp767yjp767y.png",
        "floor": "Gemini_Generated_Image_q4kijfq4kijfq4ki.png",
    },
}


def alpha_y_bounds(im: Image.Image) -> tuple[float, float]:
    arr = np.asarray(im)
    ys = np.where(arr[:, :, 3] > 16)[0]
    if len(ys) == 0:
        return 0.5, 1.0
    h = im.height
    return float(ys.min()) / h, float(ys.max() + 1) / h


def main() -> None:
    floor_fracs: dict[str, float] = {}
    far_bounds: dict[str, tuple[float, float]] = {}

    for stage_id, files in STAGES.items():
        out_dir = OUT_ROOT / stage_id
        out_dir.mkdir(parents=True, exist_ok=True)

        sky = Image.open(SRC_DIR / files["sky"]).convert("RGB")
        far = Image.open(SRC_DIR / files["far"]).convert("RGBA")
        floor = Image.open(SRC_DIR / files["floor"]).convert("RGBA")

        sky.save(out_dir / "sky.jpg", quality=92, optimize=True)
        far.save(out_dir / "far.png")
        floor.save(out_dir / "floor.png")

        # Composite preview 1280x720
        comp = sky.convert("RGBA")
        comp.alpha_composite(far)
        comp.alpha_composite(floor)
        preview = comp.convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
        preview.save(out_dir / "preview.jpg", quality=90, optimize=True)

        fl_top, _ = alpha_y_bounds(floor)
        far_top, far_bot = alpha_y_bounds(far)
        floor_fracs[stage_id] = fl_top
        far_bounds[stage_id] = (far_top, far_bot)
        print(f"Installed {stage_id}: floor_top={fl_top:.3f}, far=[{far_top:.3f}, {far_bot:.3f}]")

    print("\n--- FLOOR_TOP_FRACS ---")
    for k, v in floor_fracs.items():
        print(f'"{k}": {v:.3f},')
    print("\n--- FAR_BOUNDS ---")
    for k, (a, b) in far_bounds.items():
        print(f'"{k}": [{a:.3f}, {b:.3f}],')


if __name__ == "__main__":
    main()
