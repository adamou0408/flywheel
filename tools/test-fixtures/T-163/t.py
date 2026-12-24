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

print(f"{bad} 項不符" if bad else "T-163 例子全部符合")
sys.exit(1 if bad else 0)
