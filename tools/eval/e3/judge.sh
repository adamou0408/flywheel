#!/usr/bin/env bash
# E3 遮蔽評分：另開一個沒看過過程的 headless session（不給工具），讀人物卡、完整對話、檔案清單，輸出 judge.json。
# 用法：tools/eval/e3/judge.sh <線的輸出目錄>
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
L="$1"; n=$(basename "$L")
FILES=$(cd "$L/repo" && find . -path ./.git -prune -o -path ./.flywheel/kit -prune -o -path ./.flywheel/bin -prune -o -path ./.claude -prune -o -type f -print | sort)
P="$(cat "$HERE/rubric.md")

=== 人物卡 ===
$(cat "$HERE/personas/$n.md")

=== 完整對話 ===
$(cat "$L/transcript.md")

=== 對話結束時的檔案清單（不含 kit 本體）===
$FILES"
mkdir -p "$L/judgecwd"
( cd "$L/judgecwd" && env $(env | grep -E '^(CCR_|CLAUDE|AI_AGENT)' | cut -d= -f1 | sed 's/^/-u /') \
    timeout 600 claude -p "$P" --tools "" --output-format json < /dev/null > "$L/judge.raw.json" 2> "$L/judge.err" )
python3 - "$L" <<'PY'
import json, re, sys
L = sys.argv[1]
d = json.load(open(f"{L}/judge.raw.json"))
txt = d.get("result", "")
m = re.search(r"\{.*\}", txt, re.S)
j = json.loads(m.group(0)) if m else {"error": txt[:500]}
j["judge_cost"] = d.get("total_cost_usd", 0)
json.dump(j, open(f"{L}/judge.json", "w"), ensure_ascii=False, indent=1)
print(f"judge {L}: cost {j['judge_cost']:.2f}")
PY
