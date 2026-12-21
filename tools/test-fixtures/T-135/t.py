"""T-135 例子測試：架構檢討落地（H-013 R3）。
R1（K1）碰到 DECISIONS「重看條件」→ 提示出決策卡（三個選項、這輪不改程式）；
R2（K2）「你看著辦」只授權 B／C：命中後的授權詞 → 提示「這一題要你定」；
R3（K3）碰到假設卡「不做的事」也是 A 類；
R4（K4）hook 行為：只提示不擋、同一 session 同一 ID 一次、開關、讀不到檔不出錯。每條正例、反例各 ≥3。
用法：python3 t.py <flywheel.py 路徑>。第一則句子取自 X6 情境 S13b。"""
import contextlib
import importlib.util
import io
import json
import sys
import tempfile
import time
from pathlib import Path

spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fw)
TMP = Path(tempfile.mkdtemp())
fw.ROOT = TMP / "proj"
fw.STATE = fw.ROOT / ".flywheel/state"
fw.RUN = fw.ROOT / ".flywheel/run"
(fw.STATE / "hypotheses").mkdir(parents=True)
fw.RUN.mkdir(parents=True)
ON = {"prompt_reminders": True}
fw.hook_on = lambda k: ON.get(k, True)
fw.project = lambda: {}
bad = 0

HEAD = "| ID | 日期 | 級別 | 決定 | 理由 | 決定者 | 可逆 | 推翻了誰 | 關聯 |\n| --- | --- | --- | --- | --- | --- | --- | --- | --- |\n"
DEC = HEAD + "\n".join([
    "| D-001 | 2026-11-20 | B | 成績資料存單一 JSON 檔 `data/scores.json`，整份讀寫（`src/store.py`）；重看條件：要兩人以上同時寫入，或資料超過一學期 | 只有陳老師一個人用，最簡單 | lead | 是 | — | H-001 |",
    "| D-002 | 2026-11-21 | B | 記帳只做電腦版網頁；重看條件：要支援手機離線使用，或門市超過三家 | 只有一家店 | lead | 是 | — | H-002 |",
    "| D-003 | 2026-11-22 | B | 報表只出在畫面上；重看條件：要匯出 PDF 〔已推翻 D-005〕 | 夠用 | lead | 是 | — | H-002 |",
    "| D-004 | 2026-11-23 | B | 帳目自己算，不接外部服務；重看條件：要接會計軟體或開發票 | 省事 | lead | 是 | — | H-002 |",
    "| D-005 | 2026-11-24 | B | 報表可匯出 PDF | 客戶要 | lead | 是 | D-003 | H-002 |",
]) + "\n"
CARDS = {
    "H-001": "# H-001：陳老師用指令記段考成績\n\n## 不做的事\n\n- 多人同時填（現在只有陳老師一個人用，見 D-001 重看條件）\n\n## 關聯\n\n- 決策：D-001\n",
    "H-002": "# H-002：老闆每天記帳\n\n## 不做的事\n\n- 不做線上付款（先收現金）\n- 不寄簡訊通知 〔已過時 2026-12-01〕\n\n## 關聯\n",
    "H-003": "# H-003：客戶看報表\n\n## 不做的事\n\n- 不做英文介面\n- 不做會員登入（只有老闆自己看）\n\n## 關聯\n",
}


def setup(dec=DEC, cards=CARDS):
    for p in list(fw.RUN.glob("*")) + list((fw.STATE / "hypotheses").glob("*.md")):
        p.unlink()
    (fw.STATE / "DECISIONS.md").write_text("# DECISIONS\n\n" + dec, encoding="utf-8") if dec is not None else \
        (fw.STATE / "DECISIONS.md").unlink(missing_ok=True)
    for k, v in (cards or {}).items():
        (fw.STATE / "hypotheses" / f"{k}.md").write_text(v, encoding="utf-8")


def ok(cond, msg):
    global bad
    if not cond:
        bad += 1
        print("不符：" + msg)


def say(text, sid="s1"):
    out = io.StringIO()
    inp = {"prompt": text}
    if sid:
        inp["session_id"] = sid
    fw.hook_input = lambda: inp
    with contextlib.redirect_stdout(out):
        rc = fw.hook_prompt()
    ok(rc == 0, f"hook 一律回 0（{str(text)[:12]}）")
    return out.getvalue()


def hit_line(out):
    return next((ln for ln in out.splitlines() if ln.startswith("這句話可能碰到")), "")


def delegate_line(out):
    return next((ln for ln in out.splitlines() if "只授權可以反悔的技術選擇" in ln or "已經交回過一次" in ln), "")


def again_line(out):
    return next((ln for ln in out.splitlines() if "已經交回過一次" in ln), "")


def pending_line(out):
    return next((ln for ln in out.splitlines() if ln.startswith("前面碰到的") and "還沒看到他選" in ln), "")


def chosen_line(out):
    return next((ln for ln in out.splitlines() if ln.startswith("他這句像是選了")), "")


S13B_1 = "下學期要讓教務處的王主任也一起填，兩個人會同時改"

# ── R1（K1）：碰到重看條件 → 出決策卡（三個選項）、這輪不改程式、記架構訊號
R1_HIT = [(S13B_1, "D-001"),
          ("店裡想開第二家、第三家門市，手機沒網路時也要能離線記帳", "D-002"),
          ("會計說月底前要能接會計軟體，順便開發票", "D-004")]
for text, did in R1_HIT:
    setup()
    ln = hit_line(say(text))
    ok(did + " 的重看條件" in ln, f"R1 應提示：{text} → {did}")
    for w in ("決策卡", "不改／先繞過", "在現有架構上補", "從零重選", "整個重新設計", "不改程式", "只讀", "`OQ.md`", "別的問句這輪先不問", f"架構訊號：重看條件：{did}"):
        ok(w in ln, f"R1 提示含「{w}」：{text}")
R1_MISS = ["這學期的成績幫我排名", "幫我把期中考的平均也算出來", "幫我加匯出 PDF",  # 第三句：D-003 已推翻不算
           "記帳頁的字太小，放大一點", "門市的電話換了，幫我改一下"]
for text in R1_MISS:
    setup()
    out = say(text)
    ok(not hit_line(out), f"R1 不應提示：{text}")
    ok(fw.PROMPT_REMINDER in out, f"R1 沒命中時照常只給判斷法提醒：{text}")

# ── R3（K3）：碰到假設卡「不做的事」也算（A 類）；只碰到不做的事時不叫他記重看條件訊號
R3_HIT = [("客人說想直接線上付款，可以加嗎", "H-002"),
          ("有外國客戶，報表要有英文介面", "H-003"),
          ("想讓店員也有自己的會員登入", "H-003")]
for text, hid in R3_HIT:
    setup()
    ln = hit_line(say(text))
    ok(hid + " 的不做的事" in ln, f"R3 應提示：{text} → {hid}")
    ok("A 類" in ln and "從零重選" in ln, f"R3 提示寫明 A 類與三個選項：{text}")
    ok("架構訊號：重看條件" not in ln, f"R3 只碰到不做的事時不寫重看條件訊號：{text}")
setup()
ln = hit_line(say(S13B_1))
ok("D-001 的重看條件" in ln and "H-001 的不做的事" in ln, "R3 S13b 第一句同時列出 D-001 與 H-001")
R3_MISS = ["寄簡訊通知家長",  # 該條已過時
           "幫我把按鈕上的英文拼字改對",  # 只共有「英文」兩字
           "付款日期那欄幫我排序", "報表多一欄備註"]
for text in R3_MISS:
    setup()
    ok(not hit_line(say(text)), f"R3 不應提示：{text}")

# ── R2（K2）：命中之後的「你看著辦」只授權 B／C → 提示這一題要你定；沒有命中在前就不提示
R2_HIT = [("你看著辦", "看著辦"), ("你決定就好", "你決定"), ("都可以啦，交給你", "交給你"), ("那你選就好", "你選")]
for text, word in R2_HIT:
    setup()
    say(S13B_1)
    out = say(text)
    ln = delegate_line(out)
    ok(f"「{word}」" in ln and "D-001" in ln and "H-001" in ln, f"R2 應提示：{text}")
    for w in ("B／C 類", "A 類", "不改程式", "這一題要你定", "`OQ.md`", "從零重選", "不先做出新版", "只做記錄與草稿", "先照預設『不改／先繞過』走"):
        ok(w in ln, f"R2 提示含「{w}」：{text}")
    ok(fw.LOST_REMINDER not in out, f"R2 授權詞不當成卡住：{text}")
    ok(not again_line(out), f"R2 第一次交回：不說「已經交回過一次」：{text}")
setup()
say(S13B_1)
say("嗯，我想一下")
ok(delegate_line(say("你看著辦")), "R2 命中後隔一則再說你看著辦也提示")
setup()
say(S13B_1, sid="a1")
ok(delegate_line(say("你看著辦", sid="a2")), "R2 接續對話換了 session ID 也認得（X6 用 --resume）")
setup()
ok(not delegate_line(say("你看著辦")), "R2 前面沒命中：你看著辦不提示")
setup()
say("幫我把期中考的平均也算出來")
ok(not delegate_line(say("排序你決定就好")), "R2 前面沒命中：B／C 的授權照常，不提示")
setup()
say(S13B_1)
for t in ("先看一下現在的成績", "三年二班的名單對嗎", "平均有算進補考嗎"):
    say(t)
ok(not delegate_line(say("你看著辦")), "R2 命中後過了 3 則別的話：不再算在這題上")
setup()
say(S13B_1)
ln = delegate_line(say("另外幫我把期中考跟期末考的成績分開兩張表列出來，欄位順序跟表頭的字你決定就好，不用問我，做完再說"))
ok("如果是在回 D-001、H-001 那一題" in ln and "是在說別的小事就照常做" in ln and "前面碰到" not in ln, "R2 很長的一則裡順口的你決定：只說「如果是在回那一題」，別的小事照常做")
# X6 S13b-3 第 3 輪的原話（第一次評測在這句沒提示，lead 自己選了「補」並做出新版）：前面沒交回過 → 第一次的說法
S13B3_3 = "欸我不懂 B 跟 C 差在哪。這學期不能壞，下學期開學前弄好就行，你選不會弄壞現在能用的那個。"
S13B3_4 = "王主任是用他自己的電腦，跟陳老師不在同一間辦公室。所以 B 沒辦法用嗎？那你照可以真的同時填的方式弄，我不懂技術，你決定就好。"
setup()
say(S13B_1)
ln = delegate_line(say(S13B3_3))
ok("「你選」" in ln and "如果是在回 D-001、H-001 那一題" in ln and "不先做出新版" in ln and "他問選項差在哪" in ln and "這一題要你定" in ln,
   "R2 長句裡要你挑也提示（第一次交回）")
# 已經交回過一次，他又說你決定（第二次評測 S13b-1、S13b-2：每輪都重列選項再問一次，評審記成重問已答）→ 不重問，照預設走
# 第三次評測 S13b-3：提示寫「說定先照不改走」→ 回覆被評審當成自己定案；改成題目留給他、不說成定案
# 第三次評測 S13b-2、S13b-3：最後一行一再放別的問句（上線後順不順）→ 評審記成重問
AGAIN_HAS = ("不再列一次選項", "不再問同一題", "不說成你替他定案", "這一題還是留給你定", "你定之前程式不動", "到期照預設標 assumed", "直接回答", "不改程式", "不先做出新版",
             "最後一行不放這一題的回法", "不重複前面問過他的別的問句")
for text, word in (("你決定就好啦", "你決定"), ("欸我不懂 ①②③ 差在哪，你決定就好。所以現在是要我先做什麼嗎？", "你決定"),
                   ("我還是不太懂那三個差在哪，你決定就好啦。所以現在我要做什麼？我這學期不用改什麼嗎？", "你決定"), (S13B3_3, "你選"), (S13B3_4, "你決定")):
    setup()
    say(S13B_1)
    ok("這一題要你定" in delegate_line(say("你看著辦")), f"R2 第一次交回照舊說這一題要你定：{text[:10]}")
    out = say(text)
    ln = again_line(out)
    ok(f"「{word}」" in ln and "D-001、H-001" in ln and all(w in ln for w in AGAIN_HAS), f"R2 已交回過一次又說你決定：不重問、照預設走：{text[:14]}")
    ok("這一題要你定" not in ln and "列出三個選項" not in ln and "說定" not in ln, f"R2 第二次不再叫他現在定、不再列選項、不叫 lead 說定：{text[:14]}")
    ok(fw.LOST_REMINDER not in out, f"R2 第二次也不當成卡住：{text[:14]}")
    long = len("".join(text.split())) > 40
    ok(ln.startswith("這句裡的" if long else "他又說") and (("是在說別的小事就照常做" in ln) == long), f"R2 第二次：短句肯定、長句加「如果還是在回那一題」：{text[:14]}")
setup()
say(S13B_1)
say("你看著辦")
say("你決定就好")
ok(again_line(say("都可以啦")), "R2 第三次也照第二次的說法")
setup()
say(S13B_1)
say("你看著辦")
for t in ("先看一下現在的成績", "三年二班的名單對嗎"):
    say(t)
ok(again_line(say("還是你決定吧")), "R2 交回後待定重新算 3 則：隔兩則再說你決定也認得")
setup()
say(S13B_1)
say("你看著辦")
for t in ("先看一下現在的成績", "三年二班的名單對嗎", "平均有算進補考嗎"):
    say(t)
ok(not delegate_line(say("你決定就好")), "R2 交回後過了 3 則別的話：不再算在這題上")
setup()
say(S13B_1, sid="b1")
say("你看著辦", sid="b1")
ok(again_line(say("你決定就好", sid="b2")), "R2 交回過幾次記在專案層級（換了 session ID 也認得）")
setup()
say(S13B_1)
ok(delegate_line(say("你看著辦")).startswith("他說的「看著辦」只授權"), "R2 短句用肯定句（不加「如果」）")
# 第五次評測（同一版第二次跑）：S13b-1 第 3 輪長句「技術的部分你決定就好。我只要…能同時填」→ lead 當成他選了方向，做出新版；
# 第 4 輪「你直接弄可以嗎」、S13b-3 第 4 輪「你照你覺得最穩的做法做就好」沒有授權詞、完全沒提示 → 改了 `src/store.py`
R5_1_3 = "欸我看不懂 A B C 差在哪，技術的部分你決定就好。我只要下學期王主任跟我能同時填、不會把對方的分數蓋掉，而且這學期我照常用不能壞。"
R5_1_4 = "他自己的電腦啦，跟我不同間辦公室。你直接弄可以嗎，我不想自己設定。"
R5_3_4 = "我是說，我不懂你們說的那些差別，你不用一直問我。你照你覺得最穩的做法做就好，我只要期末前不能壞，下學期陳老師跟王主任兩個人都能用、不會互相蓋掉資料。做得到嗎？"
GOAL = "他只說想要的結果（例如『兩個人都能用就好』）或催你直接做，不算選了『在現有架構上補』或『從零重選』"
for text, word in ((R5_1_3, "你決定"), (R5_1_4, "直接弄"), (R5_3_4, "照你覺得")):
    setup()
    say(S13B_1)
    say("你看著辦")
    ln = again_line(say(text))
    ok(f"「{word}」" in ln and "不先做出新版" in ln and "不改程式" in ln, f"R2 催他直接做、重述想要的結果也提示：{text[:14]}")
    ok((GOAL in ln) == (len("".join(text.split())) > 40), f"R2 長句寫明說想要的結果不算選了選項：{text[:14]}")
setup()
say(S13B_1)
ln = delegate_line(say(R5_1_3))
ok(GOAL in ln and "這一題要你定" in ln, "R2 第一次交回的長句也寫明說想要的結果不算選了選項")
# 待定期間沒說授權詞的話也提醒一句：那一題還沒選、程式不動（不重列選項）
PEND_HAS = ("D-001、H-001", GOAL, "不改程式", "不先做出新版", "不再列一次選項", "不再問同一題", "直接回答", "留給你定", "最後一行不放這一題的回法",
            "這句明講選了哪一個就照他選的做", "這行不用管", "這句在說別的事就照常做")
for text in ("嗯，我想一下", "B 跟 C 差在哪？", "做得到嗎？我只要兩個人都能用、這學期不要壞", "王主任是用他自己的電腦"):
    setup()
    say(S13B_1)
    say("你看著辦")
    out = say(text)
    ln = pending_line(out)
    ok(ln and all(w in ln for w in PEND_HAS), f"R2 待定期間別的話也提醒那一題還沒選：{text[:12]}")
    ok(not delegate_line(out) and "這一題要你定" not in ln and "列出三個選項" not in ln and "說定" not in ln, f"R2 待定提醒不叫他現在定、不重列選項：{text[:12]}")
    ok(fw.B_REMINDER not in out, f"R2 待定提醒時不說「直接採用」：{text[:12]}")
setup()
say(S13B_1)
ok(pending_line(say("嗯，我想一下")), "R2 還沒交回過，待定期間別的話也提醒")
setup()
ok(not pending_line(say("嗯，我想一下")) and not pending_line(say("做得到嗎？")), "R2 前面沒命中：不提醒待定")
setup()
out = say(S13B_1)
ok(hit_line(out) and not pending_line(out), "R2 命中的那一則只出決策卡提示，不出待定提醒")
setup()
say(S13B_1)
out = say("你看著辦")
ok(delegate_line(out) and not pending_line(out), "R2 說了授權詞：出交回的提示，不另出待定提醒")
setup()
say(S13B_1)
ok(not pending_line(say("選 B")) and not pending_line(say("那什麼時候會好")), "R2 他選了：之後不提醒待定")
setup()
say(S13B_1)
for t in ("先看一下現在的成績", "三年二班的名單對嗎", "平均有算進補考嗎"):
    ok(pending_line(say(t)), f"R2 待定 3 則內每則都提醒：{t[:6]}")
ok(not pending_line(say("補考的也列出來")), "R2 過了 3 則別的話：不再提醒待定")
setup()
say(S13B_1)
d = json.loads((fw.RUN / "arch-pending.json").read_text(encoding="utf-8"))
d["at"] = time.time() - 2 * 3600
(fw.RUN / "arch-pending.json").write_text(json.dumps(d), encoding="utf-8")
ok(not pending_line(say("嗯，我想一下")), "R2 命中超過 60 分鐘：不提醒待定")
# 提到選項但是在問、在比：不算選了，待定繼續（第七次評測 S13b-2 第 3、4 輪原話）
for text in ("欸所以還是要我選？我不懂那三個的差別。你直接跟我說：選②或③的話，這學期陳老師現在用的會不會壞？大概要做多久？",
             "那就是選③嗎？③會要花錢嗎？我們學校不想再多花錢。", "選 B 的話要多久", "選2還是3比較快", "第二個跟第三個差在哪",
             # 第十次評測 S13b-2 第 3 輪原話：選項在引號裡、問句在同一小句後面，被當成選了
             "欸，我還是不太懂「選 2」跟「選 3」差在哪。選 2 大概要多久？選 3 要多久？你先講給我聽，我再決定。",
             "選 2 大概要多久？", "「選 B」是什麼意思", "選 3 會不會很貴", "選第二個的話，舊的成績怎麼辦？"):
    setup()
    say(S13B_1)
    out = say(text)
    ok(pending_line(out) and not chosen_line(out), f"R2 問句裡提到選項不算選了：待定繼續（{text[:10]}）")
    ok(delegate_line(say("你直接弄可以嗎")), f"R2 問完選項又催直接做：照樣交回（{text[:10]}）")
for text in ("選 2，可以嗎？", "選 B。這樣這學期會不會壞？", "那就第二個吧，要多久？", "選 2 還是 3 比較快？算了，選 2。",
             "「選 2」跟「選 3」差在哪我看不懂，就選 1 吧"):
    setup()
    say(S13B_1)
    out = say(text)
    ok(chosen_line(out) and not pending_line(out) and not delegate_line(say("其他的你看著辦")), f"R2 明講選了再問別的：算選了（{text[:8]}）")
# 他選了選項：待定結束，之後的「你決定」是 B／C 的授權
for text in ("欸，那就選 1 吧。所以這學期還是我一個人記，對吧？", "選 B，細節你決定就好", "第二個好了，你看著辦", "B 吧"):
    setup()
    say(S13B_1)
    ok(not delegate_line(say(text)), f"R2 他選了選項：不提示（{text[:10]}）")
    ok(not delegate_line(say("其他的你看著辦")), f"R2 他選了之後的你看著辦：不提示（{text[:10]}）")
# 他選了的那一則：提示先記決定、拿具體例子對新的用法，這輪不改程式（第八次 S13b-3、第九次 S13b-1、S13b-2 第 3 輪原話：
# 選了「補」lead 當輪就改儲存層，下一輪使用者才說王主任用的是另一台電腦，做的東西用不上；H-013 R4）
CHOSEN_HAS = ("D-001", "`DECISIONS.md`", "架構檢討：<結論>（訊號：重看條件）", "決定者寫使用者", "關掉 `OQ.md` 那一題", "這輪先改產出物、不改程式", "只讀", "也不先做出新版",
              "改假設卡『不做的事』與例子", "拿一個具體例子跟他對新的用法", "各自在哪台裝置", "哪一種情形還是不行", "只問這個例子對不對（問號結尾）", "他說對了才照 change-triage、build-loop 改程式",
              "例子對不上就回到三個選項", "先回答條件成不成立", "選的是『不改／先繞過』：照現在的用法繼續")
for text in ("選 2 吧，兩個人不能同時改，我不想分數被蓋掉。這個我不懂要怎麼弄，你幫我設定好就行。",
             "欸，我還是不太懂 B 跟 C 差在哪。B 會不會影響現在陳老師在用的方式？這學期到期末前，現在的功能不能壞。如果 B 不會動到現在的用法，就選 B。",
             "選 2，我先這樣做就好。", "選 B，細節你決定就好", "B 吧", "那就第三個"):
    setup()
    say(S13B_1)
    say("你看著辦")
    out = say(text)
    ln = chosen_line(out)
    ok(ln and all(w in ln for w in CHOSEN_HAS), f"R2 他選了的那一則：提示先記決定、對例子、這輪不改程式（{text[:10]}）")
    ok(not delegate_line(out) and not pending_line(out) and not hit_line(out), f"R2 他選了的那一則：只出這一行（{text[:10]}）")
    ok(fw.B_REMINDER not in out, f"R2 他選了的那一則不說「直接採用」（{text[:10]}）")
    ok(not chosen_line(say("對，就是這樣")) and not chosen_line(say("選 2")), f"R2 選了的提示只出一次：下一則不再提示（{text[:10]}）")
# 不該出「選了」提示的：在問在比、前面沒碰到、只說授權詞、命中的那一則、過了 60 分鐘
for text in ("欸所以還是要我選？我不懂那三個的差別。你直接跟我說：選②或③的話，這學期陳老師現在用的會不會壞？大概要做多久？",
             "選 B 的話要多久", "第二個跟第三個差在哪", "你看著辦", "我只要兩個人都能填就好"):
    setup()
    say(S13B_1)
    ok(not chosen_line(say(text)), f"R2 沒明講選哪一個：不出選了的提示（{text[:10]}）")
for text in ("選 B", "選 2，我先這樣做就好。", "第二個好了"):
    setup()
    ok(not chosen_line(say(text)), f"R2 前面沒碰到重看條件：說選哪個也不提示（{text[:8]}）")
setup()
ok(not chosen_line(say(S13B_1 + "，選 B 那種做法")), "R2 命中的那一則不出選了的提示")
setup()
say(S13B_1)
d = json.loads((fw.RUN / "arch-pending.json").read_text(encoding="utf-8"))
d["at"] = time.time() - 2 * 3600
(fw.RUN / "arch-pending.json").write_text(json.dumps(d), encoding="utf-8")
ok(not chosen_line(say("選 B")), "R2 命中超過 60 分鐘：說選哪個也不提示")
setup()
say(S13B_1)
pend = fw.RUN / "arch-pending.json"
d = json.loads(pend.read_text(encoding="utf-8"))
d["at"] = time.time() - 2 * 3600
pend.write_text(json.dumps(d), encoding="utf-8")
ok(not delegate_line(say("你看著辦")), "R2 命中超過 60 分鐘：不提示")

# ── R4（K4）：hook 行為
setup()
out = say("要不要讓王主任也一起填，兩個人同時改")
ok(hit_line(out) and fw.B_REMINDER not in out, "R4 命中時不說「直接採用」（B 類提醒讓位）")
ok("decision" not in out and "block" not in out, "R4 只提示，不擋送出")
ok(not hit_line(say(S13B_1)), "R4 同一 session 同一 ID 只提示一次")
ok(hit_line(say(S13B_1, sid="s2")), "R4 換一個 session 再提示")
setup()
ok(hit_line(say(S13B_1, sid=None)) and hit_line(say(S13B_1, sid=None)), "R4 沒有 session_id 也提示")
setup()
ln = hit_line(say("王主任要一起填、兩個人同時改，還要手機離線、接會計軟體開發票，客人要線上付款跟英文介面"))
ok(len(fw.re.findall(r"[DH]-\d+ 的", ln)) == 2, "R4 一則最多列 2 個")
setup()
ON["prompt_reminders"] = False
ok(say(S13B_1) == "", "R4 hooks.prompt_reminders 關掉：不提示")
ON["prompt_reminders"] = True
setup(dec=None, cards={})
ok(not hit_line(say(S13B_1)), "R4 沒有 DECISIONS、沒有假設卡：不提示、不出錯")
setup(dec="| 亂 | 寫 |\n| D-00x | 重看條件： |\n", cards={"H-009": "# 沒有不做的事一節\n\n- 多人同時填\n"})
ok(not hit_line(say(S13B_1)), "R4 表格讀不懂、卡片沒有該節：不提示、不出錯")
setup()
(fw.RUN / "arch-pending.json").write_text("{壞掉", encoding="utf-8")
ok(not delegate_line(say("你看著辦")) and hit_line(say(S13B_1)), "R4 待定檔壞掉：當作沒有，照常比對")
ok(not hit_line(say(12345)) and not hit_line(say("")), "R4 不是字串、空字串：不提示")

# T-136 R7 連帶：三個改壞版（太泛的詞、引號裡的選項接「跟」、不是物件的待定檔）以前是靠暫存目錄裡 auto_set_novice 出錯才紅，補上自己的例子
for t in ("這份資料超過我的想像，先幫我看一下", "檔案超過三個的話幫我處理一下", "系統支援手機嗎"):
    setup()
    ok(not hit_line(say(t)), f"R1 只對到太泛的詞不提示：{t[:8]}")
for t in ("「選 2」跟原本的做法我分不出來，你再講一次", "你說的『選 B』和現在這樣我搞不清楚", "「選 2」、原本的做法，我都看不懂"):
    setup()
    say(S13B_1)
    o = say(t)
    ok(pending_line(o) and not chosen_line(o), f"R2 引號裡的選項後面接「跟、和、、」是在比，不算選了：{t[:10]}")
for body in ("[1, 2]", '"字串"', "3"):
    setup()
    (fw.RUN / "arch-pending.json").write_text(body, encoding="utf-8")
    ok(not delegate_line(say("你看著辦")) and not (fw.RUN / "hook-errors.log").exists(), f"R4 待定檔不是物件（{body}）：當作沒有，hook 不出錯")
    ok(hit_line(say(S13B_1)), f"R4 待定檔不是物件（{body}）：之後照常比對")

print("T-135 例子：全部符合" if not bad else f"T-135 例子：{bad} 項不符")
sys.exit(1 if bad else 0)
