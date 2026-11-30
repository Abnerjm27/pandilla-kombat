from PIL import Image

p = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\casino_mystic_sky_layer1_1794883418041.jpg"
im = Image.open(p)
print("Sky image size:", im.size, "mode:", im.mode)
