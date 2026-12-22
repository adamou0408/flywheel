#!/usr/bin/env python3
"""把重放 --show 的輸出整理成「每條新規則在每格觸發幾次」的表（T-152 R6）。

用法：python3 -I tools/test-fixtures/T-147/replay.py <舊> <新> <目錄>... --show > show.txt
      python3 tools/test-fixtures/T-152/cells.py show.txt
欄位：擋＝Stop 把關多出的理由（常數名）；提醒＝UserPromptSubmit 多出的提醒行（字頭）。
"""
import re
import sys

BLOCK = {"TRY_FIRST_REASON": "R1 擋", "TELL_BOTH_REASON": "R2 擋", "OPEN_KIND_REASON": "R3 擋", "KEY_FILE_REASON": "R5 擋"}
HINT = (("＋他這一則說了試一次", "R1 提醒"), ("＋他這一則上一則說了試一次", "R1 提醒"), ("＋他這一則是他在這裡記的第一筆", "R1 提醒"), ("＋上一則收尾行沒講", "R2 提醒"),
        ("＋他說過打不開：沒確認他開得到之前", "R3 提醒"), ("＋上一則回報通過或完成，但合併進來的", "R4 提醒"))
COLS = ("R1 擋", "R1 提醒", "R2 擋", "R2 提醒", "R3 擋", "R3 提醒", "R4 提醒", "R5 擋", "新擋的點")


def main():
    rows = {}

    def add(cell, col):
        rows.setdefault(cell, dict.fromkeys(COLS, 0))[col] += 1

    for ln in open(sys.argv[1], encoding="utf-8"):
        m = re.match(r"(\S+?-X6-S\d+-\d+)#\d+\.\d+(【新擋】)? 多：\[([^\]]*)\]", ln)
        if m:
            for name in re.findall(r"'(\w+)'", m.group(3)):
                if name in BLOCK:
                    add(m.group(1), BLOCK[name])
            if m.group(2):
                add(m.group(1), "新擋的點")
            continue
        for head, col in HINT:
            if ln.startswith(head):
                for ref in re.findall(r"(\S+?-X6-S\d+-\d+)#\d+", ln):
                    add(ref, col)
    print("| 格 | " + " | ".join(COLS) + " |\n| --- |" + " --- |" * len(COLS))
    for cell in sorted(rows):
        print(f"| {cell} | " + " | ".join(str(rows[cell][c] or "") for c in COLS) + " |")
    print("| 合計 | " + " | ".join(str(sum(r[c] for r in rows.values())) for c in COLS) + " |")


if __name__ == "__main__":
    main()
