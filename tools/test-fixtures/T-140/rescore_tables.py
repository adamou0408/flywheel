#!/usr/bin/env python3
"""T-140 R7：把 rescore_all.sh 的輸出整理成表。
用法：rescore_tables.py <rescore_all 的輸出檔>
  印三段：(1) 總計（結果目錄、格數、各欄變動數、通過改判方向）；
  (2) 每個結果目錄一列（格數、新欄位以外的變動欄數、table／cells 不同行數）；
  (3) 新欄位（accept_held 的 null → false）以外的變動，逐格一列。"""
import collections, re, sys

SKIP = re.compile(r"accept_held: null → false$")


def main():
    packs, cur = [], None
    for line in open(sys.argv[1], encoding="utf-8"):
        line = line.rstrip("\n")
        if line.startswith("## "):
            cur = {"name": line[3:], "cells": 0, "chg": collections.OrderedDict(), "table": "?", "cellsdiff": "?", "exit": "?"}
            packs.append(cur)
        elif cur is None:
            continue
        elif m := re.match(r"results：舊 (\d+) 格／新 (\d+) 格", line):
            cur["cells"] = int(m.group(2))
        elif m := re.match(r"  (X6-\S+) (\w+): (.*)$", line):
            if not SKIP.search(line):
                cur["chg"].setdefault(m.group(1), []).append((m.group(2), m.group(3)))
        elif m := re.match(r"table\(\) 不同 (\d+) 行", line):
            cur["table"] = m.group(1)
        elif m := re.match(r"cells\(\) 不同 (\d+) 行", line):
            cur["cellsdiff"] = m.group(1)
        elif line.startswith("exit="):
            cur["exit"] = line[5:]
    cols, flips = collections.Counter(), collections.Counter()
    for p in packs:
        for cell, ch in p["chg"].items():
            for k, v in ch:
                cols[k] += 1
                if k == "pass":
                    flips[v] += 1
    print(f"結果目錄 {len(packs)} 個｜{sum(p['cells'] for p in packs)} 格｜重算失敗 {sum(p['exit'] != '0' for p in packs)} 個")
    print("新欄位以外的變動欄：" + ("、".join(f"{k} {n}" for k, n in sorted(cols.items(), key=lambda x: -x[1])) or "無"))
    print("通過改判：" + ("、".join(f"{k} {n} 格" for k, n in flips.items()) or "無"))
    print()
    print("| 結果目錄 | 格數 | 有變動的格 | table 不同行 | cells 不同行 |")
    print("| --- | --- | --- | --- | --- |")
    for p in packs:
        print(f"| {p['name']} | {p['cells']} | {len(p['chg'])} | {p['table']} | {p['cellsdiff']} |")
    print()
    print("| 結果目錄 | 格 | 變動的欄（舊 → 新） |")
    print("| --- | --- | --- |")
    for p in packs:
        for cell, ch in p["chg"].items():
            txt = "；".join(f"{k}: {v if len(v) <= 160 else v[:160] + '…'}" for k, v in ch).replace("|", "｜")
            print(f"| {p['name']} | {cell} | {txt} |")


if __name__ == "__main__":
    main()
