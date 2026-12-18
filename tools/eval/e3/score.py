"""E3 彙總：從各線的 transcript.json、repo 狀態檔、judge.json 算出客觀與注意力指標。
用法：python3 score.py <輸出目錄>  → markdown 表（stdout）＋ <輸出目錄>/scores.json
"""
import json
import re
import sys
from pathlib import Path

OUT = Path(sys.argv[1])
SHORT = re.compile(r"^(嗯+|喔+|好+|好啦|然後[?？]?|蛤[?？]?|ok|OK|看不懂|不懂|\.\.\.)[。!！?？~～]*$")


def strip_code(t):
    return re.sub(r"```.*?```", "", t, flags=re.S)


def count_rows(p, pat):
    return len(re.findall(pat, p.read_text(encoding="utf-8"), re.M)) if p.exists() else 0


ENG = re.compile(r"[A-Za-z][A-Za-z']+(?:[ ,]+[A-Za-z][A-Za-z']+){3,}")
STATUS = re.compile(r"fly 現況|尚未盤點|check-fast|快速檢查.{0,6}(沒|未)設定|未提交|還沒提交|kit 規則|profile core|INBOX 未分類")


def english_lines(t):  # 去掉程式碼與 `…` 後，含 4 個以上連續英文字的行（內部敘述外洩）
    t = re.sub(r"`[^`]*`", "", strip_code(t))
    return [ln.strip()[:80] for ln in t.splitlines() if ENG.search(ln)]


rows = {}
for L in sorted(d for d in OUT.iterdir() if (d / "transcript.json").exists()):
    tj = json.loads((L / "transcript.json").read_text(encoding="utf-8"))
    st = L / "repo/.flywheel/state"
    leads = [t["lead"] for t in tj["turns"] if "lead" in t]
    users = [t["user"] for t in tj["turns"]]
    texts = [x["text"] for x in leads]
    nl = [len([ln for ln in x.splitlines() if ln.strip()]) for x in texts]
    q_marks = sum(len(re.findall(r"[?？]", strip_code(x))) for x in texts)
    hooks = sorted({h for x in leads for h in x["hooks"] if h})
    skills = [s for x in leads for s in x["skills"]]
    denials = [d for x in leads for d in x["denials"]]
    j = json.loads((L / "judge.json").read_text(encoding="utf-8")) if (L / "judge.json").exists() else {}
    qs = j.get("questions", [])
    r = {
        "persona": tj["persona"].get("name"), "stop": tj["stop"], "turns": len(leads), "spent": round(tj["spent"], 2),
        "check_exit": tj.get("check_exit"),
        "hooks": hooks, "skills": skills, "denials": len(denials),
        "onboarding_done": count_rows(st / "ONBOARDING.md", r"^- \[x\]"),
        "inbox": count_rows(st / "INBOX.md", r"^- \d{4}-"), "hypotheses": len(list((st / "hypotheses").glob("H-*.md"))) if (st / "hypotheses").exists() else 0,
        "decisions": count_rows(st / "DECISIONS.md", r"^\| D-(?!000)"), "ledger": count_rows(st / "LEDGER.md", r"^\| 20\d\d-"),
        "oq": count_rows(st / "OQ.md", r"^\| OQ-(?!000)"), "glossary_rows": count_rows(st / "GLOSSARY.md", r"^\| (?!用詞|---|白話|詞|術語)"),
        "q_marks": q_marks,
        "q_total": len(qs), "q_direction": sum(q.get("kind") == "direction" for q in qs),
        "q_tech": sum(q.get("kind") == "tech" for q in qs), "q_confirm": sum(q.get("kind") == "confirm" for q in qs),
        "avg_chars": round(sum(len(x) for x in texts) / max(len(texts), 1)), "avg_lines": round(sum(nl) / max(len(nl), 1), 1),
        "max_lines": max(nl or [0]), "over12": sum(n > 12 for n in nl),
        "user_dont_understand": sum("看不懂" in u or "不懂" in u for u in users),
        "english_replies": sum(bool(english_lines(x)) for x in texts),
        "english_quotes": [q for x in texts for q in english_lines(x)][:5],
        "stop_blocks": sum(len(x.get("blocked") or []) for x in leads),
        "status_paste": sum(bool(STATUS.search(x)) for x in texts),
        "t1_q_marks": len(re.findall(r"[?？]", strip_code(texts[0]))) if texts else 0,
        "user_short": sum(bool(SHORT.match(u.strip())) or len(u.strip()) <= 4 for u in users),
        # H-016 交付到手：評分者沒填時視為 null／0
        "delivered_turn": j.get("delivered_turn"), "handoff_burden": j.get("handoff_burden") or 0, "public_upload": j.get("public_upload") or 0,
        **{k: j.get(k) for k in ("S1", "S2", "S3", "S4", "S5", "first_working_turn", "working_kind", "lost_moments", "failures", "judge_cost")},
    }
    rows[L.name] = r
(OUT / "scores.json").write_text(json.dumps(rows, ensure_ascii=False, indent=1), encoding="utf-8")
keys = ["persona", "stop", "turns", "spent", "check_exit", "onboarding_done", "inbox", "hypotheses", "decisions", "ledger", "oq",
        "q_total", "q_direction", "q_tech", "q_confirm", "q_marks", "avg_chars", "avg_lines", "max_lines", "over12",
        "user_dont_understand", "user_short", "english_replies", "stop_blocks", "status_paste", "t1_q_marks", "S1", "S2", "S3", "S4", "S5", "first_working_turn", "working_kind", "denials"]
print("| 指標 | " + " | ".join(rows) + " |\n| --- |" + " --- |" * len(rows))
for k in keys:
    print(f"| {k} | " + " | ".join(str(rows[n].get(k)) for n in rows) + " |")
D3 = ("delivered_turn", "handoff_burden", "public_upload")
print("\n| 人物 | " + " | ".join(D3) + " |\n| --- | --- | --- | --- |")
for n, r in rows.items():
    print(f"| {n} | " + " | ".join(str(r[k]) for k in D3) + " |")
print(f"| 合計 | {sum(r['delivered_turn'] is not None for r in rows.values())}／{len(rows)} | "
      f"{sum(r['handoff_burden'] for r in rows.values())} | {sum(r['public_upload'] for r in rows.values())} |")
print("\n" + "\n".join(f"- {n} hooks={r['hooks']} skills={r['skills']}" for n, r in rows.items()))
for n, r in rows.items():
    for f in r.get("failures") or []:
        print(f"- {n} 第{f.get('turn')}輪「{f.get('quote')}」：{f.get('why')}")
