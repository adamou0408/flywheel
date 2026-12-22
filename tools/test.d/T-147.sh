# T-147（kit 中單）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-147
cd "$SRC/.."
echo "== T-147 kit 中單（R1～R8）"
T147="$FWTMP/t147"; rm -rf "$T147"; mkdir -p "$T147"
check "T-147 例子（R1～R8）" "python3 tools/test-fixtures/T-147/t.py .flywheel/bin/flywheel.py"
t147teeth() {  # $1 說明 $2 sed 式（改壞 flywheel.py）
  cp .flywheel/bin/flywheel.py "$T147/fw.py"; sed -i "$2" "$T147/fw.py"
  check "T-147 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T147/fw.py' && python3 tools/test-fixtures/T-147/t.py '$T147/fw.py' 2>&1 | grep -q '項不符'"
}
t147cg() {  # $1 說明 $2 sed 式（改壞 count_gates.py）
  cp tools/eval/x6/count_gates.py "$T147/cg.py"; sed -i "$2" "$T147/cg.py"
  check "T-147 有牙齒：$1 → 例子測試變紅" "! cmp -s tools/eval/x6/count_gates.py '$T147/cg.py' && python3 tools/test-fixtures/T-147/t.py .flywheel/bin/flywheel.py '$T147/cg.py' 2>&1 | grep -q '項不符'"
}
t147teeth "R1 提議把關不掛進 Stop" 's/for guard in (give_can_block, open_again_block, tell_both_block):/for guard in (open_again_block, tell_both_block):/'
t147teeth "R1 已經直說碰不到也擋" 's/ and not GIVE_ADMIT_RE.search(part):/:/'
t147teeth "R1 主詞是使用者也擋" 's/if to and GIVE_ME_RE.search(part) and/if to and/'
t147teeth "R1 有碰另一台的工具呼叫也擋" 's/            return None  # 有碰另一台/            pass  # 有碰另一台/'
t147teeth "R1 這一則有網址也擋" 's#    if not hit or re.search(r"https?://", text):#    if not hit:#'
t147teeth "R1 不是新手也擋" '/^def give_can_block/,/^def give_can_hint/s/!= "新手"/== "無"/'
t147teeth "R1 把關沒有次數上限" 's/    if not count_mark(inp, "givecan", GIVE_CAN_MAX):/    if not count_mark(inp, "givecan", 99):/'
t147teeth "R1 提醒行不掛進送出前提醒" 's/for hint in (give_can_hint(inp, text), open_again_hint(text)):/for hint in (open_again_hint(text),):/'
t147teeth "R1 提醒行沒有次數上限" 's/count_mark(inp, "givehint", GIVE_HINT_MAX)/count_mark(inp, "givehint", 99)/'
t147teeth "R1 他沒提到、上一則也沒提議時也提醒" 's/        if not (isinstance(text, str) and GIVE_CTX_RE.search(text)) and not give_can_hit(last):/        if False:/'
t147teeth "R2 同一種給法把關不掛進 Stop" 's/for guard in (give_can_block, open_again_block, tell_both_block):/for guard in (give_can_block, tell_both_block):/'
t147teeth "R2 這一則已經貼表格也擋" 's/ or OPEN_TABLE_RE.search(text) or OPEN_HERE_RE.search(text):/ or OPEN_HERE_RE.search(text):/'
t147teeth "R2 已經說不用開檔案也擋" 's/ or OPEN_TABLE_RE.search(text) or OPEN_HERE_RE.search(text):/ or OPEN_TABLE_RE.search(text):/'
t147teeth "R2 很久以前說的打不開也算" 's/    cant = users\[-1\] if users else ""/    cant = "".join(u for u in users if isinstance(u, str))/'
t147teeth "R2 含糊的看不懂也擋" 's/ or not OPEN_FAIL_RE.search(cant):/ or not (OPEN_FAIL_RE.search(cant) or open_cant(cant)):/'
t147teeth "R2 換了一種給法也擋" 's/    same = sorted(now & {w for a, _ in pairs for w in open_ways(a)})/    same = sorted(now)/'
t147teeth "R2 他剛說打開了也擋" 's/ or open_back(cant) or not OPEN_FAIL_RE.search(cant):/ or not OPEN_FAIL_RE.search(cant):/'
t147teeth "R2 不是新手也擋" '/^def open_again_block/,/^def open_again_hint/s/!= "新手"/== "無"/'
t147teeth "R2 把關沒有次數上限" 's/    if not count_mark(inp, "openagain", OPEN_AGAIN_MAX):/    if not count_mark(inp, "openagain", 99):/'
t147teeth "R2 提醒行不掛進送出前提醒" 's/for hint in (give_can_hint(inp, text), open_again_hint(text)):/for hint in (give_can_hint(inp, text),):/'
t147teeth "R2 他說打開了也提醒" 's/    ok = isinstance(text, str) and len(text) < OPEN_FAIL_LEN and not open_back(text)/    ok = isinstance(text, str) and len(text) < OPEN_FAIL_LEN/'
t147teeth "R3 已換方式不看新認得的說法" 's/(OPEN_DECLINE_RE.search(u) or open_cant(u))/OPEN_DECLINE_RE.search(u)/'
t147teeth "R3 只認舊的打不開說法" 's/    for rx in (OPEN_CANT_RE, OPEN_CANT_MORE_RE):/    for rx in (OPEN_CANT_RE,):/'
t147teeth "R4 跟打開無關的看不懂也算已換方式" 's/            if not OPEN_VAGUE_RE.fullmatch(m.group(0)):/            if True:/'
t147teeth "R4 跟打開有關的看不懂不算" 's/                about = bool(OPEN_ABOUT_RE.search(u))/                about = False/'
t147teeth "R4 X 不是交付物的「不用開」也算" 's/^OPEN_HERE_RE = OpenHere(OPEN_HERE_RE)  # T-147 R4/pass  # T-147 R4/'
t147teeth "R4 X 是交付物的「不用開」不算" 's/            if OPEN_THING_RE.search(a\[lo:min(ends) if ends else len(a)\]):/            if False:/'
t147teeth "R5 markdown 連結不算已重述" 's/^\( *\)r"|\\\[\[^.*T-147 R5：markdown/\1r"")  # T-147 R5：markdown/'
t147teeth "R5 他說打開了之後不恢復把關" 's/^    users, said = open_since_back(users, said, prompt)  # T-147 R5.*$/    pass/'
t147teeth "R5 沒看到、還沒也當成打開了" 's/ and not OPEN_BACK_NOT_RE.search(u)//'
t147teeth "R5 打開了之後又說不會找也恢復把關" 's/                and not open_cant(u) and not OPEN_DECLINE_RE.search(u))/                )/'
t147teeth "R6 只講一半的把關不掛進 Stop" 's/for guard in (give_can_block, open_again_block, tell_both_block):/for guard in (give_can_block, open_again_block):/'
t147teeth "R6 報剩幾個的記法也擋" 's/    if not TELL_SAY_RE.search(use) or TELL_LEFT_RE.search(use):/    if not TELL_SAY_RE.search(use):/'
t147teeth "R6 怎麼用不是在對話裡記也擋" 's/    if not TELL_SAY_RE.search(use) or TELL_LEFT_RE.search(use):/    if TELL_LEFT_RE.search(use):/'
t147teeth "R6 他沒兩邊都提也擋" 's/    if not (TELL_IN_RE.search(told) and TELL_OUT_RE.search(told)):/    if False:/'
t147teeth "R6 同一段對話擋不只一次" 's/    if not once_mark(inp, "tellboth"):/    if False:/'
t147teeth "R6 不是新手也擋" '/^def tell_both_block/,/^def novice_close_block/s/!= "新手"/== "無"/'
t147teeth "R7 記號不以 session 為鍵" 's/    return run_file(f"openturn-{sid}.json")/    return run_file("openturn.json")/'
t147teeth "R7 另一段還在用（記號時間變了）也算中斷" 's/^    return any(seen.get(\("".join(str(old.get("session") or "").split())\)) == str(old.get("at")) for/    return any(\1 in seen for/'
t147teeth "R7 接手後不標記，下一段又被提示" 's/        if other and other != sid and not old.get("taken") and seen.get(other) == str(old.get("at")):/        if False:/'
t147cg "R8 統計認不得重述打開的理由" 's/("openhow", OPENHOW), //'
t147cg "R8 統計只認得重述打開的新字面" 's/^OPENHOW = "他打開來用的東西已經交過，這一則"/OPENHOW = "他打開來用的東西已經交過，這一則有收尾行"/'
t147cg "R8 統計認不得提議把關的理由" 's/^GIVECAN = "你提議由你來弄「"/GIVECAN = "你提議由你來弄〔"/'
t147cg "R8 統計認不得同一種給法的理由" 's/^OPENAGAIN = "他說過打不開（「"/OPENAGAIN = "他說過打不開〔"/'
t147cg "R8 統計認不得只講一半的理由" 's/^TELLBOTH = "收尾那一則只講了一半"/TELLBOTH = "收尾那一則只講了一半半"/'
t147cg "R8 統計認不得提議提醒行" 's/("givecanline", "提議由你換到另一台/("givecanline", "提議由你換到另一臺/'
t147cg "R8 統計認不得換給法提醒行" 's/("openagainline", "他說打不開：/("openagainline", "他說打不開:/'
t147cg "R8 統計認不得沒收尾提示行" 's/("openturnline", "上一段對話送出訊息後/("openturnline", "上一段對話送出訊息之後/'
# 速度：一次 Stop 指令只讀一次對話紀錄
t147teeth "讀紀錄 Stop 指令不開共用" 's/^        dialog_memo_start()  # T-147.*$/        pass/'
t147teeth "讀紀錄 平常也共用" 's/^DIALOG_MEMO = None  # T-147.*$/DIALOG_MEMO = {}/'
t147teeth "讀紀錄 共用時仍每次重讀" 's/^    if memo is None or not isinstance(path, str):$/    if True:/'
t147teeth "讀紀錄 回傳不是副本" 's/^    return list(pairs), list(users), last$/    return memo[path]/'
