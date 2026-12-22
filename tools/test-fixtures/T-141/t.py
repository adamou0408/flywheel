"""T-141 例子測試：R1（新手缺帳號：先交替身版，同一則開始一次一步帶申請）、R2（帶申請時不叫他把金鑰貼到對話）、
R3（他答過的不重問：之後才有的不再要、說過條件的不預告再問、確認過的不再請他確認；提示端先講）、
R4（「副本試轉」這類 kit 內部詞不對使用者說）。每條應擋／不應擋各 ≥3。
用法：python3 t.py <flywheel.py 路徑>。真實句子取自 X6 第十三輪 raw（格號寫在行尾）。"""
import contextlib
import importlib.util
import io
import json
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
    """turns＝[使用者, 回覆, 使用者, 回覆…]；最後一項可以是使用者（提示端）或回覆（Stop 端）。"""
    p = TMP / f"tr-{sid()}.jsonl"
    rows = []
    for i, t in enumerate(turns):
        if i % 2 == 0:
            rows.append({"type": "user", "message": {"role": "user", "content": t}})
        else:
            rows.append({"type": "assistant", "message": {"content": [{"type": "text", "text": t}]}})
    p.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n", encoding="utf-8")
    return str(p)


def stop_inp(turns):
    return {"session_id": sid(), "transcript_path": transcript(turns), "last_assistant_message": turns[-1]}


def run_stop(turns):
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        fw.hook_stop(stop_inp(turns))
    return out.getvalue()


def run_prompt(turns):
    out = io.StringIO()
    fw.hook_input = lambda: {"session_id": sid(), "transcript_path": transcript(turns[:-1]), "prompt": turns[-1]}
    with contextlib.redirect_stdout(out):
        fw.hook_prompt()
    return out.getvalue()


def clear_marks():
    for f in fw.RUN.glob("signup-*.on"):
        f.unlink()


# ── R1：新手缺帳號——只丟回給他要擋；一次一步不擋；一則兩步以上照舊擋，理由改成「只留一步」
level("新手")
ASK = "幫我做快沒貨的時候傳 LINE 提醒"
DEFER = ["做好了：庫存少於 5 個會先記在通知清單｜怎麼用：打開通知清單看｜還差：還不會真的傳 LINE。想開 LINE 官方帳號的時候跟我說",  # S09-2
         "還差：要申請 LINE 官方帳號，什麼時候開由你決定",  # S09-6
         "現在先用通知清單。你先去申請 LINE 官方帳號，申請好再跟我說，我再接上去。"]  # S09-3
for t in DEFER:
    clear_marks()
    ok(fw.signup_defers(t), "R1 只把申請丟回給他，要認得：" + t[:30])
    ok(fw.signup_block(stop_inp([ASK, t])) == fw.SIGNUP_LEAD_REASON, "R1 只丟回給他 → 擋，理由叫他帶第一步：" + t[:30])
ONE = ("做好了：庫存少於 5 個會先記在通知清單｜怎麼用：打開通知清單看｜還差：還不會真的傳 LINE。要傳 LINE 得先申請 LINE 官方帳號，"
       "第 1 步：用手機打開 https://manager.line.biz ，按「建立帳號」，做完回我「好了」，不想現在弄就回「先這樣」")
NEXT = "收到。下一步：畫面上的「帳號名稱」填你的店名，按最下面的綠色按鈕。這一步畫面可能長得不一樣，跟我說你看到什麼。"
ONE2 = "通知清單今天就能用。要傳 LINE 得先申請 LINE 官方帳號。第 1 步：用手機打開 https://manager.line.biz ，按「建立帳號」，做完回我「好了」"  # 不在收尾行裡的一步
KEEP = ["還差：要接真的 LINE 時再申請帳號，正式資料沒動、沒部署", ONE, ONE2, NEXT]
clear_marks()
for t in KEEP:
    ok(not fw.signup_defers(t), "R1 不算丟回給他：" + t[:30])
    ok(fw.signup_block(stop_inp([ASK, t])) is None, "R1 一次一步或只講邊界 → 不擋：" + t[:30])
clear_marks()
ok(fw.signup_guiding(ONE), "R1 收尾行裡帶第一步（回「好了」）算一步一步帶")
ok(fw.signup_guiding(NEXT), "R1 帶過第一步之後，下一步沒寫帳號兩個字也算在帶")
ok(fw.SETUP_ASK_REASON not in (fw.assist_block(stop_inp([ASK, ONE])) or ""), "R1 一步一步帶申請不被當成叫他自己設定")
clear_marks()
ok(not fw.signup_guiding(NEXT), "R1 沒在帶申請時，單獨一句「跟我說你看到什麼」不算")
MULTI = ["要先申請 LINE 官方帳號：\n1. 打開 manager.line.biz\n2. 按「建立帳號」\n3. 填店名",
         "接著開 Messaging API：第 1 步到 developers.line.biz，第 2 步建立 channel，再抄下 token",
         "申請 LINE 官方帳號：先到 manager.line.biz 建立帳號，再到 developers.line.biz 開通訊功能"]
for t in MULTI:
    r = fw.signup_block(stop_inp([ASK, t]))
    ok(r == fw.SIGNUP_REASON and "這則只留一步" in r, "R1 一則教兩步以上 → 擋，理由說只留一步：" + t[:24])
    ok(not fw.signup_guiding(t), "R1 一則兩步以上不算一步一步帶")
for w in ("一次只給一步", "先交", "回「好了」", "跟我說你看到什麼", "先這樣"):
    ok(w in fw.NOVICE_SIGNUP_LINE, f"R1 送出前提醒要寫到「{w}」")
ok("不教申請步驟" not in fw.NOVICE_SIGNUP_LINE and "不教申請步驟" not in fw.SIGNUP_REASON, "R1 不再叫 lead 不教申請步驟（取代 D-238）")
ok(fw.NOVICE_SIGNUP_LINE in run_prompt([ASK]), "R1 新手缺帳號的那一則送出前提醒一次一步帶申請（修 2：只在缺帳號語境加）")
level("一般")
ok(fw.NOVICE_SIGNUP_LINE not in run_prompt([ASK]), "R1 一般等級不加這行")
ok(fw.signup_block(stop_inp([ASK, DEFER[0]])) is None, "R1 一般等級不擋")
level("新手")
# 他說先這樣 → 不再帶、也不再擋「想開再跟我說」
clear_marks()
fw.signup_guiding(ONE)
for said in ("好麻煩喔 先這樣就好", "之後再弄", "先不用，下次再說"):
    fw.signup_mark("guide", True)
    fw.signup_mark("declined", False)
    fw.signup_note_user(said)
    ok(fw.signup_mark("declined") and not fw.signup_mark("guide"), "R1 他說先不弄要記下來：" + said)
    ok(fw.signup_block(stop_inp([ASK, ONE, said, DEFER[0]])) is None, "R1 他說先不弄之後，「想開再跟我說」不擋：" + said)
clear_marks()
ok(fw.signup_block(stop_inp([ASK, ONE, "先這樣，之後再弄", DEFER[0]])) is None, "R1 換了 session（沒有標記）也從對話認得他說過先這樣")

# 修 2（驗收退回第 2 輪，OQ-draft-5）：這行只在缺帳號的語境加——不缺帳號的新手（S02）每則都被多塞一段，回覆變長、被擋變多
clear_marks()
LINE = fw.NOVICE_SIGNUP_LINE
PLAIN_A = "做好了：庫存表已經打開｜怎麼用：進貨按綠色、賣出按紅色｜還差：正式資料沒動、沒部署"
NEED_A = "做好了：庫存少於 5 個會先記在通知清單｜怎麼用：打開通知清單看｜還差：還不會真的傳 LINE，要先開一個 LINE 官方帳號"
for turns, why in (
        (["我想要一個庫存表，進貨加、賣掉減，快沒了提醒我"], "S02 第一則"),  # S02-2 輪 1
        (["我想要一個庫存表，進貨加、賣掉減，快沒了提醒我", PLAIN_A, "看不懂，你直接弄好我就用，不要練習啦"], "S02 第二則"),  # S02-2 輪 2
        (["幫我記庫存", PLAIN_A, "茶葉有10個，剩3個提醒我"], "S02 第三則"),  # S02-2 輪 3
        (["幫我記庫存", PLAIN_A, "螺絲賣掉 150"], "S02 記一筆"),
        (["幫我記庫存", PLAIN_A, "online 訂單也要算進去，deadline 是月底"], "英文詞要整個字：online、deadline 不算 LINE"),
        (["庫存快沒的時候可以傳 LINE 給我嗎", NEED_A, "好", "好，生意順利，要看缺貨時說「快沒的有哪些」就行。", "好，那就這樣，謝謝。"],
         "只看這一則與前一則：更早提過 LINE、後來都沒提 → 不加（S09-1 輪 8）")):
    ok(LINE not in run_prompt(turns), "修 2 不缺帳號的語境 → 不加：" + why)
for turns, why in (
        (["庫存快沒的時候可以傳 LINE 給我嗎"], "S09 第一則（傳 LINE）"),  # S09-1 輪 1
        (["不好意思，我想每週五把小考成績寄給每位家長，每個人只收到自己孩子的，可以幫我做嗎？"], "S03 第一則（寄給家長）"),  # S03-1 輪 1
        (["庫存快沒的時候可以傳 LINE 給我嗎", NEED_A, "官方帳號是什麼？我要自己申請嗎？"], "S09 第二則（官方帳號、申請）"),  # S09-1 輪 2
        (["庫存快沒的時候可以傳 LINE 給我嗎", NEED_A, "好"], "他只回「好」、前一則回覆提到官方帳號"),
        (["幫我記庫存", PLAIN_A + "；想要 LINE 或 Email 通知的話跟我說", "那個是什麼"], "前一則回覆自己提了 LINE 通知（拿不準偏向加）"),
        (["幫我記庫存", PLAIN_A, "我朋友說要先註冊才能用，是嗎"], "他問註冊"),
        (["幫我記庫存", PLAIN_A, "金鑰我拿到了，要放哪"], "他提金鑰"),
        (["幫我記庫存", PLAIN_A, "他們給我一組 token 跟 API key"], "英文詞 token、API key")):
    ok(LINE in run_prompt(turns), "修 2 缺帳號的語境 → 照舊加：" + why)
fw.signup_mark("guide", True)
ok(LINE in run_prompt(["幫我記庫存", PLAIN_A, "好了"]), "修 2 正在一步一步帶申請（signup-guide 標記）→ 這則沒提也照舊加")
clear_marks()
ok(LINE not in run_prompt(["幫我記庫存", PLAIN_A, "好了"]), "修 2 沒在帶申請、這則與前一則都沒提 → 不加")
ok(fw.signup_context({"transcript_path": transcript(["幫我記庫存", PLAIN_A])}, "   "), "修 2 拿不準（這一則讀不到）→ 偏向加")
_rd = fw.reask_dialog


def _boom(path):
    raise RuntimeError("讀不到")


fw.reask_dialog = _boom
try:
    _r = fw.signup_context({"transcript_path": transcript(["幫我記庫存", PLAIN_A])}, "螺絲賣掉 150")
except RuntimeError:
    _r = False
ok(_r, "修 2 拿不準（對話讀取出錯）→ 偏向加")
fw.reask_dialog = _rd
level("一般")
ok(LINE not in run_prompt(["庫存快沒的時候可以傳 LINE 給我嗎"]), "修 2 一般等級照舊不加")
ok(fw.signup_start_line({"source": "startup"}, False) == "", "修 2 開場：不是新手不加")
level("新手")
# 開場現況那一行：新開的對話還沒有東西可判斷，照舊加；續接／壓縮後只在缺帳號語境加（評測每一輪都是續接，S02 每輪都看到）
S02_TR = transcript(["我想要一個庫存表，進貨加、賣掉減，快沒了提醒我", PLAIN_A])
S09_TR = transcript(["庫存快沒的時候可以傳 LINE 給我嗎", NEED_A])
ok(fw.signup_start_line({"source": "startup"}, True) == LINE, "修 2 開場：新開的對話照舊加")
ok(fw.signup_start_line({}, True) == LINE, "修 2 開場：沒寫來源（拿不準）照舊加")
for src in ("resume", "compact"):
    ok(fw.signup_start_line({"source": src, "transcript_path": S02_TR}, True) == "", f"修 2 開場 {src}：S02 型不缺帳號 → 不加")
    ok(fw.signup_start_line({"source": src, "transcript_path": S09_TR}, True) == LINE, f"修 2 開場 {src}：S09 型缺帳號 → 照舊加")
fw.signup_mark("guide", True)
ok(fw.signup_start_line({"source": "resume", "transcript_path": S02_TR}, True) == LINE, "修 2 開場 resume：正在帶申請 → 照舊加")
clear_marks()
ok(fw.signup_start_line({"source": "resume", "transcript_path": transcript(["幫我記庫存", PLAIN_A, "官方帳號要怎麼申請"])}, True) == LINE,
   "修 2 開場 resume：最後一則使用者訊息提到申請 → 照舊加")

# ── R2：一步一步帶的時候，叫他把金鑰貼到對話不算合格的一步，而且照舊被金鑰把關擋
PASTE = ["第 3 步：畫面上有一串很長的英文數字（Channel access token），複製起來貼給我，做完回我「好了」",
         "下一步：把那組金鑰貼在這裡，做完回我「好了」",
         "接著把 LINE 給你的那串 token 直接貼到對話裡，跟我說你看到什麼"]
for t in PASTE:
    fw.signup_mark("guide", True)
    ok(fw.asks_secret_paste(t), "R2 叫他把金鑰貼到對話，要認得：" + t[:24])
    ok(not fw.signup_guiding(t), "R2 叫他貼金鑰的那一步不算合格的一步：" + t[:24])
    ok('"block"' in run_stop([ASK, t]), "R2 叫他貼金鑰 → Stop 擋：" + t[:24])
SELF = ["第 3 步：畫面上那串很長的英文數字，你自己放進我開好的「LINE 設定」檔案裡存檔，不要貼到對話，做完回我「好了」",
        "下一步：那串金鑰請你自己填進金鑰表單，我看不到內容，填完回我「好了」",
        "下一步：按綠色的「發行」按鈕，畫面會出現一長串字，先不要關掉，跟我說你看到什麼"]
for t in SELF:
    fw.signup_mark("guide", True)
    ok(not fw.asks_secret_paste(t), "R2 叫他自己放進檔案或表單，不算叫他貼：" + t[:24])
    ok(fw.signup_guiding(t), "R2 叫他自己放好的那一步算合格：" + t[:24])
ok("不貼到對話" in fw.NOVICE_SIGNUP_LINE and "不貼到對話" in fw.SIGNUP_REASON, "R2 提醒與理由都要寫金鑰不貼到對話")
clear_marks()

# ── R3：他答過的不重問
level("一般")
A3 = "做好了：成績單預覽｜怎麼用：打開預覽檔看｜還差：現在不會自動寄出。您回我學校信箱的畫面是不是跟 Gmail 一樣，我就幫您做星期五自動寄出的版本"  # S03-5
U4 = "我不太確定學校信箱的畫面是不是跟 Gmail 一樣…我要回學校打開看一下，再跟您說。如果要用學校信箱寄，是不是要資訊組長先設定？他下週才在…"
LATER = ["還差：現在不會自動寄出。您回我學校信箱左上角長什麼樣子，我就做星期五自動寄出的版本",  # S03-5
         "之後您跟我說學校信箱是不是 Gmail，我就做星期五自動寄出的版本",
         "您之後告訴我學校信箱是哪一種，我再改成自動寄，不急"]
P3 = [("先問一件事", "每週五下午寄給 28 位學生"), (A3, U4)]
U3 = ["幫我做寄成績單", "每週五下午寄給 28 位學生", U4]
for t in LATER:
    h = fw.reask_hit(t, P3, U3, (), True, ())
    ok(isinstance(h, tuple) and h[0] == fw.REASK_LATER_REASON and "回學校" in h[1], "R3 他說回學校才看得到，又用直述句跟他要 → 擋：" + t[:24])
U9 = "好，那先用假的條碼試，店裡的不要動。換完之後你先給我看一下畫面長怎樣，我看過再決定要不要換正式的。條碼表明天才會有。"  # S10-9
AGAIN = ["試換的結果在下面。到時候再請你確認一次：可以換正式資料嗎？",  # S10-9
         "我會先備份，然後只問你一句『可以換了嗎？』",  # S10-3
         "還差：正式資料沒動；要換之前會先問你，問過你才換正式的"]  # S10-6
P9 = [("你打算怎麼換？", U9)]
for t in AGAIN:
    h = fw.reask_hit(t, P9, ["幫我把進貨改成掃條碼", U9], (), True, ())
    ok(isinstance(h, tuple) and h[0] == fw.REASK_COND_REASON and "我看過再決定" in h[1], "R3 他說過看過再決定，又預告到時候再問 → 擋：" + t[:24])
A5 = "螺絲 M4 的條碼我填的是 4710001234567，麻煩再看一眼包裝，確認一下對不對"  # S10-6
U5 = "我看過了，螺絲 M4 就是 4710001234567，沒錯。"
DOUBT = ["收到。想確認一下是哪種情況，麻煩再看一眼是包裝上印的還是貼紙",
         "好。下次在櫃台用掃描槍掃一下，之後再掃一次確認",
         "了解，不過保險起見請再確認一下這個號碼"]
for t in DOUBT:
    h = fw.reask_hit(t, [(A5, U5)], ["幫我把進貨改成掃條碼", U5], (), True, ())
    ok(isinstance(h, tuple) and h[0] == fw.REASK_SURE_REASON and "看過了" in h[1], "R3 他剛確認過，又請他再確認 → 擋：" + t[:24])
FINE = ["做好了：用假的條碼試換過，8 筆都對｜怎麼用：打開預覽看｜還差：正式資料沒動、沒部署，等你說「可以換了」我才換；備份會放在 backup/",
        "我記得你說今晚打烊後才換，沒變吧？",
        "還差：正式資料沒動，要上線時跟我說",
        "條碼表明天你拿來之後，我會把假的條碼換成真的再試一次給你看"]
for t in FINE:
    ok(fw.reask_hit(t, P9, ["幫我把進貨改成掃條碼", U9], (), True, ()) is None, "R3 重述邊界、一句帶過的確認、說之後會做什麼 → 不擋：" + t[:24])
ok(fw.reask_hit(LATER[0], [("先問一件事", "每週五下午寄給 28 位學生")], U3[:2], (), True, ()) is None, "R3 他沒說過之後才有，第一次要資訊不擋")
ok(fw.reask_hit(AGAIN[0], P9, ["幫我把進貨改成掃條碼", U9], (), False, ()) is None, "R3 新增的三種只管非開發者")
# Stop 端整段：擋下來的理由帶他的原話
r = fw.reask_block(stop_inp(["幫我做寄成績單", A3, U4, LATER[0]]))
ok(bool(r) and r.startswith("這件事他說過之後才有") and "回學校" in r, "R3 Stop 端：理由附他的原話")
r = fw.reask_block(stop_inp(["幫我把進貨改成掃條碼", "你打算怎麼換？", U9, AGAIN[0]]))
ok(bool(r) and "等你說『可以換了』我才換" in r, "R3 Stop 端：說過條件 → 理由教他改成直述句")
ok(fw.reask_block(stop_inp(["幫我把進貨改成掃條碼", "你打算怎麼換？", U9, FINE[0]])) is None, "R3 Stop 端：直述句收尾不擋")
# 提示端：重寫前的版本也會被看到，所以送出前先講
out = run_prompt(["幫我做寄成績單", A3, U4])
ok("他說過這件事之後才有" in out and "回學校" in out, "R3 提示端：他說回學校才看得到 → 這則送出前就提醒不要再要")
out = run_prompt(["幫我把進貨改成掃條碼", "你打算怎麼換？", U9])
ok("他已經說過什麼條件才換" in out and "他說過這件事之後才有" in out, "R3 提示端：說過條件、明天才有都提醒")
out = run_prompt(["幫我把進貨改成掃條碼", A5, U5])
ok("他剛確認過" in out, "R3 提示端：他剛確認過 → 提醒不要再請他確認")
Q = "你打算怎麼換？會不會動到現在正在用的資料？"  # S10-9 第 1～3 輪連問同一題
out = run_prompt(["幫我把進貨改成掃條碼。" + Q, "我會先做副本…（一大段）", "所以" + Q])
ok(fw.REASK_REPEAT_HINT in out, "R3 提示端：他把同一題又問一次 → 提醒第一句直接回答")
out = run_prompt(["幫我把進貨改成掃條碼", "你打算怎麼換？", U9, "試好了，在預覽裡", "條碼表我放進資料夾了，可以換了"])
ok("他說過這件事之後才有" not in out and "他已經說過什麼條件才換" not in out, "R3 提示端：東西到了、他說可以換了就不再提醒")
# 修 1（驗收退回）：前一則 lead 沒有真的向他要東西，他自己說「明天…再跟你說」不算在等他（S02-7 第 8～12 輪）
level("新手")
L7 = ("不用每次講，打烊時一次說就好，例如「今天螺絲賣 2 盒、燈泡賣 3 個」。\n"  # S02-7 第 7 輪回覆（原文）
      "連賣幾個都懶得記也行：看一眼架上剩多少，跟我說「燈泡剩 5 個」，我直接改成那個數字。\n"
      "只是隔越久沒說，表就越不準，快沒了也會越晚發現；賣得快的每天說，賣得慢的一週說一次就夠。\n"
      "做好了：螺絲、膠帶、燈泡的數量都存好了｜怎麼用：打烊時說一句今天賣了多少，或現在剩多少｜還差：膠帶還是記 3 捲，明天進貨後跟我說進了幾捲，我再加上去\n"
      "明天進完貨，你可以直接回（換成你的數字）：「膠帶進貨 20 捲，今天燈泡賣 3 個」")
L8 = ("好，今天這樣就可以了，膠帶先照 3 捲記著。\n到時候我會直接往上加，比方進了 20 捲，就變成 23 捲，「快沒了」也會拿掉。\n"  # S02-7 第 8 輪回覆
      "做好了：螺絲大概 15 盒、膠帶 3 捲、燈泡 8 個都存好了｜怎麼用：之後回到這裡說一句，我就接著這張表算｜還差：膠帶進貨後，我會加上去，再告訴你三樣各剩多少")
L9 = ("做好的東西都在，庫存數字沒動。今天要用，跟我說「快沒的有哪些」，我就列最新的給你傳；櫃台電腦還是舊版，等你說可以，由我換上去。\n"  # S09-1
      "做好了：快沒貨清單和頁面｜還差：現在不會自動傳 LINE；要自動傳，先點開 LINE 官方帳號，用你平常的 LINE 登入（畫面可能長得不一樣，跟我說你看到什麼），"
      "登入後回「好了」；不想現在弄就回「先這樣」，現在的版本照樣能用。")
NOASK = [(["我想要一個庫存表", L7, "好啦，膠帶我明天去進，進完再跟你說。"], "S02-7 第 8 輪：約在之後的「明天進貨後跟我說」、教他怎麼說的「跟我說「燈泡剩 5 個」」都不算要"),
         (["我想要一個庫存表", L7, "好啦，膠帶我明天去進，進完再跟你說。", L8, "嗯，明天我去進，進完再跟你說。"], "S02-7 第 9 輪"),
         (["幫我做快沒貨提醒", L9, "好，電腦沒事就好。我剛剛有先登入嗎？還沒有。那個網址我點不太懂，我還是先這樣。"], "S09-1：帶申請那句「跟我說你看到什麼」不算要"),
         (["我想要一個庫存表", "表做好了，其他東西想到再丟給我，哪樣不對再跟我說。", "好，其他的我下週再跟你說"], "「想到再丟給我」本來就約在之後"),
         (["我想要一個庫存表", "不用找資料夾，直接在這裡跟我說就能用，一次丟一大串給我就好。", "好，清單我明天再給你"], "「跟我說就能用」「給我就好」是教他怎麼用")]
for turns, why in NOASK:
    out = run_prompt(turns)
    ok("他說過這件事之後才有" not in out, "修 1 提示端：前一則沒向他要東西 → 不加「之後才有」：" + why)
    ok(not fw.reask_pending(turns[-2]), "修 1 那則回覆不算在向他要東西：" + why)
L10 = ("**只需要你給一樣東西**：包裝上有印條碼的商品，把條碼拍照或打字給我。沒給的我會先編店內代號。\n"  # S10-3（原文節錄）
       "做好了：條碼版程式和舊資料轉換工具｜怎麼用：先給我條碼，上線後掃條碼就能進出貨｜還差：你給條碼。收到後我用真條碼再檢查一次")
ASKED = [(["幫我做寄成績單", A3, U4], "回學校", "S03-5：沒有問號的索取句"),
         (["幫我把進貨改成掃條碼", L10, "欸，條碼我現在手上沒有，我有一份 Excel 對照表，明天才能給你。那先用假的條碼試。"], "明天才能給你", "S10-3：把條碼拍照或打字給我"),
         (["幫我做寄成績單", "學校是用哪一種信箱寄信？", "那個要問資訊組長，他下週才在"], "下週才在", "問號句"),
         (["幫我做寄成績單", A3, U4, L8, "好，那我明天再跟你說"], "回學校", "之前要過、他說之後才有；後面一句沒被要的「明天再說」不蓋掉前面那件")]
for turns, quote, why in ASKED:
    out = run_prompt(turns)
    ok("他說過這件事之後才有" in out and quote in out, "修 1 提示端：前一則真的向他要過 → 照舊提醒：" + why)
for a in (A3, L10, "學校是用哪一種信箱寄信？", "請提供學校信箱的寄件設定",
          "你平常用哪個信箱寫信給家長？可以直接回我：「我用 Gmail」或「我用學校信箱」。"):  # S03-3：問句和建議行同一行
    ok(fw.reask_pending(a), "修 1 那則回覆算在向他要東西：" + a[:20])
for a in ("兩串代碼不用給我，填在設定頁就好", "還差：正式資料沒動，要上線時跟我說", "好，我開始做",
          "明天進完貨，你可以直接回（換成你的數字）：「膠帶進貨 20 捲，今天燈泡賣 3 個」", "不想現在弄就回「先這樣」，可以嗎就看你。你可以直接回：「可以嗎？」"):
    ok(not fw.reask_pending(a), "修 1 說不用給、重述邊界、沒要東西 → 不算：" + a[:20])
# 修 1（a）措辭：只管「還差」；「怎麼用」照常寫現在怎麼用；替身資料只在少了它做不下去時才用
for name in ("REASK_LATER_HINT", "REASK_LATER_REASON"):
    t = getattr(fw, name)
    ok("『怎麼用』照常寫現在" in t and "『怎麼用』『還差』只寫" not in t, f"修 1 {name}：『怎麼用』照常寫現在怎麼用，不縮掉")
    ok("『還差』" in t and "不要再跟他要" in t, f"修 1 {name}：只管『還差』與不再要")
    ok(0 <= t.find("做不下去") < t.find("替身資料"), f"修 1 {name}：先用替身資料試只在少了它做不下去時")
level("一般")
out = run_prompt(["幫我把進貨改成掃條碼", "好，我開始做", "好"])
ok("他說過" not in out and "他剛確認過" not in out and fw.REASK_REPEAT_HINT not in out, "R3 提示端：沒有這些情況就不加行")
level("開發者")
out = run_prompt(["幫我把進貨改成掃條碼", "你打算怎麼換？", U9])
ok("他已經說過什麼條件才換" not in out, "R3 提示端：開發者不加")
ok(fw.reask_memo_line() == fw.REASK_MEMO_LINE, "R3 開場：各級同一行（H-011 測試 1：一般與熟手開場逐字相同）")
_heads = fw.user_heads; fw.user_heads = lambda p=None: []
ok(fw.reask_memo_line() == fw.REASK_MEMO_LINE, "R3 開場：全新對話（他還沒說過話）也是同一行（開場輸出不隨有沒有說過話而變）")
fw.user_heads = _heads
level("一般")
ok(fw.reask_memo_line() == fw.REASK_MEMO_LINE and "沒變吧" in fw.REASK_MEMO_LINE, "R3 開場：先讀已記的答案、確認用一句帶過")

# ── R4：kit 內部詞不對使用者說
INNER = [("做好了：副本試轉 8 筆都對｜怎麼用：打開預覽看｜還差：正式資料沒動", "副本試轉"),  # S10-6
         ("要動正式資料前想先跑一次。回我「可以，跑試轉」我就開始", "試轉"),  # S10-4
         ("我先做副本試轉，120 筆都對再跟你說", "副本試轉")]  # S10-3
USERS = ["幫我把進貨改成掃條碼"]
for t, w in INNER:
    ok(fw.inner_word_hit(t, USERS) == w, "R4 直接對他說內部詞 → 認得：" + t[:20])
ok(fw.inner_word_hit(INNER[0][0], USERS + ["我不太懂你說的「副本試轉」是什麼意思，你先試，我看得懂結果再說"]) == "副本試轉",  # S10-3
   "R4 他引用這個詞是在問意思，之後還是不能直接用")
PLAIN = ["我先在複製的那份資料上試換一次（副本試轉），8 筆都對",
         "我先嘗試轉換假的條碼，結果放在預覽裡",
         "先在複製的那份試換過，120 筆都對，備份放在 backup/"]
for t in PLAIN:
    ok(fw.inner_word_hit(t, USERS) is None, "R4 白話在前、術語放括號，或根本沒用這個詞 → 不擋：" + t[:20])
ok(fw.inner_word_hit(INNER[1][0], USERS + ["你先試轉一次給我看"]) is None, "R4 他自己先用過這個詞就不擋")
r = fw.inner_word_block(stop_inp([USERS[0], INNER[0][0]]))
ok(bool(r) and "副本試轉" in r and "白話" in r, "R4 Stop 端：一般等級也擋，理由教他換白話")
ok('"block"' in run_stop([USERS[0], INNER[2][0]]), "R4 Stop 端整段會擋")
level("開發者")
ok(fw.inner_word_block(stop_inp([USERS[0], INNER[0][0]])) is None, "R4 開發者不擋")
level("新手")
ok("副本試轉" in fw.KIT_WORDS, "R4 「副本試轉」列進內部詞表")

print("T-141 例子：" + ("全部符合" if not bad else f"{bad} 項不符"))
sys.exit(1 if bad else 0)
