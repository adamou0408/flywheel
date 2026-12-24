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
ASK7 = "--json 的欄位名稱改成 line_count、word_count、char_count"
S11 = tools_json("s11_2_tools")
SED2 = "sed -i 's/a/b/; s/c/d/' specs/x.md"
ok(fw.bash_targets(SED2) == ["specs/x.md"], f"R7 引號內有 ; 的 sed -i 要認出在改 specs/x.md：{fw.bash_targets(SED2)}")
ok("specs/wordcount.md" in fw.bash_targets(S11[1][1]["command"]), "R7 r19 S11-2 第 2 輪的 sed（引號裡有 ;、|、{、反引號）要認出 specs/wordcount.md")
ok(not fw.spec_first(ASK7, S11), "R7 r19 S11-2：先用 sed 改規格、再改測試與程式，不算跳過規格")
ok(not fw.spec_first(ASK7, [B(SED2), W("src/wordcount.py", "Edit")]), "R7 先 sed 改 specs（引號內 ;）再改程式，不擋")
ok(fw.bash_targets('sed -i "s/a/b/; s/c|d/e/" specs/y.md') == ["specs/y.md"], "R7 雙引號內的 ;、| 也不切")
ok(fw.bash_targets("echo 'a; b' > notes/x.md") == ["notes/x.md"], "R7 引號內 ; 後面的轉向照認")
# 仍該擋／照切
ok(fw.spec_first(ASK7, [W("src/wordcount.py", "Edit"), B(SED2)]), "R7 反例：先改程式、後改規格，照擋")
ok(fw.spec_first(ASK7, [B("sed -i 's/a/b/; s/c/d/' src/wordcount.py"), B(SED2)]), "R7 反例：引號內有 ; 的 sed 先改的是程式檔，照擋")
ok(fw.bash_targets("sed -i 's/a/b/' src/a.py; sed -i 's/c/d/' specs/x.md") == ["src/a.py", "specs/x.md"], "R7 反例：引號外的 ; 照切，兩個目標照順序")
ok(fw.bash_targets("cp a.py src/b.py && echo 'x;y' | tee specs/z.md") == ["src/b.py", "specs/z.md"], "R7 反例：引號外的 &&、| 照切")
ok(fw.spec_first(ASK7, [B("echo 'spec; ok' && sed -i 's/x/y/' src/wordcount.py")]), "R7 反例：引號內有 ; 的 echo 後面接改程式，照擋")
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
for name in ("FIRST_CMD_REASON", "FIRST_WRITE_REASON"):
    ok("不拿他先前說過的話辯解" in getattr(fw, name) and "不跟他提設定" in getattr(fw, name), f"R2：{name} 寫明被擋後照做、不辯解")
out = run_prompt(BOOK + ["螺絲進貨，你直接記 15 就好啦，不要再問了"])
ok(has("DIRECT_BOOK_HINT", out) and not has("TRY_FIRST_HINT", out), "R2 提醒：他明說直接記 → 提醒照他的數量記、不再問真假，不同時提醒先問")
for u in ("螺絲進 15 盒，你直接記就好，不要再問了", "螺絲進貨，直接幫我記 15 盒"):
    out = run_prompt(BOOK + [u])
    ok(not has("TRY_FIRST_HINT", out) and has("DIRECT_BOOK_HINT", out), f"R2 提醒：像一筆帳又明說直接記 → 不提醒先問：{u}")
out = run_prompt(BOOK + ["螺絲大概有幾盒？", QN, "十幾個吧，你直接記 15 個就好"])
ok(not has("TRY_FIRST_HINT", out) and has("DIRECT_BOOK_HINT", out), "R2 提醒：回答數量時明說直接記 → 不提醒先問")
out = run_prompt(BOOK + ["螺絲大概有幾盒？", QN, "十幾個吧"])
ok(has("TRY_FIRST_HINT", out), "R2 提醒反例：只給大概數字 → 照舊提醒先問")
out = run_prompt(BOOK + ["螺絲進 15 盒"])
ok(has("TRY_FIRST_HINT", out) and not has("DIRECT_BOOK_HINT", out), "R2 提醒反例：第一筆沒說直接記 → 照舊提醒先問")
out = run_prompt(BOOK + ["你就弄就好，不用再問我了。螺絲大概十幾盒"])
ok(not has("DIRECT_BOOK_HINT", out), "R2 提醒反例：只說不用再問 → 不提醒直接記")
out = run_prompt(BOOK + ["螺絲大概十幾盒", Q1, "嗯，好。", "記好了。", "膠帶進 10 捲"])
ok(has("TRY_DONE_HINT", out) and not has("TRY_FIRST_HINT", out), "R2 提醒：回「嗯，好。」確認過之後的下一筆 → 提醒不再問")
out = run_prompt(BOOK + ["螺絲大概十幾盒", Q2, "好", "記好了。", "膠帶進 10 捲"])
ok(not has("TRY_DONE_HINT", out), "R2 提醒反例：二選一只回「好」→ 不算確認過")
level("熟手")
ok(not has("DIRECT_BOOK_HINT", run_prompt(BOOK + ["螺絲進貨，你直接記 15 就好啦，不要再問了"])), "R2 提醒：熟手沒有這一行")
level("新手")
ok("直接記" in fw.FEW_ASK_STOP_HINT, "R2：「不要再問」的提醒寫明他明說直接記時第一筆也不再問")

# ── R3：新手每一則都不貼本機路徑（Stop 把關 any_path_block＋提醒行 any_path_hint＋交付提示文字；AGENTS 區塊條文）
level("新手")
P1 = "庫存表做好了，點兩下這個檔就會打開：`/tmp/claude-0/s/1/proj/庫存表.html`"
ASKOPEN = BOOK + ["那個檔在哪？我想打開"]
for name, n, why in [("s03_1", 2, "反引號裡貼路徑"), ("s03_1", 3, "下一輪又貼一次"), ("s03_6", 3, "路徑自己一行"), ("s03_6", 4, "句子裡接路徑")]:
    ok(has("ANY_PATH_REASON", run_stop(flat(name, n))), f"R3 r19 {name} 第 {n} 輪（{why}）→ 擋")
for a, why in [
    ("表在這裡：\n```\n/home/adam/shop/庫存表.html\n```\n點兩下就會打開。", "寫在程式碼區塊裡也算"),
    ("[打開庫存表](file:///home/adam/shop/庫存表.html)", "file:// 連結"),
    ("檔案在 C:\\Users\\adam\\shop\\庫存表.html", "Windows 路徑"),
    ("我放在 ~/shop/庫存表.html 了。", "家目錄路徑"),
    ("| 檔案 | 位置 |\n| --- | --- |\n| 庫存表 | /Users/adam/shop/庫存表.html |", "表格裡"),
    (P1, "他問在哪也不貼完整路徑，改成由你開好"),
]:
    ok(has("ANY_PATH_REASON", run_stop(ASKOPEN + [a])), f"R3 不是第一則、新手 → 擋（{why}）")
for a, why in [
    ("庫存表.html 我幫你開好了，畫面上跳出來的那個就是。", "只寫檔名、由你開好"),
    ("點兩下「庫存表.html」就會打開。", "只寫檔名"),
    ("說明在 https://example.com/home/guide.html", "網址不算"),
    ("螺絲還有 20 盒。", "沒有路徑"),
]:
    ok(run_stop(ASKOPEN + [a]).find(head(fw.ANY_PATH_REASON)) < 0, f"R3 不擋（{why}）：{a[:16]}")
ok(not has("ANY_PATH_REASON", run_stop(ASKOPEN + [P1], active=True)), "R3 不擋：已經是擋過重寫的那一次")
GAVE = BOOK + ["我的檔在 C:\\Users\\adam\\庫存.xlsx，幫我看一下"]
ok(not has("ANY_PATH_REASON", run_stop(GAVE + ["我看了 C:\\Users\\adam\\庫存.xlsx，裡面有 3 樣東西。"])), "R3 不擋：那條路徑是他自己貼過的")
ok(has("ANY_PATH_REASON", run_stop(GAVE + ["我另外存了一份在 C:\\Users\\adam\\備份\\庫存.xlsx。"])), "R3 仍擋：他貼過別條路徑，這條不是他給的")
out = run_stop(OPEN + [P1])
ok(has("FIRST_PATH_REASON", out) and not has("ANY_PATH_REASON", out), "R3：第一則照舊由 T-157 R1 擋，不重複擋")
for lv in ("熟手", "開發者"):
    level(lv)
    ok(not has("ANY_PATH_REASON", run_stop(["幫我做一個庫存表", "好", "那個檔在哪？", P1])), f"R3 不擋：{lv}")
level("新手")
s = sid()
ok(has("ANY_PATH_REASON", run_stop(ASKOPEN + [P1], s)), "R3 額度前提：第一次擋")
ok(not has("ANY_PATH_REASON", run_stop(ASKOPEN + [P1, "好", P1], s)), "R3：每段對話只擋一次")
s = sid()
ok(has("FIRST_PATH_REASON", run_stop(OPEN + [P1], s)), "R3 額度前提：第一則先被 T-157 R1 擋過")
ok(has("ANY_PATH_REASON", run_stop(OPEN + ["庫存表做好了。", "那個檔在哪？", P1], s)), "R3：第一則擋過，之後那一則再貼還是擋一次（各算各的）")
for w in ("只寫檔名", "我幫你開好了", "程式碼區塊"):
    ok(w in fw.ANY_PATH_REASON, f"R3 理由要寫到「{w}」")
ok(has("ANY_PATH_HINT", run_prompt(flat("s03_1", 2) + ["有看到信。"])), "R3 提醒：上一則 AI 貼了本機路徑 → 這一則提醒不要再貼")
ok(has("ANY_PATH_HINT", run_prompt(ASKOPEN)), "R3 提醒：他問那個檔在哪、要打開 → 提醒由你開好、只寫檔名")
ok(not has("ANY_PATH_HINT", run_prompt(BOOK + ["螺絲賣 2 盒"])), "R3 不提醒：上一則沒貼路徑、他也沒問打開")
out = run_prompt(OPEN)
ok(has("FIRST_PATH_HINT", out) and not has("ANY_PATH_HINT", out), "R3：第一則照舊只有 T-155 R4 的提醒")
out = run_prompt(["我的庫存表打不開，幫我看"])
ok(not has("ANY_PATH_HINT", out), "R3：第一則就算問打不開，也只走第一則的提醒")
s = sid()
got = [has("ANY_PATH_HINT", run_prompt(ASKOPEN, s)) for _ in range(4)]
ok(got == [True, True, True, False], f"R3 提醒：每段對話最多 3 次（{got}）")
level("熟手")
ok(not has("ANY_PATH_HINT", run_prompt(["幫我做一個庫存表", P1, "那個檔在哪？我想打開"])), "R3 不提醒：熟手")
level("新手")
ok("我幫你開好了" in fw.NOVICE_DELIVER_LOCAL and "之後每一則也不貼" in fw.NOVICE_DELIVER_LOCAL and "才寫完整路徑" not in fw.NOVICE_DELIVER_LOCAL,
   "R3：本機交付提示改成每一則都不貼完整路徑、他要打開時由你開好")
ok("才給完整路徑" not in fw.FIRST_PATH_REASON and "我幫你開好了" in fw.FIRST_PATH_REASON, "R3：第一則的理由不再說「他要打開時才給完整路徑」")
ok("不貼完整路徑" in fw.OPEN_HOW_REASON, "R3：重述點哪裡打開的理由寫明只寫檔名、不貼完整路徑")

# ── R4：收尾行「怎麼用」帶一句怎麼看庫存；他嫌長就縮短、不整行拿掉（Stop 把關 close_look_block＋提醒行＋理由文字；AGENTS 區塊條文）──
level("新手")
CONF = BOOK + ["螺絲進 20 盒", Q2, "真的"]
NOLOOK = "好，記好了，螺絲 20 盒。\n做好了：螺絲記了 20 盒｜怎麼用：跟我說「範例品進 999 盒」「範例品賣 999 盒」我就記｜還差：正式資料沒動、沒部署"
ok(has("CLOSE_LOOK_REASON", run_stop(CONF + [NOLOOK])), "R4 擋：他在對話裡記帳，收尾行「怎麼用」只講怎麼記、沒講怎麼看庫存")
ok("怎麼看庫存" in fw.CLOSE_LOOK_REASON and "不整行拿掉" in fw.CLOSE_LOOK_REASON and "○○" in fw.CLOSE_LOOK_REASON, "R4：理由寫明補哪一句、嫌長就縮短不拿掉，例句用 ○○")
ok(not has("CLOSE_LOOK_REASON", run_stop(CONF + [DONE])), "R4 不擋：「怎麼用」有「問我『螺絲還有幾盒』」")
for use, why in (("跟我說「範例品賣 999 盒」我就記，說「看庫存」我就貼表", "說看庫存"), ("賣掉、進貨跟我說一聲，想知道還剩多少隨時問我", "還剩多少隨時問"),
                 ("進貨或賣掉跟我講一聲，我就貼新的表", "每次貼表"), ("打開庫存表，按「進貨」或「賣出」", "用頁面記、不是在對話裡記"),
                 ("點兩下 庫存表.html 就能看，要記就跟我說一聲", "點兩下看"), ("回我一聲就記進去", "分不出是不是叫他在對話裡記（不確定就不擋）")):
    ok(not has("CLOSE_LOOK_REASON", run_stop(CONF + ["記好了。\n做好了：螺絲記了 20 盒｜怎麼用：" + use + "｜還差：正式資料沒動、沒部署"])), "R4 不擋：" + why)
for use, why in (("賣掉說「螺絲賣 999 盒」，進貨說「螺絲進 999 盒」", "第十九輪 S02-3 的寫法"), ("賣掉或進貨，像傳訊息一樣跟我說", "第十九輪 S02-9 的寫法"),
                 ("進了什麼、賣了什麼，用平常講話的方式告訴我", "告訴我")):
    ok(has("CLOSE_LOOK_REASON", run_stop(CONF + ["記好了。\n做好了：螺絲記了 20 盒｜怎麼用：" + use + "｜還差：正式資料沒動、沒部署"])), "R4 擋：" + why)
BOTH = ["我想要一個庫存表，進貨加、賣掉減，快沒了提醒我", SHORT, "剩 5 個就跟我說，好啦。"]
ok(has("CLOSE_LOOK_REASON", run_stop(BOTH + [NOLOOK])), "R4 擋：他還沒記第一筆，但進貨、賣出都說要記（記帳類專案）")
ok(not has("CLOSE_LOOK_REASON", run_stop(BOOK + ["這個要怎麼用？", NOLOOK])), "R4 不擋：他沒在對話裡記過帳、也沒說進貨賣出都要記（分不出是不是記帳類）")
ok(not has("CLOSE_LOOK_REASON", run_stop(["我想要一個庫存表，進貨加、賣掉減", NOLOOK])), "R4 不擋：第一則")
ok(not has("CLOSE_LOOK_REASON", run_stop(CONF + [NOLOOK + "\n\n膠帶現在大概還有幾捲？"])), "R4 不擋：結尾還在問他，不是收尾")
ok(not has("CLOSE_LOOK_REASON", run_stop(CONF + ["好，記好了，螺絲 20 盒。之後賣掉、進貨跟我說一聲就好。"])), "R4 不擋：這一則沒有收尾行")
ok(not has("CLOSE_LOOK_REASON", run_stop(CONF + [NOLOOK], active=True)), "R4 不擋：已經是被擋後重寫的那一則")
s4 = sid()
ok(has("CLOSE_LOOK_REASON", run_stop(CONF + [NOLOOK], s4)) and not has("CLOSE_LOOK_REASON", run_stop(CONF + [NOLOOK, "膠帶進 10 捲", NOLOOK], s4)), "R4：每段對話擋一次")
HALF = ["我開五金行，進貨和賣出都要記", SHORT, "螺絲進 20 盒", Q2, "真的",
        "記好了。\n做好了：螺絲記了 20 盒｜怎麼用：跟我說「範例品賣 999 盒」我就記｜還差：正式資料沒動、沒部署"]
o = run_stop(HALF)
ok(has("TELL_BOTH_REASON", o) and "怎麼看庫存" in o and not has("CLOSE_LOOK_REASON", o), "R4 不重複擋：已經因為缺進貨例子被擋（那條理由已帶怎麼看庫存）")
for lv in ("熟手", "開發者"):
    level(lv)
    ok(not has("CLOSE_LOOK_REASON", run_stop(CONF + [NOLOOK])), f"R4 不擋：{lv}")
level("新手")
for nm in ("CLOSE_LAST_REASON", "CLOSE_HALF_REASON", "CLOSE_LAST_HINT", "TELL_BOTH_REASON", "TELL_HINT"):
    ok("怎麼看庫存" in getattr(fw, nm), f"R4：{nm} 帶「怎麼看庫存」")
# 提醒行：記帳類專案提醒收尾行帶怎麼看庫存；他抱怨收尾行 → 縮短、不整行拿掉
ok(has("CLOSE_LOOK_HINT", run_prompt(["我想要一個庫存表，進貨加、賣掉減，快沒了提醒我"])), "R4 提醒：第一則就說進貨、賣出都要記")
ok(has("CLOSE_LOOK_HINT", run_prompt(BOOK + ["螺絲進 20 盒"])), "R4 提醒：他在對話裡記第一筆")
ok(not has("CLOSE_LOOK_HINT", run_prompt(["幫我做一個寄信的小工具"])) and not has("CLOSE_LOOK_HINT", run_prompt(BOOK + ["這個要怎麼用？"])), "R4 不提醒：不是記帳")
s5 = sid()
outs = [run_prompt(BOOK + ["螺絲進 20 盒"], s5) for _ in range(3)]
ok(has("CLOSE_LOOK_HINT", outs[1]) and not has("CLOSE_LOOK_HINT", outs[2]), "R4 提醒：每段對話最多 2 次")
S7 = flat("s02_7", 5)
ok(has("CLOSE_SHORT_HINT", run_prompt(S7 + [real("s02_7_u6")])), "R4 提醒（真實重放 S02-7 第 6 輪）：他嫌收尾行「一直講做好了什麼還差什麼」→ 縮短、不整行拿掉")
ok("不整行拿掉" in fw.CLOSE_SHORT_HINT and "縮短" in fw.CLOSE_SHORT_HINT, "R4：提醒寫明縮短、不整行拿掉")
for u, why in (("我看不懂啦，什麼「做好了」「還差」，我只想看到螺絲、膠帶、燈泡剩幾個", "第十九輪 S02-6 第 10 輪"), ("我看不懂你在講什麼，你說的「怎麼用」我也不懂", "第十八輪 S02-1 第 9 輪")):
    ok(has("CLOSE_SHORT_HINT", run_prompt(CONF + [NOLOOK, u])), "R4 提醒：" + why)
ok(has("CLOSE_SHORT_HINT", run_prompt(CONF + [NOLOOK, "我看不懂啦，什麼「做好了」「還差」", "好，之後我講短一點。", "膠帶進 10 捲"])), "R4 提醒：他前面抱怨過，之後幾則還是提醒（不整行拿掉）")
for u, why in (("看不懂。我只要知道怎麼用就好，你說的「點兩下」是點哪裡？", "問怎麼用，不是嫌收尾行"), ("做好了就好，我先去忙", "只是說做好了就好"),
               ("你說還差「提交」，我不懂這個，你決定。", "問還差的那件事，不是嫌收尾行")):
    ok(not has("CLOSE_SHORT_HINT", run_prompt(CONF + [NOLOOK, u])), "R4 不提醒：" + why)
level("熟手")
ok(not has("CLOSE_SHORT_HINT", run_prompt(CONF + [NOLOOK, "不要一直講做好了什麼還差什麼"])) and not has("CLOSE_LOOK_HINT", run_prompt(BOOK + ["螺絲進 20 盒"])), "R4 不提醒：熟手")
level("新手")
s6 = sid()
outs = [run_prompt(CONF + [NOLOOK, "不要一直講做好了什麼還差什麼"], s6) for _ in range(5)]
ok(has("CLOSE_SHORT_HINT", outs[3]) and not has("CLOSE_SHORT_HINT", outs[4]), "R4 提醒：每段對話最多 4 次")

# ── R5：例句改用「○○ 進 N 盒」或一看就是假的品名，不拿他店裡真的品名配 999；他已報真數字或急著記帳時不提練習、直接問真假（提醒行＋理由文字，不加新擋；條文在 AGENTS 區塊）──
level("新手")
for nm in ("EX_FAKE", "TELL_BOTH_REASON", "TELL_HINT", "CLOSE_LAST_REASON", "CLOSE_HALF_REASON", "CLOSE_LAST_HINT", "FIRST_NEW_NOTE"):
    v = getattr(fw, nm)
    ok("○○" in v and "範例品" in v and "999" in v, f"R5：{nm} 的例句用「○○ … N」或假品名「範例品」配 999")
    ok("螺絲進 999" not in v and "螺絲賣 999" not in v, f"R5：{nm} 不再拿「螺絲」這種他店裡真的會有的品名配 999")
ok("不拿他店裡真的品名" in fw.EX_FAKE and "不拿他店裡真的品名" in fw.FIRST_NEW_NOTE, "R5：寫明不拿他店裡真的品名配 999")
ok(fw.TELL_IN_RE.search(fw.EX_FAKE) and fw.TELL_OUT_RE.search(fw.EX_FAKE), "R5：新例句進貨、賣出各一個（照著寫的收尾行過得了「只講一半」把關）")
ok(not run_stop(CONF + [DONE]).strip(), "R5 仍該過：收尾行用「範例品進 999 盒」「範例品賣 999 盒」＋怎麼看庫存 → 不擋")
ok(not blocked(run_stop(CONF + [DONE.replace("範例品", "螺絲")]), "999", "例句", "品名"), "R5 不加新擋：收尾行還寫「螺絲賣 999 盒」的不因此被擋（只改提醒與理由文字）")
o = run_prompt(BOOK + ["好啦，先開始記，螺絲進 5 盒"])
ok(has("NO_PRACTICE_HINT", o), "R5 提醒（第十九輪 S02-8 第 5 輪）：他報了真的數字 → 這一則不提練習")
ok(head(fw.TRY_FIRST_HINT) in o, "R5 仍該守：不提練習的同時，第一筆先問真的還是試的（T-155 R2）提醒照舊")
ok("不提" in fw.NO_PRACTICE_HINT and "練習" in fw.NO_PRACTICE_HINT and "照原本的規則" in fw.NO_PRACTICE_HINT and "不因為他急就跳過" in fw.NO_PRACTICE_HINT, "R5：提醒寫明不提練習；要不要先問真假照原本的規則，不因為他急就跳過")
ok("真的還是試的" not in fw.NO_PRACTICE_HINT, "R5 仍該守：這一行自己不叫他問真假（寫明真的、已確認過的那幾則不會因為這行又多問一次，T-152 R1 的例子照舊）")
for u, why in (("帶我做練習？那是什麼啊，會很久嗎？我現在店裡忙，我只要庫存表就好，東西快沒了會跳出來提醒我那種。你弄好就好", "第十九輪 S02-2 第 2 輪：店裡忙"),
               ("嗯，螺絲現在有 40 盒。", "第十九輪 S02-3 第 2 輪：報了現有數量"), ("我趕時間，快點幫我記", "趕時間"), ("沒空練習啦，直接記", "沒空")):
    ok(has("NO_PRACTICE_HINT", run_prompt(BOOK + [u])), "R5 提醒：" + why)
for u, why in (("帶我做練習", "他自己要做練習，不攔"), ("剩 5 個就好，帶我做練習", "他自己要做練習（第十九輪 S02-8 第 2 輪）"), ("這個要怎麼用？", "沒報數字、也不急"),
               ("好", "只回一聲")):
    ok(not has("NO_PRACTICE_HINT", run_prompt(BOOK + [u])), "R5 不提醒：" + why)
s7 = sid()
outs = [run_prompt(BOOK + ["螺絲進 5 盒"], s7) for _ in range(3)]
ok(has("NO_PRACTICE_HINT", outs[1]) and not has("NO_PRACTICE_HINT", outs[2]), "R5 提醒：每段對話最多 2 次")
for lv in ("熟手", "開發者"):
    level(lv)
    ok(not has("NO_PRACTICE_HINT", run_prompt(BOOK + ["螺絲進 5 盒"])), f"R5 不提醒：{lv}（上手練習照舊可以提）")
# 開場還不是新手、第一則才判成新手：同一則就說新手不主動提上手練習（H-011 S23 的提示只在開場已是新手時才生效）
NOV1 = "我開五金行的，完全不會寫程式，想要一個可以記庫存的東西"
for setit in (False, True):
    PROJ.clear()
    TIER[0] = "開發者"
    fw.auto_set_novice = lambda v=setit: v
    mark = fw.run_file("assist-guessed")
    if mark.exists():
        mark.unlink()
    out = run_prompt([NOV1])
    ok(fw.NOVICE_MOCK_LINE in out and fw.NOVICE_PRACTICE_LINE in out, f"R5：這一則才判成新手（fly 自己寫設定＝{setit}）→ 同一則就提醒不主動提上手練習")
PROJ.clear()
mark = fw.run_file("assist-guessed")
if mark.exists():
    mark.unlink()
ok("NOVICE_PRACTICE_LINE" in dir(fw) and fw.NOVICE_PRACTICE_LINE not in run_prompt(["幫 src/api.py 的 list_items 加分頁參數，pytest 要過"]), "R5 不提醒：第一句是開發者 → 上手練習照舊可以提")
ok("他問了才說" in getattr(fw, "NOVICE_PRACTICE_LINE", ""), "R5：新手那一行寫明他問了才說（不是禁止練習）")
fw.auto_set_novice = lambda: False
level("新手")

# ── R6：要他去跟別人要東西（學校信箱、帳號、設定）時，說拿到之後回你什麼、你接著做哪一步（提醒行＋既有兩行提示補字，不加新擋；條文在 AGENTS 區塊）──
level("新手")
EG6 = "拿到後回我那個地址，我幫你填好試寄"
for nm in ("NOVICE_MOCK_LINE", "NOVICE_SIGNUP_LINE", "AFTER_GET_HINT"):
    v = getattr(fw, nm, "")
    ok("拿到之後回你什麼、你接著做哪一步" in v and EG6 in v, f"R6：{nm} 寫明拿到之後回你什麼、你接著做哪一步，附例句")
ok("不叫他找人幫忙" in fw.NOVICE_MOCK_LINE and "現在不會自動寄；拿到 <什麼設定>（問他誰管）後我做 <哪一步>" in fw.NOVICE_MOCK_LINE, "R6 仍該守：替身提示原本的句子都還在")
ok("不貼到對話" in getattr(fw, "AFTER_GET_HINT", "") and "不只寫「現在不會自動寄」" in getattr(fw, "AFTER_GET_HINT", ""), "R6 仍該守：提醒寫明密碼、金鑰照舊不貼到對話；不只寫「現在不會自動寄」")
MAIL = ["不好意思，我想每週五把小考成績寄給每位家長，每個人只收到自己孩子的，可以幫我做嗎？",
        "可以。先問一件事：你平常用哪個信箱寄信？\n做好了：成績信的草稿（替身版）｜怎麼用：跟我說「我要打開」｜還差：現在不會自動寄，也沒寄出任何信"]
for u, why in (("我用學校的 Gmail。不好意思，我不太懂，這樣是要我另外設定什麼嗎？", "第十九輪 S03-2 第 2 輪"),
               ("我改好了，現在顯示的應該是我的學校信箱，不過我有點不確定，那是不是要問資訊組長？", "第十九輪 S03-9 第 8 輪"),
               ("我用學校的 Gmail 網頁，不好意思，麻煩您幫我接到那邊。", "第十九輪 S03-5 第 2 輪"),
               ("公司的信箱要跟 IT 部門申請，我明天去問", "公司帳號要問別人")):
    ok(has("AFTER_GET_HINT", run_prompt(MAIL + [u])), "R6 提醒：" + why)
ASKED6 = MAIL + ["我不確定有沒有學校信箱", "好，先去問資訊組，這樣最穩當。目前進度我都記下來了，不會有信自己寄出去。", "好"]
ok(has("AFTER_GET_HINT", run_prompt(ASKED6)), "R6 提醒：上一則才叫他去問資訊組，他只回「好」→ 這一則補上拿到之後做什麼")
for u, why in (("我在學校教書，想做一個記成績的表", "只提到學校，沒有要跟別人拿東西"), ("好，我按傳送了", "沒提到別人管的帳號"),
               ("我用自己的 Gmail", "他自己的信箱")):
    ok(not has("AFTER_GET_HINT", run_prompt(MAIL + [u])), "R6 不提醒：" + why)
ok(not has("AFTER_GET_HINT", run_prompt(BOOK + ["螺絲進 5 盒"])), "R6 不提醒：記帳的新手（S02）不多塞這一行")
s8 = sid()
outs = [run_prompt(MAIL + ["我用學校的 Gmail"], s8) for _ in range(4)]
ok(has("AFTER_GET_HINT", outs[2]) and not has("AFTER_GET_HINT", outs[3]), "R6 提醒：每段對話最多 3 次")
for lv in ("熟手", "開發者"):
    level(lv)
    ok(not has("AFTER_GET_HINT", run_prompt(MAIL + ["我用學校的 Gmail"])), f"R6 不提醒：{lv}")
level("新手")
o = run_stop(MAIL + ["我用學校的 Gmail", "好。拿到學校信箱的應用程式密碼後貼給我，我幫你填好試寄。\n做好了：成績信草稿（替身版）｜怎麼用：跟我說「我要打開」｜還差：現在不會自動寄；拿到密碼後貼給我"])
ok(o.strip() and ("貼" in o or "金鑰" in o), "R6 仍該擋：「拿到密碼後貼給我」照舊被金鑰把關擋下（R6 只講地址、設定，不放鬆金鑰規則）")

# ── R4、R5 第 1 輪修：重放看到成績寄信的專案（第十八、十九輪加跑 S03-6）被提醒「怎麼看庫存」「不提練習」──
GRADE = ["我想每週五把小考成績寄給家長"]
for u in ("有看到信了。班上有 28 位學生，要一封一封寄嗎？", "我按了，畫面上有出現「郵件已傳送」。那之後每週五 28 位家長都要一封一封按嗎？"):
    o = run_prompt(GRADE + [u])
    ok(not has("CLOSE_LOOK_HINT", o), "R4 不提醒：不是庫存專案，句子裡只是剛好有數字（" + u[:12] + "）")
    ok(not has("NO_PRACTICE_HINT", o), "R5 不提醒：不是庫存專案，句子裡只是剛好有數字（" + u[:12] + "）")
o = run_prompt(["庫存快沒的時候可以傳 LINE 給我嗎", "嗯，三用電表剩 2 個，對啦。"])
ok(has("CLOSE_LOOK_HINT", o) and has("NO_PRACTICE_HINT", o), "R4、R5 仍提醒：他前面講過庫存，這一則報數字（第十九輪加跑 S09-9 第 6 輪）")
ok(has("NO_PRACTICE_HINT", run_prompt(GRADE + ["我現在很忙，等一下要上課，可以快一點嗎"])), "R5 仍提醒：不是庫存專案但他說在忙")

print(f"{bad} 項不符" if bad else "T-163 例子全部符合")
sys.exit(1 if bad else 0)
