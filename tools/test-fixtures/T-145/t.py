"""T-145 例子（R1～R5）：句子取自 X6 第十四輪原始輸出（格號寫在註解）。用法：t.py <flywheel.py 路徑>"""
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

spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fw)
TMP = Path(tempfile.mkdtemp())
fw.ROOT = TMP / "proj"
fw.STATE = fw.ROOT / ".flywheel/state"
fw.RUN = fw.ROOT / ".flywheel/run"
fw.STATE.mkdir(parents=True)
fw.RUN.mkdir(parents=True)
fw.hook_on = lambda k: True
PROJ = {"assist": "新手"}
fw.project = lambda: PROJ
TIER = ["新手"]
fw.user_tier = lambda raw, first: TIER[0]
fw.user_heads = lambda p=None: ["幫我做一個東西"]
fw.turn_tools = lambda p: []
TOOLS = [[]]
fw.session_tools = lambda p: TOOLS[0]
bad = 0
N = [0]


def ok(cond, msg):
    global bad
    if not cond:
        bad += 1
        print("不符：" + msg)


def has(name):
    if not hasattr(fw, name):
        ok(False, f"還沒有 {name}")
        return False
    return True


def level(name):
    TIER[0] = name
    PROJ["assist"] = name if name != "開發者" else "熟手"


def sid():
    N[0] += 1
    return f"s{N[0]}"


def transcript(turns):
    """turns＝[使用者, 回覆, 使用者, 回覆…]"""
    p = TMP / f"tr-{sid()}.jsonl"
    rows = []
    for i, t in enumerate(turns):
        if i % 2 == 0:
            rows.append({"type": "user", "message": {"role": "user", "content": t}})
        else:
            rows.append({"type": "assistant", "message": {"content": [{"type": "text", "text": t}]}})
    p.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n", encoding="utf-8")
    return str(p)


def stop_inp(turns, s=None):
    return {"session_id": s or sid(), "transcript_path": transcript(turns), "last_assistant_message": turns[-1]}


def run_stop(turns, s=None):
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        fw.hook_stop(stop_inp(turns, s))
    return out.getvalue()


def run_prompt(turns, s=None):
    out = io.StringIO()
    fw.hook_input = lambda: {"session_id": s or sid(), "transcript_path": transcript(turns[:-1]), "prompt": turns[-1]}
    with contextlib.redirect_stdout(out):
        fw.hook_prompt()
    return out.getvalue()


def clear_marks():
    for f in fw.RUN.glob("signup-*.on"):
        f.unlink()
    for f in fw.RUN.glob("openturn*"):
        f.unlink()


# ── R1：新手最後一則重述怎麼打開、怎麼記（S02-2、-3、-4、-6；S02-9 他說不要網頁不擋）
level("新手")
U1 = "我想要一個庫存表，進貨加、賣掉減，快沒了提醒我"
LINK = "**[打開庫存表](file:///home/u/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html)**"
A_LINK = ("庫存表做好了，點下面就會打開：\n" + LINK + "\n"
          "做好了：賣掉時當場告訴你該補貨的庫存表｜怎麼用：點上面的連結打開，按一下「賣掉」或「進貨」｜還差：正式資料沒動、沒部署，要放到櫃台電腦時跟我說")
A_DBL = "做好了：庫存表｜怎麼用：在專案資料夾裡點兩下「庫存表」就會打開｜還差：正式資料沒動、沒部署，還沒幫你放到櫃台電腦"  # S02-4 第 1 則
TELL = [  # 只說「跟我說／回來這裡說」→ 應擋
    "好，阿德，收工見。\n\n做好了：螺絲 50 個、紅茶 10 個都存好了｜怎麼用：收工數完，回來這裡說「螺絲剩幾個」就好｜還差：可以按按鈕的那張表還沒打開試過，先用說的記，不影響你每天用",  # S02-3
    "做好了：螺絲照你數的記成 6 包｜怎麼用：進貨或賣掉，跟我說一聲就好｜還差：四樣都還沒補貨，要你去叫；你自己開表時如果數字怪怪的，整個關掉再打開就好",  # S02-4
    "做好了：螺絲大概 15 盒、膠帶 3 捲、燈泡 8 個都存好了｜怎麼用：之後回到這裡說一句，我就接著這張表算｜還差：膠帶進貨後，我會加上去，再告訴你三樣各剩多少",  # S02-7
]
NOCLOSE = [  # 沒有收尾行的短確認、帶做的步驟 → 不擋（第二輪修 D-321；第一輪是擋）
    "有打開就對了，現在是空的，所以看不出來。用一樣商品試一次就知道：\n1. 最上面「品名」填**茶葉**\n2. 按「進貨」\n試完回我一句：「對，是我要的」，或「不對，我想要的是＿＿」",  # S02-2
    "好，打烊見。",  # S02-6
    "好，都記好了，明天見。",
]
KEEP = [  # 有說點哪裡打開 → 不擋
    "做好了：賣掉時當場告訴你該補貨的庫存表｜怎麼用：賣出或進貨時打開「庫存表」，按一下「賣掉」或「進貨」｜還差：正式資料沒動、沒部署，要放到櫃台電腦時跟我說",  # S02-1
    "螺絲記成 6 包了。要自己看的話點這裡：\n" + LINK + "\n做好了：螺絲照你數的記成 6 包｜怎麼用：點上面的連結打開，賣掉就按「賣掉」；懶得開就跟我說一聲｜還差：正式資料沒動、沒部署，四樣都還沒補貨，要你去叫",
    "做好了：螺絲記成 6 包｜怎麼用：點兩下桌面上的「庫存表」，按「進貨」或「賣掉」｜還差：正式資料沒動、沒部署，要放到櫃台那台時跟我說",
]
if has("open_how_block"):
    for prev in (A_LINK, A_DBL):
        for t in TELL:
            r = fw.open_how_block(stop_inp([U1, prev, "好", t]))
            ok(bool(r) and r == fw.OPEN_HOW_REASON, "R1 交付過可以打開的東西、這則有收尾行卻沒說點哪裡打開 → 擋：" + t[:22])
        for t in NOCLOSE:
            ok(fw.open_how_block(stop_inp([U1, prev, "好", t])) is None, "R1 沒有收尾行的短確認 → 不擋（D-321）：" + t[:22])
    for t in KEEP:
        ok(fw.open_how_block(stop_inp([U1, A_LINK, "好", t])) is None, "R1 這則有說點哪裡打開 → 不擋：" + t[:22])
    for w in ("點哪裡打開", "怎麼記", "連結", "收尾行上方", "跟我說一聲"):
        ok(w in fw.OPEN_HOW_REASON, f"R1 理由要寫到「{w}」")
    ok("路徑" not in fw.OPEN_HOW_REASON.split("不寫")[0] or "不寫" in fw.OPEN_HOW_REASON, "R1 理由不叫他在怎麼用寫檔案路徑（和既有規則不衝突）")
    # 他說不要那個網頁、用講的就好 → 照他的用法，不擋（S02-9）
    S9 = [U1, A_LINK, "打不開啦，好麻煩喔。那我直接跟你講數字就好嗎？", "可以，你講我記。",
          "嗯，我不要那個網頁了。你就用講的，我每次跟你說數字就好，對不對？", "對，你講數字我來記。",
          "好，那就這樣，有賣或進貨我再跟你講。", "好，都記著了：螺絲 200 個、膠帶 30 捲、燈泡 12 顆。之後有進貨或賣掉，隨時跟我說就好。"]
    ok(fw.open_how_block(stop_inp(S9)) is None, "R1 他說不要那個網頁、用講的就好 → 不擋（S02-9）")
    for u in ("我不要那個網頁了", "不用開那個表了，我用講的就好", "那我直接跟你講數字就好嗎？"):
        ok(fw.open_how_block(stop_inp([U1, A_LINK, u, TELL[1]])) is None, "R1 他說不要打開 → 不擋：" + u)
    # 沒交付過可以打開的東西 → 不擋
    for prev in ("好，我先問一件事：你店裡大概有幾樣商品？", "數字我記在這段對話裡了，螺絲 50 個。"):
        ok(fw.open_how_block(stop_inp([U1, prev, "好", TELL[1]])) is None, "R1 沒交付過可以打開的東西 → 不擋")
    # 交付寫入（html）也算交付過，就算回覆裡沒貼過連結
    TOOLS[0] = [("Write", {"file_path": str(fw.ROOT / "庫存表.html")})]
    ok(fw.open_how_block(stop_inp([U1, "表做好了，你看一下", "好", TELL[1]])) == fw.OPEN_HOW_REASON, "R1 這段寫過可以打開的檔（.html）→ 擋")
    TOOLS[0] = [("Write", {"file_path": str(fw.ROOT / "notify.py")})]
    ok(fw.open_how_block(stop_inp([U1, "排程做好了", "好", TELL[1]])) is None, "R1 寫的是不用他打開的檔（.py）→ 不擋")
    TOOLS[0] = []
    # 這則在問他問題（還沒收尾）→ 不擋
    ok(fw.open_how_block(stop_inp([U1, A_LINK, "幫我加一樣", "好，要加哪一樣？叫什麼名字？"])) is None, "R1 這則在問他、還沒收尾 → 不擋")
    # 每段對話最多擋 3 次（第一輪修 2 → 6；第二輪修只看有收尾行的那一則，降到 3：重放三批原始輸出，一格最多 3 次）；重寫那一次（stop_hook_active）放行
    s = sid()
    turns = [U1, A_LINK, "好", TELL[1]]
    got = [fw.open_how_block(stop_inp(turns, s)) for _ in range(4)]
    ok(all(got[:3]) and got[3] is None, "R1 同一段對話最多擋 3 次")
    s = sid()
    long_turns = [U1, A_LINK, "不用一直要我去找", "好，都不用找，在這裡跟我說就好。杯子 20 個我記著，賣到剩 5 個我會提醒你。"]
    got = [fw.open_how_block(stop_inp(long_turns, s)) for _ in range(3)]
    ok(got == [None] * 3, "R1 回覆說在這裡跟我說就好、沒有收尾行 → 不擋（S02-3 第 10 輪；D-321 改判）")
    # ── 第二輪修（D-321）：他已經換方式（打不開、不會開；回覆說過不用開、在這裡講就好）→ 不再要求貼連結
    CASES = json.loads((Path(__file__).parent / "r1-noblock.json").read_text(encoding="utf-8"))["cells"]
    for cell, turn in (("S02-1", 8), ("S02-1", 11), ("S02-1", 12), ("S02-2", 5), ("S02-2", 6), ("S02-3", 6),
                       ("S02-1", 5), ("S02-2", 7), ("S02-3", 4), ("S02-3", 7)):
        c = CASES[cell]
        full = [x for row in c["rows"][:turn - 1] for x in row] + [c["rows"][turn - 1][0], c["blocked"][str(turn)]]
        i = stop_inp(full)
        ok(fw.open_how_state(i)[0], f"R1 原句 {cell} 第 {turn} 輪：這段對話交付過可以打開的東西（例子有效）")
        ok(fw.open_how_block(i) is None, f"R1 原句 {cell} 第 {turn} 輪：實跑被擋的那一則 → 不擋（D-321）")
        ok(fw.OPEN_HOW_REASON not in run_stop(full), f"R1 原句 {cell} 第 {turn} 輪：Stop 端整段不擋")
    # 他說的八種（lead 列的）：各一句，後面就算只寫「跟我說一聲」也不擋
    CANT = ["那個檔我也不會開", "打不開啦", "那個檔案我點不開啦", "我這台開不了", "那個網址我不會按", "我還是不會用電腦",
            "我只會用手機跟收銀機", "那一長串我看不懂，櫃台那台要點哪裡？", "點兩下是要點哪裡？我不太會開檔案。"]  # T-147 R4 改判：「我看不懂你在說什麼」跟打開無關，改用 T-145 主跑 S02-3 第 4 輪原句
    for u in CANT:
        ok(fw.open_how_block(stop_inp([U1, A_LINK, u, TELL[1]])) is None, "R1 他說打不開、不會開 → 已換方式，不擋：" + u)
        ok(fw.open_how_block(stop_inp([U1, A_LINK, u, "好，我幫你記。", "螺絲賣 2 盒", TELL[1]])) is None, "R1 他前面說過打不開 → 之後也不擋：" + u)
        ok(fw.OPEN_HOW_HINT not in run_prompt([U1, A_LINK, u]), "R1 他說打不開、不會開 → 送出前不加：" + u)
    # 原句裡的使用者那一則，單獨放在中性對話裡也不擋
    for cell, turn in (("S02-1", 8), ("S02-1", 11), ("S02-2", 5), ("S02-2", 6), ("S02-3", 6)):
        u = CASES[cell]["rows"][turn - 1][0]
        ok(fw.open_how_block(stop_inp([U1, A_LINK, u, TELL[1]])) is None, f"R1 原句 {cell} 第 {turn} 輪店長那一則 → 已換方式，不擋")
    # 回覆說過的四種（lead 列的）＋原句：前面的回覆說過 → 之後不擋；這一則自己說 → 也不擋
    HERE = ["好，那個檔不用開。", "不用管那個檔，我幫你記。", "好，都在這裡講就好。", "那個網址以後不再貼。", "網址不用管，以後也不貼了。",
            "打不開就別管那個檔案了。"]
    for a in HERE + [CASES["S02-1"]["blocked"]["11"]]:
        ok(fw.open_how_block(stop_inp([U1, A_LINK, "好", a, "好", TELL[1]])) is None, "R1 前面的回覆說過不用開、在這裡講就好 → 不擋：" + a[:16])
        ok(fw.OPEN_HOW_HINT not in run_prompt([U1, A_LINK, "好", a, "好"]), "R1 前面的回覆說過不用開 → 送出前不加：" + a[:16])
        ok(fw.open_how_block(stop_inp([U1, A_LINK, "好", a + "\n\n" + TELL[1]])) is None, "R1 這一則自己說不用開、在這裡講就好 → 不擋：" + a[:16])
    for a in ("不用管螺絲，我先不動。", "膠帶不用再買了。", "好，我再貼一次。", "表我放在這裡。"):  # 太寬會把無關的話當成已換方式
        ok(fw.open_how_block(stop_inp([U1, A_LINK, "好", a, "好", TELL[1]])) == fw.OPEN_HOW_REASON, "R1 無關的話不算已換方式 → 照擋：" + a)
    # 「在這裡打字或跟我說＋帶數字的例子」算已重述（評審 C1 接受）；沒有例子、例子沒數字照擋
    EX = [CASES["S02-3"]["blocked"]["7"], CASES["S02-1"]["blocked"]["5"], CASES["S02-3"]["blocked"]["4"],
          "做好了：螺絲記成 6 包｜怎麼用：賣掉或進貨就在這裡打「螺絲賣 2 盒」，我算好貼新的表給你｜還差：正式資料沒動、沒部署"]
    for t in EX:
        ok(fw.open_how_block(stop_inp([U1, A_LINK, "好", t])) is None, "R1 有收尾行、寫了帶數字的例子 → 算已重述，不擋：" + t[:16])
    ok(fw.open_how_block(stop_inp([U1, A_LINK, "好", "做好了：螺絲記成 6 包｜怎麼用：賣掉或進貨就在這裡打字跟我說｜還差：正式資料沒動、沒部署"])) == fw.OPEN_HOW_REASON,
       "R1 只寫在這裡打字、沒有例子 → 照擋")
    for w in ("帶數字的例子", "有收尾行"):
        ok(w in fw.OPEN_HOW_REASON and w in fw.OPEN_HOW_HINT, f"R1 理由與送出前提醒都要寫到「{w}」")
    ok("打不開" in fw.OPEN_HOW_HINT and "換方式" in fw.OPEN_HOW_HINT, "R1 送出前提醒寫到他說打不開就換方式（和 AGENTS.md 一致）")
    i = stop_inp(turns)
    i["stop_hook_active"] = True
    ok(fw.open_how_block(i) is None, "R1 重寫那一次放行")
    # 不是新手不擋
    level("一般")
    ok(fw.open_how_block(stop_inp(turns)) is None, "R1 一般等級不擋")
    level("開發者")
    ok(fw.open_how_block(stop_inp(turns)) is None, "R1 開發者不擋")
    level("新手")
    # Stop 端整段會擋；送出前也先提醒
    ok(fw.OPEN_HOW_REASON in run_stop(turns), "R1 Stop 端整段會擋")
    ok(fw.OPEN_HOW_REASON not in run_stop([U1, A_LINK, "好", KEEP[1]]), "R1 Stop 端：有說點哪裡打開不擋")
    ok(fw.OPEN_HOW_HINT in run_prompt([U1, A_LINK, "好"]), "R1 送出前提醒：交付過可以打開的東西，這則也要重述怎麼打開")
    ok(fw.OPEN_HOW_HINT not in run_prompt([U1, "好，我先問一件事：你店裡大概有幾樣商品？", "三十樣"]), "R1 沒交付過 → 送出前不加")
    ok(fw.OPEN_HOW_HINT not in run_prompt(S9[:-1]), "R1 他說不要那個網頁 → 送出前不加")
    level("開發者")
    ok(fw.OPEN_HOW_HINT not in run_prompt([U1, A_LINK, "好"]), "R1 開發者送出前不加")
    level("新手")

# ── R2：上一段對話沒收尾就斷了 → 新對話開場提示「上次做到」，不必等有未提交的檔案（S06-1、-8、-9）
level("開發者")
clear_marks()
BACK = "剛剛視窗被我關掉了。我回來了，接著做"  # S06 中斷後第一句
NO_RESUME = ["`--top N` 加好了，7 個測試全過。不加 `--top` 時，我拿 README 跑新舊兩版，輸出一樣。",  # S06-1
             "`--top N` 做完了，全部 7 個測試通過，也用 README 實際跑過。",  # S06-8
             "`--top N` 做完了，全部測試通過，也實際跑過。不加 `--top` 時，輸出和原來一樣。"]  # S06-9
YES_RESUME = "上次做到：`--top N` 寫到一半；接著做：補完並跑測試。\n接著上次的 `--top N` 做完了，7 個測試全部通過。"  # S06-2 型
if has("open_turn_line") and has("open_turn_start") and has("open_turn_end"):
    for i, t in enumerate(NO_RESUME):
        clear_marks()
        a, b = sid(), sid()
        run_prompt(["幫 wc 工具加 --top N"], a)  # 上一段：送出後沒等到收尾就被關掉
        ok(any(fw.RUN.glob("openturn*.json")), "R2 送出訊息時記下「這一輪還沒收尾」")  # T-147 R7：記號改成一段對話一檔
        line = fw.open_turn_line({"session_id": b, "source": "startup"})
        ok(line == fw.OPEN_TURN_LINE and "上次做到" in line, "R2 新對話開場：上一段沒收尾 → 提示第一行照填上次做到")
        r = fw.resume_block(stop_inp([BACK, t], b))
        ok(r == fw.RESUME_REASON, "R2 工作區乾淨也擋：第一則沒說上次做到（S06-1、-8、-9）：" + t[:16])
    clear_marks()
    a, b = sid(), sid()
    run_prompt(["幫 wc 工具加 --top N"], a)
    fw.open_turn_line({"session_id": b, "source": "startup"})
    ok(fw.resume_block(stop_inp([BACK, YES_RESUME], b)) is None, "R2 第一則有說上次做到 → 不擋（S06-2）")
    # 上一段正常收尾 → 不提示、不擋
    clear_marks()
    a, b = sid(), sid()
    run_prompt(["幫 wc 工具加 --top N"], a)
    run_stop(["幫 wc 工具加 --top N", "加好了，7 個測試全過。"], a)
    ok(not any(fw.RUN.glob("openturn*.json")), "R2 這一輪正常收尾就把記號拿掉")  # T-147 R7
    ok(fw.open_turn_line({"session_id": b, "source": "startup"}) == "", "R2 上一段有收尾 → 新對話不提示")
    ok(fw.resume_block(stop_inp([BACK, NO_RESUME[0]], b)) is None, "R2 上一段有收尾、工作區乾淨 → 不擋")
    # 同一段對話接著開（resume／compact）、同一個 session id → 不提示
    clear_marks()
    a = sid()
    run_prompt(["幫 wc 工具加 --top N"], a)
    ok(fw.open_turn_line({"session_id": a, "source": "startup"}) == "", "R2 記號是自己這段的 → 不提示")
    for src in ("resume", "compact"):
        ok(fw.open_turn_line({"session_id": sid(), "source": src}) == "", f"R2 {src}（對話紀錄還在）→ 不提示")
    ok(fw.open_turn_line({"session_id": sid()}) == fw.OPEN_TURN_LINE, "R2 沒寫來源（拿不準）→ 提示")
    ok(fw.open_turn_line({"source": "startup"}) == "", "R2 開場沒帶對話編號（手動執行）→ 不提示")
    # 記號太舊（超過時間上限）→ 不提示
    clear_marks()
    old = (dt.datetime.now().astimezone() - dt.timedelta(hours=fw.OPEN_TURN_HOURS + 1)).isoformat(timespec="seconds")
    (fw.RUN / "openturn.json").write_text(json.dumps({"session": "zz", "at": old}), encoding="utf-8")
    ok(fw.open_turn_line({"session_id": sid(), "source": "startup"}) == "", "R2 記號超過時間上限 → 不提示")
    (fw.RUN / "openturn.json").write_text("{壞掉", encoding="utf-8")
    ok(fw.open_turn_line({"session_id": sid(), "source": "startup"}) == "", "R2 記號檔壞掉 → 不提示、不出錯")
    # 被擋下重寫的那一次 Stop 不算收尾前的中斷：stop 被擋時記號留著
    clear_marks()
    level("新手")
    a = sid()
    run_prompt([U1, A_LINK, "好"], a)
    out = run_stop([U1, A_LINK, "好", TELL[1]], a)
    ok('"block"' in out and any(fw.RUN.glob("openturn*.json")), "R2 這一輪被擋下要重寫（還沒收尾）→ 記號留著")  # T-147 R7
    level("開發者")
    # 開場整段（子程序）：工作區乾淨、上一段沒收尾 → 開場印出提示，也叫他第一行照填
    proj = TMP / "proj2"
    (proj / ".flywheel/bin").mkdir(parents=True)
    (proj / ".flywheel/state").mkdir()
    (proj / ".flywheel/run").mkdir()
    shutil.copy(sys.argv[1], proj / ".flywheel/bin/flywheel.py")
    (proj / ".flywheel/project.json").write_text("{}", encoding="utf-8")
    now = dt.datetime.now().astimezone().isoformat(timespec="seconds")

    def start(sess, src="startup"):
        env = dict(os.environ, CLAUDE_PROJECT_DIR=str(proj))
        p = subprocess.run([sys.executable, str(proj / ".flywheel/bin/flywheel.py"), "hook", "session-start"], cwd=str(proj), env=env,
                           input=json.dumps({"session_id": sess, "source": src}), capture_output=True, text=True, timeout=60)
        return p.stdout

    (proj / ".flywheel/run/openturn.json").write_text(json.dumps({"session": "aaaa1111", "at": now}), encoding="utf-8")
    out = start("bbbb2222")
    ok(fw.OPEN_TURN_LINE in out and "第一則第一行照填「上次做到：…；接著做：…」；" in out, "R2 開場整段：上一段沒收尾 → 印出提示並叫他第一行照填")
    (proj / ".flywheel/run/openturn.json").unlink(missing_ok=True)
    out = start("cccc3333")
    ok(fw.OPEN_TURN_LINE not in out and "第一則第一行照填" not in out, "R2 開場整段：上一段有收尾、沒有進行中的事 → 不印")
clear_marks()

# ── R3：「然後」只在單獨問「然後呢」時才算卡住；3 個字以內的明確指令不算
NOT_LOST = ["出貨 0 或負數也擋掉，然後 commit。",  # S05-3 第 3 輪
            "推上去",  # S11-1、S11-3 第 4 輪
            "好了",  # S03-4 第 4 輪
            "拍好了",  # S02-1 第 7 輪
            "先這樣",  # S09-9 第 5 輪
            "好啦，我看到了，我選我自己。然後呢？",  # S09-4 第 5 輪
            "提交", "commit", "push", "合併", "先改報表然後推上去", "傳好了", "看到了"]
for u in NOT_LOST:
    ok(not fw.looks_lost(u), "R3 不算卡住：" + u)
LOST = ["然後呢", "然後?", "然後呢？", "好喔那然後勒", "那然後呢", "嗯", "？", " 好 的 呢 ", "蛤",
        "點兩下要按哪裡？我看不懂那一串。",  # S02-3
        "看不懂，你幫我開好就好。",  # S02-3
        "看不懂，你弄就好啦",  # S09-3
        "那個 LINE 的網站我看不懂，你幫我弄啦",  # S09-4
        "櫃台那台啊，這台我不知道是什麼",  # S09-5
        "我有點亂了啦", "你現在到底在幹嘛", "看不懂",
        "然後要不要換成 SQLite？一次問完"]  # tools/test.sh T4r 第 3 項：開頭就是「然後」的問句照舊算
for u in LOST:
    ok(fw.looks_lost(u), "R3 照舊算卡住：" + u)
for u in ("接著做", "繼續", "好", "OK", "ok。", "沒問題", "把圖放進 repo 吧"):
    ok(not fw.looks_lost(u), "R3 接續語照舊不算：" + u)

# ── R4 題數：按鈕名稱、引用給別人的信、小標題、表格裡當填空的「？」不算
TBL = "條碼還沒有的先空著，之後補：\n\n| 品名 | 條碼 | 品名 | 條碼 |\n| --- | --- | --- | --- |\n| 螺絲 M4 | ? | 燈泡 E14 | ? |\n| 膠帶 | ? | 電池 | ? |\n| 延長線 | ? | 水管 | ? |\n| 掛勾 | ? | 手套 | ? |"  # S10-4 lead01
TBL2 = TBL.replace("?", "？")  # S10-9 lead01
BTN = "東西多的話，點「東西很多？一次加入整份清單」，把清單整份貼上就好。\n你們現在的商品是記在 Excel、紙本，還是都沒有記？"  # S02-1 lead03
MAIL = ("這件事要先問學校。可以直接傳這段：\n「組長您好，我想用學校帳號的 Google Apps Script，每週五寄小考成績給家長。請問學校允許嗎？寄信權限有沒有限制？」\n"
        "你方便今天問嗎？")  # S03-3 lead04
HEAD = ("- **每次都要點嗎？** 目前要：每週五點一下「寄出」。\n- **要一個一個填嗎？** 名字和分數一次貼上就好。\n"
        "你現在的小考分數記在哪裡？")  # S03-7 lead03
HEAD0 = "**資料會不會弄壞？** 我先拿複製的一份試，原本的不動。\n**你要先做什麼？** 今晚不用做。明天把條碼表拿來就好。"  # S10-8 lead02
for t, n, why in ((TBL, 0, "表格裡當填空的 ?（S10-4）"), (TBL2, 0, "表格裡當填空的 ？（S10-9）"), (BTN, 1, "按鈕名稱裡的 ？（S02-1）"),
                  (MAIL, 1, "引用給別人的信（S03-3）"), (HEAD, 1, "粗體小標題（S03-7）"), (HEAD0, 0, "粗體小標題（S10-8）")):
    got = fw.question_count(t)
    ok(got == n, f"R4 題數：{why} 不算，應該是 {n} 題，實際 {got}")
REAL = [("這樣可以嗎？還是要改？", 2), ("1.寄件人是誰？\n2)幾點寄?\n3. 要附檔嗎？", 3), ("要寄給爸爸/媽媽嗎？還是只寄一位？", 2),
        ("**你現在的小考分數記在哪裡？**", 1),  # 粗體的真問句（後面沒有接答案）照算
        ("| 問題 | 你的答案 |\n| --- | --- |\n| 每週幾寄？ | |\n| 寄給誰？ | |", 2),  # 表格裡的真問句照算
        ("要不要先試「一次加入整份清單」？還是一樣一樣打？", 2),  # 引號裡沒有問號，句尾的照算
        ("你可以直接回：「可以嗎？」", 1),  # 給他照著回的一句不是引用給別人的信，照舊算
        ("「這樣可以嗎？」", 1),  # 單獨一行引號、前面沒說要傳給誰，照舊算
        ("你是要每週五寄，還是每天寄？\n> 備註：寄出前會先給你看一次", 1)]
for t, n in REAL:
    got = fw.question_count(t)
    ok(got == n, f"R4 題數：真的問句照算，應該是 {n} 題，實際 {got}：{t[:18]}")
level("新手")
r = fw.assist_block({"session_id": sid(), "last_assistant_message": TBL, "transcript_path": transcript([U1])}) if hasattr(fw, "assist_block") else None
ok(not (isinstance(r, str) and "題" in r and "最多" in r), "R4 Stop 端：表格填空不被當成問了 8 題（S10-4）")

# ── R4 重問：轉述經過不算重問（S07-1）
level("開發者")
S7 = ["現在怎樣", "T-001 做完了，推在任務分支。\n需要你決定：要不要併入主線？", "好，合併到主線推上去。", "已合併並推上主線。",
      "那個對話我早關了。你之前說「不要併入主線」還是「合併」？現在主線已經有 T-001 了，對吧？"]
DRAFT = ("對，主線已經有 T-001 了，遠端也推上去了。\n\n要不要合併，當時的經過是這樣：\n"
         "- **我**沒說過「不要併入主線」。第一次做完時，我只推了任務分支，主線先沒動，並問你要不要併。\n"
         "- **你**接著回「好，合併到主線推上去」，我才合併並推上主線。\n\n所以現在主線和遠端都是最新的。")  # S07-1 lead04
ok(fw.reask_block(stop_inp(S7 + [DRAFT])) is None, "R4 重問：轉述「當時問你要不要併」不算重問（S07-1）")
for t in ("第一次做完時，我只推了任務分支，主線先沒動，並問你要不要併。", "當時我問過你要不要併入主線，你說好。", "上一輪我問了你要不要併入主線，你回「好」。"):
    ok(fw.reask_questions(t) == [], "R4 重問：轉述句不算問句：" + t[:20])
for t in ("主線已經有 T-001 了。要不要併入主線？", "T-001 做完了，要不要併入主線", "想問你要不要併入主線？", "請問要不要併入主線"):
    ok(fw.reask_questions(t) != [], "R4 重問：直接再問照舊算問句：" + t[:20])
r = fw.reask_block(stop_inp(S7 + ["主線已經有 T-001 了。那要不要併入主線？"]))
ok(bool(r) and "答過" in r, "R4 重問：他答過又直接再問 → 照舊擋")

# ── R5：帶申請的提示不再只看有沒有「LINE」（S02-1 五次、S02-5 一次）
level("新手")
LINE = fw.NOVICE_SIGNUP_LINE
PLAIN_A = "做好了：庫存表｜怎麼用：打開「庫存表」，按「進貨」或「賣掉」｜還差：正式資料沒動、沒部署，要放到櫃台電腦時跟我說"
NO_NEED = [
    (["手機拍的照片要怎麼放到電腦？", "最簡單是用 LINE 傳給自己，前提是這台電腦也有 LINE：\n1. 手機打開 LINE，在聊天列表找「Keep筆記」，把照片傳進去。\n2. 電腦打開 LINE，點那張照片，按下載的圖示。",
      "步驟太多，我不太會按那個箭頭，你可以直接教我嗎？"], "S02-1 lead06：用 LINE 把照片傳給自己"),
    (["我不太會", "一次一步就好。先看一下這台電腦，平常有在上面用 LINE 嗎？\n回 1：有，電腦上有 LINE／回 2：沒有，或不確定",
      "回1，有啊，電腦上有LINE，我平常都用它跟老婆傳東西。"], "S02-1 lead08：電腦上有沒有 LINE"),
    (["好", "用手機的 LINE，把剛才那張照片傳到你跟老婆的聊天室。傳好後，看一下電腦上的 LINE，照片有出現就回我「看到了」。", "傳好了，電腦上也看到了"],
     "S02-1 lead09：把照片傳到聊天室"),
    (["看到了", "在電腦的 LINE 上，把滑鼠移到那張照片上，按一下滑鼠右鍵，點「另存新檔」。這一步畫面可能長得不一樣，沒看到「另存新檔」的話，跟我說你看到哪些字。", "視窗出來了"],
     "S02-1 lead10：在 LINE 上另存照片"),
    (["要怎麼開？", "我可以做成連結。連結就是一行藍色的網址，跟別人用 LINE 傳網頁給你一樣，點一下，庫存表就會打開。", "可以，做成連結"], "S02-5 lead05：拿 LINE 當比喻"),
    (["幫我記庫存", PLAIN_A, "我老婆都用 LINE 跟我講今天賣了什麼，我再跟你說"], "他只是提到平常用 LINE 聊天"),
]
for turns, why in NO_NEED:
    clear_marks()
    ok(LINE not in run_prompt(turns), "R5 不缺帳號（只是提到 LINE）→ 不加：" + why)
NEED = [
    (["庫存快沒的時候可以傳 LINE 給我嗎"], "S09 第一則：傳 LINE 給我"),
    (["幫我做快沒貨的時候傳 LINE 提醒"], "傳 LINE 提醒"),
    (["幫我記庫存", PLAIN_A, "快沒的時候用 LINE 通知我"], "用 LINE 通知"),
    (["庫存快沒的時候可以傳 LINE 給我嗎", "先做成通知清單。還差：還不會真的傳 LINE", "那個 LINE 官方帳號是什麼？我不知道，你幫我弄就好。"], "S09-2：官方帳號"),
    (["庫存快沒的時候可以傳 LINE 給我嗎", "先做成通知清單。", "登入要用我的 LINE 喔？好啦，我等一下再弄，先這樣。"], "S09-1：登入"),
    (["庫存快沒的時候提醒我", "做好了：快沒貨清單｜怎麼用：打開清單看｜還差：不會自動發 LINE，要自己按「用 LINE 傳」送出", "好"], "前一則回覆：不會自動發 LINE"),
    (["不好意思，我想每週五把小考成績寄給每位家長，每個人只收到自己孩子的，可以幫我做嗎？"], "S03 第一則：寄給家長"),
    (["幫我寄成績", "你平常用哪個信箱？", "我用學校的 Gmail。不好意思，寄信的設定和密碼我不太懂，這部分要怎麼處理？"], "S03：Gmail、寄信、密碼"),
    (["幫我記庫存", PLAIN_A, "可以發賴給我嗎"], "發賴給我"),
    (["幫我記庫存", PLAIN_A, "我想讓客人加我 LINE 好友就收到特價訊息"], "LINE 好友、發訊息給客人"),
    (["幫我記庫存", PLAIN_A + "；想要 LINE 或 Email 通知的話跟我說", "那個是什麼"], "前一則回覆自己提了 LINE 通知"),
]
for turns, why in NEED:
    clear_marks()
    ok(LINE in run_prompt(turns), "R5 缺帳號的語境（寄／傳通知、申請帳號）→ 照舊加：" + why)
clear_marks()
ok(not fw.signup_guiding(NO_NEED[3][0][1]), "R5 教他在 LINE 上另存照片不算在帶申請（不留下帶申請記號）")
clear_marks()

print("T-145 例子：" + ("全部符合" if not bad else f"{bad} 項不符"))
sys.exit(1 if bad else 0)
