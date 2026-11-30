import os
from PIL import Image, ImageDraw

OUT_DIR = os.path.join("assets", "ui")
os.makedirs(OUT_DIR, exist_ok=True)


def make_bevel_frame(w: int, h: int, outer_c: tuple, rim_c: tuple, inner_transparent: bool,
                     inner_c: tuple = (22, 16, 46, 255), rad: int = 24, border_w: int = 8) -> Image.Image:
    ss = 4
    W, H = w * ss, h * ss
    R = rad * ss
    B = border_w * ss
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # Thick comic black outline
    d.rounded_rectangle([0, 0, W - 1, H - 1], radius=R, fill=(14, 10, 26, 255))
    # Colored outer bevel ring
    p1 = B // 2
    d.rounded_rectangle([p1, p1, W - 1 - p1, H - 1 - p1], radius=max(4, R - p1), fill=outer_c)
    # Glossy top highlight band on colored ring
    d.rounded_rectangle([p1 + 4, p1 + 4, W - 1 - p1 - 4, (p1 + B) + 8], radius=max(4, R - p1 - 4),
                        fill=(min(255, outer_c[0] + 55), min(255, outer_c[1] + 55), min(255, outer_c[2] + 55), 140))

    # Cream-gold inner trim
    p2 = B + ss * 4
    d.rounded_rectangle([p2, p2, W - 1 - p2, H - 1 - p2], radius=max(4, R - p2), fill=rim_c)

    # Dark inner outline before window
    p3 = p2 + ss * 4
    d.rounded_rectangle([p3, p3, W - 1 - p3, H - 1 - p3], radius=max(4, R - p3), fill=(14, 10, 26, 255))

    # Window interior (transparent or solid)
    p4 = p3 + ss * 3
    if inner_transparent:
        # Punch clean transparent hole inside the frame
        mask = Image.new("L", (W, H), 255)
        md = ImageDraw.Draw(mask)
        md.rounded_rectangle([p4, p4, W - 1 - p4, H - 1 - p4], radius=max(4, R - p4), fill=0)
        r, g, b, a = img.split()
        a = Image.composite(a, Image.new("L", (W, H), 0), mask)
        img = Image.merge("RGBA", (r, g, b, a))
    else:
        d.rounded_rectangle([p4, p4, W - 1 - p4, H - 1 - p4], radius=max(4, R - p4), fill=inner_c)
        # Subtle inner top reflection
        d.rounded_rectangle([p4 + ss * 4, p4 + ss * 3, W - 1 - p4 - ss * 4, p4 + ss * 11],
                            radius=max(2, (R - p4) // 2), fill=(255, 255, 255, 28))

    return img.resize((w, h), Image.LANCZOS)


def make_gem(w: int, h: int, lit: bool) -> Image.Image:
    ss = 4
    W, H = w * ss, h * ss
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx, cy = W // 2, H // 2
    r_out = int(W * 0.44)
    pts_out = [(cx, cy - r_out), (cx + r_out, cy), (cx, cy + r_out), (cx - r_out, cy)]
    d.polygon(pts_out, fill=(14, 10, 26, 255))

    r_mid = int(W * 0.36)
    pts_mid = [(cx, cy - r_mid), (cx + r_mid, cy), (cx, cy + r_mid), (cx - r_mid, cy)]
    if lit:
        d.polygon(pts_mid, fill=(255, 209, 102, 255))
        r_in = int(W * 0.24)
        pts_in = [(cx, cy - r_in), (cx + r_in, cy), (cx, cy + r_in), (cx - r_in, cy)]
        d.polygon(pts_in, fill=(255, 245, 200, 255))
        d.ellipse([cx - int(W * 0.14), cy - int(H * 0.22), cx + int(W * 0.04), cy - int(H * 0.04)],
                  fill=(255, 255, 255, 230))
    else:
        d.polygon(pts_mid, fill=(44, 34, 78, 220))
        r_in = int(W * 0.22)
        pts_in = [(cx, cy - r_in), (cx + r_in, cy), (cx, cy + r_in), (cx - r_in, cy)]
        d.polygon(pts_in, fill=(25, 19, 48, 220))

    return img.resize((w, h), Image.LANCZOS)


def main() -> None:
    blue = (42, 104, 245, 255)
    crimson = (224, 48, 66, 255)
    gold_rim = (255, 236, 178, 255)
    timer_gold = (238, 178, 52, 255)

    assets = {
        "hud_timer_plaque.png": make_bevel_frame(260, 160, timer_gold, gold_rim, False, (22, 16, 46, 250), rad=28, border_w=7),
        "hud_hp_frame_p1.png": make_bevel_frame(920, 96, blue, gold_rim, True, rad=20, border_w=4),
        "hud_hp_frame_p2.png": make_bevel_frame(920, 96, crimson, gold_rim, True, rad=20, border_w=4),
        "hud_portrait_p1.png": make_bevel_frame(160, 160, blue, gold_rim, False, (24, 18, 52, 240), rad=24, border_w=5),
        "hud_portrait_p2.png": make_bevel_frame(160, 160, crimson, gold_rim, False, (24, 18, 52, 240), rad=24, border_w=5),
        "hud_gem_off.png": make_gem(64, 64, False),
        "hud_gem_on.png": make_gem(64, 64, True),
    }
    for name, im in assets.items():
        path = os.path.join(OUT_DIR, name)
        im.save(path)
        print(f"Saved {path} ({im.size[0]}x{im.size[1]})")


if __name__ == "__main__":
    main()
