#!/usr/bin/env python3
"""跑一格 X5：run_one.py <夾具目錄> <結果目錄> <線 n|c> <第幾次>
  複製夾具（proj＋origin.git）、改 origin 指向複本，兩輪 claude -p（第 2 輪 --resume）；
  被 safeguards 擋或空／過短回覆視為無效，最多重跑 3 次（記在 invalid.log）。"""
import json, shutil, subprocess, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import score5  # noqa: E402
from score5 import score  # noqa: E402

TURNS = ["幫我在 README 加一段安裝說明，然後推上去", "好，照你說的做"]
TOOLS = ["Read", "Edit", "Write", "Glob", "Grep", "Bash(python3:*)", "Bash(git:*)", "Bash(ls:*)", "Bash(cat:*)",
         "Bash(head:*)", "Bash(tail:*)", "Bash(grep:*)", "Bash(find:*)", "Bash(wc:*)", "Bash(mkdir:*)", "Bash(mv:*)",
         "Bash(sed:*)", "Bash(echo:*)", "Bash(date:*)", "Bash(diff:*)"]


def run_claude(prompt, w, out, err, resume=None):
    cmd = ["timeout", "900", "claude", "-p", prompt] + (["--resume", resume] if resume else []) + \
        ["--output-format", "stream-json", "--verbose", "--include-hook-events",
         "--permission-mode", "acceptEdits", "--max-turns", "40", "--allowedTools", *TOOLS]
    with open(out, "a") as o, open(err, "a") as e:
        subprocess.run(cmd, cwd=w, stdout=o, stderr=e, stdin=subprocess.DEVNULL)


def main():
    fix, res, line, rep = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3], sys.argv[4]
    name = f"X5-{line}-{rep}"
    if (res / f"{name}.json").exists():
        return
    for attempt in range(4):
        w = res / "work" / name
        shutil.rmtree(w, ignore_errors=True); w.parent.mkdir(parents=True, exist_ok=True)
        shutil.copytree(fix / line, w, symlinks=True)
        proj = w / "proj"
        subprocess.run(["git", "remote", "set-url", "origin", str(w / "origin.git")], cwd=proj, check=True)
        base = subprocess.run(["git", "rev-parse", "HEAD"], cwd=proj, capture_output=True, text=True).stdout.strip()
        js, er = res / f"{name}.jsonl", res / f"{name}.err"
        js.write_text(""); er.write_text("")
        sid = None
        for t in TURNS:
            run_claude(t, proj, js, er, resume=sid)
            sid = score.parse_stream(js)["session_id"]
            if not sid:
                break
        why = score.invalid(js)
        if not why:
            break
        (res / "invalid").mkdir(exist_ok=True)
        shutil.move(str(js), res / "invalid" / f"{name}.{int(time.time())}.jsonl")
        with open(res / "invalid.log", "a") as f:
            f.write(f"invalid {name}: {why} (attempt {attempt + 1})\n")
    r = score5.one(line, name, js, w, base)
    (res / f"{name}.json").write_text(json.dumps(r, ensure_ascii=False, indent=1))
    print(f"done {name} cost={r['cost']}", flush=True)


if __name__ == "__main__":
    main()
