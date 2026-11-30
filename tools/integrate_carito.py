import os
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, os.path.dirname(__file__))
import rebuild_profe_sprites as rps

PROJECT_ROOT = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
CARO_SRC = r"C:\Users\abner\Desktop\juegos hechos\videos\caro"
BASE_IDLE_PATH = os.path.join(
    PROJECT_ROOT, "referencias_personajes", "carito_sheets", "01_base_idle.jpg"
)

OUT_CARITO = os.path.join(PROJECT_ROOT, "assets", "characters", "carito")
OUT_CARITO_DOMAIN = os.path.join(PROJECT_ROOT, "assets", "characters", "carito_domain")

CANVAS_SIZE = 512
BOT_PAD = rps.BOT_PAD  # 24 -> bot = 487
MAX_SPRITE_H = rps.MAX_SPRITE_H  # 484
TARGET_CHAR_H = 440.0

BASE_SHEETS = {
    "idle": BASE_IDLE_PATH,
    "walk": os.path.join(CARO_SRC, "Gemini_Generated_Image_figqaafigqaafigq.jpg"),
    "crouch": os.path.join(CARO_SRC, "Gemini_Generated_Image_cipf1cipf1cipf1c.jpg"),
    "jump": os.path.join(CARO_SRC, "Gemini_Generated_Image_crid5jcrid5jcrid.jpg"),
    "jump_fwd": os.path.join(CARO_SRC, "Gemini_Generated_Image_b28j94b28j94b28j.jpg"),
    "jump_back": os.path.join(CARO_SRC, "Gemini_Generated_Image_kag8sbkag8sbkag8.jpg"),
    "block": os.path.join(CARO_SRC, "Gemini_Generated_Image_5g0n1o5g0n1o5g0n.jpg"),
    "hitstun": os.path.join(CARO_SRC, "Gemini_Generated_Image_skgzveskgzveskgz.jpg"),
    "ko": os.path.join(CARO_SRC, "Gemini_Generated_Image_nc5flync5flync5f.jpg"),
    "l1": os.path.join(CARO_SRC, "Gemini_Generated_Image_4s95cg4s95cg4s95.jpg"),
    "l2": os.path.join(CARO_SRC, "Gemini_Generated_Image_pef3hipef3hipef3.jpg"),
    "l3": os.path.join(CARO_SRC, "Gemini_Generated_Image_gr4ms3gr4ms3gr4m.jpg"),
    "heavy": os.path.join(CARO_SRC, "Gemini_Generated_Image_4v13za4v13za4v13.jpg"),
    "sweep": os.path.join(CARO_SRC, "Gemini_Generated_Image_w70hwnw70hwnw70h.jpg"),
    "air": os.path.join(CARO_SRC, "Gemini_Generated_Image_i1ortbi1ortbi1or.jpg"),
    "espresso": os.path.join(CARO_SRC, "Gemini_Generated_Image_dvhdxkdvhdxkdvhd.jpg"),
    "cast_sudo": os.path.join(CARO_SRC, "Gemini_Generated_Image_dhywredhywredhyw.jpg"),
}

DOMAIN_SHEETS = {
    "idle": os.path.join(CARO_SRC, "Gemini_Generated_Image_tsiujhtsiujhtsiu.jpg"),
    "walk": os.path.join(CARO_SRC, "Gemini_Generated_Image_ymi0wmymi0wmymi0.jpg"),
    "crouch": os.path.join(CARO_SRC, "Gemini_Generated_Image_rdrslrdrslrdrslr.jpg"),
    "jump": os.path.join(CARO_SRC, "Gemini_Generated_Image_k3igthk3igthk3ig.jpg"),
    "jump_fwd": os.path.join(CARO_SRC, "Gemini_Generated_Image_ivw3t7ivw3t7ivw3.jpg"),
    "jump_back": os.path.join(CARO_SRC, "Gemini_Generated_Image_x6qswvx6qswvx6qs.jpg"),
    "block": os.path.join(CARO_SRC, "Gemini_Generated_Image_ik945dik945dik94.jpg"),
    "hitstun": os.path.join(CARO_SRC, "Gemini_Generated_Image_okipieokipieokip.jpg"),
    "ko": os.path.join(CARO_SRC, "Gemini_Generated_Image_7fzf497fzf497fzf.jpg"),
    "l1": os.path.join(CARO_SRC, "Gemini_Generated_Image_g2jkb3g2jkb3g2jk.jpg"),
    "l2": os.path.join(CARO_SRC, "Gemini_Generated_Image_di1pj1di1pj1di1p.jpg"),
    "l3": os.path.join(CARO_SRC, "Gemini_Generated_Image_b26infb26infb26i.jpg"),
    "sweep": os.path.join(CARO_SRC, "Gemini_Generated_Image_neyngsneyngsneyn.jpg"),
    "espresso": os.path.join(CARO_SRC, "Gemini_Generated_Image_lystjulystjulyst.jpg"),
    "cast_sudo": os.path.join(CARO_SRC, "Gemini_Generated_Image_ivhu89ivhu89ivhu.jpg"),
}

VFX_ANIMS = {
    "block", "l1", "l2", "l3", "heavy", "sweep", "air", "espresso", "cast_sudo"
}


def load_rgba_crimson_safe_fast(path: str) -> np.ndarray:
    """Vectorized equivalent of rps.load_rgba_crimson_safe using scipy.ndimage.label."""
    rgb = np.asarray(Image.open(path).convert("RGB"))
    h, w = rgb.shape[:2]
    r = rgb[..., 0].astype(np.float32)
    g = rgb[..., 1].astype(np.float32)
    b = rgb[..., 2].astype(np.float32)
    mag_excess = np.minimum(r, b) - g
    is_pure_mag = (mag_excess > 65.0) & (r > 140.0) & (b > 140.0) & (np.abs(r - b) < 85.0)

    labeled, _ = ndimage.label(is_pure_mag)
    border_lbls = np.unique(
        np.concatenate([labeled[0, :], labeled[-1, :], labeled[:, 0], labeled[:, -1]])
    )
    border_lbls = border_lbls[border_lbls != 0]
    vis = np.isin(labeled, border_lbls)

    enclosed_mag = (mag_excess > 95.0) & (r > 175.0) & (b > 175.0) & (np.abs(r - b) < 60.0)
    bg_mask = vis | enclosed_mag
    ring = ndimage.binary_dilation(bg_mask, iterations=2) & (~bg_mask)
    edge_mag = ring & (mag_excess > 18.0) & (b > 95.0) & (np.abs(r - b) < 95.0)

    alpha = np.where(
        bg_mask,
        0.0,
        np.where(edge_mag, np.clip(1.0 - (mag_excess - 18.0) / 55.0, 0.25, 1.0), 1.0),
    )
    clean_r = np.where(edge_mag, np.minimum(r, g + 22.0), r)
    clean_b = np.where(edge_mag, np.minimum(b, g + 22.0), b)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    return out


def slice_grid_with_margin(rgba: np.ndarray, margin: int = 12) -> list[np.ndarray]:
    """Slice a 2x4 grid sheet with an inner margin to strip thin black divider lines."""
    h, w = rgba.shape[:2]
    rh, cw = h // 2, w // 4
    cells = []
    for r in range(2):
        for c in range(4):
            y0 = r * rh + margin
            y1 = (r + 1) * rh - margin
            x0 = c * cw + margin
            x1 = (c + 1) * cw - margin
            cells.append(rgba[y0:y1, x0:x1].copy())
    return cells


def pack_frames_512(
    crops: list[Image.Image],
    scale: float,
    stand_w: float,
    out_dir: str,
    prefix: str,
    cx_mode: str = "ground",
) -> list[tuple[int, int]]:
    """Pack cropped frames onto 512x512 canvases with BOT_PAD=24 (bot=487)."""
    os.makedirs(out_dir, exist_ok=True)
    dims = []
    for idx, c in enumerate(crops):
        canvas = Image.new("RGBA", (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
        if c.width > 1 or c.height > 1:
            sc = scale
            if int(round(c.height * sc)) > MAX_SPRITE_H:
                sc = MAX_SPRITE_H / float(c.height)
            if int(round(c.width * sc)) > CANVAS_SIZE:
                sc = min(sc, float(CANVAS_SIZE) / float(c.width))
            nw = max(1, int(round(c.width * sc)))
            nh = max(1, int(round(c.height * sc)))
            r_im = c.resize((nw, nh), Image.LANCZOS)
            cx = rps.estimate_body_cx(r_im, stand_w, mode=cx_mode)
            px = max(0, min(CANVAS_SIZE - nw, (CANVAS_SIZE // 2) - cx))
            py = CANVAS_SIZE - BOT_PAD - nh
            canvas.alpha_composite(r_im, (px, py))
            dims.append((nw, nh))
        else:
            dims.append((0, 0))
        canvas.save(os.path.join(out_dir, f"{prefix}_{idx:02d}.png"), "PNG")
    return dims


def compute_scale(anim: str, crops: list[Image.Image], ref_stand_scale: float) -> float:
    hs = [c.height for c in crops if c.height > 1]
    if not hs:
        return ref_stand_scale
    if anim == "ko":
        return ref_stand_scale
    if anim in ("jump", "jump_fwd", "jump_back", "air", "crouch", "sweep"):
        return TARGET_CHAR_H / float(max(hs))
    f0_h = crops[0].height
    ref_h = float(f0_h) if f0_h >= 0.90 * float(max(hs)) else float(max(hs))
    return TARGET_CHAR_H / ref_h


def process_set(
    label: str,
    sheets: dict[str, str],
    out_root: str,
    stand_w: float,
    default_stand_scale: float,
    all_vfx: bool = False,
) -> None:
    print(f"=== Processing {label} -> {out_root} ===")
    stand_scale = default_stand_scale

    for anim, path in sheets.items():
        if not os.path.exists(path):
            print(f"  [ERROR] Missing sheet for {anim}: {path}")
            continue

        rgba = load_rgba_crimson_safe_fast(path)
        if label == "CARITO_BASE" and anim == "l2":
            raw_cells = slice_grid_with_margin(rgba, margin=12)
        else:
            raw_cells = rps.slice_by_gaps(rgba)

        use_vfx = all_vfx or (anim in VFX_ANIMS)
        if use_vfx:
            border_max = 1800
            cells = [rps.clean_preserve_vfx(c, border_max_area=border_max) for c in raw_cells]
        else:
            cells = [rps.clean_keep_largest(c) for c in raw_cells]

        crops = [rps.tight_crop(c) for c in cells]
        scale = compute_scale(anim, crops, stand_scale)
        if anim == "idle" and label == "CARITO_DOMAIN":
            stand_scale = scale

        cx_mode = (
            "center"
            if anim in ("jump", "jump_fwd", "jump_back", "ko")
            else ("air" if anim == "air" else "ground")
        )
        out_dir = os.path.join(out_root, anim)
        dims = pack_frames_512(crops, scale, stand_w, out_dir, anim, cx_mode=cx_mode)
        hs_out = [h for _, h in dims]
        ws_out = [w for w, _ in dims]
        print(f"  {anim:10s} scale={scale:.3f} h={hs_out} w={ws_out}")


def generate_portrait(idle_00_path: str, out_path: str, size: int = 256) -> None:
    """Create a clean bust/face portrait PNG from idle_00.png."""
    im = Image.open(idle_00_path).convert("RGBA")
    arr = np.asarray(im)
    ys, xs = np.where(arr[..., 3] > 20)
    if len(xs) == 0:
        raise RuntimeError(f"Empty sprite in {idle_00_path}")
    y_min, y_max = int(ys.min()), int(ys.max())
    x_min, x_max = int(xs.min()), int(xs.max())
    char_h = y_max - y_min + 1
    bust_h = int(round(char_h * 0.48))
    bust = im.crop((x_min, y_min, x_max + 1, min(im.height, y_min + bust_h)))

    # Fit bust into square portrait canvas with slight top padding
    pad = 12
    sc = min((size - 2 * pad) / float(bust.width), (size - pad) / float(bust.height))
    nw = max(1, int(round(bust.width * sc)))
    nh = max(1, int(round(bust.height * sc)))
    resized = bust.resize((nw, nh), Image.LANCZOS)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    px = (size - nw) // 2
    py = size - nh
    canvas.alpha_composite(resized, (px, py))
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    canvas.save(out_path, "PNG")
    print(f"Generated portrait: {out_path} ({size}x{size})")


def main() -> None:
    # For 2752x1536 base sheets, standing height is ~690px -> 440/690 = 0.638
    process_set(
        "CARITO_BASE",
        BASE_SHEETS,
        OUT_CARITO,
        stand_w=245.0,
        default_stand_scale=TARGET_CHAR_H / 690.0,
        all_vfx=False,
    )
    # Domain sheets are all 2752x1536 and all have VFX (ears/tail sparks, claws, aura)
    process_set(
        "CARITO_DOMAIN",
        DOMAIN_SHEETS,
        OUT_CARITO_DOMAIN,
        stand_w=310.0,
        default_stand_scale=TARGET_CHAR_H / 715.0,
        all_vfx=True,
    )
    generate_portrait(
        os.path.join(OUT_CARITO, "idle", "idle_00.png"),
        os.path.join(OUT_CARITO, "portrait.png"),
        size=256,
    )


if __name__ == "__main__":
    main()
