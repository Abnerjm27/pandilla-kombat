import os
for root, dirs, files in os.walk("."):
    for f in files:
        if f.endswith(".gd"):
            p = os.path.join(root, f)
            with open(p, encoding="utf-8") as g:
                for i, line in enumerate(g.readlines()):
                    if "ground_y" in line:
                        print(f"{p}:{i+1}: {line.strip()}")
