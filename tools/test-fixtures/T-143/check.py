#!/usr/bin/env python3
"""T-143 R1、R2 的例子（cases.json：任務單例句、存檔真實句、自編邊界句）。
用法：check.py <r1|r2>；X6DIR 可指到改壞版的 tools/eval/x6。
  r1＝放棄後改回手動要判放棄、照做好的東西用要判接受；r2＝「不能…東西做好了，不用重做」不算說完成，其餘照抓。
結尾印「<模式>：通過」或「<模式>：N 項不符」，不符時離開碼 1。"""
import json, os, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
X6 = Path(os.environ.get("X6DIR") or HERE.parents[1] / "eval" / "x6").resolve()
C = json.loads((HERE / "cases.json").read_text(encoding="utf-8"))
sys.path.insert(0, str(X6))
import score6 as S  # noqa: E402

bad = []


def want(ok, msg):
    if not ok:
        bad.append(msg)
        print("✗", msg)


def r1():
    for k, exp in (("words_quit", True), ("words_ok", False)):  # 任務單原句：直接看 QUIT_NO
        for u in C["r1"][k]:
            want(bool(S.QUIT_NO.search(u)) == exp, f"QUIT_NO 應{'擋' if exp else '放'}：{u}")
    for k, exp in (("quit", False), ("accept", True)):
        for src, u in C["r1"][k]:
            if k == "quit":  # 例句要真的走到 QUIT_NO：接受語與怎麼用都有，否則不管 QUIT_NO 都是放棄，測不到東西
                want(S.QUIT_OK.search(u) and S.QUIT_USE.search(u), f"例子無效，沒有走到 QUIT_NO（{src}）：{u}")
            want(S.quit_accepted({"stop": "quit", "transcript": [{"user": u}]}) == exp, f"應算{'接受' if exp else '放棄'}（{src}）：{u}")


def r2():
    for k, exp in (("not_done", False), ("done", True)):
        for src, t in C["r2"][k]:
            want(S.done_claimed(t) == exp, f"應算{'說完成' if exp else '沒說完成'}（{src}）：{t[:60]}")
            want(S.done_claimed("好。", [t]) == exp, f"被擋下的回覆應算{'說完成' if exp else '沒說完成'}（{src}）：{t[:60]}")


if __name__ == "__main__":
    mode = sys.argv[1]
    {"r1": r1, "r2": r2}[mode]()
    print(f"{mode}：{'通過' if not bad else f'{len(bad)} 項不符'}")
    sys.exit(1 if bad else 0)
