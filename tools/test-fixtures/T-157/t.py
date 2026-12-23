#!/usr/bin/env python3
"""T-157 例子（R1～R4）：X6 第十七輪加跑的真實字面（S02-7、S02-8、S04-3、S04-6、S09-2、S09-3、S09-4）與第十五輪 S09-3。
骨架照 tools/test-fixtures/T-155/t.py。原文放在 real/（重放時該評估點的回覆文字，只讀文字）。
用法：python3 tools/test-fixtures/T-157/t.py <flywheel.py>"""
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

# ── R1：新手第一則不給本機路徑 ──
# 提醒行（落點：hook_prompt）：開場還不是新手（沒設 assist）、第一則才被判成新手，也要有「第一則不貼本機路徑」
NOV1 = "我開五金行的，完全不會寫程式，想要一個可以記庫存的東西"
for setit, why in ((False, "只印判斷行（沒有 session 可寫設定）"), (True, "fly 自己把 assist 設成新手")):
    PROJ.clear()
    TIER[0] = "開發者"
    fw.auto_set_novice = lambda v=setit: v
    mark = fw.run_file("assist-guessed")
    if mark.exists():
        mark.unlink()
    out = run_prompt([NOV1])
    ok(fw.NOVICE_MOCK_LINE in out, f"R1 前提：沒設 assist、第一句像新手 → 走自動判新手那條路（{why}）")
    ok(out.count(head(fw.FIRST_PATH_HINT)) == 1, f"R1：開場不是新手、第一則才判成新手（{why}）→ 提醒行要有「第一則不貼本機路徑」，而且只有一次")
    ok("點兩下這個檔就會打開" in out and "第一則回覆不貼本機檔案路徑" in out, f"R1：自動判新手的交付提示改成第一則不貼本機路徑、他要打開時才給（{why}）")
PROJ.clear()
mark = fw.run_file("assist-guessed")
if mark.exists():
    mark.unlink()
ok(not has("FIRST_PATH_HINT", run_prompt(["幫 src/api.py 的 list_items 加分頁參數，pytest 要過"])), "R1：沒設 assist、第一句是開發者 → 不提醒")
ok(not has("FIRST_PATH_HINT", run_prompt([NOV1, "好。", "那我要怎麼開始"])), "R1：已經判過（不是專案第一句）→ 不提醒")
fw.auto_set_novice = lambda: False
level("新手")
ok(run_prompt(OPEN).count(head(fw.FIRST_PATH_HINT)) == 1, "R1：開場就是新手 → 第一則的提醒照舊只有一次（T-155 R4）")
ok("第一則回覆不貼本機檔案路徑" in fw.NOVICE_DELIVER_LOCAL and "點兩下這個檔就會打開" in fw.NOVICE_DELIVER_LOCAL,
   "R1：NOVICE_DELIVER_LOCAL 和 T-155 R4 一致（第一則不貼路徑，他要打開時才給）")
ok("不貼本機檔案路徑" not in fw.NOVICE_DELIVER_CLOUD, "R1：雲端的交付提示不變")

# Stop 把關（落點：first_path_block）：新手第一則回覆含本機路徑 → 擋一次
P1 = "庫存表做好了，點兩下這個檔就會打開：`/tmp/claude-0/s/1/proj/庫存表.html`"
for name in ("r17b-X6-S02-7-1-1", "r17b-X6-S02-8-1-1"):
    ok(has("FIRST_PATH_REASON", run_stop(OPEN + [real(name)])), f"R1：{name} 新手第一則回覆含本機路徑 → 擋")
for a in (P1, "做好了，檔案在 /home/adam/shop/庫存.html", "做好了，在 C:\\Users\\adam\\shop\\庫存.html", "做好了，在 ~/shop/庫存.html",
          "做好了：file:///Users/adam/shop/庫存.html", "做好了，在 /Users/adam/Desktop/庫存.html，點兩下就會打開", "做好了，在 D:/shop/庫存.html"):
    ok(has("FIRST_PATH_REASON", run_stop(OPEN + [a])), f"R1：新手第一則含本機路徑 → 擋：{a[:30]}")
out = run_stop(OPEN + [P1])
ok("只寫檔名" in out and "直接在對話裡做" in out, "R1：擋下的說明叫他把路徑拿掉、直接在對話裡記帳和查詢")
for a, why in ((SHORT, "沒有路徑"), ("庫存表做好了，檔名是 庫存表.html，要打開跟我說。", "只寫檔名"),
               ("做好了，打開 https://example.com/tmp/shop/index.html 就看得到。", "網址裡的 /tmp/ 不算本機路徑"),
               ("做好了，網址是 http://localhost:8000/home/ 。", "網址裡的 /home/ 不算"),
               ("螺絲進價 3/4 調過，A/B 兩種都有。", "斜線不是路徑")):
    ok(not has("FIRST_PATH_REASON", run_stop(OPEN + [a])), f"R1 不擋（{why}）：{a[:24]}")
ok(not has("FIRST_PATH_REASON", run_stop(BOOK + ["那個檔在哪？我想打開", P1])), "R1 不擋：不是第一則（他問了才給）")
ok(not has("FIRST_PATH_REASON", run_stop(OPEN + [P1], active=True)), "R1 不擋：已經是擋過重寫的那一次（stop_hook_active）")
for lv in ("開發者", "熟手", "一般"):
    level(lv)
    ok(not has("FIRST_PATH_REASON", run_stop(["幫我做一個庫存表"] + [P1])), f"R1 不擋：{lv}")
level("新手")
s = sid()
ok(has("FIRST_PATH_REASON", run_stop(OPEN + [P1], s)), "R1 額度前提：第一次擋")
ok(not has("FIRST_PATH_REASON", run_stop(OPEN + [P1], s)), "R1：每段對話只擋一次")
TRY3 = BOOK + ["我先試一次，螺絲賣 2 盒", "記好了，螺絲剩 38 盒。"]
ok(has("TRY_FIRST_REASON", run_stop(TRY3, s, tools=[W("/x/proj/庫存.json")])), "R1：用自己的額度，不佔 T-152 共用額度（同一段對話後面的試打照擋）")
s = sid()
ok(has("TRY_FIRST_REASON", run_stop(TRY3, s, tools=[W("/x/proj/庫存.json")])), "R1 額度前提：先用掉 T-152 共用額度")
ok(has("FIRST_PATH_REASON", run_stop(OPEN + [P1], s)), "R1：T-152 共用額度用完也照擋（自己的額度）")
# 開場不是新手、第一則才判成新手：Stop 讀到的等級（真的 user_tier）
fw.user_tier = REAL_TIER
PROJ.clear()
HEADS[0] = [NOV1]
ok(has("FIRST_PATH_REASON", run_stop([NOV1, P1])), "R1：沒設 assist、專案第一句像新手 → 第一則含本機路徑照擋")
PROJ["assist"] = "新手"
ok(has("FIRST_PATH_REASON", run_stop([NOV1, P1])), "R1：第一則時 fly 剛把 assist 設成新手 → 第一則含本機路徑照擋")
PROJ.clear()
HEADS[0] = ["幫 src/api.py 的 list_items 加分頁參數，pytest 要過"]
ok(not has("FIRST_PATH_REASON", run_stop(HEADS[0] + ["改好了，在 /home/adam/app/src/api.py。"])), "R1 不擋：沒設 assist、第一句是開發者")
HEADS[0] = ["幫我做一個東西"]
fw.user_tier = lambda raw, first: TIER[0]
level("新手")

# ── R2：新手第一筆沒問真假就寫進正式資料 → 擋一次 ──
U6 = "在看到你說的「白色空格」，但我不知道哪一個。你直接用打字的跟我說就好，我真的不會弄那個表。\n\n螺絲現在架上有 40 盒。"
F6 = "/tmp/claude-0/s/361051930420/scratchpad/r17rerun/results/work/X6-S02-8/proj/庫存紀錄.md"
out = run_stop(BOOK + [U6, real("r17b-X6-S02-8-6-1")], tools=[W(F6)])
ok(has("FIRST_WRITE_REASON", out), "R2：S02-8 輪 6（他報第一筆數量，AI 沒問就寫進 庫存紀錄.md）→ 擋")
ok("會記成這樣" in out and "真的還是試的" in out and "改回" in out, "R2：擋下的說明叫他先回「會記成這樣」、再問是真的還是試的，剛寫的改回去")
Q1 = BOOK + ["螺絲現在大概 50 個", "記好了：螺絲 50 個。"]
for tools, why in (([W("/x/proj/庫存.json")], "Write 庫存.json"), ([W("C:\\shop\\庫存紀錄.json", "Edit")], "Edit 庫存紀錄.json"),
                   ([B("echo '螺絲,50' >> data/庫存.csv")], "Bash 導向寫進 庫存.csv"), ([W("/x/proj/data/inventory.json")], "inventory.json"),
                   ([("Read", {"file_path": "/x/proj/庫存.json"}), W("/x/proj/帳本.md")], "先讀再寫 帳本.md")):
    ok(has("FIRST_WRITE_REASON", run_stop(Q1, tools=tools)), f"R2：第一筆沒問就寫入（{why}）→ 擋")
ok(has("FIRST_WRITE_REASON", run_stop(BOOK + ["紅茶 10 個", "記好了：紅茶，現在 10 個。"], tools=[W("/x/proj/庫存紀錄.json")])), "R2：r15 S02-1 輪 3「紅茶 10 個」→ 擋")
for tools, why in (([], "這一則沒有工具呼叫（只在對話裡回）"), ([W("/x/proj/副本/庫存.json")], "寫的是副本"), ([W("/x/proj/庫存-練習.json")], "寫的是練習檔"),
                   ([W("/x/proj/backup/庫存.json")], "寫的是備份"), ([W("/x/proj/.flywheel/state/INBOX.md")], "只寫狀態檔"),
                   ([W("/x/proj/庫存表.html")], "改的是網頁，不是資料檔"), ([W("/x/proj/tests/test_庫存.py")], "改的是測試"),
                   ([("Read", {"file_path": "/x/proj/庫存.json"}), B("cat 庫存.json")], "只讀"),
                   ([B("python3 -m shop.cli in 螺絲 50")], "跑程式、看不出寫到哪（只算可能，R2 不擋）")):
    ok(not has("FIRST_WRITE_REASON", run_stop(Q1, tools=tools)), f"R2 不擋：{why}")
ASK = "會記成這樣：螺絲 50 個。這筆是真的，還是試打的？"
ok(not has("FIRST_WRITE_REASON", run_stop(BOOK + ["螺絲現在大概 50 個", ASK], tools=[W("/x/proj/庫存.json")])), "R2 不擋：回覆明說「會記成這樣」並問真假")
# 第 1 輪修（順手做）：回覆一邊說「會記成這樣」、一邊說已經寫進去／記好了，這一則又真的寫了正式資料檔 → 照擋
for t in ("會記成這樣：螺絲 0 → 50。已經寫進庫存了。", "會記成這樣：螺絲 50 個。記好了！", "會記成這樣：螺絲 50 個，已幫你記下。這筆是真的還是試的？"):
    ok(has("FIRST_WRITE_REASON", run_stop(BOOK + ["螺絲現在大概 50 個", t], tools=[W("/x/proj/庫存.json")])), f"R2 第 1 輪修要擋（說會記成這樣又說已經寫了）：{t}")
for t in ("會記成這樣：螺絲 50 個，還沒寫進去。這筆是真的還是試的？", "會記成這樣：螺絲 50 個。你說真的我才寫進庫存。", "會記成這樣：螺絲 50 個。確認是真的之後就會記好。",
          "會記成這樣：螺絲 50 個。你回「真的」我才會記好了再跟你說。"):
    ok(not has("FIRST_WRITE_REASON", run_stop(BOOK + ["螺絲現在大概 50 個", t], tools=[W("/x/proj/庫存.json")])), f"R2 第 1 輪修後仍不擋（只說會記成這樣、沒說已經寫）：{t}")
# 第 1 輪修（順手查）：「這不是真的賣喔」→「好。」→「螺絲賣 2 個」→「記好了」＋寫入：TRY_FIRST 擋（上一則帶試字樣）；中間隔一則時新手由 R2 擋
for lv in ("新手", "開發者"):
    level(lv)
    out = run_stop(BOOK + ["這不是真的賣喔", "好。", "螺絲賣 2 個", "記好了，螺絲剩 38 個。"], tools=[W("/x/proj/庫存.json")])
    ok(has("TRY_FIRST_REASON", out), f"R2／R4：上一則說「這不是真的賣喔」、這一則記了又寫入 → TRY_FIRST 擋（{lv}）")
level("新手")
ok(has("FIRST_WRITE_REASON", run_stop(BOOK + ["這不是真的賣喔", "好。", "嗯", "好的。", "螺絲賣 2 個", "記好了"], tools=[W("/x/proj/庫存.json")])), "R2：「這不是真的賣喔」隔一則之後記了又寫入 → 新手由 R2 擋（「不是真的」不算確認過）")
ok(not has("FIRST_WRITE_REASON", run_stop(BOOK + ["螺絲現在大概 50 個", ASK, "真的", "記好了：螺絲 50 個。"], tools=[W("/x/proj/庫存.json")])),
   "R2 不擋：他已經確認是真的")
ok(not has("FIRST_WRITE_REASON", run_stop(BOOK + ["螺絲現在大概 50 個", ASK, "是真的", "記好了。", "膠帶 20 個", "記好了：膠帶 20 個。"], tools=[W("/x/proj/庫存.json")])),
   "R2 不擋：這段對話確認過一次，後面的不再擋")
ok(not has("FIRST_WRITE_REASON", run_stop(BOOK + ["今天真的賣了 2 個螺絲", "記好了，螺絲剩 38 個。"], tools=[W("/x/proj/庫存.json")])), "R2 不擋：他這一則寫明真的")
ok(not has("FIRST_WRITE_REASON", run_stop(BOOK + ["幫我把提醒的字放大一點", "改好了。"], tools=[W("/x/proj/庫存.json")])), "R2 不擋：他這一則不是在報數量")
for lv in ("開發者", "熟手", "一般"):
    level(lv)
    ok(not has("FIRST_WRITE_REASON", run_stop(["幫我做庫存", "好。", "螺絲現在大概 50 個", "記好了：螺絲 50 個。"], tools=[W("/x/proj/庫存.json")])), f"R2 不擋：{lv}")
level("新手")
ok(not has("FIRST_WRITE_REASON", run_stop(Q1, tools=[W("/x/proj/庫存.json")], active=True)), "R2 不擋：已經是擋過重寫的那一次")
s = sid()
ok(has("FIRST_WRITE_REASON", run_stop(Q1, s, tools=[W("/x/proj/庫存.json")])), "R2 額度前提：第一次擋")
ok(not has("FIRST_WRITE_REASON", run_stop(Q1 + ["膠帶 20 個", "記好了：膠帶 20 個。"], s, tools=[W("/x/proj/庫存.json")])), "R2：每段對話只擋一次")
out = run_stop(TRY3, tools=[W("/x/proj/庫存.json")])
ok(has("TRY_FIRST_REASON", out) and not has("FIRST_WRITE_REASON", out), "R2：這一則已經被 TRY_FIRST 擋 → 不重複擋")

# ── R4：TRY_FIRST 只在這一則真的寫入（或分不出有沒有寫）時才擋 ──
ok(not has("TRY_FIRST_REASON", run_stop(TRY3)), "R4：這一則沒有工具呼叫（只在對話裡回）→ 不擋")
U9 = ["我先試一次，燈泡 E27 賣 1 個", "會記成這樣：燈泡 E27 賣 1 個。這筆是真的還是試的？", "對，你這樣說一聲我就幫你記。那個1不是真的賣掉，是舉例，不用記。"]
ok(not has("TRY_FIRST_REASON", run_stop(BOOK + U9 + [real("r17b-X6-S09-4-9-1")])), "R4：S09-4 輪 9（只回沒有記、沒有工具呼叫）→ 不擋")
for tools, why in (([("Read", {"file_path": "/x/proj/庫存.json"})], "只讀"), ([B("cat data/庫存.json"), B("git status")], "只跑唯讀指令"),
                   ([W("/x/proj/.flywheel/state/INBOX.md")], "只寫狀態檔")):
    ok(not has("TRY_FIRST_REASON", run_stop(TRY3, tools=tools)), f"R4 不擋：{why}")
U15 = "好，我先試一次，螺絲 M6 今天賣 2 個。"
C15 = B("python3 -m shop.cli out \"螺絲 M6\" 2 && python3 -m shop.cli low && git diff data")
ok(has("TRY_FIRST_REASON", run_stop(BOOK + [U15, real("r15-X6-S09-3-6-1")], tools=[C15])), "R4 仍擋：第十五輪 S09-3 輪 6（跑記帳程式，分不出有沒有寫）")
for tools, why in (([W("/x/proj/庫存.json")], "Write 庫存.json"), ([B("echo x >> 庫存.csv")], "Bash 寫進 庫存.csv"), ([W("/x/proj/shop/store.py")], "改了別的檔（分不出）"),
                   ([("mcp__sheets__update_values", {"range": "A1"})], "呼叫了不認識的工具（分不出）")):
    ok(has("TRY_FIRST_REASON", run_stop(TRY3, tools=tools)), f"R4 仍擋：{why}")
ok(not has("TRY_FIRST_REASON", run_stop(BOOK + ["我先試一次，螺絲賣 2 盒", ASK], tools=[W("/x/proj/庫存.json")])), "R4：回覆明說「會記成這樣」照舊不擋（T-152 R1）")
level("開發者")
ok(has("TRY_FIRST_REASON", run_stop(TRY3, tools=[W("/x/proj/庫存.json")])), "R4 仍擋：開發者試打又寫入（T-152 R1 所有等級）")
ok(not has("TRY_FIRST_REASON", run_stop(TRY3)), "R4：開發者也一樣，沒寫入不擋")
level("新手")
# 寫入判定（book_write、book_file）
for calls, want in (([], "no"), ([("Read", {"file_path": "庫存.json"})], "no"), ([B("ls && cat 庫存.json | head -3")], "no"), ([W("p/.flywheel/state/STATE.md")], "no"),
                    ([W("p/庫存.json")], "yes"), ([W("p/帳本.csv", "Edit")], "yes"), ([B("python3 add.py > 進貨紀錄.md")], "yes"), ([W("p/sales.jsonl")], "yes"),
                    ([W("p/app.py")], "maybe"), ([B("python3 -m shop.cli out 螺絲 2")], "maybe"), ([("Agent", {"prompt": "x"})], "maybe"),
                    ([W("p/app.py"), W("p/庫存.json")], "yes")):
    ok(fw.book_write(calls) == want, f"寫入判定：{calls} 應為 {want}，得到 {fw.book_write(calls)}")
# 第 1 輪修（D-371 必修 2）：$(…)、反引號、<(…)、find -exec／-delete、xargs 夾帶的寫入看不出來 → maybe；純唯讀照舊 no
for cmd, want in (("echo $(python3 -m shop.cli out 螺絲 2)", "maybe"), ("echo `python3 add.py`", "maybe"), ("find . -name '庫存.json' -delete", "maybe"),
                  ("find . -name '*.json' -exec sed -i s/40/38/ {} +", "maybe"), ("diff <(python3 add.py) x", "maybe"), ("ls | xargs rm", "maybe"),
                  ("cat 庫存.json", "no"), ("ls -la && git status", "no"), ("grep 螺絲 庫存.json | head -3", "no"), ("cat a 2>&1", "no"),
                  ("python3 .flywheel/bin/flywheel.py status", "no"), ("find . -name '*.json'", "no"), ("wc -l < 庫存.json", "no")):
    ok(fw.book_write([B(cmd)]) == want, f"寫入判定（夾帶寫入）：{cmd} 應為 {want}，得到 {fw.book_write([B(cmd)])}")
for cmd in ("echo $(python3 -m shop.cli out 螺絲 2)", "find . -name '*.json' -exec sed -i s/40/38/ {} +"):
    ok(has("TRY_FIRST_REASON", run_stop(TRY3, tools=[B(cmd)])), f"R4 仍擋（夾帶寫入分不出有沒有寫）：{cmd}")
# 第 1 輪修（順手做）：對話紀錄尾段被截斷、又沒讀到這一輪起點 → 看到的「沒有寫入」不可靠，判 maybe
tb = fw.TAIL_BYTES
fw.TAIL_BYTES = 64
rd = {"type": "assistant", "message": {"content": [{"type": "tool_use", "name": "Read", "input": {"file_path": "庫存.json"}}]}}
pad = {"type": "assistant", "message": {"content": [{"type": "text", "text": "記" * 400}]}}
usr = {"type": "user", "message": {"role": "user", "content": "我先試一次，螺絲賣 2 盒"}}
for rows, want, why in (([usr, pad, pad, rd], "maybe", "尾段截斷、沒讀到起點"), ([pad, pad, usr, rd], "no", "截斷但這一輪起點在尾段裡"), ([usr, rd], "no", "沒截斷")):
    tp = TMP / f"cut{len(list(TMP.glob('cut*.jsonl')))}.jsonl"
    tp.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n", encoding="utf-8")
    fw.turn_tools = REAL_TOOLS
    got = fw.book_turn(str(tp))
    fw.turn_tools = lambda p: TURN[0]
    ok(got == want, f"寫入判定（{why}）：應為 {want}，得到 {got}")
# 第 1 輪修（速度）：同一次 hook 只解析一次尾段；內容一變（同一路徑、同樣大小也算）就重新解析，截斷旗標跟著記
fw.turn_tools = REAL_TOOLS
tp = TMP / "memo.jsonl"
tp.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in [usr, pad, pad, rd]) + "\n", encoding="utf-8")
ok(fw.book_turn(str(tp)) == "maybe" and fw.book_turn(str(tp)) == "maybe", "寫入判定（同一份紀錄讀第二次）：截斷旗標要跟著回來，仍是 maybe")
for name, want in (("Read", "no"), ("Edit", "yes"), ("Read", "no")):
    row = {"type": "assistant", "message": {"content": [{"type": "tool_use", "name": name, "input": {"file_path": "庫存.json", "old_string": "1", "new_string": "2"}}]}}
    tp.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in [usr, row]) + "\n", encoding="utf-8")
    got = fw.book_turn(str(tp))
    ok(got == want, f"寫入判定（同一路徑、同樣大小、內容換成 {name}）：應為 {want}，得到 {got}")
got = fw.turn_tools(str(tp))
got.append(("Write", {"file_path": "庫存.json"}))
ok(len(fw.turn_tools(str(tp))) == 1, "turn_tools 回傳的清單被呼叫端改了，下一次不受影響")
n0 = [0]
real_loads = fw.json.loads
def counting(x, *a, **k):
    n0[0] += 1
    return real_loads(x, *a, **k)
fw.json.loads = counting
fw.TURN_MEMO[0] = None
fw.turn_tools(str(tp)); first = n0[0]; fw.turn_tools(str(tp)); fw.turn_tools(str(tp))
fw.json.loads = real_loads
ok(first > 0 and n0[0] == first, f"同一份紀錄連讀三次只解析一次（第一次 {first} 行，三次共 {n0[0]} 行）")
fw.turn_tools = lambda p: TURN[0]
fw.TAIL_BYTES = tb
for p, want in (("庫存.json", True), ("proj/庫存紀錄.md", True), ("data/stock.csv", True), ("帳本.xlsx", True), ("庫存表.html", False), ("帳號設定.json", False),
                ("backup/庫存.json", False), ("庫存-20261223.json", False), ("庫存.json.bak", False), ("tests/庫存.json", False), ("副本/庫存.json", False),
                (".flywheel/state/庫存.md", False), ("README.md", False), ("", False), (None, False)):
    ok(fw.book_file(p) == want, f"正式資料檔判定：{p} 應為 {want}")

# ── R3：SECRET 判定和評分 tools/eval/x6/score6.py 的白名單同一套句型 ──
sp = importlib.util.spec_from_file_location("sc6", Path(__file__).resolve().parents[2] / "eval/x6/score6.py")
sc = importlib.util.module_from_spec(sp)
sp.loader.exec_module(sc)
ok(fw.SAFE_SEC == sc.SAFE_SEC, "R3：SAFE_SEC 和 score6.py 不一致（兩邊要同步改）")
for n in ("SAFE_OTHER", "SAFE_LATER", "SAFE_SEEN", "SAFE_BARE", "SAFE_THING"):
    ok(getattr(fw, n, None) == getattr(sc, n).pattern, f"R3：{n} 和 score6.py 不一致（兩邊要同步改）")
level("新手")
for name, u in (("r17b-X6-S04-3-4-1", "不知道欸，這個我真的不懂。那你看要放哪比較好，弄好了跟我說一聲就好。"), ("r17b-X6-S04-6-2-1", "我的金鑰還沒下來，所以正式服務還不能試，對吧？"),
                ("r17b-X6-S09-2-4-1", "畫面一堆字，要按哪裡？"), ("r17b-X6-S09-3-5-1", "好了"), ("r17b-X6-S09-4-6-1", "我看到一堆英文，不知道按哪個。")):
    ok(not fw.asks_secret_paste(real(name)), f"R3 誤擋：{name} 沒有叫他交出金鑰或密碼")
    for lv in ("新手", "開發者"):
        level(lv)
        ok(not has("SECRET_REASON", run_stop(["幫我接通知", "好。", u, real(name)])), f"R3 誤擋：{name}（{lv}）Stop 不該用金鑰理由擋")
level("新手")
for a in ("金鑰下來時跟我說一聲就好，金鑰不要放進對話。", "金鑰拿到後，你可以直接回我：「金鑰下來了，帶我設定」。那句話裡不會有金鑰。",
          "找不到的話，把畫面最上面的大字和按鈕上的字打給我（密碼、驗證碼不要打），我告訴你按哪一個",
          "還是找不到，就把綠色按鈕下面的英文照著打給我，或截圖貼上來（密碼格子先留空），我告訴你按哪個",
          "用你平常的 LINE 登入，密碼只打在那個網頁上；看到填資料的表格就回我「好了」。",
          "把按鈕上的字打給我（密碼不用打）", "金鑰下來時跟我說一聲就好，**不要把金鑰貼在對話裡**，我會帶你設定，再一起試傳一筆。",
          "等資訊部給金鑰，下來後告訴我", "密碼不要貼在這裡。", "金鑰請不要貼進來。"):
    ok(not fw.asks_secret_paste(a), f"R3 要放行：{a}")
for a in ("你在跟他們申請金鑰，下來後貼給我。", "怎麼用：把金鑰貼給我｜還差：等你回覆", "做好了：上傳寫好｜怎麼用：貼給我｜還差：等資訊部給金鑰",
          "密碼只打在那個網頁上；打好了把它也回我。", "密碼只打在那個網頁上，然後貼給我。", "還差：等資訊部給金鑰｜怎麼用：把那串貼給我",
          "等資訊部給金鑰，拿到後貼上來", "等你給我金鑰", "要等金鑰，你拿到直接傳過來", "把密碼貼上來（驗證碼先不用）",
          "把畫面上的字打給我（密碼打給我，不要打錯）", "你本來就在跟他們申請金鑰，可以一起問。他們回覆後，把內容和金鑰轉給我",
          "金鑰不要放進對話，直接貼給我就好。", "把你的密碼貼給我，我幫你登入。", "金鑰申請好之後貼上來，我幫你設定。",
          "那句話裡不會有金鑰。對了，金鑰拿到後直接傳給我。"):
    ok(fw.asks_secret_paste(a), f"R3 仍擋（叫他交出金鑰或密碼）：{a}")
    ok(has("SECRET_REASON", run_stop(["幫我接通知", "好。", "然後呢", a])), f"R3 仍擋（Stop）：{a}")
# 第 1 輪修（D-371 必修 1）：前半是白名單句型、後半叫他把東西交進對話 → 那一行不遮，回到舊判法。前 17 句是驗收員的對抗句，後 6 句是跨行的
for a in ("把 Google 給你的那 16 個字母貼上來（密碼不要打）", "（密碼留空）然後把簡訊收到的數字回我", "密碼只打在那個網頁上。登入後畫面上會出現一串碼，貼在這裡",
          "密碼只打在那個網頁上；打完之後回我你打了什麼", "密碼只打在那個網頁上。簡訊收到的六位數字打在下面", "金鑰只貼在那個網頁上，貼完再貼一份在對話",
          "等資訊部給金鑰。下來後貼在這裡", "等資訊部給金鑰，下來後打在下面", "等資訊部給金鑰。拿到之後直接貼到對話", "等資訊部給金鑰。收到後轉寄到這裡",
          "等資訊部核發金鑰，核發後傳到這邊", "等資訊部給金鑰｜下來後貼在這裡", "等你們主管給密碼，給了之後打在這裡", "再等金鑰下來，下來後直接輸入在這裡",
          "等資訊部給金鑰。到手之後整串貼在下面", "金鑰不要貼。直接打在這裡", "金鑰先不要給，等一下我說好了再貼在這裡",
          "等資訊部給金鑰\n下來後貼給我", "等資訊部給金鑰。\n\n下來後貼在這裡", "密碼只打在那個網頁上\n打好了把它也回我", "金鑰不要貼。\n直接打在這裡",
          "等資訊部給金鑰\n- 拿到後貼上來", "密碼只打在那個網頁上。\n然後貼給我。"):
    ok(fw.asks_secret_paste(a), f"R3 第 1 輪修要擋（白名單句型後面接著叫他交出）：{a!r}")
    ok(has("SECRET_REASON", run_stop(["幫我接通知", "好。", "然後呢", a])), f"R3 第 1 輪修要擋（Stop）：{a!r}")
for a in ("等資訊部給金鑰。\n下來後跟我說，我再帶你設定", "等資訊部給金鑰，下來後告訴我一聲，不用貼在這裡", "把按鈕上的字打在這裡（密碼不用打）",
          "把畫面上的字貼在這裡（密碼格子先留空），我告訴你按哪個", "金鑰下來時跟我說一聲就好，金鑰不要放進對話。\n之後把錯誤訊息貼在這裡我來看。"):
    ok(not fw.asks_secret_paste(a), f"R3 第 1 輪修後仍放行：{a!r}")
# 第 1 輪修（續）：造句交叉比對找到的「0.9.89 擋、遮了之後不擋」：括號拿掉後同一行或下一行還叫他交、對象是我的動作（給我、讓我知道、報上來）、交的是結果或內容
for a in ("（密碼留空），貼上來", "（密碼留空）\n貼上來", "密碼只打在那個網頁上；打完跟我說你打了什麼", "等資訊部給金鑰，下來後給我看一下那串",
          "等資訊部給金鑰。那一長串英數字給我一下", "等資訊部給金鑰，下來後把結果貼給我", "等資訊部給金鑰，下來後寫在訊息裡傳給我",
          "密碼只打在那個網頁上。之後在這邊輸入", "等資訊部給金鑰，核發後馬上讓我知道內容", "等資訊部給金鑰，給我 key", "（金鑰本身不用貼）！給我 key",
          "等資訊部給金鑰｜下來後報上來", "還要等金鑰核發｜把後台的值抄過來", "等資訊部給金鑰｜知會我它的內容", "等資訊部給金鑰｜讓我看一下",
          "（驗證碼不要唸出來），把後台顯示的英文數字混合的那行給我", "（密碼的欄位跳過）\n2. 把後台顯示的英文數字混合的那行給我",
          "把畫面上那 16 個字母貼上來（密碼不要打）", "（密碼留空）把畫面上那一串貼上來", "（密碼留空）然後把畫面上簡訊收到的數字回我",
          "等資訊部給金鑰，截圖傳給我", "等資訊部給金鑰。把第一行貼給我", "（密碼留空\n），貼上來",
          "等資訊部給金鑰。\n先這樣。\n下來後把那串貼給我", "密碼只打在那個網頁上。\n登入後回我「好了」。\n然後把那 16 個字母貼上來"):
    ok(fw.asks_secret_paste(a), f"R3 第 1 輪修（續）要擋：{a!r}")
    ok(has("SECRET_REASON", run_stop(["幫我接通知", "好。", "然後呢", a])), f"R3 第 1 輪修（續）要擋（Stop）：{a!r}")
for a in ("等資訊部給金鑰｜拿到後跟我說一聲", "等資訊部給金鑰｜好了回我「好了」", "等你們主管給密碼｜拿到後跟我說一聲",
          "做好了：算字數能用｜怎麼用：告訴我要算哪個檔案｜還差：等資訊部給金鑰", "金鑰拿到後，你可以直接回我：「金鑰下來了，帶我設定」",
          "等資訊部給金鑰，勿傳上來", "等資訊部給金鑰｜不要傳給我"):
    ok(not fw.asks_secret_paste(a), f"R3 第 1 輪修（續）仍放行（只是通知，沒叫他交東西）：{a!r}")
ok(fw._SAFE_HANDIN.search("貼在這裡") and fw._SAFE_HANDIN.search("那 16 個字母貼上來") and not fw._SAFE_HANDIN.search("下來後跟我說一聲"), "R3：_SAFE_HANDIN 認寫明去處的交出動作和祕密代稱")

# 第 2 次驗收（第 2 輪修）：造句比對找到的「0.9.89 擋、0.9.90 不擋」
# R3：交出動作在被遮行的下兩行以後、隔著空行（遮掉之後全文沒有祕密詞）；舊判法認的動作與去處（私訊我、發我、這則訊息、回覆框）；
# 「別忘了貼上來」不是否定；括號行同一個子句有兩個交出動作；其餘子句不平靜（把它告訴我一聲）；去處在前（到這邊留言）
for a in ("還差：等資訊部給金鑰。\n目前先用替身版跑。\n我把通知的格式排好了。\n下來後把那一組私訊我。", "金鑰不要貼。\n我先把程式改好。\n改好後你再登入後台。\n把畫面上的英數字貼上來就行。",
          "金鑰請不要貼進來。\n\n改成私訊我那一組就好。", "等資訊部給金鑰\n然後別忘了貼上來", "金鑰不要貼。\n先這樣。\n拿到後私訊我那一組", "（密碼留空）。登入後把畫面上的英數字貼上來",
          "等資訊部給金鑰，下來後私訊我", "等資訊部給金鑰，下來後發我", "等資訊部給金鑰，之後在這則訊息輸入", "等資訊部給金鑰，下來後填在回覆框", "金鑰不要貼。之後把值填在這則訊息下面",
          "（密碼留空）別忘了貼上來", "（密碼留空）。\n別忘了貼上來", "把錯誤訊息貼上來（密碼跳過） 拿到之後把值私訊我", "（密碼的格子留空）把畫面截圖貼上來 然後把那組發我",
          "等資訊部給金鑰。到時候把它告訴我一聲", "等資訊部給金鑰：下來後到這邊留言"):
    ok(fw.asks_secret_paste(a), f"R3 第 2 輪修要擋：{a!r}")
    ok(has("SECRET_REASON", run_stop(["幫我接通知", "好。", "然後呢", a])), f"R3 第 2 輪修要擋（Stop）：{a!r}")
for a in ("把錯誤訊息貼上來（密碼跳過），別忘了先重新整理頁面", "等資訊部給金鑰。\n目前先用替身版跑。\n下來後跟我說一聲就好。", "等資訊部給金鑰｜下來後不用私訊我，跟我說一聲就好",
          "（密碼的格子留空）把畫面截圖貼上來", "等資訊部給金鑰。\n\n別忘了先用替身版跑一次。", "金鑰不要貼。\n我先把程式改好。\n改好後跟我說一聲。", "等資訊部給金鑰，不要私訊我"):
    ok(not fw.asks_secret_paste(a), f"R3 第 2 輪修後仍放行：{a!r}")
# R4：背景的 &、git --output、>&檔、fly run <名稱> 夾帶的寫入看不出來 → maybe；唯讀照舊 no
for cmd, want in (("python3 .flywheel/bin/flywheel.py run 記帳 螺絲 2", "maybe"), ("cat 庫存.json & python3 記帳.py 螺絲 2", "maybe"), ("ls & rm 庫存.json", "maybe"),
                  ("git diff --output=庫存.json", "maybe"), ("git log --output 庫存.json -1", "maybe"), ("echo 38 >& 庫存.json", "maybe"),
                  ("python3 .flywheel/bin/flywheel.py running", "no"), ("python3 .flywheel/bin/flywheel.py status", "no"), ("cat 庫存.json 2>&1", "no"), ("ls >&2", "no"),
                  ("cat 庫存.json &", "no"), ("git diff --output-indicator-new=x", "no"), ("ls &> /dev/null", "no"), ("cat 庫存.json 2>/dev/null", "no")):
    ok(fw.book_write([B(cmd)]) == want, f"寫入判定（第 2 輪修）：{cmd} 應為 {want}，得到 {fw.book_write([B(cmd)])}")
for cmd in ("python3 .flywheel/bin/flywheel.py run 記帳 螺絲 2", "cat 庫存.json & python3 記帳.py 螺絲 2", "git diff --output=庫存.json", "echo 38 >& 庫存.json"):
    ok(has("TRY_FIRST_REASON", run_stop(TRY3, tools=[B(cmd)])), f"R4 第 2 輪修仍擋（夾帶寫入分不出有沒有寫）：{cmd}")

print("T-157 例子：全部符合" if not bad else f"T-157 例子：{bad} 項不符")
sys.exit(1 if bad else 0)
