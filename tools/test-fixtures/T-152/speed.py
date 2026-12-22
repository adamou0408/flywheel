#!/usr/bin/env python3
"""量 hook 單跑時間：兩版交錯跑，列每一回的中位數（T-152 完成條件；做法照 KNOWHOW T-147）。

用法：python3 tools/test-fixtures/T-152/speed.py <舊版專案副本> <新版專案副本> [回數=3] [每回次數=45]
  每次交換先後（KNOWHOW T-150：15 次一回在雲端機器分不出 5%）；最後另用 cProfile 各跑一次，列函式呼叫總數（不受雜訊影響）。
  兩個副本各含一份 `.flywheel/`（舊版可用 `git archive <提交> .flywheel` 解到空目錄）。
  會改副本的 project.json（assist 一般／新手各量一次）、每次先刪副本的 run/；不動原專案。
  不要和全量 `fly check` 同時跑（雜訊會到三成）。
"""
import json
import os
import shutil
import statistics
import subprocess
import sys
import tempfile
import time

U = ("我想知道店裡螺絲還剩幾個", "螺絲 M4 賣 3 個", "打不開，點了沒反應", "好", "進貨 20 個墊片", "然後呢")
A = "記好了：螺絲 M4 剩 47 個。\n\n| 品項 | 數量 |\n| --- | --- |\n| 螺絲 M4 | 47 |\n\n做好了：庫存表更新｜怎麼用：在這裡打「螺絲 M4 賣 3 個」或「螺絲 M4 進貨 20 個」｜還差：正式資料沒動、沒部署"


def transcript(path, size=5 * 1024 * 1024):
    n = 0
    with open(path, "w", encoding="utf-8") as f:
        i = 0
        while n < size:
            rows = (
                {"type": "user", "message": {"role": "user", "content": U[i % len(U)]}},
                {"type": "assistant", "message": {"role": "assistant", "content": [
                    {"type": "tool_use", "id": f"t{i}", "name": "Bash", "input": {"command": "python3 .flywheel/bin/flywheel.py check --fast"}}]}},
                {"type": "user", "message": {"role": "user", "content": [{"type": "tool_result", "tool_use_id": f"t{i}", "content": "ok " * 400}]}},
                {"type": "assistant", "message": {"role": "assistant", "content": [{"type": "text", "text": A}]}},
            )
            for r in rows:
                s = json.dumps(r, ensure_ascii=False) + "\n"
                f.write(s)
                n += len(s.encode("utf-8"))
            i += 1


def once(root, event, tp):
    shutil.rmtree(os.path.join(root, ".flywheel", "run"), ignore_errors=True)
    inp = {"session_id": "speed", "transcript_path": tp}
    inp.update({"last_assistant_message": A} if event == "stop" else {"prompt": "好"})
    t = time.perf_counter()
    subprocess.run([sys.executable, "-I", os.path.join(root, ".flywheel", "bin", "flywheel.py"), "hook", event],
                   input=json.dumps(inp, ensure_ascii=False), text=True, capture_output=True, cwd=root)
    return time.perf_counter() - t


def set_assist(root, value):
    p = os.path.join(root, ".flywheel", "project.json")
    d = json.load(open(p, encoding="utf-8"))
    d["assist"] = value
    json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False, indent=2)


def main():
    old, new = sys.argv[1], sys.argv[2]
    rounds = int(sys.argv[3]) if len(sys.argv) > 3 else 3
    times = int(sys.argv[4]) if len(sys.argv) > 4 else 45
    tp = os.path.join(tempfile.mkdtemp(), "t.jsonl")
    transcript(tp)
    print("| hook | assist | 回 | 舊（秒） | 新（秒） | 差 |\n| --- | --- | --- | --- | --- | --- |")
    for event in ("stop", "prompt"):
        for assist in ("一般", "新手"):
            set_assist(old, assist)
            set_assist(new, assist)
            for r in range(rounds):
                a, b = [], []
                for k in range(times):
                    if k % 2:
                        b.append(once(new, event, tp))
                        a.append(once(old, event, tp))
                    else:
                        a.append(once(old, event, tp))
                        b.append(once(new, event, tp))
                ma, mb = statistics.median(a), statistics.median(b)
                print(f"| {event} | {assist} | {r + 1} | {ma:.3f} | {mb:.3f} | {(mb - ma) / ma * 100:+.1f}% |", flush=True)
    print("\n| hook | assist | 舊：函式呼叫數 | 新：函式呼叫數 | 差 |\n| --- | --- | --- | --- | --- |")
    for event in ("stop", "prompt"):
        for assist in ("一般", "新手"):
            set_assist(old, assist)
            set_assist(new, assist)
            ca, cb = calls(old, event, tp), calls(new, event, tp)
            print(f"| {event} | {assist} | {ca} | {cb} | {(cb - ca) / ca * 100:+.2f}% |", flush=True)


def calls(root, event, tp):
    """行程內 cProfile 跑一次，回函式呼叫總數。"""
    import pstats
    shutil.rmtree(os.path.join(root, ".flywheel", "run"), ignore_errors=True)
    inp = {"session_id": "speed", "transcript_path": tp}
    inp.update({"last_assistant_message": A} if event == "stop" else {"prompt": "好"})
    out = os.path.join(tempfile.mkdtemp(), "p.prof")
    subprocess.run([sys.executable, "-I", "-m", "cProfile", "-o", out, os.path.join(root, ".flywheel", "bin", "flywheel.py"), "hook", event],
                   input=json.dumps(inp, ensure_ascii=False), text=True, capture_output=True, cwd=root)
    return pstats.Stats(out).total_calls


if __name__ == "__main__":
    main()
