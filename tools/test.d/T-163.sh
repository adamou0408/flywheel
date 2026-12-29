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
t163teeth "R2 肯定回答、直接記都不算確認" 's/^        if try_yes(a, u) or try_direct(u):/        if False:/'
t163teeth "R2 二選一問句只回「好」也算確認" 's/ and not re.search(r"還是|試|假|練習|不|沒|別", TRY_ABA_RE.sub("", q)))$/)/'
t163teeth "R2 AI 沒問真假，他說「對，記吧」也算" 's/^        return bool(real or re.search(r"記|寫進|入帳", q))/        return True/'
t163teeth "R2 在問刪不刪，回「好」也算" 's/^    if re.search(r"刪|改回|取消|清掉|還原|退", q) or (/    if (/'
t163teeth "R2 只說「直接記」沒給數量也算" 's/^    return bool(qty or TRY_NOASK_RE.search(n) or book_entry(u))$/    return True/'
t163teeth "R2 小句裡有「直接記」就算（不要直接記、老闆說直接記）" 's/^            m = TRY_DIRECT_CL_RE.fullmatch(c.strip())$/            m = TRY_DIRECT_CL_RE.search(c)/'
t163teeth "R2 條件句、反悔的「直接記」也算" 's/^    if TRY_DIRECT_NO_RE.search(n) or /    if /'
t163teeth "R2 問句的「直接記」也算" 's/ or TRY_DIRECT_Q_RE.search(n\[n.index("直接"):\]):$/:/'
t163teeth "R2 問「之後再記嗎」回好也算" 's/^    if TRY_YES_WAIT_RE.search(q):/    if False:/'
t163teeth "R2 回「是喔」也算" 's/^    if TRY_YES_OH_RE.fullmatch(n):$/    if False:/'
t163teeth "R2 帶試字、說下次的「直接記」也算" 's/ or len(n) > 300 or try_said(u) or TRY_LATER_RE.search(n):$/ or len(n) > 300:/'
t163teeth "R2 「直接記」後面接別的字也算（直接記在副本、直接記 15 盒不對）" 's/^                          r"(?:就好了?|就可以了?|就行了?|就對了)?\[啦吧喔哦啊嘛呀\]\*" + TRY_NOASK_TAIL)$/                          r".*")/'
t163teeth "R2 他說直接記還提醒先問" 's/^    if try_direct(text):  # T-163 R2：他明說直接記，不再提醒先問/    if False:/'
t163teeth "R2 回答數量時說直接記還提醒先問" 's/^    if try_direct(text):  # T-163 R2$/    if False:/'
# R5：例句不拿他店裡真的品名配 999；他已報數字或急著記帳時不提練習（提醒行，不加新擋）
