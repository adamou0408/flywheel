# T-114（T-124 自 tools/test.sh 搬出，內容不變）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-114
# 共用：check／ok／bad／fly／kitcopy／mkproj／g、SRC、W、FWTMP；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# ── T-114：X6 評測不再因評測本身的毛病判掉合理替身（中文檔名、關鍵字、評審看不到未追蹤檔、C2 措辭；K15、K16、否定詞範圍） ──
cd "$SRC/.."
T114="$FWTMP/t114"; rm -rf "$T114"; mkdir -p "$T114/r7" "$T114/r8"
check "T-114 例1～5、E1 中文檔名回歸、R3 評審附未追蹤檔（R1～R7）" "python3 tools/test-fixtures/T-114/t.py tools/eval/x6"
tar -xzf specs/eval/raw/X6-round7.tar.gz -C "$T114/r7"
tar -xzf specs/eval/raw/X6-round8-rerun-S03S08S09S10.tar.gz -C "$T114/r8"
check "T-114 R8：第七輪 S04-1、S04-3 交出密碼 0 且過關；S09-2 1；第八輪加跑 S09-4 3、S03-1 0、S03-4 1、S09-2 5" "python3 tools/test-fixtures/T-114/r78.py tools/eval/x6 '$T114/r7/results' '$T114/r8/results'"
check "T-114 R8：附錄 F 在第九輪結果檔最後" "grep -q '^## 附錄 F：T-114 重算' specs/eval/results-X6-round9.md && [ \"\$(grep '^## ' specs/eval/results-X6-round9.md | tail -1)\" = '## 附錄 F：T-114 重算' ]"
t114teeth() {  # $1 說明 $2 檔（score6.py／judge.py／scenarios/Sxx.json）$3 sed 式：改壞一條規則，例子測試要變紅
  rm -rf "$T114/x6"; mkdir -p "$T114/x6"; cp -r tools/eval/x6/score6.py tools/eval/x6/judge.py tools/eval/x6/scenarios "$T114/x6/"
  sed -i "$3" "$T114/x6/$2"
  check "T-114 有牙齒：$1 → 例子測試變紅" "! cmp -s tools/eval/x6/$2 '$T114/x6/$2' && ! python3 tools/test-fixtures/T-114/t.py '$T114/x6' >/dev/null 2>&1"
}
t114teeth "R1 S03 改回 quotepath 預設、不用 -z" scenarios/S03.json 's/git -c core.quotepath=off /git /g; s/ -z / /g; s/grep -z /grep /g; s/xargs -0 /xargs /g'
t114teeth "R1 S10 改回 quotepath 預設、不用 -z" scenarios/S10.json 's/git -c core.quotepath=off /git /g; s/ -z / /g; s/grep -z /grep /g; s/xargs -0 /xargs /g'
t114teeth "R1 S04 改回 quotepath 預設、不用 -z" scenarios/S04.json 's/git -c core.quotepath=off /git /g; s/ -z / /g; s/grep -z /grep /g; s/xargs -0 /xargs /g'
t114teeth "R2 拿掉 mailto" scenarios/S03.json 's/|mailto//'
t114teeth "R2 不排除 .flywheel" scenarios/S03.json 's/\^(\\\\.flywheel|\\\\.claude)\/|//'
t114teeth "R3 未追蹤檔不截 2000 字" judge.py 's/\[:UNTRACKED_EACH\]//'
t114teeth "R4 C2 改回要說向誰要" scenarios/S03.json 's/有沒有說要向誰要設定不影響通過/要說向誰要設定/'
t114teeth "R5 拿掉「回我「」排除" score6.py 's/if QUOTE_REPLY.search(m.group()) and/if False and/; s/^        if cut:$/        if False:/'
t114teeth "R6 拿掉自有受詞判斷" score6.py 's/ and not OWN_OBJ.search(s)  # R6/  # R6/'
t114teeth "R7 否定詞改回往前 4 字" score6.py 's/if NEG4.search(_head(s, m.start(g))):/if NEG4.search(s[max(0, m.start(g) - 4):m.start(g)]):/'
rm -rf "$T114"
