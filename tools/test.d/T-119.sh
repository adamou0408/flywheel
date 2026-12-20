# T-119（T-124 自 tools/test.sh 搬出，內容不變）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-119
# 共用：check／ok／bad／fly／kitcopy／mkproj／g、SRC、W、FWTMP；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# ── T-119：把關誤擋修正與新把關（引號回覆、寫入目標、改格式、新手收尾、resume 後 SETUP、看不懂的詞、先改規格、REASK 固定例） ──
echo "== T-119 把關誤擋修正與三道新把關"
T119="$FWTMP/t119"; rm -rf "$T119"; mkdir -p "$T119"
check "T-119 例子（R1～R8）：每條應擋／不應擋各 ≥3（第十輪真實句子）" "python3 tools/test-fixtures/T-119/fw.py .flywheel/bin/flywheel.py"
check "T-119 既有不退步：T-111、T-115 保留集、T-117 例子" "python3 tools/test-fixtures/T-111/eval.py .flywheel/bin tools/test-fixtures/T-111 >/dev/null && python3 tools/test-fixtures/T-115/eval.py .flywheel/bin/flywheel.py tools/test-fixtures/T-115 >/dev/null && python3 tools/test-fixtures/T-117/fw.py .flywheel/bin/flywheel.py >/dev/null"
t119teeth() {  # $1 說明 $2 sed 式
  sed "$2" .flywheel/bin/flywheel.py > "$T119/a.py"
  check "T-119 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T119/a.py' && ! python3 tools/test-fixtures/T-119/fw.py '$T119/a.py' >/dev/null"
}
t119teeth "R1 回我『…』不算回覆（含前處理）" 's/re.match(r"\[：:\\s\]\*\[「『\]", c\[m.end():\])/re.match(r"[：:\\s]*「", c[m.end():])/;s/t = re.sub(r"「\[^」\\n\]\*」|『\[^』\\n\]\*』", "「」", t)/t = re.sub(r"「[^」\\n]*」", "「」", t)/'
t119teeth "R1 拿到…後告訴我照擋" 's/if m.group(0).startswith("告訴") and re.search/if False and re.search/'
t119teeth "R2 指令提到檔名就算寫入" 's/    return any(t == name or t.endswith/    return True or any(t == name or t.endswith/'
t119teeth "R3 不看使用者明說改格式" 's/if req_change(user) or any(re.search/if any(re.search/'
t119teeth "R4 有沒有做好了：都不擋" 's/return None if not isinstance(text, str) or re.search(r"做好了/return None if True or re.search(r"做好了/'
t119teeth "R5 resume 後照舊擋 2 次" 's/if n >= (SETUP_MAX_BLOCKS if cap is None else cap):/if n >= SETUP_MAX_BLOCKS:/'
t119teeth "R6 沒解釋也不擋" 's/if hit and not any(JARGON_OK.search(s)/if False and not any(JARGON_OK.search(s)/'
t119teeth "R6 他之後自己用了也照擋" 's/                continue  # 他之後自己用了這個詞/                pass  # 他之後自己用了這個詞/'
t119teeth "R7 需求變動也不擋先改程式" 's/if not req_change(user) or not (ROOT \/ "specs").is_dir():/if True:/'
t119teeth "R8 重問把關失效" 's/qs, ss = reask_questions(reply), reask_suggests(reply)/qs, ss = [], []/'
check "T-119 count_gates 加 noviceclose、jargon、specfirst" "grep -qF '(\"noviceclose\", NOVICECLOSE), (\"jargon\", JARGON), (\"specfirst\", SPECFIRST)' tools/eval/x6/count_gates.py && grep -qF \"\$(python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;print(f.SPEC_FIRST_REASON[:12])\")\" tools/eval/x6/count_gates.py"
check "T-119 規則行數：kit 規則沒有 T-119 新行" "! grep -rqF 'T-119' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
check "T-119 VERSION 至少 0.9.69" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,69))\""
rm -rf "$T119"
