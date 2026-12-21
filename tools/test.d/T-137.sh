# T-137（T-136 已知限制收尾：省略動詞的要求、叫停旁邊的客氣話、選項回話的說法、看不懂與反悔、系統通知）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-137
cd "$SRC/.."
# ── T-137：R1 叫停詞後面省略動詞的要求照擋、R2 叫停旁邊的應聲與自己的狀況不擋、R3 選項回話多幾種說法、R4 看不懂／反悔不算選了、R5 系統通知不記成他的話 ──
echo "== T-137 把關收尾：T-136 留下的一個漏擋方向與兩個多擋方向"
T137="$FWTMP/t137"; rm -rf "$T137"; mkdir -p "$T137"
check "T-137 例子（R1～R5）：該擋與不該擋、算選了與不算選了" "python3 tools/test-fixtures/T-137/t.py .flywheel/bin/flywheel.py"
t137teeth() {  # $1 說明 $2 sed 式。改壞版要真的改到（cmp 不同）、跑得起來、而且例子測試回報「項不符」（不是語法錯）
  cp .flywheel/bin/flywheel.py "$T137/fw.py"; sed -i "$2" "$T137/fw.py"
  check "T-137 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T137/fw.py' && python3 tools/test-fixtures/T-137/t.py '$T137/fw.py' 2>&1 | grep -q '項不符'"
}
t137teeth "R1「我沒空，你先」「我要下班了，就現在」又當成叫停" 's/ and not _PAUSE_FILLONLY.fullmatch(c))/)/'
t137teeth "R2 叫停旁邊的應聲、道謝、接小孩又不認" 's/_PAUSE_ALSO.fullmatch(c) or //'
t137teeth "R2「我有空再說」「我有空再弄」又不認" 's/我有空再(?:說|弄|做|找(?:你|妳|您)|跟(?:你|妳|您)說)?|改天再/我有空再|改天再/'
t137teeth "R2「先不要管它了」「等我有空再找你」又不認" 's/再(?:說|弄|做|找(?:你|妳|您)|跟(?:你|妳|您)說)|它|/再(?:說|弄|做)|/'
t137teeth "R3「維持原本的做法」「先維持」又不認" 's/|這樣|原本|原來|現有)?|先繞過/|這樣)|先繞過/'
t137teeth "R3「維持現在的做法」「重新設計整個架構」又不認" 's/(?:整個|全部)?的?(?:做法|方式|架構)|的樣子|現在這樣|/現在這樣|/'
t137teeth "R3「暫時不改」「直接重做」「我決定不改了」又不認" 's/|老實說|我決定|暫時|目前|直接//'
t137teeth "R3「A 不要，B 吧」「C 好了，不要再問我」又不認" '/# T-137 R3：「A 不要/d'
t137teeth "R4 看不懂、反悔又算選了" 's/ if arch_choice_stands(s, m))/)/'
t137teeth "R4「選 2 我看不懂」又算選了" 's/not ARCH_CHOICE_LOST.match(s, m.end()) and //'
t137teeth "R4「先不改，等一下，A 是什麼」又算選了" 's/ and not ARCH_CHOICE_BACK.search(s, m.end())//'
t137teeth "R5 系統通知又記成他的第一句" 's/^    if ARCH_SYSNOTE.match(text):  # T-137 R5.*/    if False:/'
t137teeth "R5 系統通知又拿來猜新手" 's/^    if isinstance(text, str) and ARCH_SYSNOTE.match(text):  # T-137 R5.*/    if False:/'
check "T-137 規則行數：kit 規則沒有 T-137 新行" "! grep -rqF 'T-137' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
check "T-137：VERSION 至少 0.9.81" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,81))\""
rm -f .flywheel/run/arch-pending.json
