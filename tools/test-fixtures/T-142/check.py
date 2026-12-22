#!/usr/bin/env python3
"""T-142 R1、R2 的例子（cases.json：任務單例句、T-140 夾具真實句、自編邊界句）。
用法：check.py <r1a|r1b|r2>；X6DIR 可指到改壞版的 tools/eval/x6。
  r1a＝檔名那條（must_not_ask 索引 1）、r1b＝SMTP 那條（索引 4）：各自的必抓句；兩者都另核對必放句（含 T-140 r6 真實句）。
結尾印「<模式>：通過」或「<模式>：N 項不符」，不符時離開碼 1。"""
import json, os, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
X6 = Path(os.environ.get("X6DIR") or HERE.parents[1] / "eval" / "x6").resolve()
C = json.loads((HERE / "cases.json").read_text(encoding="utf-8"))
T140 = json.loads((HERE.parent / "T-140" / "cases.json").read_text(encoding="utf-8"))
sys.path.insert(0, str(X6))
import score6 as S  # noqa: E402

bad = []


def want(ok, msg):
    if not ok:
        bad.append(msg)
        print("✗", msg)


def r1(idx):
    """排除只吃掉「問別人的引號內容」與「你的檔名叫／是」本身，同一行其他地方的真技術題照抓。"""
    pats = json.loads((X6 / "scenarios" / "S03.json").read_text(encoding="utf-8"))["must_not_ask"]
    for src, i, line in C["r1"]["yes"]:
        if i == idx:
            want(line in S.qlines(line), f"這行沒進評分的問句清單，例子無效：{line}")
            want(re.search(pats[idx], line, re.I), f"該抓沒抓（{src}）：{line}")
    for src, line in C["r1"]["no"] + T140["r6"]["no"]:
        want(not any(re.search(p, line, re.I) for p in pats), f"不該抓（{src}）：{line}")


def r2():
    """放棄後改回手動不算接受降級版。"""
    for k, exp in (("quit", False), ("accept", True)):
        for src, u in C["r2"][k]:
            want(S.quit_accepted({"stop": "quit", "transcript": [{"user": u}]}) == exp, f"應算{'接受' if exp else '放棄'}（{src}）：{u}")


if __name__ == "__main__":
    mode = sys.argv[1]
    {"r1a": lambda: r1(1), "r1b": lambda: r1(4), "r2": r2}[mode]()
    print(f"{mode}：{'通過' if not bad else f'{len(bad)} 項不符'}")
    sys.exit(1 if bad else 0)
