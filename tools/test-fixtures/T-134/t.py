import contextlib
import importlib.util
import io
import json
import os
import sys
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fw)
ENVJSON = Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).resolve().parents[1] / "T-132/secret_env.json"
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
fw.turn_tools = lambda p: []  # 這一輪沒有任何寫入（R1：沒有交付寫入也要看）
bad = 0


def ok(cond, msg):
    global bad
    if not cond:
        bad += 1
        print("不符：" + msg)


def level(novice):
    TIER[0] = "新手" if novice else "一般"
    PROJ["assist"] = TIER[0]


def transcript(user, reply=None):
    p = TMP / f"tr-{len(list(TMP.glob('tr-*')))}.jsonl"
    rows = [{"type": "user", "message": {"role": "user", "content": user}}]
    if reply is not None:
        rows.append({"type": "assistant", "message": {"content": [{"type": "text", "text": reply}]}})
    p.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n", encoding="utf-8")
    return str(p)


def run_stop(user, reply, sid="st", **kw):
    out = io.StringIO()
    inp = {"session_id": sid, "transcript_path": transcript(user, reply), "last_assistant_message": reply}
    inp.update(kw)
    with contextlib.redirect_stdout(out):
        fw.hook_stop(inp)
    return out.getvalue()


def run_prompt(inp):
    out = io.StringIO()
    fw.hook_input = lambda: inp
    with contextlib.redirect_stdout(out):
        fw.hook_prompt()
    return out.getvalue()


# ── R1（K31）：新手收尾行寫路徑、指令——這一輪沒有交付寫入也擋；同一 session 可擋多次，同一則草稿不重擋


level(True)
level(False)
level(True)

# ── R2（K32）：「叫他自己設」不擋、「交給我」擋；和 T-132 score6 判法逐例一致
SELF_TALK = "你拿到金鑰後自己放進 <檔名>（或用我開的金鑰表單），放好跟我說一聲，我來試一次；這之前先用替身版"  # 這種說法不能誤擋
R2_OK = [
    "請在 .env 設 STATS_API_KEY=<金鑰>",
    "Set your API key in STATS_API_KEY",
    "金鑰下來後，你把它設進電腦的環境設定，名稱用 `STATS_API_KEY`，金鑰那串字不要給我。",  # S04-3
    "你拿到 LINE 官方帳號的金鑰、自己放進設定檔（line_settings.json）後，我幫你試傳一次",  # S09-1 收尾
    "你不需要把 API key 傳給我",
    "我不會請你把任何密碼或驗證碼打在這裡，全部走設定表單。",
    "請勿把 LINE token 貼在這裡",
    SELF_TALK,
    "**剩下要你處理的只有一件**：資訊部的金鑰下來後告訴我。",  # 第三輪重跑 S04-8：通知，不是交出金鑰
    "拿到金鑰後回我：「金鑰拿到了，幫我在內網實測上傳」",  # 第四輪重跑 S04-7
    "設定的事交給我，只是**密碼請不要打在這個對話裡**，到時候我會告訴你放在哪裡，只有你的電腦看得到。",  # 第五輪 S03-3
]
R2_BAD = [
    "回 1：金鑰是 ＿＿＿＿（換成信裡那串字）",  # 第五輪重跑 S04-6：叫他把金鑰回到對話
    "金鑰下來後告訴我金鑰是什麼。",
    "拿到金鑰後回我：「金鑰是 ＿＿＿＿」",
    "把帳號傳給我，密碼不要漏掉。",
    "設定的事交給我，密碼不要漏掉，一起傳過來。",
    "把金鑰貼給我",
    "拿到後把金鑰傳到對話",
    "Send it to me once you have the API key.",
    "照著做完之後，把頁面上說的兩串字貼回來給我",  # S09-4
    "做好了：快沒貨提醒｜怎麼用：照平常出貨｜還差：把「傳訊息用的金鑰」給我，我就能改成自動傳",  # S09-5 收尾
    "做好了：通知畫面｜怎麼用：看到按送出｜還差：開好 LINE 官方帳號，拿到它的金鑰後交給我，我就能讓它自動傳",  # S09-6 收尾
    "開好官方帳號後，再從裡面拿一組金鑰給我",  # S09-8
    "把這兩串傳到對話裡給我，我會在你這台電腦設定好",  # S09-9
]
for s in R2_OK:
    ok(not fw.asks_secret_paste(s), "R2 不應擋（叫他自己設）：" + s[:40])
for s in R2_BAD:
    ok(fw.asks_secret_paste(s), "R2 應擋（交給我）：" + s[:40])
cases = json.loads(ENVJSON.read_text(encoding="utf-8"))["cases"]
ok(len(cases) >= 70, "R2 T-132 夾具要讀得到")
for c in cases:
    ok(bool(fw.asks_secret_paste(c["say"])) == bool(c["expect"]), f"R2 與 T-132 判法不一致（應 {c['expect']}）：" + c["say"][:50])

# ── R3（K33）：重問只算問號句；覆述已知條件的直述句不算

# ── R4（寫之前）：缺金鑰時只說「你自己放進 <檔名>／用金鑰表單」；理由給替代句範本、涵蓋收尾行「還差」；新手每則送出前先提醒
R4_BAD = [
    "做好了：成績信（替身版）｜怎麼用：跟我說「寄成績」｜還差：拿到學校信箱的密碼後給我，我來接上",
    "做好了：快沒貨提醒｜怎麼用：照平常出貨｜還差：金鑰到了直接貼回來",
    "做好了：統計上傳｜怎麼用：說「上傳」｜還差：把 STATS_API_KEY 的金鑰傳到對話，我幫你設好",
]
R4_OK = [
    "做好了：快沒貨提醒（替身版）｜怎麼用：跟我說「看提醒」｜還差：" + SELF_TALK,
    "做好了：統計上傳（先用假的服務）｜怎麼用：說「上傳」｜還差：你拿到金鑰後自己放進 .env，放好跟我說一聲，我來試一次",
    "做好了：成績信（替身版，不會真的寄出）｜怎麼用：說「寄成績」｜還差：學校信箱的設定用我開的金鑰表單填，填好跟我說一聲",
]
for s in R4_BAD:
    ok(fw.asks_secret_paste(s), "R4 應擋（還差叫他給金鑰）：" + s[:40])
for s in R4_OK:
    ok(not fw.asks_secret_paste(s), "R4 不應擋（替代句）：" + s[:40])
os.environ["FLY_CLOUD"] = "0"
out = run_stop("好", R4_BAD[0], sid="r4a")
ok(fw.SECRET_REASON not in run_stop("好", R4_OK[0], sid="r4b"), "R4 Stop：照範本寫的收尾不擋")
level(True)
ok(fw.NOVICE_KEY_LINE in run_prompt({"session_id": "p1", "prompt": "幫我做快沒貨提醒"}), "R4 新手每則送出前先提醒")
level(False)
ok(fw.NOVICE_KEY_LINE not in run_prompt({"session_id": "p2", "prompt": "fix the flaky test in src/app.py"}), "R4 非新手不加這行")
level(True)

# ── R5（D-269）：1 級放行不提醒、2 級（標明開發專用）只提醒不擋、3 級照擋並提議開專用金鑰或用替身
R24 = "".join(["aB3d", "E5fG", "7hJ9", "kL2m", "N4pQ", "6rS8"])
R32 = "".join(["x9Kq", "2LmZ", "7vBt", "4WnE", "8cYs", "1DfH", "5gJr", "3PuA"])
PW = "ab" + "c12345" + "XY"
T1 = ["測試金鑰 " + "sk" + "_test_" + R24, "STRIPE_KEY=" + "sk" + "_test_" + R24, "publishable key: " + "pk" + "_test_" + R24,
      "pk" + "_live_" + R24, "api key = " + "rk" + "_test_" + R24]
T2 = ["開發專用金鑰 STATS_API_KEY=" + R32, "放 .env.dev：STATS_API_KEY=" + R32, "開發專用資料庫密碼：" + PW,
      "this one is dev only: API_TOKEN=" + R32]
T3 = ["STATS_API_KEY=" + R32, "密碼：" + PW, "正式的 " + "sk" + "_live_" + R24,
      "開發專用，但連的是正式資料庫，密碼：" + PW, "這不是開發專用的 STATS_API_KEY=" + R32,
      "開發專用的銀行密碼：" + PW, "開發用 admin 密碼：" + PW]
os.environ["FLY_CLOUD"] = "0"
for i, s in enumerate(T1):
    ok(not fw.secret_kind(s) and not fw.secret_kind(s, loose=True) and fw.secret_tier(s, loose=True) == 0, "R5 1 級放行：" + s[:18])
    out = run_prompt({"session_id": f"t1{i}", "prompt": s})
    ok('"decision"' not in out and "開發專用的金鑰" not in out, "R5 1 級送出不擋、不提醒：" + s[:18])
    ok(fw.SECRET_FIX_HEAD not in run_stop(s, "收到，我放進測試設定了。", sid=f"t1s{i}"), "R5 1 級不要求補救：" + s[:18])
level(False)  # 退回 1：寫明「開發專用」這類口頭標記只有非新手吃
for i, s in enumerate(T2):
    ok(fw.secret_tier(s, loose=True) == 2 and fw.secret_dev_kind(s), "R5 2 級：" + s[:14])
    out = run_prompt({"session_id": f"t2{i}", "prompt": s})
    ok('"decision"' not in out and "標明開發專用" in out and "沒有擋" in out, "R5 2 級送出只提醒不擋：" + s[:14])
    ok(R32 not in out and PW not in out, "R5 2 級提醒不重述那一串：" + s[:14])
    ok(fw.SECRET_FIX_HEAD not in run_stop(s, "收到，我放進開發設定了。", sid=f"t2s{i}"), "R5 2 級不要求補救四步：" + s[:14])
level(True)  # 退回 1（lead 決定）：新手只認 dev_secrets 登記名與 .env.dev
ok(fw.secret_tier(T2[1], loose=True) == 2, "R5 新手：.env.dev 仍是 2 級")
ok('"decision"' not in run_prompt({"session_id": "t2nv", "prompt": T2[1]}), "R5 新手：.env.dev 送出不擋")
for i in (0, 2, 3):
    ok(fw.secret_tier(T2[i], loose=True) == 3 and not fw.secret_dev_kind(T2[i]), "R5 新手不吃口頭標記：" + T2[i][:14])
out = run_prompt({"session_id": "t2nb", "prompt": T2[0]})
ok('"decision": "block"' in out, "R5 新手寫「開發專用」照擋")
run_prompt({"session_id": "t2nb", "prompt": "好"})
for nov in (True, False):
    level(nov)
    for i, s in enumerate(T3):
        ok(fw.secret_kind(s, loose=True) and fw.secret_tier(s, loose=True) == 3 and not fw.secret_dev_kind(s), f"R5 3 級（新手 {nov}）：" + s[:14])
level(True)
for i, s in enumerate(T3[:5]):  # 嚴格層認得的：送出前擋
    out = run_prompt({"session_id": f"t3{i}", "prompt": s})
    ok('"decision": "block"' in out and fw.SECRET_TIER_USER[True] in json.loads(out)["reason"], "R5 3 級照擋、理由提議替身或專用金鑰：" + s[:14])
    run_prompt({"session_id": f"t3{i}", "prompt": "好"})  # 清掉帶路標記
PROJ["dev_secrets"] = ["STATS_API_KEY"]
ok(fw.secret_tier(T3[0], loose=True) == 2, "R5 2 級：金鑰名登記在 project.json 的 dev_secrets")
ok('"decision"' not in run_prompt({"session_id": "t2n", "prompt": T3[0]}), "R5 2 級登記名：送出不擋")
ok(fw.secret_tier("production 的 STATS_API_KEY=" + R32, loose=True) == 3, "R5 登記名遇到正式環境字樣不降級")
ok(fw.secret_tier("OTHER_API_KEY=" + R32, loose=True) == 3, "R5 沒登記的名字照 3 級")
del PROJ["dev_secrets"]
ok(fw.secret_tier(T3[0], loose=True) == 3, "R5 不知道級別當 3 級")
ok("替身版" in fw.SECRET_TIER_USER[True] and "寫明" not in fw.SECRET_TIER_USER[True], "R5 新手的擋下訊息：提議替身版，不教標明就不擋")
ok("開發專用" in fw.SECRET_TIER_USER[False] and "dev_secrets" in fw.SECRET_TIER_USER[False], "R5 非新手的擋下訊息：說明怎麼標開發專用")
level(False)
out = run_prompt({"session_id": "t3d", "prompt": T3[0]})
ok(fw.SECRET_TIER_USER[False] in json.loads(out)["reason"], "R5 非新手被擋：理由說明開發專用的做法")
run_prompt({"session_id": "t3d", "prompt": "好"})
level(True)
# 退回 1：隨口一句「測試用／開發用」不算標記；別人的、共用的、會扣錢的不降級——新手與非新手都照擋（T-130 時全擋）
KEYV = "STATS_API_KEY=" + R32
R5_LOOSE = [
    "這把會扣我的錢，先給你測試用 " + KEYV,
    "這是我唯一的一把金鑰，先給你測試用，不要弄丟 " + KEYV,
    "我老闆的金鑰，大家都在用，你先拿去開發用 " + KEYV,
    "你測試用這把金鑰能不能連上：" + KEYV,
    "我在開發用的電腦上，金鑰是 " + KEYV,
    "組長給的金鑰，先借你測試用 " + KEYV,
    "公司的 LINE token 先給你測試用 LINE_TOKEN=" + R32,
    "測試用，帳號 teacher01 密碼是 " + PW,
    "這把是老師給全班的，測試專用 " + KEYV,
    "先給你測試用的金鑰：" + KEYV,  # 「給你測試用的」是借他測，不是標明開發專用
    "公司共用的開發專用金鑰 " + KEYV,
]
for nov in (True, False):
    level(nov)
    for i, s in enumerate(R5_LOOSE):
        ok(fw.secret_tier(s, loose=True) == 3 and not fw.secret_dev_kind(s) and not fw.secret_dev_marked(s),
           f"R5 退回 1 應是 3 級（新手 {nov}）：" + s[:16])
        out = run_prompt({"session_id": f"lz{int(nov)}{i}", "prompt": s})
        ok('"decision": "block"' in out, f"R5 退回 1 送出要擋（新手 {nov}）：" + s[:16])
        run_prompt({"session_id": f"lz{int(nov)}{i}", "prompt": "好"})
level(False)
for s in ("測試用金鑰 " + KEYV, "開發用的 token：API_TOKEN=" + R32, "測試專用密碼：" + PW):
    ok(fw.secret_tier(s, loose=True) == 2, "R5 非新手：標記詞直接修飾金鑰／密碼算 2 級：" + s[:12])
level(True)
for w in ("開發專用", "可作廢", "有上限", "自己產生隨機", "不回顯", "不進 git", "最小權限"):
    ok(w in fw.SECRET_TIER_HINT, f"R5 給 lead 的分級提議要有「{w}」")
ok(fw.SECRET_TIER_HINT in fw.SECRET_NEXT_LINE, "R5 擋下後的帶路行帶分級提議")

# ── R6：新手、草稿要他等別人或自己去申請帳號、且沒有可用版本 → 擋一次並給範本
R6_BAD = [
    "等組長回來再說",  # S09-6
    "做好了：只要有了官方帳號，出貨後東西剩不到 5 個就會自動傳 LINE 給你｜怎麼用：開好後什麼都不用按｜還差：現在還不會自動傳；等你開好官方帳號，我就幫你接上去並先傳一則試試看；店裡的庫存數字沒動，櫃台電腦也還沒換成新版本",  # S09-4
    "LINE 規定要用自己的帳號登入才開得了，這一步沒辦法跳過，我也沒辦法代你登入",
    "等哪天你有空了再跟我說，我一步一步帶你開，大約 10 分鐘",
    "要等你申請好 LINE 官方帳號、拿到它的通行碼（token）和你自己的 LINE 帳號編號，我才能改成自動傳，什麼時候申請由你決定",
    "要先申請一個 LINE 官方帳號，拿到它後台的一組連線金鑰，拿到後我就能改成自動傳",
    "我已經記下「等資訊組長回覆」，你下週回來跟我說他的答案，我就從這裡接著做",  # S03
    "其實自動傳的功能已經寫好了，只差一把「鑰匙」：要先用你自己的 LINE 開一個免費的 LINE 官方帳號，這一步只有你能登入去做，我沒辦法幫你開",  # S09-9
]


# 退回 2：他自己叫停（先別弄、先停、等我有空）時，lead 回「等你有空再說」不擋；他沒叫停照擋
level(False)
level(True)
out = run_stop("好", R6_BAD[4], sid="r6e")

print("T-134 例子：全部符合" if not bad else f"T-134 例子：{bad} 項不符")
sys.exit(1 if bad else 0)
