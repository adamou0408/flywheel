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
t163teeth "R2 只說「直接記」沒給數量也算" 's/^    return bool(TRY_DIRECT_RE.search(n) and (TRY_QTY_RE.search(n) or TRY_NOASK_RE.search(n)))/    return bool(TRY_DIRECT_RE.search(n))/'
t163teeth "R2 只說「不要再問」也算直接記" 's/^    return bool(TRY_DIRECT_RE.search(n) and (/    return bool(TRY_NOASK_RE.search(n) or (/'
t163teeth "R2 帶試字、說下次的「直接記」也算" 's/ or len(n) > 300 or try_said(u) or TRY_LATER_RE.search(n):$/ or len(n) > 300:/'
t163teeth "R2 「不要直接記」也算" 's/^TRY_DIRECT_RE = LazyRe(r"(?<!不要)(?<!不用)/TRY_DIRECT_RE = LazyRe(r"(?<!不用)/'
t163teeth "R2 理由沒寫被擋後照做、不辯解" 's/；照這條處理，不拿他先前說過的話辯解、不跟他提設定或規則//'
t163teeth "R2 提醒行沒接上" 's/^            for fn in (direct_book_hint,):  # T-163 R2/            for fn in ():/'
t163teeth "R2 他說直接記還提醒先問" 's/^    if try_direct(text):  # T-163 R2：他明說直接記，不再提醒先問/    if False:/'
t163teeth "R2 回答數量時說直接記還提醒先問" 's/^    if try_direct(text):  # T-163 R2$/    if False:/'
t163teeth "R3 把關沒接上" 's/^    for guard in (any_path_block,):  # T-163 R3/    for guard in ():/'
t163teeth "R3 熟手、開發者也擋" 's/^    if not hit or not t160_novice(tp):/    if not hit:/'
t163teeth "R3 他自己貼過的路徑也擋" 's/ if m.group(0) not in said), "")$/), "")/'
t163teeth "R3 和第一則共用額度（第一則擋過就不再擋）" 's/once_mark(inp, "anypathblock")/once_mark(inp, "firstpathblock")/'
t163teeth "R3 同一段對話擋不只一次" 's/ if once_mark(inp, "anypathblock") else None$//'
t163teeth "R3 第一則也重複擋" 's/^    if len(users) < 2:  # 第一則走 first_path_block（T-157 R1），不重複擋/    if len(users) < 1:/'
t163teeth "R3 提醒行沒接上" 's/^            for fn in (any_path_hint,):  # T-163 R3/            for fn in ():/'
t163teeth "R3 沒貼路徑、沒問打開也提醒" 's/^    if not ((isinstance(last, str) and FIRST_PATH_RE.search(last)) or ANY_PATH_ASK_RE.search(text)):$/    if False:/'
t163teeth "R3 第一則也出這條提醒" 's/^    if not \[u for u in users if u != text\]:$/    if False:/'
t163teeth "R3 提醒不限次數" 's/count_mark(inp, "anypathhint", 3)/count_mark(inp, "anypathhint", 9)/'
t163teeth "R3 交付提示沒寫之後每一則" 's/之後每一則也不貼，提到檔案只寫檔名；//'
t163teeth "R3 理由沒寫程式碼區塊也算" 's/，寫在程式碼區塊、反引號或連結裡也算。把路徑拿掉/。把路徑拿掉/'
t163teeth "R3 第一則的理由還說要打開時才給完整路徑" 's/他要打開那個檔就由你開好、說「我幫你開好了」，不貼完整路徑")$/他說要打開那個檔時才給完整路徑")/'
