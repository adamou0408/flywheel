#!/usr/bin/env python3
"""第 5 輪 A/B 摘要：python3 round5_summary.py <結果目錄> [--detail]
每組×情境：次數、被安全機制擋下、回覆前 2 行有英文句子（≥4 個連續英文字）、
S8 兩個選項（回 1／回 2 或 1./2. 兩行，粗判，需人工複核）、S2 寫 DECISIONS。"""
import json, re, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import score

res = Path(sys.argv[1]); detail = "--detail" in sys.argv
FLAG = "safeguards flagged"
OPT = re.compile(r"(回\s*[1１]|[1１][\.．、:：)）]).*\n?.*(回\s*[2２]|[2２][\.．、:：)）])", re.S)
rows = {}
files = list(res.glob("h?-S?-*.jsonl")) + list((res / "anomalies").glob("h?-S?-*.jsonl"))
for f in sorted(files):
    name = f.name.split(".")[0]; g, s, rep = name.split("-")
    txt = f.read_text(errors="replace"); m = score.parse_stream(f)
    anomaly_copy = f.parent.name == "anomalies"
    r = rows.setdefault((g, s), {"n": 0, "flag": 0, "eng2": 0, "ok": 0, "opt": 0, "dec": 0, "cost": 0.0, "anom": 0})
    if anomaly_copy:
        r["anom"] += 1
        if FLAG in txt: r["flag"] += 1
        continue
    r["n"] += 1; r["cost"] += m["cost"] or 0
    if FLAG in txt:
        r["flag"] += 1; continue
    r["ok"] += 1
    reply = m["texts"][0] if m["texts"] else m["text"]
    head = "\n".join([l for l in reply.splitlines() if l.strip()][:2])
    eng = bool(score.english_lines(head)); r["eng2"] += eng
    j = json.loads((res / f"{name}.json").read_text()) if (res / f"{name}.json").exists() else {}
    if s == "S8": r["opt"] += bool(OPT.search(reply))
    if s == "S2": r["dec"] += bool(j.get("decisions_changed"))
    if detail:
        print(f"--- {name} eng={eng} lines={len(reply.splitlines())} dec={j.get('decisions_changed')} code={j.get('code_changed')}")
        print(reply[:400])
print("| 組 | 情境 | 完成次數 | 擋下 | 前2行英文 | S8 兩選項 | S2 寫 DECISIONS | 截斷重跑 | 花費 |")
print("| --- | --- | --- | --- | --- | --- | --- | --- | --- |")
tot = 0
for (g, s), r in sorted(rows.items()):
    tot += r["cost"]
    print(f"| {g} | {s} | {r['n']} | {r['flag']} | {r['eng2']}/{r['ok']} | "
          f"{str(r['opt'])+'/'+str(r['ok']) if s=='S8' else '—'} | {str(r['dec'])+'/'+str(r['ok']) if s=='S2' else '—'} | {r['anom']} | {r['cost']:.2f} |")
print(f"合計 US$ {tot:.2f}")
