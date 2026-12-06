"""Normaliza escala de animaciones fuera de rango (Regla 7) y suaviza cortes planos en espresso."""
import glob
import math
import os
import sys
from PIL import Image
import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
import audit_character_scale as acs

CHARS_ROOT = acs.CHARS_ROOT
BASELINE = acs.BASELINE
CELL_H = acs.CELL_H

# Personajes reportados con desajuste de escala en audit_character_scale
TARGET_SCALE_CHARS = [
    "abner", "abner_domain", "borrego_domain", "carito_domain", "cetina",
    "david_domain", "fabian_domain", "miss_english_domain", "negro",
    "profe_domain", "ronald", "rrota", "rrota_domain", "sergio",
    "sergio_domain", "wilson_domain",
]

# Animaciones cuya pose inicial (frame 00) parte en guardia de pie
STANDING_SCALE_ANIMS = ["walk", "crouch", "block", "hitstun", "l1", "l2", "l3", "heavy", "espresso", "cast_code", "cast_sudo"]

# Personajes con corte plano o toque de borde en espresso
ESPRESSO_REPAIR_CHARS = [
    "abner", "david", "david_domain", "fabian", "miguel", "miguel_domain",
    "negro_domain", "profe_domain", "rrota", "rrota_domain", "wilson_domain",
]


def _rescale_checked(char_name: str) -> list[str]:
    char_dir = os.path.join(CHARS_ROOT, char_name)
    idle0_path = os.path.join(char_dir, "idle", "idle_00.png")
    if not os.path.exists(idle0_path):
        return []
    idle0 = Image.open(idle0_path).convert("RGBA")
    idle_bb = acs.mask_bbox(acs.core_body_mask(idle0))
    if idle_bb is None:
        return []
    ref_h = float(idle_bb[3] - idle_bb[1])
    ref_hw = acs.measure_head_width(idle0)
    changed = []

    for anim in STANDING_SCALE_ANIMS:
        anim_dir = os.path.join(char_dir, anim)
        if not os.path.isdir(anim_dir):
            continue
        frames = acs._load_anim_frames(anim_dir)
        if not frames:
            continue
        f0_bb = acs.mask_bbox(acs.core_body_mask(frames[0]))
        if f0_bb is None:
            continue
        f0_h = float(f0_bb[3] - f0_bb[1])
        if f0_h < 40:
            continue
        ratio_diff = abs(f0_h - ref_h) / max(1.0, ref_h)
        raw_scale = ref_h / f0_h
        # Evitar escalar animaciones que empiezan agachadas (crouch/heavy encogidos) más allá de límites seguros
        if anim == "crouch" and not (0.90 <= raw_scale <= 1.06):
            continue
        if not (0.88 <= raw_scale <= 1.22):
            continue
        if ratio_diff <= 0.045:
            continue
        # Verificar por ancho de cabeza que no estemos agrandando una cabeza ya igual a la de referencia
        f0_hw = acs.measure_head_width(frames[0])
        if ref_hw > 0 and f0_hw > 0:
            projected_hw = f0_hw * raw_scale
            if abs(projected_hw - ref_hw) / ref_hw > 0.14 and abs(f0_hw - ref_hw) / ref_hw < 0.08:
                continue

        new_frames = acs._rescale_anim_to_ref(frames, anim, ref_h, idle_bb[1])
        for idx, fr in enumerate(new_frames):
            fr.save(os.path.join(anim_dir, f"{anim}_{idx:02d}.png"))
        changed.append(f"{anim}({raw_scale:.2f}x)")
    return changed


def _soften_flat_aura_cuts(arr: np.ndarray) -> tuple[np.ndarray, bool]:
    """Convierte cortes planos rectos del aura en espresso en puntas irregulares tipo flama/vapor."""
    out = arr.copy()
    H, W = out.shape[:2]
    a = out[:, :, 3] > 20
    ys, xs = np.where(a)
    if len(ys) == 0:
        return out, False

    y0 = int(ys.min())
    x0, x1 = int(xs.min()), int(xs.max())
    modified = False

    # 1) Corte plano superior (y0 con >= 45 px horizontales seguidos en los 2px superiores)
    top_run = int(a[y0:min(H, y0 + 2), :].any(axis=0).sum())
    if top_run >= 45 and y0 < 120:
        modified = True
        fade_band = 28
        for x in range(W):
            # Altura orgánica de flama entre 8 y 28 px usando suma de senos
            wave = (
                math.sin(x * 0.13 + y0) * 0.45
                + math.sin(x * 0.29 + 1.7) * 0.35
                + math.sin(x * 0.53 + 0.4) * 0.20
            )
            depth = int(round(14 + wave * 12))  # 2..26 px desde y0
            y_cut = y0 + max(3, depth)
            for y in range(y0, min(H, y0 + fade_band)):
                if out[y, x, 3] == 0:
                    continue
                if y < y_cut - 10:
                    out[y, x, 3] = 0
                elif y < y_cut:
                    t = (y - (y_cut - 10)) / 10.0
                    out[y, x, 3] = int(out[y, x, 3] * (t * t))

    # 2) Corte plano izquierdo (ej. fabian/espresso_02)
    a = out[:, :, 3] > 20
    ys, xs = np.where(a)
    if len(xs) > 0:
        x0 = int(xs.min())
        left_run = int(a[:, x0:min(W, x0 + 2)].any(axis=1).sum())
        if left_run >= 60:
            modified = True
            for y in range(H):
                wave = math.sin(y * 0.14 + 0.5) * 0.5 + math.sin(y * 0.31) * 0.5
                depth = int(round(14 + wave * 10))
                x_cut = x0 + max(3, depth)
                for x in range(x0, min(W, x0 + 26)):
                    if out[y, x, 3] == 0:
                        continue
                    if x < x_cut - 10:
                        out[y, x, 3] = 0
                    elif x < x_cut:
                        t = (x - (x_cut - 10)) / 10.0
                        out[y, x, 3] = int(out[y, x, 3] * (t * t))

    # 3) Garantizar margen superior mínimo >= 6px sin tocar y=0..4 cuando es toque de borde
    a = out[:, :, 3] > 20
    ys, xs = np.where(a)
    if len(ys) > 0 and int(ys.min()) < 6:
        modified = True
        shift = 6 - int(ys.min())
        # Si ya está abajo en 488, encoger suavemente ~2% anclado en BASELINE en vez de bajar de 488
        y_bot = int(ys.max())
        if y_bot + shift > 490:
            im = Image.fromarray(out, "RGBA")
            bb = im.getbbox()
            if bb is not None:
                crop = im.crop(bb)
                target_h = 488 - 8
                sc = min(0.985, target_h / max(1, crop.height))
                nw = max(1, int(round(crop.width * sc)))
                nh = max(1, int(round(crop.height * sc)))
                res = crop.resize((nw, nh), Image.Resampling.LANCZOS)
                canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
                cx = (bb[0] + bb[2]) * 0.5
                px = int(round(cx - nw * 0.5))
                py = max(8, BASELINE - nh)
                canvas.paste(res, (px, py), res)
                out = np.array(canvas)
        else:
            canvas = np.zeros_like(out)
            canvas[shift:, :] = out[:H - shift, :]
            out = canvas

    # 4) Si las llamas o pies tocan el fondo y >= 492, recortar exceso inferior bajo pies con suavizado
    if H == 512:
        # Mantener fondo de energía sin desbordar más allá de 494
        for y in range(495, H):
            if out[y, :, 3].any():
                out[y, :, 3] = (out[y, :, 3].astype(np.float32) * max(0.0, 1.0 - (y - 494) / 8.0)).astype(np.uint8)
                modified = True

    return out, modified


def main() -> None:
    print("=== 1. RE-NORMALIZACION DE ESCALA (REGLA 7) ===")
    for ch in TARGET_SCALE_CHARS:
        ch_list = _rescale_checked(ch)
        if ch_list:
            print(f"  {ch:22s}: " + ", ".join(ch_list))

    print("\n=== 2. REPARACION DE CORTES EN ESPRESSO ===")
    for ch in ESPRESSO_REPAIR_CHARS:
        edir = os.path.join(CHARS_ROOT, ch, "espresso")
        if not os.path.isdir(edir):
            continue
        fixed_files = []
        for f in sorted(glob.glob(os.path.join(edir, "*.png"))):
            arr = np.array(Image.open(f).convert("RGBA"))
            out, mod = _soften_flat_aura_cuts(arr)
            if mod:
                Image.fromarray(out, "RGBA").save(f)
                fixed_files.append(os.path.basename(f))
        if fixed_files:
            print(f"  {ch:22s}: {', '.join(fixed_files)}")


if __name__ == "__main__":
    main()
