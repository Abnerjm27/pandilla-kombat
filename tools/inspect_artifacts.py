import os

brain = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534"
for f in sorted(os.listdir(brain)):
    if "juls" in f.lower() or "sheet" in f.lower() or "cards" in f.lower() or "gambler" in f.lower():
        p = os.path.join(brain, f)
        if os.path.isfile(p):
            print(f, os.path.getsize(p))
