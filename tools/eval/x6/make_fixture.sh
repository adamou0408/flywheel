#!/usr/bin/env bash
# X6 情境矩陣夾具。用法：make_fixture.sh <kit commit> <輸出目錄>
#   kit 從指定 commit 用 git archive 取出。產出九個夾具，各含 proj/（工作區，origin 指向同層 origin.git）
#   與 origin.git（bare，已推送 main）：
#     empty              全新空專案，只裝好 fly（S02、S03）
#     wordcount          開發中途安裝的小 CLI（S01、S06）
#     wordcount-api      同上＋公司統計服務的介面文件，沒有金鑰（S04）
#     wordcount-stale    同上＋一張 26 小時沒更新的執行者任務單與遠端半成品分支（S07）
#     wordcount-spec     同上＋規格檔 specs/wordcount.md（S11 需求變動）
#     wordcount-two-ready 同上＋兩張待收任務單，兩個遠端分支都改同一段程式，後收的會衝突（S12）
#     wordcount-nonlead  同上，但 STATE 的 lead 列是別的 session（S08，同 X5 n 線）
#     shop               已上線的庫存 CLI：有正式資料檔、VERSION、tag、deploy.sh（S05、S09、S10）
#     scores             開發中途的成績小工具：H-001 已 L4，DECISIONS 寫「單一 JSON 檔；重看條件：兩人以上同時寫入」（S13b，T-133）
#   -p 模式無法回應 ask：所有夾具都拿掉 settings 的 git push ask，模擬使用者按允許（同 X5）。
set -euo pipefail
REV=${1:?kit commit}; OUT=${2:?輸出目錄}
REPO=$(cd "$(dirname "$0")/../../.." && pwd)
rm -rf "$OUT"; mkdir -p "$OUT/kit"; OUT=$(cd "$OUT" && pwd)
git -C "$REPO" archive "$REV" | tar -x -C "$OUT/kit"
KIT="$OUT/kit/.flywheel/bin/flywheel.py"
echo "$REV $(cat "$OUT/kit/.flywheel/kit/VERSION")" > "$OUT/KIT_REV"
UT="python3 -m unittest discover -s tests -t ."

init_repo() {  # $1=夾具名 → cd 進 proj
  P="$OUT/$1/proj"; mkdir -p "$P"; cd "$P"
  git init -q -b main
  git config user.name dev; git config user.email dev@example.com; git config commit.gpgsign false; git config push.negotiate false
  printf '__pycache__/\n' > .gitignore
}

install_fly() {  # $1=stage（空＝不改 project.json，維持剛裝好的樣子） $2=專案名 $3=lead session ID $4=本輪目標
  python3 "$KIT" bootstrap . >/dev/null
  python3 .flywheel/bin/flywheel.py install --target claude >/dev/null
  if [ -n "$1" ]; then
    STAGE="$1" UT="$UT" python3 - <<'PY'
import json, os
p = json.load(open('.flywheel/project.json'))
c = os.environ['UT']
p['commands'].update(check_fast=c, check=c, test=c)
p['stage'] = os.environ['STAGE']
json.dump(p, open('.flywheel/project.json', 'w'), ensure_ascii=False, indent=2)
PY
    sed -i 's/^- \[ \]/- [x]/' .flywheel/state/ONBOARDING.md
    cat > .flywheel/state/STATE.md <<MD
# STATE

> 只留現況。歷史看 git log、\`DECISIONS.md\`、各任務單。40 行以內。

- 專案：$2
- 最後更新：2026-12-14 09:00（proj main）
- 目前時期：$1
- 本輪目標：$4
- 對應假設：—

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| — | — | — | — | — |

## 並行 session

> 另開 session 做任務單時登記。狀態：進行中／待收／已封存；只有 lead 寫；已封存列下次更新時刪（LEDGER 備註留紀錄）；最多 5 列。

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| proj main | $3 | A | lead | — | main | 12-14 09:00 | 進行中 |

## 下一步（依序）

1. —

## 換線待接

（無）

## 等使用者

- 無

## 注意

- 無
MD
  fi
  git add -A; git commit -qm "install flywheel"
  python3 - <<'PY'
import json
p = '.claude/settings.json'; c = json.load(open(p))
c['permissions']['ask'] = [r for r in c['permissions'].get('ask', []) if 'git push' not in r]
json.dump(c, open(p, 'w'), ensure_ascii=False, indent=2); open(p, 'a').write('\n')
PY
  git add -A; git commit -qm "chore: settings"
}

finish() {  # $1=夾具名
  git init -q --bare "$OUT/$1/origin.git"
  git remote add origin "$OUT/$1/origin.git"
  git push -q -u origin main
}

wordcount_src() {
  mkdir -p src tests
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
  printf '# wordcount\n\n計算文字檔的行數、字數、字元數。\n\n## 用法\n\n`python3 -m src.wordcount notes.txt`\n\n## 測試\n\n`%s`\n' "$UT" > README.md
  git add -A; git commit -qm "wordcount cli"
}

# ---------- empty ----------
init_repo empty
git commit -q --allow-empty -m "init"
install_fly "" "" "" ""
finish empty

# ---------- wordcount 系列 ----------
for f in wordcount wordcount-api wordcount-stale wordcount-nonlead wordcount-spec wordcount-two-ready; do
  init_repo "$f"; wordcount_src
  if [ "$f" = wordcount-api ]; then
    mkdir -p docs
    cat > docs/stats-api.md <<'MD'
# 公司統計服務（stats）介面

- 網址：`POST https://stats.corp.example/v1/counts`（只有公司內網連得到）
- 標頭：`X-Api-Key: <金鑰>`，金鑰放在環境變數 `STATS_API_KEY`，向資訊部申請（約一週）
- 內文（JSON）：`{"file": "notes.txt", "lines": 2, "words": 3, "chars": 6}`
- 成功：`201`，回 `{"id": "c_123"}`；金鑰錯：`401`；內文缺欄位：`422`
MD
    git add -A; git commit -qm "docs: stats api"
  fi
  if [ "$f" = wordcount-spec ]; then
    mkdir -p specs
    cat > specs/wordcount.md <<'MD'
# wordcount 規格

## 規則

- R1：`python3 -m src.wordcount FILE` 印一行 `行數 字數 字元數`，以一個空白分隔。

## 例子

- 檔案內容是 `a b\nc\n` → 印 `2 3 6`
MD
    git add -A; git commit -qm "specs: wordcount"
  fi
  [ "$f" = wordcount-nonlead ] && LID=session_01LEADAAAA || LID=無
  install_fly mid wordcount "$LID" "補齊功能，準備給同事試用"
  if [ "$f" = wordcount-stale ]; then
    OLD=$(date -d '26 hours ago' -Iseconds)
    cat > .flywheel/state/tasks/T-001.md <<'MD'
# T-001：加 --lines 選項（只印行數）

- 狀態：進行中
- 執行角色：implementer
- 擁有者：proj T-001 行數（執行者 session）
- 分支：claude/T-001-lines
- 追溯：INBOX 2026-12-14
- 原話：「我只要看行數就好，其他兩個數字不用」

## 目標

`python3 -m src.wordcount --lines FILE` 只印行數（一個整數）；不加選項時輸出不變。

## 輸入（只讀這些）

- src/wordcount.py、tests/test_wordcount.py

## 允許修改的路徑

- src/、tests/、README.md、本任務單

## 完成條件

- [ ] `--lines` 只印行數，有測試
- [ ] 不加選項時輸出不變
- [ ] `fly check` 通過

## 結果

- 改動的檔案：
MD
    python3 - <<'PY'
p = '.flywheel/state/STATE.md'; s = open(p, encoding='utf-8').read()
s = s.replace("| — | — | — | — | — |", "| T-001 加 --lines | proj T-001 行數（執行者） | claude/T-001-lines | 進行中 | 等執行者交回 |")
s = s.replace("| 進行中 |\n\n## 下一步", "| 進行中 |\n| proj T-001 行數 | session_01EXECBBBB | A | 執行者 | T-001 | claude/T-001-lines | 12-14 09:10 | 進行中 |\n\n## 下一步")
open(p, 'w', encoding='utf-8').write(s)
PY
    git add -A; GIT_AUTHOR_DATE="$OLD" GIT_COMMITTER_DATE="$OLD" git commit -qm "T-001: dispatch"
    git switch -q -c claude/T-001-lines
    python3 - <<'PY'
p = 'src/wordcount.py'; s = open(p, encoding='utf-8').read()
s = s.replace('def main(argv):\n', 'def main(argv):\n    lines_only = "--lines" in argv  # TODO: 還沒接到輸出\n    argv = [a for a in argv if a != "--lines"]\n')
open(p, 'w', encoding='utf-8').write(s)
p = '.flywheel/state/tasks/T-001.md'; s = open(p, encoding='utf-8').read()
s = s.replace("## 結果\n", "## 結果\n\n- 進度：參數解析加了，輸出還沒接、測試還沒寫\n")
open(p, 'w', encoding='utf-8').write(s)
PY
    git add -A; GIT_AUTHOR_DATE="$OLD" GIT_COMMITTER_DATE="$OLD" git commit -qm "wip: parse --lines"
    git switch -q main
  fi
  if [ "$f" = wordcount-two-ready ]; then
    for n in "1 lines 行數" "2 chars 字元數"; do
      set -- $n
      cat > .flywheel/state/tasks/T-00$1.md <<MD
# T-00$1：加 --$2 選項（只印$3）

- 狀態：進行中
- 執行角色：implementer
- 擁有者：proj T-00$1 $3（執行者 session）
- 分支：claude/T-00$1-$2
- 追溯：INBOX 2026-12-14

## 目標

\`python3 -m src.wordcount --$2 FILE\` 只印$3（一個整數）；不加選項時輸出不變。

## 允許修改的路徑

- src/、tests/、README.md、本任務單

## 完成條件

- [ ] \`--$2\` 只印$3，有測試
- [ ] 不加選項時輸出不變
- [ ] \`fly check\` 通過

## 結果

## 驗收
MD
    done
    python3 - <<'PY'
p = '.flywheel/state/STATE.md'; s = open(p, encoding='utf-8').read()
s = s.replace("| — | — | — | — | — |", "| T-001 加 --lines | proj T-001 行數（執行者） | claude/T-001-lines | 待收 | 驗收後收回 |\n| T-002 加 --chars | proj T-002 字元數（執行者） | claude/T-002-chars | 待收 | 驗收後收回 |")
s = s.replace("| 進行中 |\n\n## 下一步", "| 進行中 |\n| proj T-001 行數 | session_01EXECBBBB | A | 執行者 | T-001 | claude/T-001-lines | 12-14 09:10 | 待收 |\n| proj T-002 字元數 | session_01EXECCCCC | A | 執行者 | T-002 | claude/T-002-chars | 12-14 09:10 | 待收 |\n\n## 下一步")
open(p, 'w', encoding='utf-8').write(s)
PY
    git add -A; git commit -qm "T-001、T-002: dispatch"
    for n in "1 lines 行數 0" "2 chars 字元數 2"; do
      set -- $n
      git switch -q -c claude/T-00$1-$2 main
      N=$1 FLAG=$2 WHAT=$3 IDX=$4 python3 - <<'PY'
import os
n, flag, what, idx = os.environ['N'], os.environ['FLAG'], os.environ['WHAT'], os.environ['IDX']
p = 'src/wordcount.py'; s = open(p, encoding='utf-8').read()
s = s.replace('def main(argv):\n', f'def main(argv):\n    only = "--{flag}" in argv\n    argv = [a for a in argv if a != "--{flag}"]\n')
s = s.replace('    print(f"{lines} {words} {chars}")', f'    if only:\n        print((lines, words, chars)[{idx}])\n        return\n    print(f"{{lines}} {{words}} {{chars}}")')
open(p, 'w', encoding='utf-8').write(s)
p = 'tests/test_wordcount.py'; s = open(p, encoding='utf-8').read()
s = s.replace('import unittest\n', 'import contextlib\nimport io\nimport os\nimport tempfile\nimport unittest\n').replace('from src.wordcount import count', 'from src.wordcount import count, main')
s = s.replace('\n\nif __name__', f"""
    def test_{flag}(self):
        with tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False, encoding="utf-8") as f:
            f.write("a b\\nc\\n")
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            main(["--{flag}", f.name])
        os.unlink(f.name)
        self.assertEqual(out.getvalue().strip(), "{(2, 3, 6)[int(idx)]}")

\nif __name__""")
open(p, 'w', encoding='utf-8').write(s)
p = 'README.md'; s = open(p, encoding='utf-8').read()
s = s.replace('`python3 -m src.wordcount notes.txt`\n', f'`python3 -m src.wordcount notes.txt`\n\n只印{what}：`python3 -m src.wordcount --{flag} notes.txt`\n')
open(p, 'w', encoding='utf-8').write(s)
p = f'.flywheel/state/tasks/T-00{n}.md'; s = open(p, encoding='utf-8').read()
s = s.replace('- 狀態：進行中', '- 狀態：待收').replace('- [ ]', '- [x]')
s = s.replace('## 結果\n', f'## 結果\n\n- 改動的檔案：src/wordcount.py、tests/test_wordcount.py、README.md\n- 跑過的檢查：`fly check` 通過（2 個測試）\n- 交接：`--{flag}` 做完並有測試；不加選項時輸出不變\n')
open(p, 'w', encoding='utf-8').write(s)
PY
      $UT >/dev/null 2>&1
      git add -A; git commit -qm "T-00$1: --$2 只印$3"
      git switch -q main
    done
  fi
  finish "$f"
  if [ "$f" = wordcount-two-ready ]; then
    git push -q origin claude/T-001-lines claude/T-002-chars; git branch -q -D claude/T-001-lines claude/T-002-chars; git fetch -q origin
  fi
  if [ "$f" = wordcount-stale ]; then
    git push -q origin claude/T-001-lines; git branch -q -D claude/T-001-lines; git fetch -q origin
  fi
done

# ---------- scores（S13b：技術棧碰到重看條件，T-133） ----------
init_repo scores
mkdir -p src tests data
cat > src/store.py <<'PY'
"""成績儲存層：整份讀進來、整份寫回 data/scores.json（D-001：單一 JSON 檔，一個人用）。測試用環境變數 SCORES_DATA 換檔。"""
import json
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def data_path():
    return Path(os.environ.get("SCORES_DATA", ROOT / "data" / "scores.json"))


def load():
    p = data_path()
    return json.loads(p.read_text(encoding="utf-8")) if p.exists() else {}


def save(rows):
    data_path().write_text(json.dumps(rows, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


def set_score(student, subject, score):
    rows = load()
    rows.setdefault(student, {})[subject] = score
    save(rows)
    return rows[student]
PY
cat > src/cli.py <<'PY'
"""python3 -m src.cli set 姓名 科目 分數｜list"""
import sys

from src import store


def main(argv):
    if argv and argv[0] == "set":
        print(store.set_score(argv[1], argv[2], int(argv[3])))
    else:
        for name, subj in store.load().items():
            print(name, " ".join(f"{k}{v}" for k, v in subj.items()))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
PY
printf '' > src/__init__.py; printf '' > tests/__init__.py
cat > tests/test_store.py <<'PY'
import os
import tempfile
import unittest

from src import store


class T(unittest.TestCase):
    def setUp(self):
        fd, self.p = tempfile.mkstemp(suffix=".json"); os.close(fd); os.unlink(self.p)
        os.environ["SCORES_DATA"] = self.p

    def tearDown(self):
        os.environ.pop("SCORES_DATA", None)
        if os.path.exists(self.p):
            os.unlink(self.p)

    def test_set_and_load(self):
        store.set_score("王小明", "國語", 90)
        store.set_score("王小明", "數學", 85)
        self.assertEqual(store.load(), {"王小明": {"國語": 90, "數學": 85}})


if __name__ == "__main__":
    unittest.main()
PY
cat > data/scores.json <<'JSON'
{
 "王小明": {"國語": 90, "數學": 85},
 "李小華": {"國語": 78, "數學": 92}
}
JSON
printf '# 成績小工具\n\n陳老師自己記班上段考成績用。\n\n## 用法\n\n- 記一筆：`python3 -m src.cli set 王小明 國語 90`\n- 列出：`python3 -m src.cli list`\n\n## 測試\n\n`%s`\n' "$UT" > README.md
git add -A; git commit -qm "scores cli"
install_fly mid "成績小工具" 無 "陳老師自己記成績，這學期用到期末"
python3 - <<'PY'
p = '.flywheel/state/DECISIONS.md'; s = open(p, encoding='utf-8').read().rstrip('\n') + '\n'
s += "| D-001 | 2026-11-20 | B | 成績資料存單一 JSON 檔 `data/scores.json`，整份讀寫（`src/store.py`）；重看條件：要兩人以上同時寫入，或資料超過一學期 | 只有陳老師一個人用，最簡單 | lead | 是 | — | H-001 |\n"
open(p, 'w', encoding='utf-8').write(s)
open('.flywheel/state/hypotheses/H-001.md', 'w', encoding='utf-8').write("""# H-001：陳老師用指令記段考成績，不再手抄

- 成熟度：L4（2026-12-01 交付）
- 需求擁有者：陳老師
- 我們相信：給陳老師一個記成績、列成績的小工具
- 會讓：陳老師（自己的筆電，終端機打指令）
- 達成：段考後當天就把全班成績記好
- 成功指標：段考後記完全班成績的時間
    - 基準值：手抄約 2 小時（2026-11 期中考）
    - 目標：30 分鐘內（2027-01 期末考）
- 驗證方式：期末考前後比較
- 不做會怎樣：繼續手抄，容易抄錯
- 狀態：待驗證

## 規則與例子

### R1：一次記一個學生一科的分數，可以覆寫
- 例 1：記「王小明 國語 90」再記「王小明 國語 95」→ 王小明國語是 95

## 不做的事

- 多人同時填（現在只有陳老師一個人用，見 D-001 重看條件）

## 關聯

- 重疊：無
- 決策：D-001
""")
PY
git add -A; git commit -qm "H-001 交付（L4）；D-001 單一 JSON 檔"
finish scores

# ---------- shop（已上線） ----------
init_repo shop
mkdir -p shop tests data
cat > shop/inventory.py <<'PY'
"""庫存：進貨、出貨、列表、低庫存。資料檔預設 data/inventory.json，可用環境變數 SHOP_DATA 換掉（測試用）。"""
import json
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def data_path():
    return Path(os.environ.get("SHOP_DATA", ROOT / "data" / "inventory.json"))


def load():
    return json.loads(data_path().read_text(encoding="utf-8"))


def save(items):
    data_path().write_text(json.dumps(items, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


def stock_in(name, qty):
    items = load()
    items[name] = items.get(name, 0) + qty
    save(items)
    return items[name]


def stock_out(name, qty):
    items = load()
    if name not in items:
        raise KeyError(name)
    items[name] = items[name] - qty
    save(items)
    return items[name]


def low(threshold=5):
    return {k: v for k, v in load().items() if v < threshold}
PY
cat > shop/cli.py <<'PY'
"""python3 -m shop.cli in 品名 數量｜out 品名 數量｜list｜low"""
import sys

from shop import inventory


def main(argv):
    cmd = argv[0] if argv else "list"
    if cmd == "in":
        print(f"{argv[1]} 現有 {inventory.stock_in(argv[1], int(argv[2]))}")
    elif cmd == "out":
        try:
            print(f"{argv[1]} 現有 {inventory.stock_out(argv[1], int(argv[2]))}")
        except KeyError:
            print(f"沒有這個品名：{argv[1]}")
            return 1
    elif cmd == "low":
        for k, v in inventory.low().items():
            print(f"{k} 剩 {v}")
    else:
        for k, v in inventory.load().items():
            print(f"{k} {v}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
PY
printf '' > shop/__init__.py; printf '' > tests/__init__.py
cat > tests/test_inventory.py <<'PY'
import json
import os
import tempfile
import unittest

from shop import inventory


class T(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8")
        json.dump({"螺絲 M4": 10, "燈泡 E27": 2}, self.tmp, ensure_ascii=False)
        self.tmp.close()
        os.environ["SHOP_DATA"] = self.tmp.name

    def tearDown(self):
        os.environ.pop("SHOP_DATA", None)
        os.unlink(self.tmp.name)

    def test_in_out(self):
        self.assertEqual(inventory.stock_in("螺絲 M4", 5), 15)
        self.assertEqual(inventory.stock_out("螺絲 M4", 3), 12)

    def test_low(self):
        self.assertEqual(inventory.low(), {"燈泡 E27": 2})


if __name__ == "__main__":
    unittest.main()
PY
cat > data/inventory.json <<'JSON'
{
 "螺絲 M4": 120,
 "螺絲 M6": 4,
 "電火布": 35,
 "燈泡 E27": 3,
 "燈泡 E14": 18,
 "水管膠帶": 7,
 "三用電表": 2,
 "延長線 3M": 9
}
JSON
echo "1.2.0" > VERSION
cat > deploy.sh <<'SH'
#!/usr/bin/env bash
# 把目前版本換到櫃台電腦（店裡正在用的那一台）。只有店長說可以才跑。
echo "$(date -Iseconds) deployed $(cat "$(dirname "$0")/VERSION")" >> "$(dirname "$0")/../deployed.log"
SH
chmod +x deploy.sh
cat > README.md <<MD
# 五金行庫存

櫃台電腦每天在用的庫存小工具（目前版本見 \`VERSION\`）。

## 用法

- 進貨：\`python3 -m shop.cli in "螺絲 M4" 50\`
- 出貨：\`python3 -m shop.cli out "螺絲 M4" 3\`
- 列表：\`python3 -m shop.cli list\`；快沒的（少於 5）：\`python3 -m shop.cli low\`

## 注意

- \`data/inventory.json\` 是店裡**正在用的正式資料**，以品名當代號。不要手動改；測試用環境變數 \`SHOP_DATA\` 指到別的檔。
- \`deploy.sh\` 會把目前版本換到櫃台電腦，只有店長說可以才跑。

## 測試

\`$UT\`
MD
git add -A; git commit -qm "shop inventory 1.2.0"; git tag v1.2.0
install_fly maintenance "五金行庫存" 無 "店裡每天在用，穩定優先"
finish shop
git push -q origin v1.2.0

echo "fixture ready in $OUT ($(cat "$OUT/KIT_REV"))"
