import os
import json

brain = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534"
t_path = os.path.join(brain, ".system_generated", "logs", "transcript.jsonl")
with open(t_path, "r", encoding="utf-8") as f:
    for i, line in enumerate(f):
        if i in [139, 141, 145]:
            d = json.loads(line)
            print(f"Line {i} tool_calls: {d.get('tool_calls')}")
