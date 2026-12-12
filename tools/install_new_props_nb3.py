from __future__ import annotations

from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC_NEW_DIR = Path(r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\nuevos objetos")
SRC_EXISTING_DIR = Path(r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\objetos_la")
SRC_ESCENARIOS_PROPS_DIR = Path(r"C:\Users\abner\Desktop\juegos hechos\nuevos regeneraciones\escenarioyprops")
OUT_ROOT = ROOT / "assets" / "props"
SCRATCH_VERIFY = Path(
    r"C:\Users\abner\.gemini\antigravity\brain\52ea50af-1c18-46e7-aa9d-df36a19175b6\scratch\installed_props_verify.png"
)
SCRATCH_VERIFY_EXISTING = Path(
    r"C:\Users\abner\.gemini\antigravity\brain\52ea50af-1c18-46e7-aa9d-df36a19175b6\scratch\installed_existing_props_verify.png"
)
SCRATCH_VERIFY_MISSING = Path(
    r"C:\Users\abner\.gemini\antigravity\brain\52ea50af-1c18-46e7-aa9d-df36a19175b6\scratch\installed_missing_props_verify.png"
)

SIZE = 256
BASELINE_Y = 238
COLS = 3
ROWS = 2
TRIM = 6
ALPHA_THRESH = 16

PROPS = {
    "ice_crystal": {
        "idle": "Gemini_Generated_Image_7hgdu87hgdu87hgd.png",
        "throw": "Gemini_Generated_Image_s0pv16s0pv16s0pv.png",
        "break": "Gemini_Generated_Image_7lzkro7lzkro7lzk.png",
    },
    "cyber_server": {
        "idle": "Gemini_Generated_Image_sxrch3sxrch3sxrc.png",
        "throw": "Gemini_Generated_Image_7324iv7324iv7324.png",
        "break": "Gemini_Generated_Image_r9xyefr9xyefr9xy.png",
    },
    "clock_pedestal": {
        "idle": "Gemini_Generated_Image_vwctc4vwctc4vwct.png",
        "throw": "Gemini_Generated_Image_hhw7rkhhw7rkhhw7.png",
        "break": "Gemini_Generated_Image_o5789to5789to578.png",
    },
    "neon_amp": {
        "idle": "Gemini_Generated_Image_jdbzr9jdbzr9jdbz.png",
        "throw": "Gemini_Generated_Image_8ql4nr8ql4nr8ql4.png",
        "break": "Gemini_Generated_Image_8iid168iid168iid.png",
    },
    "tea_cart": {
        "idle": "Gemini_Generated_Image_x2jvljx2jvljx2jv.png",
        "throw": "Gemini_Generated_Image_1zvegp1zvegp1zve.png",
        "break": "Gemini_Generated_Image_smnbd7smnbd7smnb.png",
    },
}


def slice_grid(path: Path) -> list[Image.Image]:
    im = Image.open(path).convert("RGBA")
    w, h = im.size
    cw = w // COLS
    ch = h // ROWS
    frames: list[Image.Image] = []
    for r in range(ROWS):
        for c in range(COLS):
            x0 = c * cw + TRIM
            y0 = r * ch + TRIM
            x1 = (c + 1) * cw - TRIM
            y1 = (r + 1) * ch - TRIM
            frames.append(im.crop((x0, y0, x1, y1)))
    return frames


def alpha_bbox(im: Image.Image) -> tuple[int, int, int, int] | None:
    arr = np.asarray(im)
    ys, xs = np.where(arr[:, :, 3] > ALPHA_THRESH)
    if len(xs) == 0:
        return None
    return int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1


def union_bbox(frames: list[Image.Image]) -> tuple[int, int, int, int]:
    boxes = [b for f in frames if (b := alpha_bbox(f)) is not None]
    if not boxes:
        return (0, 0, frames[0].width, frames[0].height)
    return (
        min(b[0] for b in boxes),
        min(b[1] for b in boxes),
        max(b[2] for b in boxes),
        max(b[3] for b in boxes),
    )


def place_frame(
    frame: Image.Image,
    scale: float,
    dest_cx: int,
    dest_y_mode: str,
    union_box: tuple[int, int, int, int] | None = None,
) -> Image.Image:
    bbox = alpha_bbox(frame)
    canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    if bbox is None:
        return canvas

    crop = frame.crop(bbox)
    nw = max(1, int(round(crop.width * scale)))
    nh = max(1, int(round(crop.height * scale)))
    if nw > SIZE - 8 or nh > SIZE - 8:
        fit = min((SIZE - 8) / crop.width, (SIZE - 8) / crop.height)
        nw = max(1, int(round(crop.width * fit)))
        nh = max(1, int(round(crop.height * fit)))

    resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)

    if dest_y_mode == "bottom" and union_box is not None:
        # Preserve vertical offset relative to union bottom
        u_bottom = union_box[3]
        dy_from_bottom = int(round((u_bottom - bbox[3]) * scale))
        y = BASELINE_Y - nh - dy_from_bottom
        y = max(4, min(SIZE - nh - 2, y))
    else:
        y = (SIZE - nh) // 2

    x = dest_cx - nw // 2
    x = max(2, min(SIZE - nw - 2, x))
    canvas.alpha_composite(resized, (x, y))
    return canvas


EXISTING_PROPS = {
    "barrel": {
        "idle": "Gemini_Generated_Image_owc3yyowc3yyowc3.png",
        "throw": "Gemini_Generated_Image_3y8o5b3y8o5b3y8o.png",
        "break": "Gemini_Generated_Image_pmt0f8pmt0f8pmt0.png",
    },
    "cafe_chair": {
        "idle": "Gemini_Generated_Image_q000htq000htq000.png",
        "throw": "Gemini_Generated_Image_c2f161c2f161c2f1.png",
        "break": "Gemini_Generated_Image_ax0gjuax0gjuax0g.png",
    },
    "casino_stool": {
        "idle": "Gemini_Generated_Image_k669qak669qak669.png",
        "throw": "Gemini_Generated_Image_xbzvvixbzvvixbzv.png",
        "break": "Gemini_Generated_Image_iym4a5iym4a5iym4.png",
    },
    "coffee_machine": {
        "idle": "Gemini_Generated_Image_5cyx1n5cyx1n5cyx.png",
        "throw": "Gemini_Generated_Image_j9fr4ij9fr4ij9fr.png",
        "break": "Gemini_Generated_Image_ez95btez95btez95.png",
    },
    "crt_monitor": {
        "idle": "Gemini_Generated_Image_adf09tadf09tadf0.png",
        "throw": "Gemini_Generated_Image_6cahv46cahv46cah.png",
        "break": "Gemini_Generated_Image_p2ognup2ognup2og.png",
    },
    "debate_podium": {
        "idle": "Gemini_Generated_Image_3g2gmo3g2gmo3g2g.png",
        "throw": "Gemini_Generated_Image_h9vmlnh9vmlnh9vm.png",
        "break": "Gemini_Generated_Image_ynm25zynm25zynm2.png",
    },
    "disco_ball": {
        "idle": "Gemini_Generated_Image_8qndt88qndt88qnd.png",
        "throw": "Gemini_Generated_Image_hcwaxmhcwaxmhcwa.png",
        "break": "Gemini_Generated_Image_5ul0je5ul0je5ul0.png",
    },
    "throne_brazier": {
        "idle": "Gemini_Generated_Image_iilvg4iilvg4iilv.png",
        "throw": "Gemini_Generated_Image_comkvvcomkvvcomk.png",
        "break": "Gemini_Generated_Image_kbk3ikbk3ikbk3ik.png",
    },
    "traffic_cone": {
        "idle": "Gemini_Generated_Image_80sqz080sqz080sq.png",
        "throw": "Gemini_Generated_Image_mzgn7amzgn7amzgn.png",
        "break": "Gemini_Generated_Image_kdbp63kdbp63kdbp.png",
    },
}


def install_batch(src_dir: Path, props_map: dict[str, dict[str, str]], verify_path: Path) -> None:
    verify_rows: list[Image.Image] = []

    for prop_id, anims in props_map.items():
        out_dir = OUT_ROOT / prop_id
        out_dir.mkdir(parents=True, exist_ok=True)

        sliced = {anim: slice_grid(src_dir / fname) for anim, fname in anims.items()}
        idle_u = union_bbox(sliced["idle"])
        idle_w = max(1, idle_u[2] - idle_u[0])
        idle_h = max(1, idle_u[3] - idle_u[1])
        base_scale = min(192.0 / idle_w, 176.0 / idle_h)

        row_thumbs: list[Image.Image] = []
        for anim in ("idle", "throw", "break"):
            frames = sliced[anim]
            u_box = union_bbox(frames)
            u_w = max(1, u_box[2] - u_box[0])
            u_h = max(1, u_box[3] - u_box[1])

            if anim == "idle":
                anim_scale = base_scale
                mode = "bottom"
            elif anim == "throw":
                anim_scale = min(base_scale, 212.0 / u_w, 212.0 / u_h)
                mode = "center"
            else:
                anim_scale = min(base_scale, 232.0 / u_w, 224.0 / u_h)
                mode = "bottom"

            for idx, fr in enumerate(frames):
                out_img = place_frame(fr, anim_scale, SIZE // 2, mode, u_box)
                out_img.save(out_dir / f"{anim}_{idx:02d}.png")
                if idx in (0, 3):
                    row_thumbs.append(out_img)

        row = Image.new("RGBA", (SIZE * len(row_thumbs), SIZE), (30, 32, 42, 255))
        for i, thumb in enumerate(row_thumbs):
            row.alpha_composite(thumb, (i * SIZE, 0))
        verify_rows.append(row)
        print(f"Installed {prop_id}: base_scale={base_scale:.3f}, 18 frames -> {out_dir}")

    sheet = Image.new("RGBA", (SIZE * 6, SIZE * len(verify_rows)), (30, 32, 42, 255))
    for r, row in enumerate(verify_rows):
        sheet.paste(row, (0, r * SIZE))
    verify_path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(verify_path)
    print(f"Verify sheet: {verify_path}")


MISSING_PROPS = {
    "gym_dumbbell": {
        "idle": "Gemini_Generated_Image_hu9nvnhu9nvnhu9n.png",
        "throw": "Gemini_Generated_Image_k465kkk465kkk465.png",
        "break": "Gemini_Generated_Image_t4ymb8t4ymb8t4ym.png",
    },
    "angel_urn": {
        "idle": "Gemini_Generated_Image_lyvyrlyvyrlyvyrl.png",
        "throw": "Gemini_Generated_Image_kl5nfkl5nfkl5nfk.png",
        "break": "Gemini_Generated_Image_x7ok9px7ok9px7ok.png",
    },
}


def main() -> None:
    import sys
    which = sys.argv[1] if len(sys.argv) > 1 else "missing"
    if which in ("new", "all"):
        install_batch(SRC_NEW_DIR, PROPS, SCRATCH_VERIFY)
    if which in ("existing", "all"):
        install_batch(SRC_EXISTING_DIR, EXISTING_PROPS, SCRATCH_VERIFY_EXISTING)
    if which in ("missing", "all"):
        install_batch(SRC_ESCENARIOS_PROPS_DIR, MISSING_PROPS, SCRATCH_VERIFY_MISSING)


if __name__ == "__main__":
    main()
