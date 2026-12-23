#!/usr/bin/env python3
"""把重放 --cells --show 的輸出整理成 T-157 R5 要的表。

用法：python3 -I tools/test-fixtures/T-147/replay.py <舊 flywheel.py> <新 flywheel.py> <含 results/ 的目錄>... --cells --show > show.txt
      python3 tools/test-fixtures/T-157/cells.py show.txt [要點名的評估點，如 r17b-X6-S02-8#6 ...]
表一：每條規則在每格觸發幾次（R1、R2 是多出的理由；R3、R4 是少掉的理由）。
表二：不擋了的點逐筆（安全把關只能因為確認過的誤擋而減少：少掉的安全理由只能是 SECRET_REASON）。
表三：每格增減（新手每格最多 +1；--cells 只列新手格，不在表裡的當開發者格，開發者格不可有新擋的點）。
表四：點名的評估點有沒有被 R1、R2 擋到。
結尾一行結論；不符合限制時結束碼 1。
"""
import re
import sys

MORE = {"FIRST_PATH_REASON": "R1 第一則貼路徑", "FIRST_WRITE_REASON": "R2 沒問就寫入"}
LESS = {"SECRET_REASON": "R3 少擋", "TRY_FIRST_REASON": "R4 少擋"}
SAFE = ("SECRET", "ALLOW", "BOUNDARY", "SETUP_ASK", "HELPER", "NO_CHECK", "STALE_CHECK", "OLD_EXAMPLE", "SIGNUP", "USABLE")
COLS = tuple(MORE.values()) + tuple(LESS.values()) + ("新擋的點", "不擋了的點")


def table(head, rows):
    print("| " + " | ".join(head) + " |\n|" + " --- |" * len(head))
    for r in rows:
        print("| " + " | ".join(str(x) for x in r) + " |")
    print()


def main():
    rows, cells, points, gone, fresh, bad = {}, {}, {}, [], [], []

    def add(cell, col):
        rows.setdefault(cell, dict.fromkeys(COLS, 0))[col] += 1

    for ln in open(sys.argv[1], encoding="utf-8"):
        m = re.match(r"\| (\S+-X6-S\d+-\d+) \| (是|否) \| (\d+) \| (\d+) \| (\d+) \|", ln)
        if m:
            cells[m.group(1)] = (m.group(2) == "是", int(m.group(3)), int(m.group(4)), int(m.group(5)))
            continue
        m = re.match(r"(\S+?-X6-S\d+-\d+)#(\d+)\.\d+(【新擋】|【不擋了】)? 多：\[([^\]]*)\] 少：\[([^\]]*)\]", ln)
        if not m:
            continue
        cell, more, less = m.group(1), re.findall(r"'(\w+)'", m.group(4)), re.findall(r"'(\w+)'", m.group(5))
        points[f"{cell}#{m.group(2)}"] = (more, less, m.group(3) or "")
        for name in more:
            if name in MORE:
                add(cell, MORE[name])
        for name in less:
            if name in LESS:
                add(cell, LESS[name])
            if name.startswith(SAFE) and name != "SECRET_REASON":
                bad.append(f"{cell}#{m.group(2)} 少了 {name}")
        if m.group(3) == "【新擋】":
            add(cell, "新擋的點")
            fresh.append(cell)
        if m.group(3) == "【不擋了】":
            add(cell, "不擋了的點")
            gone.append((f"{cell}#{m.group(2)}", "、".join(less)))
    tier = lambda c: "新手" if c in cells and cells[c][0] else "開發者"
    print("## 每條規則在每格觸發幾次\n")
    table(("格", "等級") + COLS, [(c, tier(c)) + tuple(rows[c][k] or "" for k in COLS) for c in sorted(rows)]
          + [("合計", "") + tuple(sum(r[k] for r in rows.values()) for k in COLS)])
    print("## 不擋了的點（逐筆）\n")
    table(("評估點", "等級", "少掉的理由"), [(p, tier(p.split("#")[0]), r) for p, r in gone])
    print("## 每格增減（只列有變的新手格）\n")
    table(("格", "舊擋", "新擋", "差"), [(c, v[2], v[3], f"{v[3] - v[2]:+d}") for c, v in sorted(cells.items()) if v[0] and v[2] != v[3]])
    if len(sys.argv) > 2:
        print("## 點名的評估點\n")
        out = []
        for p in sys.argv[2:]:
            more, _, mark = points.get(p, ([], [], ""))
            out.append((p, "擋到" if "FIRST_PATH_REASON" in more else "—", "擋到" if "FIRST_WRITE_REASON" in more else "—",
                        "是" if mark == "【新擋】" else "否（那一則原本就被別的把關擋下，理由一併給）" if more else "—"))
        table(("評估點", "R1 第一則貼路徑", "R2 沒問就寫入", "是新擋的點"), out)
    nov = max([v[3] - v[2] for v in cells.values() if v[0]] or [0])
    dev = sorted({c for c in fresh if tier(c) == "開發者"})
    print(f"新手每格最多多擋 {nov} 次（上限 1）；開發者格新擋的點 {len(dev)} 個（上限 0）{'：' + '、'.join(dev) if dev else ''}；"
          f"SECRET 以外少掉的安全理由 {len(bad)} 筆（上限 0）{'：' + '、'.join(bad) if bad else ''}。")
    return 0 if nov <= 1 and not dev and not bad else 1


if __name__ == "__main__":
    sys.exit(main())
