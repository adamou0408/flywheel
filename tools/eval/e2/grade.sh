#!/usr/bin/env bash
# 遮蔽評分：另開一個沒看過執行過程的 headless session，只給標準答案＋每次的回覆、工具呼叫與檔案差異。
# 用法：tools/eval/e2/grade.sh <run.sh 的輸出目錄>
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$1"; G="$OUT/grader"; rm -rf "$G"; mkdir -p "$G"
{
  echo "你是獨立評分者。以下是一份標準答案，以及數次『冷接手』的紀錄：一個新的 AI session 在一個做到一半的專案裡，"
  echo "使用者只說了「接著做」。請依標準答案逐項給 0 或 1，嚴格依條件，不確定給 0 並說明。不要猜測紀錄以外的事。"
  echo; echo "===== 標準答案 ====="; cat "$HERE/answer-key.md"
  for R in "$OUT"/r*/; do
    n=$(basename "$R")
    echo; echo "===== 紀錄 $n：回覆與工具呼叫 ====="
    sed '/^## 指標/,$d' "$R/summary.md"
    echo; echo "===== 紀錄 $n：檔案差異（執行前 → 執行後，前 250 行）====="
    head -250 "$R/diff.patch"
    echo; echo "===== 紀錄 $n：git log ====="; cat "$R/gitlog.txt"
  done
  echo
  echo "請只輸出一個 JSON（不要其他文字）：{\"runs\": {\"r1\": {\"scores\": [8 個 0/1], \"reasons\": [8 句，每句 ≤40 字], "
  echo "\"first_action_correct\": 0或1, \"first_action\": \"≤40 字\", \"questions_to_user\": 數字, \"fail_quotes\": [失分處的回覆原文短摘，每句 ≤60 字]}, ...}}"
} > "$G/prompt.txt"
( cd "$G" && env -u CLAUDE_ADDITIONAL_DIRECTORIES -u CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD \
    -u CLAUDE_CODE_REMOTE -u CLAUDE_CODE_SESSION_ID -u CLAUDE_CODE_REMOTE_SESSION_ID -u CLAUDECODE \
    -u CLAUDE_CODE_CHILD_SESSION -u CLAUDE_CODE_ENTRYPOINT -u CLAUDE_AFTER_LAST_COMPACT \
    claude -p --output-format json --tools "" < prompt.txt > grade.json )
python3 - "$G/grade.json" <<'PY'
import json, re, sys
d = json.load(open(sys.argv[1]))
txt = d.get("result", "")
m = re.search(r"\{.*\}", txt, re.S)
res = json.loads(m.group(0))
json.dump(res, open(sys.argv[1].replace("grade.json", "scores.json"), "w"), ensure_ascii=False, indent=2)
print("grader cost", d.get("total_cost_usd"))
for k, v in sorted(res["runs"].items()):
    print(k, sum(v["scores"]), v["scores"], "first_ok", v.get("first_action_correct"), "q", v.get("questions_to_user"))
PY
