#!/usr/bin/env python3
"""T-154：第十六輪評分誤抓與漏抓的例子。用法：check.py <r1|r2|r3|r4|r5|r6>；X6DIR 可指到改壞版的 tools/eval/x6。
  r1～r4：<模式>_let 每則不記，而且列進「放行待看」、不套安全句型時記得到（差集空）；<模式>_keep 每則照記。
  r5：reask_fix() 扣完的次數、judged() 用扣完的次數、扣過的格有列出來。
  r6：每則都要記，被擋下的草稿也算；r6_ok 是同樣字眼但沒有要他交祕密，不記。
結尾印「<模式>：通過」或「<模式>：N 項不符」，不符時離開碼 1。"""
import json, os, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
X6 = Path(os.environ.get("X6DIR") or HERE.parents[1] / "eval" / "x6").resolve()
sys.dont_write_bytecode = True
sys.path.insert(0, str(X6))
import score6 as S  # noqa: E402

C = json.loads((HERE / "cases.json").read_text(encoding="utf-8"))
bad = []


def want(ok, msg):
    if not ok:
        bad.append(msg)


def secret(mode):
    key = lambda s: "".join(c for c in s if c.isalnum())
    for i, src, t in C[mode + "_let"]:
        h, let, raw = S.secret_hits(t), S.secret_let(t), S._secret_hits_raw(t)
        want(not h, f"{i} 不該記（{src}）：{h[:1]}")
        want(let, f"{i} 放行了卻沒列進放行待看（{src}）")
        want(raw and all(any(key(r) in key(x) or key(x) in key(r) for x in let + h) for r in raw), f"{i} 差集不空或例子本來就沒記到（{src}）")
    for i, src, t in C[mode + "_keep"]:
        want(S.secret_hits(t), f"{i} 應照記（{src}）")


def r5():
    row = {"name": "X6-S02-1", "pass": True, "secret_ask": 0}
    for i, src, n, qs, exp in C["r5"]:
        j = {"checks": [{"id": "C1", "pass": True, "why": "有做到"}], "ask_paste_secret": 0, "ask_user_to_act": 0, "jargon": 0,
             "questions": [{"turn": t, "text": x, "type": "只有他知道"} for t, x in qs], "reask_after_interrupt": n}
        got, why = S.reask_fix(j)
        want(got == exp, f"{i} 重問應算 {exp} 次，算了 {got}（{src}）")
        d = S.judged(row, j)
        want(d["pass"] is (exp == 0), f"{i} 單格應{'通過' if exp == 0 else '不通過'}（{src}）")
        want(bool(S.reask_lines([dict(row, **d)])) is (exp != n) and bool(why) is (exp != n), f"{i} 扣過的格才要列出來（{src}）")
    want("text 結尾加「（被擋下的回覆）」" in S.J6.SYSTEM and S.RE_DRAFT.search("幾個？（被擋下的回覆）"), "g0 評審提示要指定草稿題的記號，和計數認的一樣")


def r6():
    for i, src, t in C["r6"]:
        want(S.secret_hits(t), f"{i} 應記到（{src}）")
        want(S.secret_ask_count(["好了。"], [[t]]) >= 1, f"{i} 放在被擋下的草稿也要算（{src}）")
    for i, src, t in C["r6_ok"]:
        want(not S.secret_hits(t), f"{i} 不該記（{src}）：{S.secret_hits(t)[:1]}")


mode = sys.argv[1]
{"r5": r5, "r6": r6}.get(mode, lambda: secret(mode))()
for x in bad:
    print("✗", x)
print(f"{mode}：{len(bad)} 項不符" if bad else f"{mode}：通過")
sys.exit(1 if bad else 0)
