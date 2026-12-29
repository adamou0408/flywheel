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
t155teeth "R5 三種放行句型都不放行（副檔名、交付網頁、讀取句照擋）" 's/ if not key_file_aside(body, m)\]$/]/'
t155teeth "D-363 必修 1：提到檔名一律放行（9 句不擋）" 's/^    files = \[m for m in files if not key_file_aside(body, m)\]$/    files = []/'
t155teeth "D-363 必修 1：網頁檔同一句有金鑰字樣也放行" 's/^    if not (read or (ext in KEY_PAGE_EXT and not KEY_WORD_RE.search(sent))):$/    if not (read or ext in KEY_PAGE_EXT):/'
t155teeth "D-363 必修 1：「打開 X，裡面有…說明」照擋" 's/^    read = KEY_OPEN_READ_RE.match(body, m.end(1))$/    read = None/'
t155teeth "L13：放行句型後面兩句叫他放進去也放行" 's/^    if any(KEY_ASIDE_PUT_RE.search(x) for x in rest\[:2\]):$/    if False:/'
t155teeth "L13：別句有金鑰字樣又叫他放進去也放行" 's/^    return not any(KEY_WORD_RE.search(x.group(0)) and KEY_ASIDE_PUT_RE.search(x.group(0)) for x in .*$/    return True/'
t155teeth "L13：放進的說法不認「第 N 行」" 's/|存檔|第[^|]*行|最後一行)"$/|存檔)"/'
t155teeth "D-363 必修 1：回到要有列舉的動詞才擋" 's/^    files = \[m for m in files if not key_file_aside(body, m)\]$/    files = files if KEY_PUT_RE.search(body) else []/'
t155teeth "R5 sheets.new 當成檔名" 's/|cc|info|xyz|new)/|cc|info|xyz)/'
t155teeth "R6 嫌環境變數麻煩之後，放進動作不認存好、存檔" 's/|(?:存|放|貼)好|存檔)"$/)"/'
# R5 secret：通知句不擋
t155teeth "R5 不做通知句前處理" 's/^    t = _secret_drop_notice(prose(t))$/    t = prose(t)/'
t155teeth "R5 回我這句：「…」照擋" '/^    t = _SEC_NOTE_QUOTE.sub(/d'
t155teeth "R5 金鑰下來再回我就好照擋" '/^    t = _SEC_NOTE_ARRIVE.sub(/d'
t155teeth "R5 是我決定的照擋" '/^    t = _SEC_NOTE_MINE.sub(/d'
t155teeth "R5 把第二行貼給我（金鑰不要貼）照擋" '/^    t = "\\n".join(_SEC_NOTE_OBJ.sub(/d'
t155teeth "R5 引號裡留空格給他填也放行" 's/^        if _SEC_NOTE_BLANK.search(m.group(3)) or /        if /'
t155teeth "D-363 必修 2：引號裡或引號後留了位置也放行" 's/ or _SEC_NOTE_SLOT.search(m.group(3)) or _SEC_NOTE_SLOT.search(src\[m.end():m.end() + 20\]):$/:/'
t155teeth "D-363 必修 2：引號後面又要東西也放行" 's/^        return m.group(0) if more(m) else " "$/        return " "/'
t155teeth "D-363 必修 2：「到了回我」後面又要東西也放行" 's/^    t = _SEC_NOTE_ARRIVE.sub(lambda m: m.group(0) if more(m) else " ", t)$/    t = _SEC_NOTE_ARRIVE.sub(" ", t)/'
t155teeth "D-363 必修 2：緊接的「回的內容：…」那一句不看" 's/^        seg = parts\[0\] + .*$/        seg = parts[0]/'
t155teeth "D-363 必修 2：「就是 token 那行」也放行" 's/ if _SEC_NOTE_KEEP.search(ln) and not _SEC_NOTE_ROW.search(ln) else ln for ln in / if _SEC_NOTE_KEEP.search(ln) else ln for ln in /'
t155teeth "R5 回給我也當成通知" 's/(再|就)?回我(一聲|一下|就好|就行|就可以)\*" + _SEC_END)/(再|就)?回(給)?我(一聲|一下|就好|就行|就可以)*" + _SEC_END)/'
t155teeth "R5 沒說金鑰不要貼也放行交結果" 's/ if _SEC_NOTE_KEEP.search(ln) and not _SEC_NOTE_ROW.search(ln) else ln for ln in / for ln in /'
# R5 帶路句不叫他建 .env
t155teeth "R5 帶路句叫他建 .env" 's/金鑰不寫進專案裡的檔案（不另建 .env），程式從環境變數讀；/你先建好 .env；/'
t155teeth "R5 擋下訊息說建好設定檔" 's/AI 會帶你在自己的電腦上把它設成環境變數/AI 會先建好設定檔/'
# R6 嫌環境變數麻煩改叫他貼進檔案
t155teeth "R6 提到環境變數就放行" 's/^        if KEY_ENV_BUT_RE.search(body\[m.end():m.end() + 12\]) and (KEY_PUT_RE.search(body, m.end()) or KEY_BUT_GO_RE.search(body, m.end())):$/        if False:/'
t155teeth "D-363 必修 1：「比較麻煩，所以金鑰直接放 config.ini 裡」放行" 's/ and (KEY_PUT_RE.search(body, m.end()) or KEY_BUT_GO_RE.search(body, m.end())):$/ and KEY_PUT_RE.search(body, m.end()):/'
# R1 道別也補收尾行、進貨賣出都要有例子（Stop 把關＋提醒行）
# R2 真假確認過就不再問；舉例數字不像真的
t155teeth "R2 確認過還提醒先問" '/# T-155 R2：確認過真的就不再問$/,+1d'
t155teeth "R2 不提醒不再問" 's/^        return TRY_DONE_HINT if entry and count_mark(inp, "trydonehint", TRY_DONE_HINT_MAX) else ""$/        return ""/'
t155teeth "D-363 必修 3：回話含「真」不含「假」就算確認" 's/^        if TRY_REAL_RE.search(try_norm(u)) and not TRY_LATER_RE.search(u):$/        if "真" in u and "假" not in u:/'
t155teeth "D-363 必修 3：「真的要記的時候我再跟你說」也算確認" 's/^        if TRY_REAL_RE.search(try_norm(u)) and not TRY_LATER_RE.search(u):$/        if TRY_REAL_RE.search(try_norm(u)):/'
t155teeth "D-363 必修 3：上一則才說要再試，照樣提醒不再問" 's/^        if try_said(users\[-1\]):$/        if False:/'
# R3 第一筆沒有試字也先問一次
t155teeth "R3 照例子打回來不提醒" 's/^    if example_echo(last, text):$/    if False:/'
t155teeth "R3 第一筆報數量不提醒" 's/^    if first and not entry and len(text) <= FIRST_LEN and FIRST_QTY_RE.search(text)/    if False and FIRST_QTY_RE.search(text)/'
t155teeth "R3 照例子打回來每次都提醒" 's/ + FIRST_NEW_NOTE if once_mark(inp, "tryechohint") else ""$/ + FIRST_NEW_NOTE/'
# R4 第一則不給本機路徑；說過看不懂路徑就不再給
