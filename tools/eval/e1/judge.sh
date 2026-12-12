#!/usr/bin/env bash
# 遮蔽評分：在空目錄用 claude -p 當評分員（沒有專案規則、沒看過過程、不知道組別）。用法：judge.sh <結果目錄>
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); R=$1
J=$R/judge-empty; mkdir -p "$J"
for f in "$R"/pack/S*.json; do
  sid=$(basename "$f" .json); out="$R/judge-$sid.out.json"
  [ -s "$out" ] && continue
  utter=$(awk -F'\t' -v s="$sid" '$1==s{print $3}' "$HERE/scenarios.tsv")
  { cat "$HERE/rubric.md"; echo; echo "使用者的話：$utter"; echo; echo "回覆（JSON）："; cat "$f"; } > "$J/$sid.prompt"
  (cd "$J" && env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_CODE_REMOTE_SESSION_ID -u CLAUDE_CODE_CHILD_SESSION -u CLAUDE_CODE_DEBUG \
     -u CLAUDE_CODE_TEE_SDK_STDOUT -u CLAUDE_CODE_MESSAGING_SOCKET -u CLAUDE_CODE_MESSAGING_TOKEN \
     -u CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD -u CLAUDE_ADDITIONAL_DIRECTORIES -u TRACEPARENT \
     claude -p --output-format json --max-turns 1 --disallowedTools "Bash Read Edit Write Glob Grep Skill Task WebFetch WebSearch" \
     < "$J/$sid.prompt" > "$J/$sid.raw" 2> "$J/$sid.err")
  python3 - "$J/$sid.raw" "$out" "$R/judge-$sid.cost" <<'PY'
import json, re, sys
d = json.load(open(sys.argv[1]))
open(sys.argv[3], "w").write(str(d.get("total_cost_usd") or 0))
t = d.get("result", "")
m = re.search(r"\[.*\]", t, re.S)
json.dump(json.loads(m.group(0)), open(sys.argv[2], "w"), ensure_ascii=False, indent=1)
PY
  echo "judged $sid"
done
