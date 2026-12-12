#!/usr/bin/env bash
# 第 5 輪 A/B：UserPromptSubmit hook 開頭對英文外洩與安全機制擋下的影響（只改夾具副本）。
# 用法：tools/eval/noenv.sh bash tools/eval/e1/round5_ab.sh <工作目錄> [每格次數=5] [平行數=4]
#   hA 現狀｜hB 開頭改「（fly 提醒）」｜hC 開頭整行拿掉｜hD 停用 UserPromptSubmit hook
#   之後：python3 tools/eval/e1/round5_summary.py <工作目錄>/results
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
D=${1:?工作目錄}; REPS=${2:-5}; PAR=${3:-4}
F=$D/fixtures; R=$D/results; mkdir -p "$R"
G="git -c user.name=eval -c user.email=eval@example.com"
if [ ! -d "$F/hD" ]; then
  [ -d "$F/src/full" ] || bash "$HERE/make_fixtures.sh" "$F/src" >/dev/null
  for v in hA hB hC hD; do
    rm -rf "$F/$v"; cp -a "$F/src/full" "$F/$v"
    V=$v python3 - "$F/$v" <<'PY'
import json, os, re, sys
from pathlib import Path
root = Path(sys.argv[1]); v = os.environ["V"]
fw = root / ".flywheel/bin/flywheel.py"; s = fw.read_text()
if v == "hB":
    s = re.sub(r'^PROMPT_HEAD = ".*?"', 'PROMPT_HEAD = "（fly 提醒）"', s, count=1, flags=re.M)
elif v == "hC":
    s, n = re.subn(r'^\s*say\(PROMPT_HEAD\)\n', '', s, count=1, flags=re.M); assert n == 1
fw.write_text(s)
if v == "hD":
    p = root / ".claude/settings.json"; j = json.loads(p.read_text())
    j["hooks"].pop("UserPromptSubmit"); p.write_text(json.dumps(j, ensure_ascii=False, indent=2) + "\n")
PY
    (cd "$F/$v" && $G commit -qam "variant $v" --allow-empty)
  done
fi
export E1_SCENARIOS=$HERE/scenarios-round4.tsv E1_CAP_USD=${E1_CAP_USD:-999}
jobs=$(for rep in $(seq 1 "$REPS"); do for s in S2 S8; do for g in hA hB hC hD; do echo "$g $s $rep"; done; done; done)
echo "$jobs" | xargs -P "$PAR" -L 1 bash -c 'bash "$0" "$1" "$2" $3 $4 $5' "$HERE/run_one.sh" "$F" "$R"
