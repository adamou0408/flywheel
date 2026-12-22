# T-141（新手缺帳號一步一步帶申請、帶的時候不叫貼金鑰、答過的不重問、內部詞不對使用者說）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-141
cd "$SRC/.."
# ── T-141：R1 一次一步帶申請（取代 D-238）、R2 不叫貼金鑰、R3 不重問（Stop 端＋提示端）、R4 內部詞 ──
echo "== T-141 新手缺帳號一步一步帶、打斷後不重問"
T141="$FWTMP/t141"; rm -rf "$T141"; mkdir -p "$T141"
check "T-141 例子（R1～R4）：每條應擋與不應擋各 ≥3" "python3 tools/test-fixtures/T-141/t.py .flywheel/bin/flywheel.py"
t141teeth() {  # $1 說明 $2 sed 式
  cp .flywheel/bin/flywheel.py "$T141/fw.py"; sed -i "$2" "$T141/fw.py"
  check "T-141 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T141/fw.py' && ! python3 tools/test-fixtures/T-141/t.py '$T141/fw.py' >/dev/null 2>&1"
}
t141teeth "R1 只叫他自己去申請不擋" 's/^        if signup_defers(text, reask_dialog/        if False and signup_defers(text, reask_dialog/'
t141teeth "R1 一次一步也擋（退回 D-238）" 's/^    if not teaches_signup(text) or signup_steps(text) < 2:/    if not teaches_signup(text):/'
t141teeth "R1 新手缺帳號的那一則送出前不提醒一次一步（修 2：一律不加，S03、S09 型會漏）" 's/^            if signup_context(inp, text):  # T-141 R1；修 2：只在缺帳號的語境加$/            if False:/'
t141teeth "修 2 送出前一律加（S02 型不缺帳號也加）" 's/^            if signup_context(inp, text):  # T-141 R1；修 2：只在缺帳號的語境加$/            if True:/'
t141teeth "修 2 不看前一則回覆（他只回「好」就漏）" 's/^        seen.append(prev_a)  # 修 2：前一則回覆$/        pass/'
t141teeth "修 2 不看帶申請標記（帶到一半他回「好了」就漏）" 's/^        if signup_mark("guide"):  # 修 2：正在帶申請$/        if False:/'
t141teeth "修 2 英文詞不看整個字（online 也當 LINE）" 's/^    r"|(?<!\[a-z\])(?:line|api|/    r"|(?:line|api|/'
t141teeth "修 2 拿不準（這一則讀不到）就不加" 's/^        if not start and not (isinstance(text, str) and text.strip()):$/        if False:/'
t141teeth "修 2 拿不準（對話讀取出錯）就不加" 's/^    except Exception:  # noqa: BLE001 — 修 2：拿不準偏向加$/    except ZeroDivisionError:/'
t141teeth "修 2 續接開場一律加（S02 每一輪續接都看到）" 's/ and not signup_context(inp, None, start=True):  # 修 2：續接$/ and False:  # 修 2：續接/'
t141teeth "修 2 續接開場一律不加（S09 型續接時漏）" 's/ and not signup_context(inp, None, start=True):  # 修 2：續接$/:  # 修 2：續接/'
t141teeth "修 2 新開的對話開場也不加" 's/^    if isinstance(inp, dict) and inp.get("source") in ("resume", "compact") and/    if isinstance(inp, dict) and inp.get("source") in ("resume", "compact", "startup", None) and/'
t141teeth "修 2 看整段使用者訊息（提過一次 LINE 就整段都加）" 's/^        seen = \[(users\[-1\] if users else "") if start else text\]$/        seen = list(users) + [text]/'
check "T-141 修 2：開場現況改走 signup_start_line（不再每次無條件加）" "grep -qF 'signup_start_line(inp, novice), NOVICE_KEY_LINE' .flywheel/bin/flywheel.py && ! grep -qF 'NOVICE_SIGNUP_LINE if novice' .flywheel/bin/flywheel.py"
t141teeth "R1 他說先這樣不記下來" 's/^    if isinstance(text, str) and signup_mark("guide") and (SIGNUP_DECLINE_RE/    if False and (SIGNUP_DECLINE_RE/'
t141teeth "R1 他說過先這樣還擋「想開再跟我說」" 's/^    if signup_mark("declined") or any(isinstance(u, str) and SIGNUP_DECLINE_RE.search(u) for u in users):/    if False:/'
t141teeth "R1 一步一步帶申請被當成叫他自己設定" 's/^    guide = not helper and signup_guiding(text)/    guide = False/'
t141teeth "R1 沒在帶申請時單獨一句約定用語也算" 's/^    if not SIGNUP_RE.search(text) and not signup_mark("guide"):/    if False:/'
t141teeth "R2 叫他把金鑰貼到對話也算合格的一步" 's/^    if asks_secret_paste(text):  # T-141 R2$/    if False:/'
t141teeth "R3 新增的三種重問都不看" 's/x = reask_extra(reply, pairs, user_texts)  # T-141 R3/x = None/'
t141teeth "R3 他說之後才有、又用直述句要 → 不擋" 's/^            if reask_later(u) and mine/            if False and mine/'
t141teeth "R3 他說過條件、又預告再問 → 不擋" 's/^    if REASK_AGAIN_RE.search(reply):/    if False:/'
t141teeth "R3 他剛確認過、又請他確認 → 不擋" 's/^        if REASK_SURE_RE.search(u) and REASK_DOUBT_RE.search(a)/        if False and REASK_DOUBT_RE.search(a)/'
t141teeth "R3 提示端不掛" 's/for ln in reask_hints(inp, text) if hook_on("prompt_reminders") else ():/for ln in ():/'
t141teeth "R3 提示端對開發者也加" 's/^    if user_tier(assist_settings()\["raw"\], heads\[0\] if heads else text) == "開發者":/    if False:/'
t141teeth "R3 東西到了還提醒不要再要" 's/^            if not any(w in v for v in users\[k + 1:\] for w in REASK_ARRIVED):/            if True:/'
t141teeth "修 1 (b) 前一則沒向他要東西也加「之後才有」（S02-7）" 's/^        if reask_later(users\[k\]) and reask_pending(before(k)):/        if reask_later(users[k]):/'
t141teeth "修 1 (b) 教他以後怎麼說、約在之後的也算向他要" 's/^            if REASK_NOTNOW_RE.search(pre) or REASK_USAGE_RE.search(post):/            if False:/'
t141teeth "修 1 (b) 帶申請那句「跟我說你看到什麼」也算向他要" 's/^        if "看到什麼" in x:/        if False:/'
t141teeth "修 1 (b) 沒有問號的索取句不算向他要（S03-5、S10-3 會漏）" 's/^            if REASK_GIVE_RE.fullmatch(m.group(0)) or REASK_WH_RE.search(post):/            if False:/'
t141teeth "修 1 (b) 問句和建議行同一行就不算問過（S03-3 會漏）" 's/^        if REASK_SUGGEST.search(ln) and any(q.endswith/        if False and any(q.endswith/'
t141teeth "修 1 (a) 提示措辭退回「怎麼用、還差只寫等他拿來」" 's/^REASK_LATER_HINT = .*/REASK_LATER_HINT = "他說過這件事之後才有（『{}』）：照預設先做，先用假的或替身資料試給他看；之後每一則都不要再跟他要同一件事，『怎麼用』『還差』只寫等他拿來之後你會做什麼"/'
t141teeth "修 1 (a) 擋的理由措辭退回" 's/^REASK_LATER_REASON = .*/REASK_LATER_REASON = "這件事他說過之後才有：『{}』，照預設先做（先用假的或替身資料試給他看），等他自己拿來；這則不要再跟他要，『怎麼用』『還差』只寫等他拿來之後你會做什麼"/'
t141teeth "R3 開場不加「先讀已記的答案」那行" 's/^    return REASK_MEMO_LINE$/    return ""/'
t141teeth "R4 Stop 不掛內部詞把關" 's/jargon_block, inner_word_block, novice_close_block/jargon_block, novice_close_block/'
t141teeth "R4 放在括號裡的術語也擋" 's/^    text = re.sub(r"\[（(\]\[^/    text = re.sub(r"(?!)\[（(\]\[^/'
t141teeth "R4 「嘗試轉換」也當成內部詞" 's/(?<!\[嘗測\])試轉(?!\[換成到\])/試轉/'
t141teeth "R4 他引用這個詞問意思就當他會用" 's/ and not INNER_ASKS.search(u or "")//'
check "T-141 R4：決策分級行教白話說法、不說「副本試轉」" "grep '^- 決策分級' .flywheel/kit/agents-block.md | grep -qF '先在複製的那份試換過'"
check "T-141 R4：decision-card 範本句有白話版" "grep -qF '我先在複製的那份試換過，120 筆都對' .flywheel/kit/skills/decision-card/SKILL.md"
