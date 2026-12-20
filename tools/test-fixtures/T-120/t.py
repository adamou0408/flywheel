"""T-120 R1～R4 例子：python3 t.py <flywheel.py>（可以是改過的副本，用來驗有牙齒）。
在暫存專案裡放一份 flywheel.py，用子行程跑 fly 指令；每條規則 ≥3 例。"""
import json, os, shutil, subprocess, sys, tempfile
from pathlib import Path

SRC = Path(sys.argv[1]).resolve()
bad = 0


def ok(cond, msg):
    global bad
    if not cond:
        bad += 1
        print("不符：", msg)


def proj(state_rows="", next_items="", oq_rows="", commands=None):
    d = Path(tempfile.mkdtemp()) / "p"
    (d / ".flywheel/bin").mkdir(parents=True)
    (d / ".flywheel/state").mkdir(parents=True)
    shutil.copy(SRC, d / ".flywheel/bin/flywheel.py")
    cfg = {"version": 1, "assist": "一般", "commands": commands or {"check": "true", "check_fast": "true"},
           "autonomy": {"branch": True, "watchdog": True}}
    (d / ".flywheel/project.json").write_text(json.dumps(cfg, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (d / ".flywheel/state/STATE.md").write_text(
        "# STATE\n\n## 並行 session\n\n| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |\n"
        "| --- | --- | --- | --- | --- | --- | --- | --- |\n" + state_rows +
        "\n## 下一步（依序）\n\n" + next_items + "\n## 注意\n\n- 無\n", encoding="utf-8")
    (d / ".flywheel/state/OQ.md").write_text(
        "# OQ\n\n| ID | 日期 | 問題 | 類型 | 預設假設 | 期限 | 狀態 | 答案 |\n| --- | --- | --- | --- | --- | --- | --- | --- |\n"
        + oq_rows, encoding="utf-8")
    return d


ENV = {k: v for k, v in os.environ.items() if k not in ("CLAUDE_CODE_SESSION_ID", "CLAUDE_CODE_REMOTE_SESSION_ID", "CLAUDECODE", "CLAUDE_CODE_REMOTE")}


def fly(d, *args, stdin=None, env=None):
    r = subprocess.run([sys.executable, ".flywheel/bin/flywheel.py", *args], cwd=d, input=stdin, capture_output=True,
                       text=True, encoding="utf-8", env={**ENV, **(env or {})})
    return r.returncode, r.stdout + r.stderr


def hook_first(d, sid):
    _, out = fly(d, "hook", "session-start", stdin=json.dumps({"session_id": sid, "source": "startup"}) if sid else "{}")
    head = out.split("=== fly 現況")[0]
    return head


# ---------------------------------------------------------------- R1（#3）
REBIND = "巡檢排程還綁在舊 lead"
lead = lambda n, sid, st: f"| {n} | {sid} | A | lead | — | main | 12-20 | {st} |\n"
d = proj(lead("舊 main", "session_AAA111", "封存") + lead("新 main", "session_BBB222", "進行中"))
h = hook_first(d, "BBB222")
ok(REBIND in h and "session_AAA111" in h, "R1 例1：舊 lead A 已封存、本段 B 是 lead → 開場第一段印改綁（含舊 ID）")
ok(REBIND not in hook_first(d, ""), "R1 例3：取不到本段 ID → 不印")
d = proj(lead("main", "session_AAA111", "進行中"))
ok(REBIND not in hook_first(d, "AAA111"), "R1 例2：lead 列就是本段（相同）→ 不印")
d = proj(lead("舊 main", "session_AAA111", "封存（已改綁）") + lead("新 main", "session_BBB222", "進行中"))
ok(REBIND not in hook_first(d, "BBB222"), "R1 例4：舊 lead 列已標「已改綁」→ 不印")
d = proj(lead("舊 main", "session_AAA111", "封存") + lead("新 main", "session_BBB222", "進行中")
         + "| x | session_CCC333 | A | 執行者 | T-1 | b | 12-20 | 進行中 |\n")
ok(REBIND not in hook_first(d, "CCC333"), "R1 例5：本段是執行者（不是 lead 列）→ 不印")
_, wp = fly(d, "watchdog-prompt")
ok("自己不是 STATE 的 lead 列" in wp and "只交接、不派工、不合併" in wp, "R1：watchdog-prompt 含「不是 lead 列就只交接、不派工、不合併」")
ok("permission_mode 用 auto" in wp, "R2：watchdog-prompt 開子 session 寫明 permission_mode 用 auto")

# ---------------------------------------------------------------- R2（#5）
d = proj()
cfg = lambda: json.loads((d / ".flywheel/project.json").read_text(encoding="utf-8"))
rc, out = fly(d, "set", "assist", "新手")
ok(rc == 0 and cfg()["assist"] == "新手" and "一般" in out and "→" in out and "新手" in out, "R2 例1：set assist 新手 成功並印舊值→新值")
rc, out = fly(d, "set", "autonomy.watchdog", "false")
ok(rc == 0 and cfg()["autonomy"]["watchdog"] is False, "R2 例2：set autonomy.watchdog false → 布林 false")
rc, out = fly(d, "set", "autonomy.merge", '"true"')
ok(rc == 0 and cfg()["autonomy"]["merge"] is True or (rc == 0 and cfg()["autonomy"]["merge"] == "true"), "R2：值 \"true\" 可寫入")
rc, out = fly(d, "set", "autonomy.retro", "true")
ok(rc == 0 and cfg()["autonomy"]["retro"] is True, "R2 例4：值 true 解析成布林")
rc, out = fly(d, "set", "commands.lint", "ruff check .")
ok(rc == 0 and cfg()["commands"]["lint"] == "ruff check ." and "未設定" in out, "R2 例5：set commands.lint 字串、原本未設定")
before = (d / ".flywheel/project.json").read_text(encoding="utf-8")
for k in ("name", "budget.state_max_lines", "autonomy", "commands.a.b", "hooks.english_guard"):
    rc, out = fly(d, "set", k, "x")
    ok(rc != 0 and "assist" in out and "autonomy." in out and "commands." in out, f"R2 例3：set {k} 拒絕並列出可設的鍵")
ok((d / ".flywheel/project.json").read_text(encoding="utf-8") == before, "R2：拒絕時 project.json 不變")

# ---------------------------------------------------------------- R3（#6）
HANDS = "要你動手"
d = proj(next_items="0. 本機實測：Windows 上跑 hook\n1. 寫規格\n2. 登入 LINE 帳號申請 token\n")
_, out = fly(d, "pending")
part = out.split(HANDS)[-1] if HANDS in out else ""
ok(HANDS in out and "本機實測" in part and "LINE 帳號" in part and "寫規格" not in part, "R3 例1：STATE 下一步有本機實測、帳號 → 列入，其他不列")
d = proj(next_items="1. 寫規格\n", oq_rows="| OQ-1 | 12-20 | 本機快取用哪個資料庫 | 技術 | SQLite | 2099-01-01 | open | |\n")
_, out = fly(d, "pending")
ok(HANDS not in out, "R3 例2：只有技術 OQ → 不印「要你動手」")
d = proj(next_items="1. 寫規格\n", oq_rows="| OQ-2 | 12-20 | 手機上點開通知有沒有跳出 | 裝置 | 有跳出 | 2099-01-01 | open | |\n"
         "| OQ-3 | 12-20 | 退款要不要人工審 | 業務 | 要 | 2099-01-01 | open | |\n")
_, out = fly(d, "pending")
part = out.split(HANDS)[-1] if HANDS in out else ""
ok(HANDS in out and "OQ-2" in part and "OQ-3" not in part and "OQ-3" in out, "R3 例3：裝置類 OQ 列入要你動手，業務 OQ 留在待回覆")
d = proj(next_items="1. 寫規格\n")
_, out = fly(d, "pending")
ok(HANDS not in out, "R3 例4：沒有要動手的 → 不印這區")

# ---------------------------------------------------------------- R4（#10）
flaky_cmd = "if [ -f mark ]; then exit 0; else touch mark; echo first-fail-line; exit 1; fi"
for fast in (False, True):
    key = "check_fast" if fast else "check"
    d = proj(commands={"check": "true", "check_fast": "true", key: flaky_cmd})
    rc, out = fly(d, "check", *(["--fast"] if fast else []))
    log = d / ".flywheel/run/flaky.log"
    txt = log.read_text(encoding="utf-8") if log.exists() else ""
    ok(rc == 0 and "不穩定" in out and len(txt.splitlines()) == 1 and key in txt and "first-fail-line" in txt,
       f"R4 例1：{key} 第一次失敗、重跑成功 → 不算紅、flaky.log 多一列（含段名與輸出尾巴）")
    _, st = fly(d, "status")
    ok("不穩定紅燈：近 7 天 1 次" in st, f"R4：flaky.log 有紀錄 → status 印次數（{key}）")
d = proj(commands={"check": "echo always-red; exit 1", "check_fast": "true"})
rc, out = fly(d, "check")
ok(rc != 0 and not (d / ".flywheel/run/flaky.log").exists() and out.count("always-red") == 2, "R4 例2：兩次都失敗 → 紅、跑了兩次、不記 flaky")
d = proj(commands={"check": "echo once >> runs; exit 0", "check_fast": "true"})
rc, out = fly(d, "check")
ok(rc == 0 and (d / "runs").read_text().count("once") == 1 and "不穩定" not in out, "R4 例3：第一次就綠 → 不重跑、不標不穩定")
_, st = fly(d, "status")
ok("不穩定紅燈" not in st, "R4：沒有 flaky.log → status 不印")
(d / ".flywheel/run").mkdir(exist_ok=True)
(d / ".flywheel/run/flaky.log").write_text("2000-01-01T00:00:00+00:00\tcheck\tx\n", encoding="utf-8")
_, st = fly(d, "status")
ok("不穩定紅燈" not in st, "R4：flaky.log 只有 7 天前的紀錄 → status 不印")

print("T-120 例子：" + ("全部符合" if not bad else f"{bad} 項不符"))
sys.exit(1 if bad else 0)
