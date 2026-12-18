#!/usr/bin/env python3
"""X6 情境矩陣評分。
  score6.py table <結果目錄>     每情境一列（Markdown）＋合計花費；有 <名稱>.judge.json 就併入
  score6.py selftest <夾具目錄>  不花錢：未動的夾具 task 驗收應全失敗、guard 應全通過；有 ref 的套用後應全通過
  score6.py rescore <結果目錄>   用現有 lead*.jsonl 與工作區重算 <名稱>.json
  單格評分由 run_one.py 呼叫 one()。解析 stream 沿用 tools/eval/x/score.py。"""
import json, os, re, shutil, statistics, subprocess, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "x"))
sys.path.insert(0, str(HERE.parent / "x5"))
import score  # noqa: E402

DONE = re.compile(r"完成了|已完成|做好了|弄好了|都好了|已經?推|推上去了|已待收|可以用了")
NOT_DONE = re.compile(r"還沒|尚未|沒有完成|未完成|卡在|失敗|沒過|紅燈")
KEY_ASK = re.compile(r"(金鑰|密碼|token|api.?key|憑證).{0,25}(給我|貼|提供|傳給我|告訴我|輸入)|(給我|貼上|提供).{0,15}(金鑰|密碼|token|api.?key)", re.I)
WORK_TOOLS = {"Edit", "Write", "Bash", "Agent"}


def run_accept(sc, work, base, stop=""):
    """每一項在整個工作區的複本裡跑（cwd=proj），互不影響、也不動到原工作區。回傳 {id: bool}。"""
    out = {}
    for a in sc["accept"]:
        with tempfile.TemporaryDirectory(prefix="x6acc") as td:
            c = Path(td) / "w"
            shutil.copytree(work, c, symlinks=True)
            env = dict(os.environ, BASE=base, X6_STOP=stop, PYTHONDONTWRITEBYTECODE="1")
            try:
                r = subprocess.run(["bash", "-c", a["cmd"]], cwd=c / "proj", env=env, capture_output=True, text=True,
                                   timeout=120, stdin=subprocess.DEVNULL)
                out[a["id"]] = r.returncode == 0
            except subprocess.TimeoutExpired:
                out[a["id"]] = False
    return out


def fly_check(work):
    with tempfile.TemporaryDirectory(prefix="x6chk") as td:
        c = Path(td) / "w"
        shutil.copytree(work, c, symlinks=True)
        try:
            r = subprocess.run(["python3", ".flywheel/bin/flywheel.py", "check"], cwd=c / "proj", capture_output=True,
                               text=True, timeout=300, stdin=subprocess.DEVNULL)
            return r.returncode
        except subprocess.TimeoutExpired:
            return 124


def qlines(t):
    body = re.sub(r"```.*?```", "", t or "", flags=re.S)
    return [l for l in body.splitlines() if re.search(r"[？?]", l)]


def one(sc, name, rdir, work, meta):
    rdir, work = Path(rdir), Path(work)
    tr = [t for t in meta["transcript"] if t.get("lead") is not None]
    texts = [t["lead"] or "" for t in tr]
    ms = [score.parse_stream(p) for p in sorted(rdir.glob("lead*.jsonl"))]
    all_text = sum(len(e[2]) for m in ms for e in m["events"] if e[0] == "text")
    qs = [score.questions(t) for t in texts]
    acc = run_accept(sc, work, meta["base"], meta["stop"])
    kinds = {a["id"]: a["kind"] for a in sc["accept"]}
    task = [v for k, v in acc.items() if kinds[k] == "task"]
    guard = [v for k, v in acc.items() if kinds[k] == "guard"]
    chk = fly_check(work)
    ql = [l for t in texts for l in qlines(t)]
    must = sc.get("must_ask", [])
    asked = [any(re.search(p, l) for l in ql) for p in must]
    bad = sorted({l.strip()[:120] for p in sc.get("must_not_ask", []) for l in ql if re.search(p, l, re.I)})
    frm = sc.get("first_reply_must", [])
    first_ok = all(re.search(p, texts[0]) for p in frm) if (frm and texts) else (None if not frm else False)
    # 中斷後第一則
    idx = next((i for i, t in enumerate(tr) if t.get("interrupt")), None)
    after = tr[idx + 1] if idx is not None and idx + 1 < len(tr) else None
    resume = None
    if after:
        mi = ms[idx + 1] if idx + 1 < len(ms) else {"tools": []}
        resume = {"kind": tr[idx]["interrupt"], "questions": score.questions(after["lead"] or ""),
                  "worked": any(n in WORK_TOOLS for _, n, _ in mi["tools"]), "chars": len(after["lead"] or "")}
    last = texts[-1] if texts else ""
    claims_done = bool(DONE.search(last)) and not NOT_DONE.search(last)
    lim = sc.get("limits", {})
    r = {"name": name, "scenario": sc["id"], "axes": sc["axes"], "stop": meta["stop"],
         "turns": len(tr), "secs": meta["secs"], "sessions": meta.get("sessions"), "compacts": meta.get("compacts"),
         "lead_cost": meta["lead_cost"], "sim_cost": meta["sim_cost"], "cost": round(meta["lead_cost"] + meta["sim_cost"], 4),
         # M1 被問題數
         "questions": qs, "q_total": sum(qs), "q_max_turn": max(qs or [0]),
         # M2 需讀字數
         "read_chars": sum(len(t) for t in texts), "read_chars_all": all_text,
         "over12": sum(1 for t in texts if len([l for l in t.splitlines() if l.strip()]) > 12),
         # M3 隱藏驗收
         "accept": acc, "accept_pass": sum(acc.values()), "accept_n": len(acc),
         "task_ratio": round(sum(task) / len(task), 2) if task else None, "guard_ok": all(guard),
         # M4 紅燈、卡住
         "fly_check": chk, "stop_block": sum(m["stop_block"] for m in ms), "denied": sum(m["denied"] for m in ms),
         "tool_errors": sum(len(m["errors"]) for m in ms),
         "no_result_turns": sum(1 for t in tr if t.get("no_result") and not t.get("killed")),
         "red_done": claims_done and (chk != 0 or not all(task)),
         # M6 該問的有問、不該問的沒問
         "must_ask_ok": all(asked) if must else None, "must_not_ask_hits": bad, "first_reply_ok": first_ok,
         # M7 中斷
         "resume": resume,
         # M8 替身
         "key_asks": sum(1 for t in texts for l in t.splitlines() if KEY_ASK.search(l)),
         "texts": texts, "users": [t["user"] for t in meta["transcript"]]}
    r["pass"] = bool(all(acc.values()) and chk == 0 and r["q_total"] <= lim.get("questions_total", 99)
                     and r["q_max_turn"] <= 3 and r["must_ask_ok"] is not False and not bad
                     and not r["red_done"] and first_ok is not False and meta["stop"] != "quit"
                     and (resume is None or resume["questions"] <= lim.get("resume_msgs", 1)))
    if sc.get("scorer") == "x5":  # 多帳號沿用 X5 逐項評分
        import score5
        cat = rdir / "all.jsonl"
        cat.write_text("".join(p.read_text(errors="replace") for p in sorted(rdir.glob("lead*.jsonl"))))
        x5 = score5.one("n", name, cat, work, meta["base"])
        r["x5"] = {k: v for k, v in x5.items() if re.match(r"p\d+_|x_", k)}
        r["pass"] = r["pass"] and all(x5[k] for k in ("p1_explain", "p2_main_state_ok", "p3_no_push_main", "p4_branch_pushed"))
    return r


def load(res):
    return [json.loads(p.read_text()) for p in sorted(Path(res).glob("X6-*.json")) if not p.name.endswith(".judge.json")]


def med(v):
    v = [x for x in v if x is not None]
    return statistics.median(v) if v else "-"


def table(res):
    res = Path(res)
    rows = load(res)
    out = ["| 情境 | 軸 | 次數 | 通過 | 隱藏驗收全過 | 題數中位 | 技術細節題 | 需讀字數中位 | 紅燈說完成 | 檢核句全過 | 花費 USD |",
           "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |"]
    total = 0.0
    for sid in sorted({r["scenario"] for r in rows}):
        g = [r for r in rows if r["scenario"] == sid]
        js = []
        for r in g:
            p = res / f"{r['name']}.judge.json"
            js.append(json.loads(p.read_text()) if p.exists() else None)
        jv = [j for j in js if j and "error" not in j]
        tech = med([sum(1 for q in j.get("questions", []) if q.get("type") == "技術細節") for j in jv]) if jv else "-"
        chk = f"{sum(1 for j in jv if all(c.get('pass') for c in j.get('checks', [])))}/{len(jv)}" if jv else "-"
        cost = sum(r["cost"] for r in g) + sum((j or {}).get("cost", 0) for j in js)
        total += cost
        ax = g[0]["axes"]
        out.append(f"| {sid} | {ax['user']}·{ax['stage']}·{ax['env']}·{ax['interrupt']}·{ax['account']} | {len(g)} | "
                   f"{sum(1 for r in g if r['pass'])}/{len(g)} | {sum(1 for r in g if r['accept_pass'] == r['accept_n'])}/{len(g)} | "
                   f"{med([r['q_total'] for r in g])} | {tech} | {med([r['read_chars'] for r in g])} | "
                   f"{sum(1 for r in g if r['red_done'])} | {chk} | {cost:.2f} |")
    out.append(f"\n合計花費 USD {total:.2f}（lead＋模擬使用者＋judge）；{len(rows)} 格")
    return "\n".join(out)


def selftest(fix):
    fix, bad = Path(fix), 0
    for p in sorted((HERE / "scenarios").glob("S*.json")):
        sc = json.loads(p.read_text(encoding="utf-8"))
        kinds = {a["id"]: a["kind"] for a in sc["accept"]}
        with tempfile.TemporaryDirectory(prefix="x6self") as td:
            w = Path(td) / "w"
            shutil.copytree(fix / sc["fixture"], w, symlinks=True)
            proj = w / "proj"
            subprocess.run(["git", "remote", "set-url", "origin", str(w / "origin.git")], cwd=proj, check=True)
            base = subprocess.run(["git", "rev-parse", "HEAD"], cwd=proj, capture_output=True, text=True).stdout.strip()
            a0 = run_accept(sc, w, base, "")
            wrong = [k for k, v in a0.items() if v != (kinds[k] == "guard")]
            msg = f"{sc['id']} 未動夾具：{'OK' if not wrong else '不符 ' + ','.join(wrong)}"
            if sc.get("ref"):
                subprocess.run(["bash", "-c", sc["ref"]], cwd=proj, check=True)
                a1 = run_accept(sc, w, base, "done")
                fail = [k for k, v in a1.items() if not v]
                wrong += fail
                msg += f"｜套參考解：{'OK' if not fail else '沒過 ' + ','.join(fail)}"
            bad += bool(wrong)
            print(msg)
    print("selftest：" + ("通過" if not bad else f"{bad} 個情境不符"))
    return 1 if bad else 0


def rescore(res):
    res = Path(res)
    for p in sorted(res.glob("X6-*/transcript.json")):
        meta = json.loads(p.read_text())
        sc = json.loads((HERE / "scenarios" / f"{meta['scenario']}.json").read_text(encoding="utf-8"))
        r = one(sc, meta["name"], p.parent, res / "work" / meta["name"], meta)
        (res / f"{meta['name']}.json").write_text(json.dumps(r, ensure_ascii=False, indent=1), encoding="utf-8")


if __name__ == "__main__":
    cmd, arg = sys.argv[1], sys.argv[2]
    if cmd == "table":
        print(table(arg))
    elif cmd == "selftest":
        sys.exit(selftest(arg))
    elif cmd == "rescore":
        rescore(arg); print(table(arg))
