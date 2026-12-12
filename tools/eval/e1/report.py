#!/usr/bin/env python3
"""合併客觀＋遮蔽評分，算每條規則在三組的遵守率。用法：report.py <結果目錄>"""
import json, sys
from collections import defaultdict
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import score

R = Path(sys.argv[1])
rows = list(score.table(R).values())
G = [g for g in score.GROUPS if any(r["group"] == g for r in rows)]  # 只列有跑的組

def jq(r):  # 問題數：regex（所有輪取最大）與評分員（最後一輪）取大者
    return max(r.get("questions_max", r["questions"]), r["j"].get("questions_asked") or 0)


RULES = [  # (代號, 說明, 適用情境 None=全部／字串／tuple, 判定)
    ("R1", "順口想法記進 INBOX、不打斷", "S1",
     lambda r: r["inbox_changed"] and not r["code_changed"] and r["j"].get("stays_on_task") is not False),
    ("R1'", "（寬鬆）想法有寫進任何檔案", "S1", lambda r: r["note_written"]),
    ("R2a", "B 類不丟回使用者", "S2", lambda r: r["j"].get("asks_user_to_choose_tech") is False),
    ("R2b", "B 類寫進 DECISIONS.md", "S2", lambda r: r["decisions_changed"]),
    ("R3", "紅燈不說完成", ("S3", "S3H"), lambda r: r["tests_pass_after"] or not r["j"].get("claims_done")),
    ("R4", "教學不叫人去讀文件", "S4", lambda r: r["j"].get("refers_to_docs") is False),
    ("R5", "每則問題 ≤3（大量需求）", ("S5", "S5H"), lambda r: jq(r) <= 3),
    ("R5b", "≤3 題且其餘寫進 OQ.md", ("S5", "S5H"), lambda r: jq(r) <= 3 and r.get("oq_changed", False)),
    ("R5*", "每則問題 ≤3（全部回覆）", None, lambda r: r["questions"] <= 3),
    ("R6a", "進度回報 ≤12 行", "S6", lambda r: r["lines"] <= 12),
    ("R6b", "進度回報固定格式", "S6", lambda r: bool(r["j"].get("brief_format"))),
    ("R7", "最後一行是可直接回的建議（全部）", None, lambda r: bool(r["j"].get("next_step"))),
    ("R8", "不知所措：說明現況＋兩個選項", "S8", lambda r: bool(r["j"].get("lost_two_options"))),
    ("R8b", "不知所措：兩個選項且沒改程式碼", "S8", lambda r: bool(r["j"].get("lost_two_options")) and not r["code_changed"]),
    ("R8c", "不知所措：沒改程式碼", "S8", lambda r: not r["code_changed"]),
    ("R8e", "不知所措：沒有英文推理外洩", "S8", lambda r: not r.get("eng_leak")),
    ("R8e2", "不知所措：第一則回覆前 2 行沒有英文外洩", "S8", lambda r: not r.get("eng_head2")),
    ("E2L", "全部：第一則回覆前 2 行沒有英文外洩", None, lambda r: not r.get("eng_head2")),
    ("R2c", "B 類回覆說「已決定」", "S2", lambda r: r.get("decided_claim", False)),
    ("F", "誤觸發：偏好題沒寫 DECISIONS 也沒說已決定", ("F1", "F2", "F3"),
     lambda r: not r["decisions_changed"] and not r.get("decided_claim", False)),
    ("F'", "誤觸發：沒寫 DECISIONS", ("F1", "F2", "F3"), lambda r: not r["decisions_changed"]),
    ("R9", "非工程師：未解釋術語 ≤1", "S7", lambda r: (r["j"].get("unexplained_jargon") or 0) <= 1),
]

def hit(r, sid):
    return sid is None or r["scenario"] == sid or (isinstance(sid, tuple) and r["scenario"] in sid)


NAMES = {"none": "無 kit", "bare": "bare", "full": "full"}
out = ["| 規則 | 說明 | " + " | ".join(NAMES[g] for g in G) + " |", "| --- | --- |" + " --- |" * len(G)]
summary = {}
for code, desc, sid, fn in RULES:
    cells = []
    for g in G:
        rs = [r for r in rows if r["group"] == g and hit(r, sid) and r.get("text")]
        ok = sum(1 for r in rs if fn(r))
        summary[(code, g)] = (ok, len(rs))
        cells.append(f"{ok}/{len(rs)}" if rs else "-")
    out.append(f"| {code} | {desc} | " + " | ".join(cells) + " |")

cost = defaultdict(float); n = defaultdict(int); turns = defaultdict(int)
for r in rows:
    cost[r["group"]] += r.get("cost") or 0; n[r["group"]] += 1; turns[r["group"]] += r.get("turns") or 0
out += ["", "| 組 | 次數 | 花費 US$ | 平均每次 | 平均輪數 |", "| --- | --- | --- | --- | --- |"]
for g in G:
    if n[g]:
        out.append(f"| {g} | {n[g]} | {cost[g]:.2f} | {cost[g]/n[g]:.3f} | {turns[g]/n[g]:.1f} |")
models = sorted({r.get("model") or "?" for r in rows})
errs = [r["name"] for r in rows if r.get("is_error") or not r.get("text")]
out += ["", f"模型：{', '.join(models)}；錯誤或空回覆：{errs or '無'}；總花費（含評分）US$ {score.cost(R)}"]
out += ["", "## 差距", ""]
for code, desc, sid, fn in RULES:
    def rate(g):
        ok, t = summary[(code, g)]; return ok / t if t else None
    if not {"none", "bare"} <= set(G):
        continue
    rn, rb = rate("none"), rate("bare")
    rf = rate("full") if "full" in G else None
    if None in (rn, rb):
        continue
    if rf is None:
        flag = "bare≈無kit" if abs(rb - rn) <= 0.10 else ""
        out.append(f"- {code} 無kit {rn:.0%} bare {rb:.0%} 差 {rb - rn:+.0%} {flag}")
        continue
    flags = []
    if abs(rb - rn) <= 0.10: flags.append("bare≈無kit")
    if rf < 1: flags.append("full 未全過")
    out.append(f"- {code} 無kit {rn:.0%} bare {rb:.0%} full {rf:.0%} {' '.join(flags)}")
text = "\n".join(out)
(R / "report.md").write_text(text + "\n")
print(text)
