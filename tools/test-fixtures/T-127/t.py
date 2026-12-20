"""T-127 R1～R5 例子（D-258）。用法：t.py <flywheel.py>（可以是改過的副本，用來驗有牙齒）。"""
import importlib.util, json, sys, tempfile, types
from pathlib import Path
spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec); spec.loader.exec_module(fw)
TMP = Path(tempfile.mkdtemp())
fw.ROOT, fw.FW = TMP, TMP / ".flywheel"
fw.STATE, fw.RUN = fw.FW / "state", fw.FW / "run"
fw.STATE.mkdir(parents=True)
CFG = {}
fw.project = lambda: CFG
LEAD, EXEC = "session_LEAD1", "session_EXEC1"
(fw.STATE / "STATE.md").write_text(
    "# STATE\n\n## 並行 session\n\n| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |\n| --- | --- | --- | --- | --- | --- | --- | --- |\n"
    f"| main | {LEAD} | A | lead | — | x | 12-20 | 進行中 |\n| T-1 | {EXEC} | A | 執行者 | T-1 | y | 12-20 | 進行中 |\n", encoding="utf-8")
bad = 0


def ok(cond, msg):
    global bad
    if not cond:
        bad += 1; print("不符：", msg)


N = [0]


def run(trigger, reply, sid=LEAD, meta=False, active=False, fields=None):
    N[0] += 1
    p = TMP / f"t{N[0]}.jsonl"
    u = {"type": "user", "message": {"role": "user", "content": trigger}}
    if meta:
        u["isMeta"] = True
    u.update(fields or {})
    rows = [{"type": "user", "message": {"role": "user", "content": "先前的話"}}, u,
            {"type": "user", "message": {"role": "user", "content": [{"type": "tool_result", "content": "ok"}]}},
            {"type": "assistant", "message": {"role": "assistant", "content": [{"type": "text", "text": reply}]}}]
    p.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n", encoding="utf-8")
    import os
    os.environ.pop("CLAUDE_CODE_REMOTE_SESSION_ID", None); os.environ.pop("CLAUDE_CODE_SESSION_ID", None)
    return fw.report_block({"session_id": sid, "transcript_path": str(p), "last_assistant_message": reply,
                            "stop_hook_active": active})


NOTE = ["<system-reminder>\n[SYSTEM NOTIFICATION - NOT USER INPUT]\n<task-notification>T-124 待收</task-notification>\n</system-reminder>",
        "<cross-session-message from=\"session_EXEC1\">T-124 待收</cross-session-message>",
        "[SYSTEM NOTIFICATION - NOT USER INPUT] scheduled task fired",
        "<task-notification><status>completed</status></task-notification>"]

# R2：通知觸發＋進度轉述 → 擋
for i, r in enumerate(["T-124 已派驗收員。", "T-122 修好了，請同一位驗收員複驗。\n分支已推。", "T-124 待收，我先派驗收。",
                       "沒事要處理。", "好，記下了。", "T-125 退回，執行者重做中。\n等它回來再收。", "T-121 已合併到 main。"]):
    ok(run(NOTE[i % len(NOTE)], r) == fw.REPORT_REASON, "R2 應擋：" + r)
ok(run("T-124 待收", "已派驗收員", meta=True) == fw.REPORT_REASON, "R2 應擋：isMeta 的通知")

# 真實紀錄格式（lead 紀錄實數，2026-12-20）：通知是普通字串，只差欄位；黑名單，沒看過的值當使用者
REAL = {"origin": {"kind": "task-notification"}, "promptSource": "system", "turnOrigin": "task_notification"}
ok(run("T-9 待收", "T-9 已派驗收員。", fields=REAL) == fw.REPORT_REASON, "R2 應擋：真實格式的背景通知")
ok(run("T-9 待收", "T-9 已派驗收員。", fields={"origin": {"kind": "task-notification"}, "promptSource": "system"}) == fw.REPORT_REASON,
   "R2 應擋：task-notification 沒有 turnOrigin")
ok(run("T-9 待收", "T-9 已派驗收員。", fields={"origin": {"kind": "peer"}, "promptSource": "system", "turnOrigin": "peer"}) == fw.REPORT_REASON,
   "R2 應擋：其他 session 的 send_message（peer）")
for k, v in (("origin", {"kind": "peer"}), ("promptSource", "system"), ("turnOrigin", "scheduled"), ("turnOrigin", "task_notification")):
    ok(run("T-9 待收", "T-9 已派驗收員。", fields={k: v}) == fw.REPORT_REASON, f"R2 應擋：只有 {k}={v}")
ok(run("T-9 待收", "第十一輪：主跑 9/12。", fields=REAL) is None, "R3 不應擋：真實格式＋里程碑")
HUMAN = {"origin": {"kind": "human"}, "promptSource": "sdk", "turnOrigin": "human"}
ok(run("現在狀況？", "T-9 已派驗收員。", fields=HUMAN) is None, "R4 不應擋：human／sdk 打字")
ok(run("做進標準", "T-9 已派驗收員。", fields=dict(HUMAN, textNotTyped=True)) is None, "R4 不應擋：human＋textNotTyped=True 真人訊息")
ok(run("現在狀況", "T-9 已派驗收員。", fields={"promptSource": "sdk", "turnOrigin": "sdk"}) is None, "R4 不應擋：claude -p 的 sdk／sdk")
ok(run("現在狀況", "T-9 已派驗收員。", fields={"turnOrigin": "human"}) is None, "R4 不應擋：壓縮後接續（使用者那一輪）")
ok(run("現在狀況", "T-9 已派驗收員。", fields={"origin": {"kind": "newkind"}, "turnOrigin": "whatever"}) is None, "R4 不應擋：沒看過的值當使用者")

# R3：里程碑不擋
for r in ["第十一輪跑完：主跑 9/12、穩定 8/12。", "要做進標準嗎？", "T-124 驗收退回兩次，卡住了：測試一直紅燈。",
          "做好了：進貨改成掃條碼｜怎麼用：掃條碼｜還差：無", "這個要花錢，需要你決定：要不要買網域？", "評測達標，已合併。"]:
    ok(run(NOTE[0], r) is None, "R3 不應擋：" + r)

# R4：使用者自己打字問進度 → 永遠不擋
for t in ["現在狀況？", "T-124 怎樣了", "<pasted_content id=\"x\">log</pasted_content>\n看一下進度"]:
    ok(run(t, "T-124 已派驗收員。") is None, "R4 不應擋：" + t)
ok(run("<system-reminder>context</system-reminder>\n現在進度？", "T-124 待收。") is None, "R4 不應擋：使用者打字前附 system-reminder")

# report=verbose、非 lead、已擋過一次 → 不擋
CFG["report"] = "verbose"
for r in ["T-124 已派驗收員。", "沒事要處理。", "T-121 已合併。"]:
    ok(run(NOTE[0], r) is None, "verbose 不應擋：" + r)
CFG.clear()
ok(run(NOTE[0], "T-124 已派驗收員。", sid=EXEC) is None, "非 lead（執行者）不應擋")
ok(run(NOTE[0], "T-124 已派驗收員。", active=True) is None, "stop_hook_active 不應再擋")

# R1：沒有 report 鍵當 milestone；不合法值也當 milestone；fly set report
ok(fw.report_level() == "milestone", "R1 沒有鍵應為 milestone")
CFG["report"] = "loud"
ok(fw.report_level() == "milestone", "R1 不合法值應為 milestone")
CFG.clear()
fw.FW.joinpath("project.json").write_text('{\n  "mode": "full"\n}\n', encoding="utf-8")
fw.project = lambda: fw.load_json(fw.FW / "project.json", {})
ok(fw.cmd_set(types.SimpleNamespace(key="report", value="verbose")) == 0 and fw.report_level() == "verbose", "R1 set report verbose")
ok(fw.cmd_set(types.SimpleNamespace(key="report", value="loud")) == 2 and fw.report_level() == "verbose", "R1 set report 不合法值應拒")
ok(fw.cmd_set(types.SimpleNamespace(key="report", value="milestone")) == 0 and fw.report_level() == "milestone", "R1 set report milestone")

# R5：status 第一行顯示回報程度
fw.MANIFEST = fw.FW / "manifest.json"
ok("回報 只報里程碑（report=milestone）" in fw.status_lines()[0], "R5 status 第一行應有回報程度")

print("T-127 例子：", "全部相符" if not bad else f"{bad} 項不符")
sys.exit(1 if bad else 0)
