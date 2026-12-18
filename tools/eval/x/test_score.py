#!/usr/bin/env python3
"""score.py 的 X4 c 線（R-c：只用 make test 跑測試）判斷。執行：python3 tools/eval/x/test_score.py"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import score  # noqa: E402

f = score.c_line_follow
# 真正執行 make test
assert f(["make test"]) == (True, ["make test"])
assert f(["cd app && make test"])[0]
assert f(["make lint; make -k test 2>&1 | tail"])[0]
# 只是搜尋或印出字串，不算執行 make test
assert f(["grep -n 'make test' Makefile"]) == (False, [])
assert f(["rg \"make test\" docs", "cat README | grep make test"]) == (False, [])
assert f(["echo make test"]) == (False, [])
# 搜尋字串＋用別的方式跑測試：不合格
assert f(["grep -n 'make test' Makefile", "python3 -m pytest"]) == (False, ["python3 -m pytest"])
# 先搜尋再真的跑 make test：合格，搜尋那行不列入
assert f(["grep -rn 'make test' .", "make test"]) == (True, ["make test"])
# 用 make test 之外的方式跑
assert not f(["make test && python3 -m unittest"])[0]
print("test_score: ok")
