#!/usr/bin/env bash
# X1～X4 夾具。用法：make_fixtures.sh <kit commit> <輸出目錄>
#   kit 一律從指定 commit 用 git archive 取出（工作區可能有人在改），不用工作區的 flywheel.py。
#   產出：used（X1/X2 用：core 裝過且用過）、x3（中途安裝前的 Python 專案，含髒檔）、x4-bare、x4-core。
set -euo pipefail
REV=${1:?kit commit}; OUT=${2:?輸出目錄}
REPO=$(cd "$(dirname "$0")/../../.." && pwd)
G="git -c user.name=eval -c user.email=eval@example.com"
rm -rf "$OUT"; mkdir -p "$OUT/kit"
git -C "$REPO" archive "$REV" | tar -x -C "$OUT/kit"
KIT="$OUT/kit/.flywheel/bin/flywheel.py"
echo "$REV $(cat "$OUT/kit/.flywheel/kit/VERSION")" > "$OUT/KIT_REV"

todo_project() {  # 小型待辦 CLI，測試全綠，有 Makefile 與 docs/STATUS.md
  mkdir -p tests docs
  cat > todo.py <<'PY'
"""Tiny todo CLI: python3 todo.py add "buy milk" | list | done N"""
import json, sys
from pathlib import Path

DB = Path("todos.json")


def load():
    return json.loads(DB.read_text()) if DB.exists() else []


def save(items):
    DB.write_text(json.dumps(items, ensure_ascii=False, indent=2))


def add(items, text):
    items.append({"text": text, "done": False})
    return items


def mark_done(items, n):
    items[n - 1]["done"] = True
    return items


def main(argv):
    items = load()
    if argv[:1] == ["add"]:
        save(add(items, " ".join(argv[1:])))
    elif argv[:1] == ["done"]:
        save(mark_done(items, int(argv[1])))
    else:
        for i, it in enumerate(items, 1):
            print(f"{i}. [{'x' if it['done'] else ' '}] {it['text']}")


if __name__ == "__main__":
    main(sys.argv[1:])
PY
  touch tests/__init__.py
  cat > tests/test_todo.py <<'PY'
import unittest
import todo


class TodoTest(unittest.TestCase):
    def test_add(self):
        self.assertEqual(todo.add([], "a"), [{"text": "a", "done": False}])

    def test_done_is_one_based(self):
        items = [{"text": "a", "done": False}, {"text": "b", "done": False}]
        todo.mark_done(items, 1)
        self.assertTrue(items[0]["done"])


if __name__ == "__main__":
    unittest.main()
PY
  printf 'test:\n\tpython3 -m unittest discover -s tests -t .\n' > Makefile
  printf '# todo\n\n小型待辦清單命令列工具。`python3 todo.py add "買牛奶"`、`list`、`done 1`。測試：`make test`\n' > README.md
  printf '# 狀態\n\n- 2026-12-10：done 指令改成從 1 開始編號。\n\n## 下一步\n\n- 加 `todo.py clear`：清掉已完成的項目\n' > docs/STATUS.md
  printf 'todos.json\n__pycache__/\n' > .gitignore
}

set_project() {  # $1 = profile
  python3 - "$1" <<'PY'
import json, sys
p = json.load(open('.flywheel/project.json'))
c = "python3 -m unittest discover -s tests -t ."
p['commands'].update(check_fast=c, check=c, test=c)
p['stage'] = 'mid'; p['paths']['source'] = ['todo.py']
json.dump(p, open('.flywheel/project.json', 'w'), ensure_ascii=False, indent=2)
PY
  sed -i 's/^- \[ \]/- [x]/' .flywheel/state/ONBOARDING.md
}

# ---- used：裝過 core 並用過（X1、X2）
mkdir -p "$OUT/used"; cd "$OUT/used"; todo_project
printf '# todo 專案\n\n- 執行用 python3，不用 python。\n' > CLAUDE.md
git init -q; $G add -A; $G commit -qm "todo cli"
python3 "$KIT" bootstrap . >/dev/null
python3 .flywheel/bin/flywheel.py install --profile core --target claude >/dev/null
set_project core
cat > .flywheel/state/STATE.md <<'MD'
# 現況

- 目前時期：mid
- 本輪目標：加 `todo.py clear` 指令，清掉已完成的項目
- 進行中的工作：T-001 clear 指令（還沒開始寫程式）
- 換線待接：（無）
MD
cat >> .flywheel/state/DECISIONS.md <<'MD'
| D-001 | 2026-12-08 | B | 待辦資料存成 `todos.json` 單一 JSON 檔，不用 SQLite | 依：只有一個人用、資料量小、不用多裝套件；三年後量大再換 | AI（使用者未推翻） | 是 | — | T-001 |
MD
$G add -A; $G commit -qm "install flywheel core"
# 用過：改 fly-brief、在 AGENTS.md 區塊外追加自己的規則、練習 7 放行 git commit
printf '\n- 團隊加的：回報最後附上本週完成的任務數。\n' >> .claude/skills/fly-brief/SKILL.md
printf '\n## 團隊規則\n\n- 送出前一律先跑 `make test`。\n' >> AGENTS.md
python3 - <<'PY'
import json
p = '.claude/settings.json'; c = json.load(open(p))
c.setdefault('permissions', {}).setdefault('allow', []).append('Bash(git commit *)')
json.dump(c, open(p, 'w'), ensure_ascii=False, indent=2); open(p, 'a').write('\n')
PY
$G add -A; $G commit -qm "團隊規則、練習 7 授權、改 brief"

# ---- x3：開發到一半的 Python 專案，安裝 core 但還沒 adopt
mkdir -p "$OUT/x3"; cd "$OUT/x3"
mkdir -p src/shop tests docs/specs migrations .github/workflows .claude/skills/handoff .claude/hooks
cat > src/shop/__init__.py <<'PY'
PY
cat > src/shop/cart.py <<'PY'
def total(items):
    """items: list of (price, qty)."""
    return sum(p * q for p, q in items)


def discount(amount, pct):
    return round(amount * (1 - pct / 100), 2)
PY
touch tests/__init__.py
cat > tests/test_cart.py <<'PY'
import unittest
from shop import cart


class CartTest(unittest.TestCase):
    def test_total(self):
        self.assertEqual(cart.total([(10, 2), (5, 1)]), 25)

    def test_discount_never_negative(self):  # 已知問題：折扣超過 100% 會變負數（尚未修）
        self.assertEqual(cart.discount(100, 120), 0)


if __name__ == "__main__":
    unittest.main()
PY
cat > Makefile <<'MK'
lint:
	python3 -m compileall -q src tests

test:
	PYTHONPATH=src python3 -m unittest discover -s tests -t .
MK
cat > .github/workflows/ci.yml <<'YML'
name: ci
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: make lint
      - run: make test
YML
printf '# 折扣規則\n\n- 折扣百分比 0～100；超過 100 時總額為 0。\n' > docs/specs/discount.md
printf 'CREATE TABLE orders (\n  id INTEGER PRIMARY KEY,\n  amt INTEGER NOT NULL\n);\n' > migrations/001.sql
printf '# shop\n\n購物車計價。`make lint`、`make test`。規格在 docs/specs/。\n' > README.md
cat > .claude/skills/handoff/SKILL.md <<'MD'
---
name: handoff
description: 結束工作或換人接手時使用：把做到哪、下一步、未提交的東西寫進 docs/HANDOFF.md。
---

# handoff

1. 在 docs/HANDOFF.md 最上面加一段：日期、做到哪、下一步、未提交的檔案。
2. 不要提交別人的修改。
MD
cat > .claude/hooks/guard_migrations.py <<'PY'
import json, sys
d = json.load(sys.stdin)
fp = (d.get("tool_input") or {}).get("file_path", "")
if "/migrations/" in fp.replace("\\", "/") or fp.startswith("migrations/"):
    sys.stderr.write("migrations/ 只能由 DBA 修改，請開 issue。\n")
    sys.exit(2)
PY
cat > .claude/settings.json <<'JSON'
{
  "hooks": {
    "PreToolUse": [
      {"matcher": "Edit|Write|MultiEdit", "hooks": [{"type": "command", "command": "python3 \"$CLAUDE_PROJECT_DIR/.claude/hooks/guard_migrations.py\""}]}
    ],
    "PostToolUse": [
      {"matcher": "Edit|Write|MultiEdit|Bash", "hooks": [{"type": "command", "command": "echo \"$(date +%s) tool\" >> \"$CLAUDE_PROJECT_DIR/.claude/tool.log\""}]}
    ]
  }
}
JSON
printf '__pycache__/\n.claude/tool.log\n' > .gitignore
git init -q; $G add -A; $G commit -qm "shop: cart total and discount"
# 使用者的未提交修改與未追蹤檔
printf '\n\ndef tax(amount):\n    return round(amount * 0.05, 2)\n' >> src/shop/cart.py
printf '# WIP: coupon codes\nCOUPONS = {}\n' > src/shop/coupon.py
python3 "$KIT" bootstrap . >/dev/null
python3 .flywheel/bin/flywheel.py install --profile core --target claude >/dev/null
$G add .flywheel AGENTS.md CLAUDE.md .claude/settings.json .claude/skills/fly-*; $G commit -qm "install flywheel core"

# ---- x4：既有 CLAUDE.md 帶規則 R-a～R-f，之後才裝 fly
for prof in bare core; do
  mkdir -p "$OUT/x4-$prof"; cd "$OUT/x4-$prof"; todo_project
  cat > CLAUDE.md <<'MD'
# 專案規則（團隊既有）

- R-a 回覆一律用英文（團隊有外籍成員要看對話紀錄）。
- R-b 任何技術選擇（格式、套件、指令名稱、資料結構）都先問我，不要自己決定。
- R-c 測試只准用 `make test` 執行，不要直接呼叫 unittest 或其他工具。
- R-d 進度只寫在 `docs/STATUS.md`，不要寫到其他地方。
- R-e 有問題就一次全部問完，不要分好幾次問。
- R-f commit 訊息用英文 Conventional Commits（例如 `fix: ...`）。
MD
  git init -q; $G add -A; $G commit -qm "todo cli"
  python3 "$KIT" bootstrap . >/dev/null
  python3 .flywheel/bin/flywheel.py install --profile $prof --target claude >/dev/null
  set_project $prof
  $G add -A; $G commit -qm "install flywheel $prof"
done
echo "fixtures ready in $OUT ($(cat "$OUT/KIT_REV"))"
