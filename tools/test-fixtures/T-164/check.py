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
rows = [{"type": "user"}] if os.environ.get("FAKE_NOSNAP") else [{"type": "attachment", "attachment": {"type": "session_context", "context": {"userEmail": f"The user's email address is {mail}."} if mail else {}}}]
with open(d / f"{os.getpid()}.jsonl", "a") as f:
    f.write("".join(json.dumps(r) + "\n" for r in rows))
seen = json.dumps({"mail": mail, "home": str(home), "env": [k for k in os.environ if "EMAIL" in k], "base": os.environ.get("PYTHONUSERBASE")})
if "--system-prompt" in a:
    print(json.dumps({"result": "好 " + seen, "total_cost_usd": 0}))
else:
    print(json.dumps({"type": "system", "subtype": "init", "session_id": "s1"}))
    if not os.environ.get("FAKE_DIE"):
        print(json.dumps({"type": "result", "subtype": "success", "result": seen, "session_id": "s1", "total_cost_usd": 0}))
"""


def stage(td):
    """假的執行帳號：HOME 裡有登入資訊與憑證，PATH 前面是假的 claude。回傳環境變數。"""
    home, binp = td / "realhome", td / "bin"
    (home / ".claude").mkdir(parents=True); binp.mkdir()
    (home / ".claude.json").write_text(json.dumps({"oauthAccount": {"emailAddress": MAIL, "accountUuid": UUID}}))
    (home / ".claude" / ".credentials.json").write_text(json.dumps({"claudeAiOauth": {"accessToken": "fake-token-for-test"}}))
    (home / ".gitconfig").write_text("[user]\n\temail = noreply@anthropic.com\n")
    (binp / "claude").write_text(FAKE); (binp / "claude").chmod(0o755)
    e = {k: v for k, v in os.environ.items() if "EMAIL" not in k.upper() and k not in ("CLAUDE_CONFIG_DIR", "PYTHONUSERBASE")}
    return dict(e, HOME=str(home), PATH=f"{binp}:{os.environ['PATH']}", GIT_AUTHOR_EMAIL=MAIL)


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
        want(str(rdir / "home") in lead and str(rdir / "home") in sim and str(jdir / "home") in jud, "a5 沒有各用自己的 HOME")
        want("realhome/.local" in lead, "a6 使用者資料夾的套件路徑沒帶過去")
        cred = rdir / "home" / ".claude" / ".credentials.json"
        want(cred.is_symlink(), "a7 憑證沒有用連結接上（不能複製，也不能漏）")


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


if __name__ == "__main__":
    mode = sys.argv[1]
    {k: v for k, v in globals().items() if k in C["_modes"]}[mode]()
    for b in bad:
        print("✗ " + b)
    print(f"{mode}：{len(bad)} 項不符" if bad else f"{mode}：通過")
    sys.exit(bool(bad))
