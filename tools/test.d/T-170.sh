# T-170：數量寫成「螺絲20盒、+20、半箱」、加引號時也認得是在記帳（D-392 第 2 點、D-404）。由 tools/test.sh source。
cd "$SRC/.."
echo "== T-170 認得更多數量寫法"
T170="$FWTMP/t170"; rm -rf "$T170"; mkdir -p "$T170"
check "T-170 例子（R1、R2）" "python3 tools/test-fixtures/T-170/t.py .flywheel/bin/flywheel.py"
T170N=0
t170teeth() {
  T170N=$((T170N + 1)); cp .flywheel/bin/flywheel.py "$T170/fw$T170N.py"; sed -i "$2" "$T170/fw$T170N.py"
  check "T-170 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T170/fw$T170N.py' && python3 tools/test-fixtures/T-170/t.py '$T170/fw$T170N.py' 2>&1 | grep -q '項不符'"
}
t170teeth "R1 黏在一起的（螺絲20盒）不認" 's/^            elif BOOK_JOIN_RE.fullmatch(t):$/            elif False:/'
t170teeth "R1 子命令也黏在一起的不認" 's/ and any(BOOK_JOIN_RE.fullmatch(t) for t in _book_tokens(args\[0\])):$/ and False:/'
t170teeth "R1 +20、-3、x20 不認" 's/^BOOK_QTY_TOK_RE = LazyRe(r"\[+.-x\*×\]?" + /BOOK_QTY_TOK_RE = LazyRe(/'
t170teeth "R1 -3 被當成選項" 's/^        if x.startswith("-") and not re.match(r"-.d", x):$/        if x.startswith("-"):/'
t170teeth "R1 指令裡的半箱不認" '/^BOOK_NUM = /s/廿半/廿/'
t170teeth "R1 引號包住的不拆" 's/ for t in BOOK_TOK_SPLIT_RE.split(x) if 0 < len(t) <= 40\]$/ for t in [x]]/'
t170teeth "R1 全形的＋20 不認" 's/^    x = TRY_QUOTE_RE.sub(" ", x.translate.*$/    x = TRY_QUOTE_RE.sub(" ", x)/'
t170teeth "R1 沒有子命令的「螺絲半箱」不認" 's/^                        or not re.search(r".d", pos\[0\]) and _book_named_qty.*$//'
t170teeth "R1 12/29 這種日期也當數量" '/^BOOK_NUM = /s/(?!\[.d\/\]|\$)//'
t170teeth "R1 三盒裝這種品名也當數量" 's/(?!\[裝入式組\])//'
t170teeth "R2 他說的半箱、兩箱不認" 's/^    return any(TRY_BARE_CN_RE.fullmatch(c) or TRY_BARE_REV_RE.fullmatch(c) .*$/    return False/'
t170teeth "R2 品名在後面（20盒螺絲）不認" 's/ or TRY_BARE_REV_RE.fullmatch(c) for c in cs/ for c in cs/'
t170teeth "R2 寫進檔案那條不認半箱" '/^FIRST_QTY_RE = /s/廿半/廿/'
t170teeth "R2 「一」配什麼單位都算（共用一台、一人一張）" '/TRY_UNIT + r"|一(?:盒|包/s/|一(?:盒|包|/|一(?:個|台|張|盒|包|/'
t170teeth "他明說「直接記半箱就好」還擋" '/(?P<qty>/s/廿半/廿/'
rm -rf "$T170"
