import math
import os
from PIL import Image, ImageDraw, ImageFilter

out_dir = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\stages\mesa_final"
W, H = 1376, 768

def create_artistic_mid():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Colores armónicos extraídos directamente del cielo generado por IA
    c_deep = (22, 12, 38, 245)
    c_arch_shadow = (14, 8, 25, 255)
    c_gold_hi = (255, 235, 140, 255)
    c_gold_mid = (235, 185, 55, 255)
    c_gold_shadow = (145, 95, 20, 255)
    c_ruby_neon = (235, 45, 75, 255)
    c_ruby_glow = (180, 20, 50, 160)
    
    cx = W // 2
    
    # 1. Columnas y arquería Art-Deco en los laterales (X=140 y X=W-140)
    for px in [140, 320, W - 320, W - 140]:
        # Sombra exterior
        draw.rectangle([px - 34, 100, px + 34, 450], fill=c_arch_shadow)
        # Núcleo de columna
        draw.rectangle([px - 30, 105, px + 30, 445], fill=c_deep)
        # Bisel dorado
        draw.line([(px - 30, 105), (px - 30, 445)], fill=c_gold_mid, width=3)
        draw.line([(px + 30, 105), (px + 30, 445)], fill=c_gold_shadow, width=3)
        draw.line([(px - 10, 120), (px - 10, 430)], fill=c_gold_hi, width=2)
        draw.line([(px + 10, 120), (px + 10, 430)], fill=c_gold_mid, width=2)
        # Capitel superior ornamental
        draw.polygon([(px - 45, 115), (px + 45, 115), (px + 32, 95), (px - 32, 95)], fill=c_gold_mid, outline=c_arch_shadow)
        draw.polygon([(px - 38, 95), (px + 38, 95), (px + 24, 80), (px - 24, 80)], fill=c_gold_hi, outline=c_arch_shadow)
        # Base de columna
        draw.rectangle([px - 40, 435, px + 40, 450], fill=c_gold_mid, outline=c_arch_shadow)

    # 2. Gran cúpula y arco central Art-Deco
    # Varios arcos concéntricos con relieve y bisel
    for rad, fill_col, w in [(320, c_arch_shadow, 10), (312, c_gold_mid, 5), (307, c_gold_hi, 2), (280, c_deep, 8), (272, c_ruby_neon, 3)]:
        draw.arc([cx - rad, 95, cx + rad, 470], start=180, end=360, fill=fill_col, width=w)
        
    # Rosetones / vitrales con los palos de la baraja en los tímpanos del arco
    suit_rosettes = [
        (cx - 210, 200, "♠", (255, 235, 140)),
        (cx - 150, 160, "♥", (245, 60, 90)),
        (cx + 150, 160, "♦", (245, 60, 90)),
        (cx + 210, 200, "♣", (255, 235, 140)),
    ]
    for rx, ry, s_txt, s_col in suit_rosettes:
        draw.ellipse([rx - 22, ry - 22, rx + 22, ry + 22], fill=c_deep, outline=c_gold_mid, width=3)
        draw.ellipse([rx - 16, ry - 16, rx + 16, ry + 16], outline=c_gold_hi, width=1)
        draw.text((rx - 10, ry - 14), s_txt, fill=s_col + (255,), font_size=24)

    # 3. Lámparas de araña de cristal colgantes
    for lx in [230, cx, W - 230]:
        # Cadena dorada
        for cy in range(50, 140, 10):
            draw.ellipse([lx - 3, cy, lx + 3, cy + 8], outline=c_gold_hi, width=2)
        # Corona de la araña
        draw.polygon([(lx - 32, 140), (lx + 32, 140), (lx + 24, 155), (lx - 24, 155)], fill=c_gold_mid, outline=c_arch_shadow)
        # Cristales colgantes iluminados
        for dx, dy, cr in [(-20, 165, 8), (-10, 175, 10), (0, 185, 12), (10, 175, 10), (20, 165, 8)]:
            draw.polygon([(lx + dx, dy - 8), (lx + dx + 6, dy + 8), (lx + dx - 6, dy + 8)], fill=(255, 245, 190, 240), outline=c_gold_hi)
        # Brillo cálido
        draw.ellipse([lx - 25, 150, lx + 25, 185], fill=(255, 220, 120, 60))

    # 4. Cartel de Neón Retro: "MESA FINAL"
    # Estructura de marquesina con relieve, bombillas de casino y tubos de neón
    sign_w, sign_h = 460, 105
    sx0, sy0 = cx - sign_w // 2, 195
    sx1, sy1 = sx0 + sign_w, sy0 + sign_h
    
    # Sombra del letrero
    draw.rectangle([sx0 - 4, sy0 - 4, sx1 + 4, sy1 + 4], fill=c_arch_shadow)
    # Cuerpo de madera de caoba/negro
    draw.rectangle([sx0, sy0, sx1, sy1], fill=(18, 10, 28, 255), outline=c_gold_shadow, width=4)
    draw.rectangle([sx0 + 5, sy0 + 5, sx1 - 5, sy1 - 5], outline=c_ruby_neon, width=3)
    draw.rectangle([sx0 + 10, sy0 + 10, sx1 - 10, sy1 - 10], outline=c_gold_mid, width=2)
    
    # Bombillas de casino resplandecientes alrededor del marco
    for bx in range(sx0 + 14, sx1 - 10, 18):
        draw.ellipse([bx - 3, sy0 + 2, bx + 3, sy0 + 8], fill=(255, 240, 130, 255), outline=c_gold_shadow)
        draw.ellipse([bx - 3, sy1 - 8, bx + 3, sy1 - 2], fill=(255, 240, 130, 255), outline=c_gold_shadow)
    for by in range(sy0 + 14, sy1 - 10, 16):
        draw.ellipse([sx0 + 2, by - 3, sx0 + 8, by + 3], fill=(255, 240, 130, 255), outline=c_gold_shadow)
        draw.ellipse([sx1 - 8, by - 3, sx1 - 2, by + 3], fill=(255, 240, 130, 255), outline=c_gold_shadow)

    # Texto MESA FINAL en neón multicapa
    txt = "MESA  FINAL"
    sub_txt = "♠  10 + 6 = 16  ♥"
    
    # Resplandor rojo/carmesí
    draw.text((cx - 128, sy0 + 16), txt, fill=(160, 15, 40, 255), font_size=42, stroke_width=6, stroke_fill=(90, 5, 20))
    draw.text((cx - 128, sy0 + 16), txt, fill=c_ruby_neon, font_size=42, stroke_width=3, stroke_fill=(200, 20, 60))
    # Núcleo blanco brillante
    draw.text((cx - 128, sy0 + 15), txt, fill=(255, 245, 210, 255), font_size=42, stroke_width=1, stroke_fill=c_gold_hi)
    # Subtítulo dorado
    draw.text((cx - 88, sy0 + 68), sub_txt, fill=c_gold_hi, font_size=19, stroke_width=2, stroke_fill=(15, 8, 22))

    mid_path = os.path.join(out_dir, "mid.png")
    img.save(mid_path, "PNG")
    print("Saved artistic mid:", mid_path)


def create_artistic_floor():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    floor_top = 475
    
    # 1. Base de baldosas de mármol negro obsidiana con reflejos y vetas
    tile_w, tile_h = 105, 52
    c_m1 = (18, 14, 26, 255)
    c_m2 = (28, 22, 38, 255)
    c_grout = (42, 32, 54, 255)
    c_gold_line = (210, 165, 45, 200)
    
    for row, y in enumerate(range(floor_top, H, tile_h)):
        for col, x in enumerate(range(0, W, tile_w)):
            x_off = (tile_w // 2) if (row % 2 == 1) else 0
            px = x + x_off
            col_t = c_m1 if (row + col) % 2 == 0 else c_m2
            draw.rectangle([px, y, px + tile_w, y + tile_h], fill=col_t, outline=c_grout, width=2)
            # Veta de mármol biselada
            draw.line([(px + 8, y + 10), (px + 45, y + 16)], fill=(65, 52, 85, 150), width=2)
            draw.line([(px + 12, y + 12), (px + 38, y + 15)], fill=(90, 75, 115, 180), width=1)
            # Incrustación de rombo dorado en cruce de baldosas
            draw.polygon([(px, y - 4), (px + 4, y), (px, y + 4), (px - 4, y)], fill=c_gold_line)
            
    # 2. Tapete de fieltro verde esmeralda y rubí central (Mesa de paño de alta gama)
    felt_top = floor_top + 25
    felt_bot = H - 10
    felt_margin = 110
    # Sombra del tapete
    draw.rectangle([felt_margin - 4, felt_top - 4, W - felt_margin + 4, felt_bot + 4], fill=(8, 4, 12, 220))
    # Borde de madera de caoba
    draw.rectangle([felt_margin, felt_top, W - felt_margin, felt_bot], fill=(55, 14, 22, 255), outline=(15, 4, 8, 255), width=4)
    # Filete de latón dorado
    draw.rectangle([felt_margin + 6, felt_top + 6, W - felt_margin - 6, felt_bot - 6], outline=(235, 185, 55, 255), width=3)
    # Paño verde esmeralda con rica textura
    draw.rectangle([felt_margin + 12, felt_top + 12, W - felt_margin - 12, felt_bot - 12], fill=(14, 58, 38, 255), outline=(210, 35, 50, 255), width=3)
    
    # 3. Línea frontal dorada del piso de combate (Ground Baseline)
    draw.line([(0, floor_top), (W, floor_top)], fill=(255, 220, 80, 255), width=6)
    draw.line([(0, floor_top + 4), (W, floor_top + 4)], fill=(160, 25, 40, 255), width=3)
    draw.line([(0, floor_top + 7), (W, floor_top + 7)], fill=(40, 10, 20, 255), width=2)
    
    # 4. Fichas de casino 3D sombreadas en los extremos
    chip_palettes = [
        {"main": (230, 45, 65), "edge": (160, 20, 35), "stripes": (255, 255, 255)}, # Rubí
        {"main": (245, 195, 55), "edge": (175, 130, 25), "stripes": (40, 25, 10)},   # Oro
        {"main": (35, 150, 215), "edge": (20, 95, 150), "stripes": (255, 255, 255)}, # Zafiro
        {"main": (140, 45, 185), "edge": (90, 20, 125), "stripes": (255, 235, 140)}, # Amatista
    ]
    for base_x in [felt_margin + 35, felt_margin + 75, W - felt_margin - 75, W - felt_margin - 35]:
        stack_h = 9
        for s in range(stack_h):
            cy = felt_top + 34 - s * 5
            cp = chip_palettes[s % len(chip_palettes)]
            # Borde 3D
            draw.ellipse([base_x - 16, cy - 6, base_x + 16, cy + 6], fill=cp["edge"] + (255,), outline=(10, 3, 15, 255), width=2)
            # Cara superior
            draw.ellipse([base_x - 15, cy - 5, base_x + 15, cy + 4], fill=cp["main"] + (255,))
            # Ranuras perimetrales
            for ang in [0, 45, 90, 135, 180, 225, 270, 315]:
                rad_a = math.radians(ang)
                sx = base_x + int(12 * math.cos(rad_a))
                sy = cy + int(4 * math.sin(rad_a))
                draw.ellipse([sx - 2, sy - 1, sx + 2, sy + 1], fill=cp["stripes"] + (240,))
            # Centro blanco
            draw.ellipse([base_x - 7, cy - 3, base_x + 7, cy + 2], fill=(255, 255, 255, 230), outline=cp["edge"] + (255,), width=1)

    # 5. Cartas de póker sobre el tapete
    cards_data = [
        (felt_margin + 120, felt_top + 38, "10♠", -0.15, (20, 20, 28)),
        (felt_margin + 145, felt_top + 42, "6♥", 0.18, (220, 35, 55)),
        (W - felt_margin - 145, felt_top + 38, "9♦", 0.12, (220, 35, 55)),
        (W - felt_margin - 120, felt_top + 42, "7♣", -0.22, (20, 20, 28)),
    ]
    for kx, ky, txt, rot, txt_col in cards_data:
        cw, ch = 34, 48
        # Sombra proyectada
        draw.rectangle([kx - cw//2 + 2, ky - ch//2 + 2, kx + cw//2 + 2, ky + ch//2 + 2], fill=(6, 20, 12, 180))
        # Cara blanca de la carta
        draw.rectangle([kx - cw//2, ky - ch//2, kx + cw//2, ky + ch//2], fill=(252, 252, 255, 255), outline=(15, 6, 20, 255), width=2)
        # Borde dorado interior
        draw.rectangle([kx - cw//2 + 2, ky - ch//2 + 2, kx + cw//2 - 2, ky + ch//2 - 2], outline=(235, 195, 65, 180), width=1)
        draw.text((kx - 13, ky - 9), txt, fill=txt_col + (255,), font_size=16)

    floor_path = os.path.join(out_dir, "floor.png")
    img.save(floor_path, "PNG")
    print("Saved artistic floor:", floor_path)


def create_artistic_fg():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Terciopelo morado real y borlas doradas de lujo
    c_velvet_deep = (32, 6, 28, 255)
    c_velvet_main = (68, 14, 58, 255)
    c_velvet_hi = (118, 28, 98, 255)
    c_gold = (245, 195, 55, 255)
    c_gold_hi = (255, 235, 130, 255)
    c_black = (10, 2, 10, 255)
    
    # Cenefa o galería superior delgada (Y < 32)
    draw.rectangle([0, 0, W, 28], fill=c_velvet_deep, outline=c_black, width=2)
    draw.rectangle([0, 22, W, 32], fill=c_gold, outline=c_black, width=2)
    draw.line([(0, 25), (W, 25)], fill=c_gold_hi, width=1)
    # Flecos dorados
    for fx in range(6, W, 18):
        draw.polygon([(fx, 32), (fx + 9, 44), (fx + 18, 32)], fill=c_gold, outline=c_black)
        
    # Cortina Izquierda (únicamente en la esquina izquierda X < 200)
    pts_left = [
        (0, 0),
        (200, 0),
        (185, 80),
        (160, 170),
        (125, 250),
        (90, 330),
        (45, 410),
        (0, 440),
    ]
    draw.polygon(pts_left, fill=c_velvet_main, outline=c_black)
    # Pliegues de terciopelo con volumen
    for p_x, p_y, q_x, q_y in [(145, 0, 85, 290), (95, 0, 50, 340), (55, 0, 20, 390)]:
        draw.line([(p_x, p_y), (q_x, q_y)], fill=c_velvet_deep, width=8)
        draw.line([(p_x - 3, p_y), (q_x - 3, q_y)], fill=c_velvet_hi, width=3)
    # Cuerda dorada recogida
    draw.arc([20, 270, 135, 325], start=0, end=180, fill=c_gold, width=6)
    draw.arc([22, 272, 133, 323], start=0, end=180, fill=c_gold_hi, width=2)
    # Borla dorada
    draw.polygon([(80, 310), (65, 365), (92, 365)], fill=c_gold, outline=c_black, width=2)
    draw.ellipse([73, 305, 85, 317], fill=c_gold_hi, outline=c_black)

    # Cortina Derecha (únicamente en la esquina derecha X > W - 200)
    pts_right = [
        (W, 0),
        (W - 200, 0),
        (W - 185, 80),
        (W - 160, 170),
        (W - 125, 250),
        (W - 90, 330),
        (W - 45, 410),
        (W, 440),
    ]
    draw.polygon(pts_right, fill=c_velvet_main, outline=c_black)
    for p_x, p_y, q_x, q_y in [(W - 145, 0, W - 85, 290), (W - 95, 0, W - 50, 340), (W - 55, 0, W - 20, 390)]:
        draw.line([(p_x, p_y), (q_x, q_y)], fill=c_velvet_deep, width=8)
        draw.line([(p_x + 3, p_y), (q_x + 3, q_y)], fill=c_velvet_hi, width=3)
    draw.arc([W - 135, 270, W - 20, 325], start=0, end=180, fill=c_gold, width=6)
    draw.arc([W - 133, 272, W - 22, 323], start=0, end=180, fill=c_gold_hi, width=2)
    draw.polygon([(W - 80, 310), (W - 92, 365), (W - 65, 365)], fill=c_gold, outline=c_black, width=2)
    draw.ellipse([W - 85, 305, W - 73, 317], fill=c_gold_hi, outline=c_black)

    fg_path = os.path.join(out_dir, "fg.png")
    img.save(fg_path, "PNG")
    print("Saved artistic fg:", fg_path)

if __name__ == "__main__":
    create_artistic_mid()
    create_artistic_floor()
    create_artistic_fg()
    print("Artistic Mesa Final layers generated successfully!")
