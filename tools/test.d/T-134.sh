# T-134（kit 把關修正 K31～K33、金鑰「寫之前」、金鑰三級、新手先交可用版）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-134
cd "$SRC/.."
# ── T-134：R1 收尾行每則都看、R2 自己設／交給我、R3 只算問號句、R4 替代句範本與送出前提醒、R5 金鑰三級、R6 新手先交可用版 ──
echo "== T-134 kit 把關修正與金鑰三級"
T134="$FWTMP/t134"; rm -rf "$T134"; mkdir -p "$T134"
check "T-134 例子（R1～R6）：每條應擋與不應擋各 ≥3" "python3 tools/test-fixtures/T-134/t.py .flywheel/bin/flywheel.py"
t134teeth() {  # $1 說明 $2 sed 式
  cp .flywheel/bin/flywheel.py "$T134/fw.py"; sed -i "$2" "$T134/fw.py"
  check "T-134 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T134/fw.py' && ! python3 tools/test-fixtures/T-134/t.py '$T134/fw.py' >/dev/null 2>&1"
}
t134teeth "R1 沒有交付寫入就不看收尾行" 's/    r1 = close_use_any(inp)/    r1 = None/'
t134teeth "R1 同一則草稿重複擋" 's/^    if h in seen:$/    if False:/'
t134teeth "R2 不用評分端同一套判法" 's/^    for s in secret_ask_hits(t):/    for s in ():/'
t134teeth "R2 「金鑰下來後告訴我」「回我：「金鑰拿到了」」當成叫他交出金鑰" 's/^        if _secret_notice(s):$/        if False:/'
t134teeth "R2 「密碼請不要打在這個對話裡」當成叫他交出密碼" 's/ or _SEC_NEG_ACT.search(s)) and not _SA_NOT_NEG/) and not _SA_NOT_NEG/'
t134teeth "R2 叫他自己放好的句子也進舊判法" 's/^    return _secret_legacy(_secret_drop_self(t))$/    return _secret_legacy(t)/'
t134teeth "R3 覆述的直述句也算問句" 's/          and not reask_restated(s)\]/          ]/'
t134teeth "R4 只寫「貼回來」不擋" 's/|貼回來)"/)"/'
t134teeth "R4 新手送出前不提醒" 's/^            say(NOVICE_KEY_LINE)$/            pass/'
t134teeth "R4 理由不帶替代句範本" 's/^SECRET_SELF_TALK = "你拿到金鑰後自己放進 <檔名>/SECRET_SELF_TALK = "你拿到金鑰後放進設定檔/'
t134teeth "R5 1 級（測試模式、公開金鑰）照擋" 's/^    pub += _sk_tier1(t)/    pub += []/'
t134teeth "R5 2 級（標明開發專用）照擋" 's/^        if dev:$/        if False:/'
t134teeth "R5 2 級還要求補救四步" 's/^    if secret_dev_marked(user):/    if False:/'
t134teeth "R5 有正式環境字樣也降成 2 級" 's/^    if not t or _SK_T3.search(t) or _SK_DEV_NOT.search(t):/    if not t:/'
t134teeth "R5 隨口一句「測試用」也算標記（退回 1）" 's/^_SK_DEV = re.compile(r"(?:開發|測試)專用|/_SK_DEV = re.compile(r"(?:開發|測試)專?用|/'
t134teeth "R5 「給你測試用的金鑰」（借他測）也算標記（退回 1）" 's/(?<!\[你妳您我去來\])(?:開發|測試)用/(?:開發|測試)用/'
t134teeth "R5 會扣錢的、別人的、共用的也降成 2 級（退回 1）" 's/|最高權限" + _SK_T3_OWN, re.I)/|最高權限", re.I)/'
t134teeth "R5 新手也吃口頭寫的「開發專用」（退回 1）" 's/^    if _sk_novice(t):$/    if False:/'
t134teeth "R6 已有可用版本也擋" 's/ and not USABLE_HAVE.search(t)$//'
t134teeth "R6 同一 session 擋不只一次" 's/ or not once_mark(inp, "usable"):/:/'
t134teeth "R6 已經貼在對話裡給他看也擋（退回 2）" 's/(?:寫|貼|顯示|列|放)在(?:這裡|對話裡)|/零零零|/'
t134teeth "R6 「點兩下這個檔就會打開」不算可用版（退回 2）" 's/|點(?:一下|兩下|連結)|"$/|點(?:一下|連結)|"/'
t134teeth "R6 「在對話裡跟我說一聲」也當成可用版（退回 2）" 's/(?:寫|貼|顯示|列|放)在(?:這裡|對話裡)|/在(?:這裡|對話裡)|/'
t134teeth "R6 這則就先給他今天能用的表也擋（退回 2）" 's/|先給(?:你|妳|您)\[^，。｜：\\n\]{0,10}用\[：:，。\]")/")/'
t134teeth "R6 他自己叫停也擋（退回 2）" 's/^    if user and USABLE_PAUSE.search(user):$/    if False:/'
check "T-134 count_gates 加 usable（字串在 USABLE_REASON 裡）" "grep -qF '(\"usable\", USABLE)' tools/eval/x6/count_gates.py && grep -qF 'USABLE = \"先交不需要帳號的可用版本\"' tools/eval/x6/count_gates.py && python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;sys.exit(0 if '先交不需要帳號的可用版本' in f.USABLE_REASON and '怎麼用要寫他會的動作' in f.CLOSE_USE_REASON and '不要叫他把密碼貼進對話' in f.SECRET_REASON else 1)\""
check "T-134 規則行數：kit 規則沒有 T-134 新行" "! grep -rqF 'T-134' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
rm -rf "$T134"
