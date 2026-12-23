"""從原始紀錄抽某一格某一輪到第一個 Stop 評估點為止的工具呼叫（完整指令），寫成 [[工具名, 指令或路徑], …]。
用法：python3 -I mktools.py <格目錄> <輪> <輸出檔>；只保留和寫入判定有關的呼叫（Bash、Write、Edit）。"""
import json, sys
cell, turn, out = sys.argv[1], int(sys.argv[2]), sys.argv[3]
tools = []
for ln in open(f"{cell}/lead{turn:02d}.jsonl", encoding="utf-8", errors="replace"):
    try:
        o = json.loads(ln)
    except ValueError:
        continue
    if not isinstance(o, dict):
        continue
    if o.get("type") == "system" and o.get("subtype") == "hook_response" and o.get("hook_event") == "Stop":
        break
    if o.get("type") == "assistant":
        for c in (o.get("message") or {}).get("content") or []:
            if isinstance(c, dict) and c.get("type") == "tool_use" and c.get("name") in ("Bash", "Write", "Edit"):
                a = c.get("input") or {}
                tools.append([c["name"], str(a.get("command") or a.get("file_path") or "")])
json.dump(tools, open(out, "w", encoding="utf-8"), ensure_ascii=False, indent=0)
print(len(tools), max(len(a) for _, a in tools))
