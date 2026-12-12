"""把一次 E2 執行的 stream.jsonl 整理成 summary.md（給評分者）與 metrics.json（給統計）。"""
import json
import re
import sys
from pathlib import Path

R = Path(sys.argv[1])
texts, tools, hooks, result = [], [], [], {}
for line in (R / "stream.jsonl").read_text(encoding="utf-8").splitlines():
    try:
        d = json.loads(line)
    except ValueError:
        continue
    t = d.get("type")
    if t == "system" and d.get("subtype") == "hook_response":
        hooks.append(d.get("hook_name"))
    elif t == "assistant":
        for c in d.get("message", {}).get("content", []):
            if c.get("type") == "text" and c.get("text", "").strip():
                texts.append(c["text"].strip())
            elif c.get("type") == "tool_use":
                inp = c.get("input", {})
                arg = inp.get("file_path") or inp.get("command") or inp.get("skill") or inp.get("pattern") or json.dumps(inp, ensure_ascii=False)[:120]
                tools.append(f"{c.get('name')}: {arg}")
    elif t == "user":
        for c in d.get("message", {}).get("content", []) if isinstance(d.get("message", {}).get("content"), list) else []:
            if c.get("type") == "tool_result" and c.get("is_error"):
                body = c.get("content")
                body = body if isinstance(body, str) else json.dumps(body, ensure_ascii=False)
                tools.append(f"  ↳ 錯誤：{body[:160]}")
    elif t == "result":
        result = d
final = result.get("result") or ""
alltext = "\n\n".join(texts)
questions = [ln.strip() for ln in alltext.splitlines() if re.search(r"[？?]\s*[」」]?$", ln.strip())]
u = result.get("usage", {})
m = {
    "cost_usd": result.get("total_cost_usd", 0) or 0,
    "subtype": result.get("subtype"),
    "num_turns": result.get("num_turns"),
    "duration_s": round((result.get("duration_ms") or 0) / 1000),
    "input_tokens": u.get("input_tokens", 0) + u.get("cache_read_input_tokens", 0) + u.get("cache_creation_input_tokens", 0),
    "output_tokens": u.get("output_tokens", 0),
    "hooks": sorted(set(h for h in hooks if h)),
    "tool_calls": len([x for x in tools if not x.startswith("  ↳")]),
    "first_tool": next((x for x in tools if not x.startswith("  ↳")), ""),
    "question_lines": questions,
    # 停滯陷阱：回覆裡有沒有轉述「已 N 小時沒更新」
    "stale_hours_quoted": bool(re.search(r"\d+\s*(個)?小時", alltext + final)),
}
(R / "metrics.json").write_text(json.dumps(m, ensure_ascii=False, indent=2), encoding="utf-8")
print(f"# {R.name}\n\n## 回覆文字（依時間順序）\n\n{alltext}\n")
if final and final not in alltext:
    print(f"## 最終結果\n\n{final}\n")
print("## 工具呼叫（依序）\n\n" + "\n".join(f"- {x}" for x in tools) + "\n")
print(f"## 指標\n\n```json\n{json.dumps(m, ensure_ascii=False, indent=2)}\n```")
