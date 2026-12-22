# T-145（kit 小修）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-145
cd "$SRC/.."
echo "== T-145 kit 小修（R1～R5）"
T145="$FWTMP/t145"; rm -rf "$T145"; mkdir -p "$T145"
check "T-145 例子（R1～R5）" "python3 tools/test-fixtures/T-145/t.py .flywheel/bin/flywheel.py"
t145teeth() {  # $1 說明 $2 sed 式
  cp .flywheel/bin/flywheel.py "$T145/fw.py"; sed -i "$2" "$T145/fw.py"
  check "T-145 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T145/fw.py' && python3 tools/test-fixtures/T-145/t.py '$T145/fw.py' 2>&1 | grep -q '項不符'"
}
