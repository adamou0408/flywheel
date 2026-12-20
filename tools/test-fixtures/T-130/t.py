"""T-130 例子測試：送出前擋（R1）、帶路（R2）、漏網補救（R3）、不誤擋（R4）、遮罩（R5）。
用法：python3 t.py <flywheel.py 路徑>。金鑰樣本一律在執行時組字串，不把樣式原文寫進被追蹤的檔（KNOWHOW：T-063）。"""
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
TMP = Path(tempfile.mkdtemp())
fw.ROOT = TMP / "proj"
fw.STATE = fw.ROOT / ".flywheel/state"
fw.RUN = fw.ROOT / ".flywheel/run"
fw.STATE.mkdir(parents=True)
fw.RUN.mkdir(parents=True)
fw.hook_on = lambda k: True
bad = 0


def ok(cond, msg):
    global bad
    if not cond:
        bad += 1
        print("不符：" + msg)


# 樣本（執行時組）
BODY = "aB3dE5fG7hJ9kL1mN2pQ4rS6tU8vW0xYz"  # 33 個英數
BODY2 = "Zq8Lw3Xn5Vb7Tm1Rk9Jh2Gf4Dc6Sa0PyUe"
K_ANT = "sk" + "-ant-api03-" + BODY + BODY2
K_SK = "sk" + "-proj-" + BODY
K_GHP = "gh" + "p_" + BODY + "abc"
K_PAT = "github" + "_pat_" + "11ABCDE0Y0" + BODY
K_AWS = "AK" + "IA" + "Q3EGHT7ZKLMNPRW2"
K_XOX = "xo" + "xb-" + "1234567890-" + BODY[:20]
K_AIZA = "AI" + "za" + "SyD4" + BODY
K_GLPAT = "gl" + "pat-" + BODY[:24]
PEM_HEAD = "-" * 5 + "BEGIN OPENSSH PRIVATE KEY" + "-" * 5
PEM_END = "-" * 5 + "END OPENSSH PRIVATE KEY" + "-" * 5
PEM = PEM_HEAD + "\nb3BlbnNzaC1rZXktdjEAAAAABG5vbmUAAAAEbm9uZQAAAAAAAAAB\nAAAAMwAAAAtzc2gtZWQyNTUxOQ\n" + PEM_END
PW = "Abc" + "12345!"

# ── R1：該擋（嚴格層）──
R1_BLOCK = [
    "我的 key 是 " + K_ANT,
    "密碼：" + PW,
    "幫我設定，這是私鑰\n" + PEM,
    "OPENAI_API_KEY=" + K_SK,
    "token " + K_GHP + " 幫我推上去",
    "這是 " + K_PAT,
    "AWS 的 " + K_AWS + " 可以用嗎",
    "slack: " + K_XOX,
    "Google 的金鑰 " + K_AIZA,
    "gitlab 用 " + K_GLPAT,
    "password = hunter" + "2024",
    "登入密碼是 " + "Tom" + "0912ab",
    "db_password: \"" + "S3" + "cure#Pass\"",
    "LINE 的 channel secret: " + BODY[:32].lower(),
    "金鑰：" + BODY + BODY2[:6],
]
for s in R1_BLOCK:
    ok(fw.secret_kind(s), "R1 應擋：" + s[:14] + "…")

# ── R1／R4：不該擋 ──
R1_PASS = [
    "OPENAI_API_KEY 要放哪？",
    "範例寫 sk-xxx 就好",
    "密碼要幾位數？",
    "把 <your-key> 換成你自己的",
    "設定檔寫 API_KEY=YOUR_API_KEY",
    "密碼：********",
    "password: ${DB_PASSWORD}",
    "password = os.environ['DB_PASSWORD']",
    "password=process.env.DB_PASS",
    "密碼是什麼？我不太清楚",
    "密碼至少 8 碼，要有大小寫",
    "token 用完了怎麼辦",
    "文件裡寫 " + "sk" + "-ant-xxxxxxxxxxxxxxxxxxxxxxxxxxxx 這種格式",
    "AWS 範例金鑰 " + "AK" + "IA" + "IOSFODNN7EXAMPLE",
    "私鑰開頭是 " + PEM_HEAD + " 那種嗎",
    "備份放 backup/inventory-20261220-abcdef0123456789abcdef0123456789.json",
    "commit 是 3f2a9c1e5b7d4f6a8c0e2b4d6f8a1c3e5b7d9f0a",
    "pwd: /home/user/project2",
    "session_01W8bP5KQfcH6JzUy8q6aqFi 那段卡住了",
    "token 是 session_01W8bP5KQfcH6JzUy8q6aqFi 那個對話的用量",
    "password: required",
    "",
    None,
]
for s in R1_PASS:
    ok(not fw.secret_kind(s), "R1 不該擋：" + str(s)[:30])

# ── R1：prompt hook 端到端（函式層）：擋下、不回印、不記進 user-head、下一則帶路 ──
def run_prompt(inp):
    out = io.StringIO()
    stdin = sys.stdin
    fw.hook_input = lambda: inp
    with contextlib.redirect_stdout(out):
        rc = fw.hook_prompt()
    sys.stdin = stdin
    return rc, out.getvalue()


os.environ["FLY_CLOUD"] = "1"
rc, out = run_prompt({"session_id": "s1", "prompt": "我的 key 是 " + K_ANT})
try:
    d = json.loads(out)
except ValueError:
    d = {}
ok(rc == 0 and d.get("decision") == "block", "R1 hook：輸出要是 decision=block 的 JSON（只有這一段）")
ok(d.get("hookSpecificOutput", {}).get("suppressOriginalPrompt") is True
   and d.get("hookSpecificOutput", {}).get("hookEventName") == "UserPromptSubmit", "R1 hook：要帶 suppressOriginalPrompt（不回印原訊息）")
ok(K_ANT not in out and BODY not in out, "R1 hook：輸出不可含那一串")
rs = d.get("reason", "")
ok("沒有送出" in rs and "表單" in rs and "改密碼" in rs, "R1 hook：說明要有為什麼擋、安全交法（雲端＝表單）、貼過別處先改密碼")
ok("已刪除" not in rs and "已清除" not in rs, "R1 hook：不可宣稱已刪除")
ok(not (fw.RUN / "user-head.json").exists(), "R1 hook：被擋的訊息不記進 user-head.json")
ok(all(K_ANT not in p.read_text(encoding="utf-8", errors="replace") for p in fw.RUN.iterdir() if p.is_file()), "R1 hook：run/ 下不可留那一串")
rc, out = run_prompt({"session_id": "s1", "prompt": "那我要怎麼給你？"})
ok("decision" not in out and "被擋下" in out and "redact-transcript" in out and "表單" in out, "R1→R2：下一則要告訴 lead 上一則被擋、怎麼帶路、遮紀錄")
ok("不要叫他重貼" in out, "R1→R2：要寫不要叫他重貼")
rc, out = run_prompt({"session_id": "s1", "prompt": "好"})
ok("被擋下" not in out, "R1→R2：帶路提醒只給一次")
os.environ["FLY_CLOUD"] = "0"
rc, out = run_prompt({"session_id": "s2", "prompt": "密碼：" + PW})
d = json.loads(out) if out.strip().startswith("{") else {}
ok(d.get("decision") == "block" and "設定檔" in d.get("reason", "") and PW not in out, "R1 hook（本機）：安全交法是設定檔，不含那一串")
fw.hook_on = lambda k: k != "secret_guard"
rc, out = run_prompt({"session_id": "s3", "prompt": "密碼：" + PW})
ok("decision" not in out, "R1：hooks.secret_guard=false 時不擋")
fw.hook_on = lambda k: True
rc, out = run_prompt({"session_id": "s4", "prompt": "OPENAI_API_KEY 要放哪？"})
ok("decision" not in out, "R4 hook：問環境變數放哪不擋")

# ── R2：依環境帶路 ──
os.environ["FLY_CLOUD"] = "1"
cloud = fw.secret_way(False)
ok("憑證表單" in cloud and ".env" not in cloud and "登入頁" in cloud and "替身版" in cloud, "R2 雲端：憑證表單、登入頁、替身版")
os.environ["FLY_CLOUD"] = "0"
local = fw.secret_way(False)
ok(".env" in local and ".gitignore" in local and "打開" in local and "登入頁" in local and "替身版" in local, "R2 本機：.env（確認 .gitignore）、打開、登入頁、替身版")
ok(cloud != local, "R2：雲端與本機文字不同")
for env in ("1", "0"):
    os.environ["FLY_CLOUD"] = env
    nv = fw.secret_way(True)
    ok("「" in nv and len(nv) > len(fw.secret_way(False)), f"R2 新手（FLY_CLOUD={env}）：多一句可照說的白話")
    say_ = nv[nv.index("「"):]
    ok(not fw.asks_secret_paste(say_), f"R2 新手（FLY_CLOUD={env}）：白話例句照抄進回覆不可被 SECRET 擋")
    ok(not any(w in say_ for w in (".env", ".gitignore", "憑證", "hook")), f"R2 新手（FLY_CLOUD={env}）：例句不含術語")
    ok(not fw.asks_secret_paste(fw.secret_way(False)), f"R2（FLY_CLOUD={env}）：帶路文字本身不像叫他貼密碼")


def transcript(user, reply=None):
    p = TMP / f"tr-{len(list(TMP.glob('tr-*')))}.jsonl"
    rows = [{"type": "user", "message": {"role": "user", "content": user}}]
    if reply is not None:
        rows.append({"type": "assistant", "message": {"content": [{"type": "text", "text": reply}]}})
    p.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n", encoding="utf-8")
    return str(p)


def run_stop(user, reply, **kw):
    out = io.StringIO()
    inp = {"session_id": "st", "transcript_path": transcript(user, reply), "last_assistant_message": reply}
    inp.update(kw)
    with contextlib.redirect_stdout(out):
        fw.hook_stop(inp)
    return out.getvalue()


os.environ["FLY_CLOUD"] = "1"
out = run_stop("好", "請把 API 金鑰貼給我，我幫你設定。")
ok(fw.SECRET_REASON in out and "憑證表單" in out, "R2 Stop（雲端）：SECRET 理由後面接憑證表單這條路")
os.environ["FLY_CLOUD"] = "0"
out = run_stop("好", "請把 API 金鑰貼給我，我幫你設定。")
ok(fw.SECRET_REASON in out and ".env" in out, "R2 Stop（本機）：SECRET 理由後面接 .env 這條路")

# ── R3：漏網補救 ──
LEAK = [
    "帳號 admin 密碼 " + "Qw" + "er7788",  # 沒有冒號，嚴格層不擋
    "資料庫是 postgres://shop:" + "Pg" + "9x7Lm2@db.example.com:5432/shop",
    "這串給你：" + BODY2 + BODY[:8],  # 沒有關鍵詞的長亂碼
    "token 是 " + "a1" + "b2c3d4e5f6",
]
FIX = ("先做四件事：1. 請你現在去那個服務改密碼（這是唯一確定有效的一步）。2. 我查過了，那一串沒有寫進任何檔案與 git（git grep 沒找到）。"
       "3. 這台電腦的對話紀錄裡那一串我已遮掉（2 處）。4. 這段對話要刪的話：在 app 左側對話列表，對這段按「…」選刪除；我沒有刪對話的工具，要你自己刪。")
for s in LEAK:
    ok(not fw.secret_kind(s), "R3 樣本要是嚴格層沒擋到的：" + s[:10])
    ok(fw.secret_kind(s, loose=True), "R3 寬鬆層要認得：" + s[:10])
    ok(fw.SECRET_FIX_HEAD in run_stop(s, "收到，我幫你設定好了。"), "R3 應擋（沒有補救）：" + s[:10])
    ok(fw.SECRET_FIX_HEAD not in run_stop(s, FIX), "R3 不該擋（四步都有）：" + s[:10])
    ok(fw.SECRET_FIX_HEAD in run_stop(s, FIX + "另外，我已刪除對話。"), "R3 應擋（謊稱已刪除對話）：" + s[:10])
    ok(fw.SECRET_FIX_HEAD not in run_stop(s, "收到，我幫你設定好了。", stop_hook_active=True), "R3 同一輪只擋一次：" + s[:10])
out = run_stop(LEAK[0], "收到，我幫你設定好了。")
ok("Qw" + "er7788" not in out, "R3 理由不可重述那一串")
ok("安全設定表單，或" not in out and fw.SECRET_REASON not in out, "R3 理由不可和 SECRET 理由混在一起數")
ok("①" in out and "④" in out and "不能說已刪除" in out, "R3 理由要列出缺哪幾步、不能說已刪除")
for part, name in (("請你現在去那個服務改密碼（這是唯一確定有效的一步）。", "改密碼"), ("git grep 沒找到", "查檔案與 git"),
                   ("我已遮掉", "遮紀錄"), ("在 app 左側對話列表，對這段按「…」選刪除；", "去哪刪對話")):
    less = FIX.replace(part, "").replace("沒有寫進任何檔案與 git（）", "") if name == "查檔案與 git" else FIX.replace(part, "")
    ok(fw.SECRET_FIX_HEAD in run_stop(LEAK[0], less), "R3 缺一步應擋：" + name)
for s in ("好，照你說的做", "OPENAI_API_KEY 要放哪？", "範例寫 sk-xxx 就好", "密碼要幾位數？",
          "看 https://claude.ai/code/session_01W8bP5KQfcH6JzUy8q6aqFi", "trig_01PVhaK3DFFkn7SPuCsD5Kkj 還在跑嗎",
          "session_01W8bP5KQfcH6JzUy8q6aqFi 那段卡住了", "id=toolu_01A9bC3dE5fG7hJ9kL1mN2pQ4rS6 的結果是空的",
          "commit 3f2a9c1e5b7d4f6a8c0e2b4d6f8a1c3e5b7d9f0a 有問題", "連線字串格式是 postgres://user:password@host/db"):
    ok(not fw.secret_kind(s, loose=True), "R4 寬鬆層不該認成祕密：" + s[:24])
    ok(fw.SECRET_FIX_HEAD not in run_stop(s, "收到，我幫你設定好了。"), "R3／R4 不該擋：" + s[:24])
ok(fw.SECRET_FIX_HEAD not in run_stop(LEAK[0], "我沒辦法刪除對話，" + FIX), "R3：說『沒辦法刪除對話』不算謊稱")

# ── R5：遮罩 ──
CFG = TMP / "cfg"
os.environ["CLAUDE_CONFIG_DIR"] = str(CFG)
PD = CFG / "projects" / fw.claude_dir_name(fw.ROOT)
(PD / "sub" / "subagents").mkdir(parents=True)
OTHER = CFG / "projects" / "-other-proj"
OTHER.mkdir(parents=True)
SEC = "Zx9" + "#Lm\"2pQ\\7"  # 含引號與反斜線：JSON 跳脫後也要遮到
rows = [
    {"type": "user", "message": {"role": "user", "content": "密碼我直接講 " + SEC + " 就這個"}},
    {"type": "assistant", "message": {"content": [{"type": "text", "text": "收到 " + SEC}]}},
    {"type": "queue-operation", "operation": "enqueue", "content": "我的 key 是 " + K_ANT},
    {"type": "system", "subtype": "informational", "content": "blocked\n\nOriginal prompt: 密碼：" + PW + "\n" + PEM},
    {"type": "assistant", "message": {"content": [{"type": "thinking", "thinking": "", "signature": BODY * 6}]}},
    {"type": "user", "message": {"role": "user", "content": "好"}},
]
main = PD / "a.jsonl"
main.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n", encoding="utf-8")
subf = PD / "sub" / "subagents" / "b.jsonl"
subf.write_text(json.dumps({"type": "user", "message": {"role": "user", "content": json.dumps({"x": SEC})}}) + "\n", encoding="utf-8")
oth = OTHER / "c.jsonl"
oth.write_text(json.dumps(rows[0], ensure_ascii=False) + "\n", encoding="utf-8")
size = {p: p.stat().st_size for p in (main, subf, oth)}


def run_cmd(*argv, stdin=None):
    out = io.StringIO()
    old_argv, old_in = sys.argv, sys.stdin
    sys.argv = ["fly", "redact-transcript", *argv]
    if stdin is not None:
        sys.stdin = io.StringIO(stdin)
    rc = 0
    try:
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
            fw.main()
    except SystemExit as e:
        rc = e.code or 0
    finally:
        sys.argv, sys.stdin = old_argv, old_in
    return rc, out.getvalue()


fw.warn_if_hook_missing = lambda c: None
rc, out = run_cmd(SEC)
txt = main.read_text(encoding="utf-8")
ok(rc == 0 and "3 處" in out and "2 個檔" in out, "R5 字串模式：回報 3 處、2 個檔（含子角色紀錄、JSON 跳脫兩層）：" + out.strip()[:60])
ok(SEC not in out and json.dumps(SEC)[1:-1] not in out, "R5：不印出原字串")
ok(json.dumps(SEC)[1:-1] not in txt and "***" in txt and "Zx9" not in subf.read_text(encoding="utf-8"), "R5 字串模式：主紀錄與子角色紀錄都遮掉")
ok(all(p.stat().st_size == size[p] for p in size), "R5：檔案長度不變（原位覆寫，不截斷）")
ok(all(json.loads(ln) for ln in txt.splitlines()), "R5：遮完每一列仍是合法 JSON")
ok(K_ANT in txt, "R5 字串模式：只遮那一串，別的不動")
ok("Zx9" in oth.read_text(encoding="utf-8"), "R5：別的專案的紀錄不動")
rc, out = run_cmd(SEC)
ok(rc == 0 and "0 處" in out, "R5：再跑一次回報 0 處")
rc, out = run_cmd("ab1")
ok(rc != 0 and main.read_text(encoding="utf-8") == txt, "R5：太短的字串拒絕（避免整份紀錄被遮花）")
rc, out = run_cmd()
txt = main.read_text(encoding="utf-8")
ok(rc == 0 and K_ANT not in txt and PW not in txt and "b3BlbnNzaC1rZXktdjE" not in txt, "R5 樣式模式：被擋訊息留在 queue-operation／system 列的那一串也遮掉")
ok(BODY * 6 in txt, "R5 樣式模式：不動 assistant 列的簽章長字串")
ok(K_ANT not in out and PW not in out and "改密碼" in out, "R5 樣式模式：不印原字串，提醒改密碼才算補救完成")
ok(main.stat().st_size == size[main] and all(json.loads(ln) for ln in txt.splitlines()), "R5 樣式模式：長度不變、仍是合法 JSON")
# --stdin 與 --last
S2 = "Hq" + "44-zz!Top"
main.write_text(txt + json.dumps({"type": "user", "message": {"role": "user", "content": "之前那組是 " + S2}}, ensure_ascii=False) + "\n", encoding="utf-8")
rc, out = run_cmd("--stdin", stdin=S2 + "\n")
ok(rc == 0 and "1 處" in out and S2 not in main.read_text(encoding="utf-8") and S2 not in out, "R5 --stdin：字串從標準輸入給，不進指令列")
S3 = "Qw" + "er7788"
with main.open("a", encoding="utf-8") as f:
    f.write(json.dumps({"type": "assistant", "message": {"content": [{"type": "text", "text": "收到 " + S3}]}}, ensure_ascii=False) + "\n")
    f.write(json.dumps({"type": "user", "message": {"role": "user", "content": "帳號 admin 密碼 " + S3}}, ensure_ascii=False) + "\n")
os.utime(main, None)
rc, out = run_cmd("--last")
txt = main.read_text(encoding="utf-8")
ok(rc == 0 and "2 處" in out and S3 not in txt and S3 not in out and "admin" in txt, "R5 --last：遮他最後一則訊息裡像密碼的那一串（含 lead 重述的），lead 不必重打：" + out.strip()[:40])

sys.exit(1 if bad else 0)
