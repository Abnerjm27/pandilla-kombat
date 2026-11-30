import os
import shutil
import sys
import numpy as np
from PIL import Image

sys.path.append(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\tools")
from process_sheet import chroma_alpha, despill, keep_main_blob

out_dir = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\ui"
os.makedirs(out_dir, exist_ok=True)

select_src = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1794886453289_f0f64747.jpg"
menu_src = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1794886453340_2d9a9151.jpg"
plaque_src = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded\media_1794886496857_375a315e.jpg"

shutil.copyfile(menu_src, os.path.join(out_dir, "menu_bg.jpg"))
shutil.copyfile(select_src, os.path.join(out_dir, "select_bg.jpg"))
print("Copied menu_bg.jpg and select_bg.jpg")

# Chroma key + crop title_panel.png
im = Image.open(plaque_src).convert("RGB")
rgb = np.asarray(im)
alpha = keep_main_blob(chroma_alpha(rgb))
clean = despill(rgb, alpha)
rgba = Image.fromarray(np.dstack([clean, (alpha * 255).astype(np.uint8)]), "RGBA")
bb = rgba.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox()
if bb:
    rgba = rgba.crop(bb)
rgba.save(os.path.join(out_dir, "title_panel.png"), "PNG")
print("Processed and saved title_panel.png, size:", rgba.size)
