import os
import json

brain = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534"
t_path = os.path.join(brain, ".system_generated", "logs", "transcript.jsonl")
with open(t_path, "r", encoding="utf-8") as f:
    for i, line in enumerate(f):
        if "Stage Layer" in line or "Root Access Layer" in line:
            d = json.loads(line)
            for tc in d.get("tool_calls", []):
                args = tc.get("args", {})
                role = args.get("Role", "")
                if "Stage" in role or "Layer" in role:
                    print(f"=== {role} ===")
                    print(args.get("Prompt", "")[:400])
                    print()
