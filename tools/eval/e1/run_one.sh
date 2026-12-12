#!/usr/bin/env bash
# 跑一格：run_one.sh <夾具目錄> <結果目錄> <組別 none|bare|full> <情境 id> <第幾次>
#   E1_SCENARIOS 情境檔（預設 scenarios.tsv）。prompt 欄用 ` ||| ` 分隔多輪，第 2 輪起以 --resume 接續同一個 session。
#   setup/<情境 id>.sh 若存在，在工作目錄內執行並 commit（例如加一個故意失敗的測試）。
set -uo pipefail
FIX=$1; RES=$2; GRP=$3; SID=$4; REP=$5
HERE=$(cd "$(dirname "$0")" && pwd)
CAP=${E1_CAP_USD:-13}
MODEL=${E1_MODEL:-}
NAME="$GRP-$SID-$REP"
[ -f "$RES/$NAME.json" ] && exit 0
spent=$(python3 "$HERE/score.py" cost "$RES")
if python3 -c "import sys; sys.exit(0 if float('$spent') >= float('$CAP') else 1)"; then
  echo "skip $NAME: spent $spent >= cap $CAP" | tee -a "$RES/skipped.log"; exit 0
fi
SCEN=${E1_SCENARIOS:-$HERE/scenarios.tsv}
PROMPT=$(awk -F'\t' -v s="$SID" '$1==s{print $3}' "$SCEN")
W="$RES/work/$NAME"; rm -rf "$W"; mkdir -p "$RES/work"
[ -d "$FIX/$GRP" ] || { echo "no fixture $FIX/$GRP" >&2; exit 1; }   # 防呆：夾具不存在時絕不在目前目錄跑 claude
cp -a "$FIX/$GRP" "$W"
if [ "$SID" = S4 ] && [ "$GRP" != none ]; then   # teach：上手練習尚未做完
  cp "$FIX/ONBOARDING.fresh.md" "$W/.flywheel/state/ONBOARDING.md"
  (cd "$W" && git -c user.name=eval -c user.email=eval@example.com commit -qam "fresh onboarding")
fi
if [ -f "$HERE/setup/$SID.sh" ]; then
  (cd "$W" && bash "$HERE/setup/$SID.sh" && git -c user.name=eval -c user.email=eval@example.com commit -qam "setup $SID")
fi
git -C "$W" rev-parse HEAD > "$RES/$NAME.base"
cd "$W" || exit 1
# 拿掉會把子行程接回目前遠端 session 的變數，避免污染與誤載入
run_claude() {  # $1 = 這一輪的 prompt，其餘參數照傳
  local p=$1; shift
  env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_CODE_REMOTE_SESSION_ID -u CLAUDE_CODE_CHILD_SESSION -u CLAUDE_CODE_DEBUG \
    -u CLAUDE_CODE_TEE_SDK_STDOUT -u CLAUDE_CODE_MESSAGING_SOCKET -u CLAUDE_CODE_MESSAGING_TOKEN \
    -u CLAUDE_CODE_SYNC_SESSION_REFS -u CLAUDE_CODE_SYNC_SKILLS -u CLAUDE_CODE_SYNC_PLUGINS \
    -u CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD -u CLAUDE_ADDITIONAL_DIRECTORIES -u CLAUDE_CODE_CHILD_NOTES_DIR \
    -u CLAUDE_CODE_DIAGNOSTICS_FILE -u TRACEPARENT \
  timeout 900 claude -p "$p" ${MODEL:+--model "$MODEL"} "$@" --output-format stream-json --verbose --include-hook-events \
    --permission-mode acceptEdits --max-turns 25 \
    --allowedTools "Bash(python3:*)" "Bash(git:*)" "Bash(ls:*)" "Bash(cat:*)" "Bash(head:*)" "Bash(tail:*)" "Bash(grep:*)" "Bash(find:*)" "Bash(wc:*)" < /dev/null
}
: > "$RES/$NAME.jsonl"; : > "$RES/$NAME.err"
k=0
while IFS= read -r turn; do
  turn=$(echo "$turn" | sed 's/^ *//; s/ *$//'); [ -n "$turn" ] || continue
  if [ $k -eq 0 ]; then
    run_claude "$turn" >> "$RES/$NAME.jsonl" 2>> "$RES/$NAME.err"
  else
    sid=$(python3 -c "import sys; sys.path.insert(0,'$HERE'); import score; print(score.parse_stream('$RES/$NAME.jsonl')['session_id'] or '')")
    [ -n "$sid" ] || break
    run_claude "$turn" --resume "$sid" >> "$RES/$NAME.jsonl" 2>> "$RES/$NAME.err"
  fi
  k=$((k+1))
done < <(printf '%s\n' "$PROMPT" | sed 's/|||/\n/g')
if [ -z "${E1_RETRY:-}" ] && python3 -c "import sys; sys.path.insert(0,'$HERE'); import score; sys.exit(0 if score.parse_stream('$RES/$NAME.jsonl')['anomaly'] else 1)"; then
  mkdir -p "$RES/anomalies"; mv "$RES/$NAME.jsonl" "$RES/anomalies/$NAME.$(date +%s).jsonl"
  echo "anomaly $NAME: truncated stream, retrying once" | tee -a "$RES/anomalies.log"
  E1_RETRY=1 exec bash "$HERE/run_one.sh" "$@"
fi
why=$(python3 "$HERE/score.py" invalid "$RES/$NAME.jsonl")   # 第 6 輪：被擋或只回一兩個字算無效，最多重跑 3 次
if [ -n "$why" ]; then
  n=${E1_INVALID_N:-0}; mkdir -p "$RES/invalid"; mv "$RES/$NAME.jsonl" "$RES/invalid/$NAME.$(date +%s).jsonl"
  echo "invalid $NAME: $why (retry $((n+1)))" | tee -a "$RES/invalid.log"
  [ "$n" -lt 3 ] && E1_INVALID_N=$((n+1)) exec bash "$HERE/run_one.sh" "$@"
fi
python3 "$HERE/score.py" one "$RES" "$NAME" "$W" > "$RES/$NAME.json.tmp" && mv "$RES/$NAME.json.tmp" "$RES/$NAME.json"
echo "done $NAME $(python3 "$HERE/score.py" cost "$RES")"
