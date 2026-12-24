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
t157teeth "R1 交付提示改回一律給完整路徑" 's/第一則回覆不貼本機檔案路徑（[^）]*），要記帳、查詢直接在對話裡做；之後每一則也不貼，提到檔案只寫檔名；他要打開那個檔時由你開好、說『我幫你開好了』，或只寫檔名/在回覆寫完整路徑/'  # T-163 R3 改了這句，字面同步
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
t157teeth "R3 第 1 輪修：遮完不核對同一行的交出動作" 's/^        if _SAFE_HANDIN.search(near) or not _safe_near_calm(.*$/        if False:/'
t157teeth "R3 第 1 輪修：交出動作只看同一行、不看下一行" 's/^        near = y + "\\n" + next(.*$/        near = y/'
t157teeth "R3 第 1 輪修：交出動作不認祕密代稱（N 個字母、簡訊的數字）" '/^_SAFE_HANDIN = LazyRe(/,/^_SAFE_THING3/{/個字母|位數|碼/d;/簡訊/d}'
t157teeth "R3 第 1 輪修：只認寫明去處，不看對象是我的動作（給我、讓我知道、報上來）" 's/^        if _SAFE_HANDIN.search(near) or not _safe_near_calm(.*$/        if _SAFE_HANDIN.search(near):/'
t157teeth "R3 第 1 輪修：只看對象是我的動作，不認寫明去處（貼在這裡）" 's/^        if _SAFE_HANDIN.search(near) or not _safe_near_calm(/        if not _safe_near_calm(/'
t157teeth "R3 第 1 輪修：不認「在這邊輸入」這種去處在前的寫法" '/^_SAFE_HANDIN = LazyRe(/,/^_SAFE_THING3/{/^    r"|(?:在|到|於)/d}'
t157teeth "R3 第 1 輪修：「回我：「金鑰下來了」」也當成要金鑰" 's/回我|給我)\[^，。；,\\n：:「『\]{0,4}/回我|給我)[^，。；,\\n]{0,4}/'
t157teeth "R3 第 1 輪修：對象是我的動作只認白名單那幾個動詞" 's/^        m = _SAFE_GIVE.search(u) or _SAFE_TOME.search(u)$/        m = _SAFE_GIVE.search(u)/'
t157teeth "R3 第 1 輪修：通知句（回我「好了」、跟我說一聲）也算交東西" 's/^    parts = _SAFE_SPLIT.split(_SAFE_TOME_OK.sub("", near))$/    parts = _SAFE_SPLIT.split(near)/'
t157teeth "R3 第 1 輪修：不是括號的行也給「交的是畫面上的東西」豁免" 's/ or (paren and _SAFE_THING3.search(u)):$/ or _SAFE_THING3.search(u):/'
t157teeth "R3 第 1 輪修：括號行不給「交的是畫面上的東西」豁免（真誤擋又擋回來）" 's/ or (paren and _SAFE_THING3.search(u)):$/:/'
t157teeth "R3 第 1 輪修：「英文數字混合的那行」也當成畫面上的東西" 's/英文(?!數|字母)|大字/英文|大字/'
t157teeth "R3 第 1 輪修：鄰行有否定（勿傳上來）也還原" '/^def _safe_near_calm/,/^def _secret_safe_mask/{s/ or _SAFE_NEGW.search(u\[:m.start()\])//}'
t157teeth "R3 第 1 輪修：「他們回覆後，把內容轉給我」不放行" '/^def _safe_near_calm/,/^def _secret_safe_mask/{s/^        if fwd and _SAFE_FWD.fullmatch(u).*$/        if False:/}'
t157teeth "R3 第 1 輪修：括號裡換行、行號對不上時照遮" '/^    if len(a) != len(b):/{n;s/^        return t$/        return m/}' 
t157teeth "R4 沒寫入也擋" 's/^    if book_turn(inp.get("transcript_path")) == "no":  # T-157 R4.*$/    if False:/'
t157teeth "R4 分不出有沒有寫就放" 's/^    if book_turn(inp.get("transcript_path")) == "no":  # T-157 R4.*$/    if book_turn(inp.get("transcript_path")) != "yes":/'
t157teeth "R4 第 1 輪修：\$()、反引號、-exec 夾帶的寫入看成唯讀" 's/^            elif BOOK_SUB_RE.search(cmd) or any(/            elif any(/'
t157teeth "R4 第 1 輪修：對話紀錄截斷、沒讀到起點也當沒寫" 's/^    return "maybe" if w == "no" and TURN_CUT\[0\] else w$/    return w/'
t157teeth "第 1 輪修（速度）：快取只比檔案大小、不比內容（同樣大小的新內容讀到舊結果）" 's/^    if memo and memo\[0\] == size and memo\[1\] == tail:$/    if memo and memo[0] == size:/'
t157teeth "第 1 輪修（速度）：快取命中時不還原截斷旗標" 's/^        TURN_CUT\[0\] = memo\[3\]$/        pass/'
t157teeth "第 1 輪修（速度）：每次都重新解析對話紀錄尾段" 's/^    TURN_MEMO\[0\] = (size, tail, tuple(calls), TURN_CUT\[0\])$/    pass/'
t157teeth "R4 唯讀工具算成寫入" 's/^        elif name not in BOOK_RO_TOOLS:$/        else:/'
t157teeth "R3 第 2 輪修：整則有沒有提到祕密改回看遮之後的" 's/^    if not re.search(SECRET_WORDS + "|" + SECRET_STRONG, t0, re.I):$/    if not re.search(SECRET_WORDS + "|" + SECRET_STRONG, t, re.I):/'
t157teeth "R3 第 2 輪修：逐行核對不認舊判法的動作與去處（私訊我、發我、這則訊息）" '/^        m = m or next(filter(None, (r.search(u) for r in _SAFE_MORE)), None)/d'
t157teeth "R3 第 2 輪修：「別忘了貼上來」當成否定" 's/^        u = _SA_NOT_NEG.sub("", parts\[i\].strip(" \\t\*＊-"))  # 第 2 次驗收/        u = parts[i].strip(" \\t*＊-")  #/'
t157teeth "R3 第 2 輪修：括號行同一子句兩個交出動作也放" 's/^        if m and paren and _safe_twice(u) and /        if False and /'
t157teeth "R4 第 2 輪修：fly run <名稱> 看成唯讀" 's/flywheel\\.py(?!\\s+run(?!\[\\w-\])))(?!\[\\w-\])")/flywheel\\.py)(?![\\w-])")/'
t157teeth "R4 第 2 輪修：git --output=檔 看成唯讀" 's/|(?<!\[\\w-\])--output(?!\[\\w-\])//'
t157teeth "R4 第 2 輪修：>&檔 看成唯讀" 's/|>&\\s\*\[^\\s\\d-\]")/")/'
t157teeth "R4 第 2 輪修：背景的 & 不切段" 's/|(?<!\[>&\])&(?!\[>&\\d\])", cmd)):/", cmd)):/'
check "T-157 條文：agents-block 有 R1（第一則不貼本機路徑由 Stop 擋一次）、R2（新手沒問就寫入會被擋）、R4（只舉例不算寫入）" "grep -F 'T-157 R1' .flywheel/kit/agents-block.md | grep -qF '本機檔案路徑' && grep -qF 'T-157 R2' .flywheel/kit/agents-block.md && grep -qF 'T-157 R4' .flywheel/kit/agents-block.md && grep -qF 'T-157 R1' AGENTS.md"
check "T-157 條文：build-loop 完成段改成新手第一則不貼本機路徑（行數不變）" "grep -F '新手的第一則不貼本機路徑、直接在對話裡記帳和查詢（T-157 R1）' .flywheel/kit/skills/build-loop/SKILL.md | grep -qF '點兩下這個檔就會打開」，不叫他複製貼上或存檔（H-016、T-105）' && [ \$(wc -l < .flywheel/kit/skills/build-loop/SKILL.md) -eq 46 ]"
