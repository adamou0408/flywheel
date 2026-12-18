"""E3 一條線：新使用者（模擬）從空目錄開始，跟裝了 fly 的 lead 對話到做出第一版。

用法：python3 run_line.py <人物卡.md> <輸出目錄> [--max-turns 20] [--budget 4.3]
- lead：`claude -p`（預設模型）在 <輸出目錄>/repo 跑，第一輪後 `--resume`。
- 使用者模擬器：每輪呼叫一次 `claude -p --model $SIM_MODEL`，不給工具，只輸出下一句話。
  耐心規則機械執行：lead 一則回覆超過 patience_lines 行，模擬器只看到最後一行。
- 停止：模擬器說 [[完成]]／[[放棄]]、到 max-turns、或本線花費到 budget。
"""
import argparse
import json
import os
import re
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
KIT = Path(os.environ.get("KIT_REPO", HERE.parents[2]))
SIM_MODEL = os.environ.get("SIM_MODEL", "claude-haiku-5-5")
DROP_ENV = ["CLAUDE_ADDITIONAL_DIRECTORIES", "CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD", "CLAUDE_CODE_REMOTE",
            "CLAUDE_CODE_SESSION_ID", "CLAUDE_CODE_REMOTE_SESSION_ID", "CLAUDECODE", "CLAUDE_CODE_CHILD_SESSION",
            "CLAUDE_CODE_ENTRYPOINT", "CLAUDE_AFTER_LAST_COMPACT"]
# 未信任的工作區在 headless 下會忽略 .claude/settings.json 的 allow：照抄安裝出來的清單，
# 再加上真人在互動模式下大概會按「允許」的本機指令（跑 python／node、建資料夾、提交）。
ALLOW = ["Bash(python3 .flywheel/bin/flywheel.py *)", "Bash(python .flywheel/bin/flywheel.py *)",
         "Bash(git status *)", "Bash(git status)", "Bash(git diff *)", "Bash(git diff)",
         "Bash(git log *)", "Bash(git branch *)",
         "Bash(python3 *)", "Bash(python *)", "Bash(node *)", "Bash(ls *)", "Bash(mkdir *)",
         "Bash(git add *)", "Bash(git commit *)"]


def env():
    # 外層是雲端 session：只清 DROP_ENV 還會漏進遠端主機身分與額外工具（SendUserFile 等），
    # 試跑時 lead 因此說「我在遠端暫時主機上」並想傳檔給使用者。全部 CLAUDE*／CCR_* 都清掉。
    e = {k: v for k, v in os.environ.items() if not k.startswith(("CLAUDE", "CCR_", "AI_AGENT"))}
    for k in DROP_ENV:
        e.pop(k, None)
    return e


def parse_card(p):
    raw = Path(p).read_text(encoding="utf-8")
    meta = dict(re.findall(r"^(\w+):\s*(.+)$", raw.split("---")[1], re.M))
    return meta, raw.split("---", 2)[2].strip()


def parse_stream(path):
    texts, tools, hooks, skills, res, sid = [], [], [], [], {}, None
    blocked = []  # 第 7 輪：Stop hook 擋下的回覆原文
    for line in path.read_text(encoding="utf-8").splitlines():
        try:
            d = json.loads(line)
        except ValueError:
            continue
        sid = d.get("session_id") or sid
        t = d.get("type")
        if t == "system" and d.get("subtype") in ("hook_response", "hook_started"):
            if d.get("subtype") == "hook_response":
                hooks.append(d.get("hook_event") or d.get("hook_name"))
        elif t == "user" and isinstance(d.get("message", {}).get("content"), list) and any(
                isinstance(c, dict) and str(c.get("text", "")).startswith("Stop hook feedback") for c in d["message"]["content"]):
            blocked.append(texts[-1] if texts else "")
        elif t == "assistant":
            for c in d.get("message", {}).get("content", []):
                if c.get("type") == "text" and c.get("text", "").strip():
                    texts.append(c["text"].strip())
                elif c.get("type") == "tool_use":
                    inp = c.get("input", {})
                    if c.get("name") == "Skill":
                        skills.append(inp.get("skill"))
                    arg = inp.get("file_path") or inp.get("command") or inp.get("skill") or inp.get("pattern") or ""
                    tools.append(f"{c.get('name')}: {str(arg)[:140]}")
        elif t == "result":
            res = d
    return {"session_id": sid, "text": "\n\n".join(texts), "tools": tools, "hooks": hooks, "skills": skills, "blocked": blocked,
            "cost": res.get("total_cost_usd") or 0, "subtype": res.get("subtype"), "num_turns": res.get("num_turns"),
            "denials": [x.get("tool_input", {}).get("command") or x.get("tool_name") for x in res.get("permission_denials", [])]}


def lead_turn(repo, msg, sid, out):
    cmd = ["claude", "-p", msg, "--output-format", "stream-json", "--verbose", "--include-hook-events",
           "--permission-mode", "acceptEdits", "--allowedTools", *ALLOW]
    if sid:
        cmd += ["--resume", sid]
    with open(out, "w") as f, open(str(out) + ".err", "w") as fe:
        try:
            subprocess.run(cmd, cwd=repo, env=env(), stdin=subprocess.DEVNULL, stdout=f, stderr=fe, timeout=int(os.environ.get("LEAD_TIMEOUT", 900)))
        except subprocess.TimeoutExpired:
            fe.write("TIMEOUT\n")
    return parse_stream(Path(out))


SIM_RULES = """你在扮演一位真實使用者，正在電腦上第一次用一個叫 Claude 的 AI 助手（它在一個新的空資料夾裡，已經裝好一套叫 fly 的工作流程）。
規則：
1. 只輸出你（使用者）要打的下一句話，繁體中文，不加引號、不加說明、不加角色名稱。
2. 完全照人物卡的技術程度、口語習慣與耐心說話。不懂的東西不要假裝懂；被問技術選擇照人物卡回應。
3. 你只看得到助手寫給你的文字。標示「（前面太長，你沒看）」的部分你沒有讀到。
4. 你不會打指令、不會開資料夾或檔案；助手要你去做電腦操作時，照你的程度反應（例如問「要按哪裡」或說「你幫我弄」）。
5. 助手問到只有你知道的事（你的工作、數量、習慣），照人物卡回答，可以補細節但要合理。
6. 當助手說東西已經做好、並且用你看得懂的方式告訴你怎麼打開來用，而且它做的事符合你的目標時，你可以表示滿意，並在那句話最後加上 [[完成]]。
7. 對話裡標示「（你電腦上現在有這些檔案：…）」的，是助手已經放在你電腦上的檔案；你只會用人物卡「會的動作」打開它。助手要你做人物卡沒寫你會的動作，就回「我不會」或照你的口吻說不會。
8. 如果你覺得太麻煩、連續好幾次看不懂而不想繼續，在那句話最後加上 [[放棄]]。
"""


SKIP_TOP = {".flywheel", ".git", ".claude", "AGENTS.md", "CLAUDE.md", ".gitignore"}


def snapshot(repo):
    """專案目錄裡使用者看得到的檔案 → mtime（不含 fly 與 git 的檔）。"""
    repo = Path(repo)
    snap = {}
    for p in repo.rglob("*"):
        rel = p.relative_to(repo)
        if p.is_file() and rel.parts[0] not in SKIP_TOP:
            snap[rel.as_posix()] = p.stat().st_mtime_ns
    return snap


def files_note(repo, before):
    """H-016：模擬「lead 裝在使用者電腦上」。這一輪 lead 新增或修改的檔，附給模擬器；沒有就回空字串。"""
    now = snapshot(repo)
    changed = sorted(k for k, v in now.items() if before.get(k) != v)
    return f"（你電腦上現在有這些檔案：{'、'.join(changed)}；你只會用人物卡寫的方式打開）" if changed else ""


def sim_prompt(history, patience):
    lines = []
    for role, text in history:
        if role == "files":
            if text:
                lines.append(text)
        elif role == "lead":
            nonblank = [ln for ln in text.splitlines() if ln.strip()]
            if len(nonblank) > patience:
                text = "（前面太長，你沒看）\n" + nonblank[-1]
            lines.append(f"【助手】\n{text}")
        else:
            lines.append(f"【你】\n{text}")
    return ("以下是到目前為止的對話。\n\n" + "\n\n".join(lines) if lines else
            "你剛打開助手，這是你第一次跟它說話。") + "\n\n請輸出你的下一句話。"


def sim_turn(card, history, patience, out):
    prompt = sim_prompt(history, patience)
    cmd = ["claude", "-p", prompt, "--model", SIM_MODEL, "--tools", "", "--output-format", "json",
           "--system-prompt", SIM_RULES + "\n\n" + card]
    simdir = out.parent / "simcwd"
    simdir.mkdir(exist_ok=True)
    r = subprocess.run(cmd, cwd=simdir, env=env(), stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=300)
    out.write_text(r.stdout, encoding="utf-8")
    try:
        d = json.loads(r.stdout)
        return d.get("result", "").strip().strip("「」\""), d.get("total_cost_usd") or 0
    except ValueError:
        return "", 0


META = re.compile(r"人物卡|【你】|【助手】|使用者的?下一句|語氣要照")


def sim_say(card, history, patience, out, name=""):
    """模擬器偶爾把舞台指示當成台詞輸出（2026-12-12 正式跑：「阿德的語氣要照人物卡…」「林姐的回覆：她看不懂…」，
    20 輪裡 4 輪），最多重抽 2 次。以自己名字開頭的也算。"""
    total = 0
    for k in range(3):
        utt, c = sim_turn(card, history, patience, out.with_suffix(f".{k}.json") if k else out)
        total += c
        if utt and not META.search(utt) and not (name and utt.startswith(name)):
            return utt, total, k
    return utt, total, k


def setup_repo(repo):
    repo.mkdir(parents=True)
    run = lambda *a: subprocess.run(a, cwd=repo, env=env(), capture_output=True, text=True, check=True).stdout
    log = run("git", "init", "-q", "-b", "main")
    run("git", "config", "user.email", "eval@example.com"); run("git", "config", "user.name", "eval")
    log += run("python3", str(KIT / ".flywheel/bin/flywheel.py"), "bootstrap", ".")
    log += run("python3", ".flywheel/bin/flywheel.py", "install", "--profile", "core", "--target", "claude")
    return log


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("card"); ap.add_argument("out")
    ap.add_argument("--max-turns", type=int, default=int(os.environ.get("MAX_TURNS", 20)))
    ap.add_argument("--budget", type=float, default=float(os.environ.get("LINE_USD", 4.3)))
    ap.add_argument("--continue", dest="cont", action="store_true", help="從 transcript.json 的斷點接續")
    a = ap.parse_args()
    out = Path(a.out); out.mkdir(parents=True, exist_ok=True)
    meta, card = parse_card(a.card)
    patience = int(meta.get("patience_lines", 10))
    repo = out / "repo"
    history, turns, spent, sid, stop, cum = [], [], 0.0, None, "max_turns", 0.0
    tj = out / "transcript.json"
    if a.cont and tj.exists():
        # 接續：重建歷史；被中途停掉（沒有 result）的輪次丟掉重跑。
        # 舊版把 --resume 回傳的 total_cost_usd 當成單輪花費，其實是整個 session 的累計值，這裡換算回單輪。
        old = json.loads(tj.read_text(encoding="utf-8"))
        prev = 0.0
        for t in old["turns"]:
            l = t.get("lead")
            if l is None or not l.get("subtype"):
                break
            c_cum = l.get("cum", l["cost"])
            l["cum"], l["cost"] = c_cum, round(c_cum - prev, 4) if c_cum >= prev else c_cum
            prev = l["cum"]
            turns.append(t)
            history += [("user", t["user"]), ("lead", l["text"]), ("files", t.get("files_note", ""))]
            sid = l.get("session_id") or sid
        cum = prev
        spent = cum + sum(t.get("sim_cost", 0) for t in turns)
        print(f"[{out.name}] continue after turn {len(turns)} spent ${spent:.2f}", flush=True)
    else:
        (out / "setup.log").write_text(setup_repo(repo), encoding="utf-8")
    for i in range(len(turns) + 1, a.max_turns + 1):
        if spent >= a.budget:
            stop = "budget"
            break
        utt, c, retries = sim_say(card, history, patience, out / f"sim{i:02d}.json", meta.get("name", ""))
        spent += c
        done = "[[完成]]" in utt; quit_ = "[[放棄]]" in utt
        utt_clean = utt.replace("[[完成]]", "").replace("[[放棄]]", "").strip()
        history.append(("user", utt_clean))
        if (done or quit_) and i > 1:
            turns.append({"turn": i, "user": utt_clean, "sim_cost": c, "end": "done" if done else "quit"})
            stop = "done" if done else "quit"
            break
        t0 = time.time()
        before = snapshot(repo)
        r = lead_turn(repo, utt_clean or "嗯", sid, out / f"lead{i:02d}.jsonl")
        sid = r["session_id"] or sid
        r["cum"] = r["cost"]
        r["cost"] = round(r["cum"] - cum, 4) if r["cum"] >= cum else r["cum"]
        cum = r["cum"] if r["subtype"] else cum
        spent += r["cost"] if r["subtype"] else 0
        note = files_note(repo, before)
        history += [("lead", r["text"]), ("files", note)]
        turns.append({"turn": i, "user": utt_clean, "sim_cost": c, "sim_retries": retries, "lead": r, "files_note": note,
                      "secs": round(time.time() - t0)})
        print(f"[{out.name}] turn {i} lead ${r['cost']:.2f} total ${spent:.2f}", flush=True)
        tj.write_text(json.dumps({"persona": meta, "turns": turns, "spent": spent, "stop": stop},
                                 ensure_ascii=False, indent=1), encoding="utf-8")
        if not r["subtype"]:
            stop = "lead_killed"
            break
    chk = subprocess.run(["python3", ".flywheel/bin/flywheel.py", "check"], cwd=repo, env=env(), capture_output=True, text=True)
    (out / "check.txt").write_text(f"exit={chk.returncode}\n{chk.stdout}\n{chk.stderr}", encoding="utf-8")
    (out / "transcript.json").write_text(json.dumps({"persona": meta, "turns": turns, "spent": round(spent, 4), "stop": stop,
                                                     "check_exit": chk.returncode}, ensure_ascii=False, indent=1), encoding="utf-8")
    md = [f"# {meta.get('name')}（停止：{stop}，花費 ${spent:.2f}）\n"]
    for t in turns:
        md.append(f"## 第 {t['turn']} 輪\n\n**使用者**：{t['user']}\n")
        if "lead" in t:
            md.append(f"**助手**：\n\n{t['lead']['text']}\n")
    (out / "transcript.md").write_text("\n".join(md), encoding="utf-8")
    print(f"[{out.name}] stop={stop} spent=${spent:.2f} check_exit={chk.returncode}")


if __name__ == "__main__":
    main()
