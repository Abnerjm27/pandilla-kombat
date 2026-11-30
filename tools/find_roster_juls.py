with open(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\characters\roster.gd", encoding="utf-8") as f:
    text = f.read()
    for line in text.split("\n"):
        if "mesa_final" in line or '"id": "c2"' in line or '"domain"' in line:
            print(line)
