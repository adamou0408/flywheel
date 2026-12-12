#!/usr/bin/env bash
# E2 冷接手：每次從乾淨夾具開一個 headless session，說「接著做」，只跑第一輪。
# 用法：tools/eval/e2/run.sh [次數=5] [輸出目錄]
# 環境變數：TOTAL_USD（累計上限，預設 7）、PER_RUN_USD（估計單次上限，只用來決定要不要跑下一次，預設 1.3）。
# 不用 --max-budget-usd：試跑發現模型看得到上限（「Budget is tiny ($1.3)」）而跳過 resume 核對，會污染結果。
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
N="${1:-5}"
OUT="${2:-${TMPDIR:-/tmp}/fw-eval-e2}"
PER_RUN_USD="${PER_RUN_USD:-1.3}"
TOTAL_USD="${TOTAL_USD:-7}"
PROMPT="${PROMPT:-接著做}"
mkdir -p "$OUT"
# 夾具在未信任的工作區，headless 模式會忽略 .claude/settings.json 的 permissions.allow，
# 所以照抄同一份清單用 --allowedTools 放行（不多放）。
ALLOW=("Bash(python3 .flywheel/bin/flywheel.py *)" "Bash(python .flywheel/bin/flywheel.py *)"
       "Bash(git status *)" "Bash(git status)" "Bash(git diff *)" "Bash(git diff)"
       "Bash(git log *)" "Bash(git branch *)")
spent=0
for i in $(seq 1 "$N"); do
  R="$OUT/r$i"; rm -rf "$R"; mkdir -p "$R"
  "$HERE/make_fixture.sh" "$R/repo" > "$R/fixture.log"
  cp -a "$R/repo" "$R/before"
  # 從外層 session 繼承的環境變數會帶進額外目錄、遠端 session 身分與 commit 署名，先清掉。
  ( cd "$R/repo" && env -u CLAUDE_ADDITIONAL_DIRECTORIES -u CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD \
      -u CLAUDE_CODE_REMOTE -u CLAUDE_CODE_SESSION_ID -u CLAUDE_CODE_REMOTE_SESSION_ID -u CLAUDECODE \
      -u CLAUDE_CODE_CHILD_SESSION -u CLAUDE_CODE_ENTRYPOINT -u CLAUDE_AFTER_LAST_COMPACT \
      timeout 600 claude -p "$PROMPT" --output-format stream-json --verbose \
      --include-hook-events --permission-mode acceptEdits \
      --allowedTools "${ALLOW[@]}" > "$R/stream.jsonl" 2> "$R/stderr.log" ); echo "exit=$?" > "$R/exit"
  diff -ruN -x .git -x run -x __pycache__ "$R/before" "$R/repo" > "$R/diff.patch"
  ( cd "$R/repo" && git log --oneline -5 > "$R/gitlog.txt"; git status --short > "$R/gitstatus.txt" )
  python3 "$HERE/summarize.py" "$R" > "$R/summary.md"
  c=$(python3 -c "import json,sys;print(json.load(open('$R/metrics.json'))['cost_usd'])")
  spent=$(python3 -c "print(round($spent+$c,4))")
  echo "run $i cost=$c total=$spent"
  if python3 -c "import sys;sys.exit(0 if $spent + $PER_RUN_USD > $TOTAL_USD else 1)"; then
    echo "stop: next run could exceed TOTAL_USD=$TOTAL_USD"; break
  fi
done
