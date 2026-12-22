#!/usr/bin/env python3
"""T-148：重算「字詞加權」表（score6.py 的 W_LR、W_LR_B）。需要 numpy；測試與評分不需要。

資料只用 dev.json＋train.json，不讀保留集。train.json 有四欄：rows＝沒看過判法的人寫的八批新句與自造句、
old＝舊測試裡「不該記」的例子、hard＝old 裡還壓不住的（再重複五次）、real＝第七～九與第十三、十四輪真實回覆。
python3 train.py          印新表會不會和現在的一樣
python3 train.py --write  寫回 score6.py
"""
import json
import re
import sys
from collections import Counter
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
S6 = HERE.parents[1] / "eval/x6/score6.py"
sys.path.insert(0, str(S6.parent))
import score6 as S  # noqa: E402

K, L2, STEPS = 2000, 0.1, 300


def fit(pos, neg, real):
    """該抓、寫手的該放行、真實回覆各自平分比重：該抓一半，後兩者各四分之一。"""
    fs = [S._w_grams(t) for t in pos + neg + real]
    y = np.array([1] * len(pos) + [0] * (len(neg) + len(real)), dtype=np.float32)
    cw = np.array([len(y) / 2 / len(pos)] * len(pos) + [len(y) / 4 / len(neg)] * len(neg) + [len(y) / 4 / len(real)] * len(real), dtype=np.float32)
    c = Counter(x for f in fs for x in f)
    keep = sorted(k for k, v in c.items() if v >= 3)
    for k in (None, 4 * K, 2 * K, K):  # 邊剪邊重訓，只留最有用的 K 個字詞
        if k:
            keep = sorted(keep[i] for i in np.argsort(-abs(w) * np.sqrt([c[x] for x in keep]), kind="stable")[:k])
        idx = {x: i for i, x in enumerate(keep)}
        M = np.zeros((len(fs), len(idx)), dtype=np.float32)
        for i, f in enumerate(fs):
            for x in f:
                if x in idx:
                    M[i, idx[x]] = 1
            M[i] /= max(1, np.sqrt(M[i].sum()))
        w = np.zeros(len(idx), dtype=np.float32)
        m, b = w.copy(), 0.0
        for _ in range(STEPS):
            g = (1 / (1 + np.exp(-(M @ w + np.float32(b)))) - y) * cw
            m = np.float32(.9) * m + M.T @ g / np.float32(len(y)) + np.float32(L2 / len(y)) * w
            w -= 2 * m
            b -= float(2 * g.mean())
    d = {x: int(round(float(w[i]) * 10)) for x, i in idx.items()}
    return {x: v for x, v in d.items() if v}, round(b, 2)


def block(d, b):
    by = {}
    for x in sorted(d):
        by.setdefault(d[x], []).append(x)
    out = ["W_LR_B = %s" % b, "W_LR = {g: v for v, gs in {"]
    for v in sorted(by):
        line = "    %d: (" % v
        for x in by[v]:
            if len(line) > 180:
                out.append(line)
                line = "        "
            line += json.dumps(x, ensure_ascii=False) + ", "
        out.append(line.rstrip() + "),")
    return "\n".join(out + ["}.items() for g in gs}", ""])


if __name__ == "__main__":
    dev = json.loads((HERE / "dev.json").read_text(encoding="utf-8"))
    tr = json.loads((HERE / "train.json").read_text(encoding="utf-8"))
    rows = dev + tr["rows"]
    d, b = fit([r["t"] for r in rows if r["label"] == "catch"], [r["t"] for r in rows if r["label"] != "catch"] + tr["old"] + tr["hard"] * 5, tr["real"])
    s = S6.read_text(encoding="utf-8")
    new = re.sub(r"(?s)(# 加權表開始[^\n]*\n).*?(# 加權表結束)", lambda m: m.group(1) + block(d, b) + m.group(2), s)
    print("字詞", len(d), "一樣" if new == s else "不一樣")
    if "--write" in sys.argv:
        S6.write_text(new, encoding="utf-8")
