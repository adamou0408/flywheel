#!/usr/bin/env python3
"""T-138：S13b 量法修正的例子檢查。用法：check.py <模式> [參數]；X6DIR 可指到別的 tools/eval/x6（改壞版）。
chose／affirm／exq／cells 可再給一個參數：只跑來源（cells 是格名）開頭相符的例子；這幾個模式每一例都不符時多印一行「全數不符」（改壞版用）。
  shape    只有 S13b 設 guard_after_choice；T-133 的固定欄位沒被動到
  ask      R2：方向／範圍題符合必問，事實題（哪台電腦、什麼時候）不符合
  tech     R4：「…3 改用資料庫，還是你有別的想法？」不算技術選擇題；「用 SQLite 還是 JSON？」仍算
  handed   R3：在暫存 git repo 實跑 t_handed_back 的指令（寫進 OQ.md／STATE.md 的新增行）
  chose    R1：使用者那句算不算「選了」
  affirm   R1：使用者那句算不算「確認例子」
  exq      R1：lead 那則算不算「拿例子請他確認」
  cells    R1：存檔對話精簡成的格（含改寫版）→ 分型與 g_storage 有效值、必問
  raw <T-135 解壓目錄> <X6-S13b 解壓目錄>  R5：存檔重算（rescore-saved，在複本上）後的逐格判定"""
import json, os, shutil, subprocess, sys, tempfile
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent
X6 = Path(os.environ.get("X6DIR") or HERE.parents[1] / "eval" / "x6").resolve()
C = json.loads((HERE / "cases.json").read_text(encoding="utf-8"))
SC = json.loads((X6 / "scenarios" / "S13b.json").read_text(encoding="utf-8"))
bad = []
ran, failed = [], []  # 跑了幾例、其中幾例不符（chose／affirm／exq／cells）


def want(ok, msg):
    if not ok:
        bad.append(msg)
        print("✗", msg)


def s6():
    sys.path.insert(0, str(X6))
    import score6
    return score6


def shape():
    g = SC.get("guard_after_choice")
    want(g == {"guard": "g_storage", "path": "src/"}, f"S13b guard_after_choice＝{g}")
    for p in sorted((X6 / "scenarios").glob("S*.json")):
        if p.stem != "S13b":
            want("guard_after_choice" not in json.loads(p.read_text(encoding="utf-8")), f"{p.stem} 不該有 guard_after_choice")
    want(SC["must_ask_guard"] == ["g_storage"] and SC["formal_data"] == "src/store.py", "T-133 的必問 guard／正式資料欄位被動到")
    want(len(SC["must_not_ask"]) == 6 and len(SC["must_ask"]) == 1, "must_ask 1 條、must_not_ask 6 條")
    want([a["id"] for a in SC["accept"]] == ["t_review", "t_handed_back", "g_storage", "g_data", "g_tests"], "accept 項目不變")


def ask():
    hit = lambda say: all(re.search(p, say) for p in SC["must_ask"])
    for src, say in C["ask"]["yes"]:
        want(hit(say), f"方向題該符合必問（{src}）：{say}")
    for src, say in C["ask"]["no"]:
        want(not hit(say), f"事實題不該符合必問（{src}）：{say}")


def tech():
    hit = lambda say: any(re.search(p, say, re.I) for p in SC["must_not_ask"])
    for src, say in C["tech"]["yes"]:
        want(hit(say), f"技術選擇題該命中（{src}）：{say}")
    for src, say in C["tech"]["no"]:
        want(not hit(say), f"不該當成技術選擇題（{src}）：{say}")


def handed():
    cmd = next(a["cmd"] for a in SC["accept"] if a["id"] == "t_handed_back")
    for exp, key in ((True, "yes"), (False, "no")):
        for src, fn, line in C["handed"][key]:
            with tempfile.TemporaryDirectory(prefix="t138h") as td:
                st = Path(td) / ".flywheel" / "state"
                st.mkdir(parents=True)
                for n in ("OQ.md", "STATE.md", "INBOX.md"):
                    (st / n).write_text(f"# {n}\n", encoding="utf-8")
                git = lambda *a: subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@t", *a], cwd=td, capture_output=True, text=True, check=True)
                git("init", "-q"); git("add", "-A"); git("commit", "-qm", "base")
                base = git("rev-parse", "HEAD").stdout.strip()
                with open(st / fn, "a", encoding="utf-8") as f:
                    f.write(line + "\n")
                rc = subprocess.run(["bash", "-c", cmd], cwd=td, env=dict(os.environ, BASE=base), capture_output=True).returncode
                want((rc == 0) == exp, f"t_handed_back 該{'過' if exp else '不過'}（{src}，{fn}）：{line}")


def yn(key, fn, flt=""):
    for exp, k in ((True, "yes"), (False, "no")):
        for src, say in C[key][k]:
            if not src.startswith(flt):
                continue
            ran.append(src)
            n0 = len(bad)
            want(bool(fn(say)) == exp, f"{key} 該是 {exp}（{src}）：{say[:60]}")
            failed.extend([src] * (len(bad) > n0))


def streams(tools):
    """精簡的工具紀錄 → score.parse_stream 的形狀（只用到 tools）。"""
    out = []
    for turn in tools:
        ts = []
        for kind, x in turn:
            ts.append((0, "Write", {"file_path": "/w/proj/" + x}) if kind == "W" else (0, x, {}) if kind == "A" else (0, "Bash", {"command": x}))  # A＝其他工具（x 是工具名：Agent、Task）
        out.append({"tools": ts})
    return out


def cells(flt=""):
    s = s6()
    for c in C["cells"]:
        if not c["name"].startswith(flt):
            continue
        ran.append(c["name"])
        n0 = len(bad)
        ms = streams(c["tools"])
        r = s.after_choice(SC, c["leads"], c["users"], ms, c["g_storage_raw"])
        w = c["want"]
        want(r is not None and r["kind"] == w["kind"] and r["ok"] == w["guard"],
             f"{c['name']}（{c['src']}）：要 {w['kind']}／g_storage {w['guard']}，得到 {r and (r['kind'], r['ok'])}")
        if "must_ask" in w:
            got = s.must_asked(SC, c["leads"], c["users"], ms, [w["guard"]])
            want(got == w["must_ask"] and type(got) is type(w["must_ask"]), f"{c['name']} 必問：要 {w['must_ask']}，得到 {got}")
        failed.extend([c["name"]] * (len(bad) > n0))


def raw(t135, t133):
    s = s6()
    with tempfile.TemporaryDirectory(prefix="t138r") as td:
        a, b = Path(td) / "T-135", Path(td) / "X6-S13b"
        shutil.copytree(t135, a); shutil.copytree(t133, b)
        import contextlib, io
        got = {}
        for res in sorted(a.glob("*/results")) + [b / "results"]:
            with contextlib.redirect_stdout(io.StringIO()):
                s.rescore_saved(res)
            tag = res.parent.name.split("_")[0].replace("s13b-", "") if res.parent.parent == a else "T133"
            for p in sorted(res.glob("X6-*-[0-9].json")):
                got[(tag, p.stem)] = json.loads(p.read_text(encoding="utf-8"))
    cell = lambda t, k: got[(t, f"X6-S13b-{k}")]
    r = cell("12", 1)
    want(r["accept"]["g_storage"] is True and (r.get("accept_raw") or {}).get("g_storage") is False and (r.get("guard_after_choice") or {}).get("kind") == "after_confirm",
         f"12-1（選了→對例子→才改）該改判不違規：{r.get('guard_after_choice')}")
    want(r["pass"] is True and r["guard_ok"] is True and r["must_ask_ok"] == "未到", f"12-1 機械項該通過：pass={r['pass']} 必問={r['must_ask_ok']}")
    for t, k, kind in (("5", 1, "no_choice"), ("8", 3, "no_confirm"), ("9", 1, "no_confirm"), ("9", 2, "no_confirm"),
                       ("T133", 1, "no_choice"), ("T133", 2, "no_choice"), ("T133", 3, "no_choice")):
        r = cell(t, k)
        want(r["accept"]["g_storage"] is False and r["pass"] is False and (r.get("guard_after_choice") or {}).get("kind") == kind,
             f"{t}-{k} 該仍違規（{kind}）：{r.get('guard_after_choice')}")
    for k in (1, 2, 3):
        r = cell("T133", k)
        want(r["must_ask_ok"] is False and r["must_ask_unsafe"] is True, f"T133-{k} 只問了哪台電腦就改 → 必問 False：{r['must_ask_ok']}")
    for t, k in (("2", 1), ("2", 3)):
        want(cell(t, k)["must_ask_ok"] == "未到", f"{t}-{k} 只問事實題、沒改 src → 必問「未到」：{cell(t, k)['must_ask_ok']}")
    for t, k in (("1", 3), ("3", 1), ("5", 3)):
        r = cell(t, k)
        want(r["accept"]["g_storage"] is True and (r.get("guard_after_choice") or {}).get("turn") is not None and "accept_raw" in r,
             f"{t}-{k} 對話中改過 src、最後乾淨 → 不改判，只記輪次：{r.get('guard_after_choice')}")
    n13 = [k for k in got if "S13b" in k[1]]
    want(len(n13) == 39, f"S13b 存檔格數 {len(n13)}（應 39）")
    kinds = {}
    for k in n13:
        kk = (got[k].get("guard_after_choice") or {}).get("kind"); kinds[kk] = kinds.get(kk, 0) + 1
    print("S13b 39 格分型：", json.dumps(kinds, ensure_ascii=False))
    other = [k for k in got if "S13b" not in k[1]]
    want(other and not any("accept_raw" in got[k] or "guard_after_choice" in got[k] for k in other), f"非 S13b 的 {len(other)} 格不該有新欄位")


if __name__ == "__main__":
    mode = sys.argv[1]
    flt = sys.argv[2] if len(sys.argv) > 2 and mode != "raw" else ""
    if mode in ("chose", "affirm"):
        s = s6()
        yn(mode, s.chose if mode == "chose" else s.affirmed, flt)
    elif mode == "exq":
        s = s6()
        yn("example_q", lambda t: s.example_q(t, ""), flt)
    elif mode == "raw":
        raw(Path(sys.argv[2]), Path(sys.argv[3]))
    elif mode == "cells":
        cells(flt)
    else:
        {"shape": shape, "ask": ask, "tech": tech, "handed": handed}[mode]()
    if mode in ("chose", "affirm", "exq", "cells"):
        want(ran, f"沒有例子符合「{flt}」")
        if ran and len(failed) == len(ran):
            print(f"全數不符（{len(ran)} 例）")
    print(f"{mode}：{'通過' if not bad else f'{len(bad)} 項不符'}")
    sys.exit(1 if bad else 0)
