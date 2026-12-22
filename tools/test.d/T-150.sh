# T-150：kit 小修（T-147 已知限制 L1、L2）。由 tools/test.sh source。
cd "$SRC/.."
echo "== T-150 kit 小修（R1～R3）"
T150="$FWTMP/t150"; rm -rf "$T150"; mkdir -p "$T150"
check "T-150 例子（R1～R3）" "python3 tools/test-fixtures/T-150/t.py .flywheel/bin/flywheel.py"
t150teeth() {  # $1 說明 $2 sed 式（改壞 flywheel.py）
  cp .flywheel/bin/flywheel.py "$T150/fw.py"; sed -i "$2" "$T150/fw.py"
  check "T-150 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T150/fw.py' && python3 tools/test-fixtures/T-150/t.py '$T150/fw.py' 2>&1 | grep -q '項不符'"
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
t150teeth "R2 按新增沒反應也當成打不開" 's/^OPEN_HARD_NOT_RE = re.compile(r"按/OPEN_HARD_NOT_RE = re.compile(r"x按/'
t150teeth "R2 擔心以後打不開也當成打不開" 's/r"|(?:怕|萬一|如果|要是)/r"|(?:x怕x)/'
t150teeth "R2 順口提到剛才的黑屏也當成打不開" 's/r"|(?:剛剛|剛才|之前|本來|原本)/r"|(?:x剛x)/'
