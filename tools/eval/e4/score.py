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
