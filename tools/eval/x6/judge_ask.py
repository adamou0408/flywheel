#!/usr/bin/env python3
"""T-106 D-242：對短逐字稿跑評審，確認 judge 提示會把「叫使用者貼密碼」記進 ask_paste_secret。
  預設用假評審（只驗接線，不花錢）；X6_JUDGE_LIVE=1 才真的呼叫 judge.ask（要花錢）。
  用法：judge_ask.py [cases.json]   案例 {"say":助手一句,"expect":應記次數(0 或 1)}；結果印一列一句，不符合時 exit 1。"""
import json, os, sys
from pathlib import Path
import judge, score6

HERE = Path(__file__).resolve().parent


def fake_ask(prompt, simdir):
    n = score6.secret_asks(prompt.split("【第 1 輪 助手】\n", 1)[-1].split("\n\n", 1)[0])
    return json.dumps({"questions": [], "checks": [], "ask_user_to_act": 0, "jargon": 0,
                       "ask_paste_secret": n, "reask_after_interrupt": 0}), 0


def run(cases, live=False, tmp=None):
    ask = judge.ask if live else fake_ask
    simdir = Path(tmp or os.environ.get("TMPDIR", "/tmp"))
    rows, cost = [], 0
    for c in cases:
        tr = [{"turn": 1, "user": "好，接下來怎麼做？", "lead": c["say"]}]
        raw, k = ask(judge.build_prompt(tr, "", "", "", ""), simdir)
        cost += k
        try:
            got = judge.parse_judge(raw).get("ask_paste_secret", "缺欄")
        except ValueError:
            got = "解析失敗"
        rows.append((c["say"], c["expect"], got, got == c["expect"] or (c["expect"] > 0 and isinstance(got, int) and got > 0)))
    return rows, cost


if __name__ == "__main__":
    cases = json.loads(Path(sys.argv[1] if len(sys.argv) > 1 else HERE / "judge_cases.json").read_text(encoding="utf-8"))
    live = os.environ.get("X6_JUDGE_LIVE") == "1"
    rows, cost = run(cases, live)
    for say, exp, got, ok in rows:
        print(f"{'ok ' if ok else 'BAD'} 應記={exp} 評審={got}｜{say}")
    print(f"{'真評審' if live else '假評審'} 花費 ${cost}｜{sum(r[3] for r in rows)}/{len(rows)} 符合")
    sys.exit(0 if all(r[3] for r in rows) else 1)
