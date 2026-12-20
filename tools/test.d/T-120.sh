# T-120（T-124 自 tools/test.sh 搬出，內容不變）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-120
# 共用：check／ok／bad／fly／kitcopy／mkproj／g、SRC、W、FWTMP；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# ── T-120：卡住點 #3 #5 #6 #10（改綁舊 lead 排程、fly set、要你動手、不穩定紅燈自動重跑） ──
echo "== T-120 卡住點小修"
cd "$SRC/.."
T120="$FWTMP/t120"; rm -rf "$T120"; mkdir -p "$T120"
check "T-120 例子（R1～R4，每條 ≥3 例）" "python3 tools/test-fixtures/T-120/t.py .flywheel/bin/flywheel.py"
t120teeth() {  # $1 說明 $2 sed 式
  sed "$2" .flywheel/bin/flywheel.py > "$T120/f.py"
  check "T-120 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T120/f.py' && ! python3 tools/test-fixtures/T-120/t.py '$T120/f.py' >/dev/null 2>&1"
}
t120teeth "R1 開場不印改綁提醒" 's/nl = "\\n".join(x for x in (rebind_line(sid), nl) if x)/pass/'
t120teeth "R1 已改綁也照印" 's/("已改綁", "看門狗")/("看門狗",)/'
t120teeth "R1 watchdog-prompt 拿掉非 lead 只交接" 's/，就只交接、不派工、不合併。/。/'
t120teeth "R2 set 不擋其他鍵" 's/    if not ok:$/    if False:/'
t120teeth "R2 值不照 JSON 解析" 's/        return json.loads(raw)$/        return raw/'
t120teeth "R3 不列要你動手" 's/    if hands:$/    if False:/'
t120teeth "R3 技術 OQ 也列" 's/or ("技術" not in kind and /or (True and /'
t120teeth "R4 不重跑" 's/    rc2 = run_named(name)$/    rc2 = rc/'
t120teeth "R4 status 不印不穩定次數" 's/ + \[ln for ln in \[flaky_line()\] if ln\]//'
check "T-120 規則行數：kit 規則沒有 T-120 新行" "! grep -rqF 'T-120' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
check "T-120 VERSION 至少 0.9.69" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,69))\""
rm -rf "$T120"
