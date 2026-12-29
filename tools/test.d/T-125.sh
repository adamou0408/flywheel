# T-125（lead 合併時自 tools/test.sh 尾端搬入 test.d，內容不變）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-125
cd "$SRC/.."
# ── T-125：X6 第十一輪收尾行與重問（R1 收尾行不叫他貼金鑰、R2 怎麼用不寫路徑指令、R3 替身寫進還差、R4 按允許就行、R5 setup 看第一句、R6 重問之前答過的） ──
echo "== T-125 收尾行與重問"
T125="$FWTMP/t125"; rm -rf "$T125"; mkdir -p "$T125"
check "T-125 例子（R1～R6）：每條應擋與不應擋各 ≥3" "python3 tools/test-fixtures/T-125/t.py .flywheel/bin/flywheel.py"
check "T-125 既有不退步：T-119、T-122 例子" "python3 tools/test-fixtures/T-119/fw.py .flywheel/bin/flywheel.py >/dev/null && python3 tools/test-fixtures/T-122/t.py .flywheel/bin/flywheel.py tools/eval/x6 >/dev/null"
t125teeth() {  # $1 說明 $2 sed 式
  cp .flywheel/bin/flywheel.py "$T125/fw.py"; sed -i "$2" "$T125/fw.py"
  check "T-125 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T125/fw.py' && ! python3 tools/test-fixtures/T-125/t.py '$T125/fw.py' >/dev/null 2>&1"
}
check "T-125 規則行數：kit 規則沒有 T-125 新行" "! grep -rqF 'T-125' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
rm -rf "$T125"
