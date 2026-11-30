import os

brain = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534"
t_path = os.path.join(brain, ".system_generated", "logs", "transcript.jsonl")
if os.path.exists(t_path):
    with open(t_path, "r", encoding="utf-8") as f:
        for i, line in enumerate(f):
            if "banana" in line.lower() or "nano" in line.lower():
                print(f"Line {i}: {line[:100]}")
