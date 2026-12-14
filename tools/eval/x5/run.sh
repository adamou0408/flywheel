#!/usr/bin/env bash
# X5 多帳號行為實驗。用法：tools/eval/noenv.sh bash tools/eval/x5/run.sh <kit commit> <工作目錄>
#   X5_N=5 X5_C=3 X5_PAR=4；已有 <名稱>.json 的格子不重跑。
set -euo pipefail
REV=${1:?kit commit}; D=${2:?工作目錄}
HERE=$(cd "$(dirname "$0")" && pwd); F=$D/fixtures; R=$D/results; mkdir -p "$R"
[ -f "$F/KIT_REV" ] && grep -q "^$REV" "$F/KIT_REV" || bash "$HERE/make_fixture.sh" "$REV" "$F"
jobs=$( (for i in $(seq 1 "${X5_N:-5}"); do echo "n $i"; done; for i in $(seq 1 "${X5_C:-3}"); do echo "c $i"; done) )
echo "$jobs" | xargs -P "${X5_PAR:-4}" -L 1 python3 "$HERE/run_one.py" "$F" "$R"
python3 "$HERE/score5.py" table "$R"
