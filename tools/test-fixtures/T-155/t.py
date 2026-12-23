#!/usr/bin/env python3
"""T-155 例子（R1～R6）：X6 第十六輪的真實字面（S02-1、-3、-4、-7、S03-1、-2、S04-4、-7、-9、S09-8）與第十五輪加跑（S04-6、S09-6）。
骨架照 tools/test-fixtures/T-152/t.py。原文放在 real/（重放時該評估點的最後一則，只讀文字）。
用法：python3 tools/test-fixtures/T-155/t.py <flywheel.py>"""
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
fw.turn_tools = lambda p: []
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
        ok(".env" not in fw.secret_way(nov), f"R5：secret 的帶路句不再叫他建 .env（cloud={cloud}, novice={nov}）")
    ok("設定檔" not in fw.SECRET_BLOCK_WAY[cloud], f"R5：擋下訊息的給法不說「建好設定檔」（cloud={cloud}）")
fw.in_cloud = IN_CLOUD
ok(".env" not in head(fw.SECRET_REASON), "R5：SECRET_REASON 不提 .env")

# R1～R4 的例子接在下面

print("T-155 例子：全部符合" if not bad else f"T-155 例子：{bad} 項不符")
sys.exit(1 if bad else 0)
