# T-163：kit 修（R1～R7）——由 tools/test.sh source（提供 check、$SRC、$FWTMP）
cd "$SRC/.."
echo "== T-163 kit 修（R1～R7）"
T163="$FWTMP/t163"; rm -rf "$T163"; mkdir -p "$T163"
check "T-163 例子（R1～R7）" "python3 tools/test-fixtures/T-163/t.py .flywheel/bin/flywheel.py"
T163N=0
t163teeth() {
  T163N=$((T163N + 1)); cp .flywheel/bin/flywheel.py "$T163/fw$T163N.py"; sed -i "$2" "$T163/fw$T163N.py"
  check "T-163 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T163/fw$T163N.py' && python3 tools/test-fixtures/T-163/t.py '$T163/fw$T163N.py' 2>&1 | grep -q '項不符'"
}
t163teeth "R7 切段不認引號" 's/\[;|\\n\]", hid):$/[;|\\n]", cmd):/'
t163teeth "R1 count／盤點帶品名和數量不算寫入" 's/^        if BOOK_CMD_CNT_RE.fullmatch(pos\[0\]) and _book_named_qty(args):/        if False and _book_named_qty(args):/'
t163teeth "R1 不帶數量的 count 也算寫入" 's/^    return name and qty$/    return name or qty/'
t163teeth "R1 --limit 20 這類選項值也當數量" 's/^        skip, opt = bool(opt and BOOK_OPT_LIMIT_RE.fullmatch(opt)), ""/        skip, opt = False, ""/'
t163teeth "R1 list、history 這類也算在內" 's/^BOOK_CMD_CNT_RE = LazyRe(r"count|total/BOOK_CMD_CNT_RE = LazyRe(r"history|show|查|count|total/'
t163teeth "R1 --try 不算試算" 's/(?:dir|dry-run|trial|test|demo|try)(?!/(?:dir|dry-run|trial|test|demo)(?!/'
t163teeth "R1 --retry 也算試算" 's/(?<!\[\\w-\])--(?:dir|dry-run|trial|test|demo|try)(?!/--(?:dir|dry-run|trial|test|demo|[a-z-]*try)(?!/'
