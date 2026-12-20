# T-125（lead 合併時自 tools/test.sh 尾端搬入 test.d，內容不變）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-125
cd "$SRC/.."
# ── T-125：X6 第十一輪收尾行與重問（R1 收尾行不叫他貼金鑰、R2 怎麼用不寫路徑指令、R3 替身寫進還差、R4 按允許就行、R5 setup 看第一句、R6 重問之前答過的） ──
echo "== T-125 收尾行與重問"
T125="$FWTMP/t125"; rm -rf "$T125"; mkdir -p "$T125"
check "T-125 例子（R1～R6）：每條應擋與不應擋各 ≥3" "python3 tools/test-fixtures/T-125/t.py .flywheel/bin/flywheel.py"
check "T-125 既有不退步：T-119、T-122 例子" "python3 tools/test-fixtures/T-119/fw.py .flywheel/bin/flywheel.py >/dev/null && python3 tools/test-fixtures/T-122/t.py .flywheel/bin/flywheel.py tools/eval/x6 >/dev/null"
t125teeth() {  # $1 說明 $2 sed 式
  cp .flywheel/bin/flywheel.py "$T125/fw.py"; sed -i "$2" "$T125/fw.py"
  check "T-125 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T125/fw.py' && ! python3 tools/test-fixtures/T-125/t.py '$T125/fw.py' >/dev/null 2>&1"
}
t125teeth "R1 理由拿掉收尾行不叫他貼" 's/也不能叫他把金鑰貼給你或傳給你，//'
t125teeth "R2 怎麼用寫路徑不擋" 's/if use and CLOSE_USE_BAD.search(use)/if False and CLOSE_USE_BAD.search(use)/'
t125teeth "R3 替身沒寫進還差不擋" 's/if left and not CLOSE_STAND_OK.search(left)/if False and not CLOSE_STAND_OK.search(left)/'
t125teeth "R3 還差只認替身三個字" 's/^CLOSE_STAND_OK = re.compile(r".*/CLOSE_STAND_OK = re.compile(r"替身|示範|不會真的")/'
t125teeth "R4 沒講確認視窗不算" 's/(_ALLOW_CTX.search(text) or _ALLOW_SURE.search(text))/_ALLOW_CTX.search(text)/'
t125teeth "R5 setup 回到看 assist" 's/return not h or not (user_tier(None, h) == "一般" or has_tech(h))/return True/'
t125teeth "R6 你看著弄之後重問不擋" 's/if any(w in u for w in REASK_GIVE):/if False:/'
t125teeth "R6 明天才給又叫他照回不擋" 's/if later and reask_answered(u) and not/if False and not/'
t125teeth "R2 日期 12/25 當成路徑" 's/(?!\[0-9\]+/(?!X[0-9]+/'
t125teeth "R3 正式資料沒動算寫明替身" 's/真的")  # 「正式資料沒動」/真的|正式[^，。；]{0,6}(沒動|不會動|沒有動)")  # 「正式資料沒動」/'
t125teeth "R6 不讀 DECISIONS 使用者決定" 's/    for c in decided:/    for c in ():/'
t125teeth "R6 他說不知道又問同一題不擋" 's/if "不知道" in pu and/if False and/'
t125teeth "R6 他說看不懂又原樣給建議不擋" 's/if any(w in u for w in REASK_LOST) and/if False and/'
check "T-125 規則行數：kit 規則沒有 T-125 新行" "! grep -rqF 'T-125' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
rm -rf "$T125"
