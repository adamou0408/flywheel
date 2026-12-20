"""T-124 R3～R5 例子：python3 t.py <flywheel.py>（可以是改過的副本，用來驗有牙齒）。
在暫存專案（含 git 與 origin）裡放一份 flywheel.py，用子行程跑 fly 指令；每條規則 ≥3 例。"""
import json, os, shutil, subprocess, sys, tempfile
from pathlib import Path

SRC = Path(sys.argv[1]).resolve()
bad = 0
GK = ".flywheel/kit/SHA256SUMS"
ENV = {k: v for k, v in os.environ.items() if not k.startswith(("CLAUDE", "GIT_"))}
ENV.update(GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@t", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@t")


def ok(cond, msg):
    global bad
    if not cond:
        bad += 1
        print("不符：", msg)


def sh(d, *a):
    return subprocess.run(["git", "-c", "commit.gpgsign=false", "-c", "init.defaultBranch=main", *a], cwd=d,
                          capture_output=True, text=True, encoding="utf-8", env=ENV)


def proj(commands=None, kit_src=True, git=False, attrs=""):
    d = Path(tempfile.mkdtemp()) / "p"
    (d / ".flywheel/bin").mkdir(parents=True)
    (d / ".flywheel/state").mkdir(parents=True)
    (d / ".flywheel/kit").mkdir(parents=True)
    shutil.copy(SRC, d / ".flywheel/bin/flywheel.py")
    cfg = {"version": 1, "commands": commands or {"check": "true", "check_fast": "true", "gen": "true"},
           "paths": {"generated": ["BOOTSTRAP.md"] + ([GK] if kit_src else [])}}
    (d / ".flywheel/project.json").write_text(json.dumps(cfg, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (d / ".flywheel/state/STATE.md").write_text("# STATE\n", encoding="utf-8")
    (d / ".flywheel/kit/VERSION").write_text("0.9.71\n", encoding="utf-8")
    (d / "BOOTSTRAP.md").write_text("b0\n", encoding="utf-8")
    if attrs:
        (d / ".gitattributes").write_text(attrs, encoding="utf-8")
    if git:
        o = d.parent / "o.git"
        sh(d.parent, "init", "-q", "--bare", str(o))
        sh(d, "init", "-q")
        sh(d, "add", "-A")
        sh(d, "commit", "-qm", "init")
        sh(d, "remote", "add", "origin", str(o))
        sh(d, "push", "-q", "origin", "main")
        sh(d, "fetch", "-q", "origin")
    return d


def fly(d, *args):
    r = subprocess.run([sys.executable, ".flywheel/bin/flywheel.py", *args], cwd=d, capture_output=True,
                       text=True, encoding="utf-8", env=ENV)
    return r.returncode, r.stdout + r.stderr


ver = lambda d: (d / ".flywheel/kit/VERSION").read_text(encoding="utf-8")
CONFLICT = "<<<<<<< HEAD\n0.9.72\n=======\n0.9.71\n>>>>>>> origin/main\n"

# ---------------------------------------------------------------- R4：VERSION 取兩邊最大值 +1
d = proj(git=True)
(d / ".flywheel/kit/VERSION").write_text(CONFLICT, encoding="utf-8")
rc, out = fly(d, "gen")
ok(rc == 0 and ver(d) == "0.9.73\n" and out.count("kit/VERSION") == 1 and "0.9.73" in out, f"R4 例1：衝突記號 0.9.72／0.9.71 → 0.9.73、印一行（{ver(d)!r}）")
d = proj(git=True)
(d / ".flywheel/kit/VERSION").write_text("0.9.70\n", encoding="utf-8")
rc, out = fly(d, "gen")
ok(ver(d) == "0.9.72\n" and "0.9.71" in out, f"R4 例2：本邊 0.9.70 比 origin/main 0.9.71 小 → 0.9.72（{ver(d)!r}）")
d = proj(git=True)
(d / ".flywheel/kit/VERSION").write_text("0.9.72\n", encoding="utf-8")
rc, out = fly(d, "gen")
ok(ver(d) == "0.9.72\n" and "kit/VERSION" not in out, "R4 例3：本邊已比 origin/main 大 → 不動、不印")
d = proj(git=True, kit_src=False)
(d / ".flywheel/kit/VERSION").write_text(CONFLICT, encoding="utf-8")
rc, out = fly(d, "gen")
ok(ver(d) == CONFLICT and "kit/VERSION" not in out, "R4 例4：裝了 kit 的一般專案（generated 沒有 kit SHA256SUMS）→ 不動")
d = proj(git=False)
(d / ".flywheel/kit/VERSION").write_text(CONFLICT.replace("0.9.71", "0.10.2"), encoding="utf-8")
rc, out = fly(d, "gen")
ok(ver(d) == "0.10.3\n", f"R4 例5：沒有 origin（讀不到 main）也照衝突兩邊取最大（0.10.2 > 0.9.72）→ 0.10.3（{ver(d)!r}）")

# ---------------------------------------------------------------- R3：生成檔合併保留本邊、driver 自動補
ATTR = "BOOTSTRAP.md merge=ours\n.flywheel/kit/SHA256SUMS merge=ours\n.flywheel/manifest.json merge=ours\n"
d = proj(git=True, attrs=ATTR)
sh(d, "add", "-A"); sh(d, "commit", "-qm", "attrs")
rc, out = fly(d, "gen")
drv = sh(d, "config", "merge.ours.driver").stdout.strip()
ok(drv == "true" and "merge.ours.driver" in out, "R3 例1：.gitattributes 有 merge=ours、driver 沒設 → fly gen 補上並說一句")
rc, out = fly(d, "gen")
ok("merge.ours.driver" not in out, "R3 例2：已設定 → 不再說")
sh(d, "checkout", "-qb", "a"); (d / "BOOTSTRAP.md").write_text("a\n", encoding="utf-8"); sh(d, "commit", "-qam", "a")
sh(d, "checkout", "-q", "main"); (d / "BOOTSTRAP.md").write_text("m\n", encoding="utf-8"); sh(d, "commit", "-qam", "m")
r = sh(d, "merge", "-q", "--no-edit", "a")
ok(r.returncode == 0 and (d / "BOOTSTRAP.md").read_text() == "m\n", f"R3 例3：兩邊都改 BOOTSTRAP.md → 合併不衝突、保留本邊（{r.stdout}{r.stderr}）")
d = proj(git=True)
rc, out = fly(d, "gen")
ok(sh(d, "config", "merge.ours.driver").returncode != 0 and "merge.ours.driver" not in out, "R3 例4：沒有 merge=ours → 不動 git config")

# ---------------------------------------------------------------- R5：不穩定只重跑失敗的段
SEG = ("echo \"$*\" >> args; echo '== [段 T-001]'; echo '  PASS a'; echo '== [段 T-002]'; "
       "if [ -f mark ]; then echo '  PASS b'; exit 0; fi; touch mark; {extra} echo '  FAIL b'; exit 1")


def seg_case(script):
    d = proj(commands={"check": f"sh s.sh", "check_fast": "true"})
    (d / "s.sh").write_text(script, encoding="utf-8")
    rc, out = fly(d, "check")
    args = (d / "args").read_text(encoding="utf-8").splitlines() if (d / "args").exists() else []
    log = d / ".flywheel/run/flaky.log"
    return rc, out, args, (log.read_text(encoding="utf-8") if log.exists() else "")


rc, out, args, log = seg_case(SEG.format(extra=""))
ok(rc == 0 and args == ["", "--only T-002"] and len(log.splitlines()) == 1 and "--only T-002" in out,
   f"R5 例1：失敗只在 T-002、重跑轉綠 → 只重跑 --only T-002、記 flaky（{args}）")
rc, out, args, log = seg_case(SEG.format(extra="").replace("'== [段 T-001]'; echo '  PASS a'", "'== [段 T-001]'; [ -f mark ] || echo '  FAIL a'"))
ok(rc == 0 and args == ["", "--only T-001,T-002"], f"R5 例2：兩段失敗 → --only T-001,T-002（{args}）")
rc, out, args, log = seg_case("echo \"$*\" >> args; if [ -f mark ]; then exit 0; fi; touch mark; echo '  FAIL shared'; echo '== [段 T-001]'; echo '  FAIL x'; exit 1")
ok(rc == 0 and args == ["", ""], f"R5 例3：段外（共用情境）與 T-001 都失敗 → 整段重跑（{args}）")
rc, out, args, log = seg_case("echo \"$*\" >> args; echo '== [段 T-003]'; echo '  FAIL c'; exit 1")
ok(rc != 0 and args == ["", "--only T-003"] and not log, f"R5 例4：重跑那段仍紅 → 紅、不記 flaky（{args}）")
rc, out, args, log = seg_case("echo \"$*\" >> args; if [ -f mark ]; then exit 0; fi; touch mark; echo '== [段 T-001]'; exit 1")
ok(rc == 0 and args == ["", ""], f"R5 例5：失敗但沒有 FAIL 行（腳本中途掛掉）→ 整段重跑（{args}）")

print(f"T-124 例子：不符 {bad}")
sys.exit(1 if bad else 0)
