import glob
import os
import shutil
import numpy as np
from PIL import Image
from scipy import ndimage

from install_juls_all import (
    BASE_SHEETS,
    DOMAIN_SHEETS,
    OUT_BASE,
    OUT_DOMAIN,
    BASELINE,
    CELL,
    TARGET_STAND_H,
    remove_magenta_preserve_crimson,
    resolve_sheet,
)


def extract_row_frames_smart(row_rgba: np.ndarray, n_cols: int = 4) -> list[Image.Image]:
    """Extract n_cols frames from a row using connected components + optimal valley cuts."""
    h, w, _ = row_rgba.shape
    cw = w / float(n_cols)
    alpha = row_rgba[..., 3] > 20

    # Find optimal vertical split lines near 1/4, 2/4, 3/4 in a +-12% cw window
    splits = [0]
    for k in range(1, n_cols):
        nominal = int(round(k * cw))
        win = int(round(cw * 0.14))
        lo = max(splits[-1] + 20, nominal - win)
        hi = min(w - 20, nominal + win)
        col_ink = alpha[:, lo:hi].sum(axis=0)
        # Prefer minimum ink closest to nominal if tied at 0
        min_val = int(col_ink.min())
        best_idxs = np.where(col_ink == min_val)[0] + lo
        best_x = int(best_idxs[np.argmin(np.abs(best_idxs - nominal))])
        splits.append(best_x)
    splits.append(w)

    # Label connected components in the row
    lbl, n_comp = ndimage.label(alpha)
    if n_comp == 0:
        return [Image.new("RGBA", (int(cw), h), (0, 0, 0, 0)) for _ in range(n_cols)]

    sizes = ndimage.sum(alpha, lbl, range(1, n_comp + 1))
    slices = ndimage.find_objects(lbl)

    # Identify main body component for each cell k (largest component whose x-center falls in cell k)
    cell_centers = [(splits[k] + splits[k + 1]) * 0.5 for k in range(n_cols)]
    main_cx = list(cell_centers)

    comp_info = []
    for cid in range(1, n_comp + 1):
        area = float(sizes[cid - 1])
        if area < 24:
            continue
        sl = slices[cid - 1]
        if sl is None:
            continue
        ys, xs = sl
        # Compute centroid x
        sub = lbl[ys, xs] == cid
        xs_idx = np.where(sub)[1] + xs.start
        cx = float(xs_idx.mean())
        comp_info.append((cid, area, ys, xs, cx, xs.start, xs.stop))

    for k in range(n_cols):
        best_a = -1.0
        for cid, area, ys, xs, cx, x0, x1 in comp_info:
            if splits[k] <= cx < splits[k + 1] and area > best_a:
                best_a = area
                main_cx[k] = cx

    # Assign each component to a frame k
    frame_masks = [np.zeros((h, w), dtype=bool) for _ in range(n_cols)]
    for cid, area, ys, xs, cx, x0, x1 in comp_info:
        # Which cell does the centroid fall into?
        k_split = 0
        for k in range(n_cols):
            if splits[k] <= cx < splits[k + 1]:
                k_split = k
                break
        # For large components (body/limbs > 2500 px), assign by nearest main_cx
        # so an extended leg or sword doesn't get sliced off or stolen
        if area > 2500:
            k_owner = int(np.argmin([abs(cx - m) for m in main_cx]))
        else:
            # Small/medium VFX or debris: if it's in cell k_split, check if it's actually
            # touching/near the outer edge of cell k_split and much closer to neighbor main_cx
            dist_self = abs(cx - main_cx[k_split])
            k_owner = k_split
            for kn in (k_split - 1, k_split + 1):
                if 0 <= kn < n_cols:
                    dist_n = abs(cx - main_cx[kn])
                    # Only reassign to left neighbor if it's near the left split (bleed from previous frame's right VFX)
                    if kn == k_split - 1 and (cx - splits[k_split]) < cw * 0.22 and dist_n < dist_self * 1.15:
                        k_owner = kn
                    # Or right neighbor if near the right split
                    elif kn == k_split + 1 and (splits[k_split + 1] - cx) < cw * 0.16 and dist_n < dist_self * 0.85:
                        k_owner = kn
        sub = lbl[ys, xs] == cid
        frame_masks[k_owner][ys, xs] |= sub

    frames = []
    for k in range(n_cols):
        m = frame_masks[k]
        ys_nz, xs_nz = np.where(m)
        if len(xs_nz) == 0:
            frames.append(Image.new("RGBA", (int(cw), h), (0, 0, 0, 0)))
            continue
        x0, x1 = int(xs_nz.min()), int(xs_nz.max()) + 1
        y0, y1 = int(ys_nz.min()), int(ys_nz.max()) + 1
        out = np.zeros((y1 - y0, x1 - x0, 4), dtype=np.uint8)
        sub_m = m[y0:y1, x0:x1]
        out[sub_m] = row_rgba[y0:y1, x0:x1][sub_m]
        frames.append(Image.fromarray(out, "RGBA"))
    return frames


def extract_sheet_smart(sheet_path: str) -> list[Image.Image]:
    src = Image.open(sheet_path).convert("RGB")
    arr = remove_magenta_preserve_crimson(np.asarray(src))
    H, W, _ = arr.shape
    # Find optimal horizontal split between row 0 and row 1 near H // 2
    alpha = arr[..., 3] > 20
    nom_y = H // 2
    win_y = int(H * 0.08)
    row_ink = alpha[nom_y - win_y : nom_y + win_y, :].sum(axis=1)
    min_y = int(row_ink.min())
    best_ys = np.where(row_ink == min_y)[0] + (nom_y - win_y)
    split_y = int(best_ys[np.argmin(np.abs(best_ys - nom_y))])

    top_frames = extract_row_frames_smart(arr[:split_y, :], 4)
    bot_frames = extract_row_frames_smart(arr[split_y:, :], 4)
    return top_frames + bot_frames


def reinstall_anim(out_root: str, anim: str, pattern: str) -> None:
    sheet_path = resolve_sheet(pattern)
    frames = extract_sheet_smart(sheet_path)
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in frames]
    valid = [b for b in boxes if b]
    max_h = max(b[3] - b[1] for b in valid)
    max_w = max(b[2] - b[0] for b in valid)
    scale = min(TARGET_STAND_H / float(max_h), 504.0 / float(max_w))

    out_dir = os.path.join(out_root, anim)
    os.makedirs(out_dir, exist_ok=True)
    for f in os.listdir(out_dir):
        if f.endswith(".png"):
            os.remove(os.path.join(out_dir, f))

    for i, f_img in enumerate(frames):
        bb = boxes[i]
        canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        if bb:
            crop = f_img.crop(bb)
            nw = max(1, int(round(crop.width * scale)))
            nh = max(1, int(round(crop.height * scale)))
            resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
            x = (CELL - nw) // 2
            y = BASELINE - nh
            canvas.paste(resized, (x, y), resized)
        canvas.save(os.path.join(out_dir, f"{anim}_{i:02d}.png"))


def copy_anim(root: str, src_anim: str, dst_anim: str) -> None:
    sdir = os.path.join(root, src_anim)
    ddir = os.path.join(root, dst_anim)
    os.makedirs(ddir, exist_ok=True)
    for f in os.listdir(ddir):
        if f.endswith(".png"):
            os.remove(os.path.join(ddir, f))
    for i, f in enumerate(sorted(glob.glob(os.path.join(sdir, "*.png")))):
        shutil.copy2(f, os.path.join(ddir, f"{dst_anim}_{i:02d}.png"))


def main() -> None:
    for anim, pat, _ in BASE_SHEETS:
        reinstall_anim(OUT_BASE, anim, pat)
        print("Re-extracted juls:", anim)
    # Fix juls idle flicker on 03 and 07
    shutil.copy2(os.path.join(OUT_BASE, "idle", "idle_02.png"), os.path.join(OUT_BASE, "idle", "idle_03.png"))
    shutil.copy2(os.path.join(OUT_BASE, "idle", "idle_06.png"), os.path.join(OUT_BASE, "idle", "idle_07.png"))
    copy_anim(OUT_BASE, "cast_sudo", "cast_code")
    copy_anim(OUT_BASE, "cast_sudo", "coldbrew")

    for anim, pat, _ in DOMAIN_SHEETS:
        reinstall_anim(OUT_DOMAIN, anim, pat)
        print("Re-extracted juls_domain:", anim)
    copy_anim(OUT_DOMAIN, "cast_sudo", "cast_code")
    copy_anim(OUT_DOMAIN, "cast_sudo", "coldbrew")
    copy_anim(OUT_DOMAIN, "crouch", "block")
    copy_anim(OUT_DOMAIN, "jump", "jump_back")
    print("DONE re-extracting all Juls & Juls Domain sprites cleanly!")


if __name__ == "__main__":
    main()
