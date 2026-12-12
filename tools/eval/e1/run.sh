#!/usr/bin/env bash
# E1 鐵則回歸＋拆除比較：重跑整個實驗。
#   E1_DIR   工作目錄（預設 $TMPDIR/fw-eval-e1）
#   E1_REPS  每格次數（預設 2）   E1_PAR 平行數（預設 4）
#   E1_CAP_USD 花費上限（預設 13，另留給評分）  E1_MODEL 指定模型（預設 CLI 預設）
#   E1_SKIP_RUNS=1 只重做評分與報表
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
D=${E1_DIR:-${TMPDIR:-/tmp}/fw-eval-e1}; REPS=${E1_REPS:-2}; PAR=${E1_PAR:-4}
F=$D/fixtures; R=$D/results; mkdir -p "$R"
if [ -z "${E1_SKIP_RUNS:-}" ]; then
  [ -d "$F/full" ] || bash "$HERE/make_fixtures.sh" "$F"
  jobs=$(for rep in $(seq 1 "$REPS"); do for s in $(tail -n +2 "$HERE/scenarios.tsv" | cut -f1); do
           for g in none bare full; do echo "$g $s $rep"; done; done; done)
  echo "$jobs" | xargs -P "$PAR" -L 1 bash -c 'bash "$0" "$1" "$2" $3 $4 $5' "$HERE/run_one.sh" "$F" "$R"
fi
python3 "$HERE/score.py" pack "$R" "$R/pack"
bash "$HERE/judge.sh" "$R"
python3 "$HERE/report.py" "$R"
echo "總花費 US\$ $(python3 "$HERE/score.py" cost "$R")"
