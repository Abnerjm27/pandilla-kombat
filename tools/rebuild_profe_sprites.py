import os
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, os.path.dirname(__file__))
import install_profe_batch1 as b1

BASE = b1.BASE
OUT_PROFE = b1.OUT_ROOT
OUT_DOMAIN = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\profe_domain"

TARGET_H = 512
BOT_PAD = 24
MAX_SPRITE_H = TARGET_H - BOT_PAD - 4  # 484

PROFE_SHEETS = {
    "idle": "media_1795205977857_e7ebe0c2.jpg",
    "intro": "media_1795098744449_5f43f983.jpg",
    "walk": "media_1795098743968_14957eec.jpg",
    "jump": "media_1795098743930_cc81a898.jpg",
    "jump_fwd": "media_1795098743918_c3d41cc8.jpg",
    "jump_back": "media_1795099358353_9e99b189.jpg",
    "l1": "media_1795098744421_1cc339c0.jpg",
    "l2": "media_1795098743912_728d49a4.jpg",
    "l3": "media_1795098850281_1c5f5c38.jpg",
    "heavy": "media_1795098744411_0e1326e8.jpg",
    "air": "media_1795098743895_eb64929c.jpg",
    "cast_sudo": "media_1795106467186_9e50255a.jpg",
    "espresso": "media_1795099358327_bac51e64.jpg",
    "hitstun": "media_1795099358343_4b3367cb.jpg",
    "block": "media_1795099358348_f4e46f11.jpg",
    "ko": "media_1795099358331_9ecee42b.jpg",
}

DOMAIN_SHEETS = {
    "idle": "media_1795099825884_0bba770e.jpg",
    "walk": "media_1795100256895_989accff.jpg",
    "crouch": "media_1795100256885_4dd1aba6.jpg",
    "jump": "media_1795100256876_12957048.jpg",
    "jump_fwd": "media_1795100256867_6dfe5675.jpg",
    "jump_back": "media_1795100256825_95053604.jpg",
    "l1": "media_1795100256862_6e13bdf8.jpg",
    "l2": "media_1795100256836_6f021dde.jpg",
    "l3": "media_1795100825074_16edf2d5.jpg",
    "heavy": "media_1795100799687_0f0811f1.jpg",
    "sweep": "media_1795100799623_b87b6d2e.jpg",
    "air": "media_1795100799657_69865c8f.jpg",
    "block": "media_1795100799632_a7a15cbf.jpg",
    "espresso": "media_1795100799710_3f009fa0.jpg",
    "hitstun": "media_1795100799872_388fe535.jpg",
    "cast_sudo": "media_1795100799651_eb71b0d6.jpg",
    "ko": "media_1795100799697_470f3133.jpg",
}


def find_row_split(fg: np.ndarray) -> int:
    H, _ = fg.shape
    row_cnt = fg.sum(axis=1)
    lo = int(H * 0.42)
    hi = int(H * 0.58)
    return lo + int(np.argmin(row_cnt[lo:hi]))


def find_col_splits(fg_row: np.ndarray, W: int) -> list[int]:
    cc = fg_row.sum(axis=0)
    xs = [0]
    for frac in (0.25, 0.50, 0.75):
        lo = max(xs[-1] + 120, int(W * (frac - 0.12)))
        hi = min(W - 120, int(W * (frac + 0.12)))
        if hi <= lo:
            lo = max(xs[-1] + 60, int(W * frac) - 40)
            hi = min(W - 60, int(W * frac) + 40)
        xs.append(lo + int(np.argmin(cc[lo:hi])))
    xs.append(W)
    return xs


def slice_by_gaps(rgba: np.ndarray) -> list[np.ndarray]:
    H, W = rgba.shape[:2]
    fg = rgba[..., 3] > 20
    ry = find_row_split(fg)
    cells = []
    for y0, y1 in ((0, ry), (ry, H)):
        xs = find_col_splits(fg[y0:y1, :], W)
        for c in range(4):
            cells.append(rgba[y0:y1, xs[c]:xs[c + 1]].copy())
    return cells


def clean_keep_largest(cell: np.ndarray) -> np.ndarray:
    mask = cell[..., 3] > 25
    labeled, n = ndimage.label(mask, structure=np.ones((3, 3)))
    if n == 0:
        return np.zeros_like(cell)
    if n == 1:
        return cell
    sizes = ndimage.sum(mask, labeled, range(1, n + 1))
    main_lbl = int(np.argmax(sizes)) + 1
    out = np.zeros_like(cell)
    keep = labeled == main_lbl
    # Expand 2px around main_lbl for smooth antialiased border pixels
    dil = ndimage.binary_dilation(keep, iterations=2)
    out[dil] = cell[dil]
    return out


def clean_preserve_vfx(cell: np.ndarray, border_max_area: int = 1800) -> np.ndarray:
    sub = cell.copy()
    sh, sw = sub.shape[:2]
    mask = sub[..., 3] > 20
    labeled, n = ndimage.label(mask, structure=np.ones((3, 3)))
    if n == 0:
        return sub
    sizes = ndimage.sum(mask, labeled, range(1, n + 1))
    main_lbl = int(np.argmax(sizes)) + 1
    for lbl_i in range(1, n + 1):
        if lbl_i == main_lbl:
            continue
        area = sizes[lbl_i - 1]
        if area < 30:
            sub[labeled == lbl_i, 3] = 0
            continue
        ys_i, xs_i = np.where(labeled == lbl_i)
        touches_cut = (xs_i.min() <= 3) or (xs_i.max() >= sw - 4)
        if touches_cut and area < border_max_area:
            sub[labeled == lbl_i, 3] = 0
    return sub


def tight_crop(arr: np.ndarray) -> Image.Image:
    ys, xs = np.where(arr[..., 3] > 20)
    if len(xs) == 0:
        return Image.new("RGBA", (1, 1), (0, 0, 0, 0))
    sub = arr[int(ys.min()):int(ys.max()) + 1, int(xs.min()):int(xs.max()) + 1]
    return Image.fromarray(sub, "RGBA")


def estimate_body_cx(im: Image.Image, stand_w: float, mode: str = "ground") -> int:
    nw, nh = im.size
    if mode == "center":
        return nw // 2
    if mode == "air":
        arr = np.asarray(im)
        a = arr[..., 3] > 200
        mx = np.maximum(np.maximum(arr[..., 0], arr[..., 1]), arr[..., 2])
        body = a & (mx < 235)
        _, xs_b = np.where(body)
        if len(xs_b) >= 40:
            return int(round(float(np.median(xs_b))))
        _, xs_a = np.where(a)
        if len(xs_a) >= 40:
            return int(round(float(np.median(xs_a))))
        return nw // 2
    if nw <= stand_w * 1.25:
        return nw // 2
    arr = np.asarray(im)
    y_start = int(nh * 0.55)
    bot = arr[y_start:, :, :]
    a = bot[..., 3] > 128
    mx = np.maximum(np.maximum(bot[..., 0], bot[..., 1]), bot[..., 2])
    dark = a & (mx < 95)
    # Search in left body region so right-extending dark Haki lightning doesn't skew torso x
    x_cap = min(nw, int(round(stand_w * 1.35)))
    if dark[:, :x_cap].sum() >= 40:
        dark[:, x_cap:] = False
    labeled, n = ndimage.label(dark, structure=np.ones((3, 3)))
    if n > 0:
        sizes = ndimage.sum(dark, labeled, range(1, n + 1))
        # Take pixels belonging to components >= 20% of largest dark leg cluster
        max_sz = max(sizes)
        keep_mask = np.zeros_like(dark)
        for lbl_i, sz in enumerate(sizes, start=1):
            if sz >= max(20, max_sz * 0.2):
                keep_mask |= (labeled == lbl_i)
        _, xs = np.where(keep_mask)
        if len(xs) >= 40:
            return int(round(float(np.median(xs))))
    _, xs_d = np.where(dark)
    if len(xs_d) >= 40:
        return int(round(float(np.median(xs_d))))
    return nw // 2


def apply_arcade_ink_and_build(im: Image.Image, widen_x: float = 1.0) -> Image.Image:
    """Unifica el estilo de Cristian base con el resto del roster (Abner/Negro/Cetina):
    ensancha ligeramente las hojas verticales delgadas (~1.16x) y refuerza el contorno
    de tinta negra gruesa tipo arcade cel-shaded."""
    if im.width <= 1 or im.height <= 1:
        return im
    if abs(widen_x - 1.0) > 0.01:
        nw = max(1, int(round(im.width * widen_x)))
        im = im.resize((nw, im.height), Image.LANCZOS)
    arr = np.asarray(im).copy()
    alpha = arr[..., 3]
    solid = alpha > 140
    # Contorno exterior de tinta negra estilo arcade (1-2 px alrededor de la silueta)
    dil1 = ndimage.binary_dilation(solid, iterations=1)
    dil2 = ndimage.binary_dilation(solid, iterations=2)
    outer_ring1 = dil1 & (~solid)
    outer_ring2 = dil2 & (~dil1)
    # Oscurecer borde interno para que la línea de contorno se vea firme y negra como en Negro/Abner
    erod1 = ndimage.binary_erosion(solid, iterations=1)
    inner_border = solid & (~erod1)
    arr[inner_border, 0] = (arr[inner_border, 0].astype(np.float32) * 0.35).astype(np.uint8)
    arr[inner_border, 1] = (arr[inner_border, 1].astype(np.float32) * 0.35).astype(np.uint8)
    arr[inner_border, 2] = (arr[inner_border, 2].astype(np.float32) * 0.38).astype(np.uint8)
    # Tinta negra exterior nítida
    arr[outer_ring1, 0] = 18
    arr[outer_ring1, 1] = 18
    arr[outer_ring1, 2] = 24
    arr[outer_ring1, 3] = np.maximum(arr[outer_ring1, 3], 245)
    arr[outer_ring2, 0] = 22
    arr[outer_ring2, 1] = 22
    arr[outer_ring2, 2] = 28
    arr[outer_ring2, 3] = np.maximum(arr[outer_ring2, 3], 135)
    return Image.fromarray(arr, "RGBA")


def pack_frames(
    crops: list[Image.Image],
    scale: float,
    stand_w: float,
    out_dir: str,
    prefix: str,
    cx_mode: str = "ground",
    per_frame_boost: dict[int, float] | None = None,
    widen_x: float = 1.0,
    arcade_ink: bool = False,
) -> tuple[int, int]:
    resized: list[Image.Image] = []
    cxs: list[int] = []
    boosts = per_frame_boost or {}
    for idx, c in enumerate(crops):
        if c.width <= 1 and c.height <= 1:
            resized.append(Image.new("RGBA", (1, 1), (0, 0, 0, 0)))
            cxs.append(0)
            continue
        sc = scale * boosts.get(idx, 1.0)
        if int(round(c.height * sc)) > MAX_SPRITE_H:
            sc = MAX_SPRITE_H / float(c.height)
        nw = max(1, int(round(c.width * sc)))
        nh = max(1, int(round(c.height * sc)))
        r_im = c.resize((nw, nh), Image.LANCZOS)
        if arcade_ink or abs(widen_x - 1.0) > 0.01:
            r_im = apply_arcade_ink_and_build(r_im, widen_x=widen_x)
        resized.append(r_im)
        cxs.append(estimate_body_cx(r_im, stand_w * widen_x, mode=cx_mode))

    half = max(max(cx, r_im.width - cx) for r_im, cx in zip(resized, cxs)) + 16
    anim_w = max(512, ((2 * half + 3) // 4) * 4)
    # Guard against exceeding 2048 width
    if anim_w > 2048:
        extra_sc = 2000.0 / float(anim_w)
        print(f"  WARN {prefix}: clamping anim_w {anim_w} -> 2000 (factor {extra_sc:.3f})")
        resized_clamped = []
        cxs_clamped = []
        for idx, c in enumerate(crops):
            if c.width <= 1 and c.height <= 1:
                resized_clamped.append(c)
                cxs_clamped.append(0)
                continue
            sc = min(scale * boosts.get(idx, 1.0), MAX_SPRITE_H / float(c.height)) * extra_sc
            nw = max(1, int(round(c.width * sc)))
            nh = max(1, int(round(c.height * sc)))
            r_im = c.resize((nw, nh), Image.LANCZOS)
            resized_clamped.append(r_im)
            cxs_clamped.append(estimate_body_cx(r_im, stand_w * extra_sc, mode=cx_mode))
        resized = resized_clamped
        cxs = cxs_clamped
        half = max(max(cx, r_im.width - cx) for r_im, cx in zip(resized, cxs)) + 16
        anim_w = max(512, ((2 * half + 3) // 4) * 4)

    os.makedirs(out_dir, exist_ok=True)
    for idx, (r_im, cx) in enumerate(zip(resized, cxs)):
        canvas = Image.new("RGBA", (anim_w, TARGET_H), (0, 0, 0, 0))
        if r_im.width > 1 or r_im.height > 1:
            px = anim_w // 2 - cx
            py = TARGET_H - BOT_PAD - r_im.height
            canvas.alpha_composite(r_im, (px, py))
        canvas.save(os.path.join(out_dir, f"{prefix}_{idx:02d}.png"), "PNG")
    return anim_w, TARGET_H


def load_rgba_crimson_safe(filename: str) -> np.ndarray:
    from collections import deque
    path = os.path.join(BASE, filename)
    rgb = np.asarray(Image.open(path).convert("RGB"))
    H, W = rgb.shape[:2]
    r, g, b = rgb[..., 0].astype(np.float32), rgb[..., 1].astype(np.float32), rgb[..., 2].astype(np.float32)
    mag_excess = np.minimum(r, b) - g
    is_pure_mag = (mag_excess > 65.0) & (r > 140.0) & (b > 140.0) & (np.abs(r - b) < 85.0)
    vis = np.zeros((H, W), dtype=bool)
    q = deque()
    for x in range(W):
        for y in (0, H - 1):
            if is_pure_mag[y, x] and not vis[y, x]:
                vis[y, x] = True
                q.append((y, x))
    for y in range(H):
        for x in (0, W - 1):
            if is_pure_mag[y, x] and not vis[y, x]:
                vis[y, x] = True
                q.append((y, x))
    while q:
        cy, cx = q.popleft()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < H and 0 <= nx < W and not vis[ny, nx] and is_pure_mag[ny, nx]:
                vis[ny, nx] = True
                q.append((ny, nx))
    enclosed_mag = (mag_excess > 95.0) & (r > 175.0) & (b > 175.0) & (np.abs(r - b) < 60.0)
    bg_mask = vis | enclosed_mag
    ring = ndimage.binary_dilation(bg_mask, iterations=2) & (~bg_mask)
    edge_mag = ring & (mag_excess > 18.0) & (b > 95.0) & (np.abs(r - b) < 95.0)
    alpha = np.where(bg_mask, 0.0, np.where(edge_mag, np.clip(1.0 - (mag_excess - 18.0) / 55.0, 0.25, 1.0), 1.0))
    clean_r = np.where(edge_mag, np.minimum(r, g + 22.0), r)
    clean_b = np.where(edge_mag, np.minimum(b, g + 22.0), b)
    out = np.zeros((H, W, 4), dtype=np.uint8)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    return out


def load_rgba(filename: str) -> np.ndarray:
    path = os.path.join(BASE, filename)
    return b1.remove_magenta(np.asarray(Image.open(path).convert("RGB")))


def process_profe() -> None:
    stand_w = 165.0
    print("=== Rebuilding PROFE (base) ===")
    for anim, fn in PROFE_SHEETS.items():
        rgba = load_rgba_crimson_safe(fn) if anim == "cast_sudo" else load_rgba(fn)
        H, W = rgba.shape[:2]
        rh = H // 2
        raw_cells = slice_by_gaps(rgba)
        if anim == "cast_sudo":
            cells = [clean_preserve_vfx(c, border_max_area=800) for c in raw_cells]
        else:
            cells = [clean_keep_largest(c) for c in raw_cells]

        crops = [tight_crop(c) for c in cells]
        hs = [c.height for c in crops if c.height > 1]
        f0_h = crops[0].height
        if anim in ("jump", "jump_fwd", "jump_back", "air"):
            ref_h = float(max(hs))
            scale = 446.0 / ref_h
        elif anim in ("cast_sudo", "heavy"):
            ref_h = float(crops[7].height) if crops[7].height > 0 else float(max(hs))
            scale = 446.0 / ref_h
        elif anim == "ko":
            if max(hs) > 220:
                scale = 446.0 / float(max(hs))
            else:
                scale = 446.0 / (float(rh) * 0.88)
        else:
            ref_h = float(f0_h) if f0_h >= 0.90 * float(max(hs)) else float(max(hs))
            scale = 446.0 / ref_h

        cx_mode = "center" if anim in ("jump", "jump_fwd", "jump_back", "ko") else ("air" if anim == "air" else "ground")
        # Las hojas verticales (764x1024) eran más delgadas; las ensanchamos ~1.16x y aplicamos tinta arcade
        is_portrait_sheet = H > W
        widen = 1.16 if is_portrait_sheet else 1.04
        out_dir = os.path.join(OUT_PROFE, anim)
        aw, ah = pack_frames(crops, scale, stand_w, out_dir, anim, cx_mode=cx_mode, widen_x=widen, arcade_ink=True)
        print(f"  profe/{anim:10s} scale={scale:.2f} widen={widen:.2f} canvas={aw}x{ah} scaled_h={[min(MAX_SPRITE_H, int(round(c.height*scale))) for c in crops]}")

    # Sweep base (from fix_profe_sweep_and_base.py boxes)
    sw_rgba = load_rgba("media_1795098441755_73cc2a43.jpg")
    SH, SW = sw_rgba.shape[:2]

    def crop_frac(x0f: float, y0f: float, x1f: float, y1f: float) -> np.ndarray:
        sub = sw_rgba[int(SH * y0f):int(SH * y1f), int(SW * x0f):int(SW * x1f)].copy()
        return clean_keep_largest(sub)

    f0 = crop_frac(0.00, 0.01, 0.255, 0.43)
    f1 = crop_frac(0.248, 0.02, 0.50, 0.34)
    f2 = crop_frac(0.495, 0.01, 1.00, 0.325)
    f_guard = crop_frac(0.745, 0.52, 1.00, 1.00)
    seq = [f_guard, f0, f1, f2, f2, f1, f0, f_guard]
    sw_crops = [tight_crop(c) for c in seq]
    guard_h = sw_crops[0].height
    scale_sw = 446.0 / float(guard_h)
    aw, ah = pack_frames(
        sw_crops,
        scale_sw,
        stand_w,
        os.path.join(OUT_PROFE, "sweep"),
        "sweep",
        per_frame_boost={2: 1.18, 5: 1.18},
        widen_x=1.14,
        arcade_ink=True,
    )
    print(f"  profe/sweep      scale={scale_sw:.2f} canvas={aw}x{ah} scaled_h={[int(round(c.height*scale_sw)) for c in sw_crops]}")


def process_profe_domain() -> None:
    stand_w = 275.0
    print("=== Rebuilding PROFE_DOMAIN (Gear 5 + SSJ) ===")
    idle_scale = 480.0 / 268.0
    for anim, fn in DOMAIN_SHEETS.items():
        rgba = load_rgba(fn)
        H, W = rgba.shape[:2]
        if anim == "heavy":
            ry = 284
            boxes = [
                (0, 0, 205, ry), (205, 0, 425, ry), (425, 0, 686, ry), (686, 0, W, ry),
                (0, ry, 336, H), (336, ry, 543, H), (543, ry, 750, H), (750, ry, W, H),
            ]
            raw_cells = [rgba[y0:y1, x0:x1].copy() for (x0, y0, x1, y1) in boxes]
            cells = []
            for idx, c in enumerate(raw_cells):
                c_cl = clean_preserve_vfx(c)
                if idx in (3, 4):
                    sh, sw = c_cl.shape[:2]
                    mask = c_cl[..., 3] > 20
                    labeled, n = ndimage.label(mask, structure=np.ones((3, 3)))
                    for lbl_i in range(1, n + 1):
                        _, xs_i = np.where(labeled == lbl_i)
                        if idx == 3 and xs_i.min() <= 3 and xs_i.max() < 55:
                            c_cl[labeled == lbl_i, 3] = 0
                        if idx == 4 and xs_i.max() >= sw - 4 and xs_i.min() > sw - 70:
                            c_cl[labeled == lbl_i, 3] = 0
                cells.append(c_cl)
        elif anim == "cast_sudo":
            fg = rgba[..., 3] > 20
            ry = find_row_split(fg)
            top_xs = find_col_splits(fg[0:ry, :], W)
            raw_cells = [rgba[0:ry, top_xs[c]:top_xs[c + 1]].copy() for c in range(4)]
            raw_cells.append(rgba[ry:H, 0:600].copy())
            raw_cells.append(rgba[ry:H, 0:600].copy())
            raw_cells.append(rgba[ry:H, 600:820].copy())
            raw_cells.append(rgba[ry:H, 820:W].copy())
            cells = [clean_preserve_vfx(c) for c in raw_cells]
        else:
            raw_cells = slice_by_gaps(rgba)
            cells = [clean_preserve_vfx(c) for c in raw_cells]

        if anim == "idle":
            cells = [cells[2], cells[3], cells[6], cells[7], cells[5], cells[6], cells[3], cells[2]]

        crops = [tight_crop(c) for c in cells]
        hs = [c.height for c in crops if c.height > 1]
        if anim in ("jump", "jump_fwd", "jump_back", "air"):
            scale = 480.0 / float(max(hs))
        elif anim == "sweep":
            scale = 480.0 / float(crops[7].height)
        elif anim == "ko":
            scale = idle_scale
        else:
            ref_h = float(crops[0].height) if crops[0].height > 0 else float(max(hs))
            scale = 480.0 / ref_h
            if anim == "idle":
                idle_scale = scale

        cx_mode = "center" if anim in ("jump", "jump_fwd", "jump_back", "ko") else ("air" if anim == "air" else "ground")
        boost_map = {
            "air": {3: 1.22, 4: 1.22},
            "jump_fwd": {2: 1.18, 3: 1.18},
            "jump": {0: 1.18},
        }.get(anim)
        out_dir = os.path.join(OUT_DOMAIN, anim)
        aw, ah = pack_frames(crops, scale, stand_w, out_dir, anim, cx_mode=cx_mode, per_frame_boost=boost_map)
        print(f"  dom/{anim:10s}   scale={scale:.2f} canvas={aw}x{ah} scaled_h={[min(MAX_SPRITE_H, int(round(c.height*scale*(boost_map or {}).get(i, 1.0)))) for i, c in enumerate(crops)]}")


def main() -> None:
    process_profe()
    process_profe_domain()


if __name__ == "__main__":
    main()
