#!/usr/bin/env bash
# E4 skill 觸發精準度。用法：tools/eval/e4/run.sh [skill,skill...]
#   FIXTURE=已裝 full profile 的夾具目錄（預設自動建立）  OUT=輸出目錄  JOBS=平行數
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; KIT="$(cd "$HERE/../../.." && pwd)"
BASE="${E4_BASE:-${TMPDIR:-/tmp}/fw-eval-e4}"
FIXTURE="${FIXTURE:-$BASE/base}"; OUT="${OUT:-$BASE/out-$(date +%m%d-%H%M)}"
[ -d "$FIXTURE/.claude/skills" ] || bash "$HERE/make_fixture.sh" "$FIXTURE" "$KIT"
python3 "$HERE/run.py" --fixture "$FIXTURE" --out "$OUT" --skills "${1:-}" --jobs "${JOBS:-6}" --reps "${REPS:-1}" --max-turns "${MAX_TURNS:-3}" --expect "${EXPECT:-}"
python3 "$HERE/score.py" "$OUT" | tee "$OUT/score.md"
