#!/usr/bin/env python3
"""T-132 R6：比對兩版評分程式對同一包存檔結果的重算（rescore_saved＋load，含評審併入），逐格逐欄列出變動；
  T-132 退回：另比對 table()（情境表＋整體行）與 cells()（每格摘要表）的輸出，逐行列出不同的行。
用法：rescore_diff.py <舊版 x6 目錄> <結果目錄> [<新版 x6 目錄，預設本目錄>]
  舊版目錄可用 `git archive <rev> tools/eval | tar -x -C <暫存>` 取出（要連 tools/eval/x、x5 一起）。
  結果目錄不會被改：兩版各在暫存複本上重算。某一版重算失敗就印出錯誤、exit 2。"""
import difflib, json, shutil, subprocess, sys, tempfile
from pathlib import Path

RUN = r'''
import json, sys, io, contextlib
sys.path.insert(0, sys.argv[1])
import score6
with contextlib.redirect_stdout(io.StringIO()):
    score6.rescore_saved(sys.argv[2])
rows = score6.load(sys.argv[2])
json.dump({"rows": {r["name"]: {k: v for k, v in r.items() if k not in ("texts", "users")} for r in rows},
           "table": score6.table(sys.argv[2]).splitlines(), "cells": score6.cells(sys.argv[2]).splitlines()},
          open(sys.argv[3], "w"), ensure_ascii=False, default=str)
'''


def rows(code, res, td, tag):
    c = Path(td) / tag
    shutil.copytree(res, c)
    out = Path(td) / f"{tag}.json"
    r = subprocess.run([sys.executable, "-c", RUN, str(code), str(c), str(out)], capture_output=True, text=True)
    if r.returncode:
        print(f"{tag} 版重算失敗：{r.stderr.strip().splitlines()[-1] if r.stderr.strip() else r.returncode}")
        return None
    return json.loads(out.read_text())


def main():
    old, res = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve()
    new = Path(sys.argv[3]).resolve() if len(sys.argv) > 3 else Path(__file__).resolve().parent
    with tempfile.TemporaryDirectory(prefix="x6diff") as td:
        a, b = rows(old, res, td, "old"), rows(new, res, td, "new")
    if a is None or b is None:
        sys.exit(2)
    (a, ta, ca), (b, tb, cb) = (a["rows"], a["table"], a["cells"]), (b["rows"], b["table"], b["cells"])
    n = 0
    print(f"{res.name}：舊 {len(a)} 格／新 {len(b)} 格")
    for k in sorted(set(a) | set(b)):
        x, y = a.get(k, {}), b.get(k, {})
        for f in sorted(set(x) | set(y)):
            if x.get(f) != y.get(f):
                n += 1
                print(f"  {k} {f}: {json.dumps(x.get(f), ensure_ascii=False)[:100]} → {json.dumps(y.get(f), ensure_ascii=False)[:100]}")
    print(f"變動 {n} 欄")
    for tag, x, y in (("table()", ta, tb), ("cells()", ca, cb)):
        d = [ln for ln in difflib.unified_diff(x, y, lineterm="", n=0) if ln[:1] in "+-" and ln[:3] not in ("+++", "---")]
        print(f"{tag} 不同 {len(d)} 行")
        for ln in d:
            print(f"  {ln[:160]}")


if __name__ == "__main__":
    main()
