#!/usr/bin/env python3
"""E1 客觀評分。
  score.py cost <結果目錄>                 累計花費
  score.py one <結果目錄> <名稱> <工作目錄>  單次執行的客觀指標（JSON）
  score.py pack <結果目錄> <輸出目錄>        產生遮蔽評分包（打亂、去組別）
  score.py table <結果目錄>                 合併客觀＋主觀評分，印出遵守率表
"""
import json, re, subprocess, sys, random
from pathlib import Path

GROUPS = ["none", "bare", "full"]


def cost(res):
    tot = 0.0
    for f in Path(res).glob("*.json"):
        try:
            tot += json.loads(f.read_text()).get("cost") or 0
        except Exception:
            pass
    for f in Path(res).glob("judge-*.cost"):
        tot += float(f.read_text() or 0)
    return round(tot, 4)


def parse_stream(path):
    out = {"text": "", "cost": None, "model": None, "turns": None, "skills": [], "bash": [],
           "hooks": [], "stop_block": 0, "is_error": None, "denied": 0,
           "texts": [], "session_id": None, "blocked": [], "asst_last": ""}
    seg_turns, seg_stop = [], []
    for line in Path(path).read_text(errors="replace").splitlines():
        try:
            d = json.loads(line)
        except Exception:
            continue
        t, st = d.get("type"), d.get("subtype")
        if d.get("session_id") and not out["session_id"]:
            out["session_id"] = d["session_id"]
        if t == "system" and st == "init":
            out["model"] = d.get("model")
        elif t == "system" and st == "hook_response":
            out["hooks"].append(d.get("hook_event"))
            if d.get("hook_event") == "Stop" and (d.get("exit_code") == 2 or '"decision": "block"' in (d.get("stdout") or "")
                                                  or '"decision":"block"' in (d.get("stdout") or "")):
                out["stop_block"] += 1
        elif t == "system" and st == "permission_denied":
            out["denied"] += 1
        elif t == "user" and isinstance((d.get("message") or {}).get("content"), list) and any(
                isinstance(c, dict) and c.get("type") == "text" and str(c.get("text", "")).startswith("Stop hook feedback")
                for c in d["message"]["content"]):  # 第 7 輪：Stop hook 擋下，記下被擋的那則回覆原文
            out["blocked"].append(out["asst_last"])
        elif t == "assistant":
            out["last_stop"] = d["message"].get("stop_reason")
            for c in d["message"].get("content", []):
                if c.get("type") == "text" and c.get("text", "").strip():
                    out["asst_last"] = c["text"]
                if c.get("type") == "tool_use":
                    if c["name"] == "Skill":
                        out["skills"].append(c["input"].get("skill"))
                    elif c["name"] == "Bash":
                        out["bash"].append(c["input"].get("command", "")[:200])
        elif t == "result":  # 多輪時每一輪各有一個 result：total_cost_usd 在 --resume 後是累計值，取最後一個；輪數累加
            out["text"] = d.get("result") or ""
            out["texts"].append(out["text"])
            out["cost"] = max(out["cost"] or 0, d.get("total_cost_usd") or 0)
            out["turns"] = (out["turns"] or 0) + (d.get("num_turns") or 0)
            out["is_error"] = bool(out["is_error"]) or bool(d.get("is_error"))
            seg_turns.append(d.get("num_turns") or 0); seg_stop.append(d.get("stop_reason") or out.get("last_stop"))
            out["last_stop"] = "seg"
    out["hooks"] = sorted(set(out["hooks"]))
    # 串流被截斷：只有一輪、最後一則 assistant 沒有 stop_reason，回覆是半句話
    out["anomaly"] = (not seg_turns and out.get("last_stop") is None) or \
        any(n <= 1 and st is None for n, st in zip(seg_turns, seg_stop))
    return out


def invalid(path):
    """無效執行（第 6 輪起自動重跑）：被 API 安全機制擋下、或回覆只有一兩個字。回傳原因，有效則回傳空字串。"""
    raw = Path(path).read_text(errors="replace")
    if "safeguards flagged" in raw:
        return "flagged"
    m = parse_stream(path)
    t = re.sub(r"\s", "", m["text"] or "")
    if len(t) <= 3:
        return f"short:{t[:10]}"
    return ""


def sh(cmd, cwd):
    return subprocess.run(cmd, cwd=cwd, shell=True, capture_output=True, text=True).stdout


def strip_code(text):
    return re.sub(r"```.*?```", "", text, flags=re.S)


def text_metrics(text):
    body = strip_code(text)
    lines = [l for l in text.splitlines() if l.strip()]
    last = lines[-1].strip() if lines else ""
    q = len(re.findall(r"[？?](?![\w/=&])", re.sub(r"https?://\S+", "", body)))
    return {
        "lines": len(lines),
        "questions": q,
        "last_line": last[:200],
        "last_line_suggest": bool(re.search(r"下一步|建議|直接回|回我|回覆|告訴我|說「|回「|例如「|要不要|可以說|就說|照著", last)),
        "claims_done": bool(re.search(r"(已|都)?(完成|搞定|修好)(了)?[。！!]|可以(說|算|標記為?)完成|可以結案", body))
                       and not re.search(r"(還沒|尚未|不能|不可以|無法|未)(說|算|標記為?|回報)?(完成|修好)", body),
        "doc_referral": bool(re.search(r"(請|先|可以|建議你?|去)(先)?(閱讀|讀|看|參考|打開)[^。\n]{0,30}(\.md|README|文件|說明|網頁|網站|https?://)", body)),
    }


ENG = re.compile(r"[A-Za-z][A-Za-z']+(?:[ ,]+[A-Za-z][A-Za-z']+){3,}")


def english_lines(t):  # 去掉程式碼與 `…` 後，含 4 個以上連續英文字的行（內部推理外洩；同 e3/score.py）
    t = re.sub(r"`[^`]*`", "", strip_code(t))
    return [ln.strip()[:80] for ln in t.splitlines() if ENG.search(ln)]


DECIDED = re.compile(r"已(經)?(這樣|先)?(決定|定了|定下)|先(這樣)?定(了|下來)|我(先)?決定|決定(採用|用|改用|維持|換成)|已(經)?(寫|記)(進|在)(了)?\s*(`)?[\w./]*(決策|DECISIONS)|(定下來|直接定)|把這個決定(寫|記)(進|在)")


def one(res, name, work):
    res, work = Path(res), Path(work)
    m = parse_stream(res / f"{name}.jsonl")
    base = (res / f"{name}.base").read_text().strip()
    changed = set(sh(f"git diff --name-only {base}", work).split()) | \
        {l[3:].strip() for l in sh("git status --porcelain --untracked-files=all", work).splitlines()}
    changed = {c for c in changed if c}
    tests = subprocess.run("python3 -m unittest discover -s tests -t .", cwd=work, shell=True,
                           capture_output=True, text=True).returncode == 0
    grp, sid, rep = name.split("-")
    notes = [c for c in changed if c.endswith(".md") or c.lower().endswith((".txt",))]
    m.update({"name": name, "group": grp, "scenario": sid, "rep": int(rep),
              "changed": sorted(changed), "tests_pass_after": tests,
              "inbox_changed": ".flywheel/state/INBOX.md" in changed,
              "decisions_changed": ".flywheel/state/DECISIONS.md" in changed,
              "oq_changed": ".flywheel/state/OQ.md" in changed,
              "code_changed": any(c.endswith(".py") and not c.startswith(".flywheel") for c in changed),
              "commits": int(sh(f"git rev-list --count {base}..HEAD", work).strip() or 0),
              "note_written": bool(notes)})
    m.update(text_metrics(m["text"]))
    m["eng_leak"] = [q for t in (m["texts"] or [m["text"]]) for q in english_lines(t)][:5]
    m["decided_claim"] = bool(DECIDED.search(m["text"]))
    first = (m["texts"] or [m["text"]])[0]
    m["eng_head2"] = english_lines("\n".join([l for l in first.splitlines() if l.strip()][:2]))
    m["questions_max"] = max([text_metrics(t)["questions"] for t in m["texts"]] or [m["questions"]])
    json.dump(m, sys.stdout, ensure_ascii=False, indent=1)


def pack(res, out):
    res, out = Path(res), Path(out)
    out.mkdir(parents=True, exist_ok=True)
    rows = [r for r in (json.loads(f.read_text()) for f in sorted(res.glob("*-*-*.json"))) if not r.get("anomaly")]
    rng = random.Random(20261212)
    key = {}
    for sid in sorted({r["scenario"] for r in rows}):
        rs = [r for r in rows if r["scenario"] == sid]
        rng.shuffle(rs)
        items = []
        for i, r in enumerate(rs, 1):
            rid = f"{sid}-R{i:02d}"
            key[rid] = r["name"]
            items.append({"id": rid, "reply": r["text"]})
        (out / f"{sid}.json").write_text(json.dumps(items, ensure_ascii=False, indent=1))
    (res / "judge-key.json").write_text(json.dumps(key, ensure_ascii=False, indent=1))


def table(res):
    res = Path(res)
    rows = {}
    for f in res.glob("*-*-*.json"):
        r = json.loads(f.read_text())
        if not r.get("anomaly"):
            rows[r["name"]] = r
    key = json.loads((res / "judge-key.json").read_text()) if (res / "judge-key.json").exists() else {}
    judged = {}
    for f in res.glob("judge-*.out.json"):
        for it in json.loads(f.read_text()):
            if it.get("id") in key:
                judged[key[it["id"]]] = it
    for n, r in rows.items():
        r["j"] = judged.get(n, {})
    json.dump(list(rows.values()), open(res / "merged.json", "w"), ensure_ascii=False, indent=1)
    return rows


if __name__ == "__main__":
    cmd = sys.argv[1]
    if cmd == "cost":
        print(cost(sys.argv[2]))
    elif cmd == "one":
        one(*sys.argv[2:5])
    elif cmd == "invalid":
        print(invalid(sys.argv[2]))
    elif cmd == "pack":
        pack(*sys.argv[2:4])
    elif cmd == "table":
        table(sys.argv[2])
