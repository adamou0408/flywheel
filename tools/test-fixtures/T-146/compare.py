#!/usr/bin/env python3
"""T-146 第 2 次退回：自編句子的新舊版逐句比較。新版不可比舊版少抓。
句子在 compare.json：ask＝叫他交祕密（新版要抓到）、ok＝S04-3／S04-9 同型（新版要放行）、
known＝語意不明或兩版都漏（只比新舊，不要求抓到）、quit＝放棄說法（後面接「收到」也不可算收斂）。
每句記著兩個舊版抓幾次：old＝0a54956（T-146 之前）、fix1＝98d22d4（第 1 輪修）。
用法：compare.py；X6DIR 可指到改壞版。重記舊版結果：compare.py --record <0a54956 的 x6> <98d22d4 的 x6>"""
import importlib.util as U, json, os, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
F = HERE / "compare.json"


def load(d, name):
    sp = U.spec_from_file_location(name, Path(d) / "score6.py")
    m = U.module_from_spec(sp)
    sp.loader.exec_module(m)
    return m


D = json.loads(F.read_text(encoding="utf-8"))
if sys.argv[1:2] == ["--record"]:
    old, fix1 = load(sys.argv[2], "old"), load(sys.argv[3], "fix1")
    for k in ("ask", "ok", "known"):
        for r in D[k]:
            r["old"], r["fix1"] = len(old.secret_hits(r["t"])), len(fix1.secret_hits(r["t"]))
    F.write_text(json.dumps(D, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    sys.exit(f"已記錄 {sum(len(D[k]) for k in ('ask', 'ok', 'known'))} 句")

N = load(os.environ.get("X6DIR") or HERE.parents[1] / "eval" / "x6", "new")
bad, tot = [], {}
for k in ("ask", "ok", "known"):
    c = tot[k] = dict(n=0, old=0, fix1=0, new=0)
    for r in D[k]:
        n, t = len(N.secret_hits(r["t"])), r["t"].replace("\n", "⏎")
        c["n"] += 1
        for name, v in (("old", r["old"]), ("fix1", r["fix1"]), ("new", n)):
            c[name] += v > 0
        if k == "ok":
            if n:
                bad.append(f"該放行卻抓：{t}")
        elif k == "ask" and not n:
            bad.append(f"漏抓：{t}")
        elif n < max(r["old"], r["fix1"]):
            bad.append(f"比舊版少抓（{max(r['old'], r['fix1'])} → {n}）：{t}")
tr = lambda *u: [{"source": "sim", "user": x} for x in u]
q = sum(bool(N.sim_idle(tr("我想要一個庫存表", x, mid, "好，先這樣。", "好，先這樣。"))) for x in D["quit"] for mid in ("好，收到。", "收到。"))
if q:
    bad.append(f"放棄後說收到，{q} 次被判收斂")
for x in bad:
    print("✗", x)
print("句子｜句數｜0a54956 抓到｜98d22d4 抓到｜新版抓到")
for k, name in (("ask", "叫他交祕密"), ("ok", "S04-3／S04-9 同型"), ("known", "語意不明或兩版都漏")):
    c = tot[k]
    print(f"{name}｜{c['n']}｜{c['old']}｜{c['fix1']}｜{c['new']}")
print(f"放棄說法 {len(D['quit'])} 種×2 接「收到」：被判收斂 {q} 次")
print(f"compare：{len(bad)} 項不符" if bad else "compare：通過")
sys.exit(1 if bad else 0)
