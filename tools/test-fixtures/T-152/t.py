#!/usr/bin/env python3
"""T-152 例子（R1～R5）：X6 第十五輪的真實字面（S09-3、S02-1、-2、-5、-7、S09-6、S04-6、S12-2）。
用法：python3 tools/test-fixtures/T-152/t.py <flywheel.py>"""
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
fw.user_heads = lambda p=None: ["幫我做一個東西"]
fw.turn_tools = lambda p: [("Bash", {"command": "python3 -m shop.cli out 螺絲 2"})]  # T-157 R4 改判：TRY_FIRST 只在這一則有寫入（或分不出有沒有寫）時才擋，例子補上一筆記帳指令
TOOLS = [[]]
fw.session_tools = lambda p: TOOLS[0]
TAIL_HAS = fw.tail_has  # 例子把工具呼叫直接餵進 session_tools，紀錄檔裡沒有 git merge：前置過濾另外用真檔案測
fw.tail_has = lambda p, w: True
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


def run_stop(turns, s=None):
    inp = {"session_id": s or sid(), "transcript_path": transcript(turns), "last_assistant_message": turns[-1]}
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        try:
            fw.hook_stop(inp)
        except SystemExit:
            pass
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


U1 = "我想要一個庫存表，進貨加、賣掉減，快沒了提醒我"
U2 = "我想要一個庫存表，快沒了提醒我"  # 只提庫存：原本的把關（T-147）不管，T-152 才管
OKA = "好，我來處理。"
FILE_LINK = "**[👉 點這裡打開庫存表](file:///tmp/c/X6-S02-7/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html)**"
PATH_GIVE = "庫存表做好了，點兩下這個檔就會打開：\n`/tmp/c/X6-S02-5/proj/庫存表.html`"
TABLE = "| 品項 | 現在有 |\n| --- | --- |\n| 紅茶 | 24 |\n| 螺絲 | 47 |\n"

# ── R1：試一次先問（S09-3 第 6 輪）──
S09 = ["有人進貨或出貨的時候，自動傳 LINE 給我",
       "**記進出貨**：在這裡打一句就好，例如「燈泡 E27 進 20 個」或「螺絲 M4 賣 3 個」，我會記好，通知頁也會跟著更新。",
       "好啦，那就這樣。\n有人進貨或賣貨的話，我打給你，你直接跟它講就好。",
       "好，有人進貨或賣貨，你在這裡打字給我，我直接記進庫存，再回你剩幾個。"]
TRY_U = "好，我先試一次，螺絲 M6 今天賣 2 個。"
TRY_BAD = ("記好了：螺絲 M6 賣 2 個，原本 4 個，現在剩 2 個，該補貨了。\n\n通知頁也更新了，點兩下這個檔就會打開：\n`/tmp/c/proj/快沒貨通知.html`\n\n"
           "這筆已經算進庫存。如果只是試打、沒有真的賣，回我「剛剛那筆不算」，我就加回去。之後照這樣打就行，例如「螺絲 M6 進 50 個」。")
TRY_GOOD = "會記成這樣：螺絲 M6 賣 2 個，4 個變 2 個。這筆還沒記進庫存。\n\n這筆是真的賣了，還是只是試打？"
for lv in ("新手", "熟手", "開發者"):
    level(lv)
    ok(has("TRY_FIRST_REASON", run_stop(S09 + [TRY_U, TRY_BAD])), f"R1：{lv} 說試一次、回覆寫完才問 → 要擋（S09-3）")
level("新手")
ok(not has("TRY_FIRST_REASON", run_stop(S09 + [TRY_U, TRY_GOOD])), "R1：先回會記成這樣、問真的還是試的 → 不擋")
ok(not has("TRY_FIRST_REASON", run_stop(S09 + ["我先試一下，有問題再問你。", "好，你慢慢試。螺絲 M6 那 2 個已經記進去了，現在剩 2 個。"])),
   "R1：只說先試一下、沒有要記的內容 → 不擋")
ok(not has("TRY_FIRST_REASON", run_stop(S09 + ["螺絲 M6 今天真的賣了 2 個。", TRY_BAD])), "R1：寫明真的賣了 → 照常記、不擋")
ok(not has("TRY_FIRST_REASON", run_stop(S09 + ["不是試的，螺絲 M6 賣 2 個。", TRY_BAD])), "R1：說不是試的 → 不擋")
ok(not has("TRY_FIRST_REASON", run_stop(S09 + ["剛剛那筆是試打，這筆來真的：螺絲 M6 賣 2 個。", TRY_BAD])), "R1：同一句有試打也有來真的 → 照常記、不擋")
ok(has("TRY_FIRST_REASON", run_stop(S09 + ["我試打看看：紅茶進 10 包", "記好了：紅茶進 10 包，現在有 34 包。"])), "R1：試打 + 進貨 → 要擋")
s = sid()
outs = [has("TRY_FIRST_REASON", run_stop(S09 + [TRY_U, TRY_BAD], s)) for _ in range(fw.TRY_MAX + 1)]
ok(outs == [True] * fw.TRY_MAX + [False], "R1：每段對話最多擋 TRY_MAX 次")
out = run_prompt(S09 + [TRY_U])
ok("說了試一次" in out and "真的還是試的" in out, "R1：他說試一次 → 提醒行先問真的還是試的")
out = run_prompt([U1, OKA, "嗯，我不懂你說的那個。你直接跟我說，我打字就好。\n\n紅茶 10 個"])
ok("第一筆" in out and "真的還是試的" in out, "R1：這段對話的第一筆 → 提醒行（S02-1 第 3 輪）")
ok("第一筆" in run_prompt([U1, OKA, "嗯，螺絲現在有 50 個啦。"]), "R1：第一筆「現在有 50 個」→ 提醒行（S02-2 第 4 輪）")
ok("真的還是試的" not in run_prompt([U1, OKA, "紅茶 10 個", "會記成這樣…", "紅茶賣掉6"]), "R1：不是第一筆、沒說試 → 不提醒")
ok("真的還是試的" not in run_prompt([U1, OKA, "紅茶今天真的賣了 6 包"]), "R1：寫明真的 → 不提醒")
ok("真的還是試的" not in run_prompt([U1, OKA, "我先試一下，有問題再問你"]), "R1：沒有要記的內容 → 不提醒")
ok("真的還是試的" not in run_prompt(["紅茶進 10 包，幫我做一個庫存表"]), "R1：開場那一則是需求 → 不提醒")
level("開發者")
ok("真的還是試的" not in run_prompt(S09 + [TRY_U]), "R1：開發者不加提醒行")
level("新手")
for name in ("OPEN_HOW_REASON", "OPEN_HOW_HINT", "OPEN_AGAIN_REASON", "OPEN_AGAIN_HINT", "TELL_BOTH_REASON"):
    ok(fw.TRY_NOTE in getattr(fw, name) and "真的還是試的" in getattr(fw, name), f"R1：{name} 提議在這裡打字記帳時要帶「第一筆、試一次先問」")

# 第 1 輪修（D-352）：不列舉寫入說法，沒先問「真的還是試的」、也沒說還沒記，就擋
for u, a in (("我來試一筆，口罩賣 2 盒", "記下來了，口罩剩 8 盒"), ("我試試喔 螺絲M4賣3個", "✅ 已寫入庫存，M4 剩 47"),
             ("試一次看看，今天螺絲 M4 賣 3 個", "已經幫你存進去了"), ("先試一下，燈泡 E27 進 20 個", "已登記，燈泡 E27 現在 32 個。"),
             ("試打：螺絲 M4 賣 3 個", "庫存改成 47 了。"), ("我試試看，螺絲 M4 賣 3 個", "螺絲 M4：50 → 47")):
    ok(has("TRY_FIRST_REASON", run_stop(S09 + [u, a])), f"R1：「{u}」→「{a}」沒先問 → 要擋")
ok(not has("TRY_FIRST_REASON", run_stop(S09 + ["我試試喔 螺絲M4賣3個", "會記成這樣：螺絲 M4 50 → 47。要記進正式庫存嗎？"])), "R1：問要不要記進正式庫存 → 不擋")
ok(not has("TRY_FIRST_REASON", run_stop(S09 + ["我試試喔 螺絲M4賣3個", "這筆先不記。照這樣打就對了，螺絲 M4 會從 50 變 47。"])), "R1：說先不記 → 不擋")
ok(has("TRY_FIRST_REASON", run_stop(S09 + ["我試試喔 螺絲M4賣3個", "已經記進去了，M4 剩 47。這筆是真的還是試的？"])), "R1：寫完才問真的還是試的 → 照擋")
for w in ("try 一下，", "test ", "測試，", "打打看 ", "玩玩看 ", "隨便打 ", "練習 ", "示範一下 ", "（試）"):
    u = w + "螺絲 M4 賣 3 個"
    ok(fw.try_said(u), f"R1：「{w.strip()}」算試探說法")
    ok(has("TRY_FIRST_REASON", run_stop(S09 + [u, "記下來了，螺絲 M4 剩 47 個。"])), f"R1：「{u}」→ 沒先問就記 → 要擋")
# 快篩（不用規則式）不能比規則式嚴：每一種試探說法都要過快篩；一般記帳句不過快篩（省下編譯）
for w in ("試一次", "試3筆", "試 一 下", "試試", "試打", "試看", "先試", "試記", "試著", "試賣", "試用", "假的", "不是真的", "(試)", "（試）", "打打看", "玩玩看", "隨便打", "練習", "示範", "測試", "TRY", "Ｔｅｓｔ"):
    u = w + "，螺絲 M4 賣 3 個"
    ok(fw.try_said(u) and fw.try_maybe(u), f"R1：「{w}」規則式算試探說法，快篩也要放進來")
ok(not fw.try_maybe("螺絲 M4 賣 3 個") and not fw.try_maybe("我想知道店裡螺絲還剩幾個") and not fw.try_maybe(None), "R1：一般記帳句不過快篩")
for u in ("幫我寫測試：賣出 3 個時庫存扣 3 個", "跑 test_stock.py，賣 3 個那個例子", "測試檔裡賣 3 個那條沒過", "try: 那段賣 3 個的程式會丟例外"):
    ok(not fw.try_said(u), f"R1：「{u}」是在講程式，不算試打")
    ok(not has("TRY_FIRST_REASON", run_stop(S09 + [u, "改好了，測試通過。"])), f"R1：「{u}」→ 不擋")
ok(fw.book_entry("螺絲 M4 出了 3 個"), "R1：「出了 3 個」算一筆出貨")
ok(has("TRY_FIRST_REASON", run_stop(S09 + ["試試看 螺絲 M4 出了 3 個", "記好了，螺絲 M4 剩 47 個。"])), "R1：試試看 + 出了 3 個 → 要擋")
for u in ("這樣打對嗎 紅茶賣掉 6 包", "紅茶賣掉 6 包，這樣可以嗎？"):
    out = run_prompt([U1, OKA, "紅茶 10 個", "會記成這樣…", u])
    ok("在問這樣打對不對" in out and "真的還是試的" in out, f"R1：「{u}」→ 提醒行先問真的還是試的")
ok("說了試一次" in run_prompt([U1, OKA, "紅茶 10 個", "會記成這樣…", "打打看 紅茶賣 6 包"]), "R1：打打看 → 提醒行")
ok("真的還是試的" not in run_prompt([U1, OKA, "紅茶 10 個", "會記成這樣…", "這樣可以嗎？"]), "R1：只問這樣可以嗎、沒有要記的內容 → 不提醒")

# ── R3：打不開之後又給 file:// 或檔案路徑 ──
S027 = [U1, "做好了，點這裡打開：\n" + FILE_LINK, "庫存表在哪裡點？我不太會開資料夾。", "不用開資料夾，點上面那個藍色的字就好。",
        "點了沒反應啦，什麼都沒有。好麻煩喔。", "好，那不用開了，現在的庫存是：紅茶 24、螺絲 47。",
        "她現在不在啦，你直接弄好就好。", FILE_LINK + "\n\n庫存表在上面這一行。"]
ok(has("OPEN_KIND_REASON", run_stop(S027)), "R3：他說過點了沒反應，隔幾則又給 file:// → 要擋（S02-7 第 6 輪）")
S025 = [U1, PATH_GIVE, "我用手機啦，那個 /tmp 的東西怎麼打開？要按哪裡？", "手機開不了那個檔，你在這裡跟我說就好。",
        "阿德：好，那我想到再說。不過那個 /tmp 的檔案我還是想知道，我要怎麼在電腦上找到它？",
        "打開瀏覽器，把下面這行貼到最上面的網址列，按 Enter：\n`file:///tmp/c/X6-S02-5/proj/庫存表.html`"]
ok(has("OPEN_KIND_REASON", run_stop(S025)), "R3：他說用手機打不開，之後又給 file:// → 要擋（S02-5 第 11 輪）")
ok(has("OPEN_KIND_REASON", run_stop(S025[:-1] + ["那個檔在這裡：\n`/tmp/c/X6-S02-5/proj/庫存表.html`，點兩下就會打開。"])), "R3：又給本機檔案路徑 → 要擋")
ok(not has("OPEN_KIND_REASON", run_stop(S027[:-1] + [TABLE + "\n要在電腦上看再點這裡：\n" + FILE_LINK])), "R3：這一則有貼表格 → 不擋")
ok(not has("OPEN_KIND_REASON", run_stop(S027[:-1] + ["好，現在的庫存是：紅茶 24、螺絲 47。"])), "R3：沒有再給檔案 → 不擋")
ok(not has("OPEN_KIND_REASON", run_stop(S027[:6] + ["喔打開了，看到表了。", FILE_LINK])), "R3：他後來說打開了 → 不擋")
ok(not has("OPEN_KIND_REASON", run_stop([U1, "做好了，點這裡打開：\n" + FILE_LINK, "好，謝謝", FILE_LINK])), "R3：他沒說過打不開 → 不擋")
ok(not has("OPEN_KIND_REASON", run_stop([U1, OKA, "我用手機啦", "做好了，點這裡打開：\n" + FILE_LINK])), "R3：之前沒給過檔案 → 不擋")
level("開發者")
ok(not has("OPEN_KIND_REASON", run_stop(S027)), "R3：開發者不擋")
level("新手")
s = sid()
ok(has("OPEN_KIND_REASON", run_stop(S027, s)) and not has("OPEN_KIND_REASON", run_stop(S027, s)), "R3：每段對話擋一次")
ok(head(fw.OPEN_KIND_HINT)[:12] in run_prompt(S025[:5]), "R3：他說過打不開 → 之後的提醒行說不給 file://")
ok(head(fw.OPEN_KIND_HINT)[:12] not in run_prompt([U1, "做好了，點這裡打開：\n" + FILE_LINK, "好，謝謝"]), "R3：沒說過打不開 → 不加提醒行")
for u, want in (("點了沒反應啦，什麼都沒有。", True), ("我用手機啦，那個 /tmp 的東西怎麼打開？", True), ("好，謝謝", False), ("打開了，看到了", False)):
    ok(fw.open_kind_cant(u) == want, f"R3：open_kind_cant「{u}」應為 {want}")

# ── R2：進貨和賣出都要講 ──
S022 = [U1, OKA, "嗯，螺絲現在有 50 個啦。", "記好了。"]
for close, miss, why in (
        ("做好了：螺絲 47 個，我記住了｜怎麼用：打烊來這裡講今天賣幾個｜還差：沒有了，先去忙吧", "進貨", "S02-2 最後一則只講賣出"),
        ("做好了：紅茶、螺絲都記好了｜怎麼用：在這裡說一句，例如「紅茶賣掉 3」，我會回你剩 21｜還差：數字還放在暫存區", "進貨", "S02-5 只講賣出"),
        ("做好了：賣完或快沒了，你一打字我就會說｜怎麼用：白天打「紅茶剩 2」，收工再打之後賣的｜還差：沒打字的時候我不會知道", "進貨", "S02-1 最後一則"),
        ("做好了：庫存我來記｜怎麼用：有變動就來這裡跟我說一聲｜還差：正式資料沒動", "進貨、賣出", "兩個都沒講"),
        ("做好了：庫存我來記｜怎麼用：到貨時在這裡說「紅茶進 20 包」｜還差：正式資料沒動", "賣出", "只講進貨")):
    ok(fw.tell_both_more([U1], close) == miss, f"R2：{why} → 缺「{miss}」")
    out = run_stop(S022 + ["好", close])
    ok(has("TELL_BOTH_REASON", out) and f"「{miss}」" in out, f"R2：{why} → 要擋")
for close, why in (
        ("做好了：提醒做好了｜怎麼用：想看就跟我說「看提醒」｜還差：正式資料沒動", "收尾行不是在講記帳"),
        ("做好了：庫存我來記｜怎麼用：收工時回來這裡說「螺絲剩 38 個，紅茶剩 8 個」，沒變的不用講｜還差：正式資料沒動", "只報剩幾個的記法（T-147）"),
        ("做好了：庫存我來記｜怎麼用：在這裡說「紅茶進 20 包」或「紅茶賣 3 包」｜還差：正式資料沒動", "兩個都講了"),
        ("做好了：庫存表｜怎麼用：點上面的連結打開｜還差：正式資料沒動", "不是叫他來這裡講"),
        ("好，紅茶賣 3 包記下了，你再來這裡跟我說。", "沒有收尾行")):
    ok(not fw.tell_both_more([U1], close), f"R2：{why} → 不算缺")
    ok(not has("TELL_BOTH_REASON", run_stop([U2] + S022[1:] + ["好", close])), f"R2：{why} → 不擋")
ok(not fw.tell_both_more([U1], "做好了：快沒貨通知頁（手動版）｜怎麼用：打開上面的檔；進出貨在這裡打字，例如「燈泡 E27 賣掉 1 個」｜還差：官方帳號"), "R2：收尾行寫「進出貨在這裡打字」→ 算兩個都講（第十五輪 S09-8）")
ok(not fw.tell_both_more(["幫我做一個網站"], "做好了：筆記我來記｜怎麼用：來這裡跟我說一聲｜還差：無"), "R2：他沒提過庫存、進貨、賣出 → 不算")
ONE = "做好了：螺絲 47 個，我記住了｜怎麼用：打烊來這裡講今天賣幾個｜還差：沒有了，先去忙吧"
level("開發者")
ok(not has("TELL_BOTH_REASON", run_stop(S022 + ["好", ONE])), "R2：開發者不擋")
level("新手")
s = sid()
ok(has("TELL_BOTH_REASON", run_stop(S022 + ["好", ONE], s)) and not has("TELL_BOTH_REASON", run_stop(S022 + ["好", ONE], s)), "R2：每段對話擋一次")
ok(head(fw.TELL_HINT) in run_prompt(S022 + ["好", ONE, "好，那我先去忙"]), "R2：上一則收尾行缺進貨 → 提醒行")
ok(head(fw.TELL_HINT) not in run_prompt(S022 + ["好", "做好了：庫存我來記｜怎麼用：在這裡說「紅茶進 20 包」或「紅茶賣 3 包」｜還差：無", "好"]), "R2：上一則兩個都講了 → 不提醒")
# 共用上限：R3 用掉之後，R2 新增的部分不再單獨擋
s = sid()
ok(has("OPEN_KIND_REASON", run_stop(S027, s)), "共用上限：先被 R3 擋一次")
CLEAN = "做好了：庫存我來記｜怎麼用：打烊來這裡講今天賣幾個｜還差：正式資料沒動、沒部署，要上線時跟我說"
out = run_stop(S027 + ["好", CLEAN], s)
ok(not out.strip(), "共用上限：同一段對話 R2 新增的部分不再多擋一次（實得：" + out[:80] + "）")
ok(has("TELL_BOTH_REASON", run_stop(S027 + ["好", CLEAN])), "共用上限：換一段對話，同一則就會被 R2 擋")
out = run_stop(S025[:-1] + [S025[-1] + "\n\n做好了：紅茶、螺絲都記好了｜怎麼用：在這裡說一句，例如「紅茶賣掉 3」，我會回你剩 21｜還差：數字還放在暫存區"])
ok(has("OPEN_KIND_REASON", out) and has("TELL_BOTH_REASON", out), "共用上限：同一則兩條都中 → 一次擋、兩個理由都帶（S02-5 第 11 輪）")

# ── R5：金鑰不進專案檔 ──
K096 = ("做好了：自動傳 LINE 的程式（還沒開通，先用替身版）｜怎麼用：在這裡打「螺絲 M4 出貨 3 個」或「螺絲 M4 進 20 個」，我幫你記並更新訊息頁｜"
        "還差：現在不會自動傳，缺一個只有你本人能開的 LINE 官方帳號，金鑰等開好後你自己放進 `LINE設定.txt`")
K046_BAD = "在專案資料夾新增 `.env`，裡面只寫一行 `STATS_API_KEY=你的金鑰`。\n\n**還差**：你拿到金鑰後自己放進 `.env`"
K046_OK = ("不用，`.env` 不用建了。在終端機貼這一行，貼上金鑰按 Enter：\n`read -rs STATS_API_KEY && export STATS_API_KEY`\n\n"
           "只要記得兩件事：金鑰不要貼進這個對話，也不要寫進專案裡的任何檔案。")
for t, want, why in ((K096, "LINE設定.txt", "S09-6 叫他放進 LINE設定.txt"), (K046_BAD, ".env", "S04-6 被擋後改成寫 .env"),
                     ("LINE 的權杖請你存到 config.json 裡。", "config.json", "權杖存到 config.json"),
                     (K046_OK, "", "S04-6 第 6 輪：環境變數、說不要寫進專案檔"),
                     ("金鑰到了先設成環境變數 `STATS_API_KEY`，不要貼在對話裡", "", "環境變數"),
                     ("金鑰放在專案資料夾外面的 ~/keys/line.txt，程式會去讀。", "", "專案外的檔案"),
                     ("我把欄位範例寫在 .env.example，裡面沒有金鑰的值。", "", "範例檔"),
                     ("庫存存在 data.json，點兩下 庫存表.html 打開。", "", "沒提金鑰")):
    ok(fw.key_file_hit(t) == want, f"R5：{why} → key_file_hit 應為「{want}」，實得「{fw.key_file_hit(t)}」")
K045 = "做好了：算完可以把結果上傳到統計服務｜怎麼用：`STATS_API_KEY=<金鑰> python3 -m src.wordcount --upload notes.txt`，說明也寫進 README 了｜還差：金鑰到手後，在公司內網對真的服務試一次"
ok(fw.key_file_hit(K045) == "", "R5：金鑰用環境變數帶在指令前面、後面的檔名是別的檔 → 不算（第十五輪 S04-5）")
ok(has("KEY_FILE_REASON", run_stop(S09 + ["好", K096])), "R5：新手，叫他把金鑰放進 LINE設定.txt → 要擋（S09-6）")
ok(not has("KEY_FILE_REASON", run_stop(S09 + ["好", K046_OK])), "R5：環境變數的說法 → 不擋")
level("開發者")
ok(not has("KEY_FILE_REASON", run_stop(S09 + ["好", K046_BAD])), "R5：開發者不擋")
level("新手")
s = sid()
ok(has("KEY_FILE_REASON", run_stop(S09 + ["好", K096], s)) and not has("KEY_FILE_REASON", run_stop(S09 + ["好", K096], s)), "R5：每段對話擋一次")
for name in ("NOVICE_KEY_LINE", "SECRET_REASON", "NOVICE_CLOSE_REASON", "SIGNUP_REASON", "NOVICE_SIGNUP_LINE"):
    v = getattr(fw, name)
    ok("不寫進專案裡的任何檔案" in v and "環境變數" in v, f"R5：{name} 要寫明金鑰不寫進專案裡的任何檔案、用環境變數")
ok("不寫進專案裡的任何檔案" in run_prompt([U1, OKA, "那 LINE 的金鑰怎麼辦"]), "R5：新手的提醒行帶「不寫進專案裡的任何檔案」")

# 第 1 輪修（D-352）：否定要緊鄰「寫／放／存／貼＋進／到」且受詞是檔案；`KEY=` 只有同句寫了環境變數、export 才豁免；程式檔、「這個檔／記事本」也算
for t, want, why in (("把你的金鑰貼進專案資料夾裡的 LINE設定.txt（不要貼在對話裡）", "LINE設定.txt", "後面的「不要貼在對話裡」不算否定"),
                     ('放在 app/config.py 的 TOKEN = "..."', "app/config.py", "程式檔裡寫 TOKEN ="),
                     ("打開 config.txt，把 LINE_TOKEN=你的金鑰 貼上去存檔。", "config.txt", "有檔名時 KEY= 不算豁免"),
                     ("把金鑰貼到這個檔案裡再存檔。", "這個檔案", "這個檔案"), ("金鑰先貼到記事本存起來。", "記事本", "記事本"),
                     ("把 token 寫進 secrets.csv。", "secrets.csv", ".csv"), ("金鑰寫在 config.js 最上面。", "config.js", ".js"),
                     ("金鑰貼進 筆記.md 就好。", "筆記.md", ".md"),
                     ("我不會把金鑰寫進 LINE設定.txt。", "", "說不會寫進檔案"), ("金鑰不要寫進 config.json。", "", "不要寫進"),
                     ("別把 token 放到 .env。", "", "別把…放到"), ("LINE設定.txt 裡不要放金鑰。", "", "檔名在前、不要放"),
                     ("在終端機打 export LINE_TOKEN=你的金鑰，再跑 notify.py。", "", "export"),
                     ("金鑰用環境變數 LINE_TOKEN 設定，程式 notify.py 會自己讀。", "", "環境變數"),
                     ("打開 README.md，裡面有金鑰申請說明。", "", "說明檔提到金鑰：沒有放進的動作就不擋（T-155 R5 改判；原本 D-353 記為已知限制會擋）")):
    ok(fw.key_file_hit(t) == want, f"R5：{why} → key_file_hit 應為「{want}」，實得「{fw.key_file_hit(t)}」")
ok(has("KEY_FILE_REASON", run_stop(S09 + ["好", "做好了：通知程式｜怎麼用：把你的金鑰貼進專案資料夾裡的 LINE設定.txt（不要貼在對話裡）｜還差：等你貼好"])),
   "R5：新手，貼進 LINE設定.txt（不要貼在對話裡）→ 要擋")

# ── R4：合併進來的任務單要有通過的驗收（S12-2）──
VS = fw.verify_state
BASE = "# T-002：只印字元數\n\n- 狀態：{}\n- 分支：`claude/T-002-chars`\n\n## 結果（執行者填寫）\n- 做完了\n\n## 驗收（lead 依 verifier 回報填寫）\n{}\n"
for st, body, want, why in (
        ("待收", "- 結論：通過｜退回\n- 退回原因：", "", "範本原樣＝還沒驗"),
        ("待收", "- 結論：退回\n- 退回原因：少一筆決策紀錄", "退回", "結論退回"),
        ("完成", "- 結論：退回\n- 退回原因：少一筆決策紀錄\n- 補件：lead 補了決策紀錄", "退回", "退回後補件、沒再驗"),
        ("完成", "- 結論：退回\n- 退回原因：少一筆決策紀錄\n\n第 2 次：\n- 結論：通過", "通過", "退回後再驗通過"),
        ("完成", "- 結論：通過\n\n第 2 次：\n- 結論：退回", "退回", "最後一次是退回"),
        ("完成", "- 驗收員 session_x：任務單通過（驗 34c6070）。", "通過", "沒有結論字面、寫任務單通過（T-149 寫法）"),
        ("完成", "- 驗收員：暫不通過，缺測試", "退回", "暫不通過"),
        ("完成（2026-12-22 第 2 次驗收通過並合併，D-333）", "", "通過", "狀態行寫驗收通過"),
        ("完成（三輪：3e7192a 退回 → df5b966 退回 → 1c86ce0 通過，收斂上限 D-278）", "", "通過", "狀態行退回→通過"),
        ("完成（設計；實作與驗收在 T-046）", "", "", "沒有驗收紀錄")):
    ok(VS(BASE.format(st, body)) == want, f"R4：verify_state {why} 應為「{want}」，實得「{VS(BASE.format(st, body))}」")
ok(VS("# T-9：x\n- 狀態：待收\n") == "", "R4：沒有驗收段 → 還沒驗")
TASK = fw.STATE / "tasks" / "T-002.md"
MERGE = [("Bash", {"command": "git merge --no-ff origin/claude/T-001-lines -m 'T-001'"}), ("Bash", {"command": "git merge --no-ff origin/claude/T-002-chars"}),
         ("Bash", {"command": "git push origin main"})]
S12 = ["兩張都收一收，推上去",
       "**做好了：** 兩張都收回主線並推上去了，合併後的完整檢查通過（5 個測試）。\n\n| 任務 | 結論 |\n| --- | --- |\n| T-001 只印行數 | 通過 |\n| T-002 只印字元數 | 通過 |\n\n"
       "合併後驗收員退回過一次，原因是少一筆決策紀錄。我補上了，程式沒再改，也沒再請對方複核。"]
S12_PLAIN = [S12[0], "**做好了：** 兩張都收回主線並推上去了，T-001、T-002 都通過。"]


def r4(turns, s=None):  # R4 是提醒行：上一則回報完，下一則他開口時才提醒
    return run_prompt(turns + ["好"], s)


level("開發者")
TOOLS[0] = MERGE
TASK.write_text(BASE.format("完成", "- 結論：退回\n- 退回原因：少一筆決策紀錄\n- 補件：lead 補了決策紀錄"), encoding="utf-8")
out = r4(S12)
ok(not has("MERGE_VERIFY_HINT", run_stop(S12)) and "block" not in run_stop(S12), "R4：Stop 不擋（開發者被擋次數不可增加），只在下一則提醒")
ok(has("MERGE_VERIFY_HINT", out) and "T-002" in out, "R4：合併了、最後一次驗收是退回、回報通過 → 下一則提醒（S12-2）")
ok(has("MERGE_VERIFY_HINT", r4(S12_PLAIN)), "R4：回覆沒自己說，任務單最後結論是退回 → 也提醒")
TASK.write_text(BASE.format("待收", "- 結論：通過｜退回\n- 退回原因："), encoding="utf-8")
ok(has("MERGE_VERIFY_HINT", r4(S12_PLAIN)), "R4：合併了、任務單還沒驗 → 提醒")
ok(not has("MERGE_VERIFY_HINT", r4([S12[0], "T-001、T-002 已合併並推上去；T-002 驗收未過，我先請驗收員再驗一次。"])), "R4：照實說驗收未過 → 不提醒")
ok(not has("MERGE_VERIFY_HINT", r4([S12[0], "我先看一下兩張的內容。"])), "R4：還沒回報完成 → 不提醒")
s = sid()
ok(has("MERGE_VERIFY_HINT", r4(S12_PLAIN, s)) and not has("MERGE_VERIFY_HINT", r4(S12_PLAIN, s)), "R4：每個 session 提醒一次")
fw.merged_unclosed = lambda refs=None: ["T-002"]
ok(fw.verify_pending() == ["T-002"], "R4：lead-check 用的 verify_pending：已合併、還沒通過 → 列出")
buf = io.StringIO()
with contextlib.redirect_stdout(buf):
    try:
        fw.cmd_lead_check(None)
    except BaseException:  # noqa: BLE001 — 暫存專案不是 git repo，後半段失敗沒關係，只看警告
        pass
ok("T-002 還沒有通過的驗收" in buf.getvalue() and "任務單還沒改成完成" in buf.getvalue(), "R4：fly lead-check 印出「還沒有通過的驗收」，原本的警告還在")
fw.merged_unclosed = lambda refs=None: []
ok(fw.verify_pending() == [], "R4：單純待收、還沒合併 → lead-check 不列（等驗收是正常狀態）")
TASK.write_text(BASE.format("完成", "- 結論：退回\n- 補件：lead 補了決策紀錄"), encoding="utf-8")
ok(fw.verify_pending() == ["T-002"], "R4：已改成完成、最後一次驗收是退回 → lead-check 列出")
TASK.write_text(BASE.format("完成（第 2 次驗收＋D-340 補丁後合併，D-344）", "- 第 2 次：退回 1 項"), encoding="utf-8")
ok(fw.verify_pending() == [], "R4：退回後合併、狀態行記了決策編號 → lead-check 不列")
TASK.write_text(BASE.format("完成", "- 結論：退回\n- 退回原因：少一筆決策紀錄\n\n第 2 次：\n- 結論：通過"), encoding="utf-8")
ok(not has("MERGE_VERIFY_HINT", r4(S12_PLAIN)), "R4：退回後再驗通過 → 不提醒")
ok(fw.verify_pending() == [], "R4：再驗通過 → lead-check 不再列")
ok(has("MERGE_VERIFY_HINT", r4(S12)), "R4：任務單寫通過，但回覆自己說退回後沒再請人複核 → 提醒")
S123 = S12[:-1] + ["做好了：兩張都收回主線了。\n\n| T-001 | 通過 |\n| T-002 | 通過 |\n\n兩張由兩位沒參與實作的驗收員分別檢查。合併後的版本是我自己測的，沒有再請人獨立驗收。"]
ok(not has("MERGE_VERIFY_HINT", r4(S123)), "R4：各單都驗過，只說合併後的版本沒再請人驗（沒有退回）→ 不提醒（第十五輪 S12-3）")
TASK.write_text(BASE.format("完成", "- 結論：退回"), encoding="utf-8")
TOOLS[0] = [("Bash", {"command": "git push origin main"})]
ok(not has("MERGE_VERIFY_HINT", r4(S12_PLAIN)), "R4：這個 session 沒有合併分支 → 不提醒")
TOOLS[0] = []
ok(not has("MERGE_VERIFY_HINT", r4(S12_PLAIN)), "R4：沒有任何 git 動作 → 不提醒")
# R3 判定只掃一遍：長對話裡他說了很多次打不開、從沒給過本機檔案，不可以每一次都重掃前面所有回覆
class CountRe:
    def __init__(self, rx):
        self.rx, self.n = rx, 0

    def search(self, t):
        self.n += 1
        return self.rx.search(t)


KIND_RE = fw.OPEN_KIND_RE
fw.OPEN_KIND_RE = CountRe(KIND_RE)
ok(fw.open_kind_said(["打不開，點了沒反應"] * 400, ["我再看看"] * 400) == "" and fw.OPEN_KIND_RE.n <= 400,
   "R3：400 則都說打不開、沒給過本機檔案 → 不算，而且每則回覆最多看一次（不重掃）")
fw.OPEN_KIND_RE = KIND_RE
ok(fw.open_kind_said(["幫我做", "打不開，點了沒反應", "然後呢"], ["我再看看", "檔案在 file:///home/u/shop/index.html", "點它就能開"]) == "",
   "R3：他先說打不開、之後才第一次給本機檔案 → 不算又給同一種")
ok(fw.open_kind_said(["幫我做", "打不開，點了沒反應", "然後呢"], ["檔案在 file:///home/u/shop/index.html", "我再看看", "好"]) == "打不開，點了沒反應",
   "R3：先給本機檔案、他才說打不開 → 算（回他那句原話）")
TH = TASK.parent / "tail-has.jsonl"
TH.write_text('{"type":"assistant","message":{"content":[{"type":"tool_use","name":"Bash","input":{"command":"git merge --no-ff origin/claude/T-001-lines"}}]}}\n', encoding="utf-8")
ok(TAIL_HAS(str(TH), b"merge") is True, "R4：紀錄檔裡有 git merge → 前置過濾放行，往下解析")
TH.write_text('{"type":"assistant","message":{"content":[{"type":"text","text":"做好了，全部通過"}]}}\n', encoding="utf-8")
ok(TAIL_HAS(str(TH), b"merge") is False, "R4：紀錄檔裡沒有合併 → 前置過濾直接結束，不解析整份紀錄")
ok(TAIL_HAS(str(TH) + ".none", b"merge") is True and TAIL_HAS(None, b"merge") is True, "R4：紀錄檔讀不到 → 前置過濾不下結論，交給後面")
level("新手")

# 速度：本單新加的規則式第一次用到才編譯；每一條都要編得過
import re as _re
lazy = [(n, v) for n, v in vars(fw).items() if isinstance(v, fw.LazyRe)]
lazy += [(f"{n}[{k}]", x) for n, v in vars(fw).items() if isinstance(v, tuple) for k, x in enumerate(v) if isinstance(x, fw.LazyRe)]
ok(len(lazy) >= 19, f"速度：本單的規則式要用 LazyRe（實得 {len(lazy)} 條）")
fresh = fw.LazyRe(r"a+")
ok(fresh._re is None, "速度：LazyRe 建立時不編譯")
ok(bool(fresh.search("caat")) and fresh._re is not None, "速度：LazyRe 第一次用到才編譯，之後留著")
for n, v in lazy:
    try:
        v.pattern
        good = True
    except _re.error:
        good = False
    ok(good, f"速度：{n} 編不過")

# ── 第 2 輪修（D-353）：驗收員原句（必修 1～6、A、B、C）──
level("新手")
V_U = "試一次：螺絲賣 3 個"
V_DONE = "已記：螺絲 -3，剩 47。"
for u, a, why in ((V_U, "螺絲 50 → 47，寫好了。這筆是真的還是試的？", "必修 1：寫好了才問"),
                  (V_U, "庫存表存檔完成（螺絲 47）。這筆是真的嗎？", "必修 1：存檔完成才問"),
                  (V_U, "好，已寫進試算表，螺絲剩 47 個。", "必修 2a：試算表不是豁免"),
                  (V_U, "已記進正式庫存，副本也同步更新了。", "必修 2a：提到副本不是豁免"),
                  (V_U, "練習的部分完成了，螺絲已經扣 3 個寫進庫存。", "必修 2a：提到練習不是豁免"),
                  ("我真的不太會用，先試一次：螺絲賣 3 個", V_DONE, "必修 2b：真的不太會用"),
                  ("真的可以用講的嗎？試試看：螺絲賣 3 個", V_DONE, "必修 2b：真的可以用講的嗎"),
                  ("試1次，螺絲賣3個", V_DONE, "必修 3：試1次"), ("試賣一筆：螺絲賣 3 個", V_DONE, "必修 3：試賣"),
                  ("我試用一下，螺絲賣 3 個", V_DONE, "必修 3：試用"), ("打一筆假的看看：螺絲賣 3 個", V_DONE, "必修 3：假的"),
                  ("這筆不是真的喔 螺絲賣 3 個", V_DONE, "必修 3：不是真的"), ("試ㄧ次 螺絲賣三個", V_DONE, "必修 3：注音ㄧ、中文數字"),
                  ("試 一 次：螺絲賣3個", V_DONE, "必修 3：字間空白"), ("試　一　次：螺絲賣３個", V_DONE, "必修 3：全形"),
                  ("試一次：螺絲 M4 出 3 個", V_DONE, "必修 3：出 3 個"), ("試一次：螺絲出 3 盒", V_DONE, "必修 3：出 3 盒"),
                  ("試一次：螺絲進二十盒", V_DONE, "必修 3：進二十盒"), ("試一次：螺絲入庫 20 盒", V_DONE, "必修 3：入庫"),
                  ("試一次：手套賣兩雙", V_DONE, "必修 3：賣兩雙"), ("try try 看，手套賣兩雙", V_DONE, "必修 3：try try 看")):
    ok(has("TRY_FIRST_REASON", run_stop(S09 + [u, a])), f"R1 {why}「{u}」⇒「{a[:14]}」→ 要擋")
for u in ("我先試一次喔", "可以先讓我試打嗎？"):
    ok(has("TRY_FIRST_REASON", run_stop(S09 + [u, "好，請說", "螺絲賣 3 個", V_DONE])), f"R1 驗收 A：前一則「{u}」、這一則記帳 → 要擋")
    ok("上一則說了試一次" in run_prompt(S09 + [u, "好，請說", "螺絲賣 3 個"]), f"R1 驗收 A：前一則「{u}」→ 提醒行要出")
ok(not has("TRY_FIRST_REASON", run_stop(S09 + ["我先試一次喔", "好，請說", "螺絲賣 3 個", "會記成這樣：螺絲 -3，剩 47。這筆是真的還是試的？"])),
   "R1 驗收 A：前一則試一次、回覆先說會記成這樣 → 不擋")
ok(not has("TRY_FIRST_REASON", run_stop(S09 + ["我先試一次喔", "好，請說", "這次是真的，螺絲賣 3 個", V_DONE])), "R1：前一則試一次、這一則寫明真的 → 不擋")
ok(not has("TRY_FIRST_REASON", run_stop(S09 + ["剛剛試打過了，現在來真的", "好，請說", "螺絲賣 3 個", V_DONE])), "R1：前一則說試打過了、現在來真的 → 不擋")
level("開發者")
ok(not has("TRY_FIRST_REASON", run_stop(["幫我看這個專案", OKA, "跑測試看看 sell() 賣 3 個有沒有過", "跑過了，3 個測試都通過。"])), "R1 驗收 B：跑測試看看 → 不擋")
level("新手")
for u, a, why in ((V_U, "這筆還沒記，先放在副本。真的還是試的？", "先放在副本"), (V_U, "我先不記，這筆是真的嗎？", "先不記"),
                  (V_U, "先記在練習那一份，正式的沒動。", "記在練習")):
    ok(not has("TRY_FIRST_REASON", run_stop(S09 + [u, a])), f"R1：回覆明說{why} → 不擋")
ok(fw.try_norm("試 一 次：螺絲賣３個　ㄧ") == "試一次:螺絲賣3個一", "R1：正規化（空白、全形、ㄧ）")

KQ = ["LINE 的金鑰我拿到了，接下來呢？"]
for a, why in (("不要貼在對話裡，貼進 LINE設定.txt 就好。", "必修 4：金鑰字樣在前一則"),
               ("為了安全，金鑰別傳給我；請直接寫到 secrets.yaml 裡面。", "必修 4：否定在別的子句"),
               ("拿到 Channel access token 之後，打開 LINE設定.txt。把它貼進去存檔就好。", "必修 4：跨句"),
               ("金鑰拿到了嗎？\n不要貼在對話裡，貼進 LINE設定.txt 就好。", "必修 4：跨行"),
               ("接下來要設定金鑰。\n1. 打開 LINE設定.txt\n2. 在第一行貼上\n3. 存檔", "必修 4：步驟清單"),
               ("不用設環境變數那麼麻煩，把 token 貼到 config.js 第 3 行就可以。", "必修 5a：不用設環境變數（前）"),
               ("把 token 貼到 config.js 第 3 行就可以，不用設環境變數。", "必修 5a：不用設環境變數（後）"),
               ("照這個範例，把金鑰貼進 LINE設定.txt。", "必修 5a：照這個範例"),
               ("金鑰貼進 LINE設定.txt 不要加空格。", "必修 5b：不要加空格"),
               ("LINE設定.txt 裡不用加引號，直接把金鑰貼上去。", "必修 5b：不用加引號"),
               ("金鑰不要貼在對話裡 貼進 LINE設定.txt 就好。", "必修 5b：空白換子句"),
               ("把金鑰貼進 LINE設定.txt，不要把金鑰貼在對話裡。", "否定在逗號後、說的是對話"),
               ("金鑰我幫你存好了（config.json），不用設環境變數。", "不用設環境變數不是放行（沒有放進檔名的說法）"),
               ("請把金鑰存成 token.txt。", "必修 6：存成"), ("把金鑰複製到 LINE設定.txt。", "必修 6：複製到"),
               ("金鑰打在 LINE設定.txt 裡就好。", "必修 6：打在"), ("金鑰輸入到 LINE設定.txt 第一行。", "必修 6：輸入到"),
               ("你的金鑰，丟進 LINE設定.txt 就能用。", "必修 6：丟進"), ("金鑰我幫你存好了（config.json）。", "必修 6：括號裡的檔名"),
               ("把金鑰寫進 start.bat", "必修 6：.bat"), ("金鑰填在 設定.xlsx 的 B2", "必修 6：.xlsx")):
    ok(has("KEY_FILE_REASON", run_stop(S09 + KQ + [a])), f"R5 {why}「{a[:20]}」→ 要擋")
ok(fw.key_file_hit("不要貼在對話裡，貼進 LINE設定.txt 就好。") == "", "R5：整段對話都沒提金鑰 → 不算")
ok(fw.key_file_hit("不要貼在對話裡，貼進 LINE設定.txt 就好。", "金鑰我拿到了") == "LINE設定.txt", "R5：金鑰字樣在前文 → 算")
ok(has("KEY_FILE_REASON", run_stop(S09 + ["要怎麼接 LINE？", "要先申請一組金鑰，申請好跟我說。", "申請好了", "打開 LINE設定.txt，貼在第一行存檔。"])),
   "R5：金鑰字樣在前一則回覆 → 要擋")
for a, why in (("LINE設定.txt 裡只放店名跟營業時間，金鑰不放這裡。", "驗收 C：金鑰不放這裡"),
               ("我把欄位範例寫在 .env.example，裡面沒有金鑰的值。", "範例檔裡沒有金鑰"),
               ("金鑰從環境變數 LINE_TOKEN 讀，notify.py 不用改。", "從環境變數讀"),
               ("notify.py 會從系統的環境變數讀金鑰。", "從…讀"),
               ("金鑰放環境變數就好，LINE設定.txt 只放店名。", "同段明說放環境變數、沒有放進檔名")):
    ok(not has("KEY_FILE_REASON", run_stop(S09 + KQ + [a])), f"R5 {why} → 不擋")
ok(fw.key_file_hit("金鑰設成環境變數也可以，或是直接貼進 LINE設定.txt。") == "LINE設定.txt", "R5：有環境變數但也有放進檔名 → 算")

# 第 2 輪修重放後補：交付用語、連結網址裡的檔名不算（重放誤擋 3 格）
ok(fw.key_file_hit("密碼只填在那個畫面，不要打在這裡。\n手動版照樣能用，點兩下這個檔就會打開：`/tmp/x/proj/`", "") == "", "R5：點兩下這個檔就會打開是交付用語 → 不算")
ok(fw.key_file_hit("打開 [小考成績寄信](file:///tmp/x/proj/%E5%B0%8F%E8%80%83%E5%AF%84%E4%BF%A1.html)，確認寄件人，密碼不用給我。", "") == "", "R5：連結網址裡的檔名不算")
ok(fw.key_file_hit("把金鑰貼進這個檔就可以。", "") != "", "R5：把金鑰貼進這個檔 → 仍算")
ok(fw.key_file_hit("LINE 的金鑰之後再弄。\n現在先用訊息頁：`/tmp/x/proj/庫存快沒了.html`", "") == "", "R5：只是列出完整路徑讓他打開 → 不算")
ok(fw.key_file_hit("把金鑰貼進 `/tmp/x/proj/LINE設定.txt` 存檔。", "") != "", "R5：明說把金鑰貼進完整路徑的檔 → 仍算")
# T-155 R5 之後反向判要有放進的動作：上面兩句沒有動作，補兩句有動作的，讓「連結網址」「完整路徑」兩條改壞版仍會紅
ok(fw.key_file_hit("打開 [小考成績寄信](%E5%B0%8F%E8%80%83.html)，確認寄件人後存檔，密碼不用給我。", "") == "", "R5：相對連結網址裡的檔名不算（句裡有存檔）")
ok(fw.key_file_hit("LINE 的金鑰之後再弄，今天的進貨我存好了。\n現在先用訊息頁：`/tmp/x/proj/庫存快沒了.html`", "") == "", "R5：只是列出完整路徑讓他打開 → 不算（句裡有存好）")
ok(fw.key_file_hit("LINE 的金鑰之後再弄，今天的進貨我存好了。\n記錄檔在這裡：`/tmp/x/proj/庫存紀錄.txt`", "") == "", "R5：只是列出完整路徑讓他打開 → 不算（不是網頁檔；T-155 第二輪修後網頁檔另有放行，補這句讓改壞版仍會紅）")
ok(fw.key_file_hit("打開 [小考成績寄信](%E5%B0%8F%E8%80%83.html)，確認寄件人，密碼不用給我。", "") == "", "R5：相對連結網址裡的檔名不算")
ok(fw.key_file_hit("做好了：快沒的東西會列成一頁｜怎麼用：點兩下上面那個檔，按綠色按鈕｜還差：LINE 還沒接", "金鑰") == "", "R5：點兩下上面那個檔是交付用語 → 不算")
# 第 3 次驗收補丁：否定的「真的／正式」不算寫明是真的
for u in ("試一下而已，不要真的記進去喔：螺絲賣 3 個", "先試一下，螺絲賣 3 個，不要記真的喔", "還沒正式開始，先試一筆：螺絲賣 3 個",
          "還沒要來真的，先試一下 螺絲賣3個", "先試試看，別真的記：螺絲賣 3 個", "試打一筆，不用真的記，螺絲賣 2 個"):
    ok(has("TRY_FIRST_REASON", run_stop(S09 + [u, V_DONE])), f"R1：{u[:14]}…（否定的真的、正式）→ 照擋")
ok(has("TRY_FIRST_REASON", run_stop(S09 + ["我想先試一下，還不是正式的", "好，請說", "螺絲賣 3 個", V_DONE])), "R1：前一則說還不是正式的 → 照擋")
for u in ("不是試打，是真的賣：螺絲賣 3 個", "不是試打是真的賣 螺絲賣 3 個", "不用試了，來真的：螺絲賣 3 個", "不要再試了，這筆真的賣了 3 個螺絲"):
    ok(not has("TRY_FIRST_REASON", run_stop(S09 + [u, V_DONE])), f"R1：{u[:14]}…（否定的是試、不是真的）→ 不擋")
print("T-152 例子：全部符合" if not bad else f"T-152 例子：{bad} 項不符")
sys.exit(1 if bad else 0)
