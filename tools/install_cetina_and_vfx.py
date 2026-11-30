import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from install_negro_sprites import flood_chroma, slice_sheet_smart, CELL, BASELINE, TARGET_STAND_H

BASE_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\sprites"

CETINA_SHEETS = [
    ("idle", 3, 2, "stand", "Gemini_Generated_Image_pn1133pn1133pn11.jpg"),
    ("walk", 4, 2, "stand", "Gemini_Generated_Image_e5iv2ye5iv2ye5iv.jpg"),
    ("jump", 4, 2, "air", "Gemini_Generated_Image_5cjw0i5cjw0i5cjw.jpg"),
    ("crouch", 4, 2, "low", "Gemini_Generated_Image_r5aknnr5aknnr5ak.jpg"),
    ("block", 4, 2, "stand", "Gemini_Generated_Image_s4i9sos4i9sos4i9.jpg"),
    ("hitstun", 2, 2, "stand", "Gemini_Generated_Image_88ecsv88ecsv88ec.jpg"),
    ("ko", 4, 2, "ko", "Gemini_Generated_Image_ypg8xrypg8xrypg8.jpg"),
    ("l1", 4, 2, "stand", "Gemini_Generated_Image_fdm7mafdm7mafdm7.jpg"),
    ("l2", 4, 2, "stand", "Gemini_Generated_Image_38iexs38iexs38ie.jpg"),
    ("l3", 4, 2, "stand", "Gemini_Generated_Image_ylm627ylm627ylm6.jpg"),
    ("heavy", 4, 2, "stand", "Gemini_Generated_Image_qo5kanqo5kanqo5k.jpg"),
    ("sweep", 4, 2, "chat_low", "Gemini_Generated_Image_4ua2t74ua2t74ua2.jpg"),
    ("air", 4, 2, "chat_air", "Gemini_Generated_Image_nv8sc7nv8sc7nv8s.jpg"),
    ("cast_code", 4, 2, "stand", "Gemini_Generated_Image_otqqdlotqqdlotqq.jpg"),
    ("espresso", 4, 2, "stand", "Gemini_Generated_Image_p6xb33p6xb33p6xb.jpg"),
    ("coldbrew", 4, 2, "stand", "Gemini_Generated_Image_otqqdlotqqdlotqq.jpg"),
]


def slice_grid_vfx(src_file: str, cols: int, rows: int, out_dir: str, prefix: str, size: int, clean_interior: bool = True) -> None:
    os.makedirs(out_dir, exist_ok=True)
    im = Image.open(os.path.join(SRC_DIR, src_file)).convert("RGB")
    w, h = im.size
    cw, ch = w // cols, h // rows
    idx = 0
    for r in range(rows):
        for c in range(cols):
            cell = im.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
            rgba = flood_chroma(cell, clean_interior_green=clean_interior)
            arr = np.asarray(rgba)
            ys, xs = np.where(arr[:, :, 3] > 18)
            if xs.size == 0:
                canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
            else:
                x0, x1 = int(xs.min()), int(xs.max())
                y0, y1 = int(ys.min()), int(ys.max())
                crop = rgba.crop((x0, y0, x1 + 1, y1 + 1))
                scale = min((size - 24) / float(crop.width), (size - 24) / float(crop.height))
                nw = max(1, int(round(crop.width * scale)))
                nh = max(1, int(round(crop.height * scale)))
                resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
                canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
                canvas.paste(resized, ((size - nw) // 2, (size - nh) // 2), resized)
            canvas.save(os.path.join(out_dir, f"{prefix}_{idx:02d}.png"))
            idx += 1
    print(f"VFX {prefix}: {idx} frames -> {out_dir}")


def install_stage(stage_name: str, sky_file: str, mid_file: str, floor_file: str, fg_file: str, crop_floor_bottom: bool = False) -> None:
    dst_dir = os.path.join(BASE_DIR, "assets", "stages", stage_name)
    os.makedirs(dst_dir, exist_ok=True)

    sky = Image.open(os.path.join(SRC_DIR, sky_file)).convert("RGB").resize((1920, 1080), Image.Resampling.LANCZOS)
    sky.save(os.path.join(dst_dir, "sky.jpg"), quality=92)

    for out_name, src_name, is_floor in [("mid.png", mid_file, False), ("floor.png", floor_file, True), ("fg.png", fg_file, False)]:
        im = Image.open(os.path.join(SRC_DIR, src_name)).convert("RGB").resize((1920, 1080), Image.Resampling.LANCZOS)
        if is_floor and crop_floor_bottom:
            # Blank top half to pure chroma green so only bottom combat pitch remains
            arr = np.asarray(im).copy()
            arr[:560, :, :] = [0, 255, 0]
            im = Image.fromarray(arr)
        rgba = flood_chroma(im, clean_interior_green=False)
        rgba.save(os.path.join(dst_dir, out_name))
    print(f"Stage {stage_name} installed -> {dst_dir}")


def main() -> None:
    char_root = os.path.join(BASE_DIR, "assets", "characters", "cetina")
    walk_ref_h = 0.0
    for anim, cols, rows, mode, fname in CETINA_SHEETS:
        frames = slice_sheet_smart(os.path.join(SRC_DIR, fname), cols, rows)
        out_dir = os.path.join(char_root, anim)
        os.makedirs(out_dir, exist_ok=True)
        if not frames:
            continue
        hs = np.array([f.height for f in frames], dtype=np.float32)
        ws = np.array([f.width for f in frames], dtype=np.float32)
        med_h = float(np.median(hs))
        if anim == "walk" or walk_ref_h <= 0.0:
            walk_ref_h = med_h
        scale = TARGET_STAND_H / max(1.0, med_h if mode == "stand" else walk_ref_h)
        scale = min(scale, 474.0 / max(1.0, float(np.max(hs))), 498.0 / max(1.0, float(np.max(ws))))
        for idx, fr in enumerate(frames):
            nw = max(1, int(round(fr.width * scale)))
            nh = max(1, int(round(fr.height * scale)))
            resized = fr.resize((nw, nh), Image.Resampling.LANCZOS)
            canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
            px = (CELL - nw) // 2
            py = max(12, min(BASELINE - nh, (CELL - nh) // 2 + 18)) if mode in ("air", "chat_air") else max(8, BASELINE - nh)
            canvas.alpha_composite(resized, (px, py))
            canvas.save(os.path.join(out_dir, f"{anim}_{idx:02d}.png"))
        print(f"Cetina {anim}: {len(frames)} frames")

    cetina_vfx = os.path.join(BASE_DIR, "assets", "vfx", "cetina")
    slice_grid_vfx("Gemini_Generated_Image_q2c25wq2c25wq2c2.jpg", 2, 2, cetina_vfx, "bottle", 192, True)
    slice_grid_vfx("Gemini_Generated_Image_j0u0rpj0u0rpj0u0.jpg", 2, 2, cetina_vfx, "visto", 256, True)
    slice_grid_vfx("Gemini_Generated_Image_soye5soye5soye5s.jpg", 2, 2, cetina_vfx, "vortex", 384, True)

    cmd_vfx = os.path.join(BASE_DIR, "assets", "vfx", "cmd_monster")
    slice_grid_vfx("Gemini_Generated_Image_ia188wia188wia18.jpg", 4, 2, cmd_vfx, "monster", 256, True)

    install_stage(
        "cetina_cantina",
        "Gemini_Generated_Image_xfaty9xfaty9xfat.jpg",
        "Gemini_Generated_Image_8oe4828oe4828oe4.jpg",
        "Gemini_Generated_Image_r972iar972iar972.jpg",
        "Gemini_Generated_Image_yh0nidyh0nidyh0n.jpg",
        crop_floor_bottom=False,
    )
    install_stage(
        "negro_stress",
        "Gemini_Generated_Image_ofaxgyofaxgyofax.jpg",
        "Gemini_Generated_Image_4nrb7i4nrb7i4nrb.jpg",
        "Gemini_Generated_Image_hfc4p5hfc4p5hfc4.jpg",
        "Gemini_Generated_Image_c9llz6c9llz6c9ll.jpg",
        crop_floor_bottom=True,
    )


if __name__ == "__main__":
    main()
