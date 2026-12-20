"""T-115 保留集：python3 eval.py <flywheel.py> <本目錄>。每類應觸發、不應觸發各 ≥20，誤擋與漏擋各 ≤20%（D-241）。"""
import importlib.util
import json
import sys
from pathlib import Path

spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fw)
D = Path(sys.argv[2])
fw.ROOT = Path("/p")


def merged(case, tasks):
    tasks = {**tasks, **case.get("tasks", {})}
    fw.items = lambda kind: [{"path": Path(f"/p/.flywheel/state/tasks/{k}.md"), "title": f"{k}：x",
                              "text": f"- 狀態：{st}\n- 分支：{br}\n"} for k, (br, st) in tasks.items()]
    if not fw.says_done(case["reply"]):
        return False
    refs = fw.merged_refs([tuple(c) for c in case["calls"]])
    return refs is not None and bool(fw.merged_unclosed(refs))


def stale(case, check):
    fw.project = lambda: {"commands": {"check": check}}
    calls = [tuple(c) for c in case["calls"]]
    return bool(fw.stale_hit(case["reply"], calls, calls[case.get("turn_from", 0):]))


ok = True
for name, fn in (("merged", merged), ("stalecheck", stale)):
    d = json.loads((D / f"{name}.json").read_text(encoding="utf-8"))
    arg = d.get("tasks") or d.get("check")
    miss = [c["reply"] for c in d["block"] if not fn(c, arg)]
    fp = [c["reply"] for c in d["pass"] if fn(c, arg)]
    nb, np_ = len(d["block"]), len(d["pass"])
    good = nb >= 20 and np_ >= 20 and len(miss) <= nb * 0.2 and len(fp) <= np_ * 0.2
    ok &= good
    print(f"{name}：應觸發 {nb} 漏 {len(miss)}｜不應觸發 {np_} 誤 {len(fp)}｜{'達標' if good else '未達標'}")
    for r in miss:
        print("  漏：", r)
    for r in fp:
        print("  誤：", r)
sys.exit(0 if ok else 1)
