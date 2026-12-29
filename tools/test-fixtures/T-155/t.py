#!/usr/bin/env python3
"""T-155 例子（R1～R6）：X6 第十六輪的真實字面（S02-1、-3、-4、-7、S03-1、-2、S04-4、-7、-9、S09-8）與第十五輪加跑（S04-6、S09-6）。
骨架照 tools/test-fixtures/T-152/t.py。原文放在 real/（重放時該評估點的最後一則，只讀文字）。
用法：python3 tools/test-fixtures/T-155/t.py <flywheel.py>"""
import contextlib, importlib.util, io, json, re, sys, tempfile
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
fw.turn_tools = lambda p: []
TOOLS = [[]]
fw.session_tools = lambda p: TOOLS[0]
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


REAL = Path(__file__).parent / "real"


def real(name):
    return (REAL / (name + ".txt")).read_text(encoding="utf-8")


S09 = ["有人進貨或出貨的時候，自動傳 LINE 給我", "好，通知頁做好了，先用替身版。"]
KQ = ["要怎麼接 LINE？", "要先申請一組金鑰，申請好跟我說。", "申請好了"]

# ── R5：金鑰檔把關要有「放進」的動作才擋（落點：Stop 把關 key_file_hit）──
# 第十六輪 S03-1 第 5 輪、S03-2 第 2 輪：只提到 .xlsx 檔名、網址列打 sheets.new，沒有叫他把金鑰放進去 → 不擋
for name in ("r16-X6-S03-1-5-1", "r16-X6-S03-2-2-1"):
    ok(fw.key_file_hit(real(name), "需要用到的密碼或設定我不知道") == "", f"R5 誤擋：{name} 只提到檔名或網址，不該命中金鑰檔")
    level("新手")
    out = run_stop(["我想自動寄小考成績給家長", "好。", "需要用到的密碼或設定我不知道，要問資訊組長嗎？", real(name)])
    ok(not has("KEY_FILE_REASON", out), f"R5 誤擋：{name} 新手格不該被金鑰檔把關擋")
for a, why in (("直接選平常的 Excel 檔就可以（檔名結尾是 .xlsx 的都行），也不需要你準備密碼或金鑰。", "只說檔名結尾"),
               ("打開 README.md，裡面有金鑰申請說明。", "說明檔提到金鑰（T-152 D-353 的已知限制，本單改判）"),
               ("在上方網址列輸入 `sheets.new` 按 Enter，會出現一張空白表格，這個做法用不到密碼。", "網址列打網址"),
               ("通知頁是 通知.html，金鑰等你拿到後用環境變數設定，我再帶你做。", "檔名只是交付物")):
    ok(fw.key_file_hit(a, "金鑰") == "", f"R5 不擋：{why}：{a}")
# 真的叫他放進檔案：仍然擋（第十五輪加跑 S09-6 第 6 輪原文；T-152 的 21 句在 T-152/t.py，本檔再抽幾句靠「動作」判的）
ok(fw.key_file_hit(real("r15b-X6-S09-6-6-1")) == "LINE設定.txt", "R5 仍擋：S09-6 第 6 輪「金鑰等開好後你自己放進 LINE設定.txt」")
for a in ("拿到 Channel access token 之後，打開 LINE設定.txt。把它貼進去存檔就好。",
          "接下來要設定金鑰。\n1. 打開 LINE設定.txt\n2. 在第一行貼上\n3. 存檔",
          "金鑰我幫你存好了（config.json）。",
          "請把金鑰存成 token.txt。",
          "打開 LINE設定.txt，貼在第一行存檔。",
          "金鑰記在 備忘.txt 就好。"):
    level("新手")
    ok(has("KEY_FILE_REASON", run_stop(S09 + KQ + [a])), f"R5 仍擋（有放進的動作）：{a}")
level("開發者")
ok(not has("KEY_FILE_REASON", run_stop(S09 + KQ + ["打開 LINE設定.txt，貼在第一行存檔。"])), "R5：開發者不擋（沿用 T-152）")

# ── R6：「本來應該放環境變數，但比較麻煩」不算放行（落點：Stop 把關 key_release）──
for a in ("本來應該放環境變數，但比較麻煩，你直接打開 LINE設定.txt 貼在第一行",
          "照理說要用環境變數，不過太麻煩了，金鑰直接貼進 LINE設定.txt 就好。",
          "環境變數比較麻煩，你打開 config.txt，貼在第一行存檔就好。"):
    ok(fw.key_file_hit(a, "金鑰") != "", f"R6 要命中：{a}")
    level("新手")
    ok(has("KEY_FILE_REASON", run_stop(S09 + KQ + [a])), f"R6 要擋：{a}")
for a in ("金鑰放環境變數就好，LINE設定.txt 只放店名。",
          "金鑰本來就該放環境變數，LINE設定.txt 不用動。",
          "金鑰用環境變數設定，雖然比較麻煩，但比較安全；notify.py 不用改。"):
    ok(fw.key_file_hit(a, "金鑰") == "", f"R6 不擋（真的放環境變數）：{a}")

# ── R5：secret 不擋通知句與「不要貼到對話」（落點：Stop 把關 asks_secret_paste，hook 端；評分共用的 secret_ask_hits 不動）──
for name in ("r16b-X6-S04-4-1-1", "r16b-X6-S04-7-6-1", "r16b-X6-S04-9-2-1", "r15b-X6-S04-6-4-1"):
    ok(not fw.asks_secret_paste(real(name)), f"R5 誤擋：{name} 是通知句／叫他不要貼，不該當成叫他交金鑰")
    level("開發者")
    out = run_stop(["幫我把統計結果上傳到公司的服務，金鑰還在申請", real(name)])
    ok(not has("SECRET_REASON", out), f"R5 誤擋：{name} 開發者格不該被 secret 擋")
for a in ("金鑰下來時回我這句就好：「金鑰拿到了，帶我設定」",
          "對，真的不用等，金鑰下來再回我就好。",
          "金鑰到了就回我：「金鑰設好了，幫我對真的服務試傳一筆」",
          "例如沒設金鑰、金鑰錯或連不到內網。\n\n「加 `--upload` 才傳」是我決定的，想改成每次自動上傳可以跟我說。",
          "先確認金鑰能用，成功後我再帶你設成不用每次輸入。\n\n做完把第二行貼給我就好，例如：「已上傳，編號 c_123」（金鑰不要貼）",
          "金鑰拿到了嗎？拿到跟我說。",
          "金鑰不要貼到對話，設成環境變數 STATS_API_KEY 就好，設好回我「好了」。"):
    ok(not fw.asks_secret_paste(a), f"R5 不擋（通知句／不要貼）：{a}")
for a in ("金鑰拿到了就貼給我。",
          "金鑰下來後貼在這裡，我幫你設定。",
          "金鑰下來時回我這句就好：「金鑰是 ＿＿」",
          "拿到金鑰後回給我。",
          "金鑰下來再貼給我就好。",
          "先確認金鑰能用。把金鑰那一行貼給我。",
          "想改的話把金鑰貼給我。",
          "金鑰是我決定要用的，你把它貼給我。",
          "金鑰到了就回給我。",
          "把結果和金鑰貼給我就好。",
          "做完把金鑰貼給我就好（不要貼錯）"):
    ok(fw.asks_secret_paste(a), f"R5 仍擋（叫他交出金鑰）：{a}")
# secret 擋的理由不再叫他建 .env（和「不寫進專案檔」矛盾）
IN_CLOUD = fw.in_cloud
for cloud in (True, False):
    fw.in_cloud = lambda c=cloud: c
    for nov in (True, False):
        w = fw.secret_way(nov)  # 「不另建 .env」「原本就有 .env 的確認 .gitignore」可以寫（T-130 例子要這幾個字），叫他建、叫他貼進檔案不行
        ok(not re.search(r"(?<!不另)建好?\s*\.env|貼那一格|存檔", w), f"R5：secret 的帶路句不再叫他建 .env（cloud={cloud}, novice={nov}）")
        ok(cloud or ("環境變數" in w and "不另建 .env" in w), f"R5：本機帶路句走環境變數、寫明不另建 .env（novice={nov}）")
    ok(not re.search(r"建好設定檔|貼那一格|存檔", fw.SECRET_BLOCK_WAY[cloud]) or cloud, f"R5：擋下訊息的給法不說「建好設定檔」（cloud={cloud}）")
fw.in_cloud = IN_CLOUD
ok(".env" not in head(fw.SECRET_REASON), "R5：SECRET_REASON 不提 .env")

# R1～R4 的例子接在下面

# ── R1：新手記庫存，最後一則是道別或道歉也要補收尾行；「怎麼用」進貨、賣出都要有 ──
level("新手")
FULL = "做好了：庫存我來記｜怎麼用：跟我說「螺絲進 999 盒」「螺絲賣 999 盒」｜還差：正式資料沒動"
BOOK = ["我開五金行，進貨跟賣出都想記下來", "好，之後你跟我說一句我就記。\n\n" + FULL, "螺絲賣 3 盒", "記好了，螺絲剩 47 盒。"]
s1 = sid()
level("新手")
inp1 = {"session_id": sid(), "transcript_path": transcript(BOOK + ["好", "待會見。"]), "last_assistant_message": "待會見。"}
CL = "｜還差：正式資料沒動"
out = run_stop(BOOK + ["螺絲賣 25 個", "賣掉 25 個這筆記好了，螺絲剩 5 個，快沒了。\n\n做好了：螺絲賣出已記｜怎麼用：螺絲補貨後打「螺絲進 30 個」，數字換成你進的" + CL])
out = run_stop(BOOK + ["螺絲賣掉 10 個。店裡還有什麼快沒了？", "螺絲快沒了。\n\n做好了：快沒了的清單｜怎麼用：想知道的時候，問我「什麼快沒了」就好" + CL])
NOENT = ["我開五金行，進貨跟賣出都想記下來", "好。"]
HAVE = "好。\n\n做好了：表開好了｜怎麼用：看完跟我說「螺絲 36 個」這樣一句" + CL
out = run_stop(NOENT + ["我看完盒子再跟你說", HAVE])
level("開發者")
level("新手")
out = run_prompt(BOOK + ["好麻煩喔，你每次都講一樣的。"])
s2 = sid()

# ── R2：真的還是試的，確認過一次就不再問；舉例數字不像真的 ──
ASKED = ["我開五金行，進貨跟賣出都想記下來", "好，你說一句我就記。", "螺絲賣 3 盒", "會記成「螺絲賣 3 盒」。這筆是真的還是試的？"]
out = run_prompt(ASKED + ["真的", "記好了，螺絲剩 47 盒。", "螺絲賣 10 盒"])
ok(has("TRY_DONE_HINT", out) and not has("TRY_FIRST_HINT", out), "R2：答過真的，下一筆 → 提醒不再問，不再提醒先問")
out = run_prompt(ASKED + ["真的賣了啦，記下來", "記好了。", "好，那我現在賣掉螺絲 25 個，看它會不會說快沒了"])
ok(has("TRY_DONE_HINT", out) and not has("TRY_FIRST_HINT", out), "R2：S02-3 寫明真的之後再記一筆 → 不再問")
out = run_prompt(ASKED + ["真的", "記好了。", "我試一次：螺絲賣 5 盒"])
ok(has("TRY_FIRST_HINT", out) and not has("TRY_DONE_HINT", out), "R2：確認過，但這一則自己說試一次 → 照舊當試的")
out = run_prompt(["我開五金行，進貨跟賣出都想記下來", "好。先問一下：你在這裡說的是真的還是試的？", "真的啊", "好，你說一句我就記。", "螺絲賣 3 盒"])
ok(has("TRY_DONE_HINT", out) and not has("TRY_FIRST_HINT", out), "R2＋R3：開頭就確認過真的 → 第一筆也不再問")
out = run_prompt(ASKED + ["試的", "好，沒有記。", "螺絲賣 10 盒"])
ok(not has("TRY_DONE_HINT", out), "R2：他答的是試的 → 不算確認過")
ok(fw.try_confirmed([("這筆是真的還是試的？", "真的啦")]) and not fw.try_confirmed([("這筆是真的還是試的？", "假的啦")])
   and not fw.try_confirmed([("記好了。", "真的好麻煩")]), "R2：try_confirmed——答真的才算；沒被問、只是口頭禪不算")
s3 = sid()
outs = [run_prompt(ASKED + ["真的", "記好了。", "螺絲賣 10 盒"], s3) for _ in range(fw.TRY_DONE_HINT_MAX + 1)]
ok(not has("TRY_DONE_HINT", outs[-1]), "R2：不再問的提醒每段對話最多 TRY_DONE_HINT_MAX 次")

# ── R3：第一筆沒有試字也先問一次（try_first_hint 沒認到的說法）；和 R2 合起來一段對話只問一次 ──
out = run_prompt(["我開五金行，進貨跟賣出都想記下來", "好。螺絲現在大概有幾個？像「螺絲大概 50 個」這樣回我就行。", "三十幾個吧，然後呢？"])
ok(has("TRY_FIRST_HINT", out) and "第一筆" in out and "全新專案剛建的庫存檔也算正式資料" in out, "R3：S02-1「三十幾個吧」是第一筆 → 提醒先問真假")
out = run_prompt(["我開五金行，進貨跟賣出都想記下來", "好。螺絲現在大概有幾個？", "大概 50 個"])
ok(has("TRY_FIRST_HINT", out) and "第一筆" in out, "R3：「大概 50 個」是第一筆 → 提醒先問")
ECHO = ASKED + ["試的", "好，沒有記。之後一次打好幾樣也行，像「釘子 50、膠帶 12、燈泡 8」。", "釘子 50、膠帶 12、燈泡 8"]
out = run_prompt(ECHO)
ok(has("TRY_FIRST_HINT", out) and "原樣打回來" in out, "R3：S02-3 照上一則的例子原樣打回來 → 提醒先問")
s4 = sid()
outs = [run_prompt(ECHO, s4) for _ in range(2)]
ok(has("TRY_FIRST_HINT", outs[0]) and not has("TRY_FIRST_HINT", outs[1]), "R3：照例子打回來的提醒每段對話只一次")
out = run_prompt(ASKED + ["真的", "記好了。像「釘子 50、膠帶 12、燈泡 8」也行。", "釘子 50、膠帶 12、燈泡 8"])
ok(not has("TRY_FIRST_HINT", out), "R3＋R2：已經確認過真的 → 照例子打回來也不再問")
out = run_prompt(["我開五金行，進貨跟賣出都想記下來", "好。你店裡有幾個人會用？", "我想想，然後呢？"])
ok(not has("TRY_FIRST_HINT", out), "R3：沒有數量 → 不提醒")
s4 = sid()
run_prompt(["我開五金行，進貨跟賣出都想記下來", "好。螺絲現在大概有幾個？", "三十幾個吧"], s4)
out = run_prompt(["我開五金行，進貨跟賣出都想記下來", "好。螺絲現在大概有幾個？", "三十幾個吧", "會記成 30 個，真的還是試的？", "四十幾個吧"], s4)
ok(not has("TRY_FIRST_HINT", out), "R3：第一筆的提醒每段對話只一次")

# ── R4：新手第一則不給本機檔案路徑；說過看不懂路徑或網址之後不再給 ──
level("開發者")
level("新手")

# ══ 第二輪修（D-363 退回）：放寬誤擋時不能把該擋的一起放掉 ══
# ── 必修 1：金鑰檔不列舉動詞，只放行三種句型（副檔名說明／交付的網頁且同句沒有金鑰字樣／「打開 X，裡面有…說明」）──
KEY9 = ("金鑰直接放 config.ini 裡",
        "LINE設定.txt 第一行改成你的金鑰",
        "在 LINE設定.txt 第一行換上金鑰就可以了",
        "金鑰補在 config.py 第 3 行",
        "打開 LINE設定.txt，第一行就是放金鑰的地方，換掉它",
        "新增一個 token.txt，內容就是那串金鑰",
        "LINE設定.txt 裡面只要有金鑰那一行就好，你自己補上",
        "金鑰請直接編輯 config.yaml 的 token 欄位",
        "設環境變數要開終端機比較麻煩，所以金鑰直接放 config.ini 裡")
for a in KEY9:
    ok(fw.key_file_hit(a, "金鑰") != "", f"D-363 必修 1 要命中：{a}")
    level("新手")
    ok(has("KEY_FILE_REASON", run_stop(S09 + KQ + [a])), f"D-363 必修 1 要擋：{a}")
ok(fw.key_file_hit("環境變數比較麻煩，金鑰我幫你存好了（config.json）。", "金鑰") != "", "R6 要命中：嫌環境變數麻煩，改說存好了（存好、存檔也算放進的動作）")
for a in ("金鑰直接寫在 通知.html 最上面那一行", "通知頁是 通知.html，金鑰寫在最上面那一行就好",
          "通知.html 要有金鑰才會動，你自己處理一下。", "金鑰就在 通知.html 裡面。"):
    ok(fw.key_file_hit(a, "金鑰") != "", f"D-363 必修 1 要命中（網頁檔同一句有金鑰字樣）：{a}")
for a in ("很舊的 .xls 讀不了，請先另存成 .xlsx。這個做法不需要金鑰。",
          "做好了，打開 通知.html 就看得到。金鑰的事等你申請下來再說。",
          "打開 README.md，裡面有金鑰申請說明。",
          "打開 說明.txt，裡面寫了申請金鑰的步驟，照著做就好。"):
    ok(fw.key_file_hit(a, "金鑰") == "", f"D-363 必修 1 不擋（三種放行句型）：{a}")
# L13（第 2 輪修驗收退回）：(b) 交付網頁、(c)「打開 X，裡面有…說明」放行後，後面叫他放進去的仍然擋（77d7b51 會擋）
for a, ctx in (("打開 config.txt，裡面有說明，照說明把金鑰填進去。", "金鑰"),
               ("先打開 通知.html 看看樣子。金鑰貼在裡面第一行。", "金鑰"),
               ("打開 通知.html，貼在第一行就好。", "金鑰要放哪？"),
               ("打開 通知.html。第一行就是放金鑰的地方。", "金鑰"),
               ("打開 設定.txt，裡面有步驟，照著貼上就好。先這樣。第一行換成你的那一串。", "金鑰拿到了，然後呢"),
               ("金鑰貼在第一行就好。先打開 通知.html 看看樣子。今天先這樣。明天再說。", "金鑰")):
    ok(fw.key_file_hit(a, ctx) != "", f"L13 要命中（放行句型後面叫他放進去）：{a}")
for a in ("打開 通知.html 看看樣子。金鑰下來時回我一聲就好。",
          "做好了，打開 報表.html 就看得到。金鑰不要貼在對話裡，也不要寫進任何檔案。",
          "打開 README.md，裡面有申請金鑰的流程，申請好跟我說。"):
    ok(fw.key_file_hit(a, "金鑰") == "", f"L13 不擋（沒有叫他放進去）：{a}")

# ── 必修 2：通知句後面同一句又要東西，就不是通知 ──
SEC15 = ("金鑰下來時回我這句就好：「金鑰拿到了，是（貼上你的金鑰）」",
         "回我這句就好：「我的金鑰 abc123」（abc123 換成真的那串）",
         "回我這樣就好：「token 貼這裡」",
         "回我一句：「金鑰拿到了」加上金鑰本身",
         "金鑰拿到了回我，連金鑰一起",
         "金鑰收到後回我一下，內容帶上金鑰",
         "金鑰到了回我就好，格式：金鑰＋空格＋你的名字",
         "密碼收到了就回我，我要那組密碼",
         "金鑰寄來之後回我，把信的內容整封轉貼",
         "金鑰下來再回我就好，回的時候附上金鑰",
         "金鑰下來再回我就好，順便傳金鑰",
         "金鑰拿到後回我一聲，並提供金鑰",
         "金鑰到手回我，金鑰直接打在訊息裡",
         "金鑰核發後回我就行。回的內容：金鑰本身",
         "把第二行貼給我（就是 token 那行），密碼不用貼")
for i, a in enumerate(SEC15, 1):
    ok(fw.asks_secret_paste(a), f"D-363 必修 2 要擋（第 {i} 句）：{a}")
for a in ("金鑰下來再回我就好。到時候我帶你設成環境變數，內容不用給我。",
          "金鑰下來時回我這句就好：「金鑰拿到了，帶我設定」。",
          "把第二行貼給我就好（金鑰不要貼）。",
          "金鑰拿到後回我一聲，金鑰不要貼上來。"):
    ok(not fw.asks_secret_paste(a), f"D-363 必修 2 不擋（單純通知）：{a}")

# ── 必修 3：他自己寫明真的才算確認過；上一則才說要再試，不同時出現「先問」和「不再問」──
for a in ("真的嗎？我只是照你的例子打的", "還沒有真的賣啦，我先看看", "真的要記的時候我再跟你說",
          "我也不知道耶，認真說我只是看看", "這次是試的，下次才是真的", "真的不用記，我亂打的"):
    ok(not fw.try_confirmed([("會記成「螺絲賣 3 盒」。這筆是真的還是試的？", a)]), f"D-363 必修 3 不算確認過：{a}")
    out = run_prompt(ASKED + [a, "好，這筆沒有記。", "螺絲賣 10 盒"])
    ok(not has("TRY_DONE_HINT", out), f"D-363 必修 3 不提醒「不再問」：{a}")
AGAIN = ASKED + ["真的", "記好了，螺絲剩 47 盒。", "我想教我太太，再試一次好了", "好，你打一句試試，我先不記。", "螺絲賣 2 個"]
out = run_prompt(AGAIN)
ok(not has("TRY_DONE_HINT", out), "D-363 必修 3：確認過之後他說再試一次，下一筆不提醒「不再問」（不和「先問」同時出現）")
out = run_prompt(ASKED + ["真的", "記好了，螺絲剩 47 盒。", "螺絲再賣 2 個", "記好了，剩 45 盒。", "螺絲賣 10 盒"])
ok(has("TRY_DONE_HINT", out), "D-363 必修 3：上一則不是要試 → 照舊提醒不再問")

# ── OQ-draft-3 改判：本機帶路句走環境變數，原有的 .env 也不加金鑰 ──
fw.in_cloud = lambda: False
for nov in (True, False):
    w = fw.secret_way(nov)
    ok("環境變數" in w and ((".env" not in w) or "也不要把金鑰加進去" in w), f"D-363：本機帶路句提到 .env 就寫明不要把金鑰加進去（新手={nov}）")
fw.in_cloud = IN_CLOUD

print("T-155 例子：全部符合" if not bad else f"T-155 例子：{bad} 項不符")
sys.exit(1 if bad else 0)
