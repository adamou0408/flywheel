#!/usr/bin/env python3
"""T-164 R1（D-386）：評測用乾淨身分跑，執行帳號的 email 不進原始檔。
  成因：claude 會把 ~/.claude.json 裡登入帳號的 email 放進系統脈絡（# userEmail），lead 一引用就留在公開 repo 的存檔裡。
  做法：每一格給一個新的 HOME（<格>/home，跟著那一格重做），run_one 與 judge 叫 claude 時都用它；真的 HOME 不動、不複製。
  三道關：env() 換 HOME、環境變數只傳白名單 → preflight（run.sh 開跑前先叫一輪 lead、模擬使用者、評審，看脈絡乾不乾淨）→ scan()（打包前掃描，查到就不打包）。
  比對清單 identities() 當場從這台的設定與環境變數取，訊息只說種類與檔名，不印值；repo 裡不放任何真值。
用法：clean_id.py preflight <暫存目錄>"""
import json, os, re, shutil, subprocess, sys, tarfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
GITCONFIG = "[user]\n\tname = dev\n\temail = dev@example.com\n[commit]\n\tgpgsign = false\n[push]\n\tnegotiate = false\n"
EMAIL = re.compile(r"[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}")
# 不是真人的 email：範例與測試用網域（RFC 2606／6761）、noreply、git 的 ssh 帳號
FAKE = re.compile(r"(^|[._+\-])no-?reply@|^git@|@(.+\.)?(example\.(com|net|org)|[^@]+\.(example|invalid|test|local|localhost))$|@users\.noreply\.", re.I)
# 系統脈絡帶出帳號的樣子：session 紀錄的 userEmail 欄、脈絡裡的「# userEmail」段落
MARK = re.compile(r"userEmail|user(?:'|’|\\u2019)s email address is", re.I)
# 帳號或組織編號的樣子（不必知道真值）：accountUuid／organizationUuid 後面接編號、帳號外掛的資料夾 synced/<編號>、user_…／org_…
ACCT = re.compile(r"(?:account|org(?:anization)?)[\s_\-]*(?:uuid|id)?\W{1,8}[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}"
                  r"|synced/[0-9a-f]{8}-|\b(?:user|org|acct|account)_[0-9A-Za-z]{16,}", re.I)
ACCT_VAR = re.compile(r"(ACCOUNT|ORG|ORGANIZATION|USER)_(UU)?ID$")
# 給 claude 的環境變數只傳這些，其他一律不傳：之後多了帶帳號的新變數也不會漏。要加之前先想它會不會帶出帳號
KEEP = ("PATH", "SHELL", "TERM", "LANG", "LANGUAGE", "TZ", "TMPDIR", "TMP", "TEMP", "PYTHONUSERBASE",
        "SSL_CERT_FILE", "SSL_CERT_DIR", "NODE_EXTRA_CA_CERTS", "CURL_CA_BUNDLE", "REQUESTS_CA_BUNDLE", "GIT_SSL_CAINFO", "PIP_CERT",
        "NODE_OPTIONS", "NODE_PATH", "PLAYWRIGHT_BROWSERS_PATH",  # node 的憑證設定、裝好的瀏覽器在哪
        "ANTHROPIC_BASE_URL", "ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN")  # 登入資訊走環境變數時
# LC_*；代理（net_guard 換過的每一個都要傳，少傳就繞過去了）；FAKE_* 只有測試用的假 claude 會讀
KEEP_RE = re.compile(r"LC_\w+|FAKE_\w+|NODE_USE_ENV_PROXY|(?:(?:npm_config|YARN|DOCKER|GLOBAL_AGENT)_)?(?:(?:HTTPS?|ALL|NO)_?)?PROXY", re.I)
# 乾淨身分該有的數量（claude 2.1.357 實測，都是內建的；接續對話那輪 skill 多 1 個）。超過就是帶進了帳號自己的
LIMIT = {"plugins": ("外掛", 7), "skills": ("skill", 20), "mcp_servers": ("MCP", 0)}


def fake(mail):
    return bool(FAKE.search(mail))


def claude_dir(environ=None):
    e = os.environ if environ is None else environ
    home = Path(e.get("HOME") or Path.home())
    return Path(e["CLAUDE_CONFIG_DIR"]) if e.get("CLAUDE_CONFIG_DIR") else home / ".claude", home


def env(home):
    """叫 claude 用的環境：HOME 換成 home（沒有就建），其他只傳 KEEP、KEEP_RE 列的。在呼叫當下讀 os.environ，net_guard 換過的代理也跟著。
    憑證照現有方式：環境帶的照帶；登入資訊在 ~/.claude/.credentials.json 時用連結接上，不複製。"""
    home = Path(home).resolve()
    conf, real = claude_dir()
    (home / ".claude").mkdir(parents=True, exist_ok=True)
    (home / ".gitconfig").write_text(GITCONFIG, encoding="utf-8")
    cred, link = conf / ".credentials.json", home / ".claude" / ".credentials.json"
    try:
        if "claudeAiOauth" in json.loads(cred.read_text(encoding="utf-8")) and not link.is_symlink():
            link.symlink_to(cred)
    except (OSError, ValueError):
        pass
    # 雲端 session 用環境變數把帳號與組織編號交給 claude：傳下去就會寫進對話紀錄，還會帶進這個帳號自己的外掛
    e = {k: v for k, v in os.environ.items() if k in KEEP or KEEP_RE.fullmatch(k)}
    e.update(HOME=str(home))
    e.setdefault("PYTHONUSERBASE", str(real / ".local"))  # 裝在使用者資料夾的套件照樣用得到，環境跟前幾輪一致
    return e


def identities():
    """這台執行帳號的真值 [(種類, 小寫的值)]：git 設定、名稱含 EMAIL 的環境變數（含 X6_REAL_EMAILS，可自己補）、claude 登入資訊。"""
    out = []

    def add(kind, v):
        for m in EMAIL.findall(v or ""):
            if not fake(m):
                out.append((kind, m.lower()))
    r = subprocess.run(["git", "config", "--global", "user.email"], capture_output=True, text=True, stdin=subprocess.DEVNULL)
    add("git 設定的 email", r.stdout)
    for k, v in os.environ.items():
        if "EMAIL" in k.upper():
            add("環境變數裡的 email", v)
        if ACCT_VAR.search(k) and len(v) >= 16:
            out.append(("登入帳號的編號", v.lower()))
    conf, home = claude_dir()
    for f in (home / ".claude.json", conf / ".claude.json"):
        try:
            a = json.loads(f.read_text(encoding="utf-8")).get("oauthAccount") or {}
        except (OSError, ValueError):
            continue
        add("登入帳號的 email", str(a.get("emailAddress") or ""))
        out += [("登入帳號的編號", str(a[k]).lower()) for k in ("accountUuid", "organizationUuid") if len(str(a.get(k) or "")) >= 16]
    return sorted(set(out))


def look(text, ids):
    """一段文字裡查到的種類（set）：真值、脈絡帶出的 email；這台查不到任何真值時，不像範例的 email 一律算。"""
    t = text.replace("%40", "@").replace("\\u0040", "@")
    low, hit = t.lower(), set()
    hit |= {k for k, v in ids if v in low}
    for m in MARK.finditer(t):
        if any(not fake(x) for x in EMAIL.findall(t[m.start():m.end() + 300])):
            hit.add("系統脈絡帶出的 email")
    if not any("email" in k for k, _ in ids) and any(not fake(x) for x in EMAIL.findall(t)):
        hit.add("像真人的 email（這台查不到帳號 email，寧可擋）")
    return hit


def scan(files, ids=None):
    """[(檔, 種類)]。files 是 [(顯示名稱, 路徑)]；workstate.tar.gz 連裡面的檔一起看。"""
    ids, out = identities() if ids is None else ids, []
    for name, p in files:
        got = look(name + "\n" + Path(p).read_bytes().decode("utf-8", "replace"), ids) if not str(p).endswith(".gz") else set()
        out += [(name, k) for k in sorted(got)]
        if str(p).endswith(".tar.gz"):
            try:
                with tarfile.open(p) as t:
                    for m in t:
                        body = t.extractfile(m).read().decode("utf-8", "replace") if m.isfile() else ""
                        out += [(f"{name}:{m.name}", k) for k in sorted(look(m.name + "\n" + body, ids))]
            except (tarfile.TarError, OSError, EOFError):
                out.append((name, "壓縮檔打不開，沒辦法確認"))
    return out


def snapshots(home):
    """home 底下 session 紀錄裡的系統脈絡 [(檔, context)]。"""
    out = []
    for p in sorted(Path(home).glob(".claude/projects/*/*.jsonl")):
        for l in p.read_text(encoding="utf-8", errors="replace").splitlines():
            try:
                a = json.loads(l).get("attachment") or {}
            except (ValueError, AttributeError):
                continue
            if isinstance(a, dict) and a.get("type") == "session_context":
                out.append((p, a.get("context")))
    return out


def env_leaks(e, ids):
    """要傳給 claude 的環境變數裡有沒有帳號。真的 claude 只拿到帳號編號時不寫進對話紀錄，只寫進 ~/.claude.json，光看對話紀錄看不出來。"""
    return [f"傳給 claude 的環境變數 {k} 帶了帳號或組織編號" for k, v in sorted(e.items())
            if ACCT_VAR.search(k) or any(i in v.lower() for _, i in ids)]


def loaded(js):
    """一輪 lead 輸出的開場事件載入了幾個外掛、skill、MCP：{欄: 數量}；沒有開場事件或沒有那一欄就缺。"""
    for l in js.splitlines():
        try:
            d = json.loads(l)
        except ValueError:
            continue
        if isinstance(d, dict) and d.get("subtype") == "init":
            return {k: len(d[k]) for k in LIMIT if isinstance(d.get(k), list)}
    return {}


def unfinished(js):
    """這份輸出沒有正常跑完的原因，跑完回空字串。T-171 R1：沒登入時 claude 照樣印 result，只是 is_error 為 true。"""
    end = None
    for l in js.splitlines():
        try:
            d = json.loads(l)
        except ValueError:
            continue
        if isinstance(d, dict) and "result" in d:
            end = d
    if end is None:
        return "沒有結果"
    return (str(end.get("result") or "")[:80] or "回報錯誤") if end.get("is_error") else ""


def leaks(rdir, homes, ids=None):
    """前置檢查的判定：rdir 是試跑的輸出、homes 是用到的乾淨 HOME。回傳問題清單，空的才可以開跑。"""
    ids, bad = identities() if ids is None else ids, []
    for who, h in homes:
        logs = sorted(Path(h).glob(".claude/projects/*/*.jsonl"))
        snap = snapshots(h)
        if not logs:
            bad.append(f"{who}：乾淨的 HOME 裡沒有對話紀錄，可能沒換到 HOME")
        elif who == "lead" and not snap:
            bad.append(f"{who}：對話紀錄裡找不到系統脈絡，沒辦法確認乾不乾淨")
        if any("useremail" in json.dumps(c).lower() for _, c in snap):
            bad.append(f"{who}：系統脈絡帶了 userEmail")
        for p in logs:
            t = p.read_text(encoding="utf-8", errors="replace")
            bad += [f"{who}：{k}" for k in sorted(look(t, ids))]
            if ACCT.search(t):
                bad.append(f"{who}：脈絡裡有像帳號或組織編號的內容")
            if any(not fake(x) for x in EMAIL.findall(t)):
                bad.append(f"{who}：對話紀錄裡有像真人的 email")
    for p in sorted(Path(rdir).glob("*")):
        if p.is_file():
            t = p.read_text(encoding="utf-8", errors="replace")
            bad += [f"輸出 {p.name}：{k}" for k in sorted(look(t, ids))]
            if ACCT.search(t):
                bad.append(f"輸出 {p.name}：有像帳號或組織編號的內容")
            if re.fullmatch(r"lead\d+\.jsonl", p.name):
                n = loaded(t)
                for k, (what, top) in LIMIT.items():
                    if k not in n:
                        bad.append(f"輸出 {p.name}：看不到載入了幾個{what}，沒辦法確認")
                    elif n[k] > top:
                        bad.append(f"輸出 {p.name}：載入 {n[k]} 個{what}，乾淨身分最多 {top} 個（claude 改版多了內建的，確認後改 clean_id.py 的 LIMIT）")
    return list(dict.fromkeys(bad))


def preflight(tmp):
    """開跑前真的用 run_one、judge 的叫法各叫一次，確認脈絡乾淨。有問題回 1，run.sh 就停。"""
    sys.path.insert(0, str(HERE))
    import judge
    import run_one
    tmp = Path(tmp).resolve()
    shutil.rmtree(tmp, ignore_errors=True)
    proj, rdir, jdir = tmp / "work" / "proj", tmp / "cell", tmp / "judgecwd"
    for d in (proj, rdir, jdir):
        d.mkdir(parents=True)
    say = "只回一個字：好"
    run_one.run_lead(say, proj, rdir / "lead1.jsonl", rdir / "lead.err")
    first = (rdir / "lead1.jsonl").read_text(encoding="utf-8")
    if sid := re.search(r'"session_id":\s*"([^"]+)"', first):  # 評測每格都會接續對話，第二輪的脈絡也要看
        run_one.run_lead(say, proj, rdir / "lead2.jsonl", rdir / "lead.err", resume=sid.group(1))
    sc = json.loads((HERE / "scenarios" / "S02.json").read_text(encoding="utf-8"))
    said, _ = run_one.sim_turn(sc, [("lead", "你好，要做什麼？")], rdir / "sim1.json")
    (tmp / "judge.txt").write_text(judge.ask(say, jdir)[0] or "", encoding="utf-8")
    bad = env_leaks(env(rdir / "home"), identities()) + leaks(rdir, [("lead", rdir / "home"), ("模擬使用者", rdir / "home"), ("評審", jdir / "home")])
    for who, p in (("lead", rdir / "lead1.jsonl"), ("模擬使用者", rdir / "sim1.json")):
        if why := unfinished(p.read_text(encoding="utf-8")):
            bad.append(f"{who}：試跑沒有跑完（可能沒登入）：{why}")
    for b in bad:
        print("✗ " + b)
    print(f"乾淨身分前置檢查：{len(bad)} 項沒過，不開跑" if bad else "乾淨身分前置檢查：通過")
    return 1 if bad else 0


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[1] != "preflight":
        sys.exit(__doc__)
    sys.exit(preflight(sys.argv[2]))
