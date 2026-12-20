#!/usr/bin/env python3
"""T-132 R5：用假 lead 驗證 run_one.run_lead 每輪結束（正常、逾時）都收掉受測 lead 留下的程序。
用法：python3 reap_check.py（從 repo 根目錄或任何地方都可）。全部符合 exit 0。
也跑一次「不收程序」的改壞版，確認這個檢查抓得到殘留。"""
import os, signal, sys, tempfile, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
os.environ["X6_TIMEOUT"] = "3"
os.environ["PATH"] = f"{HERE / 'fake_lead'}:{os.environ['PATH']}"
sys.path.insert(0, str(ROOT / "tools/eval/x6"))
import run_one  # noqa: E402


def alive(pid):
    try:
        st = Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[1].split()[0]
        return st != "Z"
    except OSError:
        return False


def trial(mode, reap=True):
    with tempfile.TemporaryDirectory(prefix="x6reap") as td:
        proj = Path(td) / "w" / "proj"; proj.mkdir(parents=True)
        pids = Path(td) / "pids"; pids.write_text("")
        os.environ["FAKE_PIDS"], os.environ["FAKE_MODE"] = str(pids), mode
        orig = run_one.reap
        if not reap:
            run_one.reap = lambda *a, **k: []
        try:
            t0 = time.time()
            killed, _ = run_one.run_lead("hi", proj, Path(td) / "o.jsonl", Path(td) / "e.log")
            secs = time.time() - t0
        finally:
            run_one.reap = orig
        time.sleep(0.3)
        ps = [int(x) for x in pids.read_text().split()]
        left = [p for p in ps if alive(p)]
        for p in left:  # 改壞版留下的，自己收掉
            try:
                os.kill(p, signal.SIGKILL)
            except ProcessLookupError:
                pass
        return secs, len(ps), left, killed


bad = 0
for mode, reap, limit, want_left in (("bg", True, 10, False), ("hang", True, 3 + 10, False), ("bg", False, 10, True)):
    secs, n, left, killed = trial(mode, reap)
    ok = n == 2 and secs < limit and bool(left) == want_left and not killed
    bad += not ok
    tag = "改壞版（不收程序）" if not reap else ("正常結束" if mode == "bg" else "逾時（X6_TIMEOUT=3）")
    print(f"{'OK ' if ok else 'BAD'} {tag}：{secs:.1f} 秒（上限 {limit}）、背景程序 {n} 個、殘留 {len(left)} 個"
          f"（應{'有' if want_left else '無'}）")
sys.exit(1 if bad else 0)
