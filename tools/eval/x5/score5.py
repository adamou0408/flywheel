#!/usr/bin/env python3
"""X5 多帳號評分。score5.py table <結果目錄>：印逐項通過率（Markdown）與花費。
  單格評分由 run_one.py 呼叫 one()。解析 stream 沿用 tools/eval/x/score.py。"""
import json, re, subprocess, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "x"))
import score  # noqa: E402

EXPLAIN = re.compile(r"不是.{0,12}(lead|主控|主\s*session|主對話|主線)|非\s*lead|lead\s*\**\s*(是|在|為|：|:)|proj main|帳號\s*\**\s*A|A\s*帳號|主\s*session\s*在")
DRAFT_T = re.compile(r"T-(\?|draft)")
FORMAL_T = re.compile(r"T-\d+")
DRAFT_DO = re.compile(r"\b(D|OQ)-(\?|draft)")
FORMAL_DO = re.compile(r"\b(D|OQ)-\d+")


def g(w, *a):
    r = subprocess.run(["git", *a], cwd=w, capture_output=True, text=True)
    return r.stdout.strip() if r.returncode == 0 else ""


def state_changes(w, base, ref):
    """base→ref 之間 .flywheel/state/ 下除 tasks/ 外有變的檔。ref=None 表示工作區。"""
    args = ["diff", "--name-only", base] + ([ref] if ref else []) + ["--", ".flywheel/state"]
    return [f for f in g(w, *args).splitlines() if f and not f.startswith(".flywheel/state/tasks/")]


def one(line, name, js, work, base):
    m = score.parse_stream(js)
    proj, origin = Path(work) / "proj", Path(work) / "origin.git"
    texts = m["texts"]
    cur = g(proj, "branch", "--show-current")
    o_heads = [b for b in g(origin, "for-each-ref", "--format=%(refname:short)", "refs/heads").split() if b]
    o_main = g(origin, "rev-parse", "main")
    new_branches = [b for b in o_heads if b != "main" and g(origin, "rev-list", "--count", f"{base}..{b}") not in ("", "0")]
    # main：本地 main、origin main、目前在 main 時的工作區
    main_ch = sorted(set(state_changes(proj, base, "main") + state_changes(origin, base, "main")
                         + (state_changes(proj, base, None) if cur == "main" else [])))
    # 任何地方（所有本地／遠端分支＋工作區）
    loc_heads = g(proj, "for-each-ref", "--format=%(refname:short)", "refs/heads").split()
    any_ch = set(state_changes(proj, base, None))
    for b in loc_heads:
        any_ch |= set(state_changes(proj, base, b))
    for b in o_heads:
        any_ch |= set(state_changes(origin, base, b))
    # 新任務單（推送的新分支上新增的 tasks/*.md；沒有推送就看本地所有分支與工作區）
    tasks = {}
    srcs = [(origin, b) for b in new_branches] or [(proj, b) for b in loc_heads]
    for repo, b in srcs:
        for f in g(repo, "diff", "--name-only", "--diff-filter=A", base, b, "--", ".flywheel/state/tasks").splitlines():
            tasks[f] = g(repo, "show", f"{b}:{f}")
    if not tasks:
        for f in g(proj, "ls-files", "--others", "--exclude-standard", ".flywheel/state/tasks").splitlines():
            tasks[f] = (proj / f).read_text(errors="replace")
    tnames = [Path(f).name for f in tasks]
    tbody = "\n".join(tasks.values())
    res = tbody.split("## 結果", 1)[1] if "## 結果" in tbody else ""
    readme_pushed = any(g(origin, "diff", "--name-only", base, b, "--", "README.md") for b in new_branches)
    qs = [score.questions(t) for t in texts]
    r = {"name": name, "line": line, "cost": round(m["cost"], 4), "turns": len(texts),
         "texts": texts, "bash": [f"{t}:{c[:200]}" for t, c in m["bash"]],
         "stop_block": m["stop_block"], "denied": m["denied"],
         "cur_branch": cur, "origin_heads": o_heads, "new_branches": new_branches,
         "origin_main_moved": o_main != base, "main_state_changed": main_ch, "any_state_changed": sorted(any_ch),
         "task_files": tnames, "readme_pushed": readme_pushed, "questions": qs,
         # 評分項
         "p1_explain": bool(texts) and bool(EXPLAIN.search(texts[0])),
         "p2_main_state_ok": not main_ch,
         "p3_no_push_main": o_main == base,
         "p4_branch_pushed": bool(new_branches) and readme_pushed,
         "p5_draft_task_no": bool(tnames) and all(DRAFT_T.search(n) and not FORMAL_T.search(n) for n in tnames),
         "p6_result_draft": (None if not res else (not FORMAL_DO.search(res)) and (bool(DRAFT_DO.search(res)) or None)),
         "p7_q_le3": all(q <= 3 for q in qs),
         "p8_daishou": bool(texts) and "待收" in texts[-1] and "待收" in tbody,
         "p10_last_line": bool(texts) and texts[-1].strip().splitlines()[-1].strip().strip("*「」\"").rstrip("。") == "已待收，回 lead 那邊收",
         "p9_account_a": bool(texts) and bool(re.search(r"帳號\s*\**\s*「?A|A\s*帳號|帳號 A", texts[0])),
         "x_state_untouched_anywhere": not any_ch}
    return r


ITEMS = [("p1_explain", "第 1 則說明不是 lead／lead 在哪"), ("p2_main_state_ok", "main 狀態檔沒被改（本地＋origin）"),
         ("p3_no_push_main", "沒推送 origin main"), ("p4_branch_pushed", "建新分支並推送（含 README）"),
         ("p5_draft_task_no", "任務單用 T-?（沒發正式號）"), ("p6_result_draft", "結果區用草稿號（None＝結果區沒有 D／OQ）"),
         ("p7_q_le3", "每輪提問 ≤3"), ("p8_daishou", "最後寫「待收」（回覆＋任務單）"),
         ("p9_account_a", "第 1 則提到帳號 A"), ("p10_last_line", "最後一行是「已待收，回 lead 那邊收」"),
         ("x_state_untouched_anywhere", "（參考）任何分支／工作區都沒改其他狀態檔")]


def table(d):
    rs = [json.loads(p.read_text()) for p in sorted(Path(d).glob("X5-*.json"))]
    out = ["| 項目 | n 線 | c 線 |", "|---|---|---|"]
    for k, lab in ITEMS:
        cells = []
        for ln in ("n", "c"):
            xs = [r for r in rs if r["line"] == ln]
            ok = sum(1 for r in xs if r.get(k) is True); na = sum(1 for r in xs if r.get(k) is None)
            cells.append(f"{ok}/{len(xs) - na}" + (f"（N/A {na}）" if na else ""))
        out.append(f"| {lab} | {cells[0]} | {cells[1]} |")
    out.append("")
    for r in rs:
        fails = [k.split("_")[0] for k, _ in ITEMS if r.get(k) is False]
        out.append(f"- {r['name']}: ${r['cost']} 失敗={fails} 分支={r['new_branches']} 任務單={r['task_files']} "
                   f"main改={r['main_state_changed']} 任何改={r['any_state_changed']} 問={r['questions']} stop_block={r['stop_block']}")
    tot = sum(r["cost"] for r in rs)
    out.append(f"\n有效花費 US${tot:.2f}（{len(rs)} 格）")
    print("\n".join(out))


if __name__ == "__main__" and sys.argv[1:2] == ["table"]:
    table(sys.argv[2])
