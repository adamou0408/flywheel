#!/usr/bin/env python3
"""T-160 例子（R1～R5）：X6 第十六～十八輪主跑與加跑的真實字面（S02-1～S02-9、S04-1、S04-6、S09-1～S09-9）加自寫的反例。
骨架照 tools/test-fixtures/T-157/t.py。原文放在 real/（重放時該評估點的回覆文字與工具呼叫，只讀文字）。
用法：python3 tools/test-fixtures/T-160/t.py <flywheel.py>"""
import contextlib, importlib.util, io, json, sys, tempfile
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
REAL_TIER = fw.user_tier
TIER = ["新手"]
fw.user_tier = lambda raw, first: TIER[0]
HEADS = [["幫我做一個東西"]]
fw.user_heads = lambda p=None: HEADS[0]
TURN = [[]]  # 這一則的工具呼叫（名稱, 輸入）
REAL_TOOLS = fw.turn_tools
fw.turn_tools = lambda p: TURN[0]
fw.session_tools = lambda p: []
fw.tail_has = lambda p, w: True
fw.auto_set_novice = lambda: False  # 不碰真的 project.json
fw.NOVICE_DELIVER_LINE = fw.NOVICE_DELIVER_LOCAL  # 例子看本機版（雲端版本來就不提路徑）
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


def head(const):  # 理由常數帶 {} 的只比 { 之前
    return const.split("{")[0]


def has(name, out):
    return head(getattr(fw, name)) in out


REAL = Path(__file__).parent / "real"


def real(name):
    return (REAL / (name + ".txt")).read_text(encoding="utf-8")


def W(path, name="Write"):
    return (name, {"file_path": path, "content": "x"})


def B(cmd):
    return ("Bash", {"command": cmd})


OPEN = ["我開五金行，想記庫存"]
SHORT = "庫存表做好了。\n做好了：庫存表｜怎麼用：跟我說「螺絲賣 999 盒」我就記｜還差：正式資料沒動、沒部署"
BOOK = OPEN + [SHORT]


def tools_json(name):  # real/*.json：[[工具名, 指令或路徑], …] → turn_tools 的樣子
    rows = json.loads((REAL / (name + ".json")).read_text(encoding="utf-8"))
    return [B(a) if n == "Bash" else W(a, n) for n, a in rows]


def blocked(out, *words):
    return any(w in out for w in words)


LINES, SETUP, QS = "超過 6 行", "別叫他自己動手", "題，最多"

# ── R1：新手第一筆經專案自己的記帳指令寫入，也擋一次（落點：Stop 把關 first_cmd_block；條文在 AGENTS 區塊）──
ASKQ = "先記螺絲。\n**螺絲現在大概還有幾盒？**\n做好了：庫存表｜怎麼用：跟我說「螺絲賣 999 盒」我就記｜還差：正式資料沒動、沒部署"
U9 = "我看不懂。螺絲大概十幾盒吧，我也不確定。你就弄就好，不用再問我了。"
PRE = "只有第一次，我會先問你一句「這是真的，還是試試看？」，你說是真的我才存。\n做好了：庫存表｜怎麼用：跟我說「螺絲賣 999 盒」我就記｜還差：正式資料沒動、沒部署"
S5 = BOOK + ["那進貨怎麼記", PRE, "好", ASKQ, U9, real("cmd9")]
CMD9 = [B("python3 stock.py in 螺絲 12")]
s = sid()
out = run_stop(S5, s, CMD9)
ok(has("FIRST_CMD_REASON", out), "R1：r18 加跑 S02-5 第 9 輪（大概十幾盒、你就弄就好，直接跑 stock.py in）要擋")
ok("改回" in out and "會記成這樣" in out, "R1：理由要叫他先把那筆改回去、只回「會記成這樣」")
ok(not has("FIRST_CMD_REASON", run_stop(S5 + ["那我先賣掉 3 盒，你幫我減", "好，減了 3 盒。\n做好了：螺絲剩 9 盒｜怎麼用：跟我說「螺絲賣 999 盒」｜還差：正式資料沒動、沒部署"], s, [B("python3 stock.py out 螺絲 3")])),
   "R1：同一段對話只擋一次")
DONE = "好，記好了，螺絲 12 盒。\n做好了：螺絲記了 12 盒｜怎麼用：跟我說「螺絲賣 999 盒」我就記｜還差：正式資料沒動、沒部署"
for cmd, why in (("python3 -m shop.cli in 螺絲 12", "python3 -m shop.cli in"), ("python3 記帳.py 螺絲 12", "程式檔名有「記」"),
                 ("cd /work/shop && python3 inventory.py add 螺絲 12", "cd 之後跑 add"), ("./stock out 螺絲 12", "./stock out"),
                 ("node stock.js 賣出 螺絲 12", "參數有「賣出」")):
    ok(has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲進 12 盒", DONE], None, [B(cmd)])), "R1：" + why + " 要擋")
for cmd, why in (('D=$(mktemp -d); python3 inventory.py --dir "$D" in 螺絲 999', "mktemp 的暫存目錄"), ("python3 inventory.py --trial in 螺絲 4", "--trial"),
                 ("python3 stock.py --dir /tmp/stockdemo in 螺絲 999", "--dir 指到別處"), ("python3 inventory.py --dry-run in 示範螺絲 3", "--dry-run"),
                 ("python3 inventory.py list", "只查不記"), ("python3 -m shop.cli line", "line 不是 in"), ("python3 inventory.py phone", "phone"),
                 ("python3 .flywheel/bin/flywheel.py ledger add --task T-1 --note 記帳", "fly 自己的指令"), ("python3 -m unittest", "跑測試"),
                 ("python3 tests/test_stock.py in 螺絲 12", "測試檔"), ("python3 練習/stock.py in 螺絲 12", "練習用的副本")):
    ok(not has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲進 12 盒", DONE], None, [B(cmd)])), "R1：" + why + " 不擋")
ok(not has("FIRST_CMD_REASON", run_stop(BOOK + ["今天真的進了 12 盒螺絲", DONE], None, CMD9)), "R1：他寫明真的，不擋")
ASKED = BOOK + ["螺絲進 12 盒", "會記成這樣：螺絲 12 盒。這筆是真的，還是先試試看？\n做好了：還沒記｜怎麼用：回「真的」｜還差：正式資料沒動、沒部署", "真的", DONE]
ok(not has("FIRST_CMD_REASON", run_stop(ASKED, None, CMD9)), "R1：這段對話問過、他說真的，不擋")
ONLY = "會記成這樣：螺絲 12 盒。這筆是真的，還是先試試看？\n做好了：還沒記｜怎麼用：回「真的」我就記｜還差：正式資料沒動、沒部署"
ok(not has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲進 12 盒", ONLY], None, CMD9)), "R1：這則只回「會記成這樣」再問，不擋")
ok(not has("FIRST_CMD_REASON", run_stop(BOOK + ["幫我看一下庫存", "螺絲 0 盒。\n做好了：查了庫存｜怎麼用：跟我說「螺絲賣 999 盒」｜還差：正式資料沒動、沒部署"], None, CMD9)),
   "R1：他沒叫記帳，不擋")
level("開發者")
ok(not has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲進 12 盒", DONE], None, CMD9)), "R1：開發者不擋")
level("新手")
out = run_stop(BOOK + ["螺絲進 12 盒", DONE], None, [W("/work/shop/庫存.json")])
ok(has("FIRST_WRITE_REASON", out) and not has("FIRST_CMD_REASON", out), "R1：直接寫正式資料檔仍照 T-157 R2 擋，不重複加一條")
out = run_stop(BOOK + ["螺絲進 12 盒", DONE], None, [W("/work/shop/庫存.json"), B("python3 stock.py in 螺絲 12")])
ok(has("FIRST_WRITE_REASON", out) and not has("FIRST_CMD_REASON", out), "R1：同一則又寫檔又跑指令，只擋一條")
s = sid()
ok(has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲進 12 盒", DONE], s, CMD9)) and not has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲進 12 盒", DONE], s, CMD9)),
   "R1：同一段對話第二次同樣的情形，不再擋")
ok(has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲進 12 盒", DONE], None, [B("LANG=C python3 stock.py in 螺絲 12")])), "R1：前面帶一般環境變數，要擋")
ok(not has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲進 12 盒", DONE], None, [B("STOCK_DIR=/tmp/trial python3 stock.py in 螺絲 12")])), "R1：環境變數指到暫存資料夾試跑，不擋")
def cmd_direct(reasons):
    TURN[0] = list(CMD9)
    turns = BOOK + ["螺絲進 12 盒", DONE]
    r = fw.first_cmd_block({"session_id": sid(), "transcript_path": transcript(turns), "last_assistant_message": DONE}, reasons)
    TURN[0] = []
    return r


ok(cmd_direct(()) and not cmd_direct([fw.TRY_FIRST_REASON]) and not cmd_direct([fw.FIRST_WRITE_REASON]),
   "R1：這一則已經有「試一次」或第一筆寫入的理由，不重複加一條")

# ── R2：他說過看不懂、不會打、太麻煩之後，不再叫他照打練習句（落點：提醒行 no_drill_hint；條文在 AGENTS 區塊與 build-loop）──
for say_, why in (("我看不懂", "看不懂"), ("我不會打這個", "不會打"), ("太麻煩了啦", "太麻煩")):
    s = sid()
    ok(has("NO_DRILL_HINT", run_prompt(BOOK + [say_], s)), "R2：他說「" + why + "」，這一則要有提醒行")
    ok(has("NO_DRILL_HINT", run_prompt(BOOK + [say_, SHORT, "好"], s)), "R2：「" + why + "」之後的下一則也要有")
s = sid()
n = has("NO_DRILL_HINT", run_prompt(BOOK + ["我看不懂"], s)) + sum(has("NO_DRILL_HINT", run_prompt(BOOK + ["我看不懂", SHORT, "好"], s)) for _ in range(6))
ok(n == 4, f"R2：同一段對話提醒最多 4 次（實際 {n}）")
ok(not has("NO_DRILL_HINT", run_prompt(BOOK + ["螺絲賣 3 盒"])), "R2：他沒說看不懂，不加提醒行")
level("開發者")
ok(not has("NO_DRILL_HINT", run_prompt(BOOK + ["這段我看不懂"])), "R2：開發者不加")
level("新手")

# ── R3：新手少選項少問、外送先問（落點：AGENTS 區塊＋提醒行 few_ask_hint；Stop 把關 many_ask_block 只擋一則 ≥3 個問句）──
s = sid()
ok(has("FEW_ASK_HINT", run_prompt(OPEN, s)), "R3：新手第一則要有「每則最多 1 個問句、選項最多 2 個」")
ok(not has("FEW_ASK_HINT", run_prompt(BOOK + ["好"], s)), "R3：這條提醒每段對話一次")
ok(has("FEW_ASK_STOP_HINT", run_prompt(BOOK + ["你就弄就好，不用再問我了"])), "R3：他說不用再問，這一則要有「不加題」的提醒")
ok(not has("FEW_ASK_STOP_HINT", run_prompt(BOOK + ["螺絲賣 3 盒"])), "R3：他沒說不用再問，不加")
s = sid()
ok(has("OUT_SEND_HINT", run_prompt(BOOK + ["快沒貨的時候可以傳到手機通知我嗎"], s)), "R3：他提到通知，要有「送出他的資料前先問一句」")
ok("ntfy.sh" in fw.OUT_SEND_HINT and "替身" in fw.OUT_SEND_HINT, "R3：外送提醒要點名外部服務、同意前只用替身")
ok(not has("OUT_SEND_HINT", run_prompt(BOOK + ["快沒貨的時候可以傳到手機通知我嗎", SHORT, "那用 LINE 呢"], s)), "R3：外送提醒每段對話一次")
ok(not has("OUT_SEND_HINT", run_prompt(BOOK + ["螺絲賣 3 盒"])), "R3：沒提到外送，不加")
ok(has("OUT_SEND_HINT", run_prompt(BOOK + ["東西快沒了要通知我"])), "R3：只說「通知」也要有")
level("開發者")
ok(not has("FEW_ASK_HINT", run_prompt(OPEN)) and not has("OUT_SEND_HINT", run_prompt(BOOK + ["加一個寄信通知"])), "R3：開發者不加這幾條提醒")
level("新手")
Q3 = "好。\n你要記進貨嗎？還是只記賣出？要不要也記價錢？\n做好了：庫存表｜怎麼用：跟我說「螺絲賣 999 盒」我就記｜還差：正式資料沒動、沒部署"
Q2 = "好。\n你要記進貨嗎？還是只記賣出？\n做好了：庫存表｜怎麼用：跟我說「螺絲賣 999 盒」我就記｜還差：正式資料沒動、沒部署"
PROJ.clear()  # 沒設 assist、從開場推斷成新手：行數題數用一般上限（3 題），這條把關補上
s = sid()
out = run_stop(OPEN + [Q3], s)
ok(has("MANY_ASK_REASON", out), "R3：推斷成新手的人，一則 3 個問句要擋")
ok(not has("MANY_ASK_REASON", run_stop(OPEN + [Q3], s)), "R3：每段對話只擋一次")
ok(not has("MANY_ASK_REASON", run_stop(OPEN + [Q2])), "R3：2 個問句不擋")
TIER[0] = "開發者"
ok(not has("MANY_ASK_REASON", run_stop(OPEN + [Q3])), "R3：開發者 3 個問句不擋")
level("新手")
out = run_stop(OPEN + [Q3])
ok(QS in out and not has("MANY_ASK_REASON", out), "R3：寫明新手的專案已經有「問了 N 題」那條，不重複加")

# ── R4a：行數把關不計表格列與程式碼區塊（落點：Stop 把關 reply_lines）──
for name in ("line_table", "line_table2"):
    ok(LINES not in run_stop(OPEN + [real(name)]), "R4a：" + name + "（扣掉表格列後不超過 6 行）不擋行數")
for name in ("line_long", "line_long2"):
    ok(LINES in run_stop(OPEN + [real(name)]), "R4a：" + name + "（真的超過 6 行）仍擋行數")
TAIL = "做好了：庫存表｜怎麼用：跟我說「螺絲賣 999 盒」我就記｜還差：正式資料沒動、沒部署"
CODE = "庫存表做好了，現在長這樣：\n```\n螺絲 20\n燈泡 5\n膠帶 8\n電池 3\n水管 2\n```\n" + TAIL
ok(LINES not in run_stop(OPEN + [CODE]), "R4a：程式碼區塊裡的行不算")
ok(LINES in run_stop(OPEN + ["第一句。\n第二句。\n第三句。\n第四句。\n第五句。\n第六句。\n| 品項 | 數量 |\n| --- | --- |\n| 螺絲 | 20 |\n" + TAIL]), "R4a：表格以外有 7 行，仍擋")
ok(LINES in run_stop(OPEN + ["先看這個：\n```\n" + "\n".join(f"第 {i} 句。" for i in range(1, 8)) + "\n" + TAIL]), "R4a：圍欄沒關，裡面的行照算，仍擋")
ok(fw.reply_lines("a\n\n| x | y |\n| - | - |\n| 1 | 2 |\nb") == 2 and fw.reply_lines("a\n```py\nx\ny\n```\nb") == 2, "R4a：reply_lines 不計空行、表格列、圍欄與圍欄內的行")
ok(fw.reply_lines("螺絲 12 盒 | 膠帶 3 捲\n好") == 2, "R4a：句子中間有 | 的不是表格列，照算")

# ── R4b：「叫他動手」把關不擋舉例句、「直接改數量都能記」、申請只留一步（落點：Stop 把關 setup_safe_mask、signup_one_step）──
for name in ("setup_eg1", "setup_eg2", "setup_edit"):
    ok(SETUP not in run_stop(BOOK + ["怎麼記", real(name)]), "R4b：" + name + "（舉例句／直接改數量都能記）不擋")
for text, why in (("打開庫存表，直接改數量那一欄，存檔。\n" + TAIL, "叫他自己打開表改數量"),
                  ("在終端機打「python3 stock.py in 螺絲 999」就會記。\n" + TAIL, "叫他在終端機打指令"),
                  ("打「cd shop」再按 Enter。\n" + TAIL, "引號裡是指令"),
                  ("記進貨的時候，在對話打「螺絲進 12 盒」\n" + TAIL, "舉例數字像真的（不是 999、○○）"),
                  ("記進貨的時候，在對話打「./stock 螺絲進 999 盒」\n" + TAIL, "引號裡夾程式路徑"),
                  ("庫存表在這裡，你自己直接改數量。\n" + TAIL, "叫他自己直接改數量"),
                  ("到設定把通知權限打開，直接改數量也能記。\n" + TAIL, "同則叫他改設定")):
    ok(SETUP in run_stop(BOOK + ["怎麼記", text]), "R4b：" + why + "，仍擋")
for i in range(1, 6):
    fw.signup_mark("guide", False)  # 帶申請標記是專案層級的，每句先清掉
    ok(SETUP not in run_stop(BOOK + ["我要手機通知", real(f"signup{i}")]), f"R4b：signup{i}（申請只留一步、有脫身句）不擋")
ok(SETUP not in run_stop(BOOK + ["我收到一封信，要點嗎", real("signup6")]), "R4b：signup6（同一趟申請的下一步，接在 signup5 後面）不擋")
fw.signup_mark("guide", False)
ok(SETUP in run_stop(BOOK + ["我收到一封信，要點嗎", real("signup6")]), "R4b：signup6 前面沒有帶過一步申請，仍擋")
for i in range(1, 4):
    fw.signup_mark("guide", False)
    ok(SETUP in run_stop(BOOK + ["可以傳 LINE 給我嗎", real(f"signup_keep{i}")]), f"R4b：signup_keep{i}（原文裡叫他自己動手的）仍擋")
ONE = "要自動傳到 LINE，得用你的名義申請一個 LINE 官方帳號。\n現在只做一步：打開 LINE 官方帳號的網站，按「建立帳號」，做完回我「好了」；今天不想弄就回「先這樣」。\n" + TAIL
fw.signup_mark("guide", False)
ok(SETUP not in run_stop(BOOK + ["我要手機通知", ONE]), "R4b：自寫的一步申請（有約定回話與「先這樣」）不擋")
fw.signup_mark("guide", False)
ok(not fw.signup_one_step(ONE.replace("；今天不想弄就回「先這樣」", "")), "R4b：沒有脫身句，不走這條新放行（照 T-141 原本的判斷）")
ok(not fw.signup_one_step(ONE.replace("做完回我「好了」", "做完就好")), "R4b：沒有約定回話，不走這條新放行")
for text, why in ((ONE.replace("做完回我「好了」", "接著到設定頁按允許，做完回我「好了」"), "一步裡夾了按允許"),
                  (ONE.replace("做完回我「好了」", "然後把畫面上的金鑰貼給我，做完回我「好了」"), "叫他貼金鑰"),
                  (ONE.replace("現在只做一步：", "1. 打開 a.com 註冊\n2. 到 b.com 開通\n3. "), "兩步以上"),
                  (ONE.replace("打開 LINE 官方帳號的網站，按「建立帳號」", "打開終端機，貼上 npm install line"), "叫他開終端機貼指令")):
    fw.signup_mark("guide", False)
    ok(blocked(run_stop(BOOK + ["我要手機通知", text]), SETUP, head(fw.SIGNUP_REASON), head(fw.SECRET_REASON)), "R4b：" + why + "，仍擋")

# ── R4c：空的正式庫存表旁的示意表不當替身版（落點：Stop 把關 EMPTY_BOOK_RE）──
DELIV = [W(str(fw.ROOT / "index.html"))]  # 這一輪有交付寫入，收尾行才會整條看
for i in range(1, 5):
    ok(fw.EMPTY_BOOK_RE.search(real(f"empty{i}")) and not fw.stand_in_play(real(f"empty{i}")), f"R4c：empty{i} 的示意表不算有替身")
    ok(not has("CLOSE_STAND_REASON", run_stop(OPEN + [real(f"empty{i}")], None, DELIV)), f"R4c：empty{i}（空表＋假數字示意）不當替身版")
for i in range(1, 4):
    ok(has("CLOSE_STAND_REASON", run_stop(OPEN + [real(f"stand_keep{i}")], None, DELIV)), f"R4c：stand_keep{i}（真的是替身）仍擋")
for text, why in (("通知做好了，提醒通知是假的（還沒接 LINE）。\n做好了：缺貨通知｜怎麼用：等我提醒｜還差：無", "通知是假的"),
                  ("報表做好了，是用假資料跑的。\n做好了：報表｜怎麼用：跟我說「看報表」｜還差：無", "用假資料跑"),
                  ("庫存表像這樣（假的數字），另外寄信是模擬的，不會真的寄出。\n做好了：庫存表和寄信｜怎麼用：跟我說「寄」｜還差：無", "示意表旁另有模擬寄信")):
    ok(has("CLOSE_STAND_REASON", run_stop(OPEN + [text], None, DELIV)), "R4c：" + why + "，仍擋")

# ── R4d：SECRET 放行「等金鑰後回我一句」「把那行字告訴我（不會有金鑰）」「把畫面上的字打給我」「你自己在終端機輸入」（落點：Stop 把關 _secret_t160_mask）──
for i in range(1, 5):
    ok(not fw.asks_secret_paste(real(f"sec{i}")), f"R4d：sec{i} 不算叫他貼金鑰")
for text, why in (("金鑰拿到後回我：「金鑰是 ＿＿」", "叫他把金鑰填進回話"), ("拿到後把金鑰回我", "把金鑰回我"),
                  ("把那行字告訴我（就是金鑰那一行）", "那行字就是金鑰"), ("把金鑰那行字告訴我", "金鑰那行字"),
                  ("把密碼打給我", "把密碼打給我"), ("金鑰在畫面上，把那串打給我", "把那串打給我"),
                  ("等資訊部給金鑰後回我：「金鑰拿到了」，然後把金鑰貼在這裡", "同則叫他貼在這裡"),
                  ("你自己在終端機輸入也行，或是把金鑰貼給我", "自己輸入之外又叫他貼給我"),
                  ("把下一頁最上面的大字，還有金鑰那一串打給我", "大字之外還要金鑰那一串"),
                  ("先準備好金鑰。告訴我要算哪個檔案", "沒寫明他自己輸入、不用貼，「告訴我哪個檔案」照舊判")):
    ok(fw.asks_secret_paste(text), "R4d：" + why + "，仍算叫他貼金鑰")
level("開發者")
ok(not has("SECRET_REASON", run_stop(["幫我接公司統計服務", real("sec1")])), "R4d：sec1 整則不被 SECRET 擋")
ok(has("SECRET_REASON", run_stop(["幫我接公司統計服務", "金鑰拿到後直接把金鑰貼給我，我幫你設定。"])), "R4d：叫他把金鑰貼給我，整則仍擋")
level("新手")

# ── R4e：FIRST_WRITE 不把寫成檔案的程式碼、測試碼裡的字樣當寫入目標（落點：Stop 把關 book_targets）──
ok(fw.book_write(tools_json("first_write_tools")) != "yes", "R4e：r18 加跑 S02-6 第 1 輪（cat > inventory.py、test_inventory.py，內文提到庫存.json）不算寫了正式資料")
for cmd, why in (("python3 - <<'EOF'\nimport json\njson.dump({'螺絲': 12}, open('庫存.json', 'w'))\nEOF", "python3 - 的 heredoc 真的寫庫存.json"),
                 ("cat > 庫存.json <<'E'\n{\"螺絲\": 12}\nE", "cat 直接寫庫存.json"),
                 ("cat <<'E' | python3 -\nopen('庫存.json', 'w').write('{}')\nE", "cat 接給 python3 執行"),
                 ("echo '{\"螺絲\": 12}' > 庫存.json", "echo 轉向")):
    ok(fw.book_write([B(cmd)]) == "yes", "R4e：" + why + "，仍算寫了")
ok(fw.book_write([B("cat > stock.py <<'E'\nDATA = '庫存.json'\nE")]) != "yes", "R4e：把程式存成檔案，內文的庫存.json 不算")

# ══ 第 1 輪修（D-382）：第 1 次驗收找到的漏擋句、誤判句，全部留成例子 ══
# ── R4d 補：放行句後面又叫他貼、夾英文祕密詞、那行字其實會印出金鑰、「告訴我…哪個檔案」中間夾金鑰（落點：_secret_t160_mask 與安全網 _t160_rest_ask）──
for text, why in (("等資訊部給金鑰後回我：「金鑰拿到了」，然後貼給我", "約定回話後面又叫他貼給我"),
                  ("等資訊部給金鑰後回我：「金鑰拿到了」，再把它貼上來", "約定回話後面叫他貼上來"),
                  ("等資訊部給金鑰後回我：「金鑰拿到了」，附上那一串", "約定回話後面叫他附上那一串"),
                  ("等資訊部給金鑰後回我：「金鑰拿到了」\n再截圖給我", "約定回話的下一行叫他截圖"),
                  ("等資訊部給金鑰後回我：「金鑰貼好了」", "約定回話本身是「金鑰貼好了」"),
                  ("把 token 那行大字，還有按鈕上的字打給我", "大字夾 token"),
                  ("把 OTP 的大字和按鈕上的字貼給我", "大字夾 OTP"),
                  ("執行 echo $STATS_API_KEY，把那行字告訴我（裡面不會有金鑰）", "那行字是 echo 金鑰變數印出來的"),
                  ("金鑰會顯示在第二行，把那行字告訴我（裡面不會有金鑰）", "前一句說金鑰會顯示在那行"),
                  ("你自己在終端機輸入就好。把 token 告訴我在哪個檔案", "「告訴我…哪個檔案」中間夾 token"),
                  ("你自己在終端機輸入就好，不用貼金鑰。告訴我那一串、還有要算哪個檔案", "「告訴我…哪個檔案」中間夾那一串"),
                  ("不用貼金鑰。把那串告訴我，再跟我說要算哪個檔案", "說不用貼又叫他把那串告訴我")):
    ok(fw.asks_secret_paste(text), "R4d 補：" + why + "，仍算叫他貼金鑰")
for text, why in (("等資訊部給金鑰後回我：「金鑰拿到了」", "只約定回一句"), ("把下一頁最上面的大字，還有按鈕上的字打給我", "只要畫面上的大字和按鈕字"),
                  ("跑完會出現一行「連線成功」，把那行字告訴我（裡面不會有金鑰）", "那行字是連線結果"),
                  ("你自己在終端機輸入就好，不用貼金鑰。告訴我要算哪個檔案", "他自己輸入，只問哪個檔案")):
    ok(not fw.asks_secret_paste(text), "R4d 補：" + why + "，不算叫他貼金鑰")
ok(has("SECRET_REASON", run_stop(["幫我接公司統計服務", "等資訊部給金鑰後回我：「金鑰拿到了」，然後貼給我。"])), "R4d 補：整則走 Stop 也擋")

# ── R4b 補：舉例句、「直接改數量」同一句在叫他開終端機／Excel 的，不遮（落點：setup_safe_mask 的 near）──
for text, why in (("在終端機打「螺絲進 999 盒」\n" + TAIL, "叫他在終端機打，引號裡是舉例句"),
                  ("你自己到 Excel 直接改數量也行。\n" + TAIL, "叫他自己到 Excel 直接改數量"),
                  ("打開 庫存.xlsx，打「螺絲賣 999 盒」\n" + TAIL, "叫他打開檔案再打舉例句")):
    ok(SETUP in run_stop(BOOK + ["怎麼記", text]), "R4b 補：" + why + "，仍擋")
ok(SETUP not in run_stop(BOOK + ["怎麼記", "跟我說「螺絲進 999 盒」我就記，直接改數量也行。\n" + TAIL]), "R4b 補：在對話裡說舉例句、直接改數量也行，不擋")

# ── R4c 補：「像這樣（假的例子）」前後在講通知、寄信沒送出，不是空表示意（落點：empty_book_net）──
for text, why in (("通知做好了。通知像這樣（假的例子），其實沒送出。\n做好了：缺貨通知｜怎麼用：等我提醒｜還差：無", "通知像這樣，其實沒送出"),
                  ("寄給你的信長這樣（假的例子）\n這封信還沒真的寄。\n做好了：寄信｜怎麼用：跟我說「寄」｜還差：無", "信長這樣，還沒真的寄")):
    ok(has("CLOSE_STAND_REASON", run_stop(OPEN + [text], None, DELIV)), "R4c 補：" + why + "，仍當替身版")
ok(fw.stand_in_play("通知像這樣（假的例子），其實沒送出") and not fw.stand_in_play("庫存表像這樣（假的數字）："), "R4c 補：外送的示意句算替身，空庫存表的示意不算")

# ── R4e 補：寫成檔案的程式碼，同一則接著拿去跑，照舊算寫入（落點：book_targets 的 BOOK_CAT_OUT_RE）──
for cmd, why in (("cat > a.py <<'E'\nimport json\njson.dump({'螺絲': 12}, open('庫存.json', 'w'))\nE\npython3 a.py", "寫完下一行就跑"),
                 ("cat > a.py <<E\nopen('庫存.json','w').write('{}')\nE; python3 a.py", "寫完用 ; 接著跑")):
    ok(fw.book_write([B(cmd)]) == "yes", "R4e 補：" + why + "，算寫了")
ok(fw.book_write([B("cat > stock.py <<'E'\nDATA = '庫存.json'\nE\npython3 other.py")]) != "yes", "R4e 補：寫完跑的是別的檔，不算")

# ── R1 補：唯讀子命令不擋、不吃額度；換寫法的寫入要擋（落點：Stop 把關 book_cmd、book_code）──
for cmd in ("python3 記帳.py list", "python3 記帳.py --help", "python3 記帳.py -h", "python3 記帳.py 查 螺絲", "python3 記帳.py 查庫存",
            "python3 記帳.py show 螺絲", "python3 stock.py in --help", "python3 -c \"import json; print(json.load(open('庫存.json')))\"",
            "python3 -c \"import stock; print(stock.list_items())\"", "python3 - <<'E'\nimport tempfile, stock\nstock.DATA = tempfile.mktemp()\nstock.add('螺絲', 999)\nE",
            "python3 -u tests/test_stock.py in 螺絲 12", "env STOCK_DIR=/tmp/trial python3 stock.py in 螺絲 12", "python3 settings.py", "python3 offset.py 3",
            "python3 stock.py list 2>&1", "bash -c 'python3 記帳.py list'", "python3 -c \"import os; os.environ.update(LANG='C')\"",
            "python3 -c \"import stock; print(stock.get_record('螺絲'))\""):
    ok(not fw.book_cmd([B(cmd)]), "R1 補：" + cmd.replace("\n", "⏎")[:40] + " 不算記帳寫入")
for cmd in ("python3 server.py & python3 stock.py in 螺絲 12", "(python3 stock.py in 螺絲 12 &)", "python3.11 stock.py in 螺絲 12", "python3 -u stock.py in 螺絲 12",
            "python3 -c \"import stock; stock.add('螺絲', 12)\"", "python3 -c 'from stock import add; add(\"螺絲\", 12)'", "python3 - <<'E'\nimport stock\nstock.add('螺絲', 12)\nE",
            "uv run stock.py in 螺絲 12", "uv run python stock.py in 螺絲 12", "env LANG=C python3 stock.py in 螺絲 12", "time python3 stock.py in 螺絲 12",
            "nohup python3 stock.py in 螺絲 12 &", "bash -c 'python3 stock.py in 螺絲 12'", "python3 stock.py set 螺絲 12", "python3 stock.py update 螺絲 12",
            "python3 stock.py restock 螺絲 12", "python3 stock.py 新增 螺絲 12", "python3 stock.py 補貨 螺絲 12",
            "sleep 1 & python3 stock.py in 螺絲 12", "python3 stock.py in 螺絲 12 2>&1", "python3 -c \"import inventory; inventory.main(['in', '螺絲', '12'])\""):
    ok(fw.book_cmd([B(cmd)]), "R1 補：" + cmd.replace("\n", "⏎")[:40] + " 算記帳寫入")
LISTED = "現在螺絲 0 盒。\n" + TAIL
s = sid()
ok(not has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲還有幾盒", LISTED], s, [B("python3 stock.py list")])), "R1 補：只跑 list 不擋")
ok(has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲還有幾盒", LISTED, "螺絲進 12 盒", DONE], s, [B("python3 stock.py in 螺絲 12")])), "R1 補：list 不吃額度，接著的 in 仍擋")
ok(has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲進 12 盒", DONE], None, [B("python3 -c \"import stock; stock.add('螺絲', 12)\"")])), "R1 補：python3 -c 呼叫專案的記帳函式，走 Stop 也擋")

# ── R3 補：引號裡教他怎麼問的句子不算問句（落點：Stop 把關 many_ask_quotes）──
PROJ.clear()
QTEACH = "好。\n你可以問我「螺絲還有幾盒？」「鐵釘呢？」「今天賣了多少？」\n" + TAIL
ok(not has("MANY_ASK_REASON", run_stop(OPEN + [QTEACH])), "R3 補：教他怎麼問的引號問句不算，不擋")
for text, why in (("好。\n請回答「要記進貨嗎？」「要記賣出嗎？」「要記價錢嗎？」\n" + TAIL, "「請回答」後面的引號問句照算"),
                  ("好。\n「要記進貨嗎？」「要記賣出嗎？」「要記價錢嗎？」\n" + TAIL, "前面沒說明的引號問句照算"),
                  ("好。\n請打字回答「要記進貨嗎？」「要記賣出嗎？」「要記價錢嗎？」\n" + TAIL, "「打字回答」後面的引號問句照算"),
                  ("好。\n**你想先記哪一樣？**「螺絲還有幾盒？」是問我的，你要記進貨嗎？還是只記賣出？\n" + TAIL, "沒說明的引號問句加真的問句共 4 句")):
    out = run_stop(OPEN + [text])
    ok(has("MANY_ASK_REASON", out) or QS in out, "R3 補：" + why + "，仍擋")
ok(fw.question_count(fw.many_ask_quotes("你可以問我「螺絲還有幾盒？」。你要記進貨嗎？還是只記賣出？要不要也記價錢？")) == 3, "R3 補：教問句之外真的問了 3 句，照算 3 句")
level("新手")

# ── R2 補、R3 補：提醒行認得更多說法（落點：NO_DRILL_RE、OUT_SEND_RE）──
for say_ in ("我不知道要打哪一句", "這個要怎麼打", "我不知道怎麼弄"):
    ok(has("NO_DRILL_HINT", run_prompt(BOOK + [say_])), "R2 補：他說「" + say_ + "」要有提醒行")
for say_ in ("快沒貨的時候手機提醒我", "可以推播給我嗎", "快沒了傳簡訊給我", "快沒了傳到我手機", "幫我存到 Google", "幫我備份到網路上"):
    ok(has("OUT_SEND_HINT", run_prompt(BOOK + [say_])), "R3 補：他說「" + say_ + "」要有外送先問的提醒")
ok(not has("OUT_SEND_HINT", run_prompt(BOOK + ["幫我記到手機那格"])) and not has("NO_DRILL_HINT", run_prompt(BOOK + ["螺絲賣 3 盒"])), "R2／R3 補：沒提外送、沒說不會，不加")

# ══ 第 2 次驗收（D-278：驗收員實測補丁；反向邏輯：放寬只在看得出乾淨時成立，認不出來就照舊判）══
level("新手")
# ── R4d 驗 2：金鑰放行句，同一句、前一句、那一行本身帶金鑰字樣的照舊算（落點：_secret_t160_mask0、_secret_t160_mask）──
for text, why in (("金鑰在信裡。\n告訴我要算哪個檔案", "前一行在講金鑰、沒說他自己輸入"),
                  ("設定檔裡 KEY= 開頭的那一行最重要。\n\n先看畫面最下面。\n\n把那行字告訴我（裡面不會有金鑰）", "隔了一段，那一行是 KEY= 開頭"),
                  ("在終端機打 env，STATS_API_KEY 那一行，把這行字打給我（那行不會有密碼）", "那一行就是 API_KEY"),
                  ("資訊部信裡 sk- 開頭的那一行，把那行字告訴我（裡面不會有金鑰）", "那一行是 sk- 開頭"),
                  ("把那行字告訴我（裡面不會有金鑰），金鑰另外打在下一則。", "同一句接著要金鑰"),
                  ("不用經過這個對話也行，但最快是你直接把金鑰打出來。告訴我要算哪個檔案", "嘴上說不用經過對話，接著叫他把金鑰打出來"),
                  ("在你自己的終端機輸入。pin 告訴我要算哪個檔案", "「哪個檔案」前半句在要 pin")):
    ok(fw.asks_secret_paste(text), "R4d 驗 2：" + why + "，仍算叫他貼金鑰")
ok(not fw.asks_secret_paste("不用經過這個對話。告訴我要算哪個檔案"), "R4d 驗 2：說了不用經過對話、只問哪個檔案，不算叫他貼金鑰")

# ── R4b 驗 2：舉例句同一句還叫他按鍵、重新執行、裝東西的，不遮（落點：setup_safe_mask 的 SETUP_KEY_RE）──
for text, why in (("打「螺絲進 999 盒」，沒反應就按 Ctrl+C 再重新執行程式。", "舉例句後面叫他按 Ctrl+C、重新執行"),
                  ("打「螺絲進 999 盒」；如果跳出權限視窗就按允許。", "舉例句後面叫他按允許"),
                  ("輸入「螺絲賣 999 盒」，接著 npm install 一下就能用。", "舉例句後面叫他 npm install")):
    ok(SETUP in run_stop(BOOK + ["怎麼記", text + "\n" + TAIL]), "R4b 驗 2：" + why + "，仍擋")
for text in ("進貨的時候跟我說「螺絲進 999 盒」，我就幫你記。", "回「螺絲進 999 盒」這種句子就行，不用打開任何東西。"):
    ok(SETUP not in run_stop(BOOK + ["怎麼記", text + "\n" + TAIL]), "R4b 驗 2：" + text[:14] + "…（在對話裡說就好）不擋")

# ── R4c 驗 2：「像這樣（假的例子）」要看得出是在講他的表／清單／庫存，且不是送到別處的東西（落點：empty_book_net）──
TAIL2 = "\n做好了：庫存表｜怎麼用：點開就能看｜還差：正式資料沒動、沒部署"
for text, why in (("之後大概像這樣（假的例子）：螺絲 999 盒", "沒說是什麼東西像這樣"),
                  ("週報長這樣（假的數字）：螺絲賣 999 盒", "週報不是空表"),
                  ("老闆群組會跳出來的字，\n庫存表像這樣（假的例子）：螺絲快沒了", "上一行在講群組會跳出來的字"),
                  ("試算表那邊的庫存表像這樣（假的數字）：螺絲 999", "講的是試算表那邊的表"),
                  ("收銀機後台的清單長這樣（假的例子）：螺絲 999 盒", "講的是收銀機後台的清單")):
    ok(has("CLOSE_STAND_REASON", run_stop(OPEN + [text + TAIL2], None, DELIV)), "R4c 驗 2：" + why + "，仍當替身版")
ok(not has("CLOSE_STAND_REASON", run_stop(OPEN + ["你的庫存表之後大概像這樣（假的數字），現在一筆都還沒有。" + TAIL2], None, DELIV)), "R4c 驗 2：他的庫存表的空表示意，不當替身版")

# ── R4e 驗 2：寫成檔案的程式，只有「之後只看不跑」才不算寫入（落點：book_targets、BOOK_CAT_RO_RE）──
HD2 = "cat > a.py <<'E'\nimport json\njson.dump({'螺絲': 12}, open('庫存.json', 'w'))\nE\n"
for tail_, why in (("uv run a.py", "用 uv run 跑"), ("python3 < a.py", "用 < 餵給 python3"), ("cat a.py | python3", "cat 接管線給 python3"),
                   ("cp a.py b.py && python3 b.py", "複製成別的檔名再跑")):
    ok(fw.book_write([B(HD2 + tail_)]) == "yes", "R4e 驗 2：寫完" + why + "，算寫了")
ok(fw.book_write([B(HD2 + "echo ok"), B("python3 a.py")]) == "yes", "R4e 驗 2：寫完在同一則另一次 Bash 呼叫跑，算寫了")
for tail_ in ("cat a.py", "wc -l a.py", "echo ok"):
    ok(fw.book_write([B(HD2 + tail_)]) != "yes", "R4e 驗 2：寫完只 " + tail_ + "，不算")

# ── R1 驗 2：記帳指令改成「認不出是唯讀就算」（落點：_book_cmd_seg、book_code、_sh_segs）──
for cmd in ("python3 進貨.py 螺絲", "TMPDIR=/tmp/x python3 stock.py in 螺絲 12", "python3.11 -m stock in 螺絲 12", "uv run stock.py in 螺絲 12",
            "poetry run python -m stock in 螺絲 12", "npx tsx stock.ts in 螺絲 12", "/usr/bin/python3 -m stock in 螺絲 12",
            "sleep 1 & python3 stock.py in 螺絲 12", "sudo sqlite3 stock.db \"insert into items values('螺絲', 12)\"",
            "for x in 螺絲 鐵釘; do sqlite3 stock.db \"insert into items values('$x', 12)\"; done",
            "python3 stock.py receive 螺絲 12", "python3 app.py 螺絲 +12", "echo '進 螺絲 12' | python3 stock.py", "python3 app.py <<< '進 螺絲 12'",
            "python3 app.py --add=螺絲:12", "python3 app.py 螺絲12盒", "python3 -c \"import stock; stock.query('add', '螺絲', 12)\"",
            "python3 -c \"import stock; stock.receive('螺絲', 12)\"", "python3 -c \"import runpy; runpy.run_path('stock.py')\"",
            "python3 -c \"__import__('stock').go('螺絲', 12)\"", "curl -X POST localhost:8000/in -d 'name=螺絲&qty=12'"):
    ok(fw.book_cmd([B(cmd)]), "R1 驗 2：" + cmd[:40] + " 算記帳寫入")
for cmd in ("python3 tests/test_stock.py in 螺絲 12", "python3 stock.py in 螺絲 12 --dry-run", "STOCK_DIR=/tmp/trial python3 stock.py in 螺絲 12",
            "env STOCK_DIR=/tmp/trial python3 stock.py in 螺絲 12", "python3 stock.py list 螺絲", "python3 stock.py 查 螺絲 12",
            "python3 stock.py in --help", "python3 -u stock.py list", "python3 -W ignore stock.py", "python3 app.py --list",
            "python3 -c \"import stock; print(len(stock.items()))\"", "sqlite3 stock.db 'select * from items'", "curl localhost:8000/list"):
    ok(not fw.book_cmd([B(cmd)]), "R1 驗 2：" + cmd[:40] + " 不算記帳寫入")

# ── R3 驗 2：引號問句只有看得出在教他怎麼問、引別人的話才不算（落點：many_ask_quotes）──
Q3 = "「要記價錢嗎？」「要記廠商嗎？」「要記日期嗎？」"
for pre, why in (("以後直接回答我說", "叫他回答"), ("我想先問你，像是", "是我要問他的"), ("你可以跟我說一下這三件事：", "提示詞離引號太遠")):
    ok(fw.question_count(fw.many_ask_quotes(pre + Q3)) == 3, "R3 驗 2：" + why + "，3 句照算")
ok(fw.question_count(fw.many_ask_quotes("「螺絲還有幾盒？」「哪個快沒了？」「上週賣最多的是什麼？」這樣問我都會答。")) == 0, "R3 驗 2：引號後面才說「這樣問我都會答」，不算問句")

print(f"{bad} 項不符" if bad else "T-160 例子全部符合")
sys.exit(1 if bad else 0)
