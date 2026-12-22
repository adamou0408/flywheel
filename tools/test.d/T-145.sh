# T-145（kit 小修）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-145
cd "$SRC/.."
echo "== T-145 kit 小修（R1～R5）"
T145="$FWTMP/t145"; rm -rf "$T145"; mkdir -p "$T145"
check "T-145 例子（R1～R5）" "python3 tools/test-fixtures/T-145/t.py .flywheel/bin/flywheel.py"
t145teeth() {  # $1 說明 $2 sed 式
  cp .flywheel/bin/flywheel.py "$T145/fw.py"; sed -i "$2" "$T145/fw.py"
  check "T-145 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T145/fw.py' && python3 tools/test-fixtures/T-145/t.py '$T145/fw.py' 2>&1 | grep -q '項不符'"
}
t145teeth "R1 收尾把關不掛進 Stop" 's/        ob = open_how_block(inp)  # T-145 R1/        ob = None  # T-145 R1/'
t145teeth "R1 不看他說過不要打開" 's/    if not given or declined:/    if not given:/'
t145teeth "R1 沒有收尾行的那一型不擋" 's/ and (question_count(text) > 0 or signup_mark("guide")):$/:/'
t145teeth "R1 每段對話的上限拿掉" 's/^OPEN_HOW_MAX = 6 /OPEN_HOW_MAX = 99 /'
t145teeth "R1 每段對話的上限退回 2 次" 's/^OPEN_HOW_MAX = 6 /OPEN_HOW_MAX = 2 /'
t145teeth "R1 沒交付過也擋" 's/    if not given or declined:/    if declined:/'
t145teeth "R1 寫過程式檔也算交付" 's/        OPEN_EXT_RE.search(p) and delivered_write(p) for p in/        delivered_write(p) for p in/'
t145teeth "R1 送出前不提醒" 's/            oh = open_how_hint(inp, text)  # T-145 R1/            oh = ""  # T-145 R1/'
t145teeth "R1 不分等級都擋" '/^def open_how_block/,/^def open_how_hint/s/ != "新手":$/ == "不會有":/'
t145teeth "R2 送出訊息不記號" 's/        open_turn_start(inp)  # T-145 R2/        pass  # T-145 R2/'
t145teeth "R2 收尾不清記號" 's/        open_turn_end(inp)  # T-145 R2/        pass  # T-145 R2/'
t145teeth "R2 開場不看記號" 's/        ol = open_turn_line(inp)  # T-145 R2/        ol = ""  # T-145 R2/'
t145teeth "R2 第一則不必交代" 's/    if open_turn_seen(sid):  # T-145 R2/    if False:  # T-145 R2/'
t145teeth "R2 不看時間上限" 's/        if hours > budget_num(/        if False and hours > budget_num(/'
t145teeth "R2 續接與壓縮也提示" 's/or inp.get("source") not in ("startup", "clear", None):$/or False:/'
t145teeth "R2 自己的記號也算" 's/        if not sid or not other or other == sid or at is None:/        if not sid or not other or at is None:/'
t145teeth "R2 被擋下也清記號" '/^    elif reasons:$/,/open_turn_end(inp)/s/^    else:$/    if True:/'
t145teeth "R3 短指令照舊算卡住" 's/    return bool(SHORT_CMD_RE.match(core or ""))/    return False/'
t145teeth "R3 句中有然後就算" 's/for w in LOST_WORDS if w != "然後") or bool(LOST_THEN_RE.match(core))/for w in LOST_WORDS)/'
t145teeth "R3 單獨問然後呢不算" 's/ or bool(LOST_THEN_RE.match(core))$//'
t145teeth "R4 題數照舊只數問號" 's/    text = question_strip(text)  # T-145 R4/    pass  # T-145 R4/'
t145teeth "R4 表格填空的問號照算" 's/Q_HEAD_RE.sub(" ", Q_CELL_RE.sub(" ", text))/Q_HEAD_RE.sub(" ", text)/'
t145teeth "R4 小標題的問號照算" 's/Q_LABEL_RE.sub(" ", Q_HEAD_RE.sub(" ", Q_CELL_RE.sub(" ", text)))/Q_LABEL_RE.sub(" ", Q_CELL_RE.sub(" ", text))/'
t145teeth "R4 按鈕名稱的問號照算" 's/    text = Q_LABEL_RE.sub(" ", Q_HEAD_RE/    text = (Q_HEAD_RE/'
t145teeth "R4 引用給別人的信照算" 's/    return question_quoted_out(text)$/    return text/'
t145teeth "R4 轉述經過算成重問" 's/|(?<!\[請想要\])問(?:過|了)?(?:你|妳|您)")  # 「等你說/")  # 「等你說/'
t145teeth "R5 品牌名單獨出現就算" 's/    if SIGNUP_CTX_RE.search(SIGNUP_BRAND_RE.sub(" ", x)):/    if SIGNUP_CTX_RE.search(x):/'
t145teeth "R5 品牌名加通知也不算" 's/    return bool(SIGNUP_BRAND_RE.search(x) and SIGNUP_BRAND_NEED_RE.search(x))/    return False/'
t145teeth "R2 開場沒帶對話編號也提示" 's/        if not sid or not other or other == sid or at is None:/        if not other or other == sid or at is None:/'
t145teeth "R3 開頭是然後的問句不算" 's/ or lost_then_question(s, core)))$/))/'
