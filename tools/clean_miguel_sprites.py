"""Script de limpieza y auditoría de sprites de Miguel (Parche Fighter).

1. Limpia residuos de chroma verde (fondo y halo despill).
2. Elimina motas sueltas / artefactos flotantes.
3. Garantiza el anclaje exacto de suelo en bot=487 para todas las animaciones terrestres.
4. Preserva las trayectorias aéreas de jump y air.
5. Verifica consistencia de canvas (512x512) y ausencia de archivos huérfanos.
"""

import os
import sys
import numpy as np
from PIL import Image

BASE_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\miguel"

GROUND_ANIMS = {
    "idle", "walk", "crouch", "l1", "l2", "l3", "heavy",
    "sweep", "block", "hitstun", "ko", "cast_code", "espresso", "coldbrew"
}

AIR_ANIMS = {"jump", "air"}


def clean_frame(im: Image.Image, is_grounded: bool) -> tuple[Image.Image, int, int]:
    arr = np.asarray(im).copy()
    h, w, _ = arr.shape
    r = arr[..., 0].astype(np.int16)
    g = arr[..., 1].astype(np.int16)
    b = arr[..., 2].astype(np.int16)
    a = arr[..., 3].copy()
    
    max_rb = np.maximum(r, b)
    green_dom = g - max_rb
    
    # 1. Eliminar residuos de pantalla verde de fondo puro (g > max_rb, g > 70, r, b bajos)
    pure_green_bg = (a > 0) & (green_dom > 22) & (g > 70) & (r < 80) & (b < 80)
    a[pure_green_bg] = 0
    arr[..., 3] = a
    
    # 2. Despill: suprimir halo verde en bordes del personaje sujetando el canal verde
    fringe = (a > 0) & (green_dom > 5)
    arr[fringe, 1] = np.minimum(arr[fringe, 1], max_rb[fringe] + 2).astype(np.uint8)
    
    # 3. Atenuar píxeles semitransparentes en el contorno con residuo verde
    halo_soft = (a > 0) & (a < 180) & (green_dom > 15)
    arr[halo_soft, 3] = (a[halo_soft].astype(np.float32) * 0.5).astype(np.uint8)
    
    # 4. Limpieza de componentes desconectados y motas flotantes (< 20 px)
    solid = arr[..., 3] > 20
    seen = np.zeros_like(solid, dtype=bool)
    comps = []
    for y in range(0, h, 2):
        for x in range(0, w, 2):
            if solid[y, x] and not seen[y, x]:
                stack = [(y, x)]
                seen[y, x] = True
                comp = []
                while stack:
                    cy, cx = stack.pop()
                    comp.append((cy, cx))
                    for dy, dx in ((2, 0), (-2, 0), (0, 2), (0, -2)):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < h and 0 <= nx < w and solid[ny, nx] and not seen[ny, nx]:
                            seen[ny, nx] = True
                            stack.append((ny, nx))
                comps.append(comp)
                
    if comps:
        comps.sort(key=len, reverse=True)
        for c in comps[1:]:
            if len(c) < 20:
                for cy, cx in c:
                    arr[cy, cx, 3] = 0
            else:
                ys_c = [pt[0] for pt in c]
                xs_c = [pt[1] for pt in c]
                # Si toca borde del canvas y es pequeño (< 300 px), es derrame de celda vecina
                if min(ys_c) == 0 or max(ys_c) == h - 1 or min(xs_c) == 0 or max(xs_c) == w - 1:
                    if len(c) < 300:
                        for cy, cx in c:
                            arr[cy, cx, 3] = 0
                            
    # 5. Anclaje de suelo a bot=487 (fila 487 en 0-index = 488 de altura)
    ys, xs = np.where(arr[..., 3] > 20)
    if len(ys) == 0:
        return Image.fromarray(arr, "RGBA"), -1, 0
        
    cur_bot = int(ys.max())
    if is_grounded and cur_bot != 487:
        delta_y = 487 - cur_bot
        shifted = np.zeros_like(arr)
        if delta_y > 0:
            shifted[delta_y:, :, :] = arr[:-delta_y, :, :]
        elif delta_y < 0:
            shifted[:delta_y, :, :] = arr[-delta_y:, :, :]
        arr = shifted
        ys, _ = np.where(arr[..., 3] > 20)
        cur_bot = int(ys.max())
        
    return Image.fromarray(arr, "RGBA"), cur_bot, len(ys)


def process_all_miguel():
    print("=== INICIANDO LIMPIEZA Y ESTANDARIZACIÓN DE MIGUEL ===")
    total_frames = 0
    total_cleaned = 0
    
    for anim in sorted(os.listdir(BASE_DIR)):
        anim_path = os.path.join(BASE_DIR, anim)
        if not os.path.isdir(anim_path):
            continue
            
        is_grounded = anim in GROUND_ANIMS
        files = sorted(os.listdir(anim_path))
        
        # Revisar y remover archivos huérfanos que no sean frames ni .import
        for f in files:
            fp = os.path.join(anim_path, f)
            if not f.endswith(".png") and not f.endswith(".png.import"):
                print(f"  [REMOVIENDO HUÉRFANO] {anim}/{f}")
                os.remove(fp)
                
        png_files = [f for f in sorted(os.listdir(anim_path)) if f.endswith(".png")]
        bots = []
        
        for f in png_files:
            fp = os.path.join(anim_path, f)
            im = Image.open(fp)
            if im.size != (512, 512):
                print(f"  [AVISO] {anim}/{f} redimensionando a 512x512")
                im = im.resize((512, 512), Image.LANCZOS)
                
            cleaned_im, bot, solid_pts = clean_frame(im, is_grounded)
            cleaned_im.save(fp, "PNG")
            bots.append(bot)
            total_frames += 1
            total_cleaned += 1
            
        bot_summary = f"bot={bots[0]}" if len(set(bots)) == 1 else f"bot range=[{min(bots)}..{max(bots)}]"
        print(f"[{anim:10s}] {len(png_files)} frames procesados | {bot_summary} | grounded={is_grounded}")
        
    print(f"\n[ÉXITO] {total_frames} frames procesados y limpios.")


if __name__ == "__main__":
    process_all_miguel()
