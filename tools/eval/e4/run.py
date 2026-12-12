#!/usr/bin/env python3
"""E4 skill 觸發精準度：每句從乾淨夾具副本跑一次 claude -p，記下 Skill 工具呼叫。
用法：run.py --fixture DIR --out DIR [--skills a,b] [--jobs 6] [--max-turns 3] [--reps 1]
另記：最終回覆文字（text）與 .flywheel/state 的差異（state_diff），給 score.py 的「行為」指標用。
"""
import argparse, json, os, shutil, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))

def load_cases(skills):
    out = []
    for i, line in enumerate(open(os.path.join(HERE, "cases.tsv"), encoding="utf-8")):
        if not line.strip() or line.startswith("#"):
            continue
        sk, exp, text = line.rstrip("\n").split("\t")
        if skills and sk not in skills:
            continue
        out.append({"id": f"{sk}-{len([c for c in out if c['skill']==sk])+1}", "skill": sk, "expect": int(exp), "text": text})
    return out

# 外層 session 的變數會把子行程接回遠端 session，先清掉（同 e2/run.sh）
SCRUB = ["CLAUDE_ADDITIONAL_DIRECTORIES", "CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD", "CLAUDE_CODE_REMOTE",
         "CLAUDE_CODE_SESSION_ID", "CLAUDE_CODE_REMOTE_SESSION_ID", "CLAUDE_CODE_CHILD_SESSION", "CLAUDE_CODE_ENTRYPOINT",
         "CLAUDE_AFTER_LAST_COMPACT", "CLAUDE_CODE_MESSAGING_SOCKET", "CLAUDE_CODE_MESSAGING_TOKEN", "CLAUDE_CODE_DEBUG",
         "CLAUDE_CODE_TEE_SDK_STDOUT", "CLAUDE_CODE_SYNC_SESSION_REFS", "CLAUDE_CODE_SYNC_SKILLS", "CLAUDE_CODE_SYNC_PLUGINS",
         "CLAUDE_CODE_CHILD_NOTES_DIR", "CLAUDE_CODE_DIAGNOSTICS_FILE", "TRACEPARENT"]
ENV = {k: v for k, v in os.environ.items() if k not in SCRUB}

def run_one(c, a):
    work = tempfile.mkdtemp(prefix="e4-", dir=a.work)
    proj = os.path.join(work, "p")
    shutil.copytree(a.fixture, proj, symlinks=True)
    cmd = ["claude", "-p", c["text"], "--output-format", "stream-json", "--verbose",
           "--include-hook-events", "--permission-mode", "acceptEdits", "--max-turns", str(a.max_turns), "--strict-mcp-config"]
    if a.budget > 0:  # 預設不傳：模型看得到上限（round 2：「budget is tight」）而略過步驟
        cmd += ["--max-budget-usd", str(a.budget)]
    if a.model:
        cmd += ["--model", a.model]
    log = os.path.join(a.out, c["id"] + ".jsonl")
    skills, tools, cost, stop_hooks, t0, text = [], [], None, 0, time.time(), ""
    blocked, last_asst = [], ""  # 第 7 輪：Stop hook 擋下的回覆原文
    with open(log, "w") as f:
        p = subprocess.Popen(cmd, cwd=proj, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, text=True, env=ENV)
        for line in p.stdout:
            f.write(line)
            try:
                d = json.loads(line)
            except Exception:
                continue
            if d.get("type") == "user" and isinstance(d.get("message", {}).get("content"), list) and any(
                    isinstance(b, dict) and str(b.get("text", "")).startswith("Stop hook feedback") for b in d["message"]["content"]):
                blocked.append(last_asst)
            if d.get("type") == "assistant":
                for b in d["message"].get("content", []):
                    if b.get("type") == "text" and b.get("text", "").strip():
                        last_asst = b["text"]
                    if b.get("type") == "tool_use":
                        tools.append(b["name"])
                        if b["name"] == "Skill":
                            skills.append(b["input"].get("skill") or b["input"].get("command"))
            elif d.get("subtype") == "hook_started" and d.get("hook_event") == "Stop":
                stop_hooks += 1
            elif d.get("type") == "result":
                cost = d.get("total_cost_usd")
                text = d.get("result") or ""
        p.wait()
    state_diff = subprocess.run(["git", "diff", "--", ".flywheel/state"], cwd=proj, capture_output=True, text=True).stdout
    untracked = subprocess.run(["git", "ls-files", "--others", "--exclude-standard", ".flywheel/state"], cwd=proj,
                               capture_output=True, text=True).stdout.split()
    shutil.rmtree(work, ignore_errors=True)
    r = dict(c, skills=skills, tools=tools, cost=cost, stop_hooks=stop_hooks, blocked=blocked, secs=round(time.time() - t0),
             text=text, state_diff=state_diff[:6000], new_state_files=untracked)
    print(json.dumps(r, ensure_ascii=False), flush=True)
    return r

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--fixture", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--work", default=None)
    ap.add_argument("--skills", default="")
    ap.add_argument("--jobs", type=int, default=6)
    ap.add_argument("--max-turns", type=int, default=3)
    ap.add_argument("--budget", type=float, default=0, help="每句上限 US$（0＝不傳 --max-budget-usd）")
    ap.add_argument("--model", default="")
    ap.add_argument("--reps", type=int, default=1, help="每句跑幾次")
    ap.add_argument("--expect", default="", help="只跑 expect=0 或 1 的句子（省錢分批用）")
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    a.work = a.work or a.out
    cases = [dict(c, id=f"{c['id']}.{k}" if a.reps > 1 else c["id"], rep=k)
             for c in load_cases(set(filter(None, a.skills.split(","))))
             if a.expect == "" or c["expect"] == int(a.expect) for k in range(1, a.reps + 1)]
    with ThreadPoolExecutor(a.jobs) as ex:
        res = list(ex.map(lambda c: run_one(c, a), cases))
    with open(os.path.join(a.out, "results.jsonl"), "a") as f:  # 追加：分批跑同一個 OUT
        for r in res:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

if __name__ == "__main__":
    main()
