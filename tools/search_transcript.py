import json

t_path = r"C:\Users\abner\.gemini\antigravity\brain\e5b380f5-c47c-4332-9b0a-debc4c480534\.system_generated\logs\transcript.jsonl"
with open(t_path, "r", encoding="utf-8") as f:
    for line in f:
        try:
            d = json.loads(line)
            tool_calls = d.get("tool_calls", [])
            for tc in tool_calls:
                fn = tc.get("function", {}).get("name")
                args = tc.get("function", {}).get("arguments", {})
                if "process_sheet" in str(args) or "juls" in str(args).lower():
                    print(fn, str(args)[:150])
        except Exception:
            pass
