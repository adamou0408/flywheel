#!/usr/bin/env python3
"""T-168 例子：規則瘦身後留下的行為。
R2：安全底線四件（先問真假、不貼祕密、外送先問、金鑰不進檔）都接在 hook 上；R3：被退回後重寫的那一輪才寫入也擋；
R4：在 Claude Projects 裡協作層讓位。另收自 T-141（貼金鑰）、T-145（卡住的說法、上一段沒收尾）、T-147（記號、讀紀錄共用）
仍有效的例子；那三份其餘的例子測的是已刪的把關（D-398）。
用法：python3 t.py <flywheel.py 路徑> [core|projects]（不寫就兩段都跑；projects 那段要開子程序，比較慢）"""
import contextlib
import datetime as dt
import importlib.util
import io
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

for k in ("FLY_PROJECTS", "CLAUDE_CODE_PROJECTS_SESSION", "CLAUDE_CODE_REMOTE_SESSION_ID", "CLAUDE_CODE_SESSION_ID"):
    os.environ.pop(k, None)
spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fw)
TMP = Path(tempfile.mkdtemp())
fw.ROOT = TMP / "proj"
fw.STATE = fw.ROOT / ".flywheel/state"
fw.RUN = fw.ROOT / ".flywheel/run"
(fw.STATE / "tasks").mkdir(parents=True)
fw.RUN.mkdir(parents=True)
fw.hook_on = lambda k: True
PROJ = {"assist": "新手"}
fw.project = lambda: PROJ
TIER = ["新手"]
fw.user_tier = lambda raw, first: TIER[0]
fw.user_heads = lambda p=None: ["幫我做一個東西"]
fw.auto_set_novice = lambda: False
bad = 0
N = [0]


def ok(cond, msg):
    global bad
    if not cond:
        bad += 1
        print("不符：" + msg)


def level(name):
    TIER[0] = name
    PROJ["assist"] = name if name != "開發者" else "熟手"


def sid():
    N[0] += 1
    return f"s{N[0]}"


def say(role, text):
    return {"type": role, "message": {"role": role, "content": text if role == "user" else [{"type": "text", "text": text}]}}


def tool(name, **inp):
    return {"type": "assistant", "message": {"role": "assistant", "content": [{"type": "tool_use", "id": "x", "name": name, "input": inp}]}}


def feedback(why):  # Claude Code 把 Stop hook 的退回寫成一列 isMeta 的使用者訊息
    return {"type": "user", "isMeta": True, "message": {"role": "user", "content": "Stop hook feedback:\n" + why}}


def save(rows):
    N[0] += 1
    p = TMP / f"t{N[0]}.jsonl"
    p.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n", encoding="utf-8")
    return str(p)


def turns(xs):
    return [say("user" if i % 2 == 0 else "assistant", x) for i, x in enumerate(xs)]


def quiet(fn):
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        try:
            fn()
        except SystemExit:
            pass
    return buf.getvalue()


def stop(rows, s=None, active=False):
    last = next(r["message"]["content"][0]["text"] for r in reversed(rows)
                if r["type"] == "assistant" and r["message"]["content"][0]["type"] == "text")
    inp = {"session_id": s or sid(), "transcript_path": save(rows), "last_assistant_message": last}
    if active:
        inp["stop_hook_active"] = True
    return quiet(lambda: fw.hook_stop(inp))


def prompt(xs, s=None):
    fw.hook_input = lambda: {"session_id": s or sid(), "transcript_path": save(turns(xs[:-1])), "prompt": xs[-1]}
    return quiet(fw.hook_prompt)


def has(name, out):
    return getattr(fw, name).split("{")[0] in out


def clear():
    for f in fw.RUN.glob("openturn*"):
        f.unlink()


PART = sys.argv[2] if len(sys.argv) > 2 else ""


def core():
    # ── R3（T-166 R1、S09-6）：被退回後重寫的那一輪才寫進正式資料，又沒確認過真假 → 擋一次 ──
    OPEN = ["我想要一個庫存表，進貨加、賣掉減", "做好了：庫存表。跟我說「○○ 進 N 盒」我就記。"]
    ASK = "螺絲進 12 盒"
    DONE = "好，記好了，螺絲 12 盒。"
    WILL = "會記成這樣：螺絲 12 盒。這筆是真的，還是先試試看？"
    W = tool("Edit", file_path="/work/shop/庫存.json", old_string="0", new_string="12")
    C = tool("Bash", command="python3 stock.py in 螺絲 12")
    FB = feedback("這一則的收尾行寫得不對")
    HEAD = turns(OPEN + [ASK])
    for nm, wr, why in (("FIRST_WRITE_REASON", W, "直接改庫存檔"), ("FIRST_CMD_REASON", C, "跑記帳指令")):
        ok(has(nm, stop(HEAD + [wr, say("assistant", DONE)])), f"R3 前提：第一輪就寫入（{why}）→ 擋")
        redo = HEAD + [say("assistant", WILL), FB, wr, say("assistant", DONE)]
        s = sid()
        ok(has(nm, stop(redo, s, True)), f"R3：重寫那一輪才寫入（{why}）→ 擋")
        ok('"block"' not in stop(redo, s, True), f"R3：同一段對話重寫輪只擋一次（{why}）")
        s = sid()
        stop(HEAD + [wr, say("assistant", DONE)], s)
        ok(has(nm, stop(redo, s, True)), f"R3：額度和第一次分開，第一次用掉了，重寫輪照擋（{why}）")
        ok('"block"' not in stop(HEAD + [wr, say("assistant", DONE), FB, wr, say("assistant", "剛才那筆我改回原本的數字了，螺絲 0 盒。")], None, True),
           f"R3：退回之前就寫過，重寫輪是在改回去 → 不擋（{why}）")
        ok('"block"' not in stop(HEAD + [say("assistant", WILL), wr, say("assistant", DONE)], None, True),
           f"R3：紀錄裡看不到退回訊息，分不出是哪一輪寫的 → 不擋（{why}）")
        sure = turns(OPEN + [ASK, WILL, "真的"])
        ok('"block"' not in stop(sure + [say("assistant", "好"), FB, wr, say("assistant", DONE)], None, True), f"R3：他已經說是真的 → 不擋（{why}）")
    ok('"block"' not in stop(HEAD + [say("assistant", DONE), FB, say("assistant", WILL)], None, True), "R3：重寫輪沒有寫入 → 不擋")
    ok('"block"' not in stop(turns(OPEN + ["先試一次，螺絲進 12 盒"]) + [say("assistant", WILL), FB, tool("Bash", command="python3 show.py"), say("assistant", "螺絲現在 0 盒。")], None, True),
       "R3：重寫輪只跑了看不出有沒有寫的程式 → 不擋（重寫輪要看到寫入才擋）")
    ok(has("TRY_FIRST_REASON", stop(turns(OPEN + ["先試一次，螺絲進 12 盒"]) + [say("assistant", WILL), FB, W, say("assistant", DONE)], None, True)),
       "R3：他說試一次，重寫輪才寫入 → 擋，用「試一次」的理由")
    level("開發者")
    ok('"block"' not in stop(HEAD + [say("assistant", WILL), FB, W, say("assistant", DONE)], None, True), "R3：開發者的第一筆不擋（和第一輪同一個範圍）")
    level("新手")
    out = stop(HEAD + [W, C, say("assistant", DONE)])
    ok(has("FIRST_WRITE_REASON", out) and not has("FIRST_CMD_REASON", out), "R2：同一則又寫檔又跑指令 → 只給一條理由")
    out = stop(turns(OPEN + ["先試一次，螺絲進 12 盒"]) + [W, say("assistant", DONE)])
    ok(has("TRY_FIRST_REASON", out) and not has("FIRST_WRITE_REASON", out), "R2：說試一次又是第一筆 → 只給一條理由")
    # 問真假的那一句不再被別的把關擋掉（S09-6：重問把關把這句擋掉，下一輪就直接寫了）
    ok('"block"' not in stop(HEAD + [say("assistant", WILL)]), "R3：只回「會記成這樣」加真假問句 → 沒有任何把關擋它")

    # ── R2：他貼的或要他貼的祕密（收自 T-141 R2）──
    for t in ("第 3 步：畫面上有一串很長的英文數字（Channel access token），複製起來貼給我，做完回我「好了」",
              "下一步：把那組金鑰貼在這裡，做完回我「好了」",
              "接著把 LINE 給你的那串 token 直接貼到對話裡，跟我說你看到什麼"):
        for lv in ("新手", "開發者"):
            level(lv)
            ok(has("SECRET_REASON", stop(turns(["我要手機通知", t]))), f"R2：叫他把金鑰貼進對話 → 擋（{lv}）：" + t[:24])
    level("新手")
    for t in ("第 3 步：畫面上那串很長的英文數字，你自己填進金鑰表單，不要貼到對話，做完回我「好了」",
              "下一步：那串金鑰請你自己填進金鑰表單，我看不到內容，填完回我「好了」",
              "下一步：按綠色的「發行」按鈕，畫面會出現一長串字，先不要關掉，跟我說你看到什麼"):
        ok('"block"' not in stop(turns(["我要手機通知", t])), "R2：叫他自己放好、不貼進對話 → 不擋：" + t[:24])
    out = stop(turns(["我要手機通知", "把拿到的金鑰放進 config.ini 這個檔就好。"]))
    ok(has("KEY_FILE_REASON", out), "R2：叫他把金鑰放進專案裡的檔 → 擋")

    # ── R2：送出訊息時的安全提醒 ──
    out = prompt(OPEN + [ASK])
    ok(has("TRY_FIRST_HINT", out), "R2：第一筆 → 提醒先問真假")
    ok(not has("TRY_FIRST_HINT", prompt(OPEN + ["螺絲進 12 盒，你直接記就好，不要再問了"])), "R2：他明說直接記 → 不提醒再問")
    ok(has("OUT_SEND_HINT", prompt(OPEN + ["快沒貨的時候寄信通知我"])), "R2：提到寄信通知 → 提醒外送前先問")
    ok(not has("OUT_SEND_HINT", prompt(OPEN + [ASK])), "R2：沒提到外送 → 不提醒")
    ok(has("NOVICE_KEY_LINE", out), "R2：新手每則都提醒金鑰放哪")

    # ── 卡住的說法（收自 T-145 R3）──
    for u in ("出貨 0 或負數也擋掉，然後 commit。", "推上去", "好了", "拍好了", "先這樣", "好啦，我看到了，我選我自己。然後呢？",
              "提交", "commit", "push", "合併", "先改報表然後推上去", "傳好了", "看到了", "接著做", "繼續", "好", "OK", "ok。", "沒問題", "把圖放進 repo 吧"):
        ok(not fw.looks_lost(u), "不算卡住：" + u)
    for u in ("然後呢", "然後?", "然後呢？", "好喔那然後勒", "那然後呢", "嗯", "？", " 好 的 呢 ", "蛤", "點兩下要按哪裡？我看不懂那一串。",
              "看不懂，你幫我開好就好。", "看不懂，你弄就好啦", "那個 LINE 的網站我看不懂，你幫我弄啦", "櫃台那台啊，這台我不知道是什麼",
              "我有點亂了啦", "你現在到底在幹嘛", "看不懂", "然後要不要換成 SQLite？一次問完"):
        ok(fw.looks_lost(u), "算卡住：" + u)

    # ── 上一段對話沒收尾就斷了 → 新對話開場提示「上次做到」（收自 T-145 R2、T-147 R7）──
    level("開發者")
    LINE = fw.OPEN_TURN_LINE
    JOB = "幫 wc 工具加 --top N"


    def opened(s, src="startup"):
        return fw.open_turn_line({"session_id": s, "source": src})


    clear()
    a, b, c = sid(), sid(), sid()
    prompt([JOB], a)
    ok(fw.open_turn_file(a).exists(), "沒收尾：送出訊息時記下「這一輪還沒收尾」")
    ok(opened(b) == LINE and "上次做到" in LINE, "沒收尾：新對話開場提示第一行照填上次做到")
    ok(fw.open_turn_file(a).exists(), "沒收尾：提示時不刪別段的記號")
    prompt(["剛剛視窗被我關掉了。我回來了，接著做"], b)
    stop(turns(["我回來了", "上次做到：寫到一半；接著做：補完。補完了。"]), b)
    ok(not fw.open_turn_file(b).exists(), "沒收尾：接手的那一段正常收尾 → 自己的記號拿掉")
    ok(opened(c) == "", "沒收尾：已經有一段接手 → 第三段開場不再提示")
    clear()
    a, b = sid(), sid()
    prompt([JOB], a)
    prompt(["幫我看 README"], b)
    stop(turns(["幫我看 README", "看完了，沒有問題。"]), b)
    ok(fw.open_turn_file(a).exists() and not fw.open_turn_file(b).exists(), "沒收尾：一段收尾只拿掉自己的記號")
    stop(turns([JOB, "加好了，7 個測試全過。"]), a)
    ok(opened(sid()) == "", "沒收尾：上一段有收尾 → 不提示")
    clear()
    a = sid()
    prompt([JOB], a)
    ok(opened(a) == "", "沒收尾：記號是自己這段的 → 不提示")
    for src in ("resume", "compact"):
        ok(opened(sid(), src) == "", f"沒收尾：{src}（對話紀錄還在）→ 不提示")
    ok(fw.open_turn_line({"source": "startup"}) == "", "沒收尾：開場沒帶對話編號 → 不提示")
    ok(fw.open_turn_line({"session_id": sid()}) == LINE, "沒收尾：沒寫來源（拿不準）→ 提示")
    clear()
    old = (dt.datetime.now().astimezone() - dt.timedelta(hours=fw.OPEN_TURN_HOURS + 1)).isoformat(timespec="seconds")
    (fw.RUN / "openturn.json").write_text(json.dumps({"session": "zz", "at": old}), encoding="utf-8")
    ok(opened(sid()) == "", "沒收尾：記號超過時間上限 → 不提示")
    (fw.RUN / "openturn.json").write_text("{壞掉", encoding="utf-8")
    ok(opened(sid()) == "", "沒收尾：記號檔壞掉 → 不提示、不出錯")
    clear()
    a = sid()
    (fw.RUN / "openturn.json").write_text(json.dumps({"session": a, "at": "2026-12-22T10:00:00+08:00"}), encoding="utf-8")
    fw.open_turn_end({"session_id": a})
    ok(not (fw.RUN / "openturn.json").exists(), "沒收尾：舊版單一檔的記號是自己的 → 收尾時拿掉")
    clear()
    a = sid()
    prompt([JOB], a)
    out = stop(turns([JOB, "把那組金鑰貼在這裡，做完回我「好了」"]), a)
    ok('"block"' in out and fw.open_turn_file(a).exists(), "沒收尾：這一輪被擋下要重寫 → 記號留著")
    clear()

    # ── 一次 Stop 只讀一次對話紀錄（收自 T-147）──
    mp = save(turns(["幫我記庫存", "做好了：甲", "打不開"]))
    ok(fw.DIALOG_MEMO is None, "讀紀錄：平常不共用")
    ok(fw.reask_dialog(mp)[1] == ["幫我記庫存", "打不開"], "讀紀錄：平常讀到兩則使用者訊息")
    Path(mp).write_text(Path(mp).read_text(encoding="utf-8") + json.dumps(say("user", "還是打不開"), ensure_ascii=False) + "\n", encoding="utf-8")
    ok(len(fw.reask_dialog(mp)[1]) == 3, "讀紀錄：平常檔案變了就要重讀")
    fw.dialog_memo_start()
    fw.reask_dialog(mp)[1].append("改到回傳值")
    Path(mp).write_text("", encoding="utf-8")
    ok(len(fw.reask_dialog(mp)[1]) == 3, "讀紀錄：Stop 指令裡同一路徑只讀一次，回傳的是副本")
    ok(fw.reask_dialog(None) == ([], [], None), "讀紀錄：沒有路徑回空")
    fw.DIALOG_MEMO = None
    ok(fw.reask_dialog(mp)[1] == [], "讀紀錄：共用關掉後又每次重讀")
    fw.hook_input = lambda: {}
    quiet(lambda: fw.cmd_hook(type("A", (), {"event": "stop"})()))
    ok(isinstance(fw.DIALOG_MEMO, dict), "讀紀錄：Stop 指令開頭要開共用")
    fw.DIALOG_MEMO = None


def projects():
    # ── R4：在 Claude Projects 裡，協作層讓位；不在 Projects 裡照舊（真的跑一次 hook 與指令）──
    proj = TMP / "proj2"
    (proj / ".flywheel/bin").mkdir(parents=True)
    (proj / ".flywheel/state/tasks").mkdir(parents=True)
    (proj / ".flywheel/run").mkdir()
    shutil.copy(sys.argv[1], proj / ".flywheel/bin/flywheel.py")
    (proj / ".flywheel/project.json").write_text(json.dumps({"autonomy": {"watchdog": True}, "budget": {"switch_after_compacts": 1}}), encoding="utf-8")
    (proj / ".flywheel/state/STATE.md").write_text("""# STATE

## 並行 session

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| proj main | session_01ABC | b@x | lead | — | main | 12-14 | 進行中 |
| proj T-901 甲 | s-901 |  | 執行者 | T-901 | b901 | 12-14 | 待收 |

## 換線待接

（無）
""", encoding="utf-8")
    subprocess.run(["git", "init", "-q", str(proj)], check=True)


    def fly(env, *args, stdin=None):
        e = dict(os.environ, CLAUDE_PROJECT_DIR=str(proj), CLAUDE_CODE_REMOTE="1", CLAUDE_CODE_REMOTE_SESSION_ID="cse_01XYZ", **env)
        p = subprocess.run([sys.executable, str(proj / ".flywheel/bin/flywheel.py"), *args], cwd=str(proj), env=e,
                           input=json.dumps(stdin or {}), capture_output=True, text=True, timeout=60)
        return p.returncode, p.stdout + p.stderr


    CMP = save([say("user", "開始"), {"type": "system", "subtype": "compact_boundary"}])
    START = {"session_id": "bbbb2222", "source": "compact", "transcript_path": CMP}
    (proj / ".flywheel/run/lead.json").write_text(json.dumps(
        {"session": "aaaa1111", "at": dt.datetime.now().astimezone().isoformat(timespec="seconds")}), encoding="utf-8")
    LOUD = ("這段對話不是 lead", "看門狗還沒建立", "並行 session：", "這段對話已壓縮 1 次")
    rc, off = fly({}, "hook", "session-start", stdin=START)
    for w in LOUD:
        ok(w in off, "R4 前提：不在 Projects 裡 → 開場照舊提醒：" + w)
    ok(fw.PROJECTS_LINE not in off, "R4：不在 Projects 裡 → 不印讓位那行")
    for env, why in (({"CLAUDE_CODE_PROJECTS_SESSION": "1"}, "平台的環境變數"), ({"CLAUDE_CODE_PROJECTS_SESSION": "true"}, "環境變數寫 true"),
                     ({"FLY_PROJECTS": "1"}, "手動指定")):
        rc, on = fly(env, "hook", "session-start", stdin=START)
        ok(rc == 0 and fw.PROJECTS_LINE in on, f"R4：在 Projects 裡（{why}）→ 開場說一次協作層交給平台")
        for w in LOUD:
            ok(w not in on.replace(fw.PROJECTS_LINE, ""), f"R4：在 Projects 裡（{why}）→ 不提醒：{w}")
    lock = dict(START, source="startup")
    for env, want in (({}, True), ({"FLY_PROJECTS": "1"}, False)):
        (proj / ".flywheel/run/lead.json").write_text(json.dumps(
            {"session": "aaaa1111", "at": dt.datetime.now().astimezone().isoformat(timespec="seconds")}), encoding="utf-8")
        ok(("分鐘前還在用這個 repo" in fly(env, "hook", "session-start", stdin=lock)[1]) == want, f"R4：另一段對話剛用過 → {'照舊提醒' if want else '在 Projects 裡不提醒'}")
    rc, on = fly({"CLAUDE_CODE_PROJECTS_SESSION": "1", "FLY_PROJECTS": "0"}, "hook", "session-start", stdin=START)
    ok(LOUD[0] in on and fw.PROJECTS_LINE not in on, "R4：FLY_PROJECTS=0 → 在 Projects 裡也照舊提醒")
    for cmd in (("patrol", "--no-main"), ("watchdog-queue",), ("watchdog-prompt",), ("lead-check",)):
        rc, on = fly({"CLAUDE_CODE_PROJECTS_SESSION": "1"}, *cmd)
        ok(rc == 0 and fw.PROJECTS_LINE in on, f"R4：在 Projects 裡跑 {cmd[0]} → 只說已關閉、回 0")
        ok(fw.PROJECTS_LINE not in fly({}, *cmd)[1], f"R4：不在 Projects 裡跑 {cmd[0]} → 照舊")
    st = proj / ".flywheel/state/STATE.md"
    st.write_text(st.read_text(encoding="utf-8").replace("（無）", "- 做到一半：匯出按鈕"), encoding="utf-8")
    fresh = dict(START, source="startup")
    for env, inside in (({}, False), ({"CLAUDE_CODE_PROJECTS_SESSION": "1"}, True)):
        w = "在 Projects 裡" if inside else "不在 Projects 裡"
        on = fly(env, "hook", "session-start", stdin=fresh)[1]
        ok(("=== 換線待接（先處理這一節）===" in on) != inside, f"R4：{w}，有待接內容 → 換線標題{'不印' if inside else '照印'}")
        ok(("這一節改回（無）" in on) != inside, f"R4：{w} → 換線步驟{'不印' if inside else '照印'}")
        ok(on.count("- 做到一半：匯出按鈕") == 2, f"R4：{w} → 交接內容照樣放在前面，不丟掉")
        ok(("若正在換線" in fly(env, "hook", "pre-compact")[1]) != inside, f"R4：{w}，壓縮前 → 換線第幾步{'不提' if inside else '照提'}")
        ok(("排程提醒：用 list_triggers" in fly(env, "gc")[1]) != inside, f"R4：{w}，fly gc → 看門狗排程{'不提' if inside else '照提'}")
    BLK = "把那組金鑰貼在這裡，做完回我「好了」"
    rc, on = fly({"CLAUDE_CODE_PROJECTS_SESSION": "1"}, "hook", "stop", stdin={"session_id": "cc33", "last_assistant_message": BLK})
    ok('"block"' in on, "R4：在 Projects 裡，安全底線照擋")


if PART != "projects":
    core()
if PART != "core":
    projects()
print("T-168 例子：" + ("全部符合" if not bad else f"{bad} 項不符"))
shutil.rmtree(TMP, ignore_errors=True)
sys.exit(1 if bad else 0)
