"""Arregla el aro rojo inconsistente y limpia residuos inferiores en el_parcial_domain/idle."""
import os
from collections import deque
from PIL import Image
import numpy as np


IDLE_DIR = "assets/characters/el_parcial_domain/idle"
STRIP_OUT = r"C:\Users\abner\.gemini\antigravity\brain\74e66fbe-a774-4440-8e9f-668643b680cd\scratch\el_parcial_domain_idle_strip.png"


def remove_bottom_slivers(arr: np.ndarray) -> np.ndarray:
    """Elimina fragmentos desconectados del aro rojo abajo entre los pies (y >= 460)."""
    out = arr.copy()
    H, W = out.shape[:2]
    fg = out[:, :, 3] > 15
    visited = np.zeros((H, W), dtype=bool)
    comps = []
    for y in range(445, H):
        for x in range(150, 380):
            if fg[y, x] and not visited[y, x]:
                q = deque([(y, x)])
                visited[y, x] = True
                pts = []
                while q:
                    cy, cx = q.popleft()
                    pts.append((cy, cx))
                    for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (-1, 1), (1, -1), (1, 1)):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < H and 0 <= nx < W and fg[ny, nx] and not visited[ny, nx]:
                            visited[ny, nx] = True
                            q.append((ny, nx))
                comps.append(pts)
    for pts in comps:
        ys = [p[0] for p in pts]
        xs = [p[1] for p in pts]
        # El residuo del aro abajo siempre es compacto (ymin >= 468, area < 1500, centrado entre pies)
        if min(ys) >= 465 and len(pts) < 1500 and min(xs) >= 170 and max(xs) <= 350:
            for py, px in pts:
                out[py, px] = [0, 0, 0, 0]
    return out


def extract_halo_ring(arr3: np.ndarray, ref_frames: list[np.ndarray]) -> np.ndarray:
    """Extrae el aro rojo detrás de la cabeza en idle_03 usando diferencia de alfa con frames sin aro."""
    H, W = arr3.shape[:2]
    halo = np.zeros_like(arr3)
    # Unión de opacidad del cuerpo en frames sin aro (00, 01, 02, 06, 07)
    body_union = np.zeros((H, W), dtype=bool)
    for rf in ref_frames:
        body_union |= (rf[:, :, 3] > 20)
    # Región superior donde aparece el aro detrás de la capucha y hombros
    roi = np.zeros((H, W), dtype=bool)
    roi[20:215, 145:345] = True
    # Píxeles visibles en idle_03 que están fuera del cuerpo de los otros frames (o en el borde superior del aro)
    ring_mask = roi & (arr3[:, :, 3] > 15) & (~body_union)
    # También incluir la parte superior del aro que sobresale por encima de y=66
    ring_mask[20:66, 150:340] = arr3[20:66, 150:340, 3] > 15
    halo[ring_mask] = arr3[ring_mask]
    return halo


def alpha_composite_behind(fg_arr: np.ndarray, bg_arr: np.ndarray, dy: int = 0, brightness: float = 1.0) -> np.ndarray:
    """Compone bg_arr DETRÁS de fg_arr con un desplazamiento vertical dy y multiplicador de brillo."""
    H, W = fg_arr.shape[:2]
    shifted_bg = np.zeros_like(bg_arr, dtype=np.float32)
    src_y0 = max(0, -dy)
    src_y1 = min(H, H - dy)
    dst_y0 = max(0, dy)
    dst_y1 = min(H, H + dy)
    shifted_bg[dst_y0:dst_y1] = bg_arr[src_y0:src_y1].astype(np.float32)
    if brightness != 1.0:
        shifted_bg[:, :, :3] = np.clip(shifted_bg[:, :, :3] * brightness, 0.0, 255.0)
        shifted_bg[:, :, 3] = np.clip(shifted_bg[:, :, 3] * min(1.1, brightness), 0.0, 255.0)

    fg = fg_arr.astype(np.float32) / 255.0
    bg = shifted_bg / 255.0
    fa = fg[:, :, 3:4]
    ba = bg[:, :, 3:4]
    out_a = fa + ba * (1.0 - fa)
    safe_a = np.where(out_a > 1e-5, out_a, 1.0)
    out_rgb = (fg[:, :, :3] * fa + bg[:, :, :3] * ba * (1.0 - fa)) / safe_a
    out = np.concatenate([np.clip(out_rgb * 255.0, 0, 255), np.clip(out_a * 255.0, 0, 255)], axis=2)
    return out.astype(np.uint8)


def main() -> None:
    frames = []
    for i in range(8):
        p = os.path.join(IDLE_DIR, f"idle_{i:02d}.png")
        arr = np.array(Image.open(p).convert("RGBA"))
        arr = remove_bottom_slivers(arr)
        frames.append(arr)

    no_halo_indices = [0, 1, 2, 6, 7]
    halo = extract_halo_ring(frames[3], [frames[i] for i in no_halo_indices])

    # Limpiar ruido magenta/pixelado en la región del aro de idle_05 y recomponer aro limpio
    body_union = np.zeros_like(frames[0][:, :, 3], dtype=bool)
    for idx in no_halo_indices:
        body_union |= (frames[idx][:, :, 3] > 20)
    ring_dirty_5 = (~body_union)
    ring_dirty_5[215:, :] = False
    ring_dirty_5[:, :145] = False
    ring_dirty_5[:, 345:] = False
    frames[5][ring_dirty_5] = [0, 0, 0, 0]
    frames[5][20:66, 150:340] = [0, 0, 0, 0]

    # Pulso suave por frame para que el aro respire junto con la pose
    dy_map = {0: 2, 1: 1, 2: 1, 5: 0, 6: 0, 7: 1}
    bright_map = {0: 0.90, 1: 0.94, 2: 0.98, 5: 1.00, 6: 0.96, 7: 0.92}

    for i in range(8):
        out_arr = frames[i]
        if i in dy_map:
            out_arr = alpha_composite_behind(out_arr, halo, dy=dy_map[i], brightness=bright_map[i])
        out_path = os.path.join(IDLE_DIR, f"idle_{i:02d}.png")
        Image.fromarray(out_arr, "RGBA").save(out_path)

    # Tira 4x2 para inspección visual
    os.makedirs(os.path.dirname(STRIP_OUT), exist_ok=True)
    strip = Image.new("RGBA", (512 * 4, 512 * 2), (24, 24, 34, 255))
    for i in range(8):
        im = Image.open(os.path.join(IDLE_DIR, f"idle_{i:02d}.png")).convert("RGBA")
        col = i % 4
        row = i // 4
        strip.paste(im, (col * 512, row * 512), im)
    strip.save(STRIP_OUT)
    print(f"OK el_parcial_domain/idle actualizado; tira guardada en {STRIP_OUT}")


if __name__ == "__main__":
    main()
