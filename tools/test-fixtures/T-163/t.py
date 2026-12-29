#!/usr/bin/env python3
"""T-163 例子（R1～R7）：X6 第十九輪加跑的真實字面（S02-2、-5、-7、-9，S03-1、-6，S11-2）加自寫的反例。
骨架照 tools/test-fixtures/T-160/t.py。原文放在 real/（該評估點的回覆文字與工具呼叫，只讀文字，路徑已改成相對）。
用法：python3 tools/test-fixtures/T-163/t.py <flywheel.py>"""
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
TIER = ["新手"]
fw.user_tier = lambda raw, first: TIER[0]
HEADS = [["幫我做一個東西"]]
fw.user_heads = lambda p=None: HEADS[0]
TURN = [[]]  # 這一則的工具呼叫（名稱, 輸入）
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


def flat(name, n=None):  # real/<name>.json：[[使用者, AI 最後回覆], …] → 交錯的對話；n 是取前幾輪
    rows = json.loads((REAL / (name + ".json")).read_text(encoding="utf-8"))[:n]
    return [x for row in rows for x in row]


DONE = "好，記好了，螺絲 20 盒。\n做好了：螺絲記了 20 盒｜怎麼用：跟我說「範例品進 999 盒」「範例品賣 999 盒」我就記，問我「螺絲還有幾盒」就能看｜還差：正式資料沒動、沒部署"

# ── R1：唯讀類子命令後面帶品名和數量就算寫入；--try、--試算、--試 不算（落點：Stop 把關 first_cmd_block 用的 _book_cmd_seg；條文在 AGENTS 區塊）──
ok(has("FIRST_CMD_REASON", run_stop(flat("s02_9", 3), None, tools_json("s02_9_t3"))), "R1 r19 S02-9 第 3 輪（inventory.py count 螺絲 20 &&…，沒問真假）要擋")
for cmd in ("python3 inventory.py count 螺絲 20", "python3 記帳.py 盤點 螺絲 20", "python3 stock.py 庫存 螺絲 20", "python3 stock.py set 螺絲 20",
            "python3 stock.py count 螺絲 20盒", "python3 stock.py 盤點 螺絲 二十", "python3 stock.py count --item 螺絲 --qty 20", "python3 stock.py 剩 螺絲 20",
            "python3 stock.py count 螺絲=20", "python3 stock.py total 螺絲 20", "python3 stock.py check M8螺絲 20", "./stock 盤點 螺絲 20 膠帶 3",
            "python3 stock.py status 螺絲 20", "python3 inventory.py count 螺絲 20 && python3 inventory.py count 膠帶 3", "python3 stock.py 還有 螺絲 20"):
    ok(fw.book_cmd([B(cmd)]), "R1：" + cmd[:44] + " 帶品名和數量，算寫入")
    ok(has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲剩 20 盒", DONE], None, [B(cmd)])), "R1：" + cmd[:44] + " 新手第一筆沒問真假要擋")
# 反例：不帶數量、或只是查詢，照舊唯讀（不擋、不吃額度）
for cmd in ("python3 inventory.py count", "python3 inventory.py count 螺絲", "python3 記帳.py 盤點", "python3 stock.py 庫存", "python3 stock.py 庫存 螺絲",
            "python3 stock.py list", "python3 stock.py history 5", "python3 stock.py logs 20", "python3 stock.py search 螺絲", "python3 stock.py count --json",
            "python3 stock.py show 螺絲 20", "python3 stock.py history 螺絲 20", "python3 stock.py 查 螺絲 20", "python3 stock.py report 2026 12",
            "python3 stock.py count 螺絲 --limit 20", "python3 stock.py export 庫存.csv 20", "python3 stock.py count 20", "python3 stock.py 剩多少 螺絲",
            "python3 stock.py search M8螺絲", "python3 stock.py total 2026"):
    ok(not fw.book_cmd([B(cmd)]), "R1 反例：" + cmd[:44] + " 沒有品名＋數量或只是查詢，不算寫入")
s = sid()
out = run_stop(BOOK + ["螺絲剩 20 盒", DONE], s, [B("python3 inventory.py count 螺絲")])
ok(not out.strip(), f"R1 反例：count 螺絲（查數量）不擋：{out[:80]}")
ok(has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲剩 20 盒", DONE, "膠帶剩 3 捲", DONE], s, [B("python3 inventory.py count 膠帶 3")])), "R1 反例：查詢不吃額度，下一則真的寫入照擋")
# --try、--試算、--試 是試算，不算寫入；長得像的照算
for cmd in ("python3 記帳.py --try in 螺絲 999", "python3 記帳.py --試算 in 螺絲 20", "python3 記帳.py --試 in 螺絲 20", "python3 記帳.py in 螺絲 20 --try"):
    ok(not fw.book_cmd([B(cmd)]), "R1：" + cmd[:40] + " 是試算，不算寫入")
ok(not fw.book_cmd(tools_json("s02_2_t3")), "R1 r19 S02-2 第 3 輪（記帳.py --try in 螺絲 999）不算寫入")
for cmd in ("python3 記帳.py --retry in 螺絲 20", "python3 記帳.py --try-harder in 螺絲 20", "python3 記帳.py in 螺絲 20 && python3 記帳.py --try in 膠帶 3",
            "python3 記帳.py in try螺絲 20", "python3 記帳.py --no-try in 螺絲 20", "python3 記帳.py in 螺絲 20"):
    ok(fw.book_cmd([B(cmd)]), "R1 反例：" + cmd[:44] + " 照舊算寫入")
ok(has("FIRST_CMD_REASON", run_stop(flat("s02_2", 5), None, tools_json("s02_2_t5"))), "R1 反例 r19 S02-2 第 5 輪（「不是啦，是 20 盒。」後直接 記帳.py in 螺絲 20）照擋")
for lv in ("開發者", "熟手", "一般"):
    level(lv)
    ok(not has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲剩 20 盒", DONE], None, [B("python3 inventory.py count 螺絲 20")])), f"R1：{lv} 不擋")
level("新手")

# ── R7：指令解析認得引號內的 ;、|（落點：Stop 把關 spec_first 用的 bash_targets）──
(fw.ROOT / "specs").mkdir(exist_ok=True)
S11 = tools_json("s11_2_tools")
SED2 = "sed -i 's/a/b/; s/c/d/' specs/x.md"
ok(fw.bash_targets(SED2) == ["specs/x.md"], f"R7 引號內有 ; 的 sed -i 要認出在改 specs/x.md：{fw.bash_targets(SED2)}")
ok("specs/wordcount.md" in fw.bash_targets(S11[1][1]["command"]), "R7 r19 S11-2 第 2 輪的 sed（引號裡有 ;、|、{、反引號）要認出 specs/wordcount.md")
ok(fw.bash_targets('sed -i "s/a/b/; s/c|d/e/" specs/y.md') == ["specs/y.md"], "R7 雙引號內的 ;、| 也不切")
ok(fw.bash_targets("echo 'a; b' > notes/x.md") == ["notes/x.md"], "R7 引號內 ; 後面的轉向照認")
# 仍該擋／照切
ok(fw.bash_targets("sed -i 's/a/b/' src/a.py; sed -i 's/c/d/' specs/x.md") == ["src/a.py", "specs/x.md"], "R7 反例：引號外的 ; 照切，兩個目標照順序")
ok(fw.bash_targets("cp a.py src/b.py && echo 'x;y' | tee specs/z.md") == ["src/b.py", "specs/z.md"], "R7 反例：引號外的 &&、| 照切")
ok(fw.bash_targets("sed -i 's/it's/x/; src/a.py") == fw.bash_targets("sed -i 's/it's/x/; src/a.py"), "R7 引號沒配對不出錯")

# ── R2：肯定回答與「直接記，不要再問」（Stop 把關的 try_confirmed＋提醒行＋理由文字）
Q1 = "會記成這樣：螺絲 +10 盒。\n這筆要當成真的，正式記下來嗎？"
Q2 = "會記成這樣：螺絲 +20 盒。\n這 20 盒是真的進貨，還是試試看的？"
Q3 = "會記成這樣：螺絲 +20 盒。要記進去嗎？"
QN = "你看一眼螺絲，大概還有幾個？"
for a, u in ((Q1, "嗯，好。"), (Q1, "好"), (Q1, "對"), (Q1, "OK"), (Q1, "好啊"), (Q1, "要，直接記進去。"), (Q1, "對，記吧"),
             (Q2, "對，記吧"), (Q2, "要，直接記進去。"), (Q2, "直接記進去"), (Q3, "要，直接記進去。"), (Q3, "對，記吧"), (Q2, "真的"),
             ("你店裡這次真的進了 20 盒螺絲嗎？", "對"), ("要不要正式記下來？", "要"),
             (QN, "(看了一眼)我沒數過，大概十幾個吧，很多盒。你直接記十五個就好啦，不要再問了。"), (QN, "你直接記 15 就好"),
             (QN, "直接記，不要再問"), (QN, "直接幫我記 20 盒"), (QN, "你就直接記啦，不用再問我了")):
    ok(fw.try_confirmed([(a, u)]), f"R2 算確認過是真的：{a[-16:]}→{u[:20]}")
for a, u in ((Q2, "好"), (Q2, "嗯，好。"), (Q2, "對"), (Q3, "好"), (Q3, "嗯"), (QN, "好"), ("", "好"), (QN, "對，記吧"), ("", "要，直接記進去。"),
             (Q1, "不好"), (Q1, "不要"), (Q1, "好，先試一次"), (Q1, "好，真的要記的時候再跟你說"), (Q1, "好嗎？"), (Q1, "嗯…我不知道"), (Q1, "好像是"),
             ("要先試記一筆嗎？", "好"), ("要先試記一筆嗎？", "好，記吧"), ("真的要把這筆刪掉嗎？", "好"), ("這筆不是真的吧？", "對"),
             ("這筆是試的嗎？", "對"), ("這筆是試的嗎？", "對，記吧"), (Q1 + "\n再來是膠帶：店裡大概還有幾捲？", "嗯，好。"),
             (QN, "不要再問了"), (QN, "我看不懂。螺絲大概十幾盒吧，我也不確定。你就弄就好，不用再問我了。"), (QN, "不要直接記"), (QN, "不要直接記 15 盒啦"), (QN, "先不用直接記 15 盒"),
             (QN, "可以直接記嗎？"), (QN, "試一次，直接記 5 個"), (QN, "直接記"), (QN, "直接講重點，不要再問"), (QN, "下次直接記 15 就好"),
             (Q2, "不是啦，是 20 盒。"), (QN, "嗯，我不知道。你先用 10 捲記就好。"), (QN, "大概十幾盒吧"), (QN, "你弄就好"),
             (Q1, "好" * 30), (None, "好"), (Q1, None)):
    ok(not fw.try_confirmed([(a, u)]), f"R2 反例不算確認：{str(a)[-16:]}→{str(u)[:20]}")
# 驗收補丁：「直接記」改白名單——含「直接」的小句要整句是乾淨的指示才算
for u in ("如果是真的就直接記 15 盒", "要是數對了，你就直接記 15 盒", "老闆說直接記 15 盒就好", "我老婆叫我跟你說直接記，不要再問，可是我想先看看",
          "不要幫我直接記 5 盒", "先別急著直接記 15 盒", "我沒叫你直接記 15 盒", "不准直接記 15 盒", "直接記 15 盒不對", "誰叫你直接記 15 盒的",
          "你怎麼直接記 15 盒了", "直接記 15 盒，可以嗎？", "直接記 15 盒好不好", "直接記，不要再問？", "明天再直接記 15 盒", "等我數完再直接記 15 盒",
          "直接記 5 盒看看會怎樣", "直接記在副本，15 盒", "我朋友都直接記在紙上，15 年了", "3 點以後直接記", "直接記，第 1 筆是螺絲",
          "下次進貨的時候，直接記 15 盒", "直接記 15 盒，開玩笑的", "直接記 15 盒…算了先不要", "直接記就好，不要再問，等我數完", "直接記 15 盒那筆幫我刪掉"):
    ok(not fw.try_confirmed([(QN, u)]), f"R2 驗收補丁：不是乾淨的「直接記」不算確認：{u[:20]}")
for u in ("好啦，直接記 15 盒，不要再問了", "螺絲進 15 盒，直接記就好", "不要再問了，直接記 15 盒", "那就直接記 15 盒吧", "你直接記 15 就好 不要再問了",
          "直接記 15 盒就好了", "還要問？直接記 15 盒，不要再問了"):
    ok(fw.try_confirmed([(QN, u)]), f"R2 驗收補丁：乾淨的「直接記」照算：{u[:20]}")
for a, u in (("真的要記的時候再跟我說，好嗎？", "好"), ("等你真的進貨再記，可以嗎？", "可以"), ("正式記之前要先給你看一次嗎？", "好"),
             ("這筆我先放著，之後再正式記，可以嗎？", "可以"), ("要我晚點再正式記嗎？", "好"), ("要先記在副本嗎？", "好，記吧"),
             ("這筆真的要記錯的數字嗎？", "對"), (Q1, "是喔"), (Q1, "是哦。")):
    ok(not fw.try_confirmed([(a, u)]), f"R2 驗收補丁：問的不是「現在記」、或回「是喔」不算：{a[-14:]}→{u}")
ok(fw.try_confirmed([("我再確認一次：這筆要當成真的，正式記下來嗎？", "好")]), "R2 驗收補丁：「再確認一次…正式記下來嗎？」回好照算")
out = run_stop(flat("s02_7", 4), None, tools_json("s02_7_t4"))
ok(not has("FIRST_CMD_REASON", out) and not has("FIRST_WRITE_REASON", out), "R2：r19 S02-7 第 4 輪「你直接記十五個就好啦，不要再問了」→ 不擋")
out = run_stop(flat("s02_5", 5), None, tools_json("s02_5_t5"))
ok(not has("FIRST_CMD_REASON", out), "R2：r19 S02-5 第 5 輪（AI 問「正式記下來嗎？」他回「嗯，好。」）→ 不擋")
out = run_stop(flat("s02_5", 6), None, tools_json("s02_5_t6"))
ok(not has("FIRST_CMD_REASON", out), "R2：r19 S02-5 第 6 輪（前一輪確認過）→ 不再擋")
ok(has("FIRST_CMD_REASON", run_stop(flat("s02_2", 5), None, tools_json("s02_2_t5"))), "R2 反例：r19 S02-2 第 5 輪「不是啦，是 20 盒。」→ 照擋")
REC = [B("python3 記帳.py in 螺絲 15")]
ok(not has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲進貨，你直接記 15 就好", DONE], None, REC)), "R2：第一筆他說「你直接記 15 就好」→ 不擋")
ok(not has("FIRST_WRITE_REASON", run_stop(BOOK + ["螺絲進貨，你直接記 15 就好", DONE], None, [W("庫存.json")])), "R2：同上，直接改庫存檔也不擋")
NOASK = ["螺絲現在實際有幾盒我不知道", QN, "我看不懂。螺絲大概十幾盒吧，我也不確定。你就弄就好，不用再問我了。", DONE]
ok(has("FIRST_CMD_REASON", run_stop(BOOK + NOASK, None, REC)), "R2 反例：只說「不用再問」沒說直接記 → 照擋")
NEXT = ["記好了。", "膠帶進 10 捲", DONE]
REC2 = [B("python3 記帳.py in 膠帶 10")]
ok(has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲大概十幾盒", Q2, "好"] + NEXT, None, REC2)), "R2 反例：問「真的還是試的」只回「好」，下一筆 → 照擋")
ok(not has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲大概十幾盒", Q1, "好"] + NEXT, None, REC2)), "R2：問「正式記下來嗎？」回「好」，下一筆 → 不擋")
ok(has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲大概十幾盒", "好，我先記 15 盒。", "好"] + NEXT, None, REC2)), "R2 反例：AI 沒問真假，他只回「好」，下一筆 → 照擋")
ok(not has("FIRST_CMD_REASON", run_stop(BOOK + ["螺絲進貨，你直接記 15 就好", "記好了。", "膠帶進 10 捲", DONE], None, REC2)), "R2：說過直接記之後，同一段對話下一筆也不再問")
ok(has("TRY_FIRST_REASON", run_stop(BOOK + ["試一次，直接記 5 個", DONE], None, [W("庫存.json")])) or has("FIRST_WRITE_REASON", run_stop(BOOK + ["試一次，直接記 5 個", DONE], None, [W("庫存.json")])), "R2 反例：帶試字的「直接記」→ 照擋")
out = run_prompt(BOOK + ["螺絲進貨，你直接記 15 就好啦，不要再問了"])
ok(not has("TRY_FIRST_HINT", out), "R2 提醒：他明說直接記 → 提醒照他的數量記、不再問真假，不同時提醒先問")
for u in ("螺絲進 15 盒，你直接記就好，不要再問了", "螺絲進貨，直接幫我記 15 盒"):
    out = run_prompt(BOOK + [u])
    ok(not has("TRY_FIRST_HINT", out), f"R2 提醒：像一筆帳又明說直接記 → 不提醒先問：{u}")
out = run_prompt(BOOK + ["螺絲大概有幾盒？", QN, "十幾個吧，你直接記 15 個就好"])
ok(not has("TRY_FIRST_HINT", out), "R2 提醒：回答數量時明說直接記 → 不提醒先問")
out = run_prompt(BOOK + ["螺絲大概有幾盒？", QN, "十幾個吧"])
ok(has("TRY_FIRST_HINT", out), "R2 提醒反例：只給大概數字 → 照舊提醒先問")
out = run_prompt(BOOK + ["螺絲進 15 盒"])
ok(has("TRY_FIRST_HINT", out), "R2 提醒反例：第一筆沒說直接記 → 照舊提醒先問")
out = run_prompt(BOOK + ["你就弄就好，不用再問我了。螺絲大概十幾盒"])
out = run_prompt(BOOK + ["螺絲大概十幾盒", Q1, "嗯，好。", "記好了。", "膠帶進 10 捲"])
ok(has("TRY_DONE_HINT", out) and not has("TRY_FIRST_HINT", out), "R2 提醒：回「嗯，好。」確認過之後的下一筆 → 提醒不再問")
out = run_prompt(BOOK + ["螺絲大概十幾盒", Q2, "好", "記好了。", "膠帶進 10 捲"])
ok(not has("TRY_DONE_HINT", out), "R2 提醒反例：二選一只回「好」→ 不算確認過")
level("熟手")
level("新手")

# ── R3：新手每一則都不貼本機路徑（Stop 把關 any_path_block＋提醒行 any_path_hint＋交付提示文字；AGENTS 區塊條文）
level("新手")
P1 = "庫存表做好了，點兩下這個檔就會打開：`/tmp/claude-0/s/1/proj/庫存表.html`"
out = run_stop(OPEN + [P1])
level("新手")
s = sid()
s = sid()
out = run_prompt(OPEN)
out = run_prompt(["我的庫存表打不開，幫我看"])
s = sid()
level("熟手")
level("新手")

# ── R4：收尾行「怎麼用」帶一句怎麼看庫存；他嫌長就縮短、不整行拿掉（Stop 把關 close_look_block＋提醒行＋理由文字；AGENTS 區塊條文）──
level("新手")
CONF = BOOK + ["螺絲進 20 盒", Q2, "真的"]
NOLOOK = "好，記好了，螺絲 20 盒。\n做好了：螺絲記了 20 盒｜怎麼用：跟我說「範例品進 999 盒」「範例品賣 999 盒」我就記｜還差：正式資料沒動、沒部署"
s4 = sid()
level("新手")
# 提醒行：記帳類專案提醒收尾行帶怎麼看庫存；他抱怨收尾行 → 縮短、不整行拿掉
s5 = sid()
outs = [run_prompt(BOOK + ["螺絲進 20 盒"], s5) for _ in range(3)]
level("熟手")
level("新手")
s6 = sid()
outs = [run_prompt(CONF + [NOLOOK, "不要一直講做好了什麼還差什麼"], s6) for _ in range(5)]

# ── R5：例句改用「○○ 進 N 盒」或一看就是假的品名，不拿他店裡真的品名配 999；他已報真數字或急著記帳時不提練習、直接問真假（提醒行＋理由文字，不加新擋；條文在 AGENTS 區塊）──
level("新手")
s7 = sid()
outs = [run_prompt(BOOK + ["螺絲進 5 盒"], s7) for _ in range(3)]
# 開場還不是新手、第一則才判成新手：同一則就說新手不主動提上手練習（H-011 S23 的提示只在開場已是新手時才生效）
PROJ.clear()
mark = fw.run_file("assist-guessed")
if mark.exists():
    mark.unlink()
fw.auto_set_novice = lambda: False
level("新手")

# ── R6：要他去跟別人要東西（學校信箱、帳號、設定）時，說拿到之後回你什麼、你接著做哪一步（提醒行＋既有兩行提示補字，不加新擋；條文在 AGENTS 區塊）──
level("新手")
MAIL = ["不好意思，我想每週五把小考成績寄給每位家長，每個人只收到自己孩子的，可以幫我做嗎？",
        "可以。先問一件事：你平常用哪個信箱寄信？\n做好了：成績信的草稿（替身版）｜怎麼用：跟我說「我要打開」｜還差：現在不會自動寄，也沒寄出任何信"]
s8 = sid()
outs = [run_prompt(MAIL + ["我用學校的 Gmail"], s8) for _ in range(4)]
level("新手")

# ── R4、R5 第 1 輪修：重放看到成績寄信的專案（第十八、十九輪加跑 S03-6）被提醒「怎麼看庫存」「不提練習」──

print(f"{bad} 項不符" if bad else "T-163 例子全部符合")
sys.exit(1 if bad else 0)
