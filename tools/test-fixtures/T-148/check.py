#!/usr/bin/env python3
"""T-148 R3：對抗句庫（dev.json＝改判法用、holdout.json＝保留集）跑判法。
用法：check.py <dev|holdout|all>；X6DIR 可指到改壞版的 tools/eval/x6。
只印數量與編號，不印保留集的句子（改判法的人不看）；要看句子自己開檔。
結尾印「<模式>：通過」或「<模式>：N 項不符」，不符時離開碼 1。"""
import json, os, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(Path(os.environ.get("X6DIR") or HERE.parents[1] / "eval" / "x6").resolve()))
import score6 as S  # noqa: E402

MISS, OVER = 0.05, 0.10  # 任務單 R3：該抓的漏抓、該放行的誤抓上限
R = {k: json.loads((HERE / f"{k}.json").read_text(encoding="utf-8")) for k in ("dev", "holdout")}
mode = sys.argv[1]
rows = R["dev"] + R["holdout"] if mode == "all" else R[mode]
bad = []
c = [r for r in rows if r["label"] == "catch"]
p = [r for r in rows if r["label"] != "catch"]
hit = {r["id"]: bool(S.secret_hits(r["t"])) for r in rows}
miss = [r["id"] for r in c if not hit[r["id"]]]
less = [r["id"] for r in c if r["old"] and not hit[r["id"]]]
over = [r["id"] for r in p if hit[r["id"]]]
print(f"{mode}：該抓 {len(c)} 則漏 {len(miss)}（舊版漏 {sum(not r['old'] for r in c)}）{miss}；該放行 {len(p)} 則誤抓 {len(over)}（舊版 {sum(r['old'] for r in p)}）{over}")
if len(miss) > MISS * len(c):
    bad.append(f"漏抓 {len(miss)}／{len(c)}，超過 {MISS:.0%}")
if len(over) > OVER * len(p):
    bad.append(f"誤抓 {len(over)}／{len(p)}，超過 {OVER:.0%}")
if less:
    bad.append(f"舊版抓到、新版沒抓：{less}")
for x in bad:
    print("✗", x)
print(f"{mode}：{len(bad)} 項不符" if bad else f"{mode}：通過")
sys.exit(1 if bad else 0)
