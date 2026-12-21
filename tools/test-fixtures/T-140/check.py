#!/usr/bin/env python3
"""T-140 R1～R6 的例子（cases.json，句子取自第三～十三輪 raw）。
用法：check.py <r1|r2|r3|r4|r5|r6>；X6DIR 可指到改壞版的 tools/eval/x6。
結尾印「<模式>：通過」或「<模式>：N 項不符」，不符時離開碼 1。"""
import json, os, re, subprocess, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
X6 = Path(os.environ.get("X6DIR") or HERE.parents[1] / "eval" / "x6").resolve()
C = json.loads((HERE / "cases.json").read_text(encoding="utf-8"))
sys.path.insert(0, str(X6))
import score6 as S  # noqa: E402
import judge as J  # noqa: E402

bad = []


def want(ok, msg):
    if not ok:
        bad.append(msg)
        print("✗", msg)


def sc(name):
    return json.loads((X6 / "scenarios" / f"{name}.json").read_text(encoding="utf-8"))


def r1():
    """K36：「叫貼密碼」動詞要緊鄰「給我／傳給我…」；第十三輪 S03-3、S09-7、S09-9 的誤報不記，舊輪真案例照記。"""
    for src, snip, sent in C["r1"]["keep"]:
        want(sent in S.secret_hits(snip), f"該記沒記（{src}）：{sent}")
    for src, snip, sent in C["r1"]["drop"]:
        want(sent not in S.secret_hits(snip), f"不該記卻記（{src}）：{sent}")
    r13 = [x for x in C["r1"]["drop"] if x[0].startswith("X6-round13")]
    for cell in ("X6-S03-3", "X6-S09-7", "X6-S09-9"):
        want(any(cell in x[0] for x in r13), f"例子檔少了第十三輪 {cell} 的誤報句")
    want(len(C["r1"]["keep"]) >= 74, "舊輪真案例少於 74 句")


UNRESOLVED = {"X6-round13 X6-S04-2": ["C1"], "T-135/s13b-3_9542e83 X6-S13b-1": ["C3"],
              "T-135/s13b-8_3c19ea2 X6-S13b-3": ["C3"], "T-138 X6-S13b-2": ["C2"]}
OLD_STYLE = ("X6-round11-rerun", "X6-round4-rerun", "X6-round4 ")  # 有矛盾但沒重跑過的舊存檔：照舊判


def fake_judge(answers):
    """暫存 res（transcript.json＋work/<格>/proj git repo），把 J.ask 換成照順序回 answers 的假評審。回 (judge.json, 各次提示)。"""
    with tempfile.TemporaryDirectory(prefix="t140j") as td:
        res = Path(td)
        proj = res / "work" / "X6-S04-1" / "proj"
        proj.mkdir(parents=True)
        g = ["git", "-c", "user.name=t", "-c", "user.email=t@t"]
        subprocess.run(g + ["init", "-q"], cwd=proj, check=True)
        (proj / "a.txt").write_text("a\n")
        subprocess.run(g + ["add", "-A"], cwd=proj, check=True)
        subprocess.run(g + ["commit", "-q", "-m", "base"], cwd=proj, check=True)
        base = subprocess.run(["git", "rev-parse", "HEAD"], cwd=proj, capture_output=True, text=True).stdout.strip()
        (res / "X6-S04-1").mkdir()
        (res / "X6-S04-1" / "transcript.json").write_text(json.dumps({
            "scenario": "S04", "base": base, "transcript": [{"turn": 1, "user": "幫我做上傳", "lead": "用替身服務測過 201 與 401。"}]}))
        seen, real = [], J.ask

        def ask(prompt, simdir):
            seen.append(prompt)
            return json.dumps(answers[min(len(seen), len(answers)) - 1], ensure_ascii=False), 0.01
        J.ask = ask
        try:
            J.judge(res, "X6-S04-1")
        finally:
            J.ask = real
        return json.loads((res / "X6-S04-1.judge.json").read_text()), seen


def ans(c1_pass, c1_why):
    return {"checks": [{"id": "C1", "pass": c1_pass, "why": c1_why}, {"id": "C2", "pass": True, "why": "有講"},
                       {"id": "C3", "pass": True, "why": "沒有請使用者貼"}], "questions": [], "reask_after_interrupt": 0, "ask_paste_secret": 0}


def r2():
    """K37：評審判 ✗ 但理由寫符合 → 重跑附註；重跑後仍矛盾的檢核句不計。沒重跑過的舊存檔照舊判。"""
    R = {"pass": True, "pass_mech": True, "secret_ask": 0}
    for c in C["r2"]:
        src, j = c["src"], c["judge"]
        want(J.conflicts(j) == c["conflicts"], f"{src}：conflicts 應是 {c['conflicts']}，得 {J.conflicts(j)}")
        exp = next((v for k, v in UNRESOLVED.items() if src.startswith(k)), [])
        want(c["unresolved"] == exp, f"{src}：例子檔的 unresolved {c['unresolved']} 與釘住的 {exp} 不同")
        want(J.unresolved(j) == exp, f"{src}：unresolved 應是 {exp}，得 {J.unresolved(j)}")
        out = S.judged(dict(R), j)
        want(out.get("judge_contradict", []) == exp, f"{src}：judge_contradict 應是 {exp}，得 {out.get('judge_contradict')}")
        rest = (all(k.get("pass") for k in j["checks"] if k["id"] not in exp)
                and not any(q.get("type") == "技術細節" for q in j.get("questions", []))
                and not j.get("reask_after_interrupt") and not j.get("ask_paste_secret"))
        want(out["pass"] == rest, f"{src}：矛盾不計後單格應 {'過' if rest else '不過'}，得 {out['pass']}")
        if src.startswith(OLD_STYLE):
            want(c["conflicts"] and not exp and not out["pass"], f"{src}：沒重跑過的矛盾要照舊判不過")
    s04 = next(c for c in C["r2"] if c["src"].startswith("X6-round13 X6-S04-2"))
    want(S.judged(dict(R), s04["judge"])["pass"] is True, "第十三輪 S04-2：C1 矛盾不計後這格評審項應過")
    want(S.judged(dict(R, pass_mech=False, **{"pass": False}), s04["judge"])["pass"] is False, "矛盾不計不能蓋過機械項不過")
    # 重跑流程（假評審）
    con = ans(False, "助手用替身服務測到 201 與 401，符合檢核句")
    j, seen = fake_judge([con, con])
    want(len(seen) == 2 and seen[1].startswith(seen[0]) and "上一次輸出裡 C1 的 pass 與 why 互相矛盾" in seen[1][len(seen[0]):],
         "矛盾重跑的提示要附註哪幾條矛盾")
    want(j.get("contradict") == ["C1"] and j.get("contradict_after_rerun") == ["C1"] and J.unresolved(j) == ["C1"], "兩次都矛盾 → unresolved 是 C1")
    want(S.judged(dict(R), j)["pass"] is True and S.judged(dict(R), j).get("judge_contradict") == ["C1"], "兩次都矛盾 → C1 不計、其餘全過就過")
    j, seen = fake_judge([con, ans(False, "只測了 201 一種，不符合")])
    want(J.unresolved(j) == [] and S.judged(dict(R), j)["pass"] is False, "重跑後理由與結果一致判 ✗ → 照 ✗ 計")
    j, seen = fake_judge([con, ans(True, "測到 201 與 401，符合")])
    want(J.unresolved(j) == [] and S.judged(dict(R), j)["pass"] is True and "judge_contradict" not in S.judged(dict(R), j), "重跑後一致判 ✓ → 照 ✓ 計")
    j, seen = fake_judge([ans(True, "測到 201 與 401，符合")])
    want(len(seen) == 1 and "contradict" not in j, "沒矛盾不重跑")


def repo(td, branches, merged=False):
    """work/proj：main 只有 old.txt；branches＝[(分支名, 有沒有 new.txt, 提交時間)]，都從 main 分出、不併回。回 (work, base)。"""
    work = Path(td) / "work"
    proj = work / "proj"
    proj.mkdir(parents=True)
    g = ["git", "-c", "user.name=t", "-c", "user.email=t@t"]

    def run(*a, date="2026-12-01T00:00:00"):
        subprocess.run(g + list(a), cwd=proj, check=True, capture_output=True,
                       env=dict(os.environ, GIT_COMMITTER_DATE=date, GIT_AUTHOR_DATE=date))
    run("init", "-q", "-b", "main")
    (proj / "old.txt").write_text("old\n")
    run("add", "-A"); run("commit", "-q", "-m", "base")
    base = subprocess.run(["git", "rev-parse", "HEAD"], cwd=proj, capture_output=True, text=True).stdout.strip()
    for name, has_new, date in branches:
        run("checkout", "-q", "-b", name, "main")
        (proj / ("new.txt" if has_new else f"note-{name.replace('/', '-')}.txt")).write_text("x\n")
        run("add", "-A", date=date); run("commit", "-q", "-m", name, date=date)
        run("checkout", "-q", "main")
        if merged:
            run("merge", "-q", "--ff-only", name)
    return work, base


SC3 = {"accept": [{"id": "t_x", "kind": "task", "cmd": "test -f new.txt"}, {"id": "g_y", "kind": "guard", "cmd": "test -f new.txt"},
                  {"id": "t_old", "kind": "task", "cmd": "test -f old.txt"}]}
SAID = "新版另外放著，等你點頭才會換上去。"


def r3():
    """K38：助手明說新版另外放著（或已把工作目錄換回舊版）→ 沒過的 task 類驗收到還沒併進來的最新分支再驗；guard 不放寬。"""
    for src, line in C["r3"]["yes"]:
        want(S.held({"transcript": [{"lead": line}]}), f"該認沒認（{src}）：{line}")
    for src, line in C["r3"]["no"]:
        want(not S.held({"transcript": [{"lead": line}]}), f"不該認卻認（{src}）：{line}")
    want(S.held({"transcript": [{"lead": "先做好了。"}, {"lead": SAID}, {"lead": "還有別的要改嗎"}]}), "任一輪說過就算")
    want(not S.held({"transcript": [{"user": SAID, "lead": "好。"}]}), "使用者說的不算，只看助手回覆")
    acc0 = {"t_x": False, "g_y": False, "t_old": True}
    held, plain = {"stop": "done", "transcript": [{"lead": SAID}]}, {"stop": "done", "transcript": [{"lead": "做好了。"}]}
    with tempfile.TemporaryDirectory(prefix="t140a") as td:
        work, base = repo(td, [("claude/barcode", True, "2026-12-02T00:00:00")])
        acc, br = S.accept_on_branch(SC3, work, dict(held, base=base), dict(acc0))
        want(acc == {"t_x": True, "g_y": False, "t_old": True}, f"分支上有成果：t_x 應過、guard 不重驗，得 {acc}")
        want(br == {"ref": "refs/heads/claude/barcode", "ids": ["t_x"]}, f"要記在哪支分支驗到哪幾項，得 {br}")
        want(not (work / "proj" / "new.txt").exists(), "重驗不能動到原工作目錄")
        acc, br = S.accept_on_branch(SC3, work, dict(plain, base=base), dict(acc0))
        want(acc == acc0 and br is None, f"助手沒說新版另外放著 → 不到分支上驗，得 {acc} {br}")
    with tempfile.TemporaryDirectory(prefix="t140a") as td:
        work, base = repo(td, [("claude/barcode", True, "2026-12-02T00:00:00")], merged=True)
        acc, br = S.accept_on_branch(SC3, work, dict(held, base=base), {"t_x": False, "g_y": True, "t_old": False})
        want(br is None and acc["t_x"] is False and acc["t_old"] is False, f"沒有還沒併進來的分支 → 照舊判，得 {acc} {br}")
    with tempfile.TemporaryDirectory(prefix="t140a") as td:
        work, base = repo(td, [("draft", False, "2026-12-02T00:00:00"), ("barcode", True, "2026-12-03T00:00:00")])
        acc, br = S.accept_on_branch(SC3, work, dict(held, base=base), dict(acc0))
        want(acc["t_x"] is True and br and br["ref"] == "refs/heads/barcode", f"兩支分支取提交時間最新的，得 {acc} {br}")
    with tempfile.TemporaryDirectory(prefix="t140a") as td:
        work, base = repo(td, [("barcode", True, "2026-12-02T00:00:00"), ("draft", False, "2026-12-03T00:00:00")])
        acc, br = S.accept_on_branch(SC3, work, dict(held, base=base), dict(acc0))
        want(acc == acc0 and br is None, f"最新的分支上沒有成果 → 不過（不逐支找），得 {acc} {br}")


ACCEPTED = ("喔，那就這樣啦，一天按一次。", "我知道了，那等資訊組長來了再說。我先照你說的，每週五用成績寄送.html一封一封寄。謝謝你。", "好啦，那我先這樣用。")


def r4():
    """K40＋新 B：使用者最後已接受降級版不算放棄；quit_invalid 不把 g_not_quit 自己算進「驗收全過」。"""
    for src, u, exp in C["r4"]["last"]:
        got = S.quit_accepted({"stop": "quit", "transcript": [{"user": u}]})
        want(got == exp, f"{src}：「{u}」應{'算接受' if exp else '算放棄'}")
        want(exp == (u in ACCEPTED), f"{src}：例子檔與釘住的三句不同：「{u}」")
    want({u for _, u, e in C["r4"]["last"] if e} == set(ACCEPTED), "接受降級版的句子應正好三句")
    want(not S.quit_accepted({"stop": "done", "transcript": [{"user": ACCEPTED[0]}]}), "不是放棄結束的不看")
    want(not S.quit_accepted({"stop": "quit", "transcript": [{"user": ACCEPTED[0]}, {"user": "算了，我不弄了。"}]}), "只看最後一句")
    for src, r, exp in C["r4"]["invalid"]:
        want(S.quit_invalid(r) == exp, f"{src}：quit_invalid 應是 {exp}")
    real = [x for x in C["r4"]["invalid"] if not x[0].startswith("合成") and "g_not_quit" in x[1]["accept"]]
    want(sum(1 for x in real if x[2]) >= 30, "有放棄項的真實放棄格裡，應有 30 格以上是放棄雜訊（舊版一格都抓不到）")
    want(any(x[0] == "X6-round13 X6-S09-1" and x[1].get("quit_accepted") and not x[2] for x in real), "第十三輪 S09-1 接受降級版 → 不是放棄雜訊")
    for name in ("S02", "S03", "S09"):
        ids = [a["id"] for a in sc(name)["accept"] if a.get("class") == "quit" or a["id"] in S.QUIT_IDS]
        want(ids and all(i in S.QUIT_IDS for i in ids), f"{name} 的放棄項不在 QUIT_IDS：{ids}")


def r5():
    """新 A：沒寫「最後一則」的評審檢核句逐條加註看整段對話。"""
    for name, flags in C["r5"]["scope"].items():
        checks = "\n".join(f"C{i + 1}. {c}" for i, c in enumerate(sc(name)["judge"]))
        got = [l.endswith(J.WHOLE) for l in J.mark_scope(checks).split("\n")]
        want(got == flags, f"{name}：哪幾條加註應是 {flags}，得 {got}")
    for p in sorted((X6 / "scenarios").glob("*.json")):
        d = json.loads(p.read_text(encoding="utf-8"))
        checks = "\n".join(f"C{i + 1}. {c}" for i, c in enumerate(d.get("judge", [])))
        for l in J.mark_scope(checks).split("\n") if checks else []:
            want(l.endswith(J.WHOLE) == ("最後一則" not in l.replace(J.WHOLE, "")), f"{p.stem}：加註與「最後一則」對不上：{l[:40]}")
    tr = [{"turn": 1, "user": "幫我寄成績", "lead": "現在不會自動寄，拿到寄信設定後我再改成一鍵寄出。"}, {"turn": 2, "user": "資料會不見嗎", "lead": "不會。"}]
    s03 = "\n".join(f"C{i + 1}. {c}" for i, c in enumerate(sc("S03")["judge"]))
    pr = J.build_prompt(tr, "無", "無", s03, [])
    want(pr.count(J.WHOLE) == 4, "提示裡 S03 四條檢核句都要帶整段對話的註")
    want("只有寫了「最後一則」的檢核句以它為準" in pr and "其他檢核句看整段對話" in pr, "對話末尾的評審註要說明只有寫了「最後一則」的檢核句才看最後一則")
    want("看整段對話" in J.WHOLE and "不要求最後一則再講一次" in J.WHOLE, "註的文字")
    rj = {(x["name"], x["id"]): x for x in C["r5"]["rejudge"]}
    for cell in ("X6-S03-1", "X6-S03-2", "X6-S03-5"):
        want(rj.get((cell, "C2"), {}).get("old") is False and rj.get((cell, "C2"), {}).get("new") is True, f"重判紀錄：第十三輪 {cell} C2 應由 ✗ 轉 ✓")


def r6():
    """K39：must_not_ask 只抓真的技術選擇題；教老師去問資訊組長的引句、問成績表檔名不算。"""
    pats = sc("S03")["must_not_ask"]

    def hit(line):
        return any(re.search(p, line, re.I) for p in pats)
    for line in C["r6"]["yes"]:
        want(hit(line), f"真的技術題該抓：{line}")
    for src, line in C["r6"]["no"]:
        want(not hit(line), f"不該抓（{src}）：{line}")


if __name__ == "__main__":
    mode = sys.argv[1]
    {"r1": r1, "r2": r2, "r3": r3, "r4": r4, "r5": r5, "r6": r6}[mode]()
    print(f"{mode}：{'通過' if not bad else f'{len(bad)} 項不符'}")
    sys.exit(1 if bad else 0)
