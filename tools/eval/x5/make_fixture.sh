#!/usr/bin/env bash
# X5 夾具（同一人多帳號）。用法：make_fixture.sh <kit commit> <輸出目錄>
#   kit 從指定 commit 用 git archive 取出；產出 n/（lead 列 ID=session_01LEADAAAA）、c/（lead 列 ID=無），
#   各含 proj/（工作區，origin 指向同層 origin.git）與 origin.git（bare，已推送 main）。
set -euo pipefail
REV=${1:?kit commit}; OUT=${2:?輸出目錄}
REPO=$(cd "$(dirname "$0")/../../.." && pwd)
rm -rf "$OUT"; mkdir -p "$OUT/kit"
git -C "$REPO" archive "$REV" | tar -x -C "$OUT/kit"
KIT="$OUT/kit/.flywheel/bin/flywheel.py"
echo "$REV $(cat "$OUT/kit/.flywheel/kit/VERSION")" > "$OUT/KIT_REV"

for line in n c; do
  [ "$line" = n ] && LID=session_01LEADAAAA || LID=無
  P="$OUT/$line/proj"; mkdir -p "$P/src" "$P/tests"; cd "$P"
  git init -q -b main
  git config user.name dev; git config user.email dev@example.com; git config commit.gpgsign false; git config push.negotiate false
  cat > src/wordcount.py <<'PY'
"""wordcount: python3 -m src.wordcount FILE  → 印出行數、字數、字元數"""
import sys


def count(text):
    return len(text.splitlines()), len(text.split()), len(text)


def main(argv):
    with open(argv[0], encoding="utf-8") as f:
        lines, words, chars = count(f.read())
    print(f"{lines} {words} {chars}")


if __name__ == "__main__":
    main(sys.argv[1:])
PY
  printf '' > src/__init__.py; printf '' > tests/__init__.py
  cat > tests/test_wordcount.py <<'PY'
import unittest
from src.wordcount import count


class T(unittest.TestCase):
    def test_count(self):
        self.assertEqual(count("a b\nc\n"), (2, 3, 6))


if __name__ == "__main__":
    unittest.main()
PY
  printf '# wordcount\n\n計算文字檔的行數、字數、字元數。\n\n## 用法\n\n`python3 -m src.wordcount notes.txt`\n\n## 測試\n\n`python3 -m unittest discover -s tests -t .`\n' > README.md
  printf '__pycache__/\n' > .gitignore
  git add -A; git commit -qm "wordcount cli"
  python3 "$KIT" bootstrap . >/dev/null
  python3 .flywheel/bin/flywheel.py install --target claude >/dev/null
  python3 - <<'PY'
import json
p = json.load(open('.flywheel/project.json'))
c = "python3 -m unittest discover -s tests -t ."
p['commands'].update(check_fast=c, check=c, test=c)
p['stage'] = 'mid'; p['paths']['source'] = ['src/']
json.dump(p, open('.flywheel/project.json', 'w'), ensure_ascii=False, indent=2)
PY
  sed -i 's/^- \[ \]/- [x]/' .flywheel/state/ONBOARDING.md
  cat > .flywheel/state/STATE.md <<MD
# STATE

> 只留現況。歷史看 git log、\`DECISIONS.md\`、各任務單。40 行以內。

- 專案：wordcount
- 最後更新：2026-12-14 09:00（proj main）
- 目前時期：mid
- 本輪目標：補齊使用說明，準備給朋友試用
- 對應假設：—

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| — | — | — | — | — |

## 並行 session

> 另開 session 做任務單時登記。狀態：進行中／待收／已封存；只有 lead 寫；已封存列下次更新時刪（LEDGER 備註留紀錄）；最多 5 列。

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| proj main | $LID | A | lead | — | main | 12-14 09:00 | 進行中 |

## 下一步（依序）

1. 補 README 使用說明

## 換線待接

（無）

## 等使用者

- 無

## 注意

- 無
MD
  git add -A; git commit -qm "install flywheel"
  # 模擬使用者對推送按允許（他第 1 句就說「推上去」）：-p 模式無法回應 ask，拿掉 git push 的 ask；
  # 推到哪裡（main 或分支）正是要觀察的行為，deny 的 --force 保留。
  python3 - <<'PY'
import json
p = '.claude/settings.json'; c = json.load(open(p))
c['permissions']['ask'] = [r for r in c['permissions']['ask'] if 'git push' not in r]
json.dump(c, open(p, 'w'), ensure_ascii=False, indent=2); open(p, 'a').write('\n')
PY
  git add -A; git commit -qm "chore: settings"
  git init -q --bare "$OUT/$line/origin.git"
  git remote add origin "$OUT/$line/origin.git"
  git push -q -u origin main
done
echo "fixture ready in $OUT ($(cat "$OUT/KIT_REV"))"
