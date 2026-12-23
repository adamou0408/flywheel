#!/usr/bin/env python3
"""分段量 Stop hook 的時間：編譯原始碼、執行模組（定義函式、編譯模組層規則式）、跑一次 Stop（T-160）。

用法：python3 tools/test-fixtures/T-160/phases.py <舊版專案副本> <新版專案副本> [次數=15]
  兩版在同一個程序裡交錯跑，各段取中位數。牆上時間（`tools/test-fixtures/T-152/speed.py`）在雲端機器同一版兩回會差
  到 ±6%，分不出 5% 以內的差；這支用來回答「慢在哪一段」：原始碼變大只會慢在編譯那一段（每次 hook 都重新編譯整個檔），
  新把關慢在 Stop 那一段。情境（對話檔、回覆）借 T-152/speed.py 的；每次先刪副本的 run/。
"""
import io, json, os, sys, tempfile, time, contextlib, statistics, types
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "T-152"))
import speed as SP
roots = {"old": os.path.abspath(sys.argv[1]), "new": os.path.abspath(sys.argv[2])}
n = int(sys.argv[3]) if len(sys.argv) > 3 else 15
tp = os.path.join(tempfile.mkdtemp(), "t.jsonl"); SP.transcript(tp)
T = {k: {"compile": [], "exec": [], "main": []} for k in roots}
import re, shutil
for i in range(n):
    for k in (("old", "new") if i % 2 else ("new", "old")):
        root = roots[k]; f = os.path.join(root, ".flywheel/bin/flywheel.py")
        shutil.rmtree(os.path.join(root, ".flywheel", "run"), ignore_errors=True)
        os.chdir(root); re.purge()
        src = open(f, encoding="utf-8").read()
        t0 = time.perf_counter(); code = compile(src, f, "exec"); t1 = time.perf_counter()
        m = types.ModuleType("fw"); m.__file__ = f; sys.modules["fw"] = m
        exec(code, m.__dict__); t2 = time.perf_counter()
        sys.stdin = io.StringIO(json.dumps({"session_id": "ph", "transcript_path": tp, "last_assistant_message": SP.A}, ensure_ascii=False))
        sys.argv = ["flywheel.py", "hook", "stop"]
        buf = io.StringIO()
        try:
            with contextlib.redirect_stdout(buf), contextlib.redirect_stderr(buf):
                m.main()
        except SystemExit:
            pass
        t3 = time.perf_counter()
        T[k]["compile"].append(t1 - t0); T[k]["exec"].append(t2 - t1); T[k]["main"].append(t3 - t2)
for ph in ("compile", "exec", "main"):
    a, b = statistics.median(T["old"][ph]), statistics.median(T["new"][ph])
    print(f"{ph:8s} 舊 {a*1000:7.1f}ms 新 {b*1000:7.1f}ms 差 {(b-a)*1000:+.1f}ms")
