#!/usr/bin/env bash
# 建 E4 夾具：空 git 專案 → bootstrap → install --profile full --target claude → 放入「開發到一半」的狀態檔。
# 用法：make_fixture.sh <目錄> <kit repo>
set -euo pipefail
DIR="$1"; KIT="$2"; HERE="$(cd "$(dirname "$0")" && pwd)"
rm -rf "$DIR"; mkdir -p "$DIR"; cd "$DIR"
git init -q; echo "# 小專案：讓社區媽媽登記團購" > README.md
python3 "$KIT/.flywheel/bin/flywheel.py" bootstrap . >/dev/null
# 注意：沒有 .claude/ 時 --target auto 會判成 generic、不裝 skill，所以明確指定 claude
python3 .flywheel/bin/flywheel.py install --profile full --target claude >/dev/null
cp -r "$HERE/seed/." .flywheel/state/
git add -A; git -c user.email=e4@local -c user.name=e4 commit -qm fixture
ls .claude/skills | grep -c '^fly-' | xargs echo "fly skills:"
