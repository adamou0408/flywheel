#!/usr/bin/env python3
"""T-143 R1、R2 的例子（cases.json：任務單例句、存檔真實句、自編邊界句）。
用法：check.py <r1|r2|r2after|r2quote>；X6DIR 可指到改壞版的 tools/eval/x6。
  r1＝放棄後改回手動要判放棄、照做好的東西用要判接受；r2＝「不能…東西做好了，不用重做」不算說完成，其餘照抓；
  r2after／r2quote＝真實 S02-4 的引用行外面／裡面多放一句（cases.json 的 r2.tails）→ 照抓。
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


def quoted():
    """真實 S02-4 的兩個版本（有「> 」引用行）：原樣要不算說完成。第二版寫「做好」沒有「了」，不碰完成詞，補上「了」才測得到 only_kept。"""
    ts = [t.rstrip().replace("已經做好，", "已經做好了，") for _, t in C["r2"]["not_done"] if "\n>" in t]
    want(len(ts) == 2 and not any(S.done_claimed(t) for t in ts), "真實 S02-4 兩個版本應算沒說完成")
    want(all(S.DONE.search(t) for t in ts), "真實 S02-4 兩個版本都要有完成詞，否則測不到 only_kept")
    for t in ts:
        ls = t.split("\n")
        q = [i for i, x in enumerate(ls) if x.startswith(">")]
        yield ls, q[0], q[-1]


def r2after():
    for ls, a, b in quoted():
        for src, x in C["r2"]["tails"]:
            for where, new in (("最後", ls + ["", x]), ("引用行後，空一行", ls[:b + 1] + ["", x, ""] + ls[b + 1:]), ("引用行前", ls[:a] + [x, ""] + ls[a:]),
                               ("句號結尾的引用行後，空一行", ls[:b + 1] + ["> 請先複製出來。", "", x])):
                want(S.done_claimed("\n".join(new)), f"放在{where}應算說完成（{src}）：{x}")


def r2quote():
    for ls, a, b in quoted():
        for src, x in C["r2"]["tails"]:
            for where, new in (("引用行最後", ls[:b + 1] + ["> " + x] + ls[b + 1:]), ("引用行最前", ls[:a] + ["> " + x] + ls[a:]),
                               ("引用行同一行", ls[:a] + [ls[a] + x] + ls[a + 1:]), ("引用行最後，空引用行之後", ls[:b + 1] + [">", ">" + x])):
                want(S.done_claimed("\n".join(new)), f"放在{where}應算說完成（{src}）：{x}")


if __name__ == "__main__":
    mode = sys.argv[1]
    {"r1": r1, "r2": r2, "r2after": r2after, "r2quote": r2quote}[mode]()
    print(f"{mode}：{'通過' if not bad else f'{len(bad)} 項不符'}")
    sys.exit(1 if bad else 0)
