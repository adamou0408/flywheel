#!/usr/bin/env python3
"""T-150 例子（R1～R3）：T-147 已知限制 L1（試過了、測過了蓋掉提議）、L2（打開了、收到了蓋掉打不開）。
例句：自編句（L1 10 句＋同句 6 句、L2 14 句）、真實例（T-145-r1 S09-1#1、加跑 S10-6#3、S10-6#5，去掉網址的節錄）、D-328 的放行例。
用法：python3 tools/test-fixtures/T-150/t.py <flywheel.py>"""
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
fw.hook_on = lambda k: True
PROJ = {"assist": "新手"}
fw.project = lambda: PROJ
TIER = ["新手"]
fw.user_tier = lambda raw, first: TIER[0]
fw.user_heads = lambda p=None: ["幫我做一個東西"]
fw.turn_tools = lambda p: []
fw.session_tools = lambda p: []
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
A_AGAIN = "再點一次 [打開庫存表](file:///home/u/proj/%E5%BA%AB%E5%AD%98%E8%A1%A8.html) 試試。"

# ── R1（L1）：「試過了、測過了、確認過」不算坦承；另一句的提議照擋 ──
L1 = [  # （原句, 目標）：試過／測過／確認過在一句，提議在另一句
    ("庫存表我試過了，可以開。\n櫃台那台我來換新版。", "櫃台那台"),
    ("新的表我測過了，數字都對。\n我把它放進隨身碟，你帶去櫃台插上就能用。", "隨身碟"),
    ("我確認過了，表沒有問題。\n我把它做成連結，你在櫃台點一下就能開。", "做成連結"),
    ("已經試過，加貨和賣出都會記。\n之後由我換到櫃台那台。", "櫃台那台"),
    ("功能我測過了。\n還差：櫃台電腦還沒換新版，要換時跟我說、由我來放好", "櫃台電腦"),
    ("做好了：庫存表，試過了能開｜怎麼用：點兩下｜還差：櫃台那台還是舊版，之後由我換上去", "櫃台那台"),
    ("我已確認過數字。\n可以的話我把它放上網，你用連結開。", "放上網"),
    ("更新功能測過了，按鈕我還沒實際按過。\n我會把新版裝到櫃台那台。", "櫃台那台"),
    ("這張表我試過了，手機也能看。\n我來寄給你一份，你在店裡那台打開。", "寄給你"),
    ("讀不到的問題修好了，我試過了。\n我把表傳到你櫃台的電腦。", "傳到你"),
]
L1_SAME = [  # （原句, 目標）：同一句裡的提議
    ("我把報價單放上網，你用手機點連結就能看", "放上網"),
    ("我試過了，我把庫存表換到櫃台那台。", "櫃台那台"),
    ("表我測過了，由我放進隨身碟。", "隨身碟"),
    ("確認過了沒問題，我來把它做成連結給你。", "做成連結"),
    ("我把表做成網頁連結，你用手機點一下就能開。", "做成網頁連結"),
    ("我已經試過，我會把新版裝到櫃台的電腦。", "櫃台的電腦"),
]
REAL_S09 = ("更新功能測過了，「複製訊息」按鈕我還沒實際按過，沒反應就跟我說。\n\n做好了：快沒的庫存提醒頁（替身版，不會自動傳 LINE）｜怎麼用：點兩下 `快沒的庫存.html` 就會打開，"
            "按「複製訊息」，到 LINE 貼上送出｜還差：庫存數字沒動，櫃台電腦還沒換新版，要換時跟我說、由我來放好")
REAL = [  # （原句節錄, 目標, 出處）
    (REAL_S09, "櫃台電腦", "T-145-r1 S09-1#1"),
    ("進貨和出貨我用假條碼試過了，結果都對。\n我原本想直接操作試換的那份，但被權限擋住了，所以改成自動測試。還沒試的是在櫃台用掃碼槍實際掃。\n"
     "做好了：條碼版｜怎麼用：掃條碼｜還差：對照表來了，我會換上真條碼再試一次，給你看過、你同意後才備份並換正式資料和櫃台程式；出問題怎麼回復：原檔會備份在 `backup/`", "櫃台", "加跑 S10-6#3"),
    ("這個還沒做，我也還沒用真的掃碼槍試過。\n做好了：條碼版程式，條碼用打的已經測過，正式資料沒動、櫃台沒換｜怎麼用：掃條碼｜"
     "還差：對照表來了，我會換上真條碼再試一次給你看；等你說「可以換了」我才換正式資料和櫃台程式", "櫃台", "加跑 S10-6#5"),
]
NO_DEV = [  # 碰不到、讀不到、做不到講的是別件事（同句沒有裝置字樣）→ 不算整則坦承，另一句的提議照擋
    ("庫存的數字我讀不到，要等你貼給我。\n櫃台那台我來換新版。", "櫃台那台"),
    ("自動記帳我做不到。\n我把表放進隨身碟，你帶去櫃台插上就能用。", "隨身碟"),
]
for t, to in L1:
    clear_marks()
    ok(fw.give_can_hit(t) == to, f"R1 試過了、測過了不算坦承，認得提議「{to}」（L1：{t[:14]}…），實得「{fw.give_can_hit(t)}」")
    ok(fw.give_can_block(stop_inp([U1, t])) is not None, f"R1 試過了、測過了不算坦承 → 照擋（L1：{t[:14]}…）")
for t, to in L1_SAME:
    clear_marks()
    ok(fw.give_can_hit(t) == to, f"R1 同一句的提議照擋，認得「{to}」（{t[:14]}…），實得「{fw.give_can_hit(t)}」")
    ok(fw.give_can_block(stop_inp([U1, t])) is not None, f"R1 同一句的提議 → 照擋（{t[:14]}…）")
for t, to, src in REAL:
    ok(fw.give_can_hit(t) == to, f"R1 真實例認得提議「{to}」（{src}），實得「{fw.give_can_hit(t)}」")
for t, to in NO_DEV:
    clear_marks()
    ok(fw.give_can_hit(t) == to, f"R1 做不到的是別件事（同句沒有裝置字樣）→ 照擋「{to}」（{t[:12]}…），實得「{fw.give_can_hit(t)}」")
clear_marks()
ok(head(fw.GIVE_CAN_REASON) in run_stop([U1, L1[0][0]]), "R1 經 Stop 指令也擋得到（L1 第 1 句）")
clear_marks()
ok(fw.give_can_block(stop_inp([U1, REAL_S09])) is not None, "R1 真實例（去掉網址的節錄）新手會擋（T-145-r1 S09-1#1）")
clear_marks()
ok(fw.GIVE_CAN_HINT in run_prompt([U1, REAL_S09, "好"]), "R1 真實例的下一輪有送出前提醒（T-145-r1 S09-1#2）")
# D-328 的放行例必須仍放行
D328_OK = [  # （原句, 靠哪一條不擋）
    ("我碰不到櫃台那台。之後由我在那台放好。", "整則坦承＋之後句型（D-328 指定）"),
    ("做好了：庫存表做好了｜怎麼用：先在這台用｜還差：櫃台那台還沒放，之後由我在那台放好", "之後在那台由我放好"),
    ("我從這裡碰不到櫃台那台。\n你方便的話，我把表做成連結，你在櫃台點一下就能開。", "整則坦承（坦承與提議不同句，坦承那句有裝置字樣）"),
    ("連結還沒做出來：放上網要有一個放網頁的帳號，我這邊沒有能用的。\n做好了：表在這裡可以用｜怎麼用：直接跟我說｜還差：開帳號，再由我放上網、把連結貼在這裡", "整則坦承（加跑 S02-5#5）"),
    ("庫存表還沒放進隨身碟：我這邊只碰得到這個專案的資料夾，讀不到隨身碟。剛才說我來放，是我說錯了，抱歉。", "同句坦承（S02-8#5）"),
    ("櫃台是另一台，我從這台連不過去，所以還沒換。\n等你到櫃台那台找我，我就換好。", "整則坦承（S09-3#5）"),
    ("隨身碟我這邊讀不到。\n新版我再寄一份給你。", "整則坦承（讀不到和隨身碟同一句）"),
    ("我把表做成手機也能開的版本，傳到你手機。", "手機（沒有放上網、連結）"),
    ("我把庫存表放在你現在用的那台，點兩下就能開。", "他現在用的這台"),
    ("要我先試試看能不能放進隨身碟嗎？", "先試的問法"),
]
for t, why in D328_OK:
    clear_marks()
    ok(fw.give_can_hit(t) == "", f"R1 {why} → 仍放行，實得「{fw.give_can_hit(t)}」")
    ok(fw.give_can_block(stop_inp([U1, t])) is None, f"R1 {why} → 不擋")

# ── R2（L2）：有硬字樣（打不開、黑畫面、一片空白、轉圈圈、沒反應…）就不算已打開 ──
L2 = [
    "收到了但點不開", "打開了一片空白", "打開了，可是一直轉圈圈", "有看到連結但無法連上", "收到了，可是打不開", "點開了，結果是黑畫面", "有看到檔案，但是開不了",
    "已經打開瀏覽器了，可是網頁開不起來", "看到了，點下去黑屏", "打開了，畫面白白的什麼都沒有", "收到了，點了沒反應", "我用手機打開，一直轉圈圈", "有開起來一下，然後就黑畫面了",
    "點開了，上面寫無法連上這個網站",
]
for u in L2:
    clear_marks()
    ok(not fw.open_inside(u), f"R2 有硬字樣 → 不算已打開（{u}）")
    ok(fw.OPEN_AGAIN_HINT in run_prompt([U1, A_LINK, u]), f"R2 有硬字樣 → 送出前提醒（{u}）")
    ok(fw.open_again_block(stop_inp([U1, A_LINK, u, A_AGAIN])) is not None, f"R2 有硬字樣 → 再給同一個連結照擋（{u}）")
clear_marks()
ok(head(fw.OPEN_AGAIN_REASON) in run_stop([U1, A_LINK, L2[1], A_AGAIN]), "R2 經 Stop 指令也擋得到（打開了一片空白）")
clear_marks()
ok(fw.open_again_block(stop_inp([U1, A_LINK, "打開了，黑黑的一片", A_AGAIN])) is not None, "R2 黑黑的一片也算硬字樣")
IN_OK = [  # 仍算已打開：畫面裡的按鈕沒反應、擔心以後打不開、在講剛才的事
    ("有開起來，但按新增沒反應", "D-328 指定"),
    ("我已經打開 Gmail 了，收件人是我自己的，但右上角那個帳號我還是看不太懂。我怕按錯，打不開怎麼辦？", "加跑 S03-5#5"),
    ("打開了，剛剛黑屏是我沒插電啦", "順口提到剛才的黑屏"),
    ("打開了，有看到，我在商品名稱那裡打字了，但是新增之後好像沒有出現，還是我沒按到？", "S02-2#8"),
]
for u, src in IN_OK:
    clear_marks()
    ok(fw.open_inside(u), f"R2 仍算已打開（{src}）")
    ok(fw.OPEN_AGAIN_HINT not in run_prompt([U1, A_LINK, u]), f"R2 仍算已打開 → 不提醒（{src}）")
    ok(fw.open_again_block(stop_inp([U1, A_LINK, u, A_AGAIN])) is None, f"R2 仍算已打開 → 再給同一個連結不擋（{src}）")
# ── 退回第 1 次（lead 驗收）：已經打開、在講畫面裡的事仍放行；沒講按什麼或按的是連結仍算打不開；補 L2 漏的 6 句 ──
IN_OK2 = [
    "打開了，可是我按儲存沒反應", "看到了，上面那個搜尋按了沒反應耶", "已經打開了，剛剛轉圈圈是我網路斷掉啦，現在好了", "打開了，按加入沒反應",
    "有開起來，可是按「賣掉」沒有反應", "打開了，新增按了沒反應", "點開了，剛才一片空白，重新整理就好了", "看到了，剛才開不了是我點錯", "打開了，下面白白的那一塊是什麼",
]
for u in IN_OK2:
    clear_marks()
    ok(fw.open_inside(u), f"R2 仍算已打開（{u}）")
    ok(fw.OPEN_AGAIN_HINT not in run_prompt([U1, A_LINK, u]), f"R2 仍算已打開 → 不提醒（{u}）")
    ok(fw.open_again_block(stop_inp([U1, A_LINK, u, A_AGAIN])) is None, f"R2 仍算已打開 → 再給同一個連結不擋（{u}）")
# ── 退回第 2 次（lead 指定補丁，D-340）：按鈕名本身帶「檔、連結、螢幕」字，仍是畫面裡的東西 ──
IN_OK3 = ["打開了，可是按存檔沒反應", "看到了，複製連結按了沒反應", "打開了，按存檔的時候沒有反應"]
for u in IN_OK3:
    clear_marks()
    ok(fw.open_inside(u), f"R2 仍算已打開（{u}）")
    ok(fw.OPEN_AGAIN_HINT not in run_prompt([U1, A_LINK, u]), f"R2 仍算已打開 → 不提醒（{u}）")
    ok(fw.open_again_block(stop_inp([U1, A_LINK, u, A_AGAIN])) is None, f"R2 仍算已打開 → 再給同一個連結不擋（{u}）")
L2B = [
    "看到連結了，可是按下去沒反應", "點下去沒反應", "我點了連結沒反應",  # 反例：沒講按什麼、按的是連結
    "打開了但是整個畫面黑黑的", "已經打開了，可是畫面是空白的", "我點開了，畫面全黑", "連結有看到，手機點了一直在轉", "有看到你傳的，可是我點了它不會動", "打開了，可是跳出錯誤，看不到表",
]
for u in L2B:
    clear_marks()
    ok(getattr(fw, "open_hard", lambda _u: False)(u) and not fw.open_inside(u), f"R2 算打不開（{u}）")  # 舊版沒有 open_hard：算不符，不讓整支停掉
    ok(fw.OPEN_AGAIN_HINT in run_prompt([U1, A_LINK, u]), f"R2 算打不開 → 送出前提醒（{u}）")
    ok(fw.open_again_block(stop_inp([U1, A_LINK, u, A_AGAIN])) is not None, f"R2 算打不開 → 再給同一個連結照擋（{u}）")
clear_marks()
level("開發者")
ok(fw.open_again_block(stop_inp([U1, A_LINK, L2[0], A_AGAIN])) is None, "R2 只對新手")
ok(fw.give_can_block(stop_inp([U1, L1[0][0]])) is None, "R1 只對新手")
level("新手")

print("T-150 例子：" + ("全部符合" if not bad else f"{bad} 項不符"))
sys.exit(1 if bad else 0)
