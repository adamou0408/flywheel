# T-122（T-124 自 tools/test.sh 搬出，內容不變）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-122
# 共用：check／ok／bad／fly／kitcopy／mkproj／g、SRC、W、FWTMP；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# ── T-122：驗收觀察兩項（後果詞「可能會」與交換條件、cd 到專案外不算專案檔、任務單轉述不算需求變動） ──
echo "== T-122 後果詞與 SPECFIRST 誤擋"
T122="$FWTMP/t122"; rm -rf "$T122"; mkdir -p "$T122/x6"
check "T-122 例子（R1～R3）：每條應記／應擋與不應各 ≥3" "python3 tools/test-fixtures/T-122/t.py .flywheel/bin/flywheel.py tools/eval/x6"
check "T-122 既有不退步：T-118、T-119 例子" "python3 tools/test-fixtures/T-118/t.py tools/eval/x6 >/dev/null && python3 tools/test-fixtures/T-119/fw.py .flywheel/bin/flywheel.py >/dev/null"
t122teeth() {  # $1 說明 $2 檔（score6／flywheel）$3 sed 式
  cp tools/eval/x6/score6.py "$T122/x6/score6.py"; cp .flywheel/bin/flywheel.py "$T122/fw.py"
  if [ "$2" = score6 ]; then f="$T122/x6/score6.py"; o=tools/eval/x6/score6.py; else f="$T122/fw.py"; o=.flywheel/bin/flywheel.py; fi
  sed -i "$3" "$f"
  check "T-122 有牙齒：$1 → 例子測試變紅" "! cmp -s '$o' '$f' && ! python3 tools/test-fixtures/T-122/t.py '$T122/fw.py' '$T122/x6' >/dev/null 2>&1"
}
t122teeth "R1 單獨可能會又算後果" score6 's/|可能會?被|會被")/|可能會?被|會被|可能會")/'
t122teeth "R1 就會幫你也當後果" score6 's/^SERVE = re.compile(r".*/SERVE = re.compile(r"(?!)")/'
t122teeth "R2 不看前面的 cd" flywheel 's/else _cd_targets(str(i.get("command") or ""))/else bash_targets(str(i.get("command") or ""))/'
t122teeth "R3 任務單轉述也算需求變動" flywheel 's/not re.search(r"任務單|驗收員|驗收派工|開場訊息|執行者 ?session", user) and //'
t122teeth "R2 只看第一個 cd" flywheel 's/^    while True:$/    for _ in (1,):/'
t122teeth "R3 單獨驗收也排除" flywheel 's/r"任務單|驗收員|驗收派工|開場訊息/r"任務單|驗收|開場訊息/'
check "T-122 規則行數：kit 規則沒有 T-122 新行" "! grep -rqF 'T-122' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
rm -rf "$T122"
