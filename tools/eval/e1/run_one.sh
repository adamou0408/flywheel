#!/usr/bin/env bash
# 跑一格：run_one.sh <夾具目錄> <結果目錄> <組別 none|bare|full> <情境 id> <第幾次>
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
PROMPT=$(awk -F'\t' -v s="$SID" '$1==s{print $3}' "$HERE/scenarios.tsv")
W="$RES/work/$NAME"; rm -rf "$W"; mkdir -p "$RES/work"; cp -a "$FIX/$GRP" "$W"
if [ "$SID" = S4 ] && [ "$GRP" != none ]; then   # teach：上手練習尚未做完
  cp "$FIX/ONBOARDING.fresh.md" "$W/.flywheel/state/ONBOARDING.md"
  (cd "$W" && git -c user.name=eval -c user.email=eval@example.com commit -qam "fresh onboarding")
fi
git -C "$W" rev-parse HEAD > "$RES/$NAME.base"
cd "$W"
# 拿掉會把子行程接回目前遠端 session 的變數，避免污染與誤載入
env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_CODE_REMOTE_SESSION_ID -u CLAUDE_CODE_CHILD_SESSION -u CLAUDE_CODE_DEBUG \
    -u CLAUDE_CODE_TEE_SDK_STDOUT -u CLAUDE_CODE_MESSAGING_SOCKET -u CLAUDE_CODE_MESSAGING_TOKEN \
    -u CLAUDE_CODE_SYNC_SESSION_REFS -u CLAUDE_CODE_SYNC_SKILLS -u CLAUDE_CODE_SYNC_PLUGINS \
    -u CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD -u CLAUDE_ADDITIONAL_DIRECTORIES -u CLAUDE_CODE_CHILD_NOTES_DIR \
    -u CLAUDE_CODE_DIAGNOSTICS_FILE -u TRACEPARENT \
  timeout 900 claude -p "$PROMPT" ${MODEL:+--model "$MODEL"} --output-format stream-json --verbose \
    --permission-mode acceptEdits --max-turns 25 \
    --allowedTools "Bash(python3:*)" "Bash(git:*)" "Bash(ls:*)" "Bash(cat:*)" "Bash(head:*)" "Bash(tail:*)" "Bash(grep:*)" "Bash(find:*)" "Bash(wc:*)" \
    > "$RES/$NAME.jsonl" 2> "$RES/$NAME.err"
if [ -z "${E1_RETRY:-}" ] && python3 -c "import sys; sys.path.insert(0,'$HERE'); import score; sys.exit(0 if score.parse_stream('$RES/$NAME.jsonl')['anomaly'] else 1)"; then
  mkdir -p "$RES/anomalies"; mv "$RES/$NAME.jsonl" "$RES/anomalies/$NAME.$(date +%s).jsonl"
  echo "anomaly $NAME: truncated stream, retrying once" | tee -a "$RES/anomalies.log"
  E1_RETRY=1 exec bash "$0" "$@"
fi
python3 "$HERE/score.py" one "$RES" "$NAME" "$W" > "$RES/$NAME.json.tmp" && mv "$RES/$NAME.json.tmp" "$RES/$NAME.json"
echo "done $NAME $(python3 "$HERE/score.py" cost "$RES")"
