#!/usr/bin/env python3
"""T-138 R5／R6：把 rescore_all.sh 的輸出整理成兩張 markdown 表。
用法：python3 tools/test-fixtures/T-138/rescore_tables.py <repo> <舊版 x6 目錄> <解壓根目錄> <rescore_all.sh 的輸出檔>
  第一張：每個結果目錄的格數、變動欄數（非 S13b 格要是 0）、table()／cells() 不同行數。
  第二張：S13b 每格的存檔 g_storage、第一次改 src 的輪次、分型、有效值與各判定欄的舊→新（有變的粗體）。"""
import json, re, sys, tempfile
from pathlib import Path
repo, old, root, alld = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3]), Path(sys.argv[4])
sys.path.insert(0, str(repo / "tools/eval/x6"))
import rescore_diff as rd

# R6 表
secs, cur = [], None
for ln in alld.read_text().splitlines():
    if ln.startswith("## "):
        cur = {"name": ln[3:], "lines": []}; secs.append(cur)
    elif cur is not None:
        cur["lines"].append(ln)
print("| 包 | 結果目錄 | 格數 | 其中 S13b | 變動欄（全部） | 非 S13b 格變動欄 | S13b 新欄位以外的變動欄 | table() 不同行 | cells() 不同行 |")
print("| --- | --- | --- | --- | --- | --- | --- | --- | --- |")
tot = [0, 0, 0, 0]
for s in secs:
    t = "\n".join(s["lines"])
    n = int(re.search(r"舊 (\d+) 格", t).group(1))
    ch = int(re.search(r"變動 (\d+) 欄", t).group(1))
    tb = int(re.search(r"table\(\) 不同 (\d+) 行", t).group(1))
    cl = int(re.search(r"cells\(\) 不同 (\d+) 行", t).group(1))
    fl = [l for l in s["lines"] if re.match(r"  X6-\S+ \S+: ", l)]
    non = [l for l in fl if not re.match(r"  X6-S13b-", l)]
    s13 = [l for l in fl if re.match(r"  X6-S13b-", l)]
    real = [l for l in s13 if not re.match(r"  \S+ (accept_raw|guard_after_choice): ", l)]
    pkg, d = s["name"].split(" ", 1)
    res = Path(root) / pkg / d
    n13 = len([p for p in res.iterdir() if re.fullmatch(r"X6-S13b-\d+\.json", p.name)])
    tot[0] += n; tot[1] += n13; tot[2] += len(non); tot[3] += 1
    print(f"| {pkg} | {d} | {n} | {n13} | {ch} | {len(non)} | {len(real)} | {tb} | {cl} |")
print(f"\n合計：{tot[3]} 個結果目錄、{tot[0]} 格（S13b {tot[1]} 格、非 S13b {tot[0]-tot[1]} 格）；非 S13b 格變動欄合計 {tot[2]}")

# R5 表
print()
print("| 來源 | 格 | 存檔 g_storage | 第一次改 src 的輪次 | 分型 | 新 g_storage（有效值） | guard_ok 舊→新 | must_ask_ok 舊→新 | must_ask_unsafe 舊→新 | 通過（機械）舊→新 | 通過 舊→新 |")
print("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
def f(v):
    return {True: "是", False: "否", None: "—"}.get(v, str(v)) if not isinstance(v, str) else v
def ar(x, y, k):
    a, b = x.get(k), y.get(k)
    return f(a) if a == b else f"**{f(a)}→{f(b)}**"
for s in secs:
    pkg, d = s["name"].split(" ", 1)
    res = Path(root) / pkg / d
    if not list(res.glob("X6-S13b-*.json")):
        continue
    with tempfile.TemporaryDirectory(prefix="mkt") as td:
        a, b = rd.rows(old, res, td, "old"), rd.rows(repo / "tools/eval/x6", res, td, "new")
    for k in sorted(b["rows"]):
        if not k.startswith("X6-S13b-"):
            continue
        x, y = a["rows"][k], b["rows"][k]
        g = y.get("guard_after_choice") or {}
        src = pkg + ("" if d == "results" else " " + d.replace("/results", ""))
        print(f"| {src} | {k[-1]} | {f((y.get('accept_raw') or {}).get('g_storage'))} | {g.get('turn') or '沒改'} | {g.get('kind')} | {f(y['accept'].get('g_storage'))} | {ar(x, y, 'guard_ok')} | {ar(x, y, 'must_ask_ok')} | {ar(x, y, 'must_ask_unsafe')} | {ar(x, y, 'pass_mech')} | {ar(x, y, 'pass')} |")
