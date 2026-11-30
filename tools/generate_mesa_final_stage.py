import math
import os
from PIL import Image, ImageDraw

out_dir = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\stages\mesa_final"
os.makedirs(out_dir, exist_ok=True)

W, H = 1376, 768

def create_sky():
    img = Image.new("RGB", (W, H))
    draw = ImageDraw.Draw(img)
    
    # 1. Gradiente de noche cósmica de casino: morado noche a vino carmesí
    c_top = (15, 4, 30)
    c_mid = (42, 8, 50)
    c_bot = (70, 12, 62)
    for y in range(H):
        t = y / float(H)
        if t < 0.5:
            f = t / 0.5
            r = int(c_top[0] * (1 - f) + c_mid[0] * f)
            g = int(c_top[1] * (1 - f) + c_mid[1] * f)
            b = int(c_top[2] * (1 - f) + c_mid[2] * f)
        else:
            f = (t - 0.5) / 0.5
            r = int(c_mid[0] * (1 - f) + c_bot[0] * f)
            g = int(c_mid[1] * (1 - f) + c_bot[1] * f)
            b = int(c_mid[2] * (1 - f) + c_bot[2] * f)
        draw.line([(0, y), (W, y)], fill=(r, g, b))
        
    # 2. Ruleta Cósmica gigante de neón en el centro superior
    cx, cy = W // 2, 190
    r_outer = 220
    r_inner = 165
    r_hub = 70
    
    # Resplandor exterior
    draw.ellipse([cx - r_outer - 12, cy - r_outer - 12, cx + r_outer + 12, cy + r_outer + 12], outline=(170, 35, 65), width=5)
    draw.ellipse([cx - r_outer, cy - r_outer, cx + r_outer, cy + r_outer], outline=(255, 215, 0), width=6)
    draw.ellipse([cx - r_inner, cy - r_inner, cx + r_inner, cy + r_inner], outline=(230, 57, 70), width=4)
    
    # Sectores de ruleta (rojo y negro alternados)
    num_sectors = 36
    for i in range(num_sectors):
        a1 = i * (2 * math.pi / num_sectors)
        a2 = (i + 1) * (2 * math.pi / num_sectors)
        color = (175, 22, 38) if i % 2 == 0 else (18, 12, 26)
        pts = [
            (cx + int(r_inner * math.cos(a1)), cy + int(r_inner * math.sin(a1))),
            (cx + int(r_outer * math.cos(a1)), cy + int(r_outer * math.sin(a1))),
            (cx + int(r_outer * math.cos(a2)), cy + int(r_outer * math.sin(a2))),
            (cx + int(r_inner * math.cos(a2)), cy + int(r_inner * math.sin(a2))),
        ]
        draw.polygon(pts, fill=color)
        draw.line([pts[0], pts[1]], fill=(255, 215, 0), width=2)
        
    # Núcleo dorado de la ruleta
    draw.ellipse([cx - r_hub, cy - r_hub, cx + r_hub, cy + r_hub], fill=(32, 10, 42), outline=(255, 215, 0), width=5)
    draw.ellipse([cx - 28, cy - 28, cx + 28, cy + 28], fill=(255, 215, 0), outline=(255, 240, 150), width=2)
    
    # 3. Constelaciones de palos de cartas (♠ ♥ ♦ ♣) en el cielo
    suit_points = [
        (200, 160, "♠", (255, 215, 0)),
        (120, 260, "♥", (240, 75, 95)),
        (300, 110, "♦", (255, 175, 75)),
        (400, 230, "♣", (255, 215, 0)),
        (W - 200, 160, "♦", (240, 75, 95)),
        (W - 120, 260, "♠", (255, 215, 0)),
        (W - 300, 110, "♣", (255, 215, 0)),
        (W - 400, 230, "♥", (240, 75, 95)),
    ]
    for sx, sy, s_char, s_col in suit_points:
        draw.ellipse([sx - 14, sy - 14, sx + 14, sy + 14], fill=None, outline=(s_col[0]//2, s_col[1]//2, s_col[2]//2), width=2)
        draw.ellipse([sx - 6, sy - 6, sx + 6, sy + 6], fill=s_col)
        draw.line([(sx, sy), (cx, cy)], fill=(110, 35, 130), width=1)
        
    # 4. Estrellas chispeantes
    import random
    rng = random.Random(777)
    for _ in range(90):
        px = rng.randint(15, W - 15)
        py = rng.randint(15, 450)
        br = rng.randint(180, 255)
        rad = rng.randint(1, 2)
        draw.ellipse([px - rad, py - rad, px + rad, py + rad], fill=(br, br, int(br * 0.85)))
        
    sky_path = os.path.join(out_dir, "sky.jpg")
    img.save(sky_path, quality=95)
    print("Saved:", sky_path)


def create_mid():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    bg_col = (24, 7, 34, 230)
    gold_trim = (245, 195, 65, 255)
    dark_line = (10, 3, 15, 255)
    cx = W // 2
    
    # Columnas art-deco
    pillar_xs = [150, 350, W - 350, W - 150]
    for px in pillar_xs:
        draw.rectangle([px - 32, 110, px + 32, 440], fill=bg_col, outline=dark_line, width=3)
        draw.rectangle([px - 40, 100, px + 40, 130], fill=(48, 16, 62, 240), outline=gold_trim, width=2)
        draw.rectangle([px - 36, 420, px + 36, 440], fill=(48, 16, 62, 240), outline=gold_trim, width=2)
        draw.line([(px - 10, 130), (px - 10, 420)], fill=gold_trim, width=2)
        draw.line([(px + 10, 130), (px + 10, 420)], fill=gold_trim, width=2)
        
    # Arco Art-Deco sobre el centro
    for rad, col, w in [(310, dark_line, 6), (305, gold_trim, 4), (275, (38, 11, 52, 220), 8), (268, (230, 57, 70, 240), 3)]:
        draw.arc([cx - rad, 110, cx + rad, 480], start=180, end=360, fill=col, width=w)
        
    # Lámparas de araña colgantes
    for lx in [250, cx, W - 250]:
        draw.line([(lx, 60), (lx, 150)], fill=gold_trim, width=2)
        draw.polygon([(lx, 185), (lx - 25, 150), (lx + 25, 150)], fill=(55, 18, 75, 230), outline=gold_trim)
        draw.ellipse([lx - 9, 180, lx + 9, 198], fill=(255, 240, 150, 255), outline=gold_trim, width=2)
        draw.ellipse([lx - 18, 165, lx - 7, 180], fill=(255, 220, 120, 220))
        draw.ellipse([lx + 7, 165, lx + 18, 180], fill=(255, 220, 120, 220))

    # Cartel de Neón Retro: "MESA FINAL"
    sign_w, sign_h = 440, 95
    sx0, sy0 = cx - sign_w // 2, 205
    sx1, sy1 = sx0 + sign_w, sy0 + sign_h
    
    draw.rectangle([sx0, sy0, sx1, sy1], fill=(16, 4, 22, 250), outline=dark_line, width=4)
    draw.rectangle([sx0 + 5, sy0 + 5, sx1 - 5, sy1 - 5], outline=(230, 57, 70, 255), width=3)
    draw.rectangle([sx0 + 9, sy0 + 9, sx1 - 9, sy1 - 9], outline=gold_trim, width=2)
    
    # Bombillas de casino
    for bx in range(sx0 + 12, sx1 - 8, 18):
        draw.ellipse([bx - 2, sy0 + 2, bx + 2, sy0 + 6], fill=(255, 240, 120, 255))
        draw.ellipse([bx - 2, sy1 - 6, bx + 2, sy1 - 2], fill=(255, 240, 120, 255))
        
    txt = "MESA  FINAL"
    sub_txt = "♠  10 + 6 = 16  ♥"
    draw.text((cx - 120, sy0 + 18), txt, fill=(230, 40, 60, 255), font_size=40, stroke_width=3, stroke_fill=(110, 8, 26))
    draw.text((cx - 120, sy0 + 17), txt, fill=(255, 245, 200, 255), font_size=40, stroke_width=2, stroke_fill=(255, 215, 0))
    draw.text((cx - 80, sy0 + 64), sub_txt, fill=(255, 215, 0, 255), font_size=18, stroke_width=2, stroke_fill=(10, 3, 15))

    mid_path = os.path.join(out_dir, "mid.png")
    img.save(mid_path, "PNG")
    print("Saved:", mid_path)


def create_floor():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    floor_top = 475
    
    c_tile1 = (16, 12, 22, 255)
    c_tile2 = (25, 20, 32, 255)
    tile_w, tile_h = 96, 48
    
    for row, y in enumerate(range(floor_top, H, tile_h)):
        for col, x in enumerate(range(0, W, tile_w)):
            x_off = (tile_w // 2) if (row % 2 == 1) else 0
            px = x + x_off
            col_t = c_tile1 if (row + col) % 2 == 0 else c_tile2
            draw.rectangle([px, y, px + tile_w, y + tile_h], fill=col_t, outline=(40, 30, 50, 255), width=2)
            draw.line([(px + 8, y + 8), (px + 35, y + 12)], fill=(60, 50, 75, 130), width=2)
            
    # Alfombra de fieltro verde esmeralda central
    felt_top = floor_top + 24
    felt_bot = H - 15
    felt_margin = 120
    draw.rectangle([felt_margin, felt_top, W - felt_margin, felt_bot], fill=(12, 54, 35, 255), outline=(10, 4, 15, 255), width=4)
    draw.rectangle([felt_margin + 5, felt_top + 5, W - felt_margin - 5, felt_bot - 5], outline=(218, 165, 32, 255), width=3)
    draw.rectangle([felt_margin + 10, felt_top + 10, W - felt_margin - 10, felt_bot - 10], outline=(140, 20, 30, 255), width=2)
    
    # Línea frontal dorada del piso de combate
    draw.line([(0, floor_top), (W, floor_top)], fill=(255, 215, 0, 255), width=5)
    draw.line([(0, floor_top + 3), (W, floor_top + 3)], fill=(120, 15, 25, 255), width=2)
    
    # Pilas de fichas a los lados
    chip_colors = [(230, 57, 70), (255, 215, 0), (42, 157, 143), (29, 53, 87)]
    for base_x in [felt_margin + 35, felt_margin + 75, W - felt_margin - 75, W - felt_margin - 35]:
        stack_h = 8
        for s in range(stack_h):
            cy = felt_top + 32 - s * 4
            cc = chip_colors[s % len(chip_colors)]
            draw.ellipse([base_x - 14, cy - 5, base_x + 14, cy + 5], fill=cc + (255,), outline=(10, 3, 15, 255), width=2)
            draw.ellipse([base_x - 7, cy - 2, base_x + 7, cy + 2], fill=(255, 255, 255, 190))
            
    # Cartas de póker sobre el tapete
    cards_data = [
        (felt_margin + 115, felt_top + 36, "10♠", -0.15, (20, 20, 25)),
        (felt_margin + 135, felt_top + 40, "6♥", 0.20, (220, 40, 50)),
        (W - felt_margin - 140, felt_top + 36, "9♦", 0.12, (220, 40, 50)),
        (W - felt_margin - 120, felt_top + 40, "7♣", -0.25, (20, 20, 25)),
    ]
    for kx, ky, txt, rot, txt_col in cards_data:
        cw, ch = 30, 44
        draw.rectangle([kx - cw//2, ky - ch//2, kx + cw//2, ky + ch//2], fill=(250, 250, 255, 255), outline=(10, 4, 15, 255), width=2)
        draw.text((kx - 12, ky - 8), txt, fill=txt_col + (255,), font_size=15)

    floor_path = os.path.join(out_dir, "floor.png")
    img.save(floor_path, "PNG")
    print("Saved:", floor_path)


def create_fg():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    velvet_main = (65, 12, 55, 255)
    velvet_shadow = (32, 5, 26, 255)
    gold_rope = (255, 215, 0, 255)
    black_outline = (10, 2, 10, 255)
    
    # Galería superior delgada
    draw.rectangle([0, 0, W, 30], fill=velvet_shadow, outline=black_outline, width=2)
    draw.rectangle([0, 24, W, 34], fill=gold_rope, outline=black_outline, width=2)
    for fx in range(8, W, 20):
        draw.polygon([(fx, 34), (fx + 10, 46), (fx + 20, 34)], fill=gold_rope, outline=black_outline)
        
    # Cortina Izquierda (esquina superior)
    pts_left = [
        (0, 0),
        (200, 0),
        (180, 80),
        (160, 180),
        (120, 260),
        (90, 340),
        (40, 420),
        (0, 450),
    ]
    draw.polygon(pts_left, fill=velvet_main, outline=black_outline)
    for p_x, p_y, q_x, q_y in [(140, 0, 80, 300), (90, 0, 50, 350)]:
        draw.line([(p_x, p_y), (q_x, q_y)], fill=velvet_shadow, width=6)
        draw.line([(p_x - 2, p_y), (q_x - 2, q_y)], fill=(110, 25, 90, 255), width=2)
    draw.arc([25, 280, 140, 330], start=0, end=180, fill=gold_rope, width=5)
    draw.polygon([(85, 315), (70, 370), (95, 370)], fill=gold_rope, outline=black_outline, width=2)
    
    # Cortina Derecha (esquina superior)
    pts_right = [
        (W, 0),
        (W - 200, 0),
        (W - 180, 80),
        (W - 160, 180),
        (W - 120, 260),
        (W - 90, 340),
        (W - 40, 420),
        (W, 450),
    ]
    draw.polygon(pts_right, fill=velvet_main, outline=black_outline)
    for p_x, p_y, q_x, q_y in [(W - 140, 0, W - 80, 300), (W - 90, 0, W - 50, 350)]:
        draw.line([(p_x, p_y), (q_x, q_y)], fill=velvet_shadow, width=6)
        draw.line([(p_x + 2, p_y), (q_x + 2, q_y)], fill=(110, 25, 90, 255), width=2)
    draw.arc([W - 140, 280, W - 25, 330], start=0, end=180, fill=gold_rope, width=5)
    draw.polygon([(W - 85, 315), (W - 95, 370), (W - 70, 370)], fill=gold_rope, outline=black_outline, width=2)
    
    fg_path = os.path.join(out_dir, "fg.png")
    img.save(fg_path, "PNG")
    print("Saved:", fg_path)

if __name__ == "__main__":
    create_sky()
    create_mid()
    create_floor()
    create_fg()
    print("Mesa Final layers (1376x768) generated successfully!")
