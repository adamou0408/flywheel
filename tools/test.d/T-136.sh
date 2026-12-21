# T-136（T-134、T-135 把關收窄：否定與修飾對象、時態、叫停詞、並行 session、選項回話）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-136
cd "$SRC/.."
# ── T-136：R1 2 級標記詞看否定與修飾對象、R2 可用版線索看時態、R3 叫停詞、R4 沒說檔在哪、R6 待定記 session、R7 選項回話與平常話 ──
echo "== T-136 把關收窄：少見說法的漏擋與多擋"
T136="$FWTMP/t136"; rm -rf "$T136"; mkdir -p "$T136"
check "T-136 例子（R1～R4、R6、R7）：該擋與不該擋、該提示與不該提示" "python3 tools/test-fixtures/T-136/t.py .flywheel/bin/flywheel.py"
t136teeth() {  # $1 說明 $2 sed 式。改壞版要真的改到（cmp 不同）、跑得起來、而且例子測試回報「項不符」（不是語法錯）
  cp .flywheel/bin/flywheel.py "$T136/fw.py"; sed -i "$2" "$T136/fw.py"
  check "T-136 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T136/fw.py' && python3 tools/test-fixtures/T-136/t.py '$T136/fw.py' 2>&1 | grep -q '項不符'"
}
t136teeth "R1「麻煩／幫忙測試用金鑰」又當成標記詞" 's/(?<!\[忙煩\])//'
t136teeth "R1「沒有、不知道 .env.dev」不看否定" '/T-136 R1：他說沒有/d'
t136teeth "R1「.env.dev 在哪、dev only 是什麼」不看" 's/(?:是什麼|在哪)|/(?:是什麼ＸＸ)|/'
t136teeth "R1「測試用金鑰我沒有」不看" 's/{0,8}(?:沒有|找不到)", re.I)/{0,8}(?:ＸＸ)", re.I)/'
t136teeth "R1 開發專用的「電腦」也當成標明金鑰" 's/_SK_DEV.search(_SK_DEV_OBJ.sub(" ", t))/_SK_DEV.search(t)/'
t136teeth "R2 線索前面的「再、到時候、等」不看" 's/^        if _USABLE_LATER.search(head):$/        if False:/'
t136teeth "R2「傳給我，我再開始」照算" 's/^        if g.endswith("傳給我") and /        if False and /'
t136teeth "R2「寫在這裡：等待句」照算" 's/^            if mm and any(r.search(mm.group(1)) for r in USABLE_WAIT):$/            if False:/'
t136teeth "R2「先記在心裡」照算（不看後面有沒有位置）" 's/^        return bool(_USABLE_PLACE.match(tail)) and not _USABLE_LIKE.search(head)$/        return not _USABLE_LIKE.search(head)/'
t136teeth "R4 比喻（就像先記在本子上）照算" 's/ and not _USABLE_LIKE.search(head)$//'
t136teeth "R2、R4 整段不過濾線索" 's/^    t = usable_strip(t)  .*$/    pass/'
t136teeth "R3 新的叫停詞拿掉" 's/|(?:明天|下次|晚點|改天|之後|回頭)再(?:說|弄|做)|到這裡就好//'
# 第二、三輪（lead 驗收退回）：叫停改成整則判斷——叫停詞換成 〓 之後，每一小句都只能是叫停詞（前後只有語氣詞）、講自己的狀況、或「改天」
t136teeth "R3 整則不看，有叫停詞就算叫停（我要下班了，它要自己寄）" 's/^    return "〓" in rest and all(.*$/    return "〓" in rest/'
t136teeth "R3 叫停詞前面是別的話也算叫停（通知寄到這裡就好、不要明天再弄）" 's/^    _PAUSE_FILL + r"(?:〓(?:一下/    r"[^〓，]*(?:〓(?:一下/'
t136teeth "R3 叫停詞後面接別的話也算叫停（之後再說不行、我沒空自己傳、我該下班前寄）" 's/^    _PAUSE_FILL + r"(?:〓(?:一下|/    _PAUSE_FILL + r"(?:〓(?:[^〓，]|一下|/'
t136teeth "R3 「我…」開頭的小句都當成講自己的狀況（先這樣，我今天就要用）" 's/(?:忙|累|來了|顧店|有事|電腦前再說)(?:了|啦)?"/.*"/'
t136teeth "R3 講自己狀況的小句不認（先停一下，我要去顧店 被擋）" 's/(?:忙|累|來了|顧店|有事|電腦前再說)(?:了|啦)?"/ＸＸ"/'
t136teeth "R3「我沒空，改天」的改天不認（真的叫停被擋）" 's/    r"|(?:改天|明天|下次|晚點|之後|回頭)(?:吧|啦|好了)?")/    r"|ＸＸ")/'
t136teeth "R3 客氣的尾巴（先停一下好嗎）不算叫停" 's/USABLE_PAUSE.sub("〓", _PAUSE_TAIL.sub("", user or ""))/USABLE_PAUSE.sub("〓", user or "")/'
t136teeth "R3 帶問號的小句也算叫停（明天再弄？）" 's/^_PAUSE_SPLIT = re.compile(r"\[，/_PAUSE_SPLIT = re.compile(r"[?？，/'
t136teeth "R3 叫停詞（我沒空、我要下班、先這樣）拿掉" 's/先這樣|先不/先不/;s/沒空|我(?:要|得|該)(?:先)?下班|/ＸＸ|/'
t136teeth "R3 可順手收的叫停詞（我要去忙了、先不弄了）拿掉" 's/|先不(?:弄|做)了//;s/|我(?:要|得)(?:先)?去忙//'
t136teeth "R6 派工開場訊息照樣比對" 's/^    if isinstance(text, str) and (ARCH_OPENER.search(text\[:300\]) or /    if isinstance(text, str) and (False or /'
t136teeth "R6 系統通知（背景工作完成、未讀通知）照樣比對、扣待定則數" 's/ or ARCH_SYSNOTE.match(text)):$/):/'
t136teeth "R6 系統通知只認沒包起來的（包在 system-reminder 裡、前面有空白的漏掉）" 's/^ARCH_SYSNOTE = re.compile(r"\\s\*(?:<system-reminder>\\s\*)?/ARCH_SYSNOTE = re.compile(r"/'
t136teeth "R6 待定不分 session" 's/^    if sid and owner and sid != owner:  .*$/    if False:/'
t136teeth "R6 換了 session id 的同一條對話接不上" 's/^        if not fresh:$/        if True:/'
t136teeth "R6 並行的別條對話也算在這題上" 's/^        if not fresh:$/        if False:/'
t136teeth "R7 kit 用詞（fly check、假設卡）不當泛詞" 's/"假設卡", "決策卡", "任務單", "fly check", "fly")/"ＸＸＸ")/'
t136teeth "R7 不說「選 A」的選法不認" '/^    return any(not ARCH_CHOICE_NO/s/return any(/return False and any(/'
t136teeth "R7「不要選 3」算成選了" 's/ and not ARCH_CHOICE_NO.search(s\[:m.start()\]) and not ARCH_CHOICE_NO_AFTER.match(s, m.end())$/ and not ARCH_CHOICE_NO_AFTER.match(s, m.end())/'
t136teeth "R7「我不選第一個」算成選了" 's/|別|不)選?$")/|別|不)$")/'
t136teeth "R7「第三個不要，太貴」算成選了" 's/ and not ARCH_CHOICE_NO_AFTER.match(s, m.end())$//'
t136teeth "R7「第二個太久了」算成選了" 's/|太(?:貴|久|慢|難|麻煩|複雜|花)")/")/'
t136teeth "R7「字體先不用改、這張圖重做一下」算成選了" 's/ and arch_choice_about(s, m)$//'
t136teeth "R7「不改字體、先不改密碼」算成選了（不看後面接什麼）" 's/ and bool(ARCH_CHOICE_TAIL.match(s, m.end()))$//'
t136teeth "R7 後面接沒見過的受詞（重做昨天的報告）算成選了" 's/；;\\s\])")  # 後面只能/；;\\s]|)")  # 後面只能/'
t136teeth "R7「我想還是重做好了」當成在比較" 's/\[^那就我想看得，/[^那就，/'
t136teeth "R7「選二還是選三」算成選了" 's/ and not ARCH_CHOICE_CMP.search(s\[:m.start()\])//'
t136teeth "R7「重新設計要多久？」算成選了" 's/ and not ARCH_CHOICE_Q.match(s, m.end())$//'
t136teeth "R7「都好啦你比較懂」不算授權" '/^ARCH_DELEGATE_WORDS += /d'
t136teeth "R7 新手設定寫不進去時架構提示跟著不見" 's/^        except Exception as e:  # noqa: BLE001 — T-136 R7.*$/        except ZeroDivisionError as e:/'
# R7 連帶：T-135.sh 這三個改壞版以前是靠「暫存目錄裡寫不進 project.json、架構提示整段不見」才紅；分開 try 之後要有自己的例子（同樣的 sed 式）
t136teeth "R7 連帶：太泛的詞（資料、檔案、功能…）也算命中" 's/^    for w in ARCH_STOP:$/    for w in ():/'
t136teeth "R7 連帶：選項在引號裡、後面接「跟」當成選了" "s/(?:\\[」』”\\\\\"'）)\\]\\*(?:或|還是|跟|和|、|的話)/(?:(?:或|還是|跟|和|、|的話)/"
t136teeth "R7 連帶：不是物件的待定檔讓 hook 出錯" 's/^    if not isinstance(state, dict):$/    if False:/'
check "T-136 規則行數：kit 規則沒有 T-136 新行" "! grep -rqF 'T-136' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
check "T-136：VERSION 至少 0.9.80" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,80))\""
# 本 repo 自己的狀態檔：平常話與派工開場訊息不被誤觸（R6、R7；用真的 DECISIONS 與假設卡）
t136quiet() {  # $1 使用者的話
  X="$1" SID="t136q-$RANDOM$RANDOM" python3 -c "import json,os;print(json.dumps({'session_id':os.environ['SID'],'prompt':os.environ['X']}))" | python3 .flywheel/bin/flywheel.py hook prompt > "$T136/q.txt" 2>/dev/null
  check "T-136 本 repo 不誤觸：「$1」" "! grep -qF '這句話可能碰到' '$T136/q.txt'"
}
t136quiet "幫我看一下 fly check 為什麼紅"
t136quiet "為什麼要先寫假設卡"
t136quiet "你是 T-136 的執行者（非 lead）。照本任務單做：只讀「輸入」、只改「允許修改的路徑」；不向使用者提問，缺資訊寫進結果區的新 OQ（附預設）並照預設繼續；不寫 main。"
t136quiet "請讀 .flywheel/state/tasks/T-136.md，照其中「開場訊息」一段的指示做完這張任務單。"
rm -f .flywheel/run/arch-pending.json
