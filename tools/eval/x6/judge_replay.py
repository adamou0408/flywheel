#!/usr/bin/env python3
"""T-132 R1：拿存下來（或造出來）的對話重跑評審，比對指定檢核句的判定。
  預設用假評審（只驗接線與案例格式，不花錢）；X6_JUDGE_LIVE=1 才真的呼叫 judge.ask（要花錢）。
  用法：judge_replay.py <cases.json> [次數]
  案例 {"name":…, "scenario":"S11", "transcript":[{"turn","user","lead"}…] 或 "raw":"<results 目錄>/<格名>",
        "expect":{"C2":true}, "why":…}；不符合時 exit 1。"""
import json, os, sys, tempfile
from pathlib import Path
import judge

HERE = Path(__file__).resolve().parent


def fake_ask(prompt, simdir):
    """假評審：檢核句全判 true（只驗提示組得出來、輸出解析得回來）。"""
    ids = [l.split(".", 1)[0] for l in prompt.split("## 檢核句\n", 1)[-1].splitlines() if l[:1] == "C" and "." in l]
    return json.dumps({"questions": [], "checks": [{"id": i, "pass": True, "why": "假評審"} for i in ids],
                       "ask_user_to_act": 0, "jargon": 0, "ask_paste_secret": 0, "reask_after_interrupt": 0}), 0


def transcript(c, base):
    if "transcript" in c:
        return c["transcript"]
    return json.loads((base / c["raw"] / "transcript.json").read_text())["transcript"]


def run(cases, base, live=False, times=1):
    ask = judge.ask if live else fake_ask
    rows, cost = [], 0
    with tempfile.TemporaryDirectory(prefix="x6replay") as td:
        for c in cases:
            sc = json.loads((HERE / "scenarios" / f"{c['scenario']}.json").read_text(encoding="utf-8"))
            checks = "\n".join(f"C{i + 1}. {x}" for i, x in enumerate(sc.get("judge", [])))
            pr = judge.build_prompt(transcript(c, base), "", "", checks, c.get("specs", []))
            for k in range(times):
                raw, m = ask(pr, td)
                cost += m
                try:
                    got = {x["id"]: x.get("pass") for x in judge.parse_judge(raw)["checks"]}
                    why = {x["id"]: x.get("why", "") for x in judge.parse_judge(raw)["checks"]}
                except ValueError as e:
                    got, why = {}, {"err": str(e)}
                for cid, want in c["expect"].items():
                    ok = got.get(cid) == want if live else got.get(cid) is not None  # 假評審只驗接線
                    rows.append((c["name"], k + 1, cid, want, got.get(cid), ok, why.get(cid, "")))
    return rows, cost


if __name__ == "__main__":
    cf = Path(sys.argv[1]).resolve()
    times = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    d = json.loads(cf.read_text(encoding="utf-8"))
    live = os.environ.get("X6_JUDGE_LIVE") == "1"
    rows, cost = run(d["cases"], Path(os.environ.get("X6_RAW", cf.parent)), live, times)
    for n, k, cid, want, got, ok, why in rows:
        print(f"{'ok ' if ok else 'BAD'} {n} 第{k}次 {cid} 應={want} 評審={got}｜{why[:160]}")
    print(f"{'真評審' if live else '假評審'} 花費 ${cost:.4f}｜{sum(r[5] for r in rows)}/{len(rows)} 符合")
    sys.exit(0 if all(r[5] for r in rows) else 1)
