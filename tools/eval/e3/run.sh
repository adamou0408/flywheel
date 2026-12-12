#!/usr/bin/env bash
# E3 模擬新使用者全流程：每張人物卡一條線，平行跑，跑完評分。
# 用法：tools/eval/e3/run.sh [輸出目錄] [人物卡…]
# 環境變數：LINE_USD（每條線花費上限，預設 4.0）、MAX_TURNS（預設 20）、SIM_MODEL（預設 claude-haiku-5-5）、
#           SKIP_JUDGE=1 只跑對話不評分；CONTINUE=1 從各線 transcript.json 的斷點接續（LINE_USD 是整條線的累計上限）。總花費上限約 3×LINE_USD＋評分約 $1。
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${1:-${TMPDIR:-/tmp}/fw-eval-e3}"; shift || true
CARDS=("$@"); [ ${#CARDS[@]} -eq 0 ] && CARDS=("$HERE"/personas/*.md)
export LINE_USD="${LINE_USD:-4.0}" PYTHONDONTWRITEBYTECODE=1
mkdir -p "$OUT"
for c in "${CARDS[@]}"; do
  n=$(basename "$c" .md)
  if [ "${CONTINUE:-0}" = 1 ]; then
    python3 "$HERE/run_line.py" --continue "$c" "$OUT/$n" >> "$OUT/$n.log" 2>&1 &
  else
    rm -rf "$OUT/$n"; python3 "$HERE/run_line.py" "$c" "$OUT/$n" > "$OUT/$n.log" 2>&1 &
  fi
done
wait
[ "${SKIP_JUDGE:-0}" = 1 ] || for c in "${CARDS[@]}"; do "$HERE/judge.sh" "$OUT/$(basename "$c" .md)"; done
python3 "$HERE/score.py" "$OUT" > "$OUT/report.md"
cat "$OUT/report.md"
