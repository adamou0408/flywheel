#!/usr/bin/env bash
# X6 情境矩陣評測。用法：tools/eval/noenv.sh bash tools/eval/x6/run.sh <kit commit> <工作目錄>
#   X6_S="S01 S02 …"（預設原 12 個 S01～S12；S07b 等補充情境要用 X6_S 明列才跑，D-268）　X6_N=3（每情境次數）　X6_PAR=3（平行數）　X6_JUDGE=1（跑遮蔽評審）
#   X6_LEAD_MODEL=claude-sonnet-5-6（受測模型，預設同第二十輪；換模型就不能和前一輪直接比，T-171）
#   已有 <名稱>.json 的格子不重跑；結束時把原始輸出打包成 <工作目錄>/raw.tar.gz；不設花費上限（設計見 specs/eval/X6-design.md）。
set -euo pipefail
REV=${1:?kit commit}; D=${2:?工作目錄}
HERE=$(cd "$(dirname "$0")" && pwd); F=$D/fixtures; R=$D/results; mkdir -p "$R"
[ -f "$F/KIT_REV" ] && grep -q "^$REV" "$F/KIT_REV" || bash "$HERE/make_fixture.sh" "$REV" "$F"
python3 "$HERE/score6.py" selftest "$F"
# T-164 R1（D-386）：先試叫一輪，系統脈絡裡有真實 email 就停在這裡（set -e），一格都不跑
python3 "$HERE/clean_id.py" preflight "$D/preflight"
LIST=${X6_S:-$(cd "$HERE/scenarios" && ls S[0-9][0-9].json | sed 's/\.json$//' | tr '\n' ' ')}
jobs=$( (for s in $LIST; do for i in $(seq 1 "${X6_N:-3}"); do echo "$s $i"; done; done) )
echo "$jobs" | xargs -P "${X6_PAR:-3}" -L 1 python3 "$HERE/run_one.py" "$F" "$R"
[ "${X6_JUDGE:-1}" = 1 ] && python3 "$HERE/judge.py" "$R"
python3 "$HERE/score6.py" table "$R"
# D-198：每格原始輸出（lead*.jsonl、模擬使用者、評審）壓成 $D/raw.tar.gz；結果檔要寫明這個路徑
python3 "$HERE/score6.py" pack "$R" "$D/raw.tar.gz" >/dev/null
echo "原始輸出：$D/raw.tar.gz（$(du -h "$D/raw.tar.gz" | cut -f1)）"
