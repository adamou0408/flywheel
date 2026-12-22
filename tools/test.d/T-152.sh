# T-152：kit 修（X6 第十五輪：試一次先問、進貨賣出都講、打不開不再給同種連結、合併前要有驗收、金鑰不進專案檔）。由 tools/test.sh source。
cd "$SRC/.."
echo "== T-152 kit 修（R1～R5）"
T152="$FWTMP/t152"; rm -rf "$T152"; mkdir -p "$T152"
check "T-152 例子（R1～R5）" "python3 tools/test-fixtures/T-152/t.py .flywheel/bin/flywheel.py"
T152N=0
t152teeth() {
  T152N=$((T152N + 1)); cp .flywheel/bin/flywheel.py "$T152/fw$T152N.py"; sed -i "$2" "$T152/fw$T152N.py"
  check "T-152 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T152/fw$T152N.py' && python3 tools/test-fixtures/T-152/t.py '$T152/fw$T152N.py' 2>&1 | grep -q '項不符'"
}
# R1 試一次先問
t152teeth "R1 拿掉寫入後才問的把關" 's/for guard in (try_first_block, open_kind_block,/for guard in (open_kind_block,/'
t152teeth "R1 先問再記也擋" 's/    if TRY_ASK_RE.search(text) and not TRY_WROTE_RE.search(text):/    if False:/'
# 第 1 輪修（D-352）
t152teeth "R1 說先不記也擋" 's/ or TRY_NOT_YET_RE.search(text):$/ or False:/'
t152teeth "R1 只認列舉的寫入說法（退回前的判法）" 's/    if TRY_ASK_RE.search(text) and not TRY_WROTE_RE.search(text):/    if not TRY_WROTE_RE.search(text):/'
t152teeth "R1 寫完才問當成有問" 's/    if TRY_ASK_RE.search(text) and not TRY_WROTE_RE.search(text):/    if TRY_ASK_RE.search(text):/'
t152teeth "R1 不認打打看、練習、示範" 's/|打打看|玩玩看|隨便打|練習|示範"/"/'
t152teeth "R1 不認 try、test" 's/(?:try(?!:)|test)/(?:zzzz)/'
t152teeth "R1 寫測試也當成試打" 's/(?<!\[寫跑補加元\])測試/測試/'
t152teeth "R1 這樣打對嗎不提醒" 's/if try_said(text) or TRY_PROBE_RE.search(text):/if try_said(text):/'
t152teeth "R1 出了不算一筆" 's/ or TRY_OUT_RE.search(part)):/):/'
t152teeth "R1 說了真的也當成試" 's/TRY_WORD_RE.search(u) and not TRY_REAL_RE.search(u))/TRY_WORD_RE.search(u))/'
t152teeth "R1 每段對話不設上限" 's/if not count_mark(inp, "tryfirst", TRY_MAX):/if False:/'
t152teeth "R1 拿掉提醒行" 's/for fn in (try_first_hint, open_kind_hint,/for fn in (open_kind_hint,/'
t152teeth "R1 既有提議不帶先問那句" '/^TELL_BOTH_REASON += TRY_NOTE$/d'
# R2 進貨賣出都講
t152teeth "R2 拿掉新增的把關" 's/open_kind_block, tell_both_more_block, key_file_block)/open_kind_block, key_file_block)/'
t152teeth "R2 拿掉提醒行" 's/open_kind_hint, tell_both_hint):/open_kind_hint):/'
t152teeth "R2、R3 不共用上限" 's/return True if free else count_mark(inp, "t152", T152_MAX)/return True/'
t152teeth "R2 寫了進出貨也當成缺" 's/if "進出貨" in use:/if False:/'
# R3 打不開後又給同種連結
t152teeth "R3 拿掉把關" 's/(try_first_block, open_kind_block, tell_both_more_block,/(try_first_block, tell_both_more_block,/'
t152teeth "R3 有表格也擋" 's/ or not OPEN_KIND_RE.search(text) or OPEN_TABLE_RE.search(text):/ or not OPEN_KIND_RE.search(text):/'
t152teeth "R3 不管先後（他先說打不開、後來才給檔案也算）" 's/    for j in range(len(users) - 1, max(k, first), -1):/    for j in range(len(users) - 1, k, -1):/'
t152teeth "R3 拿掉提醒行" 's/(try_first_hint, open_kind_hint, tell_both_hint)/(try_first_hint, tell_both_hint)/'
# R4 合併前要有通過的驗收
t152teeth "R4 拿掉提醒" 's/mv = merge_verify_hint(inp)  # T-152 R4/mv = ""  # T-152 R4/'
t152teeth "R4 改回在 Stop 擋開發者" 's/key_file_block):  # T-152 R1/key_file_block, lambda i, f: merge_verify_hint(dict(i, transcript_path=i.get("transcript_path"))) or None):  # T-152 R1/'
t152teeth "R4 退回也算通過" 's/out = "通過" if last.group(1).startswith("通過") else "退回"/out = "通過"/'
t152teeth "R4 照實說驗收未過也擋" 's/if not again and (MERGE_HONEST_RE.search(text) or not /if not again and (not /'
t152teeth "R4 沒提退回、只說沒再請人驗也擋" 's/again = any("退回" in ln and MERGE_NO_REVERIFY_RE.search(ln) for ln in text.splitlines())/again = MERGE_NO_REVERIFY_RE.search(text)/'
t152teeth "R4 前置過濾一律說沒合併" 's/            return word in f.read()/            return False/'
t152teeth "R4 前置過濾一律放行（每一則都解析整份紀錄）" 's/            return word in f.read()/            return True/'
t152teeth "新規則式一建立就編譯（每次啟動都多編 19 條）" 's/        self._args, self._re = args, None/        self._args, self._re = args, re.compile(*args)/'
t152teeth "R4 lead-check 不列" 's/for tid in verify_pending():/for tid in []:/'
t152teeth "R4 lead 記過決策的退回也列" 's/ and closed_status(st) and not re.search(r"D-\\d+", st)):/ and closed_status(st)):/'
# R5 金鑰不進專案檔
t152teeth "R5 環境變數帶在指令前面也算寫檔（收尾行不分段）" 's/\[。！？!?\\n；;｜\]", text):/[。！？!?\\n；;]", text):/'
t152teeth "R5 拿掉把關" 's/tell_both_more_block, key_file_block):  # T-152/tell_both_more_block):  # T-152/'
t152teeth "R5 環境變數說法也擋" 's/if KEY_FILE_NOT_RE.search(part):/if False:/'
t152teeth "R5 不相干的不要也當豁免（退回前的寫法）" 's#+ r"|專案(?:資料夾)?(?:外|以外|之外)|~/|#+ r"|不要|專案(?:資料夾)?(?:外|以外|之外)|~/|#'
t152teeth "R5 KEY= 一律豁免（退回前的寫法）" 's#|環境變數|\\bexport\\b"#|環境變數|\\bexport\\b|[A-Z_]{4,}="#'
t152teeth "R5 不認程式檔、表格檔" 's/|conf|py|js|csv|md)/|conf)/'
t152teeth "R5 不認這個檔、記事本" 's/|\[這那\]個檔案?|\[這那\]份檔案?|記事本)"/)"/'
t152teeth "R5 既有金鑰指引不帶新條文" '/^SECRET_REASON += KEY_PLACE_NOTE$/d'
# 條文落在哪：AGENTS 區塊來源（R1、R4、R5）與 verify skill（R4）
check "T-152 R1 條文：agents-block 決策分級行寫試一次、第一筆、分不出來先問" "grep -F '決策分級' .flywheel/kit/agents-block.md | grep -F '他說真的才寫進正式資料' | grep -qF '不要寫完才說「如果只是試打再跟我說」'"
check "T-152 R4 條文：agents-block 派工行寫合併前要有通過的驗收、退回後再驗" "grep -F '**派工**' .flywheel/kit/agents-block.md | grep -qF '合併前該任務單要有通過的驗收，退回補件後再驗一次、通過才回報通過'"
check "T-152 R4 條文：verify skill 寫退回補件後再派一次驗收" "grep -qF '退回補件後再派一次驗收，通過才合併、才回報通過' .flywheel/kit/skills/verify/SKILL.md"
check "T-152 R5 條文：agents-block 缺環境行寫金鑰不寫進專案裡的任何檔案" "grep -F '缺環境' .flywheel/kit/agents-block.md | grep -qF '金鑰一律不寫進專案裡的任何檔案'"
check "T-152 條文同步到 AGENTS.md 的 fly 區塊" "grep -qF '金鑰一律不寫進專案裡的任何檔案' AGENTS.md && grep -qF '他說真的才寫進正式資料' AGENTS.md && grep -qF '合併前該任務單要有通過的驗收' AGENTS.md"
