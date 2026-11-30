import glob
import os
from collections import deque
import numpy as np
from PIL import Image

SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\nuevos"
OUT_BASE = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls"
OUT_DOMAIN = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\juls_domain"
OUT_CARDS = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\vfx\cards"

CELL = 512
BOT_PAD = 24
BASELINE = CELL - BOT_PAD  # 488 -> bottom pixel at y=487
TARGET_STAND_H = 440.0

BASE_SHEETS = [
    ("idle", "Gemini_Generated_Image_7166907166907166.jpg", 0),
    ("walk", "Gemini_Generated_Image_r4znv5r4znv5r4zn.jpg", 0),
    ("crouch", "Gemini_Generated_Image_irkme6irkme6irkm.jpg", 10),
    ("jump", "Gemini_Generated_Image_w1wexuw1wexuw1we.jpg", 0),
    ("jump_fwd", "Gemini_Generated_Image_8qrc6h8qrc6h8qrc.jpg", 0),
    ("jump_back", "Man_performing_evasive_hop_*c7d6ee08.jpg", 0),
    ("l1", "Man_performing_card_slash_attack_f9e562d7.jpg", 0),
    ("l2", "Man_punching_fighting_game_sprite_6dc01a50.jpg", 0),
    ("l3", "Man_performing_roundhouse_kick_*0e7787ec.jpg", 0),
    ("heavy", "Man_slashing_cards_in_animation_ccdd9a62.jpg", 0),
    ("sweep", "Man_performing_sweep_kick_sprite*11cdceb6.jpg", 0),
    ("air", "Man_performing_flying_kick_anima*4082f712.jpg", 0),
    ("block", "Man_blocking_with_card_shield_854c9b30.jpg", 0),
    ("hitstun", "Man_reacting_to_hitstun_ed3e9526.jpg", 0),
    ("ko", "Man_falling_knockout_sprite_sheet_3e74334e.jpg", 0),
    ("intro", "Young_man_shuffling_cards_b58f62fb.jpg", 0),
    ("espresso", "Man_drawing_glowing_playing_card_f48e3c84.jpg", 0),
    ("cast_sudo", "Man_throwing_glowing_poker_cards_c48d6b96.jpg", 0),
]

DOMAIN_SHEETS = [
    ("idle", "Man_in_anime_transformation_stance_84b36440.jpg", 0),
    ("walk", "Anime_sprite_sheet_dash_walk_36546d36.jpg", 0),
    ("crouch", "Anime_character_crouching_in_gua*081c73dd.jpg", 0),
    ("jump", "Character_jumping_anime_sprite_*572f14b5.jpg", 0),
    ("jump_fwd", "Animated_anime_sprite_sheet_layout_64b57864.jpg", 10),
    ("l1", "Anime_character_katana_slash_ani*80a453a3.jpg", 0),
    ("l2", "Character_sprite_sheet_slashing_*491ae1f8.jpg", 0),
    ("l3", "Spinning_kick_animation_sprite_*b2df1158.jpg", 0),
    ("heavy", "Anime_character_swinging_sword_*b50f68ff.jpg", 0),
    ("sweep", "Anime_character_performing_sweep*3e9b6fb2.jpg", 0),
    ("air", "Anime_character_performing_divin*2b2a466f.jpg", 0),
    ("hitstun", "Anime_character_hitstun_sprite_*eb012588.jpg", 0),
    ("ko", "Character_knockout_sprite_sheet_*051ed6e2.jpg", 0),
    ("espresso", "Anime_character_glowing_cards_*235feffe.jpg", 0),
    ("cast_sudo", "Character_launching_energy_wave_*c24ed94a.jpg", 0),
]

GETSUGA_PAT = "Projectile_VFX_sprite_sheet_c69a6633.jpg"


def resolve_sheet(pattern: str) -> str:
    matches = glob.glob(os.path.join(SRC_DIR, pattern))
    if not matches:
        raise FileNotFoundError(f"No sheet matching {pattern} in {SRC_DIR}")
    return matches[0]


def remove_magenta_preserve_crimson(rgb: np.ndarray) -> np.ndarray:
    """Remove magenta background while preserving crimson reiatsu, red cards, and all details."""
    r = rgb[..., 0].astype(np.float32)
    g = rgb[..., 1].astype(np.float32)
    b = rgb[..., 2].astype(np.float32)

    mag_excess = np.minimum(r, b) - g
    is_magenta_hue = (np.abs(r - b) < 60.0) & (r > g + 25.0) & (b > g + 25.0)

    alpha = np.where(
        is_magenta_hue & (mag_excess > 65.0),
        0.0,
        np.where(
            is_magenta_hue & (mag_excess > 28.0),
            1.0 - (mag_excess - 28.0) / 37.0,
            1.0,
        ),
    )

    # Despill only semi-transparent magenta edge pixels, never interior crimson/red
    fringe = is_magenta_hue & (alpha > 0.0) & (alpha < 0.98) & (mag_excess > 12.0)
    clean_r = np.where(fringe, np.minimum(r, g + 22.0), r)
    clean_b = np.where(fringe, np.minimum(b, g + 22.0), b)

    out = np.zeros((rgb.shape[0], rgb.shape[1], 4), dtype=np.uint8)
    out[..., 0] = np.clip(clean_r, 0, 255).astype(np.uint8)
    out[..., 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[..., 2] = np.clip(clean_b, 0, 255).astype(np.uint8)
    out[..., 3] = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    return out


def remove_tiny_specks(rgba: np.ndarray, min_area: int = 24) -> np.ndarray:
    """Drop tiny JPEG noise specks while keeping all character parts, cards, and VFX."""
    h, w, _ = rgba.shape
    mask = rgba[..., 3] > 20
    vis = np.zeros((h, w), dtype=bool)
    keep = np.zeros((h, w), dtype=bool)

    for y in range(h):
        for x in range(w):
            if mask[y, x] and not vis[y, x]:
                q = deque([(y, x)])
                vis[y, x] = True
                comp = []
                while q:
                    cy, cx = q.popleft()
                    comp.append((cy, cx))
                    for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not vis[ny, nx]:
                            vis[ny, nx] = True
                            q.append((ny, nx))
                if len(comp) >= min_area:
                    for cy, cx in comp:
                        keep[cy, cx] = True

    out = rgba.copy()
    out[~keep, 3] = 0
    return out


def extract_cells(sheet_path: str, inset: int = 0) -> list[Image.Image]:
    src = Image.open(sheet_path).convert("RGB")
    W, H = src.size
    cols, rows = 4, 2
    cw, ch = W // cols, H // rows
    cells = []
    for i in range(8):
        r, c = divmod(i, cols)
        cell = src.crop((c * cw + inset, r * ch + inset, (c + 1) * cw - inset, (r + 1) * ch - inset))
        rgba = remove_magenta_preserve_crimson(np.asarray(cell))
        rgba = remove_tiny_specks(rgba, min_area=24)
        cells.append(Image.fromarray(rgba, "RGBA"))
    return cells


def install_character_anim(out_root: str, anim: str, pattern: str, inset: int) -> None:
    sheet_path = resolve_sheet(pattern)
    cells = extract_cells(sheet_path, inset=inset)

    boxes = [c.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for c in cells]
    valid_boxes = [b for b in boxes if b]
    if not valid_boxes:
        raise RuntimeError(f"Empty animation {anim} from {sheet_path}")

    max_h = max(b[3] - b[1] for b in valid_boxes)
    max_w = max(b[2] - b[0] for b in valid_boxes)

    # Uniform scale per animation (~440px standing height; ko uses frame 0 standing height which equals max_h)
    scale = min(TARGET_STAND_H / float(max_h), 504.0 / float(max_w))

    out_dir = os.path.join(out_root, anim)
    os.makedirs(out_dir, exist_ok=True)
    for f in os.listdir(out_dir):
        if f.endswith(".png") or f.endswith(".import"):
            try:
                os.remove(os.path.join(out_dir, f))
            except OSError:
                pass

    for i, (cell, bb) in enumerate(zip(cells, boxes)):
        canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        if bb:
            crop = cell.crop(bb)
            nw = max(1, int(round(crop.width * scale)))
            nh = max(1, int(round(crop.height * scale)))
            resized = crop.resize((nw, nh), Image.LANCZOS)
            px = (CELL - nw) // 2
            py = BASELINE - nh
            canvas.alpha_composite(resized, (px, py))
        canvas.save(os.path.join(out_dir, f"{anim}_{i:02d}.png"), "PNG")

    print(f"OK [{os.path.basename(out_root)}] {anim:10s} <- {os.path.basename(sheet_path)} (scale={scale:.3f})")


def generate_portrait(juls_root: str) -> None:
    idle0_path = os.path.join(juls_root, "idle", "idle_00.png")
    im = Image.open(idle0_path).convert("RGBA")
    bb = im.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox()
    if not bb:
        raise RuntimeError("idle_00.png is empty, cannot generate portrait")
    x0, y0, x1, y1 = bb
    char_h = y1 - y0
    # Bust crop: top ~52% of character height
    bust_y1 = y0 + int(char_h * 0.52)
    bust = im.crop((x0, y0, x1, bust_y1))
    # Tighten horizontal bbox on bust
    bb2 = bust.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox()
    if bb2:
        bust = bust.crop(bb2)
    scale = min(236.0 / bust.width, 240.0 / bust.height)
    nw = max(1, int(round(bust.width * scale)))
    nh = max(1, int(round(bust.height * scale)))
    resized = bust.resize((nw, nh), Image.LANCZOS)
    portrait = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    px = (256 - nw) // 2
    py = 256 - nh
    portrait.alpha_composite(resized, (px, py))
    out_path = os.path.join(juls_root, "portrait.png")
    portrait.save(out_path, "PNG")
    print(f"OK portrait -> {out_path} ({portrait.size})")


def install_getsuga16() -> None:
    sheet_path = resolve_sheet(GETSUGA_PAT)
    cells = extract_cells(sheet_path, inset=0)
    boxes = [c.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox() for c in cells]
    valid_boxes = [b for b in boxes if b]
    max_h = max(b[3] - b[1] for b in valid_boxes)
    max_w = max(b[2] - b[0] for b in valid_boxes)
    scale = min(460.0 / float(max_h), 460.0 / float(max_w))

    os.makedirs(OUT_CARDS, exist_ok=True)
    for i, (cell, bb) in enumerate(zip(cells, boxes)):
        canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        if bb:
            crop = cell.crop(bb)
            nw = max(1, int(round(crop.width * scale)))
            nh = max(1, int(round(crop.height * scale)))
            resized = crop.resize((nw, nh), Image.LANCZOS)
            px = (CELL - nw) // 2
            py = (CELL - nh) // 2
            canvas.alpha_composite(resized, (px, py))
        canvas.save(os.path.join(OUT_CARDS, f"getsuga16_{i:02d}.png"), "PNG")
    print(f"OK getsuga16 (8 frames centered 512x512) -> {OUT_CARDS}")


def main() -> None:
    print("=== 1. Juls Forma Base ===")
    for anim, pat, ins in BASE_SHEETS:
        install_character_anim(OUT_BASE, anim, pat, ins)
    generate_portrait(OUT_BASE)

    print("=== 2. Juls Transformación Bankai (juls_domain) ===")
    for anim, pat, ins in DOMAIN_SHEETS:
        install_character_anim(OUT_DOMAIN, anim, pat, ins)

    print("=== 3. Proyectil Getsuga 16 ===")
    install_getsuga16()


if __name__ == "__main__":
    main()
