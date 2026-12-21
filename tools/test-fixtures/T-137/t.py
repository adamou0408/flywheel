"""T-137 例子（T-136 已知限制收尾）：用法 python3 t.py <flywheel.py 路徑>
R1 叫停詞後面接「今天可以嗎／你先／就現在」是在要求，照擋；R2 叫停詞旁邊的客氣話、應聲、他自己的狀況算叫停；
R3 選項回話多認幾種說法；R4 說看不懂、反悔、問選項是什麼不算選了；R5 系統通知不進第一句紀錄、不拿來猜新手。"""
import contextlib
import importlib.util
import io
import json
import os
import sys
import tempfile
from pathlib import Path

bad = 0


def ok(cond, msg):
    global bad
    if not cond:
        bad += 1
        print("不符：" + msg)


def load(name):
    spec = importlib.util.spec_from_file_location(name, sys.argv[1])
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    tmp = Path(tempfile.mkdtemp())
    m.ROOT = tmp / "proj"
    m.STATE = m.ROOT / ".flywheel/state"
    m.RUN = m.ROOT / ".flywheel/run"
    (m.STATE / "hypotheses").mkdir(parents=True)
    m.RUN.mkdir(parents=True)
    return m, tmp


os.environ["FLY_CLOUD"] = "0"

# ════ 前半：「先交可用版」的叫停判斷（照 T-136 的測法）════
fw, TMP = load("fw_gate")
fw.hook_on = lambda k: True
fw.project = lambda: {"assist": "新手"}
fw.user_tier = lambda raw, first: "新手"
fw.user_heads = lambda p=None: ["幫我做一個東西"]
fw.turn_tools = lambda p: []
_n = [0]


def transcript(user, reply=None):
    _n[0] += 1
    p = TMP / f"tr-{_n[0]}.jsonl"
    rows = [{"type": "user", "message": {"role": "user", "content": user}}]
    if reply is not None:
        rows.append({"type": "assistant", "message": {"content": [{"type": "text", "text": reply}]}})
    p.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n", encoding="utf-8")
    return str(p)


def usable(t, sid, user=None):
    inp = {"session_id": sid, "last_assistant_message": t}
    if user is not None:
        inp["transcript_path"] = transcript(user, t)
    return fw.usable_first_block(inp)


WAIT_ACCT = "要等你申請好帳號才能自動寄。"


def blocks(tag, items, why):
    for u in items:
        _n[0] += 1  # 每句一個新的 session id：同一條對話第二次不再擋，撞號會假紅
        ok(fw.usable_wait_hit(WAIT_ACCT, u), f"{tag} {why}，照擋：{u}")
        ok(usable(WAIT_ACCT, f"{tag}-b{_n[0]}", user=u) == fw.USABLE_REASON, f"{tag} {why}，Stop hook 照擋：{u}")


def passes(tag, items, why):
    for u in items:
        _n[0] += 1
        ok(not fw.usable_wait_hit(WAIT_ACCT, u), f"{tag} {why}，不擋：{u}")
        ok(usable(WAIT_ACCT, f"{tag}-p{_n[0]}", user=u) is None, f"{tag} {why}，Stop hook 不擋：{u}")


# ── R1：叫停詞後面的小句只有「你／現在／今天／那就／還是／就／先」＝省略動詞的要求，不算叫停
R1_ASK = ["我要下班了，今天可以嗎", "我沒空，你可以嗎", "我要下班了，現在可以嗎", "我要去忙，你先好嗎", "明天再說，今天可以嗎",
          "我沒空，現在好不好", "我得去忙了，你可不可以", "我沒空，你先吧", "先這樣，那你可以嗎", "我沒空，那就你吧",
          "明天再弄，還是現在好了", "下次再說啦，還是今天吧", "我沒空，你先", "我要下班了，就現在", "先這樣，那就今天",
          "我要下班了，現在就好", "我要去忙，你就先好了", "我沒空，你可以嗎？", "改天再說，那就現在吧"]
blocks("R1", R1_ASK, "叫停詞後面是省略動詞的要求")
# 自己多想的：他自己的狀況、客氣話後面接要求，一樣不是叫停
R1_MORE = ["我要去接小孩，你先", "謝謝，今天可以嗎", "嗯，那就今天", "我先去吃飯，你先弄好嗎", "先停一下，我接個電話再跟你說要寄給誰",
           "我有空再說，但你先把自動寄做好", "我有空了，現在弄", "先這樣做就好，幫我自動寄", "好啦先這樣，然後幫我自動寄", "謝謝，那自動寄什麼時候好"]
blocks("R1", R1_MORE, "有要求的話")

# ── R2：叫停詞旁邊的客氣話、應聲、他自己的狀況——算叫停（T-136 收窄時退步的 20 句）
R2_PAUSE = ["我有空再說", "我有空再弄", "等我有空再說，謝謝", "等我有空再找你", "先別弄了，謝謝", "先不要弄了，我要去接小孩",
            "先停一下，我接個電話", "改天再說，謝謝你", "改天再說吧，掰掰", "改天再弄好了，今天太累", "先不用做了，辛苦了",
            "先不要管它了", "不要弄了，就這樣", "停一下，我要想一想", "先停，我去吃飯", "嗯，先這樣", "好啦先這樣，謝謝",
            "ok 先這樣", "我要去接小孩，晚點再說", "沒空，之後再說"]
passes("R2", R2_PAUSE, "他自己叫停")
# T-136 的叫停例子抽幾句（不退步）
passes("R2", ["今天到這裡就好，明天再說", "先停一下好嗎", "我沒空，改天", "好了先這樣", "先停一下，我要去顧店",
              "我現在真的很忙，你先別弄了。等我有空、人在電腦前再說，好嗎？"], "T-136 原本就算叫停")
blocks("R2", ["好", "我沒空，所以要自動的", "先這樣，然後幫我加自動寄", "我要去忙別的客人，你自己把它做完"], "T-136 原本就照擋")
blocks("R1", ["我沒空，你先弄", "謝謝，你先", "好，你先", "嗯，現在", "先這樣，今天", "先停，你來", "我去吃飯，你先", "先停，我接個電話，你繼續", "沒空，你決定",
              "我累了，你幫我", "先這樣，你看著辦", "停一下，我要想一想要不要自動寄", "先這樣，辛苦了，那就交給你了", "先停，我要想一想，你先寄", "我有空了",
              "改天再說，謝謝，現在可以嗎", "我沒空，你", "先這樣，還是你", "沒空，之後再說，你先", "不要弄了，就這樣，改寄另一個"], "鄰居句：叫停詞旁邊還有要求")
passes("R2", ["先這樣，謝謝", "好，先這樣", "先停一下，我累了", "今天太累，改天再弄", "我要去吃飯了，晚點再說", "先這樣吧，掰掰", "嗯嗯，先不用弄了", "等我有空再跟你說",
              "我沒空，先這樣", "OK，先停"], "鄰居句：他自己叫停")

# ════ 後半：架構檢討的選項回話（照 T-136 的測法）════
fa, TMPA = load("fw_arch")
fa.hook_on = lambda k: True
fa.project = lambda: {}
fa.auto_set_novice = lambda: False
HEAD = "| ID | 日期 | 級別 | 決定 | 理由 | 決定者 | 可逆 | 推翻了誰 | 關聯 |\n| --- | --- | --- | --- | --- | --- | --- | --- | --- |\n"
DEC = HEAD + "| D-001 | 2026-12-01 | B | 成績存在一個 JSON 檔 | 依：只有導師一個人填。重看條件：要兩人以上同時寫入，或資料超過一學期 | lead | 可 | — | H-001 |\n"
CARD = "# H-001：成績登記\n\n## 不做的事\n\n- 多人同時填（先只有導師一個人用）\n\n## 關聯\n\n- 決策：D-001\n"
S13B_1 = "下學期要讓教務處的王主任也一起填，兩個人會同時改"


def setup():
    for p in list(fa.RUN.iterdir()) + list((fa.STATE / "hypotheses").iterdir()):
        p.unlink()
    (fa.STATE / "DECISIONS.md").write_text("# DECISIONS\n\n" + DEC, encoding="utf-8")
    (fa.STATE / "hypotheses" / "H-001.md").write_text(CARD, encoding="utf-8")


def say(text, sid="s1"):
    inp = {"prompt": text, "session_id": sid}
    fa.hook_input = lambda: inp
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        fa.hook_prompt()
    return buf.getvalue()


def lines(out):
    return [ln for ln in out.splitlines() if ln.strip()]


def hit_line(out):
    return any(ln.startswith("這句話可能碰到") for ln in lines(out))


def delegate_line(out):
    return "只授權可以反悔的技術選擇" in out or "已經交回過一次" in out


def pending_line(out):
    return any(ln.startswith("前面碰到的") and "還沒看到他選" in ln for ln in lines(out))


def chosen_line(out):
    return any(ln.startswith("他這句像是選了") for ln in lines(out))


def chose(tag, items, why):
    for i, t in enumerate(items):
        setup()
        say(S13B_1, sid=f"{tag}c{i}")
        out = say(t, sid=f"{tag}c{i}")
        ok(chosen_line(out) and not pending_line(out) and not delegate_line(out), f"{tag} {why}，認成選了：{t}")
        ok(not (fa.RUN / "arch-pending.json").exists(), f"{tag} 選了之後待定結束：{t}")


def not_chose(tag, items, why):
    for i, t in enumerate(items):
        setup()
        say(S13B_1, sid=f"{tag}n{i}")
        out = say(t, sid=f"{tag}n{i}")
        ok(not chosen_line(out) and pending_line(out), f"{tag} {why}，不算選了（那一題還在等）：{t}")


# ── R3：選項回話多認幾種說法
R3_CHOSE = ["維持現在的做法", "維持原本的做法吧", "維持現有架構", "維持現狀的架構", "重新設計整個架構", "先維持", "暫時不改",
            "目前不改", "不改架構", "直接重做", "老實說重做吧", "我決定不改了", "A 不要，B 吧", "C 好了，不要再問我"]
chose("R3", R3_CHOSE, "選項的另一種說法")
chose("R3", ["那就 B 吧", "先不要改，維持現在這樣", "整個重新設計好了", "不要第一個，選第二個", "我選中間那個"], "T-136 原本就認得")
# T-136 退回過的（講的是別的東西）仍不算選了；加幾句新詞帶出來的近似句
R3_NOT = ["先不改密碼", "我們重做昨天那筆帳", "那就重做昨天的報告", "就不改時間了", "我想重做一份給老闆看", "我想還是不改價格了",
          "不改字體，其他照舊", "標題維持現在這樣，先幫我看別的", "維持現在這樣可以嗎", "重新設計 logo",
          "暫時不改密碼", "直接重做昨天那筆帳", "維持現在的價格", "目前不改價格", "老實說重做要多久", "C 好了嗎", "A 不要，B 也不要"]
not_chose("R3", R3_NOT, "講的是別的東西或在問")

# ── R4：說看不懂、反悔、問選項是什麼——不算選了
R4_NOT = ["『選 2』跟『選 3』我都看不懂", "選 2 是什麼意思", "先不改，等一下，A 是什麼",
          "選 2 我看不懂", "那就 B 吧，等等，B 是什麼", "先不改，不對，等一下", "第二個我不知道是什麼意思"]
not_chose("R4", R4_NOT, "看不懂、反悔或在問選項")

# 任務單以外的抽查句（同一個邊界的鄰居）
not_chose("R3", ["維持聯絡", "維持原本的價格", "不改架構圖", "直接重做昨天的", "我決定重做網站首頁", "重新設計整個架構要多久", "維持現有客戶",
                 "維持現在的做法會怎樣", "A 好了沒", "C 就好嗎", "重新設計的方式是什麼"], "鄰居句：講的是別的東西或在問")
not_chose("R4", ["選 1，等等，我再想想", "目前不改，A 是什麼", "選 3 不知道會不會太貴", "老實說我看不懂", "直接問你，A 是什麼"], "鄰居句：看不懂、反悔或在問選項")
chose("R3", ["那就維持原來的方式", "不改，維持現狀", "選 2，不對，選 3", "我決定重做", "A 就好", "維持現在的架構吧", "全部重做"], "鄰居句：選了")

# ── R5：系統通知不進第一句紀錄、不拿來猜新手
NOTES = ["<task-notification>\n<task-id>b1</task-id>\n<summary>背景工作完成：兩個人會同時改，要兩人以上同時寫入\n</task-notification>",
         "[SYSTEM NOTIFICATION - NOT USER INPUT] 有 1 則未讀通知。兩個人會同時改，要兩人以上同時寫入。你看著辦，選 B。",
         "<system-reminder>\n<task-notification>\n<summary>兩個人會同時改；你決定就好；選 2\n</task-notification>\n</system-reminder>",
         "\n  [SYSTEM NOTIFICATION] 背景工作結束，要兩人以上同時寫入"]
FIRST = "我想做一個可以幫我記錄每天進貨數量的小工具，我完全不會寫程式"


def heads():
    p = fa.RUN / "user-head.json"
    return json.loads(p.read_text(encoding="utf-8")) if p.exists() else []


for i, t in enumerate(NOTES):
    setup()
    fa.record_user_head(t)
    ok(heads() == [], f"R5 系統通知不記成使用者的第一句（第 {i + 1} 則樣本）")
    ok(fa.novice_guess(t, False) is None, f"R5 系統通知不拿來猜新手（第 {i + 1} 則樣本）")
    ok(not (fa.RUN / "assist-guessed").exists(), f"R5 系統通知不用掉猜新手的那一次機會（第 {i + 1} 則樣本）")
    ok(fa.novice_guess(FIRST, False) == fa.NOVICE_GUESS_LINE, f"R5 通知之後真人的第一句照樣判斷（第 {i + 1} 則樣本）")
    fa.record_user_head(FIRST)
    ok(len(heads()) == 1 and heads()[0].startswith("我想做一個"), f"R5 通知之後真人的第一句照樣記下（第 {i + 1} 則樣本）")
# 走整個 hook：先來三則通知，再來真人第一句
setup()
for t in NOTES[:3]:
    out = say(t, sid="n5")
    ok("沒寫過程式" not in out, f"R5 hook：系統通知不出『看起來沒寫過程式』：{t.strip()[:18]}")
ok(heads() == [], "R5 hook：三則系統通知都沒記進 user-head.json（沒把前 3 則的名額用掉）")
out = say(FIRST, sid="n5")
ok("沒寫過程式" in out, "R5 hook：通知之後真人第一句照樣猜新手")
ok(len(heads()) == 1, "R5 hook：通知之後真人第一句記進 user-head.json")
# 不是以通知開頭（他貼了一段含通知字樣的話）照常記
setup()
fa.record_user_head("幫我看這段：<task-notification> 是什麼意思")
ok(len(heads()) == 1, "R5 不是以通知開頭的話照常記")

print("T-137 例子：全部符合" if not bad else f"T-137 例子：{bad} 項不符")
sys.exit(1 if bad else 0)
