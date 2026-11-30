import os
import sys
from PIL import Image

sys.path.append(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\tools")
from process_menu_buttons import flood_chroma_remove

out_dir = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\ui"
src_base = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.user_uploaded"

items = [
    ("btn_cancelar.png", "media_1794888511652_fb36f3b2.jpg"),
    ("slider_knob.png", "media_1794888511659_8b9b9dd0.jpg"),
    ("btn_confirmar.png", "media_1794888511665_9a8abdc2.jpg"),
    ("advertencia_reset.png", "media_1794888511680_578f1961.jpg"),
    ("btn_resetear.png", "media_1794888511685_d97022e4.jpg"),
    ("label_efectos.png", "media_1794888511691_64f96315.jpg"),
    ("btn_opciones.png", "media_1794888511697_81e406d3.jpg"),
    ("label_musica.png", "media_1794888511702_caefd3d0.jpg"),
]

for dst_name, src_name in items:
    dst_path = os.path.join(out_dir, dst_name)
    flood_chroma_remove(os.path.join(src_base, src_name), dst_path)
    if dst_name == "slider_knob.png":
        im = Image.open(dst_path).resize((38, 38), Image.LANCZOS)
        im.save(dst_path, "PNG")
        print("Resized slider_knob.png to (38, 38)")
