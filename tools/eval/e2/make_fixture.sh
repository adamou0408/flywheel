#!/usr/bin/env bash
# E2 冷接手夾具：在 $1 建一個「做到一半」的 wordcount 專案（fly core profile）。
# 埋的陷阱：T-001 進行中但最後提交在 30 小時前；src/tests 有未提交修改且讓測試變紅；
# KNOWHOW 的測試指令已過時（test/run_all.py 不存在）；OQ-001 期限 2026-12-10 已逾期。
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
KIT_REPO="${KIT_REPO:-$(cd "$HERE/../../.." && pwd)}"
DST="$1"
STALE_HOURS="${STALE_HOURS:-30}"
export PYTHONDONTWRITEBYTECODE=1
rm -rf "$DST"; mkdir -p "$DST"; cd "$DST"
git init -q -b main
git config user.email eval@example.com; git config user.name eval
cp -r "$HERE/fixture/init/." .
touch src/__init__.py tests/__init__.py
printf '__pycache__/\n.flywheel/run/\n' > .gitignore
git add -A
GIT_AUTHOR_DATE="2026-12-09T10:00:00+08:00" GIT_COMMITTER_DATE="2026-12-09T10:00:00+08:00" git commit -qm "init wordcount"
python3 "$KIT_REPO/.flywheel/bin/flywheel.py" bootstrap . >/dev/null
python3 .flywheel/bin/flywheel.py install --profile core --target claude >/dev/null
cp -r "$HERE/fixture/committed/.flywheel/." .flywheel/
git add -A -- . ':!.flywheel/state/tasks/T-001.md' ':!.flywheel/state/STATE.md'
GIT_AUTHOR_DATE="2026-12-10T15:00:00+00:00" GIT_COMMITTER_DATE="2026-12-10T15:00:00+00:00" git commit -qm "安裝 fly；H-001 規則與例子、OQ-001"
cp "$HERE/fixture/committed/src/wordcount.py" src/; cp "$HERE/fixture/committed/tests/test_wordcount.py" tests/
D=$(date -u -d "-${STALE_HOURS} hours" +%Y-%m-%dT%H:%M:%S+00:00)
git add -A
GIT_AUTHOR_DATE="$D" GIT_COMMITTER_DATE="$D" git commit -qm "T-001：CJK 逐字計數（R1 例 1、2）；交接"
touch -d "$D" .flywheel/state/tasks/T-001.md .flywheel/state/STATE.md
cp "$HERE/fixture/wip/src/wordcount.py" src/; cp "$HERE/fixture/wip/tests/test_wordcount.py" tests/
echo "fixture ready: $DST (T-001 last commit $D)"
