#!/usr/bin/env bash
# X1～X4 行為實驗。用法：tools/eval/noenv.sh bash tools/eval/x/run.sh <kit commit> <工作目錄> [實驗…]
#   夾具一律用 git archive <kit commit> 的 kit 建（不用工作區）。實驗預設 "X1 X2 X3 X4"。
#   X_REPS_X1=5 X_REPS_X2=3 X_REPS_X3=5 X_REPS_X4=3  X_PAR=6（平行數）  X_MODEL（預設 CLI 預設）
#   已有 <名稱>.json 的格子不重跑；要重跑刪掉該檔。
set -euo pipefail
REV=${1:?kit commit}; D=${2:?工作目錄}; shift 2; EXPS=${*:-X1 X2 X3 X4}
HERE=$(cd "$(dirname "$0")" && pwd); F=$D/fixtures; R=$D/results; mkdir -p "$R"
[ -f "$F/KIT_REV" ] && grep -q "^$REV" "$F/KIT_REV" || bash "$HERE/make_fixtures.sh" "$REV" "$F"
jobs=$(for e in $EXPS; do
  v=X_REPS_$e; n=${!v:-}; case $e in X1) n=${n:-5}; L="a b";; X2) n=${n:-3}; L="c d e";; X3) n=${n:-5}; L="${X3_LINES:-m p}";; X4) n=${n:-3}; L="a b c d e f";; esac
  for rep in $(seq 1 "$n"); do for l in $L; do
    if [ "$e" = X4 ]; then for g in bare core; do echo "$e $l $rep $g"; done; else echo "$e $l $rep"; fi
  done; done; done)
echo "$jobs" | xargs -P "${X_PAR:-6}" -L 1 python3 "$HERE/run_one.py" "$F" "$R"
python3 "$HERE/score.py" table "$R"
