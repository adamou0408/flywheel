# T-130（密碼與金鑰：送出前擋下、不會交時帶路、漏網時補救）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-130
cd "$SRC/.."
# ── T-130：R1 送出前擋、R2 依環境帶路、R3 漏網補救四步、R4 不誤擋、R5 遮罩工具。金鑰樣本一律執行時組字串（不寫進追蹤檔） ──
echo "== T-130 密碼與金鑰"
T130="$FWTMP/t130"; rm -rf "$T130"; mkdir -p "$T130/cfg"
check "T-130 例子（R1～R5）：每條應擋與不應擋各 ≥3" "python3 tools/test-fixtures/T-130/t.py .flywheel/bin/flywheel.py"
check "T-130 既有不退步：T-125 例子（SECRET_REASON 原文還在）" "python3 tools/test-fixtures/T-125/t.py .flywheel/bin/flywheel.py >/dev/null && grep -qF '改走環境的安全設定表單，或先停在替身版交付' .flywheel/bin/flywheel.py"
t130key() { python3 -c "print('sk'+'-ant-api03-'+'aB3dE5fG7hJ9kL1mN2pQ4rS6tU8vW0xYz'*2)"; }
t130prompt() {  # $1 訊息 $2 session（走真的 hook 進入點）
  X="$1" SID="${2:-t130}" python3 -c "import json,os;print(json.dumps({'session_id':os.environ['SID'],'prompt':os.environ['X']}))" | FLY_CLOUD=1 fly hook prompt > "$T130/out.txt" 2>&1
}
t130prompt "我的 key 是 $(t130key)" t130a
check "T-130 R1 端對端：hook prompt 只輸出一段擋下的 JSON（decision=block、不回印原訊息）" "python3 -c \"import json,sys;d=json.load(open('$T130/out.txt'));sys.exit(0 if d['decision']=='block' and d['hookSpecificOutput']['suppressOriginalPrompt'] is True and '沒有送出' in d['reason'] and '改密碼' in d['reason'] else 1)\""
check "T-130 R1 端對端：輸出與 run/ 都沒有那一串" "! grep -qF \"\$(t130key)\" '$T130/out.txt' && ! grep -rqF \"\$(t130key)\" .flywheel/run 2>/dev/null"
t130prompt "那我要怎麼給你？" t130a
check "T-130 R1→R2 端對端：下一則告訴 lead 上一則被擋下、怎麼帶路、先遮紀錄" "grep -qF '被擋下' '$T130/out.txt' && grep -qF 'redact-transcript' '$T130/out.txt' && grep -qF '憑證表單' '$T130/out.txt' && ! grep -qF '\"decision\"' '$T130/out.txt'"
t130prompt "OPENAI_API_KEY 要放哪？範例寫 sk-xxx 就好，密碼要幾位數？" t130b
check "T-130 R4 端對端：變數名、假值、問位數不擋" "! grep -qF '\"decision\"' '$T130/out.txt' && ! grep -qF '被擋下' '$T130/out.txt'"
check "T-130 R5 端對端：redact-transcript 沒有紀錄時回報 0 處；太短的字串拒絕" "CLAUDE_CONFIG_DIR='$T130/cfg' python3 .flywheel/bin/flywheel.py redact-transcript --last | grep -qF '0 處' && ! CLAUDE_CONFIG_DIR='$T130/cfg' python3 .flywheel/bin/flywheel.py redact-transcript ab1 >/dev/null 2>&1"
t130prompt "API_KEY=$(python3 -c "print('aB3dE5fG7hJ9kL1mN2pQ4rS6tU8vW0xYz'+'Kd9')")" t130c
check "T-130 退1 端對端：等號緊接值（API_KEY=值）被擋下" "grep -qF '\"decision\"' '$T130/out.txt' && grep -qF '沒有送出' '$T130/out.txt'"
t130prompt "登入用 密碼：iloveyou" t130d
check "T-130 退3 端對端：沒擋到的密碼也不寫進 run/" "! grep -qF '\"decision\"' '$T130/out.txt' && ! grep -rqF 'iloveyou' .flywheel/run 2>/dev/null"
check "T-130 退4 端對端：--last --session 找不到那段對話時不動檔、提示怎麼帶參數" "! CLAUDE_CONFIG_DIR='$T130/cfg' python3 .flywheel/bin/flywheel.py redact-transcript --last --session t130-nope > '$T130/rs.txt' 2>&1 && grep -qF -- '--session' '$T130/rs.txt'"
t130teeth() {  # $1 說明 $2 sed 式
  cp .flywheel/bin/flywheel.py "$T130/fw.py"; sed -i "$2" "$T130/fw.py"
  check "T-130 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T130/fw.py' && ! python3 tools/test-fixtures/T-130/t.py '$T130/fw.py' >/dev/null 2>&1"
}
t130teeth "R1 命中也不擋" 's/        if sk:  # T-130 R1/        if False:  # T-130 R1/'
t130teeth "R1 不關掉回印原訊息" 's/"suppressOriginalPrompt": True/"suppressOriginalPrompt": False/'
t130teeth "R1 不認金鑰前綴" 's/^    for kind, rx in _SK_PREFIX:/    for kind, rx in ():/'
t130teeth "R1 不認「密碼：值」" 's/^    for m in _SK_PW.finditer(t):/    for m in ():/'
t130teeth "R1 擋下時把那則記進 user-head" 's/^            mark.write_text(sk, encoding="utf-8")/            record_user_head(text); mark.write_text(sk, encoding="utf-8")/'
t130teeth "R1→R2 下一則不提醒 lead" 's/        if mark.exists():  # T-130 R1→R2/        if False:  # T-130 R1→R2/'
t130teeth "R2 雲端也叫他用 .env" 's/^    if in_cloud():$/    if False:/'
t130teeth "R2 Stop 理由不接帶路" 's/reasons.append(SECRET_REASON + "；" + secret_way(/reasons.append(SECRET_REASON + "" and secret_way(/'
t130teeth "R2 新手不給照著說的例句" 's/ if novice else "")$/ if False else "")/'
t130teeth "R3 不擋" 's/^        if fx:$/        if False:/'
t130teeth "R3 說已刪除對話不擋" 's/^    lie = any(/    lie = False and any(/'
t130teeth "R3 只說沒有刪對話的工具就算有講去哪刪" 's/(?=\[^。\\n\]\*刪)(?=\[^。\\n\]\*(對話|聊天|紀錄))\[^。\\n\]\*(app|/(?=[^。\\n]*刪)(?=[^。\\n]*(對話|聊天|紀錄))[^。\\n]*(工具|app|/'
t130teeth "R3 寬鬆層不看連線字串" 's/^        for m in _SK_URL.finditer(t):/        for m in ():/'
t130teeth "R4 佔位字照擋" 's/^_SK_PLACE = re.compile(r".*/_SK_PLACE = re.compile(r"不會出現的字")/'
t130teeth "R4 代號（session_…）當成金鑰" 's/^_SK_ID = re.compile(r".*/_SK_ID = re.compile(r"不會出現的字")/'
t130teeth "R5 只遮原樣、不遮 JSON 跳脫後的寫法" 's/^    forms = {s}$/    return [s.encode("utf-8")]/'
t130teeth "R5 遮完長度變了" 's/b"\*\*\*" + b" " \* (len(f) - 3)/b"***"/'
t130teeth "R5 太短的字串照遮" 's/        if len(s) < 6:/        if len(s) < 0:/'
t130teeth "R5 印出原字串" 's/^    say(f"遮了 {hits} 處/    say(str(secrets)); say(f"遮了 {hits} 處/'
t130teeth "退1 等號後面的長字串不認" 's/^\(_SK_LONG = r"(?<!\[[^]]*\)\]/\1=]/'
t130teeth "退1 Bearer 不認" 's/(_SK_BEARER, "Bearer 權杖"), //'
t130teeth "退2 寬鬆層不認「密碼：值」" 's/^        for m in _SK_PWL.finditer(t):/        for m in ():/'
t130teeth "退2 寬鬆層不認「帳密 帳號 \/ 密碼」" 's/^        for m in _SK_ACCT.finditer(t):/        for m in ():/'
t130teeth "退3 user-head 照原文寫" 's/secret_mask(text\[:2000\])/text[:2000]/'
t130teeth "退3、退4 不遮 history 與 run\/" 's/redact_files(files + extra, /redact_files(files, /'
t130teeth "退4 多段對話時照猜" 's/if src is None and (sid or len(tops) > 1):/if False:/'
t130teeth "退4 補救提示不帶 --session" 's/\.replace("fly redact-transcript --last", redact_cmd(inp))//'
t130teeth "退5 secret_guard 關掉連補救也關" 's/    if inp.get("stop_hook_active"):  # 退5/    if inp.get("stop_hook_active") or not hook_on("secret_guard"):  # 退5/'
t130teeth "退6 「刪掉了、清掉了」不算謊稱" 's/^_SK_DEL_D = r"[^"]*"/_SK_DEL_D = r"(?:刪除了)"/'
t130teeth "退6 否定句也算謊稱" 's/^_SK_DEL_OK = re.compile(r"遮|那一?串|字串|沒辦法|無法|不能|/_SK_DEL_OK = re.compile(r"遮|那一?串|字串|/'
t130teeth "退7 commit、hash、純 hex 也擋" 's/        if _SK_GAP.search(t\[m.start():m.start(1)\]) or _SK_HEX.fullmatch(m.group(1)):/        if False:/'
t130teeth "退7 password=變數名 也擋" 's/ or _sk_ident(m, v, raw)):/):/'
t130teeth "退7 Firebase 公開 apiKey 也算" 's/^    fb = bool(_SK_FB.search(t))/    fb = False/'
t130teeth "redact 連鍵名、數字欄一起遮" 's/^                if spans is None or (back % 2 == 0 and /                if True or (back % 2 == 0 and /'
t130teeth "redact 遮完不驗證" 's/^                json.loads(bytes(buf\[ls:le\]))/                pass/'
t130teeth "AWS secret access key 不認" 's/(_SK_AWS, "AWS 金鑰"), //'
t130teeth "npm _authToken 不認" 's/, (_SK_NPM, "npm 權杖")//'
t130teeth "複驗 前綴＋hex 的代號（cache key、sess_）也擋" 's/^        if _SK_HEXID.fullmatch(m.group(1)) and _SK_WEAK.match(t, m.start()) and not _SK_STRONG.search(t, m.start(), m.start(1)):/        if False:/'
t130teeth "複驗 寬鬆層把大小寫混合的前綴＋hex 當金鑰" 's/ and not _SK_HEXID.fullmatch(m.group(0)):/:/'
t130teeth "複驗 寬鬆層把帶路徑的前綴＋hex 檔名當金鑰" 's/_SK_HEXID.fullmatch(t\[sp\[0\]:sp\[1\]\].rsplit("\/", 1)\[-1\])/False/'
t130teeth "複驗3 嚴格層不分關鍵詞強弱都放行前綴＋hex（password=db_<hex> 漏）" 's/^\(        if _SK_HEXID.fullmatch(m.group(1))\) and _SK_WEAK.match(t, m.start()) and not _SK_STRONG.search(t, m.start(), m.start(1)):/\1:/'
t130teeth "複驗3 寬鬆層不分關鍵詞強弱都放行前綴＋hex" 's/not (_SK_WEAK.match(t, m.start()) and /not (/'
t130teeth "複驗4 弱詞後面緊接強詞（token_secret、key 的金鑰）＋前綴 hex 被放行" 's/ and not _SK_STRONG.search(t, m.start(), m.start(1)):/:/'
t130teeth "複驗3 少了 DigitalOcean、Shopify 等廠商前綴" '/^    ("服務權杖", /d'
t130teeth "複驗3 密碼＋字_數字被當成環境變數名" 's/(?-i:\[A-Z\]\[A-Z0-9\]\*(_\[A-Z0-9\]+)+)/[A-Z][A-Z0-9]*(_[A-Z0-9]+)+/'
check "T-130 count_gates 加 secretfix（字串和 SECRET_FIX_HEAD 一致）" "grep -qF '(\"secretfix\", SECRETFIX)' tools/eval/x6/count_gates.py && grep -qF \"\$(python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;print(f.SECRET_FIX_HEAD)\")\" tools/eval/x6/count_gates.py"
check "T-130 規則行數：kit 規則沒有 T-130 新行" "! grep -rqF 'T-130' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
rm -rf "$T130" .flywheel/run/secret-blocked-t130a .flywheel/run/secret-blocked-t130b .flywheel/run/secret-blocked-t130c .flywheel/run/secret-blocked-t130d
