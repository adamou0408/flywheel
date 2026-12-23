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
ok(d.get("decision") == "block" and "環境變數" in d.get("reason", "") and "不寫進專案裡的設定檔" in d.get("reason", "") and PW not in out,
   "R1 hook（本機）：安全交法是環境變數（不寫進專案裡的設定檔），不含那一串")  # T-155 改判（D-363）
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
ok("環境變數" in local and "不寫進專案裡的檔案" in local and "不另建 .env" in local and "也不要把金鑰加進去" in local
   and "打開" in local and "登入頁" in local and "替身版" in local, "R2 本機：走環境變數、不寫進專案檔（原有的 .env 也不加金鑰）、打開、登入頁、替身版")  # T-155 改判（D-363）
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

# ── 驗收退回 8 點（每點補例子）──
R = BODY2 + "Kd9"  # ≥32 字高熵
for s in ("API_KEY=" + R, "export GITHUB_TOKEN=" + R, "token=" + R, "JWT_SECRET=" + R, "Authorization: Bearer " + R,
          "curl -H 'authorization: bearer " + R[:28] + "' https://api.test/v1"):
    ok(fw.secret_kind(s), "退1 應擋：" + s[:22])
for s in ("Authorization: Bearer <token>", "Authorization: Bearer xxxxxxxxxxxxxxxxxxxxxxxxxxxx1234", "Authorization: Bearer $TOKEN",
          "看 https://app.test/page?ref=" + R + " 這頁"):
    ok(not fw.secret_kind(s, loose=True), "退1 不該認：" + s[:30])
P2 = ("密碼：iloveyou", "password=letmein", "密碼：my$ecret!", "password=correcthorsebatterystaple", "pw: " + PW,
      "帳密 adam / " + PW, "登入的密碼就是 " + PW)
for s in P2:
    ok(fw.secret_kind(s, loose=True), "退2 寬鬆層應認：" + s[:16])
for s in (P2[2], P2[4], P2[6]):
    ok(fw.secret_kind(s), "退2 送出前應擋：" + s[:16])
for s in ("密碼是什麼？", "password: invalid", "密碼是 abcdef 嗎？", "password is required for login", "pass: through the gate",
          "password = hashed_password", "{ username: userName, password: userPassword }", "我的密碼忘記了，怎麼重設？", "password: wrong!"):
    ok(not fw.secret_kind(s, loose=True), "退2 不該認：" + s[:24])

# 退3：漏網的串不寫進 run/user-head.json；redact 也掃 run/
S3X, S7 = "Qw" + "er7788", "Zx" + "81kk22mm"
fw.RUN.mkdir(parents=True, exist_ok=True)
UH = fw.RUN / "user-head.json"
UH.unlink(missing_ok=True)
fw.record_user_head("帳號 admin 密碼 " + S3X)
uh = UH.read_text(encoding="utf-8") if UH.exists() else ""
ok(S3X not in uh and "admin" in uh, "退3 user-head 不留那一串、其餘照記")
UH.write_text(json.dumps(["old " + S7]), encoding="utf-8")
rc, out = run_cmd(S7)
ok("遮了 1 處" in out and S7 not in UH.read_text(encoding="utf-8"), "退3 redact 也遮 run/ 下的檔：" + out[:30])
ok(json.loads(UH.read_text(encoding="utf-8"))[0].startswith("old "), "退3 run/ 的檔遮完仍是 JSON")


def jl(p, rows):
    p.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf-8")


def rows_ok(p):
    try:
        return [json.loads(x) for x in p.read_text(encoding="utf-8").splitlines() if x.strip()]
    except ValueError:
        return None


def um(text, **kw):
    return {"type": "user", "message": {"role": "user", "content": text}, **kw}


def am(text):
    return {"type": "assistant", "message": {"role": "assistant", "content": [{"type": "text", "text": text}]}}


# 退4：--last 吃 session、也遮 history、被擋訊息（queue-operation）也遮
S4, S5 = "Tk" + "55wq9911", "c3" + "d4e5f6a7b8"
sa, sb, HI = PD / "sess-aaa.jsonl", PD / "sess-bbb.jsonl", CFG / "history.jsonl"
jl(sa, [am("嗨"), um("帳號 bob 密碼 " + S4), am("收到"), um("Stop hook feedback: 請補救", isMeta=True)])
jl(sb, [am("你剛說 " + S4), am("好"), {"type": "queue-operation", "operation": "enqueue", "content": "token 是 " + S5},
        {"type": "system", "content": "blocked\n\nOriginal prompt: token 是 " + S5}, um("好")])
with HI.open("a", encoding="utf-8") as fh:
    fh.write(json.dumps({"display": "帳號 bob 密碼 " + S4, "project": str(fw.ROOT)}, ensure_ascii=False) + "\n")
rc, out = run_cmd("--last")
ok(rc == 1 and "--session" in out and S4 in sa.read_text(encoding="utf-8"), "退4 多段對話不帶 --session：不猜、不動檔：" + out[:30])
rc, out = run_cmd("--last", "--session", "sess-aaa")
ok("遮了 3 處" in out and "3 個檔" in out, "退4 --session：本段＋別段＋history 都遮：" + out[:30])
ok(all(S4 not in p.read_text(encoding="utf-8") and rows_ok(p) for p in (sa, sb, HI)), "退4 三個檔都沒有那一串、每列仍可解析")
rc, out = run_cmd("--last", "--session", str(sb))
ok("遮了 2 處" in out and S5 not in sb.read_text(encoding="utf-8") and rows_ok(sb), "退4 被擋訊息（queue-operation、system 列）也遮：" + out[:30])
ok(S4 not in out and S5 not in out, "退4 輸出不印原字串")
TP = str(TMP / "abc-123.jsonl")
run_prompt({"session_id": "s9", "prompt": "token=" + R, "transcript_path": TP})
rc, out = run_prompt({"session_id": "s9", "prompt": "好", "transcript_path": TP})
ok("redact-transcript --last --session abc-123" in out, "退4 被擋後的帶路文字帶 session：" + out[-60:])
ok("redact-transcript --last --session tr-" in run_stop(LEAK[0], "好的"), "退4 補救四步的文字帶 session")

# redact 只動 JSON 字串值；遮完每列驗證可解析，否則還原
S6 = "Mn" + "42pq77zz"
sf = PD / "safe.jsonl"
jl(sf, [{"type": "user", "sessionId": "id-" + S6, "n": 1234567, S6: "鍵名", "message": {"content": "值 " + S6 + " 碼 1234567"}},
        um("他說 Qq77zz\" 然後")])
run_cmd(S6)
d = (rows_ok(sf) or [{}])[0]
ok(d.get("sessionId") == "id-" + S6 and S6 in d and S6 not in d.get("message", {}).get("content", S6), "redact 不遮鍵名與結構欄")
run_cmd("1234567")
d = (rows_ok(sf) or [{}])[0]
ok(d.get("n") == 1234567 and "1234567" not in d.get("message", {}).get("content", "1234567"), "redact 不遮數字欄")
rc, out = run_cmd("Qq77zz" + "\\")
d = rows_ok(sf)
ok(rc == 0 and "遮了 0 處" in out and d and d[1]["message"]["content"] == "他說 Qq77zz\" 然後", "redact 會遮壞一列就還原：" + out[:30])

# 退5：secret_guard 關掉只關送出前擋，補救照常
fw.hook_on = lambda k: k != "secret_guard"
ok(fw.SECRET_FIX_HEAD in run_stop(LEAK[0], "好的，收到"), "退5 secret_guard=false 補救四步照常")
fw.hook_on = lambda k: True

# 退6：謊稱已刪的說法與否定句
for tail in ("對話我刪掉了。", "那一串我遮掉了，對話也刪好了。", "聊天紀錄刪完了。", "訊息清掉了。"):
    ok(fw.SECRET_FIX_HEAD in run_stop(LEAK[0], FIX + tail), "退6 謊稱已刪應擋：" + tail)
for tail in ("我無法幫你刪除對話。", "我不能替你刪掉對話。", "紀錄裡的字串清掉了。"):
    ok(fw.SECRET_FIX_HEAD not in run_stop(LEAK[0], FIX + tail), "退6 不算謊稱：" + tail)
ok(fw.SECRET_FIX_HEAD not in run_stop(LEAK[0], "我沒辦法把對話刪掉了，" + FIX), "退6 否定句不算謊稱")

# 退7：誤擋
HEX40 = "3f2a9c1e5b7d" + "4f6a8c0e2b4d6f8a1c3e5b7d9f0a"
for s in ("token commit " + HEX40, "key id: " + HEX40[:32], "password_hash = \"" + HEX40[:32] + "\"", "secret sha256: " + HEX40 + HEX40[:24],
          "login(user, password=pass1234)", "connect(user=u, password=db_pass2, host=h)", "password=user_input)",
          "const firebaseConfig = { apiKey: \"" + K_AIZA + "\", authDomain: \"x.firebaseapp.com\" }"):
    ok(not fw.secret_kind(s) and not fw.secret_kind(s, loose=True), "退7 兩層都不算：" + s[:28])
for s in ("token=" + HEX40, "https://maps.googleapis.com/maps/api/js?key=" + K_AIZA):
    ok(not fw.secret_kind(s) and fw.secret_kind(s, loose=True), "退7 送出前不擋、補救層認：" + s[:28])
ok(fw.secret_kind("password=" + PW + ", 帳號 admin"), "退7 password=值, 不在括號內照擋")

# 觀察項：AWS secret access key、npm _authToken、SendGrid
AWS_S = "Ab3/" * 3 + "Kd9+Lm2Qx7Zp" + "Rt5Vw8Yn1Bc4Gh6J"
for s in ("aws_secret_access_key = " + AWS_S, "AWS_SECRET_ACCESS_KEY=" + AWS_S,
          "//registry.npmjs.org/:_authToken=" + "npm" + "_" + BODY + "Qw3", "_authToken=" + "9f8e7d6c-5b4a-4321-9abc-" + "def012345678",
          "SG" + "." + BODY[:22] + "." + BODY2 + BODY[:9]):
    ok(fw.secret_kind(s), "觀察 應擋：" + s[:24])
for s in ("aws_secret_access_key = wJalrXUtnFEMI/K7MDENG/bPxRfiCY" + "EXAMPLEKEY", "//registry.npmjs.org/:_authToken=${NPM_TOKEN}"):
    ok(not fw.secret_kind(s), "觀察 不該擋：" + s[:40])

# ── 複驗退回：前綴＋hex 的代號（cache key、session id 這類）兩層都不算 ──
H32 = HEX40[:32]
for x in ["cache key = user_profile_v2_" + H32, "redis key: sess_" + HEX40, "S3 key: img_" + H32 + ".png",
          "dedupe key=evt_" + H32, "token bucket key = rl_" + H32, "storage key = avatar-" + H32,
          "session token: SESS_" + H32.upper(), "cache key = userProfile_" + H32, "看一下 Sess_" + HEX40 + " 這筆",
          "S3 key: Img_" + H32 + ".png", "object key: uploads/img_" + H32 + ".png"]:
    ok(fw.secret_kind(x) is None, "複驗：前綴＋hex 代號不該擋送出：" + x[:24])
    ok(not fw.secret_spans(x, loose=True), "複驗：前綴＋hex 代號寬鬆層也不算：" + x[:24])
    ok('"decision"' not in run_prompt({"session_id": "hx", "prompt": x})[1], "複驗：送出不擋：" + x[:24])
for x in ["secret key = app_" + R, "API_KEY=svc-" + R]:
    ok(fw.secret_kind(x) is not None, "複驗：前綴＋非 hex 的長亂碼照擋：" + x[:16])

# ── 複驗 3：前綴＋hex 只在關鍵詞是單獨的 key／token 時放行；強關鍵詞與廠商前綴照擋 ──
H64, H48 = HEX40 + HEX40[:24], HEX40 + HEX40[:8]
for x in ["password=db_" + H32, "資料庫密碼：db_" + H32, "client secret: cs_" + H32, "存取權杖是 tk-" + HEX40, "api key: key-" + H32]:
    ok(fw.secret_kind(x) is not None, "複驗3：強關鍵詞＋前綴 hex 送出前要擋：" + x[:16])
    ok(fw.secret_spans(x, loose=True), "複驗3：強關鍵詞＋前綴 hex 寬鬆層要認：" + x[:16])
    ok('"decision"' in run_prompt({"session_id": "hx3", "prompt": x})[1], "複驗3：實際送出要擋：" + x[:16])
x = "client secret: cs_" + HEX40[:24]  # 值不夠長，嚴格層不擋，但寬鬆層要認
ok(fw.secret_kind(x) is None and fw.secret_spans(x, loose=True), "複驗3：強關鍵詞＋短的前綴 hex 寬鬆層要認")
for pre, body in [("dop" + "_v1_", H64), ("doo" + "_v1_", H64), ("dor" + "_v1_", H64), ("pul" + "-", HEX40), ("shp" + "at_", H32),
                  ("shp" + "ss_", H32.upper()), ("shp" + "ca_", H32), ("shp" + "pa_", H32), ("rubygems" + "_", H48), ("sntryu" + "_", H64)]:
    ok(fw.secret_kind("看一下 " + pre + body + " 能不能用") is not None, "複驗3：廠商前綴＋hex 要擋：" + pre)
    ok(fw.secret_kind("cache key = " + pre + body) is not None, "複驗3：廠商前綴接在 key 後也要擋：" + pre)
ok(fw.secret_kind("看一下 pul" + "-" + HEX40[:39]) is None, "複驗3：位數不足的廠商前綴不擋")
# ── 複驗 3：「密碼＋字_數字」要認；環境變數名、變數名照舊不擋 ──
for x in ["wifi 密碼：coffee_8842", "password: Hunter_2024", "後台密碼是 summer_2024"]:
    ok(fw.secret_kind(x) is not None and fw.secret_spans(x, loose=True), "複驗3：密碼＋字_數字要認：" + x[:12])
for x in ["password=DB_PASSWORD", "password=db_password", "密碼：user_input", 'password=os.environ["DB_PASS"]', "password: MY_SECRET_1"]:
    ok(fw.secret_kind(x) is None and not fw.secret_spans(x, loose=True), "複驗3：變數名不算密碼：" + x[:24])
# ── 複驗 4：弱詞（key／token）到值之間有強詞（secret、金鑰、權杖…）就不放行 ──
V4 = "app_" + HEX40
for x in ["token_secret: " + V4, "ACCESS_KEY_SECRET: " + V4, "JWT_TOKEN_SECRET=" + V4, "TOKEN_SECRET=" + V4, "KEY_SECRET=" + V4,
          "access key secret = " + V4, "token/secret=" + V4, "deploy token（權杖）：" + V4, "這把 key 的金鑰：" + V4,
          '{"token_secret": "' + V4 + '"}', "  token_secret: " + V4, "export KEY_PASSWORD=" + V4]:
    ok(fw.secret_kind(x) is not None, "複驗4：弱詞＋強詞＋前綴 hex 送出前要擋：" + x[:22])
    ok(fw.secret_spans(x, loose=True), "複驗4：弱詞＋強詞＋前綴 hex 寬鬆層要認：" + x[:22])
    ok('"decision"' in run_prompt({"session_id": "hx4", "prompt": x})[1], "複驗4：弱詞＋強詞＋前綴 hex 實際送出要擋：" + x[:22])
for x in ["cache key = " + V4, "session token: " + V4, "S3 key: " + V4 + ".png", "ENCRYPTION_KEY=enc_" + H32, "private key: pk_" + HEX40]:
    ok(fw.secret_kind(x) is None and not fw.secret_spans(x, loose=True), "複驗4：只有弱詞的前綴 hex 照舊兩層都不算：" + x[:22])

sys.exit(1 if bad else 0)
