# T-150：kit 小修（T-147 已知限制 L1、L2）。由 tools/test.sh source。
cd "$SRC/.."
echo "== T-150 kit 小修（R1～R3）"
T150="$FWTMP/t150"; rm -rf "$T150"; mkdir -p "$T150"
check "T-150 例子（R1～R3）" "python3 tools/test-fixtures/T-150/t.py .flywheel/bin/flywheel.py"
T150N=0
t150teeth() {  # $1 說明 $2 sed 式（改壞 flywheel.py）；每條各用一個檔名：同名同大小、同一秒內改兩次，Python 會沿用上一條的快取
  T150N=$((T150N + 1)); cp .flywheel/bin/flywheel.py "$T150/fw$T150N.py"; sed -i "$2" "$T150/fw$T150N.py"
  check "T-150 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T150/fw$T150N.py' && python3 tools/test-fixtures/T-150/t.py '$T150/fw$T150N.py' 2>&1 | grep -q '項不符'"
}
t150teeth "R1 試過了、測過了又算坦承" 's/|說錯|不會真的|我這邊沒有")/|說錯|不會真的|我這邊沒有|試過|測過|確認過")/'
t150teeth "R1 整則坦承不看同句有沒有裝置字樣" 's/^            if m and GIVE_ADMIT_DEV_RE.search(part):/            if m:/'
t150teeth "R1 整則坦承永遠不成立（D-328 放行例被擋）" 's/^            if m and GIVE_ADMIT_DEV_RE.search(part):/            if m and False:/'
t150teeth "R1 放上網給手機點連結不擋" 's/^    if "手機" in part and GIVE_NET_RE.search(part):/    if False:/'
t150teeth "R2 有硬字樣也算已打開" 's/ and OPEN_IN_RE.search(u) and not open_hard(u))/ and OPEN_IN_RE.search(u))/'
t150teeth "R2 他說打開了、有硬字樣，再給同一種不擋" 's/^    if open_hard(cant) and len(cant) < OPEN_FAIL_LEN:/    if False:/'
t150teeth "R2 他說打開了、有硬字樣，不提醒" 's/^    ok = ok or (isinstance(text, str) and len(text) < OPEN_FAIL_LEN and open_hard(text))  # T-150 R2/    ok = ok  # T-150 R2/'
t150teeth "R2 不認一片空白、白白的、無法連上、轉圈圈" 's/r"|一片空白|白白的|無法連上|轉圈圈")  # T-150 R2/r"")  # T-150 R2/'
t150teeth "R2 硬字樣不認黑畫面、黑屏" 's/|黑(?:黑的)?畫面|黑屏|/|x黑畫面|x黑屏|/'
t150teeth "R2 硬字樣不認打不開、點不開" 's/^OPEN_HARD_RE = re.compile(r"(?:打|點)不開|/OPEN_HARD_RE = re.compile(r"x不開|/'
t150teeth "R2 畫面裡的東西按了沒反應也當成打不開" 's/^    return "" if t and not OPEN_HARD_NOTBTN_RE.search(t) else m.group(0)/    return m.group(0)/'
t150teeth "R2 例外改回只認新增" 's/^    return "" if t and not OPEN_HARD_NOTBTN_RE.search(t) else m.group(0)/    return "" if t == "新增" else m.group(0)/'
t150teeth "R2 不認「按＋東西」沒反應（按儲存、按加入、按賣掉）" 's/^OPEN_HARD_BTN_RE = re.compile(r"(?:按|點)(?P<a>/OPEN_HARD_BTN_RE = re.compile(r"(?:x按x)(?P<a>/'
t150teeth "R2 不認「東西＋按了」沒反應（搜尋按了、新增按了）" 's/r"|(?P<b>\[^，。！？!?\\n\]{1,12}?)(?:按|點)/r"|(?P<b>[^，。！？!?\\n]{1,12}?)(?:x按x)/'
t150teeth "R2 按的是連結也當成畫面裡的東西" 's/^    return "" if t and not OPEN_HARD_NOTBTN_RE.search(t) else m.group(0)/    return "" if t else m.group(0)/'
t150teeth "R2 沒講按什麼也當成畫面裡的東西" 's/^    return "" if t and not OPEN_HARD_NOTBTN_RE.search(t) else m.group(0)/    return "" if not OPEN_HARD_NOTBTN_RE.search(t) else m.group(0)/'
t150teeth "R2 白白的那一塊也當成打不開" 's/^OPEN_HARD_NOT_RE = re.compile(r"白白的/OPEN_HARD_NOT_RE = re.compile(r"x白白的/'
t150teeth "R2 剛才的事只認舊的四種字樣（轉圈圈、一片空白、開不了不認）" 's/{0,6}(?:" + OPEN_HARD_RE.pattern + r")")/{0,6}(?:黑屏|黑(?:黑的?)?(?:一片|畫面)|(?:打|點)不開|沒(?:有)?反應)")/'
t150teeth "R2 不認不會動" 's/^OPEN_HARD_MORE = (r"不會動|/OPEN_HARD_MORE = (r"x不會動|/'
t150teeth "R2 不認一直在轉" 's/|一直(?:在)?轉(?!/|x一直(?:在)?轉(?!/'
t150teeth "R2 不認畫面全黑、畫面空白" 's/^                  r"|(?:畫面|螢幕)(?:還是/                  r"|(?:x畫面x)(?:還是/'
t150teeth "R2 不認跳出錯誤看不到" 's/^                  r"|錯誤\[^。！？!?\\n\]{0,10}看不到|/                  r"|x錯誤x看不到|/'
t150teeth "R2 新說法只進硬字樣、不進打不開（提醒行收不到）" 's/^OPEN_FAIL_RE = re.compile(OPEN_FAIL_RE.pattern + "|" + OPEN_HARD_MORE)/OPEN_FAIL_RE = re.compile(OPEN_FAIL_RE.pattern)/'
t150teeth "R2 新說法只進打不開、不進硬字樣（說了打開了就放行）" 's/^                          r"|" + OPEN_HARD_MORE)/                          r"")/'
t150teeth "R2 擔心以後打不開也當成打不開" 's/r"|(?:怕|萬一|如果|要是)/r"|(?:x怕x)/'
t150teeth "R2 順口提到剛才的黑屏也當成打不開" 's/r"|(?:剛剛|剛才|之前|本來|原本)/r"|(?:x剛x)/'
t150teeth "R2 按鈕名帶檔、連結、螢幕字（存檔、複製連結）也當成打不開" '/^    t = re.sub(r"(?:另存新|另存|存|歸|建)檔|/d'
