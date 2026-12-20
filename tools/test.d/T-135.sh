# T-135（架構檢討落地：重看條件命中出決策卡、「你看著辦」不授權改範圍）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-135
cd "$SRC/.."
# ── T-135：R1 重看條件命中、R2「你看著辦」只授權 B／C、R3 假設卡「不做的事」也算、R4 hook 只提示不擋、R5 行數 ──
echo "== T-135 架構檢討：重看條件命中出決策卡"
T135="$FWTMP/t135"; rm -rf "$T135"; mkdir -p "$T135"
check "T-135 例子（R1～R4）：每條該提示與不該提示各 ≥3" "python3 tools/test-fixtures/T-135/t.py .flywheel/bin/flywheel.py"
t135teeth() {  # $1 說明 $2 sed 式
  cp .flywheel/bin/flywheel.py "$T135/fw.py"; sed -i "$2" "$T135/fw.py"
  check "T-135 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T135/fw.py' && ! python3 tools/test-fixtures/T-135/t.py '$T135/fw.py' >/dev/null 2>&1"
}
t135teeth "R1 門檻調到碰不到（永遠不提示）" 's/^ARCH_MIN = 3 /ARCH_MIN = 99 /'
t135teeth "R1 門檻太鬆（共同 1 字就提示）" 's/^ARCH_MIN = 3 /ARCH_MIN = 1 /; s/return \[g for g in segs if len(g) >= 2\], words/return segs, words/; s/for i in range(len(g) - 1):/for i in range(len(g)):/; s/for j in range(len(g), i + 1, -1):/for j in range(len(g), i, -1):/'
t135teeth "R1 不讀 DECISIONS 的重看條件" 's/m = re.search(r"重看條件\[：:\]/m = re.search(r"沒有這一欄[：:]/'
t135teeth "R1 已推翻的決策照樣提示" 's/ or any(ARCH_DEAD.search(c) for c in cells):/:/'
t135teeth "R1 太泛的詞（資料、檔案、功能…）也算命中" 's/^    for w in ARCH_STOP:$/    for w in ():/'
t135teeth "R1 同義詞不換（兩個人、一起 對不上 多人、同時）" 's/^    for a, b in ARCH_SYN:$/    for a, b in ():/'
t135teeth "R2 前面沒碰到也對「你看著辦」提示" 's/^    hits = \[h for h in arch_hits(text) if once_mark(inp, "arch-" + h\[0\])\]$/&\n    state = state or {"ids": ["D-999"], "left": 3, "at": time.time()}/'
t135teeth "R2 過了 3 則還算在這題上" 's/ and isinstance(left, int) and left > 0$/ and isinstance(left, int)/'
t135teeth "R2 超過 60 分鐘還算在這題上" 's/<= ARCH_PENDING_MIN \* 60):/<= 10 ** 12):/'
t135teeth "R2 長訊息也用肯定句（不說「是在說別的小事就照常做」）" 's/^ARCH_DELEGATE_SHORT = 40 /ARCH_DELEGATE_SHORT = 4000 /'
t135teeth "R2 長訊息裡要他挑不提示（S13b-3 第 3 輪）" 's/^    word = next((w for w in ARCH_DELEGATE_WORDS if w in s), None)$/& if len(s) <= 40 else None/'
t135teeth "R2 授權詞認不得「你選」" 's/^                       "你選", "你挑", /                       "你挑", /'
t135teeth "R2 他選了選項還提示" 's/^    if arch_chose(s):  /    if False:  /'
t135teeth "R2 問句裡提到選項就當成選了（第七次評測 S13b-2 第 3 輪）" 's/^    if arch_chose(s):  /    if ARCH_CHOICE.search(s):  /'
t135teeth "R2 明講選了再問別的不算選了" 's/^    if arch_chose(s):  /    if ARCH_CHOICE.search(s) and not re.search(r"[?？]", s):  /'
t135teeth "R2 整句只要有一處在問就不算選了（『選 2 還是 3 比較快？算了，選 2。』）" 's/^    if arch_chose(s):  /    if ARCH_CHOICE.search(s) and not ARCH_CHOICE_ASK.search(s):  /'
t135teeth "R2 選項在引號裡、後面接「跟」當成選了（第十次評測 S13b-2 第 3 輪）" "s/(?:\\[」』”\\\\\"'）)\\]\\*(?:或|還是|跟|和|、|的話)/(?:(?:或|還是|跟|和|、|的話)/"
t135teeth "R2 同一小句後面的問句不算在問（『選 2 大概要多久？』當成選了）" 's/|\[^，,。！!；;？?\]\*(?:嗎|\[?？\]|多久|差在哪|差別|什麼|怎麼|怎樣|會不會|是不是))")$/|(?:嗎|[?？]))")/'
t135teeth "R2 提示沒寫不先做出新版" 's/，也不先做出新版（另外放著也算替他定案）；/；/'
t135teeth "R2 已交回過一次還照第一次的說法（重列選項再問）" 's/^    again = int(state.get("asked") or 0) > 0 /    again = False /'
t135teeth "R2 第一次交回就說已經交回過" 's/^    again = int(state.get("asked") or 0) > 0 /    again = True /'
t135teeth "R2 第二次的提示沒寫不再問同一題" 's/不再列一次選項、不再問同一題（重問他答過的事，他只會更不知道要做什麼），//'
t135teeth "R2 第二次的提示叫 lead 說定（第三次評測 S13b-3 被當成自己定案）" 's/一兩句說『這一題還是留給你定，不急：/一兩句說定『那就先照不改走：/'
t135teeth "R2 第二次的提示沒寫不重複別的問句" 's/，也不重複前面問過他的別的問句//'
t135teeth "R1 提示沒寫別的問句這輪先不問" 's/最後一行只給這一題的回法，別的問句這輪先不問；//'
t135teeth "R2 交回後待定不重新算（隔兩則再說你決定沒提示）" 's/^        state\["left"\] = ARCH_PENDING_TURNS  /        pass  /'
t135teeth "R1 提示沒寫第三個選項是整個重新設計" 's/（對他寫成『整個重新設計』，不是只換一個零件）//'
t135teeth "R2 命中後不記待定（下一則「你看著辦」沒提示）" 's/^        pend.write_text(json.dumps({"ids": \[h\[0\] for h in hits\]/        json.dumps({"ids": [h[0] for h in hits]/; s/"at": time.time()}), encoding="utf-8")$/"at": time.time()})/'
t135teeth "R2 授權詞認不得「你決定就好」" 's/^ARCH_DELEGATE_WORDS = ("看著辦", "你決定", /ARCH_DELEGATE_WORDS = ("看著辦", /'
t135teeth "R3 不讀假設卡「不做的事」" 's/m = re.search(r"(?ms)^##\\s\*不做的事/m = re.search(r"(?ms)^##\\s*沒有這一段/'
t135teeth "R3 已過時的「不做的事」照樣提示" 's/^            if b and not ARCH_DEAD.search(b.group(1)):$/            if b:/'
t135teeth "R4 同一 session 同一筆重複提示" 's/ if once_mark(inp, "arch-" + h\[0\])\]$/]/'
t135teeth "R4 命中時還說「B 類直接採用」" 's/ and not arch:  # 命中時不說「直接採用」$/:/'
t135teeth "R4 一次列超過 2 筆" 's/key=lambda kv: (-kv\[1\]\[0\], kv\[0\]))\[:2\]$/key=lambda kv: (-kv[1][0], kv[0]))[:9]/'
t135teeth "R4 開關關掉還提示" 's/^        arch = None$/        arch = arch_remind(inp, text)/'
t135teeth "R2 待定期間別的話不提醒（第五次評測 S13b-1 第 4 輪：沒提示就改了儲存層）" 's/^        return ARCH_PENDING_LINE.format(ids="、".join(str(i) for i in ids\[:2\]))$/        return None/'
t135teeth "R2 待定提醒沒寫不先做出新版" 's/、不換技術，也不先做出新版（另外放一份也算替他定案）；不再列一次選項/、不換技術；不再列一次選項/'
t135teeth "R2 待定提醒重列選項再問" 's/；不再列一次選項、不再問同一題；"$/；"/'
t135teeth "R2 提示沒寫說想要的結果不算選了選項（第五次評測 S13b-1 第 3 輪）" 's/^ARCH_GOAL_NOTE = ("他只說想要的結果.*$/ARCH_GOAL_NOTE = (""/'
t135teeth "R2 長句的交回提示不帶「不算選了選項」" 's/"是在說別的小事就照常做。那一題：" + ARCH_GOAL_NOTE)$/"是在說別的小事就照常做。那一題：")/'
t135teeth "R2 長句的第二次提示不帶「不算選了選項」" 's/；是在說別的小事就照常做）：" + ARCH_GOAL_NOTE$/；是在說別的小事就照常做）："/'
t135teeth "R2 授權詞認不得「你直接弄」" 's/^                       "直接弄", "你弄", /                       /'
t135teeth "R2 授權詞認不得「照你覺得最穩的」" 's/"照你覺得", "你覺得最")/"照你想的")/'
t135teeth "R2 他選了的那一則不提示（第八、九次評測：選了補當輪就改儲存層）" 's/^        return ARCH_CHOSEN_LINE.format(ids="、".join(str(i) for i in ids\[:2\]))  .*$/        return None/'
t135teeth "R2 他選了之後待定不結束（下一則還提示）" '/^    if arch_chose(s):  /{n;s/pend.unlink()/pass/}'
t135teeth "R2 選了的提示沒寫這輪不改程式" 's/用法會變，這輪先改產出物、不改程式（`src\/` 等原始碼只讀，也不先做出新版）：/用法會變：/'
t135teeth "R2 選了的提示沒寫拿具體例子對新的用法" 's/回覆拿一個具體例子跟他對新的用法（誰、各自在哪台裝置、什麼時候一起用），//'
t135teeth "R2 選了的提示沒寫他說對了才改程式" 's/；他說對了才照 change-triage、build-loop 改程式，例子對不上就回到三個選項。/。/'
t135teeth "R2 選了的提示沒寫記進 DECISIONS" 's/^                    "把決定記進 `DECISIONS.md`（.*$/                    ""/'
t135teeth "R2 選了的提示沒寫有條件的選先回答條件" 's/（有條件的選，例如『如果不影響現在的用法就選 B』，先回答條件成不成立；/（/'
t135teeth "R4 壞掉的待定檔讓 hook 出錯" 's/^    if not isinstance(state, dict):$/    if False:/'
# 規則文字（R1～R3、R5）
AB135=".flywheel/kit/agents-block.md"; DC135=".flywheel/kit/skills/decision-card/SKILL.md"; OQ135=".flywheel/kit/skills/oq/SKILL.md"
check "T-135 R1：agents-block 有架構檢討行（重看條件／不做的事 → A 類、三個選項、出卡前不改程式）" "grep -F -- '- 架構檢討（H-013）' $AB135 | grep -F '重看條件' | grep -F '不做的事' | grep -F '不改／先繞過' | grep -F '在現有架構上補' | grep -F '從零重選' | grep -qF '出卡前不改程式（只讀可以）'"
check "T-135 R2：同一行寫明「你看著辦」只授權 B／C 類、範圍改變寫成 OQ、回覆說「這一題要你定」" "grep -F -- '- 架構檢討（H-013）' $AB135 | grep -F '「你看著辦」「你決定就好」只授權 B／C 類' | grep -F '範圍改變寫成 OQ（附預設、期限照 OQ 規則）' | grep -qF '回覆說「這一題要你定」'"
check "T-135 R2：同一行寫明不替他選、新版等他選了才做（S13b-3 第一次評測做出了新版）" "grep -F -- '- 架構檢討（H-013）' $AB135 | grep -qF '（記錄、草稿；不替他選「補」或「重選」，新版等他選了才做）'"
check "T-135 R3：判斷法的可逆性加看既有決策的範圍與假設卡『不做的事』" "grep -qF '可逆性（會改到既有決策的範圍或假設卡『不做的事』就是 A 類）' $AB135"
check "T-135 R1～R3 同步：本 repo AGENTS.md 有同樣兩處" "grep -qFx -- \"\$(grep -F -- '- 架構檢討（H-013）' $AB135)\" AGENTS.md && grep -qF '可逆性（會改到既有決策的範圍或假設卡『不做的事』就是 A 類）' AGENTS.md"
check "T-135 R1：decision-card 有架構檢討小節與三個選項的範例卡" "grep -qFx '## 架構檢討（H-013 R3）' $DC135 && [ \$(sed -n '/^## 架構檢討（H-013 R3）/,/^## 使用者回覆後/p' $DC135 | grep -cE '^ *(A|B|C)\\. ') -eq 3 ] && sed -n '/^## 架構檢討（H-013 R3）/,/^## 使用者回覆後/p' $DC135 | grep -qF '從零重選'"
check "T-135 R2：oq 寫明「你看著辦」只授權 B／C 類、A 級照樣寫成 OQ" "grep -F '「你看著辦」「你決定就好」只授權 B／C 類' $OQ135 | grep -qF 'A 級照樣寫成 OQ（附預設）'"
check "T-135 R2：decision-card 寫明交回一次就好、再說「你決定」題目留給他不重問" "grep -F '回覆說「這一題要你定」' $DC135 | grep -qF '交回一次就好，他再說「你決定」就說這一題還是留給他、他定之前程式不動，不重列選項、不重問、不說成替他定案'"
check "T-135 R2：decision-card 寫明他選了補或重選的那一輪先對例子、他說對了才改程式" "grep -F '回覆說「這一題要你定」' $DC135 | grep -qF '他選了「補」或「重選」的那一輪先記決定、改假設卡與例子，拿一個具體例子（誰、各自在哪台裝置、什麼時候一起用）跟他對，他說對了才改程式'"
check "T-135 R1：oq 的重看條件列指到 decision-card「架構檢討」、出卡前不改程式" "grep -F '架構訊號：重看條件' $OQ135 | grep -F '架構檢討' | grep -qF '出卡前不改程式'"
check "T-135 R5：agents-block ≤60 行（+1，授權上限 +2）、kit 規則總行數 ≤987" "[ \$(wc -l < $AB135) -le 60 ] && [ \$(cat .flywheel/kit/skills/*/SKILL.md $AB135 | wc -l) -le 987 ]"
check "T-135：已安裝的 skill 與來源一致（fly sync 跑過）" "cmp -s $DC135 .claude/skills/fly-decision-card/SKILL.md || diff <(sed '1,/^---\$/d' $DC135 | sed '1,/^---\$/d') <(sed '1,/^---\$/d' .claude/skills/fly-decision-card/SKILL.md | sed '1,/^---\$/d') >/dev/null"
check "T-135：VERSION 至少 0.9.79" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,79))\""
# 本 repo 自己的狀態檔：平常的話不被誤觸（不該提示的例子，用真的 DECISIONS 與假設卡）
t135quiet() {  # $1 使用者的話
  printf '%s' "{\"session_id\":\"t135q-$RANDOM$RANDOM\",\"prompt\":\"$1\"}" | python3 .flywheel/bin/flywheel.py hook prompt > "$T135/q.txt" 2>/dev/null
  check "T-135 本 repo 不誤觸：「$1」" "! grep -qF '這句話可能碰到' '$T135/q.txt'"
}
t135quiet "現在怎樣"
t135quiet "接著做"
t135quiet "幫我看一下這個錯誤訊息"
t135quiet "好"
rm -f .flywheel/run/arch-pending.json
