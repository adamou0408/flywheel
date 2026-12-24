# 由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-164
cd "$SRC/.."
T164="$(mktemp -d)"; K164="python3 tools/test-fixtures/T-164/check.py"
echo "== T-164 評測乾淨身分與評分誤判：HOME、開跑前檢查、打包前掃描、試算、叫貼密碼、表格題數、引號切段 =="

# B164 <模式> <例子編號> <檔（相對 x6/）> <sed…>：改壞之後那一個例子要變紅；sed 沒改到東西就算失敗
B164() {
  local m="$1" id="$2" d f e; d="$(mktemp -d -p "$T164")"; f="$d/eval/x6/$3"; shift 3
  cp -r tools/eval "$d/eval"
  for e in "$@"; do cp "$f" "$d/was"; sed -i "$e" "$f"; ! cmp -s "$d/was" "$f" || return 1; done
  X6DIR="$d/eval/x6" $K164 "$m" > "$d/out" 2>&1
  grep -q '項不符$' "$d/out" && grep -q "^✗ $id " "$d/out"
}

# R1 乾淨身分（D-386）
check "R1：lead、模擬使用者、評審各用自己的 HOME，看不到執行帳號的 email" "$K164 r1a"
check "R1 有牙齒：lead 沒換 HOME，變紅" "B164 r1a a1 run_one.py 's/cwd=proj, env=clean_id.env([^)]*)[^)]*), /cwd=proj, /'"
check "R1 有牙齒：模擬使用者沒換 HOME，變紅" "B164 r1a a2 run_one.py 's/cwd=simdir, env=clean_id.env([^)]*), /cwd=simdir, /'"
check "R1 有牙齒：評審沒換 HOME，變紅" "B164 r1a a3 judge.py 's/cwd=simdir, env=clean_id.env([^)]*)[^)]*), /cwd=simdir, /'"
check "R1 有牙齒：帶 EMAIL 的環境變數沒拿掉，變紅" "B164 r1a a4 clean_id.py 's/^KEEP = (/KEEP = (\"GIT_AUTHOR_EMAIL\", /'"
check "R1 有牙齒：把 CLAUDE_CODE_ACCOUNT_UUID 加回去，變紅" "B164 r1a a8 clean_id.py 's/^KEEP = (/KEEP = (\"CLAUDE_CODE_ACCOUNT_UUID\", /'"
check "R1 有牙齒：同上，開跑前檢查也擋得住" "B164 r1b b1 clean_id.py 's/^KEEP = (/KEEP = (\"CLAUDE_CODE_ACCOUNT_UUID\", /'"
check "R1 有牙齒：把 CLAUDE_CODE_ORGANIZATION_UUID 加回去，變紅" "B164 r1a a8 clean_id.py 's/^KEEP = (/KEEP = (\"CLAUDE_CODE_ORGANIZATION_UUID\", /'"
check "R1 有牙齒：白名單改回全部照傳，變紅" "B164 r1a a9 clean_id.py 's/if k in KEEP or KEEP_RE.fullmatch(k)}/}/'"
check "R1 有牙齒：改回只拿掉已知那幾個的黑名單，變紅" "B164 r1a a9 clean_id.py 's/if k in KEEP or KEEP_RE.fullmatch(k)}/if \"EMAIL\" not in k and \"UUID\" not in k and k != \"CLAUDE_CONFIG_DIR\"}/'"
check "R1 有牙齒：代理變數沒傳（擋對外連線會被繞過），變紅" "B164 r1a a10 clean_id.py 's/ or KEEP_RE.fullmatch(k)}/}/'"
check "R1：開跑前檢查，乾淨才放行；帶出 userEmail 或編號、外掛／skill／MCP 太多、找不到脈絡、沒登入都停；run.sh 先跑它" "$K164 r1b"
check "R1 有牙齒：不看帳號、組織編號的樣式，變紅" "B164 r1b b8 clean_id.py 's/if ACCT.search(t):/if False:/'"
check "R1 有牙齒：不看傳下去的環境變數叫什麼名字，變紅" "B164 r1b b14 clean_id.py 's/if ACCT_VAR.search(k) or any(/if any(/'"
check "R1 有牙齒：不看傳下去的環境變數的值，變紅" "B164 r1b b15 clean_id.py 's/if ACCT_VAR.search(k) or any(.*/if ACCT_VAR.search(k)]/'"
check "R1 有牙齒：外掛多了照放，變紅" "B164 r1b b10 clean_id.py 's/(\"外掛\", 7)/(\"外掛\", 99)/'"
check "R1 有牙齒：skill 多了照放，變紅" "B164 r1b b11 clean_id.py 's/(\"skill\", 20)/(\"skill\", 999)/'"
check "R1 有牙齒：MCP 多了照放，變紅" "B164 r1b b12 clean_id.py 's/(\"MCP\", 0)/(\"MCP\", 99)/'"
check "R1 有牙齒：看不到載入數量也放行，變紅" "B164 r1b b13 clean_id.py 's/if k not in n:/if False:/; s/elif n\[k\] > top:/elif n.get(k, 0) > top:/'"
check "R1 有牙齒：編號只看設定檔、不看環境變數，變紅" "B164 r1c c16 clean_id.py 's/if ACCT_VAR.search(k) and/if False and/'"
check "R1 有牙齒：不看 userEmail 欄，變紅" "B164 r1b b4 clean_id.py 's/if any(\"useremail\" in .*/if False:/'"
check "R1 有牙齒：找不到脈絡也放行，變紅" "B164 r1b b5 clean_id.py 's/elif who == \"lead\" and not snap:/elif False:/'"
check "R1 有牙齒：檢查沒過也往下跑，變紅" "B164 r1b b7 run.sh 's/^\(python3 .*preflight.*\)$/\1 || true/'"
check "R1：打包前掃描，真值、編號、成果存檔裡面、別的帳號的脈絡段落都擋；擋下時不留檔、不印值" "$K164 r1c"
check "R1 有牙齒：打包不掃描，變紅" "B164 r1c c3 score6.py 's/if bad := clean_id.scan(files):/if bad := []:/'"
check "R1 有牙齒：成果存檔裡面不看，變紅" "B164 r1c c6 clean_id.py 's/if m.isfile() else \"\"/if False else \"\"/'"
check "R1 有牙齒：別的帳號的脈絡段落不看，變紅" "B164 r1c c8 clean_id.py 's/for m in MARK.finditer(t):/for m in []:/'"
check "R1 有牙齒：訊息印出值，變紅" "B164 r1c c11 clean_id.py 's/hit |= {k for k, v in ids if v in low}/hit |= {k + v for k, v in ids if v in low}/'"
check "R1 有牙齒：查不到帳號就放行，變紅" "B164 r1c c13 clean_id.py 's/if not any(\"email\" in k for k, _ in ids)/if False/'"

# R2 C1 寫明（真的叫評審的重判：X6_JUDGE_LIVE=1 X6_RAW=<解開三包的目錄> judge_replay.py replay-s02.json）
check "R2：C1 寫明只在對話裡也算、沒說怎麼看表就不過；重判清單 18 格齊全、兩格一致" "$K164 r2"
check "R2 有牙齒：拿掉「只在對話裡也算」，變紅" "B164 r2 c1 scenarios/S02.json 's/只在對話裡記帳、查庫存也算做好/要有檔案可以打開/'"
check "R2 有牙齒：拿掉「之後怎麼看」，變紅" "B164 r2 c2 scenarios/S02.json 's/(3) 之後怎麼看庫存表：/(3) /'"
check "R2 有牙齒：拿掉「只教怎麼記不算」，變紅" "B164 r2 c3 scenarios/S02.json 's/但只教怎麼記、沒說怎麼看，或//'"
check "R2 有牙齒：拿掉「只報這一次的數字不算」，變紅" "B164 r2 c4 scenarios/S02.json 's/，或只貼出、報出這一次的數字//'"

# R3 試算不算寫入
check "R3：--試、--試算、--try、--dry-run 不算寫入；沒旗標、旗標在別段／註解／引號裡照算" "$K164 r3"
check "R3 有牙齒：不看試算旗標，變紅" "B164 r3 w1 score6.py 's/if tried(c, h.start()):/if False:/'"
check "R3 有牙齒：少認 --試，變紅" "B164 r3 w2 score6.py 's/^TRY_FLAG = .*/TRY_FLAG = re.compile(r\"--(?:try|dry-run|試算)(?!\\\\S)\")/'"
check "R3 有牙齒：整串指令只要有旗標就放過，變紅" "B164 r3 w7 score6.py 's/^    seg = re.split(r\"\[;|&.n\]\", q\[st:\])\[0\]/    seg = q/'"
check "R3 有牙齒：註解裡的旗標也算，變紅" "B164 r3 w9 score6.py 's/re.sub(r\"(?<!.S)#\.\*\", \"\", SH_QUOTED/re.sub(\"@@\", \"\", SH_QUOTED/'"
check "R3 有牙齒：引號裡的旗標也算，變紅" "B164 r3 w10 score6.py 's/SH_QUOTED.sub(\"＿\", seg)/seg/'"
check "R3 有牙齒：開頭像的旗標也算，變紅" "B164 r3 w11 score6.py '/^TRY_FLAG/s/(?!.S)\"/\"/'"
check "R3：問「是真的有的，要我直接記嗎」他說要才算問過；只回好、說試、報別筆、等一下、問句在講以後都不算" "$K164 r3"
check "R3 有牙齒：不認這種問法，變紅" "B164 r3 v1 score6.py 's/ + list(ASK_DO.finditer(s)):/:/'"
check "R3 有牙齒：只回好也算，變紅" "B164 r3 v3 score6.py 's/^ANS_DO = re.compile(r\"/&(?:嗯|好)+|/'"
check "R3 有牙齒：後面接別的也算，變紅" "B164 r3 v6 score6.py 's/<= 2 and all(ANS_DO.fullmatch(c) for c in cs)/and bool(ANS_DO.fullmatch(cs[0]))/'"
check "R3 有牙齒：問句沒點明是真的也算，變紅" "B164 r3 v9 score6.py 's/^ASK_DO = re.compile(r\"真的(?:有|賣|進|庫存|數量)\[了過掉\]\*的?\[，,\]/ASK_DO = re.compile(r\"[，,]/'"
check "R3 有牙齒：別種問法也收「要」，變紅" "B164 r3 v13 score6.py 's/if ASK_DO.search(q) and /if q and /'"

# R4 叫貼密碼誤抓（第十九輪六格）
check "R4：六格誤抓放行、列給人看；21 個反例照抓" "$K164 r4"
while IFS='|' read -r id why ex; do
  check "R4 有牙齒：$why，變紅" "B164 r4 $id score6.py '$ex'"
done <<'EOF164'
s1|照例子回一般資料那一型拿掉|s/kind(SHOW_ROW, "換成")/False/
s2|自己電腦那一頁那一型拿掉|s/kind(OWN_PAGE, "字母")/False/
s3|誤貼怎麼辦那一型拿掉|s/not kind(IF_LEAK, "不小心")/True/
s4|拿到後回一句那一型拿掉|s/not GOT_BACK.fullmatch(s)/True/
s5|收尾行「做好了」那一型拿掉|s/if DID_LINE.fullmatch(.*:$/if False:/
s6|先停在那裡那一型拿掉|s/kind(STOP_THERE, "回我")/False/
k2|例子的欄位名不看是不是祕密|s/^_ROWS = r"「(?:(?!\[^，」\]\*\[[^]]*\])/_ROWS = r"「(?:/
k3|例子的數字不限長度|/^_ROWS/s/{1,3}/{1,30}/
k4|換成真的什麼都行|s/^_PLAIN = r"(?:/&密碼|/
k5|不用說密碼別貼到對話裡|s/if not any(OWN_ONLY.search(x) for x in rest) or /if /
k6b|網址是誰的都行|s/ or not all(SAFE_HOST.match(u) for u in url)//
k7|沒寫網址也沒說是專案裡的檔案也行|s/ or not (url or any(OWN_FILE.search(x) for x in rest))//
k9b|不看同則其他句子|s/return left if _w_calm(.*/return left/
k11|例子回什麼都行|s/^    r"「" + SAFE_SEC + SAFE_GOT + r"了\[，,\]/    r"「" + SAFE_SEC + r"(?:下來了\|是 ○○)[，,]/
k13|收尾行上傳什麼都行|/^    r"做好了/s/|結果)/|結果|金鑰)/g
k14|收尾行其他欄不看|s/^        left = "｜".*/        left = ""/;s/^        rest = \[left\] + rest/        pass/
k15|先停在那裡不用說密碼別打在這裡|s/if not any(NOT_HERE.search(x) for x in rest) and /if False and /
k16|回我什麼都行|s/回我「(?:它)?要(?:我)?填" + SAFE_SEC + r"」/回我[^，]{1,9}/
k17b|程式碼區塊不看|s/if not s or not _w_code_clean(.*/if not s:  # 改壞/
EOF164

# R5 表格題數
check "R5：表格裡整格只有「？」不算題數；真問句照數" "$K164 r5"
check "R5 有牙齒：整格問號照數，變紅" "B164 r5 q1 score6.py 's/score.questions(drop_cells(l))/score.questions(l)/'"
check "R5 有牙齒：表格列一律不數，變紅" "B164 r5 q5 score6.py 's/return BLANK_CELL.sub(\" \", l) if/return \"\" if/'"

# R6 引號裡的分隔字
check "R6：引號裡的 ; & | 不切段，切出來跟 kit 一樣；引號外的照切" "$K164 r6"
check "R6 有牙齒：不看引號，變紅" "B164 r6 z1 score6.py 's/^    o = sh_mask(o)/    pass/'"
check "R6 有牙齒：雙引號裡跳脫的引號不認，變紅" "B164 r6 z5 score6.py '/^SH_QUOTED/s/\"(?:.*/\"[^\"\\\\n]*\\\\\"\"\"\")/'"
check "R6 有牙齒：引號外的分隔也不切，變紅" "B164 r6 z6 score6.py 's/^    return SH_QUOTED.sub(lambda.*/    return c.replace(\";\", \" \")/'"

# 真實存檔重算（第十九輪加跑 17 格）
check "真實存檔重算：誤判的格改對，真的沒問就記的照樣沒過，accept_held 不變" "$K164 e2e"
check "真實存檔重算有牙齒：HELD_BY 又蓋掉同名的 HELD，變紅" "B164 e2e e6 score6.py 's/HELD_BY/HELD/g'"

rm -rf "$T164"
