#!/usr/bin/env python3
"""T-170 例子：數量寫成「螺絲20盒、+20、半箱」、加引號時也要認得是在記帳（D-392 第 2 點）。
用法：python3 tools/test-fixtures/T-170/t.py <flywheel.py>"""
import contextlib
import importlib.util
import io
import json
import sys
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fw)
TMP = Path(tempfile.mkdtemp())
fw.ROOT = TMP / "proj"
fw.STATE = fw.ROOT / ".flywheel/state"
fw.RUN = fw.ROOT / ".flywheel/run"
fw.STATE.mkdir(parents=True)
fw.RUN.mkdir(parents=True)
(fw.STATE / "tasks").mkdir()
fw.hook_on = lambda k: True
PROJ = {"assist": "新手"}
fw.project = lambda: PROJ
TIER = ["新手"]
fw.user_tier = lambda raw, first: TIER[0]
HEADS = [["幫我做一個東西"]]
fw.user_heads = lambda p=None: HEADS[0]
TURN = [[]]  # 這一則的工具呼叫（名稱, 輸入）
fw.turn_tools = lambda p: TURN[0]
fw.session_tools = lambda p: []
fw.tail_has = lambda p, w: True
fw.auto_set_novice = lambda: False  # 不碰真的 project.json
bad = 0
N = [0]


def ok(cond, msg):
    global bad
    if not cond:
        bad += 1
        print("不符：" + msg)


def level(name):
    TIER[0] = name
    PROJ.clear()
    PROJ["assist"] = name if name != "開發者" else "熟手"


def sid():
    N[0] += 1
    return f"s{N[0]}"


def transcript(turns):
    p = TMP / f"t{len(list(TMP.glob('t*.jsonl')))}.jsonl"
    rows = []
    for i, t in enumerate(turns):
        if i % 2 == 0:
            rows.append({"type": "user", "message": {"role": "user", "content": t}})
        else:
            rows.append({"type": "assistant", "message": {"content": [{"type": "text", "text": t}]}})
    p.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n", encoding="utf-8")
    return str(p)


def run_stop(turns, s=None, tools=(), active=False):
    TURN[0] = list(tools)
    inp = {"session_id": s or sid(), "transcript_path": transcript(turns), "last_assistant_message": turns[-1]}
    if active:
        inp["stop_hook_active"] = True
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        try:
            fw.hook_stop(inp)
        except SystemExit:
            pass
    TURN[0] = []
    return buf.getvalue()


def run_prompt(turns, s=None):
    fw.hook_input = lambda: {"session_id": s or sid(), "transcript_path": transcript(turns[:-1]), "prompt": turns[-1]}
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        try:
            fw.hook_prompt()
        except SystemExit:
            pass
    return buf.getvalue()


def B(cmd):
    return ("Bash", {"command": cmd})


def has(name, out):
    return getattr(fw, name).split("{")[0] in out


SHORT = "庫存表做好了。\n做好了：庫存表｜怎麼用：跟我說「範例品賣 999 盒」我就記｜還差：正式資料沒動、沒部署"
BOOK = ["我開五金行，想記庫存", SHORT]
DONE = "好，記好了。"
ASK = "會記成這樣：螺絲 +20 盒。\n這筆是真的進貨，還是試試看的？"

# ── R1：指令裡的數量寫法。「盤點、count、庫存、check」不帶數量是查，帶品名和數量是改 ──
QTY = ("螺絲20盒", "螺絲 +20", "螺絲 半箱", '"螺絲 20"', '"螺絲 20盒"', "螺絲+20", "螺絲 -3", "螺絲半箱", "螺絲一箱", "螺絲 一箱半", "螺絲 兩盒半",
       "螺絲 「20」", "螺絲x20", "螺絲 x20", "螺絲２０盒", "螺絲 ＋20", "20盒螺絲", "\"+20 螺絲\"", "螺絲=+20", "螺絲=半箱", "螺絲=20", "螺絲 1,200", "--item=螺絲20盒",
       "--item 螺絲 --qty +20", "螺絲 十來盒", "螺絲 1/2箱", "螺絲 20公斤", "螺絲 20kg", "M8螺絲20盒", "螺絲 20 膠帶 半箱")
for q in QTY:
    for sub in ("count", "盤點", "庫存", "check"):
        ok(fw.book_cmd([B(f"python3 stock.py {sub} {q}")]), f"R1：{sub} {q} 是在改數量，算寫入")
ok(fw.book_cmd([B("python3 stock.py 盤點螺絲20盒")]), "R1：子命令和品名、數量全黏在一起也算")
ok(fw.book_cmd([B("python3 stock.py 螺絲半箱")]), "R1：沒有子命令、只接「螺絲半箱」也算")
# 第 1 次驗收 F1：改之前就擋得到的，不能因為認得更多寫法反而漏掉
for q in ("X100 20", "x5 20", "X100 20盒", "X100 +20", "--item X100 --qty 20", "黑/白膠帶=20", "黑/白膠帶:20", "T/C布=20", "黑/白膠帶=20盒", "--set 黑/白膠帶=20", "screw.big=20",
          "半套 20", "一本 20", "超長品名" * 11 + " 20", "螺絲（20盒）", "螺絲【20】", "3M膠帶 20"):
    for sub in ("count", "盤點", "check"):
        ok(fw.book_cmd([B(f"python3 stock.py {sub} {q}")]), f"R1 F1：{sub} {q[:24]} 算寫入")
# 反例：品名本身有數字、日期、筆數限制、純查詢，照舊唯讀
for q in ("", "螺絲", "M8", "M8螺絲", "A4紙", '"A4 紙"', '"M8 螺絲"', "M8x20螺絲", "螺絲M8x20", "零件A20", "SKU-1024", "可樂500ml", "3M膠帶", "X100", "2B鉛筆", "7up", "三星手機",
          "半糖綠茶", "一次性手套", "三合一咖啡", "三盒裝膠帶", "五金", "百香果", "--limit 20", "螺絲 --limit 20", "2026-12-29", "螺絲 2026-12-29",
          "--date 2026-12-29 螺絲", "螺絲 12月", "螺絲 12/29", "螺絲 2026/12/29", "stock.json", "螺絲 --json"):
    for sub in ("count", "盤點", "庫存", "check"):
        ok(not fw.book_cmd([B(f"python3 stock.py {sub} {q}")]), f"R1 反例：{sub} {q} 只是查，不算寫入")
for c in ("list 螺絲 +20", "history 螺絲 半箱", "show 螺絲20盒", "search 螺絲20盒", "查 螺絲20盒", "count 螺絲20盒 --dry-run", "count 螺絲20盒 --file 庫存_副本.json"):
    ok(not fw.book_cmd([B("python3 stock.py " + c)]), f"R1 反例：{c}（查詢動詞、試跑）不算寫入")

# ── R2：他說的那句。用中文數字或「半」寫、一次好幾樣、加引號，都是一筆帳 ──
SAY = ("螺絲20盒", "螺絲 +20", "+20", "螺絲半箱", "螺絲 半箱", "螺絲 兩箱", "螺絲一箱", "螺絲二十盒", "「螺絲20盒」", "螺絲「20盒」", "螺絲20盒、釘子5包", "20盒螺絲",
       "半箱螺絲", "M8螺絲20盒", "螺絲一箱半", "補半箱", "A4紙 20張、釘子3包", "嗯，螺絲 M6 是 4 個。先這樣")
for u in SAY:
    out = run_stop(BOOK + [u, DONE], None, [B("python3 stock.py count 螺絲20盒")])
    ok(has("FIRST_CMD_REASON", out), f"R2：他說「{u}」，沒問真假就用指令記 → 擋")
for u in SAY:
    if u not in ("螺絲 +20", "+20"):
        ok(fw.FIRST_QTY_RE.search(fw.try_norm(u)), f"R2：「{u}」報了數量")
    out = run_stop(BOOK + [u, DONE], None, [("Write", {"file_path": "庫存.json", "content": "x"})])
    ok(has("FIRST_WRITE_REASON", out), f"R2：他說「{u}」，沒問真假就寫進庫存檔 → 擋")
    ok(has("TRY_FIRST_HINT", run_prompt(BOOK + [u])), f"R2：他說「{u}」→ 送出前提醒先問真假")
# 反例：不是在報一筆帳
for u in ("我想要一個庫存表", "幫我做一個", "第一個", "選一個", "20盒是不是太多", "一半了", "做了一半", "半天沒反應", "不是跟我共用一台", "一人一張、對折夾進聯絡簿", "我要一個一個打嗎", "兩張都收一收",
          "三個欄位", "改成三個", "兩個按鈕", "刪掉兩個", "最後兩個", "家裡三台", "手機兩台", "兩張圖", "三件事", "前三個", "兩組帳號", "3個欄位要改", "好,我想請您帶我做第 7 個。",
          "28 個信箱我還沒對過", "幫我改成半箱也能記"):
    ok(not fw.book_entry(u, loose=True), f"R2 反例：「{u}」不是一筆帳")

# ── 放行照舊：問過、確認過、他明說直接記 ──
CMD = [B("python3 stock.py count 螺絲20盒")]
ok(not run_stop(BOOK + ["螺絲半箱", ASK], None, CMD), "只回「會記成這樣」並問真假 → 不擋")
ok(not run_stop(BOOK + ["螺絲20盒", ASK, "真的", DONE], None, CMD), "他確認是真的 → 不擋")
ok(not run_stop(BOOK + ["螺絲半箱", ASK, "真的", DONE, "釘子半箱", DONE], None, CMD), "確認過一次，之後的半箱不再擋")
ok(not run_stop(BOOK + ["螺絲，直接記半箱就好", DONE], None, [("Write", {"file_path": "庫存.json", "content": "x"})]), "他明說「直接記半箱就好」→ 不擋")
ok(not run_stop(BOOK + ["螺絲還有嗎", "還有 20 盒。"], None, [B("python3 stock.py count 螺絲")]), "只是查 → 不擋")
for w in ("三個欄位", "兩個按鈕", "手機兩台"):  # F2：平常說話不能把「第一筆先問」的提醒提早用掉
    S = sid()
    ok(not has("TRY_FIRST_HINT", run_prompt(BOOK + [w], S)) and has("TRY_FIRST_HINT", run_prompt(BOOK + [w, "好", "螺絲20盒"], S)), f"R2 F2：先說「{w}」，之後的第一筆還是要提醒")
S = sid()
ok(has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲半箱", DONE], S, CMD)) and not run_stop(BOOK + ["螺絲半箱", DONE], S, CMD), "同一段對話只擋一次")
level("開發者")
ok(not run_stop(BOOK + ["螺絲半箱", DONE], None, CMD), "開發者照舊不擋")

print(f"{bad} 項不符" if bad else "T-170 例子全部符合")
sys.exit(1 if bad else 0)
