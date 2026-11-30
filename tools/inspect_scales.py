import os
from PIL import Image

for char in ["abner", "juls"]:
    print(f"=== {char.upper()} ===")
    base = os.path.join(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters", char)
    if not os.path.exists(base):
        continue
    for d in sorted(os.listdir(base)):
        p = os.path.join(base, d)
        if os.path.isdir(p):
            frames = [f for f in os.listdir(p) if f.endswith(".png") and not f.endswith("_contact.png")]
            heights = []
            widths = []
            for f in frames:
                im = Image.open(os.path.join(p, f))
                bb = im.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
                if bb:
                    widths.append(bb[2] - bb[0])
                    heights.append(bb[3] - bb[1])
            if heights:
                avg_h = sum(heights) / len(heights)
                avg_w = sum(widths) / len(widths)
                print(f"{d:12s}: {len(frames)} frames, avg_h={avg_h:.1f} (min={min(heights)}, max={max(heights)}), avg_w={avg_w:.1f}")
            else:
                print(f"{d:12s}: 0 frames")
