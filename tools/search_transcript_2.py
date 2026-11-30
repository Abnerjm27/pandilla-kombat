import json

t_path = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.system_generated\logs\transcript.jsonl"
with open(t_path, "r", encoding="utf-8") as f:
    for i, line in enumerate(f):
        if "process_sheet" in line:
            print(f"Line {i}: contains process_sheet")
            d = json.loads(line)
            # print tool calls
            for tc in d.get("tool_calls", []):
                print("  ", tc)
