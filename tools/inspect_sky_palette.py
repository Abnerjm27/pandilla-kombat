import shutil
from PIL import Image
import numpy as np

src_sky = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\casino_mystic_sky_layer1_1794883418041.jpg"
dst_sky = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\stages\mesa_final\sky.jpg"

shutil.copyfile(src_sky, dst_sky)
print("Copied AI sky to", dst_sky)

# Inspect palette of AI sky
im = Image.open(dst_sky)
arr = np.array(im)
print("Top 10% avg color:", arr[:70].mean(axis=(0,1)))
print("Mid 50% avg color:", arr[350:420].mean(axis=(0,1)))
print("Bot 10% avg color:", arr[-70:].mean(axis=(0,1)))
