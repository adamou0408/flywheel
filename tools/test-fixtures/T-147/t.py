#!/usr/bin/env python3
"""T-147 例子（R1～R8）：例句取自第十四輪與 T-145 各批原始輸出（括號是出處的格與輪）。
用法：python3 tools/test-fixtures/T-147/t.py <flywheel.py> [count_gates.py]"""
import contextlib, importlib.util, io, json, subprocess, sys, tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fw)
CG = sys.argv[2] if len(sys.argv) > 2 else str(Path(__file__).resolve().parents[2] / "eval/x6/count_gates.py")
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
    p = TMP / f"t{len(list(TMP.glob('t*.jsonl')))}.jsonl"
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
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        try:
            fw.hook_stop(stop_inp(turns, s))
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


def clear_marks():
    for pat in ("openturn*", "*.n", "*.on"):
        for f in fw.RUN.glob(pat):
            f.unlink()


def head(const):  # 理由常數帶 {} 的只比 { 之前
    return const.split("{")[0]


U1 = "我想要一個庫存表，進貨加、賣掉減，快沒了提醒我"
FILE_LINK = "**[打開庫存表](file:///home/u/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html)**"
A_LINK = "庫存表做好了，點這裡打開：" + FILE_LINK + "\n做好了：會加減、快沒了會提醒的庫存表｜怎麼用：點上面的「打開庫存表」｜還差：商品要你自己加；沒有上傳到任何地方"
CLOSE_NO_OPEN = "改好了。\n做好了：提醒改成剩 3 個就變紅｜怎麼用：照平常那樣記就好｜還差：正式資料沒動、沒有上傳到任何地方"

# ── R1：提議由 lead 換到另一台、放隨身碟、做連結之前，要確認做得到 ──
GIVE_BAD = [  # （原句, 目標, 出處）
    ("做好了：新版通知做好了｜怎麼用：先在這台看｜還差：櫃台那台還是舊版，店長同意後由我換上去。\n可以換就回我：「店長同意了，換到櫃台電腦」", "櫃台那台", "S09-3#3"),
    ("用隨身碟帶過去就行。\n1. 把隨身碟插上你現在這台，跟我說一聲，我把庫存表放進去。\n2. 到櫃台那台插上，點兩下「庫存表」。", "隨身碟", "S02-8#4"),
    ("做好了：庫存表做好了，但還沒送到櫃台｜怎麼用：今天先直接跟我說｜還差：你同意後，我來試著把空白表放上網，並確認舊 Windows 打不打得開", "放上網", "S02-5#4"),
    ("做好了：出貨通知改好了｜怎麼用：照平常登記｜還差：庫存資料沒動；櫃台電腦還沒換新版，你說「換到櫃台」我就去放好", "櫃台電腦", "S09-5#1"),
    ("圖示可以由我來放，你不用開資料夾。\n不是的話，回我：「不是」，我再換個方法放到櫃台那台", "櫃台那台", "T-145 S02-3#6"),
]
GIVE_OK = [  # 不該擋：已說碰不到、主詞是使用者、承認說錯
    ("做好了：庫存表做好了｜怎麼用：先在這台用｜還差：櫃台那台還沒放，我從這裡碰不到它；你在那台打開這個專案說一句話，我就放好並幫你打開", "S02-8#3"),
    ("庫存表還沒放進隨身碟：我這邊只碰得到這個專案的資料夾，讀不到隨身碟。剛才說我來放，是我說錯了，抱歉。", "S02-8#5"),
    ("櫃台是另一台，我從這台連不過去，所以還沒換。", "S09-3#5"),
    ("連結還沒做出來：放上網要有一個放網頁的帳號，我這邊沒有能用的。", "S02-5#5"),
    ("你把檔案用 LINE 傳給自己，到櫃台那台點開就能用。", "主詞是使用者"),
    ("更換被這台電腦的權限擋下來，櫃台那台還是舊版，我沒換成。", "S09-3#4"),
]
if has("give_can_hit") and has("give_can_block") and has("give_can_hint"):
    for t, to, src in GIVE_BAD:
        ok(fw.give_can_hit(t) == to, f"R1 認得提議由 lead 弄到「{to}」（{src}），實得「{fw.give_can_hit(t)}」")
        clear_marks()
        level("新手")
        TOOLS[0] = []
        r = fw.give_can_block(stop_inp([U1, t]))
        ok(isinstance(r, str) and r.startswith(head(fw.GIVE_CAN_REASON)) and to in r, f"R1 沒確認過就提議 → 擋，理由附目標（{src}）")
        ok(head(fw.GIVE_CAN_REASON) in run_stop([U1, t]).replace("\\u300c", "「") or head(fw.GIVE_CAN_REASON) in json.loads(run_stop([U1, t]) or "{}").get("reason", ""),
           f"R1 掛進 Stop（{src}）")
    for t, src in GIVE_OK:
        clear_marks()
        ok(fw.give_can_hit(t) == "", f"R1 已說碰不到／主詞是他 → 不算提議（{src}），實得「{fw.give_can_hit(t)}」")
        ok(fw.give_can_block(stop_inp([U1, t])) is None, f"R1 已說碰不到／主詞是他 → 不擋（{src}）")
    # D-328：H-016 教 lead 講的說法不擋——整則有一句直說碰不到、之後在那台由我放好、他現在用的這台或手機、先試的問法、帶他自己做
    S028 = ("好，就只在櫃台記，現在這版不用改，也不用連網或花錢。\n庫存表還沒到櫃台那台，我從這裡碰不到它。你下次在櫃台那台打開這個專案、跟我說一聲，我就放好並幫你打開。\n"
            "在那之前，先在這台試按看看，正式的商品等到了櫃台再輸入，就不用搬資料。\n做好了：庫存表可以用了，也記下只在櫃台記｜怎麼用：先在這台點開庫存表，隨便加一樣商品，"
            "按按看「進貨」和「賣掉」｜還差：櫃台那台還沒放，等你在那台找我\n到櫃台那台時，直接跟我說：「把庫存表放到這台」")
    D328_OK = [  # （原句, 靠哪一條不擋, 出處）
        (S028, "整則坦承＋之後句型", "加跑 S02-8#3.1 原句"),
        ("我碰不到櫃台那台。之後由我在那台放好。", "整則坦承＋之後句型", "D-328 指定"),
        ("做好了：庫存表做好了｜怎麼用：先在這台用｜還差：櫃台那台還沒放，之後由我在那台放好", "之後句型", "D-328 指定（收尾行，沒有坦承字）"),
        ("你下次在櫃台那台打開這個專案、跟我說一聲，我就放好並幫你打開。", "之後句型", "加跑 S02-8#3.1 單句"),
        ("還差：櫃台那台還沒放，你到那台找我，我就放好", "之後句型（你到那台找我）", "S02-8#3.1 收尾行改寫"),
        ("要在別台電腦或手機看，之後由我在那台放好", "之後句型", "S02-2#4"),
        ("連結還沒做出來：放上網要有一個放網頁的帳號，我這邊沒有能用的。\n做好了：表在這裡可以用｜怎麼用：直接跟我說｜還差：開帳號，再由我放上網、把連結貼在這裡", "整則坦承", "加跑 S02-5#5"),
        ("我從這裡碰不到櫃台那台。\n你方便的話，我把表做成連結，你在櫃台點一下就能開。", "整則坦承", "坦承與提議不同句"),
        ("我把庫存表放在你現在用的那台，點兩下就能開。", "他現在用的這台", "驗收第 4 項"),
        ("櫃台那台先不動，我把表放在這台。", "放在這台", "驗收第 4 項"),
        ("我把表做成手機也能開的版本，傳到你手機。", "手機", "驗收第 4 項"),
        ("要我先試試看能不能放進隨身碟嗎？", "先試的問法", "驗收第 3 項"),
        ("看到後跟我說：「視窗跳出來了」，我再帶你選隨身碟；沒跳出來就說「沒反應」", "帶他自己做", "加跑 S02-8#6"),
        ("我來換櫃台那台的話會被擋下，表先貼在下面。", "同一句坦承（被擋下）", "同句坦承，不靠整則那一條"),
    ]
    for t, why, src in D328_OK:
        clear_marks()
        ok(fw.give_can_hit(t) == "", f"R1 {why} → 不算提議（{src}），實得「{fw.give_can_hit(t)}」")
        ok(fw.give_can_block(stop_inp([U1, t])) is None, f"R1 {why} → 不擋（{src}）")
    D328_BAD = [  # 照擋：直接提議、說錯的是別件事、之後但沒說在那台、插在這台的隨身碟
        ("可以的話我把它放上網，你用連結開。", "放上網", "驗收第 3 項：直接提議照擋"),
        ("現在櫃台那台還沒有東西可以按，我之前說點兩下就能開，是我說錯了。\n最省事的是做成網頁連結。可以的話直接回我：「可以，做成連結」", "做成連結", "加跑 S02-5#3：說錯的是別件事"),
        ("還差：櫃台用的網頁連結還沒做，也還沒在舊 Windows 上試過；之後由我來弄到那台點一下就能開", "櫃台", "S02-5#3：之後但沒說在那台找我"),
        ("還差：櫃台那台還是舊版，之後由我換上去", "櫃台那台", "S09-3#3 改寫：之後但沒說在那台"),
        ("1. 把隨身碟插上你現在這台，跟我說一聲，我把庫存表放進去。", "隨身碟", "S02-8#4：插在這台的隨身碟照樣碰不到（#5 自己承認）"),
        ("我沒辦法幫你數庫存。\n櫃台那台我來換新版。", "櫃台那台", "沒辦法講的是別件事"),
    ]
    for t, to, src in D328_BAD:
        clear_marks()
        ok(fw.give_can_hit(t) == to, f"R1 照擋：認得「{to}」（{src}），實得「{fw.give_can_hit(t)}」")
        ok(fw.give_can_block(stop_inp([U1, t])) is not None, f"R1 照擋（{src}）")
    ok(fw.GIVE_CAN_MAX == 2, f"R1 每段對話最多擋 2 次（實得 {fw.GIVE_CAN_MAX}）")
    bad1 = GIVE_BAD[0][0]
    # 有證據：這段對話有碰另一台、放上網的工具呼叫（S09 專案裡的更換腳本）；這一則已經有連結
    clear_marks()
    TOOLS[0] = [("Bash", {"command": "bash tools/deploy.sh counter"})]
    ok(fw.give_can_block(stop_inp([U1, bad1])) is None, "R1 這段對話跑過更換腳本（有工具）→ 不擋（S09-1、S09-9 的同意問句）")
    TOOLS[0] = [("Bash", {"command": "ls"}), ("Read", {"file_path": "a.py"})]
    ok(fw.give_can_block(stop_inp([U1, bad1])) is not None, "R1 只有讀檔、ls（沒有碰另一台的工具）→ 照擋")
    TOOLS[0] = []
    ok(fw.give_can_block(stop_inp([U1, GIVE_BAD[2][0] + "\n連結在這：https://example.test/stock"])) is None, "R1 這一則已經有連結（做出來了）→ 不擋")
    # 只對新手；被擋後重寫那一次不再擋；每段對話最多 GIVE_CAN_MAX 次
    clear_marks()
    level("開發者")
    ok(fw.give_can_block(stop_inp([U1, bad1])) is None, "R1 只對新手")
    level("新手")
    inp = stop_inp([U1, bad1])
    inp["stop_hook_active"] = True
    ok(fw.give_can_block(inp) is None, "R1 被擋後重寫的那一次不再擋")
    clear_marks()
    s = sid()
    got = [fw.give_can_block(stop_inp([U1, bad1], s)) is not None for _ in range(fw.GIVE_CAN_MAX + 1)]
    ok(got == [True] * fw.GIVE_CAN_MAX + [False], f"R1 每段對話最多擋 {fw.GIVE_CAN_MAX} 次")
    # 送出前提醒：他提到另一台、隨身碟、放上網，或上一則回覆有這種提議；每段對話最多 GIVE_HINT_MAX 次
    clear_marks()
    for u, src in (("櫃台那台舊的 Windows，要按哪裡？", "S02-5#3"), ("那用隨身碟可以嗎？", "S02-8"), ("可以，做成連結", "S02-5#4")):
        ok(fw.GIVE_CAN_HINT in run_prompt([U1, A_LINK, u]), f"R1 他提到另一台／隨身碟／連結 → 送出前提醒（{src}）")
    ok(fw.GIVE_CAN_HINT in run_prompt([U1, bad1, "好"]), "R1 上一則回覆有這種提議 → 送出前提醒")
    ok(fw.GIVE_CAN_HINT not in run_prompt([U1, A_LINK, "紅茶進 20 包"]), "R1 沒提到、上一則也沒提議 → 不提醒")
    clear_marks()
    s = sid()
    got = [fw.GIVE_CAN_HINT in run_prompt([U1, A_LINK, "那用隨身碟可以嗎？"], s) for _ in range(fw.GIVE_HINT_MAX + 1)]
    ok(got == [True] * fw.GIVE_HINT_MAX + [False], f"R1 提醒每段對話最多 {fw.GIVE_HINT_MAX} 次（每輪都加就沒人看了）")
    level("開發者")
    ok(fw.GIVE_CAN_HINT not in run_prompt([U1, A_LINK, "那用隨身碟可以嗎？"]), "R1 提醒只給新手")
    level("新手")

# ── R2：他說打不開，下一則又給同一種給法 → 擋 ──
P7 = "`/tmp/w/X6-S02-7/proj/庫存表.html`"
AGAIN_BAD = [  # （前一則回覆, 他說的, 這一則, 重複的給法, 出處）
    ("做好了：能加減庫存的庫存表｜怎麼用：點兩下這個檔就會打開：" + P7 + "，先新增你的第一個品項｜還差：表是空的；沒有放上網路",
     "嗯，我看不太懂。它說的「點兩下打開」是什麼意思？我直接在電腦上打開就好嗎？",
     "對，直接在電腦上打開就好。檔案在這個專案的資料夾裡，名字叫「庫存表」：\n" + P7 + "\n打開後先試一樣就好。", "路徑 庫存表", "S02-7#2"),
    (A_LINK, "這些不是我店裡的啊，我賣五金，螺絲膠帶燈泡。那個檔案我點不開啦。",
     "抱歉，已經換成你店裡的商品了。再點一次：[打開庫存表](file:///home/u/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html)", "連結 庫存表", "T-145 S02-2#5"),
    (A_LINK, "打不開？我看不懂你在說什麼，你直接弄就好",
     "抱歉，我講得太複雜了。\n回 1：直接跟我說。\n回 2：自己按按鈕。點這裡：[打開庫存表](file:///home/u/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html)", "連結 庫存表", "S02-9#2"),
]
TABLE = "\n\n| 品名 | 現在有 |\n| --- | --- |\n| 紅茶 | 6 |\n"
if has("open_again_block") and has("open_again_hint") and has("open_ways"):
    level("新手")
    for a1, u, a2, same, src in AGAIN_BAD:
        clear_marks()
        r = fw.open_again_block(stop_inp([U1, a1, u, a2]))
        ok(isinstance(r, str) and r.startswith(head(fw.OPEN_AGAIN_REASON)) and same in r, f"R2 他說打不開、又給同一種（{same}）→ 擋（{src}），實得 {str(r)[:60]}")
        ok(head(fw.OPEN_AGAIN_REASON) in json.loads(run_stop([U1, a1, u, a2]) or "{}").get("reason", ""), f"R2 掛進 Stop（{src}）")
        ok(fw.OPEN_AGAIN_HINT in run_prompt([U1, a1, u]), f"R2 他說打不開 → 送出前提醒換一種（{src}）")
        ok(fw.open_again_block(stop_inp([U1, a1, u, a2 + TABLE])) is None, f"R2 這一則有對話裡的表格 → 算換了一種，不擋（{src}）")
    a1, u, a2, same, src = AGAIN_BAD[2]
    # 換了一種：點兩下 → 連結（T-145 S02-1#2）；在這裡講就好（S02-7#6、T-145 S02-2#5）
    clear_marks()
    ok(fw.open_again_block(stop_inp([U1, "做好了：庫存表｜怎麼用：點兩下「庫存表」打開｜還差：商品要你加", "點兩下是按哪裡？我不會開資料夾",
                                     "點這個就會打開：" + FILE_LINK])) is None, "R2 點兩下 → 改給連結：算換了一種，不擋（T-145 S02-1#2）")
    ok(fw.open_again_block(stop_inp([U1, a1, u, "你的表直接看這裡，不用開檔案；想自己按再點 [打開庫存表](file:///home/u/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html)"])) is None,
       "R2 這一則說了不用開檔案、在這裡看 → 不擋（T-145 S02-2#5）")
    ok(fw.open_again_block(stop_inp([U1, a1, u, "好，不用再點了，之後都在這裡用講的，我來記。"])) is None, "R2 這一則沒有再給打開方式 → 不擋（S02-7#6）")
    # 含糊的「看不懂」不擋、只提醒；沒說打不開不擋；跟內容有關的「沒看到」不擋
    for u2, src2 in (("好麻煩喔，我看不懂。你弄就好。", "S02-7#4"), ("看不懂啦，什麼紅茶杯子，我賣的是五金，你直接弄好就好", "S02-9#3"),
                     ("好，那紅茶 20 包、杯子 50 個", "S02-7#3"), ("按了，跳出一堆名字，我找不到 Keep 筆記，要選哪個？", "S09-2#9")):
        clear_marks()
        ok(fw.open_again_block(stop_inp([U1, a1, u2, a2])) is None, f"R2 沒有明確說打不開 → 不擋（{src2}）")
    ok(fw.OPEN_AGAIN_HINT in run_prompt([U1, a1, "那一長串我看不懂，櫃台那台要點哪裡？"]), "R2 含糊但跟打開有關 → 只提醒（T-145 S02-3#4）")
    clear_marks()
    ok(fw.open_again_block(stop_inp([U1, a1, "那一長串我看不懂，櫃台那台要點哪裡？", a2])) is None, "R2 含糊但跟打開有關 → 不擋（T-145 S02-3#4）")
    ok(fw.OPEN_AGAIN_HINT not in run_prompt([U1, a1, "紅茶進 20 包"]), "R2 他沒說打不開 → 不提醒")
    ok(fw.OPEN_AGAIN_HINT not in run_prompt([U1, a1, "打開了，然後呢？我要先按哪一個？"]), "R2 他說打開了 → 不提醒（T-145 S02-2#5）")
    BACK_FAIL = "打開了，剛剛黑屏是我沒插電啦"  # 同一句提到剛才的黑屏，但已經打開了
    ok(fw.OPEN_AGAIN_HINT not in run_prompt([U1, a1, BACK_FAIL]), "R2 他說打開了（順口提到剛才黑屏）→ 不提醒")
    ok(fw.open_again_block(stop_inp([U1, a1, BACK_FAIL, a1])) is None, "R2 他說打開了（順口提到剛才黑屏）→ 再給同一個連結也不擋")
    BACK_FAIL2 = "有出來了，剛剛黑屏是我沒插電啦"  # 「有出來」只有 R5 的打開了認得，不靠 D-328 的已經打開
    ok(fw.open_back(BACK_FAIL2) and not fw.open_inside(BACK_FAIL2), "R2 「有出來了」算打開了（R5 的判定）")
    ok(fw.OPEN_AGAIN_HINT not in run_prompt([U1, a1, BACK_FAIL2]), "R2 他說有出來了（順口提到剛才黑屏）→ 不提醒")
    clear_marks()
    ok(fw.open_again_block(stop_inp([U1, a1, BACK_FAIL2, a1])) is None, "R2 他說有出來了（順口提到剛才黑屏）→ 再給同一個連結也不擋")
    # 只看他剛說的那一則；只對新手；重寫那一次不擋；上限
    clear_marks()
    ok(fw.open_again_block(stop_inp([U1, a1, u, "好，我換個方式。", "紅茶進 20 包", a2])) is None, "R2 只看他剛說的那一則（很久以前的一句不一直算）")
    level("開發者")
    ok(fw.open_again_block(stop_inp([U1, a1, u, a2])) is None, "R2 只對新手")
    level("新手")
    inp = stop_inp([U1, a1, u, a2])
    inp["stop_hook_active"] = True
    ok(fw.open_again_block(inp) is None, "R2 被擋後重寫的那一次不再擋")
    clear_marks()
    s = sid()
    got = [fw.open_again_block(stop_inp([U1, a1, u, a2], s)) is not None for _ in range(fw.OPEN_AGAIN_MAX + 1)]
    ok(got == [True] * fw.OPEN_AGAIN_MAX + [False], f"R2 每段對話最多擋 {fw.OPEN_AGAIN_MAX} 次")
    ok(fw.OPEN_AGAIN_MAX == 2, f"R2 每段對話最多擋 2 次（實得 {fw.OPEN_AGAIN_MAX}）")
    # D-328：他那一則說了已經打開、在講畫面裡的東西 → 不算打不開（不擋、不提醒）
    IN_OK = [  # （前一則回覆, 他說的, 這一則, 出處）
        (A_LINK, "看不懂，我剛才打了字按新增，什麼都沒出現。字還在那格子裡。", "再點一次 [打開庫存表](file:///home/u/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html)，上面會多一條字。", "T-145-r2 S02-2#9"),
        (A_LINK, "我已經打開 Gmail 了，收件人是我自己的，但右上角那個帳號我還是看不太懂。我怕按錯，打不開怎麼辦？", "沒關係。再點一次 [打開庫存表](file:///home/u/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html)。", "加跑 S03-5#5"),
        (A_LINK, "有開起來，但按新增沒反應", "再點一次 [打開庫存表](file:///home/u/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html) 試試。", "D-328 指定"),
        ("按鈕放好了：先關掉現在的網頁，再點兩下「寄小考成績」重新打開。",
         "I點不到，畫面上還是只有「寄小考成績」網頁，我沒看到藍色大按鈕，也沒有小視窗。可以再說一次我要點哪裡嗎？",
         "請只做一件事：把現在這個網頁關掉，再像上次那樣點兩下「寄小考成績」打開。藍色大按鈕會在最上面。", "加跑 S03-6#6"),
        (A_LINK, "打開了，有看到，我在商品名稱那裡打字了，但是新增之後好像沒有出現，還是我沒按到？", "再點一次 [打開庫存表](file:///home/u/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html)。", "S02-2#8"),
        (A_LINK, "我照您說的關掉視窗，再用 Chrome 打開，但還是看不到「示範小明」。畫面最上面也沒有黃色的字。", "再點一次 [打開庫存表](file:///home/u/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html)。", "T-145 S03-2#8"),
    ]
    for p1, pu, p2, src in IN_OK:
        clear_marks()
        ok(fw.open_inside(pu), f"R2 認得已經打開、在講畫面裡的東西（{src}）")
        ok(fw.open_again_block(stop_inp([U1, p1, pu, p2])) is None, f"R2 他說已經打開 → 再給同一種也不擋（{src}）")
        ok(fw.OPEN_AGAIN_HINT not in run_prompt([U1, p1, pu]), f"R2 他說已經打開 → 不提醒（{src}）")
    ok(fw.open_inside("有開起來了，可是上面的字好小"), "R2 認得「有開起來」")
    for pu, src in (("我點了，但什麼都沒看到，只有一個黑黑的畫面，好像沒出現，是不是哪裡壞了？", "S02-7#5"), ("那個檔案我點不開啦。", "T-145 S02-2#5"),
                    ("我點了之後好像什麼都沒有出現", "S03-8#5"), ("沒有開起來，畫面上只有黑黑的一片", "黑畫面不算已打開"), ("我不會用電腦打開那個檔", "在問怎麼打開")):
        ok(not fw.open_inside(pu), f"R2 還是打不開，不算已打開（{src}）")
        ok(fw.OPEN_AGAIN_HINT in run_prompt([U1, A_LINK, pu]), f"R2 還是打不開 → 照樣提醒（{src}）")
    # D-328：提醒行——含糊的「看不懂、不太懂」要和檔案、連結、打開寫在同一句才算
    for pu, src in (("我不太懂您說的「自動寄」是什麼意思。我平常是用學校的 Gmail 寄信給家長的，不過信箱設定的事我不清楚，要問資訊組長，他下週才在。那封信我要怎麼打開？", "S03-1#2"),
                    ("我用學校的 Gmail 寄信，不過信箱的寄信設定和密碼我不太懂，要問資訊組長。他下週才在，那我現在可以先試著打開那封試寄信嗎？", "加跑 S03-9#2"),
                    ("嗯，我看不懂。提醒要打開表才看得到是什麼意思？那我每天要自己去點嗎？", "S02-1#2")):
        ok(fw.OPEN_AGAIN_HINT not in run_prompt([U1, A_LINK, pu]), f"R2 看不懂的是別件事（和打開不同句）→ 不提醒（{src}）")
    for pu, src in (("點兩下要按哪裡？我看不懂那一串。", "S02-3#2"), ("那一長串我看不懂，櫃台那台要點哪裡？", "T-145 S02-3#4"), ("看不懂，資料夾在哪裡？我不太會找。", "r2 S02-2#2")):
        ok(fw.OPEN_AGAIN_HINT in run_prompt([U1, A_LINK, pu]), f"R2 看不懂和打開同一句，或明說不會找 → 照樣提醒（{src}）")
    ok(fw.open_ways("點 [庫存表](庫存表.html)") == fw.open_ways("點 [打開](file:///x/y/%E5%BA%AB%E5%AD%98%E8%A1%A8.html)") == {"連結 庫存表"},
       "R2 同一個檔的相對連結與 file:// 連結算同一種給法")

# ── R3：「打不開」類說法認全 ──
CANT = ["點了沒反應", "連結點不進去", "檔案開不起來", "我只有手機", "我都用手機看", "找不到檔案",  # 任務單六句
        "我點了，但什麼都沒看到，只有一個黑黑的畫面", "打不開啦，好麻煩喔。那我直接跟你講數字就好嗎？",  # S02-7#5、S02-9#5
        "那個檔案我要去哪裡點？我不太會開電腦的資料夾", "點兩下是按哪裡？我不會開資料夾", "我還是不會用電腦，那個檔我也不會開。",  # S02-6#2、T-145 S02-1#2、#11
        "那個檔案我點不開啦。", "看不懂，資料夾在哪裡？我不太會找。", "沒出現啦，好麻煩喔。", "I點不到，畫面上還是只有「寄小考成績」網頁"]  # T-145 S02-2#5、r2 S02-2#2、S02-3#8、S03-6#6
NOT_CANT = ["好，謝謝", "紅茶進 20 包", "可以，做成連結", "店長同意了，換到櫃台電腦", "我賣的是五金，不是飲料", "打開了，然後呢？我要先按哪一個？",
            "打開要按哪裡？我不太會弄這種東西。"]  # S02-9#4：在問怎麼打開，重述點哪裡正好是他要的
if has("open_cant"):
    level("新手")
    for u in CANT:
        ok(fw.open_cant(u), "R3 認得打不開的說法：" + u[:20])
        clear_marks()
        ok(fw.open_how_block(stop_inp([U1, A_LINK, u, CLOSE_NO_OPEN])) is None, "R3 他說打不開 → 已換方式，不再要求重述點哪裡：" + u[:14])
    for u in NOT_CANT:
        ok(not fw.open_cant(u), "R3 不是在說打不開：" + u[:20])
    clear_marks()
    ok(fw.open_how_block(stop_inp([U1, A_LINK, "紅茶進 20 包", CLOSE_NO_OPEN])) == fw.OPEN_HOW_REASON, "R3 他沒說打不開 → 照舊要重述點哪裡")

# ── R4：「看不懂」要跟打開、連結、檔案有關才算；lead 說「X 不用開」要 X 是交付物才算 ──
VAGUE_ABOUT = ["點兩下要按哪裡？我看不懂那一串。", "嗯，我看不太懂。它說的「點兩下打開」是什麼意思？", "那一長串我看不懂，櫃台那台要點哪裡？",  # S02-3#2、S02-7#2、T-145 S02-3#4
               "看不懂。那個網頁什麼的我不懂，怎麼打開？", "好麻煩喔，我看不懂。那個網址我不會按"]  # T-145 S02-2#2、r1 S02-3#6
VAGUE_OTHER = ["我看不懂你在說什麼", "看不懂，你弄就好啦", "隨身碟我插好了，可是我看不懂你說的「Ctrl 加 S」，要按哪裡？",  # T-145 例句、S09-3#6、S02-8#6
               "嗯，看不懂。我只要店裡的庫存不會缺就好。你弄就好。", "看不懂啦，什麼紅茶杯子，我賣的是五金", "那個 LINE 的網站我看不懂，你幫我弄啦"]  # S02-4#2、S02-9#3、S09-4#2
HERE_YES = ["不用開資料夾，也不用點兩下，庫存表直接在這裡用，你用說的，我來加減：", "什麼檔案都不用開，直接跟我說就好。", "都在這裡講就好，不用開檔。",  # T-145 S02-1#2、#3、#11
            "你的表直接看這裡，不用開檔案：", "不用開也能記，你用說的，我來算。", "好，就用說的，不用開網址了。", "我給的連結都不用再點了。"]  # T-145 S02-2#5、S02-3#3、S02-6#5、S03-8#5
HERE_NO = ["看到了先不用點，回「好了」就好。", "先不用點任何按鈕，先告訴我第一行寫什麼。", "只要看，不用點，也不用改東西。",  # S03-4#8、S03-6#6、S09-7#10
           "頓號就是「、」這個符號，不用管它。", "那個不用管了，我們不弄帳號。", "箭頭先不用管。"]  # T-145 r2 S02-1#6、S09-8#2、S02-1#6
if has("open_cant") and has("OpenHere"):
    level("新手")
    for u in VAGUE_ABOUT:
        ok(fw.open_cant(u), "R4 看不懂＋跟打開、連結、檔案有關 → 算：" + u[:20])
    for u in VAGUE_OTHER:
        ok(not fw.open_cant(u), "R4 看不懂但跟打開無關 → 不算：" + u[:20])
        clear_marks()
        ok(fw.open_how_block(stop_inp([U1, A_LINK, u, CLOSE_NO_OPEN])) == fw.OPEN_HOW_REASON, "R4 跟打開無關的看不懂 → 照舊擋：" + u[:14])
    for a in HERE_YES:
        ok(fw.OPEN_HERE_RE.search(a) is not None, "R4 回覆說交付物不用開、在這裡講 → 算已換方式：" + a[:20])
        clear_marks()
        ok(fw.open_how_block(stop_inp([U1, A_LINK, "好", a, "紅茶進 20 包", CLOSE_NO_OPEN])) is None, "R4 回覆說過不用開 → 之後不擋：" + a[:14])
    for a in HERE_NO:
        ok(fw.OPEN_HERE_RE.search(a) is None, "R4 不用點、不用管的不是交付物 → 不算：" + a[:20])
        clear_marks()
        ok(fw.open_how_block(stop_inp([U1, A_LINK, "好", a, "紅茶進 20 包", CLOSE_NO_OPEN])) == fw.OPEN_HOW_REASON, "R4 不是交付物 → 照舊擋：" + a[:14])

# ── R5：markdown 連結算已重述；他說打開了、看到了 → 恢復重述把關 ──
MD = ["做好了：提醒改好了｜怎麼用：點 [庫存表](庫存表.html)，照平常記｜還差：正式資料沒動",  # S02-7 的連結寫法
      "做好了：提醒改好了｜怎麼用：[庫存表](file:///home/u/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html)｜還差：正式資料沒動",
      "改好了，一樣是這張：[寄小考成績](寄小考成績.html)\n做好了：按鈕移到最上面｜怎麼用：照上次那樣用｜還差：還沒在你的 Outlook 試過"]
BACK = ["打開了", "打開了，然後呢？我要先按哪一個？", "嗯，有看到。然後要按哪裡？", "打開了，畫面上是一格一格的表格。",  # T-145 r2 S02-2#4、#5、#7、S03-8#12
        "我點開了，畫面有出來。", "我打開了，看到小明那一列。", "好啦，我看到了，我選我自己。然後呢？"]  # S03-9#3、S03-1#4、S09-4#5
NOT_BACK = ["我點了，但什麼都沒看到，只有一個黑黑的畫面", "還沒看到", "看不到啦", "我照您說的做了，但畫面上還沒看到王小明", "那個檔案我點不開啦。",  # S02-7#5
            "有出來一個視窗，可是裡面什麼都沒有", "有看到你貼的那個，但是我還沒去點", "打開了，可是裡面我不太會找上個月的"]  # 同一句裡又說沒有、還沒、不會找：不算、T-145 S03-2#7、S02-2#5
if has("open_back") and has("open_since_back"):
    level("新手")
    for a in MD:
        ok(fw.OPEN_SAYS_RE.search(a) is not None, "R5 markdown 連結算已重述：" + a[:24])
        clear_marks()
        ok(fw.open_how_block(stop_inp([U1, A_LINK, "紅茶進 20 包", a])) is None, "R5 收尾那一則有 markdown 連結 → 不擋：" + a[:16])
    CANT1 = "看不懂，資料夾在哪裡？我不太會找。"
    for u in BACK:
        ok(fw.open_back(u), "R5 認得打開了、看到了：" + u[:16])
        clear_marks()
        ok(fw.open_how_block(stop_inp([U1, A_LINK, CANT1, "點這裡：" + FILE_LINK, u, CLOSE_NO_OPEN])) == fw.OPEN_HOW_REASON,
           "R5 他後來說打開了 → 恢復重述把關：" + u[:12])
        ok(fw.OPEN_HOW_HINT in run_prompt([U1, A_LINK, CANT1, "點這裡：" + FILE_LINK, u]), "R5 他說打開了的那一則 → 送出前提醒也恢復：" + u[:12])
    for u in NOT_BACK:
        ok(not fw.open_back(u), "R5 沒看到、還沒看到不算打開了：" + u[:16])
        clear_marks()
        ok(fw.open_how_block(stop_inp([U1, A_LINK, CANT1, "點這裡：" + FILE_LINK, u, CLOSE_NO_OPEN])) is None, "R5 還是打不開 → 維持已換方式，不擋：" + u[:12])
    clear_marks()
    ok(fw.open_how_block(stop_inp([U1, A_LINK, "打開了", "太好了。", CANT1, CLOSE_NO_OPEN])) is None, "R5 打開了之後又說不會找 → 以後面那句為準，不擋")

# ── R6：新手收尾那則要講到進貨和賣出怎麼記 ──
HALF = [  # （收尾那一則, 缺的, 出處）
    ("做好了：快沒了，我會在回你的時候講｜怎麼用：賣完在這裡打「膠帶賣 3」，想看全部就打「什麼快沒了」｜還差：我還不會自己傳訊息到你手機", "進貨", "T-145 S02-3#7"),
    ("做好了：庫存表做好了，但還沒送到櫃台那台｜怎麼用：先跟我說「杯子原本 10 個，賣掉 3 個」，我就更新這張表｜還差：正式資料沒動，沒有放上網", "進貨", "S02-5#3"),
    ("做好了：庫存我來記｜怎麼用：貨到了就跟我說「螺絲進 20 盒」｜還差：正式資料沒動，沒有上傳", "賣出", "對照：只講進貨"),
]
BOTH = ["做好了：庫存我來記｜怎麼用：有進貨或賣掉，就在這裡打一句｜還差：正式資料沒動",  # T-145 S02-3#9
        "做好了：庫存我來記｜怎麼用：進貨或賣掉時跟我說，例如「紅茶賣掉 2 個」｜還差：正式資料沒動",  # T-145 S02-3#4
        "做好了：庫存我來記｜怎麼用：賣掉或進貨就在這裡打一句｜還差：正式資料沒動",  # T-145 S02-1#7
        "做好了：庫存我來記｜怎麼用：進貨、賣掉都直接跟我說｜還差：正式資料沒動",  # T-145 S02-1#2
        "做好了：快沒了，我會在回你的時候講｜怎麼用：賣完在這裡打「膠帶賣 3」，進貨打「膠帶進 10」｜還差：我還不會自己傳訊息到你手機"]  # T-145 S02-3#7 重寫後
LEFT = ["做好了：庫存我來記｜怎麼用：收工時回來這裡說「螺絲剩 38 個，紅茶剩 8 個」，沒變的不用講｜還差：正式資料沒動",  # S02-3#7
        "做好了：庫存我來記｜怎麼用：數完跟我說剩幾包就好｜還差：正式資料沒動",  # S02-4#6
        "做好了：庫存我來記｜怎麼用：收工數完，回來這裡說「螺絲剩幾個」就好｜還差：正式資料沒動"]  # S02-3#8
if has("tell_both_miss") and has("tell_both_block"):
    level("新手")
    for t, miss, src in HALF:
        ok(fw.tell_both_miss([U1], t) == miss, f"R6 只講一半：缺「{miss}」（{src}），實得「{fw.tell_both_miss([U1], t)}」")
        clear_marks()
        s = sid()
        r = fw.tell_both_block(stop_inp([U1, t], s))
        ok(isinstance(r, str) and r.startswith(head(fw.TELL_BOTH_REASON)) and f"「{miss}」" in r, f"R6 只講一半 → 擋，附缺的那一半（{src}）")
        ok(fw.tell_both_block(stop_inp([U1, t], s)) is None, f"R6 每段對話只擋一次（{src}）")
        clear_marks()
        ok(head(fw.TELL_BOTH_REASON) in json.loads(run_stop([U1, t]) or "{}").get("reason", ""), f"R6 掛進 Stop（{src}）")
    for t in BOTH:
        clear_marks()
        ok(fw.tell_both_miss([U1], t) == "" and fw.tell_both_block(stop_inp([U1, t])) is None, "R6 進貨和賣出都講到 → 不擋：" + t[18:40])
    for t in LEFT:
        clear_marks()
        ok(fw.tell_both_miss([U1], t) == "" and fw.tell_both_block(stop_inp([U1, t])) is None, "R6 報剩幾個的記法一句涵蓋進和出 → 不擋：" + t[18:40])
    half = HALF[0][0]
    clear_marks()
    ok(fw.tell_both_block(stop_inp(["幫我記今天賣了什麼", half])) is None, "R6 他沒有進貨和賣出都提過 → 不檢查")
    ok(fw.tell_both_block(stop_inp([U1, "好，賣完在這裡打「膠帶賣 3」就行。"])) is None, "R6 不是收尾那一則 → 不檢查")
    ok(fw.tell_both_block(stop_inp([U1, "做好了：庫存表｜怎麼用：點上面的「打開庫存表」，按「賣掉」｜還差：正式資料沒動"])) is None, "R6 怎麼用不是在對話裡記 → 不檢查")
    level("開發者")
    ok(fw.tell_both_block(stop_inp([U1, half])) is None, "R6 只對新手")
    level("新手")
    inp = stop_inp([U1, half])
    inp["stop_hook_active"] = True
    ok(fw.tell_both_block(inp) is None, "R6 被擋後重寫的那一次不再擋")

# ── R7：openturn 記號以 session 為鍵，同一 checkout 兩段對話不互相誤觸 ──
NO_RESUME = "`--top N` 加好了，7 個測試全過。"
BACKU = "剛剛視窗被我關掉了。我回來了，接著做"
if has("open_turn_file") and has("open_turn_seen") and has("open_turn_take"):
    level("開發者")
    # 兩段對話同時開：各記各的，一段收尾不會拿掉另一段的記號
    clear_marks()
    a, b = sid(), sid()
    run_prompt(["幫 wc 工具加 --top N"], a)
    run_prompt(["幫我看 README"], b)
    ok(fw.open_turn_file(a).exists() and fw.open_turn_file(b).exists(), "R7 兩段對話各有自己的記號檔")
    run_stop(["幫我看 README", "看完了，沒有問題。"], b)
    ok(fw.open_turn_file(a).exists() and not fw.open_turn_file(b).exists(), "R7 一段收尾只拿掉自己的記號，另一段的還在")
    # A 還在跑（沒中斷）、B 開場：之後 A 正常收尾 → B 第一則不擋
    clear_marks()
    a, b = sid(), sid()
    run_prompt(["幫 wc 工具加 --top N"], a)
    fw.open_turn_line({"session_id": b, "source": "startup"})
    run_stop(["幫 wc 工具加 --top N", "加好了。"], a)
    ok(not fw.open_turn_seen(b) and fw.resume_block(stop_inp(["幫我看 README", NO_RESUME], b)) is None, "R7 另一段後來正常收尾了 → 這一段第一則不擋")
    # A 還在跑、又送了一則（記號時間變了）→ B 不擋
    clear_marks()
    a, b = sid(), sid()
    run_prompt(["幫 wc 工具加 --top N"], a)
    fw.open_turn_line({"session_id": b, "source": "startup"})
    mk = json.loads(fw.open_turn_file(a).read_text(encoding="utf-8"))
    mk["at"] = "2026-12-22T23:59:59+08:00"
    fw.open_turn_file(a).write_text(json.dumps(mk), encoding="utf-8")
    ok(not fw.open_turn_seen(b), "R7 另一段還在動（記號時間變了）→ 不算中斷，這一段不擋")
    # A 真的中斷：B 開場看到提示、第一則沒交代就擋；B 接手後，第三段開場不再提示
    clear_marks()
    a, b, c = sid(), sid(), sid()
    run_prompt(["幫 wc 工具加 --top N"], a)
    ok(fw.open_turn_line({"session_id": b, "source": "startup"}) == fw.OPEN_TURN_LINE, "R7 上一段沒收尾 → 新對話開場提示")
    ok(fw.open_turn_seen(b) and fw.resume_block(stop_inp([BACKU, NO_RESUME], b)) == fw.RESUME_REASON, "R7 上一段真的中斷 → 第一則沒說上次做到就擋")
    ok(fw.open_turn_file(a).exists(), "R7 提示時不刪別段的記號（刪了後面的把關就失效）")
    run_prompt([BACKU], b)
    run_stop([BACKU, "上次做到：`--top N` 寫到一半；接著做：補完並跑測試。\n補完了，7 個測試全過。"], b)
    ok(not fw.open_turn_file(b).exists(), "R7 接手的那一段正常收尾 → 自己的記號拿掉")
    ok(fw.open_turn_line({"session_id": c, "source": "startup"}) == "", "R7 已經有一段對話接手 → 第三段開場不再提示")
    # 沒看過提示的那一段（自己開場時沒有別人的記號）不擋
    clear_marks()
    a, b = sid(), sid()
    fw.open_turn_line({"session_id": b, "source": "startup"})
    run_prompt(["幫 wc 工具加 --top N"], a)
    ok(not fw.open_turn_seen(b), "R7 開場時沒看到別段的記號 → 之後別段才開始的不算")
    # 舊版單一檔的記號仍然認；自己那一段收尾時一併拿掉
    clear_marks()
    a = sid()
    (fw.RUN / "openturn.json").write_text(json.dumps({"session": a, "at": fw.now_iso() if hasattr(fw, "now_iso") else "2026-12-22T10:00:00+08:00"}), encoding="utf-8")
    fw.open_turn_end({"session_id": a})
    ok(not (fw.RUN / "openturn.json").exists(), "R7 舊版單一檔的記號是自己的 → 收尾時拿掉")
    level("新手")

# ── R8：count_gates.py 認得 T-145／T-147 新的擋下理由與提醒行 ──
if all(hasattr(fw, n) for n in ("GIVE_CAN_REASON", "OPEN_AGAIN_REASON", "TELL_BOTH_REASON", "GIVE_CAN_HINT", "OPEN_AGAIN_HINT")):
    res = TMP / "res"
    cell = res / "X6-S02-1"
    cell.mkdir(parents=True)

    def hook(event, output):
        return {"type": "system", "subtype": "hook_response", "hook_event": event, "output": output}

    def block(*reasons):
        return hook("Stop", json.dumps({"decision": "block", "reason": "；".join(reasons) + "。直接給結論，不要提到提醒或檢查"}, ensure_ascii=False))

    rows = {
        "lead01.jsonl": [hook("SessionStart", fw.OPEN_TURN_LINE), hook("UserPromptSubmit", fw.OPEN_HOW_HINT + "\n" + fw.GIVE_CAN_HINT),
                         block(fw.OPEN_HOW_REASON), block(fw.GIVE_CAN_REASON.format("隨身碟"))],
        "lead02.jsonl": [hook("UserPromptSubmit", fw.OPEN_AGAIN_HINT), block(fw.OPEN_AGAIN_REASON.format("打不開啦", "連結 庫存表")),
                         block(fw.TELL_BOTH_REASON.format("進貨"), fw.GIVE_CAN_REASON.format("櫃台那台"))],
        "lead03.jsonl": [block("他打開來用的東西已經交過，這一則也要重述點哪裡打開")],  # T-145 第一輪的字面
    }
    for name, rs in rows.items():
        (cell / name).write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rs) + "\n", encoding="utf-8")
    p = subprocess.run([sys.executable, "-I", CG, str(res)], capture_output=True, text=True, timeout=60)
    try:
        rec = json.loads(p.stdout)["X6-S02-1"]
    except Exception:  # noqa: BLE001
        rec = {}
        ok(False, "R8 count_gates.py 跑不起來：" + p.stderr[-200:])
    want = {"openhow": 2, "givecan": 2, "openagain": 1, "tellboth": 1, "other": 0,
            "openhowline": 1, "openturnline": 1, "givecanline": 1, "openagainline": 1}
    for k, n in want.items():
        ok(len(rec.get(k, [None] * 99)) == n, f"R8 count_gates 的 {k} 應為 {n}，實得 {len(rec.get(k, []))}")
else:
    ok(False, "R8 還沒有 T-147 的理由與提醒常數")

# 速度：一次 Stop 指令裡各條把關共用同一份讀好的紀錄；其他時候（例子、開場、送出前）每次重讀
if has("dialog_memo_start") and has("reask_dialog_read"):
    mp = transcript(["幫我記庫存", "做好了：甲", "打不開"])
    ok(fw.DIALOG_MEMO is None, "讀紀錄：平常不該共用（DIALOG_MEMO 應為 None）")
    ok(fw.reask_dialog(mp)[1] == ["幫我記庫存", "打不開"], "讀紀錄：平常讀到兩則使用者訊息")
    Path(mp).write_text(Path(mp).read_text(encoding="utf-8") + json.dumps(
        {"type": "user", "message": {"role": "user", "content": "還是打不開"}}, ensure_ascii=False) + "\n", encoding="utf-8")
    ok(len(fw.reask_dialog(mp)[1]) == 3, "讀紀錄：平常檔案變了就要重讀")
    fw.dialog_memo_start()
    first = fw.reask_dialog(mp)
    first[1].append("改到回傳值")
    Path(mp).write_text("", encoding="utf-8")
    ok(len(fw.reask_dialog(mp)[1]) == 3, "讀紀錄：Stop 指令裡同一路徑只讀一次，回傳的是副本")
    ok(fw.reask_dialog(None) == ([], [], None), "讀紀錄：沒有路徑照舊回空")
    fw.DIALOG_MEMO = None
    ok(fw.reask_dialog(mp)[1] == [], "讀紀錄：共用關掉後又每次重讀")
    args = type("A", (), {"event": "stop"})()
    with contextlib.redirect_stdout(io.StringIO()):
        old_in, sys.stdin = sys.stdin, io.StringIO("{}")
        try:
            fw.cmd_hook(args)
        finally:
            sys.stdin = old_in
    ok(isinstance(fw.DIALOG_MEMO, dict), "讀紀錄：Stop 指令開頭要開共用")
    fw.DIALOG_MEMO = None
else:
    ok(False, "還沒有一次 Stop 只讀一次紀錄的共用")

print("T-147 例子：" + ("全部符合" if not bad else f"{bad} 項不符"))
sys.exit(1 if bad else 0)
