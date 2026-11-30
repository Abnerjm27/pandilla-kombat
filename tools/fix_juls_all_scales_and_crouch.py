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
    resolve_sheet,
)
from fix_juls_smart_extract import extract_sheet_smart, copy_anim


NEW_CROUCH_PATH = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1795299580857_87d0c683.jpg"


def clean_stray_far_islands(f_img: Image.Image, max_dist_px: float = 220.0) -> Image.Image:
    """Keep main character + nearby VFX, drop far tiny/stray specks that inflate bbox."""
    arr = np.array(f_img)
    a = arr[..., 3] > 20
    lbl, n = ndimage.label(a)
    if n <= 1:
        return f_img
    sizes = ndimage.sum(a, lbl, range(1, n + 1))
    main_id = int(np.argmax(sizes)) + 1
    ys_m, xs_m = np.where(lbl == main_id)
    mx0, mx1 = xs_m.min(), xs_m.max()
    my0, my1 = ys_m.min(), ys_m.max()

    slices = ndimage.find_objects(lbl)
    keep = (lbl == main_id)
    for cid in range(1, n + 1):
        if cid == main_id:
            continue
        area = sizes[cid - 1]
        if area < 40:
            continue
        sl = slices[cid - 1]
        if sl is None:
            continue
        cy = (sl[0].start + sl[0].stop) * 0.5
        cx = (sl[1].start + sl[1].stop) * 0.5
        # Distance to main body bounding box
        dx = max(0.0, mx0 - cx, cx - mx1)
        dy = max(0.0, my0 - cy, cy - my1)
        if (dx * dx + dy * dy) ** 0.5 <= max_dist_px:
            keep |= (lbl == cid)

    arr[~keep, 3] = 0
    return Image.fromarray(arr, "RGBA")


def save_anim_uniform_body_scale(out_root: str, anim: str, frames: list[Image.Image], scale_by_standing_frames: bool = True) -> None:
    cleaned = [clean_stray_far_islands(f, max_dist_px=190.0 if anim == "jump_fwd" else 230.0) for f in frames]
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for f in cleaned]
    valid = [b for b in boxes if b]
    if not valid:
        raise RuntimeError(f"Empty anim {anim}")

    hs = [b[3] - b[1] if b else 0 for b in boxes]
    ws = [b[2] - b[0] if b else 0 for b in boxes]

    if scale_by_standing_frames:
        # Use frames 0 and 7 (or median of compact frames) so wide/tall mid-swing VFX don't shrink the body!
        ref_hs = [hs[i] for i in (0, 1, 7) if hs[i] > 0]
        # Avoid picking an artificially tall aura frame over a normal standing frame
        ref_h = float(np.median(ref_hs)) if ref_hs else float(max(hs))
        scale = TARGET_STAND_H / ref_h
    else:
        scale = TARGET_STAND_H / float(max(hs))

    out_dir = os.path.join(out_root, anim)
    os.makedirs(out_dir, exist_ok=True)
    for f in os.listdir(out_dir):
        if f.endswith(".png"):
            os.remove(os.path.join(out_dir, f))

    for i, f_img in enumerate(cleaned):
        bb = boxes[i]
        canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        if bb:
            crop = f_img.crop(bb)
            nw = max(1, int(round(crop.width * scale)))
            nh = max(1, int(round(crop.height * scale)))
            resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
            # If VFX makes width > CELL, keep character centered or clamp inside 512x512 cleanly
            x = (CELL - nw) // 2
            y = BASELINE - nh
            # Clip if oversized VFX exceeds canvas bounds instead of shrinking character
            src_x0 = max(0, -x)
            src_y0 = max(0, -y)
            dst_x0 = max(0, x)
            dst_y0 = max(0, y)
            copy_w = min(nw - src_x0, CELL - dst_x0)
            copy_h = min(nh - src_y0, CELL - dst_y0)
            if copy_w > 0 and copy_h > 0:
                part = resized.crop((src_x0, src_y0, src_x0 + copy_w, src_y0 + copy_h))
                canvas.paste(part, (dst_x0, dst_y0), part)
        canvas.save(os.path.join(out_dir, f"{anim}_{i:02d}.png"))


def main() -> None:
    # 1. Re-install ALL juls base animations using body-preserving scale
    for anim, pat, _ in BASE_SHEETS:
        if anim == "crouch":
            frames = extract_sheet_smart(NEW_CROUCH_PATH)
            # Frame 0 is standing transition -> use frame 0 height as TARGET_STAND_H!
            save_anim_uniform_body_scale(OUT_BASE, "crouch", frames, scale_by_standing_frames=False)
            print("Installed NEW juls crouch from uploaded sheet!")
        else:
            frames = extract_sheet_smart(resolve_sheet(pat))
            use_stand = anim not in ("ko", "crouch")
            save_anim_uniform_body_scale(OUT_BASE, anim, frames, scale_by_standing_frames=use_stand)
            print("Scaled juls:", anim)

    # Keep idle flicker fix
    shutil.copy2(os.path.join(OUT_BASE, "idle", "idle_02.png"), os.path.join(OUT_BASE, "idle", "idle_03.png"))
    shutil.copy2(os.path.join(OUT_BASE, "idle", "idle_06.png"), os.path.join(OUT_BASE, "idle", "idle_07.png"))
    copy_anim(OUT_BASE, "cast_sudo", "cast_code")
    copy_anim(OUT_BASE, "cast_sudo", "coldbrew")

    # 2. Re-install ALL juls_domain animations using body-preserving scale
    for anim, pat, _ in DOMAIN_SHEETS:
        frames = extract_sheet_smart(resolve_sheet(pat))
        use_stand = anim not in ("ko", "crouch")
        save_anim_uniform_body_scale(OUT_DOMAIN, anim, frames, scale_by_standing_frames=use_stand)
        print("Scaled juls_domain:", anim)

    copy_anim(OUT_DOMAIN, "cast_sudo", "cast_code")
    copy_anim(OUT_DOMAIN, "cast_sudo", "coldbrew")
    copy_anim(OUT_DOMAIN, "crouch", "block")
    copy_anim(OUT_DOMAIN, "jump", "jump_back")
    print("DONE fixing Juls crouch + all Juls & Juls Domain scales!")


if __name__ == "__main__":
    main()
