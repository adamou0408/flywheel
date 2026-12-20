# T-127（lead 合併時自 tools/test.sh 尾端搬入 test.d，內容不變）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-127
cd "$SRC/.."
# ── T-127：回報程度 report（D-258）：milestone 時 lead 轉述子 session 進度擋一次 ──
echo "== T-127 回報程度只報里程碑"
T127="$FWTMP/t127"; rm -rf "$T127"; mkdir -p "$T127"
check "T-127 例子（R1～R5）：每條應擋／不應擋各 ≥3" "python3 tools/test-fixtures/T-127/t.py .flywheel/bin/flywheel.py >/dev/null"
check "T-127 R1：範本預設 report=milestone" "python3 -c \"import json;assert json.load(open('$SRC/kit/templates/project.json'))['report']=='milestone'\""
t127teeth() {  # $1 說明 $2 sed 式
  cp .flywheel/bin/flywheel.py "$T127/fw.py"; sed -i "$2" "$T127/fw.py"
  check "T-127 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T127/fw.py' && ! python3 tools/test-fixtures/T-127/t.py '$T127/fw.py' >/dev/null 2>&1"
}
t127teeth "R2 不看觸發來源" 's/    if not notify_turn(inp.get("transcript_path")):/    if False:/'
t127teeth "R2 不看真實紀錄的 origin 欄位" 's/ or turn_from_system(d):/:/'
t127teeth "改回白名單（沒看過的值當通知）" 's/return kind in SYSTEM_ORIGINS or/return kind not in (None, "human") or/'
t127teeth "把 textNotTyped 當通知" 's/return kind in SYSTEM_ORIGINS or/return d.get("textNotTyped") is True or kind in SYSTEM_ORIGINS or/'
t127teeth "R3 里程碑也擋" 's/or MILESTONE_RE.search(text)//'
t127teeth "R2 只看字樣不看短回覆" 's/return len(lines) <= 1 or any/return any/'
t127teeth "verbose 也擋" 's/or report_level() != "milestone"//'
t127teeth "R5 status 不顯示" 's/｜回報 {/｜{/'
check "T-127 規則行數：kit 規則沒有 T-127 新行" "! grep -rqF 'T-127' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
rm -rf "$T127"
