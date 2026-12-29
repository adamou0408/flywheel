# T-168：規則瘦身（只留安全底線）＋協作層在 Claude Projects 裡讓位（D-398、D-399）。由 tools/test.sh source。
# T-141、T-145、T-147、T-150 的例子大多測已刪的把關；仍有效的（貼金鑰、卡住的說法、上一段沒收尾、讀紀錄共用）收進這裡
cd "$SRC/.."
echo "== T-168 規則瘦身與協作層讓位"
T168="$FWTMP/t168"; rm -rf "$T168"; mkdir -p "$T168"
check "T-168 例子（R2～R4）" "python3 tools/test-fixtures/T-168/t.py .flywheel/bin/flywheel.py"
T168N=0
t168teeth() {  # $1 說明 $2 sed 式 $3 只跑哪一段（省時間，預設 core）；每條各用一個檔名：同名同大小、同一秒內改兩次，Python 會沿用上一條的快取
  T168N=$((T168N + 1)); cp .flywheel/bin/flywheel.py "$T168/fw$T168N.py"; sed -i "$2" "$T168/fw$T168N.py"
  check "T-168 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T168/fw$T168N.py' && python3 tools/test-fixtures/T-168/t.py '$T168/fw$T168N.py' ${3:-core} 2>&1 | grep -q '項不符'"
}
# R2 安全底線要接在 hook 上
t168teeth "R2 收尾拿掉先問真假" '/^STOP_GUARDS = /,/)$/s/real_first_block, //'
t168teeth "R2 收尾拿掉叫他貼密碼" '/^STOP_GUARDS = /,/)$/s/ secret_block,//'
t168teeth "R2 收尾拿掉金鑰檔" '/^STOP_GUARDS = /,/)$/s/ key_file_block,//'
t168teeth "R2 送出前拿掉第一筆先問" 's/for fn in (try_first_hint, first_real_hint, out_send_hint):/for fn in (out_send_hint,):/'
t168teeth "R2 送出前拿掉外送先問" 's/for fn in (try_first_hint, first_real_hint, out_send_hint):/for fn in (try_first_hint, first_real_hint):/'
t168teeth "R2 他明說直接記也提醒先問" 's/^    if try_direct(text):  # T-163 R2.*$/    if False:/'
t168teeth "R2 一則給兩條真假理由" 's/^    return try_first_block(inp) or first_write_block(inp) or first_cmd_block(inp)$/    return "".join(filter(None, (f(inp) for f in (try_first_block, first_write_block, first_cmd_block)))) or None/'
# R3 重寫那一輪才寫入
t168teeth "R3 重寫輪一律放行（改之前的行為）" '/^def real_first_block/,/^def /s/^    if inp.get("stop_hook_active"):$/    if inp.get("stop_hook_active"):\n        return None/'
t168teeth "R3 退回之前寫過的也擋" 's/^        if wrote(before) or not wrote(after):$/        if not wrote(after):/'
t168teeth "R3 重寫輪沒寫入也擋" 's/^        if wrote(before) or not wrote(after):$/        if wrote(before):/'
t168teeth "R3 看不到退回訊息就當全是重寫輪" 's/^        if TURN_REDO\[0\] is None:$/        TURN_REDO[0] = TURN_REDO[0] or 0\n        if False:/'
t168teeth "R3 重寫輪和第一次共用額度" 's/^    return "-redo" if inp.get("redo") else ""$/    return ""/'
t168teeth "R3 認不得 Stop 的退回訊息" 's/content.lstrip().startswith("Stop hook feedback")$/False/'
# R4 協作層讓位
t168teeth "R4 認不得平台的環境變數" 's/os.environ.get("CLAUDE_CODE_PROJECTS_SESSION", "").lower() in ("1", "true")$/False/' projects
t168teeth "R4 不管在哪都讓位" 's/os.environ.get("CLAUDE_CODE_PROJECTS_SESSION", "").lower() in ("1", "true")$/True/' projects
t168teeth "R4 手動關掉讓位無效" 's/^    return v == "1" if v in ("0", "1") else /    return True if v == "1" else /' projects
for fn in other_lead parallel_line lead_lock_line watchdog_setup_line cmd_patrol cmd_watchdog_queue cmd_watchdog_prompt cmd_lead_check; do
  t168teeth "R4 $fn 不讓位" "/^def $fn(/,/^def zz/{0,/in_projects()/s/in_projects()/False/}" projects
done
t168teeth "R4 換線提醒不讓位" 's/^        pj = in_projects()  # .*$/        pj = False/' projects
t168teeth "R4 待接內容照叫他換線" 's/^            pj = in_projects()  # 交接.*$/            pj = False/' projects
t168teeth "R4 待接內容整段丟掉" 's/^            say(pend + .*$/            pass/' projects
t168teeth "R4 壓縮前照提換線" 's/("。" if in_projects() else "；(4)/("。" if False else "；(4)/' projects
t168teeth "R4 gc 照提看門狗排程" 's/^    if not in_projects():$/    if True:/' projects
t168teeth "R4 開場不說已交給平台" '/^        if in_projects():$/,+1s/say(PROJECTS_LINE)/pass/' projects
# 上一段沒收尾（T-145 R2、T-147 R7）
t168teeth "沒收尾：送出訊息不記號" 's/^        open_turn_start(inp)  # T-145 R2/        pass  # T-145 R2/'
t168teeth "沒收尾：收尾不清記號" 's/^        open_turn_end(inp)  # T-145 R2/        pass  # T-145 R2/'
t168teeth "沒收尾：不看時間上限" 's/        if hours > budget_num(/        if False and hours > budget_num(/;s/            if hours > budget_num(/            if False and hours > budget_num(/'
t168teeth "沒收尾：續接與壓縮也提示" 's/or inp.get("source") not in ("startup", "clear", None):$/or False:/'
t168teeth "沒收尾：自己的記號也算" 's/if not sid or not other or other == sid or at is None:/if not sid or not other or at is None:/'
t168teeth "沒收尾：開場沒帶對話編號也提示" 's/if not sid or not other or other == sid or at is None:/if not other or other == sid or at is None:/'
t168teeth "沒收尾：被擋下也清記號" '/^def hook_stop/,/^def /s/^    else:$/    if True:/'
t168teeth "沒收尾：記號不以對話為鍵" 's/    return run_file(f"openturn-{sid}.json")/    return run_file("openturn.json")/'
t168teeth "沒收尾：接手後不標記" 's/seen.get(other) == str(old.get("at")):$/False:/'
# 卡住的說法（T-145 R3）
t168teeth "短指令照舊算卡住" 's/    return bool(SHORT_CMD_RE.match(core or ""))/    return False/'
t168teeth "句中有然後就算" 's/for w in LOST_WORDS if w != "然後") or bool(LOST_THEN_RE.match(core))/for w in LOST_WORDS)/'
t168teeth "單獨問然後呢不算" 's/ or bool(LOST_THEN_RE.match(core))$//'
t168teeth "開頭是然後的問句不算" 's/ or lost_then_question(s, core)))$/))/'
# 一次 Stop 只讀一次紀錄（T-147）
t168teeth "讀紀錄 Stop 指令不開共用" 's/^        dialog_memo_start()  # T-147.*$/        pass/'
t168teeth "讀紀錄 平常也共用" 's/^DIALOG_MEMO = None  # T-147.*$/DIALOG_MEMO = {}/'
t168teeth "讀紀錄 共用時仍每次重讀" 's/^    if memo is None or not isinstance(path, str):$/    if True:/'
t168teeth "讀紀錄 回傳不是副本" 's/^    return list(pairs), list(users), last$/    return memo[path]/'
# 規則區塊：只留原則與底線
AB168=.flywheel/kit/agents-block.md
check "T-168 R1：規則區塊 ≤7,484 位元組（瘦身前 14,969 的一半）、≤60 行、沒有任務單編號" "[ \$(wc -c < $AB168) -le 7484 ] && [ \$(wc -l < $AB168) -le 60 ] && ! grep -qE 'T-[0-9]{3}' $AB168"
for w in '1. 先問真假：.*他說真的才寫.*確認過一次不再問' '2. 不貼祕密：.*不經過對話，也不叫他貼' '3. 不外送資料：.*先問，他同意前只用替身' '4. 金鑰不進檔案：.*專案裡的任何檔案' '5. 不可逆先問：.*先在複製的那份試換過.*備份放哪、出問題怎麼回復'; do
  check "T-168 R1：安全底線有「${w%%：*}」，AGENTS.md 同步" "grep -q '^$w' $AB168 && grep -q '^$w' AGENTS.md"
done
check "T-168 R1：派工行有獨立驗收（沒參與的人、退回後再驗）與 Projects 讓位" "grep -F '**派工與驗收**' $AB168 | grep -F '寫的人不自己驗收' | grep -F '沒參與的人驗過' | grep -F '退回補件後再驗一次' | grep -qF '在 Claude Projects 裡執行時'"
check "T-168 R1：收尾行「做好了｜怎麼用｜還差」與出問題怎麼回復" "grep -F '做好了：…｜怎麼用：…｜還差：…' $AB168 | grep -qF '出問題怎麼回復'"
check "T-168 R4：handoff、resume 寫明在 Projects 裡不換線、不搶 lead" "grep -F 'Claude Projects' .flywheel/kit/skills/handoff/SKILL.md | grep -qF '不換線' && grep -F 'Claude Projects' .flywheel/kit/skills/resume/SKILL.md | grep -qF '搶 lead'"
check "T-141 R4：decision-card 範本句有白話版" "grep -qF '我先在複製的那份試換過，120 筆都對' .flywheel/kit/skills/decision-card/SKILL.md"
rm -rf "$T168"
