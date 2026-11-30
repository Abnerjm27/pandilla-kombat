import os

brain = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534"
for f in sorted(os.listdir(brain)):
    if "jump" in f.lower():
        print(f)
