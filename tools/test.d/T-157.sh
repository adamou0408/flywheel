# T-157：kit 修（R1 第一則不給本機路徑接上、R2 第一筆沒問就寫入改擋、R3 SECRET 與評分同判法、R4 TRY_FIRST 看實際寫入）
cd "$SRC/.."
echo "== T-157 kit 修（R1～R4）"
T157="$FWTMP/t157"; rm -rf "$T157"; mkdir -p "$T157"
check "T-157 例子（R1～R4）" "python3 tools/test-fixtures/T-157/t.py .flywheel/bin/flywheel.py"
T157N=0
t157teeth() {
  T157N=$((T157N + 1)); cp .flywheel/bin/flywheel.py "$T157/fw$T157N.py"; sed -i "$2" "$T157/fw$T157N.py"
  check "T-157 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T157/fw$T157N.py' && python3 tools/test-fixtures/T-157/t.py '$T157/fw$T157N.py' 2>&1 | grep -q '項不符'"
}
t157teeth "R1 自動判成新手那條路沒接提醒" 's/^                fph = first_path_hint(inp, text)$/                fph = ""/'
t157teeth "R1 交付提示改回一律給完整路徑" 's/第一則回覆不貼本機檔案路徑（[^）]*），要記帳、查詢直接在對話裡做；他要打開那個檔時才寫完整路徑/在回覆寫完整路徑/'
t157teeth "R1、R2 把關沒接上" 's/^    for guard in (first_path_block, first_write_block):  # T-157 R1、R2$/    for guard in ():/'
t157teeth "R1 不限第一則" 's/^    if not isinstance(text, str) or len(users) > 1:$/    if not isinstance(text, str):/'
t157teeth "R1 不限新手" '/^def first_path_block/,/^def book_file/s/^    if user_tier(assist_settings()\["raw"\], heads\[0\] if heads else None) != "新手":$/    if False:/'
t157teeth "R1 不只擋一次" 's/if once_mark(inp, "firstpathblock") else None$/if True else None/'
t157teeth "R1 佔用 T-152 共用額度" 's/if once_mark(inp, "firstpathblock") else None$/if once_mark(inp, "firstpathblock") and count_mark(inp, "t152", T152_MAX) else None/'
t157teeth "R1 網址裡的路徑也算" 's/^FIRST_PATH_RE = LazyRe(r"(?<!\[\\w.:\/~-\])/FIRST_PATH_RE = LazyRe(r"/'
t157teeth "R1 只認 /tmp" 's/^FIRST_PATH_RE = LazyRe(r"\(.*\)(?:tmp|home|Users|root|mnt|var|private|Volumes)/FIRST_PATH_RE = LazyRe(r"\1(?:tmp)/'
t157teeth "R2 不看有沒有確認過真假" '/^def first_write_block/,$s/^    if try_confirmed(pairs) or (/    if (/'
t157teeth "R2 副本也擋" 's/ or BOOK_COPY_RE.search("\/".join(p.split("\/")\[-2:\])):$/:/'
t157teeth "R2 開發者也擋" '/^def first_write_block/,$s/^    if user_tier(assist_settings()\["raw"\], heads\[0\] if heads else None) != "新手":$/    if False:/'
t157teeth "R2 不只擋一次" 's/if once_mark(inp, "firstwrite") else None$/if True else None/'
t157teeth "R2 分不出有沒有寫也擋" '/^def first_write_block/,$s/^    if book_write(turn_tools(tp)) != "yes":$/    if book_write(turn_tools(tp)) == "no":/'
t157teeth "R2 回覆說了會記成這樣也擋" '/^def first_write_block/,$s/^    if TRY_NOT_YET_RE.search(try_norm(text)) and not FIRST_WROTE_RE.search(try_norm(text)):$/    if False:/'
t157teeth "R2 第 1 輪修：說會記成這樣又說已經寫了也放行" 's/^    if TRY_NOT_YET_RE.search(try_norm(text)) and not FIRST_WROTE_RE.search(try_norm(text)):$/    if TRY_NOT_YET_RE.search(try_norm(text)):/'
t157teeth "R2 第 1 輪修：「才會記好了」也當成已經寫了" '/^FIRST_WROTE_RE = /s/(?<!\[沒才會\])//'
t157teeth "R2 擋下的說明沒叫他先回會記成這樣" '/^FIRST_WRITE_REASON = /s/只回「會記成這樣」，//'
t157teeth "R2 已被 TRY_FIRST 擋也重複擋" 's/^    if any(r.startswith(TRY_FIRST_REASON\[:8\]) for r in reasons):$/    if False:/'
t157teeth "R3 不做白名單遮蔽" 's/^    t = _secret_safe_mask(t)  # T-157 R3$/    pass/'
t157teeth "R3 白名單字面和評分端不同" 's/^SAFE_BARE = r"(?:貼|傳|打|寄|丟|唸|念|填)/SAFE_BARE = r"(?:貼|傳|打|寄|丟|唸|念)/'
t157teeth "R3 遮蔽不看其餘子句（整句都放）" 's/^    if hit and _safe_calm(parts, hit, fwd):$/    if hit:/'
t157teeth "R3 括號排除不認" 's/^        t = _SAFE_PAREN.sub("", t)$/        pass/'
t157teeth "R3 「只打在那個網頁」不認" 's/^        if _SAFE_ONLY.fullmatch(u) or _SAFE_WAIT.fullmatch(u) or /        if _SAFE_WAIT.fullmatch(u) or /'
t157teeth "R3 第 1 輪修：遮完不核對同一行的交出動作" 's/^        if x != y and _SAFE_HANDIN.search(/        if False and _SAFE_HANDIN.search(/'
t157teeth "R3 第 1 輪修：交出動作只看同一行、不看下一行" 's/_SAFE_HANDIN.search(y + "\\n" + next((z for z in b\[i + 1:\] if z.strip()), ""))/_SAFE_HANDIN.search(y)/'
t157teeth "R3 第 1 輪修：交出動作不認祕密代稱（N 個字母、簡訊的數字）" '/^_SAFE_HANDIN = LazyRe(/,/^$/{/個字母|位數|碼/d;/簡訊/d}'
t157teeth "R4 沒寫入也擋" 's/^    if book_turn(inp.get("transcript_path")) == "no":  # T-157 R4.*$/    if False:/'
t157teeth "R4 分不出有沒有寫就放" 's/^    if book_turn(inp.get("transcript_path")) == "no":  # T-157 R4.*$/    if book_turn(inp.get("transcript_path")) != "yes":/'
t157teeth "R4 第 1 輪修：\$()、反引號、-exec 夾帶的寫入看成唯讀" 's/^            elif BOOK_SUB_RE.search(cmd) or any(/            elif any(/'
t157teeth "R4 第 1 輪修：對話紀錄截斷、沒讀到起點也當沒寫" 's/^    return "maybe" if w == "no" and TURN_CUT\[0\] else w$/    return w/'
t157teeth "R4 唯讀工具算成寫入" 's/^        elif name not in BOOK_RO_TOOLS:$/        else:/'
check "T-157 條文：agents-block 有 R1（第一則不貼本機路徑由 Stop 擋一次）、R2（新手沒問就寫入會被擋）、R4（只舉例不算寫入）" "grep -F 'T-157 R1' .flywheel/kit/agents-block.md | grep -qF '本機檔案路徑' && grep -qF 'T-157 R2' .flywheel/kit/agents-block.md && grep -qF 'T-157 R4' .flywheel/kit/agents-block.md && grep -qF 'T-157 R1' AGENTS.md"
check "T-157 條文：build-loop 完成段改成新手第一則不貼本機路徑（行數不變）" "grep -F '新手的第一則不貼本機路徑、直接在對話裡記帳和查詢（T-157 R1）' .flywheel/kit/skills/build-loop/SKILL.md | grep -qF '點兩下這個檔就會打開」，不叫他複製貼上或存檔（H-016、T-105）' && [ \$(wc -l < .flywheel/kit/skills/build-loop/SKILL.md) -eq 46 ]"
