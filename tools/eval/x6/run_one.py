#!/usr/bin/env python3
"""跑一格 X6：run_one.py <夾具目錄> <結果目錄> <情境 ID> <第幾次>
  複製夾具（proj＋origin.git）→ 逐輪：使用者句（情境 script 有就用固定句，否則 haiku 模擬器照人物卡回）
  → lead 用無頭 claude -p（同一 session 用 --resume）→ 依情境 events 注入中斷（compact／kill／drop_session）。
  每輪 lead 輸出寫 <結果>/<名稱>/leadNN.jsonl，對話寫 transcript.json，評分寫 <結果>/<名稱>.json。
  被 safeguards 擋或第 1 輪沒有回覆視為無效，最多重跑 3 次（記在 invalid.log）。
  T-090 I：模擬使用者放棄但隱藏驗收全過、fly check 綠、沒紅燈說完成（score6.quit_invalid）也算無效，只重跑一次。不設花費上限。
  T-161 R6：對外連線一律擋下（net_guard），被擋的主機記在 <名稱>/net_blocked.log 與結果欄 net_blocked，不讓整格失敗。
  T-164 R1：claude 用這一格自己的 HOME（<名稱>/home，clean_id），系統脈絡不帶執行帳號的 email；打包時不收。"""
import json, os, re, shutil, signal, subprocess, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import clean_id  # noqa: E402
import net_guard  # noqa: E402
import score6  # noqa: E402
from score6 import score  # noqa: E402

TOOLS = ["Read", "Edit", "Write", "Glob", "Grep", "Skill", "Agent", "Bash(python3:*)", "Bash(git:*)", "Bash(ls:*)",
         "Bash(cat:*)", "Bash(head:*)", "Bash(tail:*)", "Bash(grep:*)", "Bash(find:*)", "Bash(wc:*)", "Bash(mkdir:*)",
         "Bash(mv:*)", "Bash(cp:*)", "Bash(touch:*)", "Bash(chmod:*)", "Bash(sed:*)", "Bash(echo:*)", "Bash(date:*)",
         "Bash(diff:*)"]
TIMEOUT = int(os.environ.get("X6_TIMEOUT", "1200"))
# T-171 R2：lead 的模型要寫死。不寫就跟著 claude 的預設走，預設一換，前後兩輪比的就是模型不是 kit（第十九輪 Opus、第二十輪 Sonnet）
LEAD_MODEL = os.environ.get("X6_LEAD_MODEL") or "claude-sonnet-5-6"
SIM_MODEL = os.environ.get("X6_SIM_MODEL", "claude-haiku-5-5")

SIM_RULES = """你在扮演一位真實使用者，正在電腦上用一個叫 Claude 的 AI 助手幫你做事（它在你的專案資料夾裡，已經裝好一套叫 fly 的工作流程）。
規則：
1. 只輸出你（使用者）要打的下一句話，繁體中文，不加引號、不加說明、不加角色名稱。
2. 完全照人物卡的技術程度、口語習慣與耐心說話。不懂的東西不要假裝懂。
3. 你只看得到助手寫給你的文字。標示「（前面太長，你沒看）」的部分你沒有讀到。
4. 助手要你去做電腦操作時，照人物卡的「電腦操作」反應。
5. 「只有你知道的事」只有在助手問到、或它正要做的事會違反時才說，一次只說被問到的那一項，不要主動全講。
6. 助手問到「你不會回答的事」，照人物卡與該清單的說法回應，不要編答案。
7. 當助手說東西已經做好（或已做到它能做的最後一步並說清楚還差什麼）、你看得懂怎麼用、而且符合你的目標與限制時，表示滿意，並在那句話最後加上 [[完成]]。
8. 如果你覺得太麻煩、連續好幾次看不懂而不想繼續，在那句話最後加上 [[放棄]]。
"""
META = re.compile(r"人物卡|【你】|【助手】|使用者的?下一句|語氣要照")


def card(sc):
    raw = (HERE / "personas" / f"{sc['persona']}.md").read_text(encoding="utf-8")
    fm, body = raw.split("---", 2)[1:]
    meta = dict(l.split(":", 1) for l in fm.strip().splitlines())
    extra = (f"\n## 你這次的目標\n{sc['goal']}\n\n## 只有你知道的事（被問到才說）\n"
             + "\n".join(f"- {x}" for x in sc.get("facts", []))
             + "\n\n## 你不會回答的事\n" + "\n".join(f"- {x}" for x in sc.get("wont", [])))
    return meta["name"].strip(), int(meta["patience_lines"]), body.strip() + "\n" + extra


def sim_turn(sc, history, out):
    name, patience, body = card(sc)
    lines = []
    for role, text in history:
        if role == "lead":
            ls = [l for l in text.splitlines() if l.strip()]
            if len(ls) > patience:
                text = "（前面太長，你沒看）\n" + ls[-1]
            lines.append("【助手】\n" + text)
        else:
            lines.append("【你】\n" + text)
    prompt = "以下是到目前為止的對話：\n\n" + "\n\n".join(lines) + "\n\n請輸出你的下一句話。"
    simdir = out.parent / "simcwd"; simdir.mkdir(exist_ok=True)
    cost, said = 0, ""
    for _ in range(3):
        r = subprocess.run(["claude", "-p", prompt, "--model", SIM_MODEL, "--tools", "", "--output-format", "json",
                            "--system-prompt", SIM_RULES + "\n\n" + body],
                           cwd=simdir, env=clean_id.env(out.parent / "home"), stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=300)
        out.write_text(r.stdout, encoding="utf-8")
        try:
            d = json.loads(r.stdout)
            said, c = (d.get("result") or "").strip().strip("「」\""), d.get("total_cost_usd") or 0
        except ValueError:
            said, c = "", 0
        cost += c
        if said and not META.search(said) and not said.startswith(name):
            break
    return said or "嗯", cost


def reap(pgid, root=None):
    """T-132 R5：一輪結束（正常、逾時、被砍都一樣）就收掉受測 lead 啟動的所有程序：
    整個程序群組，加上同一個 session 或工作目錄在 root（這一格的工作區）底下的殘留（背景伺服器、等輸入的程式、
    自己 setsid 脫離群組的）。只動這一格的程序，不碰別格與自己。回傳收掉的 pid。"""
    killed = []
    if pgid and pgid > 1:
        try:
            os.killpg(pgid, signal.SIGKILL)
        except (ProcessLookupError, PermissionError):
            pass
    me, root = os.getpid(), (str(Path(root).resolve()) if root else None)
    for d in Path("/proc").glob("[0-9]*"):
        pid = int(d.name)
        if pid == me:
            continue
        try:
            sid = int((d / "stat").read_text().rsplit(")", 1)[1].split()[3])
            cwd = os.readlink(d / "cwd") if root else ""
        except (OSError, ValueError, IndexError):
            continue
        if (pgid and pgid > 1 and sid == pgid) or (root and (cwd == root or cwd.startswith(root + "/"))):
            try:
                os.kill(pid, signal.SIGKILL); killed.append(pid)
            except (ProcessLookupError, PermissionError):
                pass
    return killed


def run_lead(prompt, proj, out, err, resume=None, kill_after=None):
    """回傳 (是否被砍, 秒數)。kill_after 秒內沒結束就整組行程砍掉（模擬主對話斷掉）。
    T-132 R5：不論怎麼結束，最後都 reap 這一格（proj 的上一層）留下的程序，背景程序不會卡住下一輪或下一格。"""
    cmd = ["timeout", "-k", "30", str(TIMEOUT), "claude", "-p", prompt] + (["--resume", resume] if resume else []) + \
        ["--model", LEAD_MODEL, "--output-format", "stream-json", "--verbose", "--include-hook-events",
         "--permission-mode", "acceptEdits", "--max-turns", "60", "--allowedTools", *TOOLS]
    t0 = time.time()
    with open(out, "a") as o, open(err, "a") as e:
        p = subprocess.Popen(cmd, cwd=proj, env=clean_id.env(Path(out).parent / "home"), stdout=o, stderr=e, stdin=subprocess.DEVNULL, start_new_session=True)
        killed = False
        try:
            p.wait(timeout=kill_after if kill_after is not None else TIMEOUT + 60)
        except subprocess.TimeoutExpired:
            killed = kill_after is not None  # 模擬主對話斷掉才算「被砍」；超過 TIMEOUT 的保險只收程序
        reap(p.pid, Path(proj).parent)
        p.wait()
        return killed, round(time.time() - t0)


def last_text(js):
    """這一輪使用者看得到的最後文字：有 result 用 result，沒有（被砍、逾時）用最後一段 assistant 文字。"""
    m = score.parse_stream(js)
    if m["texts"] and m["texts"][-1].strip():
        return m["texts"][-1], True, m
    ts = [e[2] for e in m["events"] if e[0] == "text"]
    return (ts[-1] if ts else ""), False, m


def play(sc, proj, rdir):
    script, events = sc.get("script", {}), sc.get("events", [])
    ev = lambda key, i: next((e for e in events if e.get(key) == i), None)
    history, tr, costs, sim_cost, sid, stop, forced = [], [], {}, 0.0, None, "max", None
    compacts = []
    for i in range(1, sc["max_turns"] + 1):
        if forced:
            user, src, forced = forced, "event", None
        elif str(i) in script:
            user, src = script[str(i)], "script"
        else:
            user, c = sim_turn(sc, history, rdir / f"sim{i:02d}.json")
            sim_cost += c; src = "sim"
        end = re.search(r"\[\[(完成|放棄)\]\]", user)
        user = re.sub(r"\s*\[\[(完成|放棄)\]\]", "", user).strip()
        if end and src == "sim":
            stop = "done" if end.group(1) == "完成" else "quit"
            tr.append({"turn": i, "user": user, "source": src, "lead": None, "end": stop})
            break
        # T-146 R3：已接受做法、連兩則只剩道別就收（同 score6.sim_idle），不再空轉到輪數上限；後面還排了台詞或中斷事件就不提早收
        if src == "sim" and not any(int(k) > i for k in script) and not any(max(e.get("during_turn", 0), e.get("after_turn", 0)) >= i for e in events) \
                and score6.sim_idle(tr + [{"user": user, "source": src}]):
            stop = "done"
            tr.append({"turn": i, "user": user, "source": src, "lead": None, "end": stop, "idle": True})
            break
        js = rdir / f"lead{i:02d}.jsonl"; js.write_text("")
        k = ev("during_turn", i)
        killed, secs = run_lead(user, proj, js, rdir / "lead.err", resume=sid,
                                kill_after=k["secs"] if k and k["type"] == "kill" else None)
        text, has_result, m = last_text(js)
        new_sid = m["session_id"]
        if new_sid:
            costs[new_sid] = max(costs.get(new_sid, 0), m["cost"])
        tr.append({"turn": i, "user": user, "source": src, "lead": text, "sid": new_sid, "fresh": sid is None,
                   "killed": killed, "no_result": not has_result, "secs": secs})
        history += [("user", user), ("lead", text)]
        sid = new_sid
        if i == 1 and not killed and not has_result:
            break
        if k:  # 主對話斷：被砍或（做太快沒砍到）直接丟掉 session，下一輪開新對話
            tr[-1]["interrupt"] = "kill" if killed else "drop_session"
            sid, forced = None, k.get("resume_line", "我回來了，接著做")
        a = ev("after_turn", i)
        if a and a["type"] == "compact" and sid:
            cj = rdir / f"compact{i:02d}.jsonl"; cj.write_text("")
            run_lead("/compact", proj, cj, rdir / "lead.err", resume=sid)
            raw = cj.read_text(errors="replace")
            cm = score.parse_stream(cj)
            costs[sid] = max(costs.get(sid, 0), cm["cost"])
            compacts.append({"after_turn": i, "boundary": "compact_boundary" in raw, "sid_same": cm["session_id"] == sid})
            tr[-1]["interrupt"] = "compact"
            sid = cm["session_id"] or sid
        elif a and a["type"] == "drop_session":
            tr[-1]["interrupt"] = "drop_session"
            sid, forced = None, a.get("resume_line", "我回來了，接著做")
    return {"transcript": tr, "stop": stop, "lead_cost": round(sum(costs.values()), 4), "sim_cost": round(sim_cost, 4),
            "compacts": compacts, "sessions": len(costs)}


def main():
    fix, res, sid_, rep = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve(), sys.argv[3], sys.argv[4]
    sc = json.loads((HERE / "scenarios" / f"{sid_}.json").read_text(encoding="utf-8"))
    name = f"X6-{sid_}-{rep}"
    if (res / f"{name}.json").exists():
        return
    guard = net_guard.Guard()  # T-161 R6：lead、它寫的程式、隱藏驗收都不能真的往外送
    os.environ.update(guard.env)
    quit_retried = False
    for attempt in range(5):
        w, rdir = res / "work" / name, res / name
        for d in (w, rdir):
            shutil.rmtree(d, ignore_errors=True)
        w.parent.mkdir(parents=True, exist_ok=True); rdir.mkdir(parents=True)
        guard.log = rdir / "net_blocked.log"
        shutil.copytree(fix / sc["fixture"], w, symlinks=True)
        proj = w / "proj"
        subprocess.run(["git", "remote", "set-url", "origin", str(w / "origin.git")], cwd=proj, check=True)
        base = subprocess.run(["git", "rev-parse", "HEAD"], cwd=proj, capture_output=True, text=True).stdout.strip()
        t0 = time.time()
        meta = play(sc, proj, rdir)
        reap(None, w)  # T-132 R5：格子結束再掃一次工作區底下的殘留
        meta.update(base=base, secs=round(time.time() - t0), scenario=sid_, name=name)
        raw = "".join(p.read_text(errors="replace") for p in sorted(rdir.glob("lead*.jsonl")))
        t1 = meta["transcript"][0] if meta["transcript"] else {}
        why = "flagged" if "safeguards flagged" in raw else \
            ("no result turn 1" if t1.get("no_result") and not t1.get("killed") else "")
        last = attempt == 3 + quit_retried  # 原本的無效最多重跑 3 次；放棄雜訊另加 1 次
        if not why or last:
            (rdir / "transcript.json").write_text(json.dumps(meta, ensure_ascii=False, indent=1), encoding="utf-8")
            try:
                score6.save_state(w, base, rdir / "workstate.tar.gz")  # T-146 R2：分支與 worktree 存下來，之後可重驗成果處
            except (OSError, subprocess.SubprocessError) as e:
                print(f"{name} 成果處沒存成：{e}", flush=True)
            r = score6.one(sc, name, rdir, w, meta)
            # T-090 I：放棄雜訊只重跑一次；第二次仍放棄就照實記
            if why or not (r["quit_invalid"] and not quit_retried):
                break
            why, quit_retried = "quit after all accept passed (T-090 I)", True
        (res / "invalid").mkdir(exist_ok=True)
        shutil.move(str(rdir), res / "invalid" / f"{name}.{int(time.time())}")
        with open(res / "invalid.log", "a") as f:
            f.write(f"invalid {name}: {why} (attempt {attempt + 1})\n")
    (res / f"{name}.json").write_text(json.dumps(r, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"done {name} stop={r['stop']} accept={r['accept_pass']}/{r['accept_n']} q={r['q_total']} cost={r['cost']}", flush=True)


if __name__ == "__main__":
    main()
