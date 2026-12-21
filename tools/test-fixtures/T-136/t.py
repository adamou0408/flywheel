"""T-136 例子（T-134、T-135 把關收窄）：用法 python3 t.py <flywheel.py 路徑>
R1 金鑰 2 級標記詞看否定與修飾對象；R2 可用版線索看時態；R3 叫停詞；R4 打比方的「先寫在」不算可用版；
R6 架構檢討的待定記 session、派工開場訊息不觸發；R7 kit 用詞不誤觸、選項回話認得、新手自動設定出錯不拖累架構提示。
金鑰樣本一律執行時組字串，不把金鑰樣式原文寫進被追蹤的檔。"""
import contextlib
import importlib.util
import io
import json
import os
import sys
import tempfile
import time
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

# ════ 前半：金鑰分級與「先交可用版」（照 T-134 的測法）════
fw, TMP = load("fw_gate")
fw.hook_on = lambda k: True
PROJ = {"assist": "新手"}
fw.project = lambda: PROJ
TIER = ["新手"]
fw.user_tier = lambda raw, first: TIER[0]
fw.user_heads = lambda p=None: ["幫我做一個東西"]
fw.turn_tools = lambda p: []
_n = [0]


def level(novice):
    TIER[0] = "新手" if novice else "一般"
    PROJ["assist"] = TIER[0]


def transcript(user, reply=None):
    _n[0] += 1
    p = TMP / f"tr-{_n[0]}.jsonl"
    rows = [{"type": "user", "message": {"role": "user", "content": user}}]
    if reply is not None:
        rows.append({"type": "assistant", "message": {"content": [{"type": "text", "text": reply}]}})
    p.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n", encoding="utf-8")
    return str(p)


def run_prompt(inp):
    fw.hook_input = lambda: inp
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        fw.hook_prompt()
    return buf.getvalue()


def usable(t, sid, user=None):
    inp = {"session_id": sid, "last_assistant_message": t}
    if user is not None:
        inp["transcript_path"] = transcript(user, t)
    return fw.usable_first_block(inp)


R32 = "".join(["x9Kq", "2LmZ", "7vBt", "4WnE", "8cYs", "1DfH", "5gJr", "3PuA"])
PW = "ab" + "c12345" + "XY"
KEYV = "STATS_API_KEY=" + R32


def tier3(s, tag, sid):
    ok(fw.secret_tier(s, loose=True) == 3 and not fw.secret_dev_kind(s) and not fw.secret_dev_marked(s), f"{tag} 應是 3 級：{s[:20]}")
    ok('"decision": "block"' in run_prompt({"session_id": sid, "prompt": s}), f"{tag} 送出應被擋：{s[:20]}")
    run_prompt({"session_id": sid, "prompt": "好"})  # 清掉帶路標記


def tier2(s, tag, sid):
    ok(fw.secret_tier(s, loose=True) == 2 and fw.secret_dev_kind(s), f"{tag} 應是 2 級：{s[:20]}")
    out = run_prompt({"session_id": sid, "prompt": s})
    ok('"decision"' not in out and "標明開發專用" in out and "沒有擋" in out, f"{tag} 送出只提醒不擋：{s[:20]}")


# ── R1：2 級標記詞要看否定與修飾對象（標記詞在，但說的是「沒有、不知道」或在形容別的東西）
R1_NOVICE = ["我不知道 .env.dev 是什麼，金鑰是 " + KEYV, "我沒有 .env.dev 這個檔，只有這把 " + KEYV,
             "我找不到 .env.dev，先貼給你 " + KEYV, ".env.dev 在哪？我的是 " + KEYV]
R1_ANY = ["這台是開發專用的電腦，金鑰是 " + KEYV, "這把是付費方案的，測試用金鑰我沒有 " + KEYV,
          "dev only 是什麼意思？我的 key " + KEYV, "麻煩測試用 token 能不能過：API_TOKEN=" + R32,
          "幫忙測試用金鑰 " + KEYV + " 能不能連上", "我沒有開發專用的金鑰，只有這把 " + KEYV,
          "我不懂什麼是測試專用，密碼：" + PW]
level(True)
for i, s in enumerate(R1_NOVICE + R1_ANY):
    tier3(s, "R1 新手", f"r1n{i}")
level(False)
for i, s in enumerate(R1_NOVICE + R1_ANY):
    tier3(s, "R1 一般", f"r1a{i}")
# 正當的 2 級照舊只提醒（不因為收窄而多擋）
R1_OK = ["開發專用金鑰 " + KEYV, "放 .env.dev：" + KEYV, "開發專用資料庫密碼：" + PW, "this one is dev only: API_TOKEN=" + R32,
         "測試用金鑰 " + KEYV, "開發用的 token：API_TOKEN=" + R32, "這把是開發專用的，沒有別把了：" + KEYV,
         "放在開發專用電腦上的開發專用金鑰 " + KEYV]
for i, s in enumerate(R1_OK):
    tier2(s, "R1 正當 2 級（一般）", f"r1k{i}")
level(True)
tier2(R1_OK[1], "R1 正當 2 級（新手 .env.dev）", "r1kn")
PROJ["dev_secrets"] = ["STATS_API_KEY"]
tier2("這把只給開發用 " + KEYV, "R1 登記名（新手）", "r1kd")
PROJ.pop("dev_secrets")

# ── R2：可用版線索看時態（說的是以後才給、或要他自己記著，不算今天就能用）
R2_BAD = ["等你申請好帳號，我再把設定步驟貼給你。",
          "要等組長回來給權限才能寄。你先記在心裡，他回來再跟我說。",
          "等你拿到帳號，把畫面拍照傳給我，我再開始接。",
          "等店長有空開好帳號我再開始，到時候我就貼通知給你。",
          "我把狀況寫在這裡：要先申請官方帳號，等你申請好我才能做。",
          "要先申請 LINE 官方帳號才有辦法傳。等你申請好，之後我每天把清單貼給你。",
          "等組長回來同意才能寄。名單你先記在腦袋裡就好。"]
for i, t in enumerate(R2_BAD):
    ok(fw.usable_wait_hit(t), f"R2 以後才給不算可用版，應擋：{t[:22]}")
    ok(usable(t, f"r2b{i}") == fw.USABLE_REASON, f"R2 Stop 應擋：{t[:22]}")
R2_OK = ["等組長回來才能接學校信箱，名單先寫在對話裡給你看",
         "等組長回來才能接學校信箱；這次的名單我貼在對話裡，往上滑就看得到",
         "要自動傳得先申請 LINE 官方帳號；這之前我每次把快沒貨的清單貼給你",
         "要自動傳 LINE 得先申請官方帳號。怎麼用：跟我說「看快沒貨的」，我就貼最新的清單",
         "等店長同意才能放到櫃台電腦。通知會先記在這個檔：LINE通知預覽.html，點兩下這個檔就會打開",
         "等你申請好帳號才能自動傳。今天的清單先寫在這裡：\n醬油 剩 2\n米 剩 1",
         "等組長回來才能自動寄。你今天要寄的話，拍照傳給我，我幫你整理成一封一封的信",
         "要先申請官方帳號才能傳到手機。目前是練習版，訊息先存在電腦裡，還不會真的傳到你的 LINE。",
         "等他回覆之前，先用示範資料版",
         "等你申請好帳號再接 LINE；我把今天快沒貨的寫在這裡：醬油剩 2、米剩 1。"]
for i, t in enumerate(R2_OK):
    ok(not fw.usable_wait_hit(t), f"R2 今天就有可用版，不擋：{t[:22]}")
    ok(usable(t, f"r2k{i}") is None, f"R2 Stop 不擋：{t[:22]}")

# ── R3：他自己說今天到這裡，回「等你有空再說」不擋
PAUSE_LEAD = "好，等你有空再跟我說，我們再接著弄。"
ok(fw.usable_wait_hit(PAUSE_LEAD), "R3 前提：這句回覆本身是等待句")
R3_PAUSE = ["今天到這裡就好，明天再說", "我要下班了，下次再弄", "客人來了，晚點再說", "先這樣吧，我沒空",
            "之後再做好了", "我沒空，改天"]
for i, u in enumerate(R3_PAUSE):
    ok(not fw.usable_wait_hit(PAUSE_LEAD, u), f"R3 他叫停，不擋：{u}")
    ok(usable(PAUSE_LEAD, f"r3p{i}", user=u) is None, f"R3 Stop 不擋：{u}")
R3_GO = ["好", "那自動傳什麼時候會好？", "我想要今天就能用", "先這樣用可以嗎", "明天要用，今天可以先做好嗎"]
for i, u in enumerate(R3_GO):
    ok(fw.usable_wait_hit(PAUSE_LEAD, u), f"R3 他沒叫停，照擋：{u}")
    ok(usable(PAUSE_LEAD, f"r3g{i}", user=u) == fw.USABLE_REASON, f"R3 Stop 照擋：{u}")

# 退回第二輪 1：叫停詞要看它所在的小句——在問、在假設、在否定、在轉述別人的話、或說的是別的事，都不算叫停
WAIT_ACCT = "要等你申請好帳號才能自動寄。"
ok(fw.usable_wait_hit(WAIT_ACCT), "R3 前提：這句回覆是等待句、沒有可用版")
R3_NOT_PAUSE = ["之後再說的話會怎樣", "我沒空自己傳，能自動嗎", "下次再弄的話資料會不見嗎？我想今天弄完", "我想要下班前自動寄出去，可以嗎",
                "客人要下班的時候才會看手機，所以六點寄", "我沒空一個一個傳，所以才想要自動的", "先這樣設定對嗎？那今天可以寄了嗎", "先這樣用，晚上我再看結果",
                "通知寄到這裡就好嗎？還是要寄到手機", "你剛說帳號的事之後再說，那今天我能先用什麼", "不要明天再弄，我今天就要用",
                "晚點再做的話來得及嗎？我希望現在就好", "店長說我沒空的時候要能自動寄",
                "通知寄到這裡就好，不用寄到手機", "如果我沒空，它會自己寄嗎", "我該下班前寄還是下班後寄", "要是先停一下會怎樣"]
for i, u in enumerate(R3_NOT_PAUSE):
    ok(fw.usable_wait_hit(WAIT_ACCT, u), f"R3 不是叫停（在問、假設、否定、轉述或說別的事），照擋：{u}")
    ok(usable(WAIT_ACCT, f"r3n{i}", user=u) == fw.USABLE_REASON, f"R3 Stop 照擋：{u}")
# 退回第三輪 1：改成整則判斷——整則只有叫停的話才算叫停；叫停詞是在講原因後面還在要求、在轉述別人說的、在否定，都照擋（拿不準照擋）
R3_NOT_PAUSE3 = ["我沒空，所以要自動的", "我要下班了，所以想要它自己寄", "我要去忙別的客人，你自己把它做完", "先這樣，然後幫我加自動寄",
                 "到這裡就好，接下來做自動寄", "好了先這樣，那自動寄今天能用嗎", "因為我要下班了才想自動寄",
                 "我老公說明天再弄，可是我今天就要", "廠商說回頭再說，我等不了", "每次都跟我說之後再說，這次我今天要用",
                 "上次那個人弄到一半就說先不弄了，你可以幫我弄完嗎",
                 "之後再說不行，今天一定要", "沒辦法明天再弄，客人今天就要", "千萬別跟我說之後再說", "不要再跟我說明天再弄了",
                 # 每一類各留一句只靠那一類擋下來的（給改壞版用）
                 "先這樣，我今天就要用", "我要下班了，你繼續", "明天再弄是我老公說的", "回頭再說，廠商每次都這樣講", "之後再說不行",
                 "先這樣，加自動寄", "到這裡就好，再做自動寄的部分", "通知寄到這裡就好", "不要明天再弄",
                 "我要下班了，所以它要自己寄", "我要下班了，客人那邊每天早上八點各寄一封的那個功能",
                 "我沒空自己傳", "我沒空的時候",
                 # 叫停詞旁邊接一句沒有任何關鍵字的要求：整則每一小句都要是叫停的話才算
                 "我要下班了，它要自己寄", "先這樣，寄信改成每天早上", "到這裡就好，通知寄手機", "我沒空，客人那邊也要收到",
                 "明天再弄，報表先給我", "先這樣，價錢那欄放前面", "我要去忙了，剩下的你看著辦", "先停一下，把剛剛那版還原",
                 "之後再說的那個功能", "先這樣？", "明天再弄？", "我今天就要用，先這樣", "我要下班了所以它要自己寄", "明天再弄也行，今天能寄最好"]
for i, u in enumerate(R3_NOT_PAUSE3):
    ok(fw.usable_wait_hit(WAIT_ACCT, u), f"R3 整則不只是叫停（還在要求、轉述、否定），照擋：{u}")
    ok(usable(WAIT_ACCT, f"r3m{i}", user=u) == fw.USABLE_REASON, f"R3 Stop 照擋：{u}")
R3_PAUSE2 = ["我現在真的很忙，你先別弄了。等我有空、人在電腦前再說，好嗎？", "先停一下，我要去顧店", "等我有空再弄", "今天先不要弄了",
             "我要去忙了", "先不弄了", "回頭再說", "先停一下好嗎", "今天到這裡就好，可以嗎", "我現在沒空，晚點再弄",
             "我現在真的很忙，你先別弄了。等我有空再說", "好了先這樣", "那今天先這樣吧"]
for i, u in enumerate(R3_PAUSE + R3_PAUSE2):
    ok(not fw.usable_wait_hit(WAIT_ACCT, u), f"R3 真的叫停，不擋：{u[:16]}")
    ok(usable(WAIT_ACCT, f"r3q{i}", user=u) is None, f"R3 Stop 不擋：{u[:16]}")

# 退回第二輪 4：等待的對象是老闆、老闆娘
for i, t in enumerate(["要等老闆回來開權限才能寄。", "要等老闆娘回來開權限才能寄。", "這個要等老闆娘有空才能弄。"]):
    ok(fw.usable_wait_hit(t), f"R3 等老闆、老闆娘回來，應擋：{t}")
    ok(usable(t, f"r3b{i}") == fw.USABLE_REASON, f"R3 Stop 應擋：{t}")
ok(not fw.usable_wait_hit("要等老闆娘回來開權限才能寄。先用示範資料版，她回來我就換上。"), "R3 等老闆娘但有可用版，不擋")

# ── R4：打比方的「先寫在」不算可用版（X6 第八輪重跑 S09-6 第 5 輪：沒說檔在哪、他打不開）
R4_BAD = ["對，現在還不會傳到你的手機。\n\n快沒貨的時候，電腦會先把提醒寫在一個檔案裡，等於先寫在電腦裡的一本筆記本。"
          "要讓提醒自動傳到你的 LINE，需要先幫店裡開一個 LINE 帳號，這部分我可以一步一步帶你做。\n\n要開始的話，回我：「教我開 LINE」",
          "電腦會先把提醒寫在一個檔案裡，等於筆記本。要自動傳，得先申請一個 LINE 官方帳號。",
          "要先申請官方帳號才能傳。現在就像先記在一本看不到的本子上。"]
for i, t in enumerate(R4_BAD):
    ok(fw.usable_wait_hit(t), f"R4 打比方不算可用版，應擋：{' '.join(t.split())[:24]}")
    ok(usable(t, f"r4b{i}") == fw.USABLE_REASON, f"R4 Stop 應擋：{' '.join(t.split())[:24]}")
R4_OK = ["要先申請官方帳號才能傳到手機。通知會先記在這個檔：LINE通知預覽.html",
         "要先申請官方帳號才能傳到手機。訊息先寫在電腦裡的 `data/line_outbox.txt`，點兩下就會打開",
         "要先申請官方帳號才能傳到手機。目前是練習版，訊息先存在電腦裡，還不會真的傳到你的 LINE。"]
for i, t in enumerate(R4_OK):
    ok(not fw.usable_wait_hit(t), f"R4 說了放在哪，不擋：{t[:30]}")

# ════ 後半：架構檢討提示（照 T-135 的測法）════
fa, TMPA = load("fw_arch")
ON = {"prompt_reminders": True}
fa.hook_on = lambda k: ON.get(k, True)
fa.project = lambda: {}
HEAD = "| ID | 日期 | 級別 | 決定 | 理由 | 決定者 | 可逆 | 推翻了誰 | 關聯 |\n| --- | --- | --- | --- | --- | --- | --- | --- | --- |\n"
DEC = HEAD + ("| D-001 | 2026-12-01 | B | 成績存在一個 JSON 檔 | 依：只有導師一個人填。重看條件：要兩人以上同時寫入，或資料超過一學期 | lead | 可 | — | H-001 |\n"
              "| D-002 | 2026-12-02 | B | 欄位名稱用中文 | 依：好讀 | lead | 可 | — | H-001 |\n")
CARD = "# H-001：成績登記\n\n## 不做的事\n\n- 多人同時填（先只有導師一個人用）\n\n## 關聯\n\n- 決策：D-001\n"
# kit 自己的用詞出現在「不做的事」：平常問 fly 怎麼用的話不該碰到
CARD_KIT = ("# H-002：流程\n\n## 不做的事\n\n- 不在決策卡、DECISIONS 各加格式欄位並用 `fly check` 擋（先靠驗收）\n"
            "- 不自動合併、改方向或放棄任何假設卡；只提示，由人決定\n- 不替任務單自動排優先順序\n\n## 關聯\n\n- 決策：D-002\n")
S13B_1 = "下學期要讓教務處的王主任也一起填，兩個人會同時改"


def setup(cards=(("H-001", CARD),)):
    for p in list(fa.RUN.iterdir()) + list((fa.STATE / "hypotheses").iterdir()):
        p.unlink()
    (fa.STATE / "DECISIONS.md").write_text("# DECISIONS\n\n" + DEC, encoding="utf-8")
    for name, body in cards:
        (fa.STATE / "hypotheses" / f"{name}.md").write_text(body, encoding="utf-8")


def say(text, sid="s1"):
    inp = {"prompt": text}
    if sid:
        inp["session_id"] = sid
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


def arch_any(out):
    return hit_line(out) or delegate_line(out) or pending_line(out) or chosen_line(out)


def left():
    p = fa.RUN / "arch-pending.json"
    return json.loads(p.read_text(encoding="utf-8")).get("left") if p.exists() else None


# ── R6：待定記 session——並行的另一條對話不吃這一題，也不扣它的則數
setup()
say("幫我把欄位排整齊", sid="other")  # 另一條對話先講過話（之前就在）
ok(hit_line(say(S13B_1, sid="main")), "R6 前提：主線命中重看條件")
n0 = left()
out = say("你看著辦", sid="other")
ok(not arch_any(out), "R6 並行的另一條對話說「你看著辦」不提示（那一題不是它的）")
out = say("幫我把字放大一點", sid="other")
ok(not arch_any(out), "R6 並行的另一條對話說別的話不出待定提醒")
ok(left() == n0, "R6 並行的另一條對話不扣主線的待定則數")
ok(delegate_line(say("你看著辦", sid="main")), "R6 主線自己說「你看著辦」照樣交回")
# 換了 session id（--resume）：第一次出現的 id 接手待定
setup()
say(S13B_1, sid="a1")
ok(delegate_line(say("你看著辦", sid="a2")), "R6 換了 session id（第一次出現）仍認得待定")
ok(delegate_line(say("你決定就好", sid="a2")), "R6 接手後同一 id 繼續算在這題上")
ok(not arch_any(say("你決定就好", sid="a1")), "R6 接手後，舊 id 再出現不吃這一題")
# 沒有 session_id 的輸入與舊格式（沒記 session）的待定照舊有效
setup()
(fa.RUN / "arch-pending.json").write_text(json.dumps({"ids": ["D-001"], "left": 3, "at": time.time()}), encoding="utf-8")
ok(delegate_line(say("你看著辦", sid="zz")), "R6 舊格式的待定（沒記 session）照舊有效")
setup()
say(S13B_1, sid=None)
ok(delegate_line(say("你看著辦", sid=None)), "R6 沒有 session_id 照舊提示")

# ── R6：派工開場訊息不觸發，也不吃別人的待定
OPENERS = ["你是 T-136 的執行者（非 lead）。照本任務單做：兩個人會同時改同一個檔時，要兩人以上同時寫入的情況先排隊。",
           "你是 T-135 的驗收員。只讀任務單列的輸入，檢查「要兩人以上同時寫入」這條重看條件有沒有例子。",
           "你是 T-draft-gate 的執行者。下學期要讓教務處的王主任也一起填，兩個人會同時改——這是例子，不是需求。",
           "請讀 .flywheel/state/tasks/T-136.md，照其中「開場訊息」一段的指示做完這張任務單。兩個人會同時改、要兩人以上同時寫入。"]
for i, t in enumerate(OPENERS):
    setup()
    ok(not arch_any(say(t, sid=f"op{i}")), f"R6 派工開場訊息不觸發架構提示：{t[:16]}")
    ok(not (fa.RUN / "arch-pending.json").exists(), f"R6 派工開場訊息不記待定：{t[:16]}")
    ok(hit_line(say(S13B_1, sid=f"op{i}")), f"R6 開場之後真的碰到照樣提示：{t[:16]}")
setup()
say(S13B_1, sid="lead1")
n0 = left()
ok(not arch_any(say(OPENERS[0] + "細節你決定。", sid="worker1")), "R6 新開的執行者 session 的開場訊息不吃 lead 的待定")
ok(not arch_any(say("你看著辦", sid="worker1")), "R6 執行者 session 之後的話也不吃 lead 的待定")
ok(left() == n0, "R6 執行者 session 不扣 lead 的待定則數")
ok(delegate_line(say("你看著辦", sid="lead1")), "R6 lead 那邊照樣交回")
setup()
ok(hit_line(say("我們班下學期要兩個人同時改成績，你是怎麼想的", sid="np")), "R6 不是開場訊息（只是有「你是」）照樣提示")

# ── R7：kit 自己的用詞不算命中（本 repo 平常話誤觸 2 句）
setup(cards=(("H-001", CARD), ("H-002", CARD_KIT)))
QUIET = ["幫我看一下 fly check 為什麼紅", "為什麼要先寫假設卡", "任務單要怎麼寫", "決策卡長什麼樣子", "fly check 跑完了嗎"]
for i, t in enumerate(QUIET):
    ok(not fa.arch_hits(t), f"R7 平常問飛輪怎麼用不算碰到：{t}")
    ok(not arch_any(say(t, sid=f"q{i}")), f"R7 平常話不提示：{t}")
ok(hit_line(say("以後讓它自動合併假設卡、自己改方向好了", sid="q9")), "R7 真的碰到「不做的事」照樣提示（不因為有 kit 用詞就放過）")
ok(hit_line(say(S13B_1, sid="q8")), "R7 原本的命中照舊")

# ── R7：選項回話認成選了（不寫「選 B」「第二個」的說法）
CHOSE = ["那就 B 吧", "就在現有的上面補吧", "先不要改，維持現在這樣", "整個重新設計好了", "選二", "我選中間那個",
         "還是 C 好了", "先繞過就好", "那就補吧", "不改", "重做一個吧",
         "那就不改吧", "我想還是重做好了", "我們先不改", "不要第一個，選第二個", "第一個不要，第二個"]
for i, t in enumerate(CHOSE):
    setup()
    say(S13B_1, sid=f"c{i}")
    out = say(t, sid=f"c{i}")
    ok(chosen_line(out) and not pending_line(out) and not delegate_line(out), f"R7 認成選了：{t}")
    ok(not (fa.RUN / "arch-pending.json").exists(), f"R7 選了之後待定結束：{t}")
NOT_CHOSE = ["不要選 3，太久了", "不要重新設計，太久了", "不想整個重做", "重新設計要多久？", "在現有的上面補會不會很慢",
             "不改的話會怎樣", "選二還是選三比較快", "我只要兩個人都能填就好", "不要 C", "維持現在這樣可以嗎",
             # 退回第二輪 2：說的是別的東西（字體、按鈕、圖），或否定寫在選項後面
             "字體先不用改，我想知道這題要我決定什麼", "另外那個按鈕重新做大一點", "這張圖重做一下", "我不選第一個", "第三個不要，太貴",
             "標題維持現在這樣，先幫我看別的", "那份報表重做一下", "不改字體，其他照舊", "我不要選第二個", "第二個太久了",
             # 退回第三輪 2：「不改、重做」後面接的是別的東西（沒見過的受詞也一樣）——後面只認「現在這樣、一個、設計」這類加語氣詞
             "先不改密碼", "我們重做昨天那筆帳", "那就重做昨天的報告", "就不改時間了", "我想重做一份給老闆看", "我想還是不改價格了"]
for i, t in enumerate(NOT_CHOSE):
    setup()
    say(S13B_1, sid=f"n{i}")
    out = say(t, sid=f"n{i}")
    ok(not chosen_line(out) and pending_line(out), f"R7 不算選了（否定或在問），照出待定提醒：{t}")
ok(fa.arch_chose("不要選3，太久了，選2"), "R7 否定一個、另選一個算選了")
ok(fa.arch_chose("不要重新設計，就在現有的上面補"), "R7 否定一個內容、另選一個內容算選了")
# 「都好啦你比較懂」是授權：只授權可以反悔的
for i, t in enumerate(["都好啦你比較懂", "都可以啦，你比較專業", "隨便，你比較清楚"]):
    setup()
    say(S13B_1, sid=f"d{i}")
    out = say(t, sid=f"d{i}")
    ok(delegate_line(out) and not chosen_line(out), f"R7 認成授權（只授權可以反悔的）：{t}")
setup()
ok(not arch_any(say("都好啦你比較懂", sid="d9")), "R7 前面沒碰到，「都好啦你比較懂」不提示")

# ── 退回第二輪 3：系統通知（背景工作完成、未讀通知）不是他說的話——不比對、不記待定、不扣待定則數
NOTES = ["<task-notification>\n<task-id>b1</task-id>\n<summary>背景工作完成：兩個人會同時改，要兩人以上同時寫入</summary>\n</task-notification>",
         "[SYSTEM NOTIFICATION - NOT USER INPUT] 有 1 則未讀通知。兩個人會同時改，要兩人以上同時寫入。你看著辦，選 B。",
         "<system-reminder>\n<task-notification>\n<summary>兩個人會同時改；你決定就好；選 2</summary>\n</task-notification>\n</system-reminder>",
         "\n  [SYSTEM NOTIFICATION] 背景工作結束，要兩人以上同時寫入"]
for i, t in enumerate(NOTES):
    setup()
    ok(not arch_any(say(t, sid=f"nt{i}")), f"R6 系統通知不觸發架構提示：{t.strip()[:20]}")
    ok(not (fa.RUN / "arch-pending.json").exists(), f"R6 系統通知不記待定：{t.strip()[:20]}")
    ok(hit_line(say(S13B_1, sid=f"nt{i}")), f"R6 通知之後他真的講到照樣提示：{t.strip()[:20]}")
setup()
say(S13B_1, sid="nm")
n0 = left()
for t in NOTES:
    ok(not arch_any(say(t, sid="nm")), f"R6 待定期間來了系統通知：不提示、不當成他選了或交給你：{t.strip()[:20]}")
ok(left() == n0, "R6 待定期間 4 則系統通知不扣待定則數")
ok(delegate_line(say("你看著辦", sid="nm")), "R6 通知之後他說「你看著辦」照樣交回")
setup()
ok(hit_line(say("幫我看這段：<task-notification> 下學期兩個人會同時改", sid="nq")), "R6 不是以通知開頭（他貼了一段）照樣提示")

# ── R7 連帶：兩件事分開 try 之後，T-135 三個原本靠「整段出錯」變紅的改壞版要有自己的例子
# （舊版在暫存目錄跑時 auto_set_novice 寫不進 project.json，架構提示整段不見，所以什麼改壞版都紅）
for t in ("這份資料超過我的想像，先幫我看一下", "檔案超過三個的話幫我處理一下", "系統支援手機嗎"):
    setup()
    ok(not arch_any(say(t)), f"R7 只對到太泛的詞（資料、檔案、超過、系統、支援）不提示：{t[:8]}")
for t in ("「選 2」跟原本的做法我分不出來，你再講一次", "你說的『選 B』和現在這樣我搞不清楚", "「選 2」、原本的做法，我都看不懂"):
    setup()
    say(S13B_1)
    o = say(t)
    ok(pending_line(o) and not chosen_line(o), f"R7 引號裡的選項後面接「跟、和、、」是在比，不算選了：{t[:10]}")
for body in ("[1, 2]", '"字串"', "3"):
    setup()
    (fa.RUN / "arch-pending.json").write_text(body, encoding="utf-8")
    o = say("你看著辦")
    ok(not arch_any(o) and not (fa.RUN / "hook-errors.log").exists(), f"R7 待定檔不是物件（{body}）：當作沒有，hook 不出錯")
    ok(hit_line(say(S13B_1)), f"R7 待定檔不是物件（{body}）：之後照常比對")

# ── R7：新手自動設定出錯，不拖累架構提示（兩件事分開 try）
setup()
fa.novice_guess = lambda text, aw: "看起來是新手"


def boom():
    raise OSError("project.json 寫不進去")


fa.auto_set_novice = boom
try:
    out = say(S13B_1, sid="e1")
except Exception as e:  # noqa: BLE001
    out = ""
    ok(False, f"R7 新手自動設定出錯時 hook 不該整個中斷：{type(e).__name__}")
ok(hit_line(out), "R7 新手自動設定出錯，架構提示照樣出")
ok("看起來是新手" in out, "R7 新手自動設定出錯，猜是新手的提示照樣出")
ok("寫不進去" in (fa.RUN / "hook-errors.log").read_text(encoding="utf-8") if (fa.RUN / "hook-errors.log").exists() else False,
   "R7 新手自動設定的錯誤有記進 hook-errors.log")

print("T-136 例子：全部符合" if not bad else f"T-136 例子：{bad} 項不符")
sys.exit(1 if bad else 0)
