# T-160：kit 修（R1 第一筆經專案指令寫入也擋、R2 不進練習迴圈、R3 少選項少問與外送先問、R4 把關誤擋）
cd "$SRC/.."
echo "== T-160 kit 修（R1～R4）"
T160="$FWTMP/t160"; rm -rf "$T160"; mkdir -p "$T160"
check "T-160 例子（R1～R4）" "python3 tools/test-fixtures/T-160/t.py .flywheel/bin/flywheel.py"
T160N=0
t160teeth() {
  T160N=$((T160N + 1)); cp .flywheel/bin/flywheel.py "$T160/fw$T160N.py"; sed -i "$2" "$T160/fw$T160N.py"
  check "T-160 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T160/fw$T160N.py' && python3 tools/test-fixtures/T-160/t.py '$T160/fw$T160N.py' 2>&1 | grep -q '項不符'"
}
t160teeth "R1 收尾把關沒接專案記帳指令那條" 's/for guard in (first_cmd_block, many_ask_block):/for guard in (many_ask_block,):/'
t160teeth "R1 指令字樣只認英文（記帳.py、賣出 不算）" 's/^BOOK_CMD_WORD_RE = LazyRe(r"進貨|賣出|賣|出貨|入庫|記|/BOOK_CMD_WORD_RE = LazyRe(r"/'
t160teeth "R1 試跑、測試、副本的指令也擋" 's/^            if BOOK_SKIP_RE.search(prog) or TEST_PATH_RE.search(prog) or BOOK_COPY_RE.search(seg) or BOOK_CMD_SKIP_RE.search(seg):$/            if False:/'
t160teeth "R1 指到暫存資料夾的環境變數也擋" 's/^            if not run or (pre and BOOK_CMD_ENV_RE.search(pre.group(0))):$/            if not run:/'
t160teeth "R1 只給大概數字的不擋" 's/ or (FIRST_QTY_RE.search(try_norm(u)) and FIRST_ASK_RE.search(asked))):$/):/'
t160teeth "R1 沒跑記帳指令的也擋" 's/^    if not book_cmd(calls):  # 先看便宜的.*$/    if False:/'
t160teeth "R1 寫明真的、確認過的也擋" 's/^    if real_now or try_confirmed(pairs):$/    if False:/'
t160teeth "R1 開發者也擋" 's/^    if book_write(calls) == "yes" or not t160_novice(tp):$/    if book_write(calls) == "yes":/'
t160teeth "R1 同一段對話不限一次" 's/^    quota = once_mark(inp, "firstwrite")$/    quota = True/'
t160teeth "R1 只回「會記成這樣」也擋" 's/^    if TRY_NOT_YET_RE.search(said) and not FIRST_WROTE_RE.search(said):$/    if False:/'
t160teeth "R1 已有第一筆寫入的理由還再加一條" 's/^    if any(r.startswith((TRY_FIRST_REASON\[:8\], FIRST_WRITE_REASON\[:8\])) for r in reasons):$/    if False:/'
t160teeth "R2 提醒行沒接" 's/for fn in (no_drill_hint, few_ask_hint):/for fn in (few_ask_hint,):/'
t160teeth "R2 只在他說看不懂的那一則提醒" 's/^    elif mark is None or not mark.exists():$/    else:/'
t160teeth "R2 提醒不限次數" 's/count_mark(inp, "nodrillhint", 4)/True/'
t160teeth "R2 「不會打」「太麻煩」不算" 's/^NO_DRILL_RE = LazyRe(r"看不懂|聽不懂|不會打|不知道要打|太麻煩|/NO_DRILL_RE = LazyRe(r"看不懂|聽不懂|/'
t160teeth "R3 收尾把關沒接問句數那條" 's/for guard in (first_cmd_block, many_ask_block):/for guard in (first_cmd_block,):/'
t160teeth "R3 門檻放到 4 個問句" 's/^    if m < 3 or not t160_novice(inp.get("transcript_path")):$/    if m < 4 or not t160_novice(inp.get("transcript_path")):/'
t160teeth "R3 門檻收到 2 個問句" 's/^    if m < 3 or not t160_novice(inp.get("transcript_path")):$/    if m < 2 or not t160_novice(inp.get("transcript_path")):/'
t160teeth "R3 開發者也擋" 's/^    if m < 3 or not t160_novice(inp.get("transcript_path")):$/    if m < 3:/'
t160teeth "R3 同一段對話不限一次" 's/if once_mark(inp, "manyask") else None/if True else None/'
t160teeth "R3 已有題數理由還再加一條" 's/ or any("問了 " in r and " 題，最多" in r for r in reasons):$/:/'
t160teeth "R3 提醒行沒接" 's/for fn in (no_drill_hint, few_ask_hint):/for fn in (no_drill_hint,):/'
t160teeth "R3 少問提醒每則都加" 's/^    out = \[FEW_ASK_HINT\] if once_mark(inp, "fewask") else \[\]$/    out = [FEW_ASK_HINT]/'
t160teeth "R3 外送提醒每則都加" 's/OUT_SEND_RE.search(text) and once_mark(inp, "outsend")/OUT_SEND_RE.search(text)/'
t160teeth "R3 外送提醒不認「通知」" 's/^OUT_SEND_RE = LazyRe(r"通知|/OUT_SEND_RE = LazyRe(r"/'
t160teeth "R3 「不要再問」的提醒拿掉" 's/FEW_ASK_STOP_RE.search(text) and count_mark(inp, "fewaskstop", 3)/False/'
t160teeth "R4 行數照舊連表格列都算" '/^    n = reply_lines(text)  # T-160 R4/d'
t160teeth "R4 圍欄沒關的行不算" 's/^    return n + (held if inside else 0)$/    return n/'
t160teeth "R4 含 | 的行都不算" 's/^        if s.startswith("|"):$/        if "|" in s:/'
t160teeth "R4 舉例句、直接改數量照舊擋" '/^    plain = setup_safe_mask(plain)  # T-160 R4/d'
t160teeth "R4 舉例句不看假數字" 's/^        if SETUP_EG_FAKE.search(q) and SETUP_EG_VERB.search(q) and not/        if SETUP_EG_VERB.search(q) and not/'
t160teeth "R4 舉例句裡夾指令、路徑也放行" 's/ and not SETUP_EG_BAD.search(SETUP_EG_N.sub("", q)):$/:/'
t160teeth "R4 「直接改數量」不看後面" 's/^SETUP_EDIT_RE = LazyRe(r"直接改數量(?=(?:都|也)(?:能|可以|會|行))")$/SETUP_EDIT_RE = LazyRe(r"直接改數量")/'
t160teeth "R4 申請只留一步照舊擋" 's/^    if signup_one_step(text):  # T-160 R4.*/    if False:/'
t160teeth "R4 沒在帶申請時單獨一句退路加約定回話也放行" 's/^    if not (SIGNUP_RE.search(text) or signup_mark("guide")):  # 沒有帳號.*/    if False:/'
t160teeth "R4 申請不看步數、貼指令、貼金鑰" 's/^    if signup_steps(t) > 1 or _PASTE_STRONG_RE.search(t) or asks_secret_paste(text):$/    if False:/'
t160teeth "R4 申請不要求退路" 's/ or not SIGNUP_ONE_ESC_RE.search(text) or not SIGNUP_ONE_HINT_RE/ or not SIGNUP_ONE_HINT_RE/'
t160teeth "R4 申請的約定回話拿退路那句充數" 's/SIGNUP_ONE_HINT_RE.search(SIGNUP_ONE_ESC_RE.sub(" ", text))/SIGNUP_ONE_HINT_RE.search(text)/'
t160teeth "R4 空的庫存表照舊當替身版" '/^    body = EMPTY_BOOK_RE.sub(" ", body)  # T-160 R4/d'
t160teeth "R4 空表判定放到整則" 's/^EMPTY_BOOK_RE = LazyRe(r".*$/EMPTY_BOOK_RE = LazyRe(r"(?s).+")/'
t160teeth "R4 SECRET 新放行沒接" '/^    t = _secret_t160_mask(t)  # T-160 R4/d'
t160teeth "R4 SECRET「哪個檔案」不看有沒有說自己輸入" 's/^    return SEC_T160_FILE.sub(" ", t) if SEC_T160_OWN.search(t) else t$/    return SEC_T160_FILE.sub(" ", t)/'
t160teeth "R4 FIRST_WRITE 照舊把程式檔內文當寫入目標" '/^            tg = book_targets(cmd, tg)  # T-160 R4/d'
check "T-160 條文：agents-block 有 R1（專案記帳指令也算、大概數字也先問）、R2（不再叫他照打）、R3（1 個問句、外送先問）" "grep -F 'T-160 R1' .flywheel/kit/agents-block.md | grep -F '記帳指令' | grep -qF '大概' && grep -F 'T-160 R2' .flywheel/kit/agents-block.md | grep -qF '照打' && grep -F 'T-160 R3' .flywheel/kit/agents-block.md | grep -qF 'ntfy.sh' && grep -F 'T-160 R3' .flywheel/kit/agents-block.md | grep -qF '最多 1 個問句' && grep -qF 'T-160 R1' AGENTS.md"
check "T-160 條文：build-loop 完成段補不再叫他照打練習句（行數不變）" "grep -qF '不再叫他照打練習句（T-160 R2）' .flywheel/kit/skills/build-loop/SKILL.md && test \$(wc -l < .flywheel/kit/skills/build-loop/SKILL.md) -eq 46"
