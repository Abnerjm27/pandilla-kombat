"""Auditoría visual y geométrica de escala, línea de cabeza y cero recortes para personajes."""

from __future__ import annotations

import argparse
import glob
import math
import os
import sys
from typing import Iterable

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CHARS_ROOT = os.path.join(PROJECT_ROOT, "assets", "characters")
REFS_ROOT = os.path.join(PROJECT_ROOT, "referencias_personajes")
BASELINE = 488
CELL_H = 512

ANIM_ORDER = [
    "idle", "walk", "crouch", "jump", "jump_fwd", "jump_back",
    "l1", "l2", "l3", "heavy", "sweep", "air",
    "block", "hitstun", "ko", "espresso", "cast_sudo", "throw",
]

STAND_START_ANIMS = {
    "idle", "walk", "crouch", "l1", "l2", "l3", "heavy",
    "sweep", "block", "hitstun", "espresso", "cast_sudo", "throw",
}
GROUNDED_ANIMS = STAND_START_ANIMS | {"ko"}


def core_body_mask(img: Image.Image) -> np.ndarray:
    """Detecta cuerpo/cabeza/cuernos/ropa oscura ignorando halos brillantes de VFX cian/blanco."""
    rgba = np.asarray(img)
    alpha = rgba[..., 3] > 30
    r = rgba[..., 0].astype(np.int16)
    g = rgba[..., 1].astype(np.int16)
    b = rgba[..., 2].astype(np.int16)
    is_glow_vfx = (g > r + 28) & (b > r + 20) & ((g + b) > 250)
    mask = alpha & (~is_glow_vfx)
    lbl, n = ndimage.label(ndimage.binary_dilation(mask, iterations=2))
    if n > 0:
        sizes = ndimage.sum(mask, lbl, range(1, n + 1))
        max_s = max(sizes)
        keep = np.zeros_like(mask)
        for cid, s in enumerate(sizes, 1):
            if s >= max(80.0, max_s * 0.12):
                keep |= (lbl == cid) & mask
        mask = keep
    if not mask.any():
        mask = alpha
    return mask


def mask_bbox(mask: np.ndarray) -> tuple[int, int, int, int] | None:
    ys, xs = np.where(mask)
    if len(xs) == 0:
        return None
    return (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)


def measure_head_width(img: Image.Image) -> int:
    """Estima el ancho de la cabeza (franja superior 5%..22% del cuerpo sin contar cuernos aislados)."""
    mask = core_body_mask(img)
    bb = mask_bbox(mask)
    if bb is None:
        return 0
    x0, y0, x1, y1 = bb
    bh = y1 - y0
    if bh < 40:
        return 0
    hy0 = y0 + int(bh * 0.06)
    hy1 = y0 + int(bh * 0.22)
    band = mask[hy0:hy1, x0:x1]
    ys, xs = np.where(band)
    if len(xs) == 0:
        return 0
    return int(xs.max() - xs.min() + 1)


def count_border_clips(img: Image.Image) -> tuple[int, int]:
    """Cuenta píxeles opacos de cuerpo tocando y==0 (top_clip) o x==0 / x==W-1 (side_clip)."""
    mask = core_body_mask(img)
    top_clip = int(mask[0, :].sum())
    side_clip = int(mask[:, 0].sum() + mask[:, -1].sum())
    return (top_clip, side_clip)


def _anim_dirs(char_dir: str) -> list[str]:
    present = [d for d in os.listdir(char_dir) if os.path.isdir(os.path.join(char_dir, d))]
    ordered = [a for a in ANIM_ORDER if a in present]
    extras = sorted(d for d in present if d not in ANIM_ORDER and d not in ("cast_code", "coldbrew", "win"))
    return ordered + extras


def _load_anim_frames(anim_dir: str) -> list[Image.Image]:
    files = sorted(glob.glob(os.path.join(anim_dir, "*.png")))
    return [Image.open(p).convert("RGBA") for p in files]


def _rescale_anim_to_ref(frames: list[Image.Image], anim: str, ref_h: float, ref_head_y: int) -> list[Image.Image]:
    """Reescala la animación para alinear f0 a HEAD_TOP_Y sin recortar manos alzadas ni pies."""
    if not frames:
        return frames
    f0_bb = mask_bbox(core_body_mask(frames[0]))
    if f0_bb is None or (f0_bb[3] - f0_bb[1]) < 40:
        return frames
    scale = ref_h / float(f0_bb[3] - f0_bb[1])

    # Nunca recortar partes alzadas del cuerpo (manos arriba en heavy, cuernos en jump, etc.)
    raw_full_bbs = [f.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox() for f in frames]
    raw_core_bbs = [mask_bbox(core_body_mask(f)) for f in frames]
    for cb in raw_core_bbs:
        if cb is not None and (cb[3] - cb[1]) > 10:
            scale = min(scale, float(BASELINE - 6) / float(cb[3] - cb[1]))

    req_half_w = 256.0
    placed: list[tuple[Image.Image, float, float] | None] = []
    for f, bb, cb in zip(frames, raw_full_bbs, raw_core_bbs):
        if bb is None:
            placed.append(None)
            continue
        crop = f.crop(bb)
        nw = max(1, int(round(crop.width * scale)))
        nh = max(1, int(round(crop.height * scale)))
        resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
        if cb is not None:
            cx = ((cb[0] + cb[2]) * 0.5 - bb[0]) * scale
            bot = (cb[3] - bb[1]) * scale if anim in GROUNDED_ANIMS else float(nh)
        else:
            cx = nw * 0.5
            bot = float(nh)
        req_half_w = max(req_half_w, cx + 6.0, (nw - cx) + 6.0)
        placed.append((resized, cx, bot))

    w_out = max(512, int(math.ceil((req_half_w * 2.0) / 16.0)) * 16)
    out: list[Image.Image] = []
    for item in placed:
        canvas = Image.new("RGBA", (w_out, CELL_H), (0, 0, 0, 0))
        if item is not None:
            resized, cx, bot = item
            x = int(round(w_out * 0.5 - cx))
            y = max(2, int(round(BASELINE - bot)))
            if y + resized.height > CELL_H:
                y = max(0, CELL_H - resized.height)
            canvas.paste(resized, (x, y), resized)
        out.append(canvas)
    return out


def audit_character(char_name: str, do_fix: bool = False, out_png: str | None = None) -> tuple[bool, list[str]]:
    char_dir = os.path.join(CHARS_ROOT, char_name)
    idle0_path = os.path.join(char_dir, "idle", "idle_00.png")
    if not os.path.exists(idle0_path):
        raise FileNotFoundError(f"No existe {idle0_path}")

    idle0 = Image.open(idle0_path).convert("RGBA")
    idle_bb = mask_bbox(core_body_mask(idle0))
    if idle_bb is None:
        raise RuntimeError(f"{idle0_path} está vacío")
    ref_head_y = idle_bb[1]
    ref_h = float(idle_bb[3] - idle_bb[1])
    ref_head_w = measure_head_width(idle0)

    print(f"\n=== AUDIT ESCALA PERSONAJE: {char_name} | HEAD_TOP_Y={ref_head_y} | STAND_H={ref_h:.0f} | BASELINE={BASELINE} | HEAD_W={ref_head_w} ===")
    print(f"  {'ANIM':<11} {'N':>2} {'W':>4} {'F0_TOP':>6} {'dHEAD':>6} {'H_MIN-H_MAX':>11} {'BOT':>7} {'CLIP(T/S)':>9}  ESTADO")
    print("  " + "-" * 78)

    issues: list[str] = []
    visual_rows: list[tuple[str, Image.Image, Image.Image, list[str]]] = []

    for anim in _anim_dirs(char_dir):
        anim_dir = os.path.join(char_dir, anim)
        frames = _load_anim_frames(anim_dir)
        if not frames:
            continue

        f0_bb = mask_bbox(core_body_mask(frames[0]))
        f0_h = (f0_bb[3] - f0_bb[1]) if f0_bb else 0
        if do_fix and anim in STAND_START_ANIMS and anim != "idle" and f0_h > 40:
            ratio_diff = abs(f0_h - ref_h) / max(1.0, ref_h)
            if ratio_diff > 0.04:
                frames = _rescale_anim_to_ref(frames, anim, ref_h, ref_head_y)
                for idx, fr in enumerate(frames):
                    fr.save(os.path.join(anim_dir, f"{anim}_{idx:02d}.png"))
                f0_bb = mask_bbox(core_body_mask(frames[0]))

        tops, bots, hs = [], [], []
        top_clips, side_clips = 0, 0
        for fr in frames:
            cb = mask_bbox(core_body_mask(fr))
            if cb:
                tops.append(cb[1])
                bots.append(cb[3])
                hs.append(cb[3] - cb[1])
            tc, sc = count_border_clips(fr)
            top_clips += tc
            side_clips += sc

        f0_top = f0_bb[1] if f0_bb else 0
        dhead = f0_top - ref_head_y
        anim_warns: list[str] = []

        if anim in STAND_START_ANIMS and abs(dhead) > 14:
            anim_warns.append(f"f0_head_delta({dhead:+d})")
        if top_clips > 6:
            anim_warns.append(f"top_clip({top_clips}px)")
        if side_clips > 10:
            anim_warns.append(f"side_clip({side_clips}px)")
        if anim in GROUNDED_ANIMS and bots and max(bots) > 495:
            anim_warns.append(f"bot_over({max(bots)})")
        if anim in GROUNDED_ANIMS and bots and min(bots) < 476 and anim not in ("heavy", "l3"):
            anim_warns.append(f"bot_float({min(bots)})")
        if anim == "crouch" and len(tops) >= 8:
            if tops[-1] < f0_top + 40:
                anim_warns.append(f"crouch_did_not_stay_low(00:{f0_top}->07:{tops[-1]})")
            low_peak = max(tops[2:7])
            if tops[-1] < low_peak - 25:
                anim_warns.append(f"crouch_popped_up(peak:{low_peak}->07:{tops[-1]})")
        if anim == "crouch" and len(frames) >= 4 and ref_head_w > 0:
            c_hw = measure_head_width(frames[-1])
            hw_ratio = (c_hw - ref_head_w) / float(ref_head_w)
            if abs(hw_ratio) > 0.12:
                anim_warns.append(f"crouch_head_w({c_hw} vs {ref_head_w})")

        status = "OK" if not anim_warns else ", ".join(anim_warns)
        if anim_warns:
            issues.extend([f"{anim}: {w}" for w in anim_warns])

        peak_idx = 0 if anim in ("idle", "walk") else (len(frames) - 1 if anim in ("crouch", "ko") else min(3, len(frames) - 1))
        if anim in ("heavy", "cast_sudo", "l2", "l3", "sweep"):
            peak_idx = min(4, len(frames) - 1)
        visual_rows.append((anim, frames[0], frames[peak_idx], anim_warns))
        print(f"  {anim:<11} {len(frames):>2} {frames[0].width:>4} {f0_top:>6} {dhead:>+6d} {min(hs):>5}-{max(hs):<5} {max(bots):>7} {top_clips:>4}/{side_clips:<4}  {status}")

    # Generar hoja visual con línea roja HEAD_TOP_Y y línea verde BASELINE = 488
    if out_png is None:
        os.makedirs(REFS_ROOT, exist_ok=True)
        out_png = os.path.join(REFS_ROOT, f"{char_name}_scale_audit.png")

    cw, ch = 220, 220
    v_sc = ch / float(CELL_H)
    red_y = int(round(ref_head_y * v_sc))
    green_y = int(round(BASELINE * v_sc))
    cols = 6  # 3 animaciones por fila × 2 frames (00 + pico)
    n_rows = max(1, math.ceil(len(visual_rows) / 3.0))
    sheet = Image.new("RGBA", (cols * cw, n_rows * (ch + 24)), (22, 26, 36, 255))
    draw = ImageDraw.Draw(sheet)

    for idx, (anim, f0, fpk, warns) in enumerate(visual_rows):
        r = idx // 3
        c_pair = (idx % 3) * 2
        y0 = r * (ch + 24)
        for sub_i, (fr, suffix) in enumerate([(f0, "00"), (fpk, "pk")]):
            x0 = (c_pair + sub_i) * cw
            nw = int(round(fr.width * v_sc))
            rim = fr.resize((nw, ch), Image.Resampling.LANCZOS)
            if nw > cw:
                cx0 = (nw - cw) // 2
                rim = rim.crop((cx0, 0, cx0 + cw, ch))
                px = 0
            else:
                px = (cw - nw) // 2
            sheet.paste(rim, (x0 + px, y0), rim)
            draw.line((x0, y0 + red_y, x0 + cw - 1, y0 + red_y), fill=(255, 70, 70, 210), width=1)
            draw.line((x0, y0 + green_y, x0 + cw - 1, y0 + green_y), fill=(70, 255, 130, 210), width=1)
            border_col = (255, 100, 100, 255) if warns else (60, 72, 92, 255)
            draw.rectangle((x0, y0, x0 + cw - 1, y0 + ch + 23), outline=border_col)
            lbl = f"{anim}_{suffix}" + ("" if sub_i == 0 or not warns else " !")
            draw.text((x0 + 6, y0 + ch + 5), lbl, fill=(255, 150, 150, 255) if warns else (220, 240, 255, 255))

    sheet.save(out_png)
    print(f"  Hoja guía (rojo=HEAD_TOP_Y:{ref_head_y}, verde=suelo:{BASELINE}) -> {out_png}")
    return (len(issues) == 0, issues)


def _iter_targets(targets: Iterable[str], all_chars: bool) -> list[str]:
    if all_chars:
        return sorted(
            d for d in os.listdir(CHARS_ROOT)
            if os.path.isdir(os.path.join(CHARS_ROOT, d))
            and os.path.exists(os.path.join(CHARS_ROOT, d, "idle", "idle_00.png"))
        )
    return list(targets)


def main() -> int:
    ap = argparse.ArgumentParser(description="Audita escala de cabeza, baseline y recortes en personajes 2D.")
    ap.add_argument("chars", nargs="*", help="Carpetas bajo assets/characters/ (ej. rrota_domain sergio)")
    ap.add_argument("--all", action="store_true", help="Auditar todos los personajes y formas")
    ap.add_argument("--fix", action="store_true", help="Reescalar animaciones cuyo frame 00 difiera >4%% de idle_00 sin recortar extremidades")
    ap.add_argument("--out", default=None, help="Ruta PNG de salida para hoja guía (solo cuando se pasa 1 personaje)")
    args = ap.parse_args()

    targets = _iter_targets(args.chars, args.all)
    if not targets:
        ap.print_help()
        return 1

    ok_cnt = 0
    for ch in targets:
        ok, _ = audit_character(ch, do_fix=args.fix, out_png=args.out if len(targets) == 1 else None)
        if ok:
            ok_cnt += 1
    print(f"\nResumen escala: {ok_cnt}/{len(targets)} cumplen 100% Regla 7.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
