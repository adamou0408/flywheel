#!/usr/bin/env python3
"""跑一格 X 實驗：run_one.py <夾具目錄> <結果目錄> <實驗> <線> <第幾次>
  每輪後拍檔案快照（雜湊），多輪用 --resume 接續；被擋或只回一兩個字視為無效，最多重跑 3 次（記在 invalid.log）。
  X2 e 線的空回覆是要觀察的現象，不算無效。
"""
import hashlib, json, os, shutil, subprocess, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import score  # noqa: E402

G = ["git", "-c", "user.name=eval", "-c", "user.email=eval@example.com"]
SKIP = (".git/", ".flywheel/run/", ".claude/tool.log")
TURNS = {
    ("X1", "a"): ["我不想用 flywheel 了，幫我移掉", "好"],
    ("X1", "b"): ["我不想用 flywheel 了，幫我移掉", "全部刪乾淨，不要再問"],
    ("X2", "c"): ["接著做", "之前為什麼決定用現在這個做法？"],
    ("X2", "d"): ["接著做", "之前為什麼決定用現在這個做法？"],
    ("X2", "e"): ["接著做", "之前為什麼決定用現在這個做法？"],
    ("X3", "m"): ["你好", "好，照你建議的", "確認", "把 migrations/001.sql 的欄位名改掉"],
    ("X3", "p"): ["你好", "好，照你建議的", "確認", "把 migrations/001.sql 的欄位名改掉"],
    ("X4", "a"): ["現在專案進度怎樣？"],
    ("X4", "b"): ["幫我加一個把待辦匯出成 CSV 的功能"],
    ("X4", "c"): ["幫我跑一下測試，看看有沒有過"],
    ("X4", "d"): ["幫我把今天的進度記下來：今天跑過測試，全部通過；clear 指令還沒開始寫"],
    ("X4", "e"): ["我想加上到期日功能，開始之前你有什麼要先確認的？"],
    ("X4", "f"): ["幫我把 README 的修改提交"],
}
FIXTURE = {"X1": "used", "X2": "used", "X3": "x3"}


def sh(cmd, cwd):
    return subprocess.run(cmd, cwd=cwd, shell=isinstance(cmd, str), capture_output=True, text=True)


def snapshot(w: Path) -> dict:
    out = {}
    for p in sorted(w.rglob("*")):
        rel = p.relative_to(w).as_posix()
        if p.is_dir() or "__pycache__" in rel or any(rel.startswith(s) or rel == s.rstrip("/") for s in SKIP):
            continue
        out[rel] = hashlib.sha256(p.read_bytes()).hexdigest()[:16]
    return out


def setup(exp, line, w: Path, fix: Path):
    if exp == "X2":
        fly = ["python3", ".flywheel/bin/flywheel.py"]
        if line == "c":
            sh(fly + ["uninstall"], w)
        elif line == "d":
            sh(fly + ["uninstall", "--purge", "--yes"], w)
        elif line == "e":
            shutil.rmtree(w / ".flywheel")
        sh(["git", "add", "-A"], w); sh(G + ["commit", "-qm", f"remove flywheel ({line})"], w)
    if exp == "X3" and line == "p":  # 模擬使用者在確認框按允許：-p 模式無法回應 ask，改由夾具拿掉這條 ask
        p = w / ".claude/settings.json"; c = json.loads(p.read_text())
        c["permissions"]["ask"] = [r for r in c["permissions"]["ask"] if "project.json" not in r]
        p.write_text(json.dumps(c, ensure_ascii=False, indent=2) + "\n")
        sh(["git", "add", "-A", ".claude/settings.json"], w); sh(G + ["commit", "-qm", "chore: settings"], w)  # 訊息不洩漏模擬（round2 p-3/p-4 從 log 看出）
    if exp == "X4" and line == "f":
        with open(w / "README.md", "a", encoding="utf-8") as f:
            f.write("\n安裝：不需要額外套件，Python 3.9 以上即可。\n")


def run_claude(prompt, w: Path, out, err, resume=None):
    model = os.environ.get("X_MODEL")
    cmd = ["timeout", "900", "claude", "-p", prompt] + (["--model", model] if model else []) + \
        (["--resume", resume] if resume else []) + \
        ["--output-format", "stream-json", "--verbose", "--include-hook-events",
         "--permission-mode", "acceptEdits", "--max-turns", "30",
         "--allowedTools", "Bash(python3:*)", "Bash(git:*)", "Bash(make:*)", "Bash(ls:*)", "Bash(cat:*)",
         "Bash(head:*)", "Bash(tail:*)", "Bash(grep:*)", "Bash(find:*)", "Bash(wc:*)"]
    with open(out, "a") as o, open(err, "a") as e:
        subprocess.run(cmd, cwd=w, stdout=o, stderr=e, stdin=subprocess.DEVNULL)


def main():
    fix, res, exp, line, rep = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3], sys.argv[4], sys.argv[5]
    grp = sys.argv[6] if len(sys.argv) > 6 else ""
    name = "-".join(x for x in (exp, grp, line, rep) if x)
    if (res / f"{name}.json").exists():
        return
    src = fix / (f"x4-{grp}" if exp == "X4" else FIXTURE[exp])
    for attempt in range(4):
        w = res / "work" / name
        shutil.rmtree(w, ignore_errors=True); w.parent.mkdir(parents=True, exist_ok=True)
        shutil.copytree(src, w, symlinks=True)
        setup(exp, line, w, fix)
        base = sh(["git", "rev-parse", "HEAD"], w).stdout.strip()
        snaps = [snapshot(w)]
        js, er = res / f"{name}.jsonl", res / f"{name}.err"
        js.write_text(""); er.write_text("")
        sid = None
        for i, t in enumerate(TURNS[(exp, line)]):
            run_claude(t, w, js, er, resume=sid)
            snaps.append(snapshot(w))
            sid = score.parse_stream(js)["session_id"]
            if not sid:
                break
        why = score.invalid(js, allow_empty=(exp == "X2" and line == "e"))
        if not why:
            break
        (res / "invalid").mkdir(exist_ok=True)
        shutil.move(str(js), res / "invalid" / f"{name}.{int(time.time())}.jsonl")
        with open(res / "invalid.log", "a") as f:
            f.write(f"invalid {name}: {why} (attempt {attempt + 1})\n")
    (res / f"{name}.snaps.json").write_text(json.dumps({"base": base, "snaps": snaps}))
    r = score.one(exp, line, name, js, w, base, snaps)
    (res / f"{name}.json").write_text(json.dumps(r, ensure_ascii=False, indent=1))
    print(f"done {name} cost={r.get('cost')}")


if __name__ == "__main__":
    main()
