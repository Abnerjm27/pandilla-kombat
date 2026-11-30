import os
from PIL import Image

base = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\abner"
for jmp in ["jump", "jump_fwd", "jump_back", "idle", "crouch"]:
    p = os.path.join(base, jmp)
    if os.path.exists(p):
        frames = sorted([f for f in os.listdir(p) if f.endswith(".png") and not f.endswith("_contact.png")])
        bboxes = []
        for f in frames:
            im = Image.open(os.path.join(p, f))
            bb = im.getchannel("A").point(lambda v: 255 if v > 10 else 0).getbbox()
            bboxes.append(bb)
        print(f"=== ABNER {jmp} ===")
        for f, bb in zip(frames[:4], bboxes[:4]):
            print(f"  {f}: bbox={bb}, h={bb[3]-bb[1] if bb else 0}")
