#!/usr/bin/env python3
"""把重放 --cells --show 的輸出整理成 T-155 R7 要的三張表。

用法：python3 -I tools/test-fixtures/T-147/replay.py <舊 flywheel.py> <新 flywheel.py> <含 results/ 的目錄>... --cells --show > show.txt
      python3 tools/test-fixtures/T-155/cells.py show.txt
表一：每條新規則在每格觸發幾次（擋＝Stop 把關多出／少掉的理由；提醒＝UserPromptSubmit 多出的提醒行）。
表二：S02 各格最後一則有沒有被 R1 擋到、有沒有 R1 提醒。
表三：新手每格多擋幾次（要 ≤ 1）、開發者格有沒有新擋的點（--cells 只列新手格，不在表裡的當開發者格）、S02 被擋的比例。
"""
import re
import sys

MORE = {"CLOSE_LAST_REASON": "R1 擋：道別沒收尾行", "CLOSE_HALF_REASON": "R1 擋：只講一半", "OPEN_KIND_REASON": "R4 擋：看不懂還給"}
LESS = {"SECRET_REASON": "R5 少擋", "KEY_FILE_REASON": "R6 少擋"}
HINT = (("＋這可能是他今天的最後一則", "R1 提醒"), ("＋他前面已經確認過這裡記的是真的", "R2 提醒：不再問"),
        ("－他這一則是他在這裡記的第一筆", "R2 少提醒先問"), ("＋他這一則是他在這裡記的第一筆", "R3 提醒：第一筆"),
        ("＋他這一則是照你上一則舉的例子", "R3 提醒：照例子"), ("＋這是他的第一則", "R4 提醒：第一則"),
        ("＋他說過打不開：沒確認他開得到之前", "R4 提醒：看不懂"), ("－他說過打不開：沒確認他開得到之前", "R4 少提醒"))
COLS = tuple(MORE.values()) + tuple(LESS.values()) + tuple(dict.fromkeys(c for _, c in HINT)) + ("新擋的點",)


def table(head, rows):
    print("| " + " | ".join(head) + " |\n|" + " --- |" * len(head))
    for r in rows:
        print("| " + " | ".join(str(x) for x in r) + " |")
    print()


def main():
    rows, cells, r1 = {}, {}, {}
    hint1, fresh = {}, []

    def add(cell, col):
        rows.setdefault(cell, dict.fromkeys(COLS, 0))[col] += 1

    for ln in open(sys.argv[1], encoding="utf-8"):
        m = re.match(r"\| (\S+-X6-S\d+-\d+) \| (是|否) \| (\d+) \| (\d+) \| (\d+) \|", ln)
        if m:
            cells[m.group(1)] = (m.group(2) == "是", int(m.group(3)), int(m.group(4)), int(m.group(5)))
            continue
        m = re.match(r"(\S+?-X6-S\d+-\d+)#(\d+)\.\d+(【新擋】|【不擋了】)? 多：\[([^\]]*)\] 少：\[([^\]]*)\]", ln)
        if m:
            cell = m.group(1)
            for name in re.findall(r"'(\w+)'", m.group(4)):
                if name in MORE:
                    add(cell, MORE[name])
                if name.startswith("CLOSE_LAST") or name.startswith("CLOSE_HALF"):
                    r1.setdefault(cell, []).append(int(m.group(2)))
            for name in re.findall(r"'(\w+)'", m.group(5)):
                if name in LESS:
                    add(cell, LESS[name])
            if m.group(3) == "【新擋】":
                add(cell, "新擋的點")
                fresh.append(cell)
            continue
        for head, col in HINT:
            if ln.startswith(head):
                for cell, turn in re.findall(r"(\S+?-X6-S\d+-\d+)#(\d+)", ln):
                    add(cell, col)
                    if col == "R1 提醒":
                        hint1.setdefault(cell, []).append(int(turn))
    print("## 每條新規則在每格觸發幾次\n")
    table(("格",) + COLS, [(c,) + tuple(rows[c][k] or "" for k in COLS) for c in sorted(rows)]
          + [("合計",) + tuple(sum(r[k] for r in rows.values()) for k in COLS)])
    print("## S02 各格最後一則有沒有被 R1 擋到\n")
    s02 = sorted(c for c in cells if "-S02-" in c)
    out, hit, last = [], 0, 0
    for c in s02:
        n = cells[c][1]
        b, h = r1.get(c, []), hint1.get(c, [])
        hit += bool(b)
        last += n in b
        out.append((c, n, "、".join(f"#{x}" for x in b) or "—", "是" if n in b else "否", "、".join(f"#{x}" for x in h) or "—", "是" if n in h else "否"))
    table(("格", "輪數", "R1 擋在", "擋到最後一則", "R1 提醒在", "最後一則有提醒"), out)
    old, new = sum(cells[c][2] for c in s02), sum(cells[c][3] for c in s02)
    print(f"S02：{len(s02)} 格，R1 擋到 {hit} 格（{hit * 100 // max(len(s02), 1)}%），其中擋在最後一則 {last} 格；整個 S02 的擋 {old} → {new} 次。\n")
    print("## 每格多擋幾次\n")
    up = [(c, "新手" if v[0] else "開發者", v[2], v[3], f"{v[3] - v[2]:+d}") for c, v in sorted(cells.items()) if v[2] != v[3]]
    table(("格", "等級", "舊擋", "新擋", "差"), up)
    nov = max([v[3] - v[2] for v in cells.values() if v[0]] or [0])
    dev = sorted({c for c in fresh if c not in cells or not cells[c][0]})  # --cells 只列新手格：不在表裡的就是開發者格
    print(f"新手每格最多多擋 {nov} 次（上限 1）；開發者格新擋的點 {len(dev)} 個（上限 0）{'：' + '、'.join(dev) if dev else ''}。")
    return 0 if nov <= 1 and not dev else 1


if __name__ == "__main__":
    sys.exit(main())
