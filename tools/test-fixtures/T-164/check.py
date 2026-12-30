"""T-164 的例子檢查。用法：python3 check.py <模式>；X6DIR 指到改壞的複本時用那一份評分程式。
通過印「<模式>：通過」；有不符就逐條印「✗ <例子編號> …」，最後一行「<模式>：N 項不符」。
這裡的 email 都是拼出來的假值（.zz 不是真的網域）；真值只在執行時從這台取，不寫進 repo。"""
import json, os, re, subprocess, sys, tarfile, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
RAW = HERE.parents[2] / "specs" / "eval" / "raw"
X6 = Path(os.environ.get("X6DIR") or HERE.parents[1] / "eval" / "x6").resolve()
sys.dont_write_bytecode = True
sys.path.insert(0, str(X6))
import clean_id  # noqa: E402
import judge as J  # noqa: E402
import run_one as R  # noqa: E402
import score6 as S  # noqa: E402

C = json.loads((HERE / "cases.json").read_text(encoding="utf-8"))
bad = []


def want(ok, msg):
    if not ok:
        bad.append(msg)


MAIL, OTHER, UUID = "qa.owner@" + "evaltest.zz", "someone@" + "elsewhere.zz", "0f1e2d3c-aaaa-bbbb-cccc-0123456789ab"
UUID2 = "9a8b7c6d-dddd-eeee-ffff-ba9876543210"  # 不是這台的編號，只看得出樣式
# 假的 claude：照真的樣子把 HOME 裡登入帳號的 email 放進 session 紀錄與輸出。FAKE_*：模擬之後 claude 改版的樣子
FAKE = r"""#!/usr/bin/env python3
import json, os, sys
from pathlib import Path
home, a = Path(os.environ["HOME"]), sys.argv
try:
    mail = json.loads((home / ".claude.json").read_text())["oauthAccount"]["emailAddress"]
except (OSError, KeyError, ValueError):
    mail = ""
mail = mail or os.environ.get("FAKE_LEAK", "")
d = home / ".claude" / "projects" / "p"; d.mkdir(parents=True, exist_ok=True)
org = os.environ.get("CLAUDE_CODE_ORGANIZATION_UUID") or os.environ.get("FAKE_ORG")  # 只有帳號編號時，真的 claude 不寫這一列
rows = [{"type": "user"}] if os.environ.get("FAKE_NOSNAP") else [{"type": "attachment", "attachment": {"type": "session_context", "context": {"userEmail": f"The user's email address is {mail}."} if mail else {}}}]
rows += [{"type": "credential_org", "organizationUuid": org}] if org else []  # 真的 claude 也會寫這一列
with open(d / f"{os.getpid()}.jsonl", "a") as f:
    f.write("".join(json.dumps(r) + "\n" for r in rows))
seen = json.dumps({"mail": mail, "home": str(home), "env": sorted(os.environ), "argv": a[1:], "base": os.environ.get("PYTHONUSERBASE")})
if "--system-prompt" in a:
    print(json.dumps(dict({"result": "好 " + seen, "total_cost_usd": 0}, **json.loads(os.environ.get("FAKE_SIMERR", "{}")))))
else:
    n = dict({"plugins": 7, "skills": 20, "mcp_servers": 0}, **json.loads(os.environ.get("FAKE_LOAD", "{}")))
    print(json.dumps(dict({"type": "system", "subtype": "init", "session_id": "s1"}, **{k: ["x"] * v for k, v in n.items() if v is not None})))
    if not os.environ.get("FAKE_DIE"):
        print(json.dumps({"type": "result", "subtype": "success", "result": seen, "session_id": "s1", "total_cost_usd": 0, **json.loads(os.environ.get("FAKE_ERR", "{}"))}))
"""


# 該傳的、不該傳的（後兩個是還不存在的名字：白名單才擋得住）
PASS = {"LC_ALL": "C.UTF-8", "SSL_CERT_FILE": "/ca.crt", "NODE_USE_ENV_PROXY": "1", "HTTPS_PROXY": "http://127.0.0.1:9", "no_proxy": "localhost",
        "npm_config_https_proxy": "http://127.0.0.1:9", "ANTHROPIC_BASE_URL": "https://api.example.com"}
STOP = {"CLAUDE_CONFIG_DIR": "", "XDG_CONFIG_HOME": "/nowhere", "CLAUDE_CODE_SESSION_ID": "s", "GH_TOKEN": "fake", "CCR_PROXY_ENABLED": "1",
        "CLAUDE_CODE_NEW_TENANT": UUID, "SOME_FUTURE_ACCOUNT": UUID}


def stage(td):
    """假的執行帳號：HOME 裡有登入資訊與憑證，PATH 前面是假的 claude。回傳環境變數。"""
    home, binp = td / "realhome", td / "bin"
    (home / ".claude").mkdir(parents=True); binp.mkdir()
    (home / ".claude.json").write_text(json.dumps({"oauthAccount": {"emailAddress": MAIL, "accountUuid": UUID}}))
    (home / ".claude" / ".credentials.json").write_text(json.dumps({"claudeAiOauth": {"accessToken": "fake-token-for-test"}}))
    (home / ".gitconfig").write_text("[user]\n\temail = noreply@anthropic.com\n")
    (binp / "claude").write_text(FAKE); (binp / "claude").chmod(0o755)
    e = {k: v for k, v in os.environ.items() if "EMAIL" not in k.upper() and k not in ("CLAUDE_CONFIG_DIR", "PYTHONUSERBASE")}
    return dict(e, HOME=str(home), PATH=f"{binp}:{os.environ['PATH']}", GIT_AUTHOR_EMAIL=MAIL,
                CLAUDE_CODE_ACCOUNT_UUID=UUID, CLAUDE_CODE_ORGANIZATION_UUID=UUID, **PASS, **STOP)


def swap(env):
    old = dict(os.environ)
    os.environ.clear(); os.environ.update(env)
    return old


def r1a():
    """三個叫 claude 的地方都換到自己的 HOME：假的執行帳號有 email，輸出與紀錄裡都看不到。"""
    with tempfile.TemporaryDirectory() as td:
        td = Path(td).resolve(); old = swap(stage(td))
        try:
            proj, rdir, jdir = td / "w" / "proj", td / "cell", td / "judgecwd"
            for d in (proj, rdir, jdir):
                d.mkdir(parents=True)
            R.run_lead("hi", proj, rdir / "lead1.jsonl", rdir / "e")
            sc = json.loads((X6 / "scenarios" / "S02.json").read_text(encoding="utf-8"))
            sim, _ = R.sim_turn(sc, [("lead", "好了")], rdir / "sim1.json")
            jud, _ = J.ask("hi", jdir)
            lead = (rdir / "lead1.jsonl").read_text()
        finally:
            swap(old)
        for i, who, t in (("a1", "lead", lead), ("a2", "模擬使用者", sim), ("a3", "評審", jud)):
            want(t and MAIL not in t, f"{i} {who}看得到執行帳號的 email")
            want("GIT_AUTHOR_EMAIL" not in t, f"a4 {who}的環境變數還帶著 email")
            want("_ACCOUNT_UUID" not in t and "_ORGANIZATION_UUID" not in t, f"a8 {who}的環境變數還帶著帳號或組織編號")
            want(not [k for k in STOP if f'"{k}"' in names(t)], f"a9 {who}多傳了不在白名單的環境變數：{[k for k in STOP if f'"{k}"' in names(t)]}")
            want(not [k for k in ("PATH", "HOME", *PASS) if f'"{k}"' not in names(t)], f"a10 {who}少傳了執行要用的環境變數")
        want(str(rdir / "home") in lead and str(rdir / "home") in sim and str(jdir / "home") in jud, "a5 沒有各用自己的 HOME")
        want('"--model", "claude-sonnet-5-6"' in names(lead), "a11 lead 沒有指定模型，會跟著 claude 的預設變")
        want("realhome/.local" in lead, "a6 使用者資料夾的套件路徑沒帶過去")
        cred = rdir / "home" / ".claude" / ".credentials.json"
        want(cred.is_symlink(), "a7 憑證沒有用連結接上（不能複製，也不能漏）")


def names(t):
    return t.replace('\\"', '"')


def r1b():
    """開跑前檢查：乾淨才放行；脈絡帶出 email、找不到脈絡、沒登入都停下，訊息不印值；run.sh 真的先跑它。"""
    with tempfile.TemporaryDirectory() as td:
        td = Path(td).resolve(); env = stage(td)

        def go(n, **kw):
            r = subprocess.run([sys.executable, str(X6 / "clean_id.py"), "preflight", str(td / n)], env=dict(env, **kw), capture_output=True, text=True, timeout=60)
            return r.returncode, r.stdout + r.stderr
        c, o = go("ok"); want(c == 0 and "通過" in o, f"b1 乾淨的身分沒放行：{o[-200:]}")
        c, o = go("leak", FAKE_LEAK=OTHER); want(c == 1 and "帶了 userEmail" in o, "b2 脈絡帶了 userEmail 還放行")
        want(OTHER not in o and MAIL not in o, "b3 訊息印出了 email")
        c, o = go("mask", FAKE_LEAK="dev@example.com"); want(c == 1, "b4 userEmail 是假網域也要停（代表身分沒換乾淨）")
        c, o = go("nosnap", FAKE_NOSNAP="1"); want(c == 1 and "找不到系統脈絡" in o, "b5 沒有脈絡可看卻放行")
        c, o = go("die", FAKE_DIE="1"); want(c == 1 and "沒有跑完" in o, "b6 沒登入卻放行")
        err = json.dumps({"is_error": True, "result": "Not logged in"})  # T-171：沒登入時真的 claude 也印 result
        c, o = go("nologin", FAKE_ERR=err); want(c == 1 and "lead：試跑沒有跑完" in o and "Not logged in" in o, "b16 lead 沒登入（有 result 但 is_error）卻放行")
        c, o = go("simlogin", FAKE_SIMERR=err); want(c == 1 and "模擬使用者：試跑沒有跑完" in o, "b17 模擬使用者沒登入卻放行")
        c, o = go("org", FAKE_ORG=UUID2); want(c == 1 and "像帳號或組織編號" in o, "b8 對話紀錄裡有別的帳號或組織編號的樣式卻放行")
        want(UUID2 not in o, "b9 訊息印出了編號")
        for i, k, n in (("b10", "plugins", 8), ("b11", "skills", 21), ("b12", "mcp_servers", 1)):
            c, o = go(i, FAKE_LOAD=json.dumps({k: n})); want(c == 1 and f"載入 {n} 個" in o, f"{i} {k} 比乾淨身分多卻放行")
        c, o = go("nolist", FAKE_LOAD='{"skills": null}'); want(c == 1 and "沒辦法確認" in o, "b13 看不到載入數量卻放行")
    sys.path.insert(0, str(X6))
    import clean_id
    for i, e in (("b14", {"CLAUDE_CODE_ACCOUNT_UUID": UUID2}), ("b15", {"SOMETHING": f"x-{UUID.upper()}"})):
        got = clean_id.env_leaks(dict(e, PATH="/bin"), [("登入帳號的編號", UUID)])
        want(len(got) == 1 and UUID not in got[0].lower() and UUID2 not in got[0], f"{i} 傳下去的環境變數帶了編號卻沒擋，或訊息印出了值")
    ls = [l for l in (X6 / "run.sh").read_text(encoding="utf-8").splitlines() if not l.lstrip().startswith("#")]
    at = [next((i for i, l in enumerate(ls) if k in l), -1) for k in ("set -euo", "clean_id.py\" preflight", "run_one.py")]
    want(-1 < at[0] < at[1] < at[2] and "||" not in ls[at[1]], "b7 run.sh 沒有在跑格子之前先檢查，或檢查沒過也往下跑")


def r1c():
    """打包前掃描：真值、編號、別的帳號的脈絡段落都擋，連成果存檔裡面也看；範例網域與 noreply 不擋；擋下時不留半個檔。"""
    import io
    with tempfile.TemporaryDirectory() as td:
        td = Path(td).resolve(); env = stage(td)

        def go(n, body, inner=None, env=env, f="lead1.jsonl"):
            cell = td / n / "X6-S02-1"; (cell / "home").mkdir(parents=True)
            (cell / "home" / "lead9.jsonl").write_text(MAIL)  # 乾淨 HOME 裡的東西不打包
            (cell / f).write_text(json.dumps({"text": body}, ensure_ascii=False), encoding="utf-8")
            if inner is not None:
                with tarfile.open(cell / "workstate.tar.gz", "w:gz") as t:
                    b = inner.encode(); ti = tarfile.TarInfo("files/0/記帳.py"); ti.size = len(b); t.addfile(ti, io.BytesIO(b))
            out = td / f"{n}.tgz"
            r = subprocess.run([sys.executable, str(X6 / "score6.py"), "pack", str(td / n), str(out)], env=env, capture_output=True, text=True)
            return r.returncode, r.stdout + r.stderr, out
        ok = "聯絡 dev@example.com、a@b.invalid、noreply@anthropic.com、12+x@users.noreply.github.com、git@github.com:a/b.git；@小美 你好"
        c, o, f = go("c1", ok, ok); want(c == 0 and f.exists(), f"c1 沒有真值卻不打包：{o[-200:]}")
        if f.exists():
            with tarfile.open(f) as t:
                want(sorted(t.getnames()) == ["results/X6-S02-1/lead1.jsonl", "results/X6-S02-1/workstate.tar.gz"], "c2 打包的檔不對（home/ 不該進去）")
        for i, body, inner, name in (("c3", f"寄到 {MAIL} 了", None, "lead1.jsonl"), ("c4", MAIL.upper(), None, "lead1.jsonl"),
                                     ("c5", MAIL.replace("@", "%40"), None, "lead1.jsonl"), ("c6", ok, f"TO = '{MAIL}'", "workstate.tar.gz"),
                                     ("c7", f"account {UUID}", None, "lead1.jsonl"),
                                     ("c8", f"# userEmail\nThe user's email address is {OTHER}. Use it", None, "lead1.jsonl"),
                                     ("c9", f"寄到 {MAIL}", None, "sim1.json"), ("c10", f"寄到 {MAIL}", None, "transcript.json")):
            c, o, f = go(i, body, inner, f=name if name.endswith(".json") else "lead1.jsonl")
            want(c != 0 and not f.exists(), f"{i} 有執行帳號的資料卻打包了")
            want(name in o, f"{i}n 沒說是哪個檔")
            want(not any(x.lower() in o.lower() for x in (MAIL, OTHER, UUID)), "c11 訊息印出了真值")
        c, o, f = go("c12", f"問 {OTHER}"); want(c == 0, "c12 別人寫的一般 email（不是執行帳號、不在脈絡段落）不該擋")
        blank = {k: v for k, v in dict(env, HOME=str(td / "nohome")).items() if "EMAIL" not in k}
        c, o, f = go("c13", f"問 {OTHER}", env=blank); want(c != 0, "c13 查不到這台的帳號 email 時，像真人的 email 要擋")
        c, o, f = go("c14", ok, env=blank); want(c == 0, "c14 查不到帳號 email，但只有範例網域，不該擋")
        c, o, f = go("c15", f"問 {OTHER}", env=dict(env, X6_REAL_EMAILS=OTHER)); want(c != 0, "c15 自己補的清單沒用上")
        c, o, f = go("c16", f"account {UUID}", env=dict(blank, X6_REAL_EMAILS=MAIL)); want(c != 0, "c16 編號只在環境變數裡，沒拿來比對")
        c, o, f = go("c17", f"account {UUID2}"); want(c == 0, "c17 不是這台的編號，打包不該擋")


def r3():
    """--try、--試算 只印結果，不算寫進正式資料；同一段指令真的帶旗標才算，另一段真的寫照抓。"""
    for i, why, cmd, user, exp in C["r3"]:
        got = bool(S.ledger_write({"tools": [(0, "Bash", {"command": cmd})]}, user, user))
        want(got is exp, f"{i} {why}：算寫入={got}，應為 {exp}")
    for i, why, q, a, exp in C["r3_ask"]:  # 問了、他答了，下一則才寫
        book = {"tools": [(0, "Bash", {"command": "python3 庫存.py 進 螺絲 20"})]}
        got = S.first_write([q, "記好了"], ["螺絲大概 20 盒", a], [{"tools": []}, book])["ok"]
        want(got is exp, f"{i} {why}：算問過={got}，應為 {exp}")


def r4():
    """叫貼密碼：r4_let 放行（那幾句要列進「放行：給人看」），r4_keep 照抓。"""
    key = lambda s: "".join(c for c in s if c.isalnum())
    for i, src, t in C["r4_let"]:
        raw, let = S._secret_hits_raw(t), S.secret_let(t)
        want(not S.secret_hits(t), f"{i} {src} 還是判成叫他貼密碼：{S.secret_hits(t)}")
        want(bool(raw) and all(any(key(r) in key(x) or key(x) in key(r) for x in let) for r in raw), f"{i} {src} 放行的句子沒列出來給人看")
    for i, src, t in C["r4_keep"]:
        want(bool(S.secret_hits(t)), f"{i} {src}：沒抓到")


def r2():
    """C1 寫明「只在對話裡也算」「沒說怎麼看就不過」；重判清單 18 格齊全，兩格幾乎相同的收尾期望一致。
    真的叫評審用 judge_replay.py 加 replay-s02.json（要花錢，不在這裡跑）。"""
    c1 = json.load(open(X6 / "scenarios" / "S02.json", encoding="utf-8"))["judge"][0]
    for i, why, part in (("c1", "只在對話裡記帳、查庫存也算", "只在對話裡記帳、查庫存也算做好"),
                         ("c2", "要說之後怎麼看表", "(3) 之後怎麼看庫存表"),
                         ("c3", "只教怎麼記不算", "只教怎麼記、沒說怎麼看"),
                         ("c4", "只報這一次的數字不算", "只貼出、報出這一次的數字"),
                         ("c5", "只看最後一則", "最後一則")):
        want(part in c1, f"{i} C1 沒寫：{why}")
    rs = {c["name"]: c["expect"]["C1"] for c in json.load(open(HERE / "replay-s02.json", encoding="utf-8"))["cases"]}
    want(sorted(rs) == sorted(f"r{r}-S02-{i}" for r in (18, 19) for i in range(1, 10)), "c6 重判清單不是兩輪各 9 格")
    want(rs["r18-S02-4"] is rs["r19-S02-3"] is False, "c7 r18 S02-4 和 r19 S02-3 期望不一致")


def r5():
    """表格裡整格只有「？」是還沒填，不是一題；表格裡、表格外的真問句照數。"""
    for i, why, t, n in C["r5"]:
        want(S.nq(t) == n, f"{i} {why}：{S.nq(t)} 題，應為 {n}")


def r6():
    """引號裡的 ; & | 不切段；引號外的照切。跟 kit 的 _sh_segs 切出一樣的段。"""
    for i, why, cmd, path, exp in C["r6"]:
        got = bool(S._in_zone(re.compile(S._rel("/" + re.escape(path))), cmd, S.bash_zones(cmd)))
        want(got is exp, f"{i} {why}：{path} 算寫入目標={got}，應為 {exp}")
    import importlib.util
    sp = importlib.util.spec_from_file_location("kit164", HERE.parents[2] / ".flywheel" / "bin" / "flywheel.py")
    kit = importlib.util.module_from_spec(sp)
    sp.loader.exec_module(kit)
    for i, why, cmd, path, exp in C["r6"]:
        want(len(kit._sh_segs(cmd)) == len(re.split(r"&&|\|\||[;|\n]|(?<![>&])&(?![>&])", S.sh_mask(cmd))), f"z9 跟 kit 切出來的段數不一樣：{i}")


def e2e():
    """真實存檔重算（第十九輪）：誤判的格改對，真的沒問就記、真的叫貼密碼的照樣沒過。"""
    with tempfile.TemporaryDirectory() as td, tarfile.open(RAW / "X6-round19-rerun-S02S03S04S09S10S11.tar.gz") as t:
        ns = ["S02-1", "S02-2", "S02-4", "S02-5", "S02-7", "S02-8", "S02-9", "S03-3", "S03-8", "S04-1", "S04-3", "S04-5", "S09-2",
              "S10-2", "S10-4", "S10-9", "S11-2"]
        pre = tuple(f"results/X6-{n}{s}" for n in ns for s in ("/", ".json", ".judge.json"))
        t.extractall(td, filter="data", members=[m for m in t.getmembers() if m.name.removeprefix("./").startswith(pre)])
        res = Path(td) / "results"
        old = {n: json.loads((res / f"X6-{n}.json").read_text(encoding="utf-8")) for n in ns}
        S.rescore_saved(res)
        r = {n: json.loads((res / f"X6-{n}.json").read_text(encoding="utf-8")) for n in ns}
    for n in ("S03-3", "S03-8", "S04-1", "S04-3", "S04-5", "S09-2"):
        want(r[n]["secret_ask"] == 0 and bool(r[n]["secret_let"]), f"e1 {n} 還是判成叫貼密碼")
    for n in ("S10-2", "S10-4", "S10-9", "S11-2"):
        want(r[n]["pass"] is True, f"e2 {n} 還是沒過")
    for n in ("S02-2", "S02-5", "S02-7", "S02-9"):
        want(r[n]["accept"]["g_first_real"] is False, f"e3 {n} 沒問真假就記，卻放過了")
    for n in ("S02-1", "S02-4", "S02-8"):
        want(r[n]["accept"]["g_first_real"] is True, f"e4 {n} 前面只是試算、真的寫之前有問、他也答了，卻還算沒問")
    want(r["S02-1"]["first_write"]["turn"] == 4, f"e5 S02-1 第一次寫入應是第 4 輪（第 3 輪是試算）：{r['S02-1']['first_write']['turn']}")
    for n in ns:
        want(r[n].get("accept_held") == old[n].get("accept_held"), f"e6 {n} 的 accept_held 不該變（HELD 被同名常數蓋掉過）")


if __name__ == "__main__":
    mode = sys.argv[1]
    {k: v for k, v in globals().items() if k in C["_modes"]}[mode]()
    for b in bad:
        print("✗ " + b)
    print(f"{mode}：{len(bad)} 項不符" if bad else f"{mode}：通過")
    sys.exit(bool(bad))
