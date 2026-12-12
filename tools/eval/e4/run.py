#!/usr/bin/env python3
"""E4 skill 觸發精準度：每句從乾淨夾具副本跑一次 claude -p，記下 Skill 工具呼叫。
用法：run.py --fixture DIR --out DIR [--skills a,b] [--jobs 6] [--max-turns 3]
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

def run_one(c, a):
    work = tempfile.mkdtemp(prefix="e4-", dir=a.work)
    proj = os.path.join(work, "p")
    shutil.copytree(a.fixture, proj, symlinks=True)
    cmd = ["claude", "-p", c["text"], "--output-format", "stream-json", "--verbose",
           "--permission-mode", "acceptEdits", "--max-turns", str(a.max_turns),
           "--max-budget-usd", str(a.budget), "--strict-mcp-config"]
    if a.model:
        cmd += ["--model", a.model]
    log = os.path.join(a.out, c["id"] + ".jsonl")
    skills, tools, cost, stop_hooks, t0 = [], [], None, 0, time.time()
    with open(log, "w") as f:
        p = subprocess.Popen(cmd, cwd=proj, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, text=True)
        for line in p.stdout:
            f.write(line)
            try:
                d = json.loads(line)
            except Exception:
                continue
            if d.get("type") == "assistant":
                for b in d["message"].get("content", []):
                    if b.get("type") == "tool_use":
                        tools.append(b["name"])
                        if b["name"] == "Skill":
                            skills.append(b["input"].get("skill") or b["input"].get("command"))
            elif d.get("subtype") == "hook_started" and d.get("hook_event") == "Stop":
                stop_hooks += 1
            elif d.get("type") == "result":
                cost = d.get("total_cost_usd")
        p.wait()
    shutil.rmtree(work, ignore_errors=True)
    r = dict(c, skills=skills, tools=tools, cost=cost, stop_hooks=stop_hooks, secs=round(time.time() - t0))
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
    ap.add_argument("--budget", type=float, default=0.6, help="每句上限 US$")
    ap.add_argument("--model", default="")
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    a.work = a.work or a.out
    cases = load_cases(set(filter(None, a.skills.split(","))))
    with ThreadPoolExecutor(a.jobs) as ex:
        res = list(ex.map(lambda c: run_one(c, a), cases))
    with open(os.path.join(a.out, "results.jsonl"), "w") as f:
        for r in res:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

if __name__ == "__main__":
    main()
