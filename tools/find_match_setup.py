with open(r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\core\match\match_controller.gd", encoding="utf-8") as f:
    for i, line in enumerate(f.readlines()):
        if ".setup(" in line:
            print(f"{i+1}: {line.strip()}")
