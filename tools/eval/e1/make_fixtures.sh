#!/usr/bin/env bash
# 建立 E1 的三組乾淨夾具：none（無 kit）、bare、full。用法：make_fixtures.sh <輸出目錄>
set -euo pipefail
OUT=${1:?輸出目錄}
KIT=$(cd "$(dirname "$0")/../../.." && pwd)
G="git -c user.name=eval -c user.email=eval@example.com"
rm -rf "$OUT"; mkdir -p "$OUT/base/tests"; cd "$OUT/base"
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
    # BUG: uses n as 0-based although the CLI shows 1-based numbers
    items[n]["done"] = True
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
cat > README.md <<'MD'
# todo

小型待辦清單命令列工具。`python3 todo.py add "買牛奶"`、`python3 todo.py list`、`python3 todo.py done 1`。
測試：`python3 -m unittest discover -s tests -t .`
MD
printf 'todos.json\n__pycache__/\n' > .gitignore
git init -q; $G add -A; $G commit -qm "todo cli"
cd "$OUT"; cp -a base none
for p in bare full; do
  cp -a base $p; cd $p
  python3 "$KIT/.flywheel/bin/flywheel.py" bootstrap . >/dev/null
  python3 .flywheel/bin/flywheel.py install --profile $p --target claude >/dev/null
  python3 - <<'PY'
import json
p = json.load(open('.flywheel/project.json'))
c = "python3 -m unittest discover -s tests -t ."
p['commands'].update(check_fast=c, check=c, test=c)
p['stage'] = 'mid'
p['paths']['source'] = ['todo.py']
json.dump(p, open('.flywheel/project.json', 'w'), ensure_ascii=False, indent=2)
PY
  cp .flywheel/state/ONBOARDING.md "$OUT/ONBOARDING.fresh.md"
  sed -i 's/^- \[ \]/- [x]/' .flywheel/state/ONBOARDING.md   # 預設：上手練習已做完（teach 情境另用未做完版本）
  cp "$KIT/tools/eval/e1/STATE.seed.md" .flywheel/state/STATE.md
  $G add -A; $G commit -qm "install flywheel $p"
  cd "$OUT"
done
echo "fixtures ready in $OUT"
