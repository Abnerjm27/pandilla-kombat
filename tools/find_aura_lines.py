with open(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\core\fighter\fighter.gd", encoding="utf-8") as f:
    lines = f.readlines()
for i, line in enumerate(lines):
    if "saiyan" in line.lower() or "aura" in line.lower():
        print(f"{i+1}: {line.strip()}")
