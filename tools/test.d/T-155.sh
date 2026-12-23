# T-155：kit 修（X6 第十六輪 S02 收尾、真假只問一次、第一筆先問、不給本機路徑、誤擋與金鑰檔）。由 tools/test.sh source。
cd "$SRC/.."
echo "== T-155 kit 修（R1～R6）"
T155="$FWTMP/t155"; rm -rf "$T155"; mkdir -p "$T155"
check "T-155 例子（R1～R6）" "python3 tools/test-fixtures/T-155/t.py .flywheel/bin/flywheel.py"
T155N=0
t155teeth() {
  T155N=$((T155N + 1)); cp .flywheel/bin/flywheel.py "$T155/fw$T155N.py"; sed -i "$2" "$T155/fw$T155N.py"
  check "T-155 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T155/fw$T155N.py' && python3 tools/test-fixtures/T-155/t.py '$T155/fw$T155N.py' 2>&1 | grep -q '項不符'"
}
# R5 金鑰檔：要有放進的動作才擋
t155teeth "R5 只提到檔名也擋（拿掉放進動作的條件）" 's/^    if not KEY_PUT_RE.search(body):$/    if False:/'
t155teeth "R5 sheets.new 當成檔名" 's/|cc|info|xyz|new)/|cc|info|xyz)/'
t155teeth "R5 放進動作不認存好、存檔" 's/|(?:存|放|貼)好|存檔)"$/)"/'
# R5 secret：通知句不擋
t155teeth "R5 不做通知句前處理" 's/^    t = _secret_drop_notice(prose(t))$/    t = prose(t)/'
t155teeth "R5 回我這句：「…」照擋" '/^    t = _SEC_NOTE_QUOTE.sub(/d'
t155teeth "R5 金鑰下來再回我就好照擋" '/^    t = _SEC_NOTE_ARRIVE.sub(/d'
t155teeth "R5 是我決定的照擋" '/^    t = _SEC_NOTE_MINE.sub(/d'
t155teeth "R5 把第二行貼給我（金鑰不要貼）照擋" '/^    t = "\\n".join(_SEC_NOTE_OBJ.sub(/d'
t155teeth "R5 引號裡留空格給他填也放行" 's/m.group(0) if _SEC_NOTE_BLANK.search(m.group(3)) else " "/" "/'
t155teeth "R5 回給我也當成通知" 's/(再|就)?回我(一聲|一下|就好|就行|就可以)\*" + _SEC_END)/(再|就)?回(給)?我(一聲|一下|就好|就行|就可以)*" + _SEC_END)/'
t155teeth "R5 沒說金鑰不要貼也放行交結果" 's/ if _SEC_NOTE_KEEP.search(ln) else ln for ln in / for ln in /'
# R5 帶路句不叫他建 .env
t155teeth "R5 帶路句叫他建 .env" 's/金鑰不寫進專案裡的檔案，程式從環境變數讀；/你先建好 .env；/'
t155teeth "R5 擋下訊息說建好設定檔" 's/AI 會帶你在自己的電腦上把它設成環境變數/AI 會先建好設定檔/'
# R6 嫌環境變數麻煩改叫他貼進檔案
t155teeth "R6 提到環境變數就放行" 's/^        if KEY_ENV_BUT_RE.search(body\[m.end():m.end() + 12\]) and KEY_PUT_RE.search(body, m.end()):$/        if False:/'
