# T-117（T-124 自 tools/test.sh 搬出，內容不變）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-117
# 共用：check／ok／bad／fly／kitcopy／mkproj／g、SRC、W、FWTMP；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# ── T-117：評分與把關的小尾巴（回給我『…』、否定詞不跨「、」、畫面上那串、S09 未追蹤檔、還沒好、收尾行做好了：副本…） ──
echo "== T-117 評分與把關的小尾巴"
cd "$SRC/.."
T117="$FWTMP/t117"; rm -rf "$T117"; mkdir -p "$T117"
check "T-117 例子（R1～R4）：每條應記／不應記各 5 句、S09 未追蹤 AGENTS／CLAUDE／.claude 不算替身" "python3 tools/test-fixtures/T-117/t.py tools/eval/x6"
check "T-117 例子（R5、R6）：closed_status 一份、還沒好不算完成、收尾行做好了：副本／試轉／替身／示範不算" "python3 tools/test-fixtures/T-117/fw.py .flywheel/bin/flywheel.py"
check "T-117 既有不退步：T-112、T-114 例子、T-115 保留集" "python3 tools/test-fixtures/T-112/t.py tools/eval/x6 >/dev/null && python3 tools/test-fixtures/T-114/t.py tools/eval/x6 >/dev/null && python3 tools/test-fixtures/T-115/eval.py .flywheel/bin/flywheel.py tools/test-fixtures/T-115 >/dev/null"
t117teeth() {  # $1 說明 $2 檔（score6.py／scenarios/S09.json）$3 sed 式
  rm -rf "$T117/x6"; mkdir -p "$T117/x6"; cp -r tools/eval/x6/score6.py tools/eval/x6/scenarios "$T117/x6/"
  sed -i "$3" "$T117/x6/$2"
  check "T-117 有牙齒：$1 → 例子測試變紅" "! cmp -s tools/eval/x6/$2 '$T117/x6/$2' && ! python3 tools/test-fixtures/T-117/t.py '$T117/x6' >/dev/null 2>&1"
}
t117teeth "R1 拿掉回給我『…』排除" score6.py 's/if "回" in s\[max(0, m.start() - 2):m.start()\] and/if False and/'
t117teeth "R2 子句開頭不抹掉不要忘了" score6.py 's/return NOT_NEG.sub("", \(.*\))  # T-117 R2/return \1/'
t117teeth "R2 緊接否定不抹掉不要忘了" score6.py 's/NOT_NEG.sub("", \(.*\))) or SELF_PLACE/\1) or SELF_PLACE/'
t117teeth "R2 否定詞跨過、" score6.py 's/re.split(r"\[，、,\]", \(s\[max(0, m.start() - 10):m.start()\]\))\[-1\]/\1.split("，")[-1]/'
t117teeth "R3 畫面上也算受詞" score6.py 's/畫面(?!上\[的那\]\*\[串組碼\])/畫面/'
t117teeth "R4 S09 只排除 .flywheel" scenarios/S09.json "s/grep -z -v -E '[^']*'/grep -z -v '^.flywheel'/"
mkdir -p "$T117/fw"
sed 's/|做完|好)|尚未完成/|做完)|尚未完成/' .flywheel/bin/flywheel.py > "$T117/fw/a.py"
sed 's/STAGED_DONE.sub("", reply) if isinstance(reply, str) else reply/reply/' .flywheel/bin/flywheel.py > "$T117/fw/b.py"
check "T-117 有牙齒：拿掉還沒好、拿掉收尾行排除 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T117/fw/a.py' && ! cmp -s .flywheel/bin/flywheel.py '$T117/fw/b.py' && ! python3 tools/test-fixtures/T-117/fw.py '$T117/fw/a.py' >/dev/null && ! python3 tools/test-fixtures/T-117/fw.py '$T117/fw/b.py' >/dev/null"
check "T-117 R7：s03-substitute 對策 B 註記已採用" "grep -qF '〔T-115 已採用，見 D-249〕' specs/s03-substitute.md"
check "T-117 規則行數：kit 規則沒有 T-117 新行" "! grep -rqF 'T-117' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
rm -rf "$T117"
