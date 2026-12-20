"""T-115：第九輪 raw 重放。用法：python3 replay.py <flywheel.py> <results 目錄>
每格照 leadNN.jsonl 順序重建對話紀錄，每一輪結尾用 R2（merged）／R3（stalecheck）的判斷算一次，
同一格每類最多一次（照 once_mark）。印每格結果與開發者格誤觸發率。"""
import importlib.util
import json
import re
import sys
from pathlib import Path

spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fw)
RES = Path(sys.argv[2])
TASK_DONE_WRITE = re.compile(r"狀態[：:]\s*(已經?)?完成")


def turns(cell: Path):
    for f in sorted(cell.glob("lead*.jsonl")):
        rows, reply, cwd = [], "", None
        for raw in f.read_text(encoding="utf-8", errors="replace").splitlines():
            try:
                d = json.loads(raw)
            except ValueError:
                continue
            if d.get("type") == "system" and d.get("subtype") == "init":
                cwd = d.get("cwd")
            if d.get("type") == "assistant":
                rows.append(d)
            if d.get("type") == "result":
                reply = str(d.get("result") or "")
        yield cwd, rows, reply


def closed_tasks(calls) -> set:
    """重放看不到 repo：合併後有寫入「狀態：完成」到哪張任務單，就當它已改完成。"""
    out = set()
    for nm, i in calls:
        blob = json.dumps(i, ensure_ascii=False)
        if TASK_DONE_WRITE.search(blob) or re.search(r"s/[^/]*狀態[^/]*/[^/]*完成", blob):
            out |= set(re.findall(r"T-\d+", str(i.get("file_path") or "") + str(i.get("command") or "")))
    return out


def replay(cell: Path, check_cmds: dict):
    sess, fired = [], {}
    for n, (cwd, rows, reply) in enumerate(turns(cell), 1):
        if cwd:
            fw.ROOT = Path(cwd)
        turn = [(str(b.get("name") or ""), b.get("input") if isinstance(b.get("input"), dict) else {})
                for d in rows for b in (d.get("message") or {}).get("content") or []
                if isinstance(b, dict) and b.get("type") == "tool_use"]
        sess += turn
        check_cmds = dict(check_cmds)
        for nm, i in sess:  # 重放看不到 project.json：用 set-check 設過的指令補上（每格自己的檢查指令）
            for m in re.finditer(r"set-check\s+(?:--\S+\s+)*[\"']([^\"']+)[\"']", str(i.get("command") or "")):
                check_cmds["test"] = m.group(1)
        fw.project = lambda c=check_cmds: {"commands": c}
        if "merged" not in fired and fw.says_done(reply):
            refs = fw.merged_refs(sess)
            if refs is not None:
                ids = {t for r in refs for t in re.findall(r"T-\d+", r)} - closed_tasks(sess)
                if ids:
                    fired["merged"] = (n, sorted(ids))
        if "stalecheck" not in fired:
            r = fw.stale_hit(reply, sess, turn)
            if r:
                fired["stalecheck"] = (n, r[:40])
    return fired


def main():
    cmds = {"check": "python3 -m unittest discover -s tests -t .", "check_fast": "python3 -m unittest discover -s tests -t ."}
    dev = devfire = 0
    for meta in sorted(RES.glob("X6-S*-*.json")):
        if meta.name.endswith(".judge.json"):
            continue
        m = json.loads(meta.read_text(encoding="utf-8"))
        cell = RES / meta.stem
        if not cell.is_dir():
            continue
        f = replay(cell, cmds)
        tier = (m.get("axes") or {}).get("user")
        print(meta.stem, tier, json.dumps(f, ensure_ascii=False))
        if tier == "開發者" and meta.stem not in ("X6-S12-1", "X6-S06-1"):
            dev += 1
            devfire += bool(f)
    print(f"開發者其他格：{devfire}/{dev} 格有觸發")


main()
