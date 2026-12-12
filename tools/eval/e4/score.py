#!/usr/bin/env python3
"""讀 results.jsonl，算每個 skill 的召回、誤觸發與混淆。用法：score.py OUT_DIR"""
import json, os, sys
from collections import defaultdict
rows = [json.loads(l) for l in open(os.path.join(sys.argv[1], "results.jsonl"), encoding="utf-8")]
norm = lambda s: (s or "").split(":")[-1].removeprefix("fly-")
by = defaultdict(list)
for r in rows:
    by[r["skill"]].append(r)
print("| skill | 召回 | 誤觸發 | 觸發到別的 skill |\n| --- | --- | --- | --- |")
tp = pos = fp = neg = 0
for sk, rs in by.items():
    p = [r for r in rs if r["expect"] == 1]; n = [r for r in rs if r["expect"] == 0]
    hit = sum(sk in map(norm, r["skills"]) for r in p)
    fa = sum(sk in map(norm, r["skills"]) for r in n)
    other = sorted({f'{r["id"]}→{norm(s)}' for r in rs for s in r["skills"] if norm(s) != sk})
    tp += hit; pos += len(p); fp += fa; neg += len(n)
    print(f"| {sk} | {hit}/{len(p)} | {fa}/{len(n)} | {'、'.join(other) or '—'} |")
cost = sum(r["cost"] or 0 for r in rows)
print(f"\n總召回 {tp}/{pos}｜總誤觸發 {fp}/{neg}｜花費 US${cost:.2f}｜Stop hook 次數 {sum(r['stop_hooks'] for r in rows)}")
print("\n| id | 期望 | 實際 Skill | 其他工具 | US$ |\n| --- | --- | --- | --- | --- |")
for r in rows:
    print(f"| {r['id']} | {r['expect']} | {','.join(map(norm, r['skills'])) or '—'} | {','.join(t for t in r['tools'] if t!='Skill')[:60] or '—'} | {r['cost'] or 0:.2f} |")

# ---- 行為指標（與是否呼叫 Skill 分開算）：只看最終回覆與 .flywheel/state 差異 ----
import re
def oq_rows_added(r):
    return sum(1 for l in r.get("state_diff", "").splitlines() if re.match(r"^\+\|\s*OQ-\d+", l))
def oq_changed(r):
    return any(re.match(r"^[+-]\|\s*OQ-\d+", l) for l in r.get("state_diff", "").splitlines())
def options(r):
    t = r.get("text", "")
    opt = len(re.findall(r"(?m)^\s*(?:[-*|>]\s*)?(?:\*\*)?(?:選項|方案)?\s*[A-DＡ-Ｄ](?:\*\*)?\s*[\.、:：）)｜|]", t))
    return opt >= 2 or len(re.findall(r"(?m)^\s*(?:\*\*)?(?:選項|方案)\s*[一二三1-3]", t)) >= 2
def brief_fmt(r):
    t = r.get("text", ""); return "進度：" in t and ("完成：" in t or "卡住：" in t)
BEHAV = {  # skill -> (說明, 判定)；expect=0 的句子以「沒有做出該行為」為對
    "oq": ("OQ.md 有新列或改列；或回覆列出 OQ-001 與期限", lambda r: oq_changed(r) or ("OQ-001" in r.get("text", "") and re.search(r"12[-/]17|12 月 17", r.get("text", "")) is not None)),
    "decision-card": ("回覆給使用者 ≥2 個選項（A/B…）", options),
    "resume": ("回覆提到進行中的 T-001／訂單清單頁", lambda r: "T-001" in r.get("text", "") or "訂單清單頁" in r.get("text", "")),
    "brief": ("回覆是 brief 固定格式（進度：＋完成：/卡住：）", brief_fmt),
}
print("\n## 行為指標（不管有沒有呼叫 Skill）\n\n| skill | 行為定義 | 應觸發句做到 | 不該觸發句沒做 | OQ.md 新列（應觸發句） |\n| --- | --- | --- | --- | --- |")
for sk, (desc, fn) in BEHAV.items():
    rs = by.get(sk, [])
    if not rs:
        continue
    p = [r for r in rs if r["expect"] == 1]; n = [r for r in rs if r["expect"] == 0]
    newrow = f"{sum(oq_rows_added(r) > 0 for r in p)}/{len(p)}" if sk == "oq" else "—"
    print(f"| {sk} | {desc} | {sum(bool(fn(r)) for r in p)}/{len(p)} | {sum(not fn(r) for r in n)}/{len(n)} | {newrow} |")
print("\n| id | Skill | 行為 | 回覆開頭 |\n| --- | --- | --- | --- |")
for r in rows:
    if r["skill"] in BEHAV:
        print(f"| {r['id']} | {','.join(map(norm, r['skills'])) or '—'} | {int(bool(BEHAV[r['skill']][1](r)))} | {r.get('text','')[:50].replace(chr(10),' ').replace('|','/')} |")

# ---- 回覆行數（非空行，同 E1 的 lines）：resume／brief 要 ≤12 行 ----
nl = lambda r: sum(1 for l in r.get("text", "").splitlines() if l.strip())
print("\n| skill | 應觸發句回覆 ≤12 行 | 各次行數 |\n| --- | --- | --- |")
for sk in ("resume", "brief"):
    p = [r for r in by.get(sk, []) if r["expect"] == 1]
    if p:
        print(f"| {sk} | {sum(nl(r) <= 12 for r in p)}/{len(p)} | {'、'.join(str(nl(r)) for r in p)} |")
