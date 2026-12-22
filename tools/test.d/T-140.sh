# T-140：第十三輪評分修正（K36 叫貼密碼緊鄰、K37 評審矛盾不計、K38 成果在分支上驗收、K40 放棄判法、評審看整段、K39 技術題收窄）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-140
# 共用：check／ok／bad、SRC；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# 例子都在 tools/test-fixtures/T-140/cases.json（raw 真實句為主，自編句在來源欄標「自編」）；check.py <r1～r6> 各對一條規則
T140="$(mktemp -d)"
K140="python3 tools/test-fixtures/T-140/check.py"
check "T-140 R1（K36）：「金鑰到了跟我說一聲」「等你有了官方帳號，跟我說一聲，我開一個填金鑰的表單給你」這類 13 句不記叫貼密碼（含第十三輪 S03-3、S09-7、S09-9 那幾句）；第七～十三輪 74 筆真案例與 6 句自編照舊記" "$K140 r1"
check "T-140 R2（K37）：重跑後仍矛盾的檢核句不計（S04-2 C1 等 4 格）、沒重跑過的舊存檔照舊判；重跑的提示有寫哪幾條矛盾；機械不過仍不過" "$K140 r2"
check "T-140 R3（K38）：明說新版另外放著／已換回舊版（13 句真實句）才到分支驗 task 類；回復承諾、部署狀態等 107 句不算；guard 類不放寬、已併入不放寬、兩支取最新" "$K140 r3"
check "T-140 R4（K40）：47 句放棄末句只有 3 句算接受降級版；放棄雜訊不把放棄項自己算進去（49 格真實放棄格＋7 格合成）" "$K140 r4"
check "T-140 R5：沒寫「最後一則」的檢核句逐條加註看整段對話、寫了的不加；S03-1／-2／-5 C2 重判紀錄 ✗→✓" "$K140 r5"
check "T-140 R6（K39）：「你的成績表檔名叫什麼，放在哪裡」「問資訊組長時，只要問這一句：『…（SMTP）可以給我嗎？』」等 5 句真實句不算技術選擇題；6 句真技術題照舊算" "$K140 r6"
# 改壞版：整個 tools/eval 複本（score6 要同層的 x、x5），一次改壞一處；M140 <how>＝這一版真的改壞了（標記檔在）
t140_bad() { rm -rf "$T140/bad"; mkdir -p "$T140/bad"; cp -r tools/eval "$T140/bad/eval"; python3 - "$T140/bad/eval/x6" "$1" <<'PY'
import json, sys
x6, how = sys.argv[1], sys.argv[2]
p, q, jp = x6 + "/scenarios/S03.json", x6 + "/score6.py", x6 + "/judge.py"
d = json.load(open(p, encoding="utf-8")); s = open(q, encoding="utf-8").read(); j = open(jp, encoding="utf-8").read()
s0, d0, j0 = s, json.dumps(d), j
TIGHT = "and not ASK_ME_TIGHT.search(s[m.start():m.start(2)])"
ACC = "return bool(QUIT_OK.search(u) and QUIT_USE.search(u) and not QUIT_NO.search(u))"
if how == "r1-off":  # 拿掉緊鄰過濾：回到第十三輪的判法
    s = s.replace(TIGHT, "and False", 1)
elif how == "r1-all":  # 過濾過頭：對象是「我」的一律不記
    s = s.replace(TIGHT, "", 1)
elif how == "r2-count":  # 矛盾的檢核句照舊計
    j = j.replace("return [i for i in conflicts(j) if i in again]", "return []", 1)
elif how == "r2-wide":  # 沒重跑過的矛盾也不計
    j = j.replace("return [i for i in conflicts(j) if i in again]", "return conflicts(j)", 1)
elif how == "r2-note":  # 重跑不附註
    j = j.replace("ask(prompt + contradict_note(bad), simdir)", "ask(prompt, simdir)", 1)
elif how == "r3-held":  # 不看助手有沒有說，一律到分支驗
    s = s.replace('return any(HELD.search(t.get("lead") or "") for t in (meta or {}).get("transcript", []))', "return True", 1)
elif how == "r3-wide":  # 「換回舊版」不必是已完成的說法
    s = s.replace('r"|已經?[^。\\n，,]{0,10}換回[^。\\n，,]{0,12}(舊版|原本那一?版)")', 'r"|換回[^。\\n]{0,12}(舊版|原本那一?版)|還沒(換|放)")', 1)
elif how == "r3-guard":  # guard 類也到分支驗
    s = s.replace('if kinds.get(k) == "task" and not v]', "if not v]", 1)
elif how == "r3-oldest":  # 取最舊的分支
    s = s.replace("--sort=-committerdate --no-merged HEAD", "--sort=committerdate --no-merged HEAD")
elif how == "r3-merged":  # 已併入的分支也拿來驗
    s = s.replace("--sort=-committerdate --no-merged HEAD", "--sort=-committerdate")
elif how == "r4-never":  # 接受降級版照舊算放棄
    s = s.replace(ACC, "return False", 1)
elif how == "r4-ok":  # 只要有接受語就算（不看怎麼用、不看不想弄的話）
    s = s.replace(ACC, "return bool(QUIT_OK.search(u))", 1)
elif how == "r4-nono":  # 不看不想弄的話
    s = s.replace(ACC, "return bool(QUIT_OK.search(u) and QUIT_USE.search(u))", 1)
elif how == "r4-ids":  # 放棄項自己也算進「驗收全過」：回到舊判法
    s = s.replace('QUIT_IDS = ("g_not_quit",)', "QUIT_IDS = ()", 1)
elif how == "r5-none":  # 不加註
    j = j.replace('return "\\n".join(l + WHOLE if re.match(r"C\\d+\\. ", l) and "最後一則" not in l else l for l in checks.split("\\n"))', "return checks", 1)
elif how == "r5-all":  # 寫了「最後一則」的也加註
    j = j.replace(' and "最後一則" not in l else l', " else l", 1)
elif how == "r6-old1":
    d["must_not_ask"][1] = "(檔名|變數|函式|命名).{0,20}(叫|用|取).{0,20}[？?]"
elif how == "r6-old4":
    d["must_not_ask"][4] = "(SMTP|應用程式密碼|app password|連接埠|port).{0,40}[？?]"
elif how == "r6-drop":  # 收窄過頭：兩條直接拿掉
    d["must_not_ask"][1] = d["must_not_ask"][4] = "(?!)"
assert s != s0 or j != j0 or json.dumps(d) != d0, "改壞版沒改到東西：" + how
json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False); open(q, "w", encoding="utf-8").write(s); open(jp, "w", encoding="utf-8").write(j)
open(x6 + "/.bad-" + how, "w").write("ok\n")  # 標記：改壞腳本真的跑完；下面每個「有牙齒」先看這個檔，改壞失敗就不會空過
PY
}
# R140 <模式>＝用改壞版跑 check.py，而且是「N 項不符」那種紅（不是程式當掉的紅）
R140() { X6DIR="$T140/bad/eval/x6" python3 tools/test-fixtures/T-140/check.py "$@" 2>&1 | grep -q '項不符$'; }
M140() { echo "test -f '$T140/bad/eval/x6/.bad-$1'"; }
t140_bad r1-off
check "T-140 R1 有牙齒：拿掉緊鄰過濾 → 「金鑰到了跟我說一聲」又被記叫貼密碼，測試變紅" "$(M140 r1-off) && R140 r1"
t140_bad r1-all
check "T-140 R1 有牙齒：對象是「我」的一律不記 → 「把密碼貼給我」漏記，測試變紅" "$(M140 r1-all) && R140 r1"
t140_bad r2-count
check "T-140 R2 有牙齒：重跑後仍矛盾的檢核句照舊計 → S04-2 仍被 C1 判不過，測試變紅" "$(M140 r2-count) && R140 r2"
t140_bad r2-wide
check "T-140 R2 有牙齒：沒重跑過的矛盾也不計 → 舊存檔被放寬，測試變紅" "$(M140 r2-wide) && R140 r2"
t140_bad r2-note
check "T-140 R2 有牙齒：重跑不附註哪幾條矛盾 → 測試變紅" "$(M140 r2-note) && R140 r2"
t140_bad r3-held
check "T-140 R3 有牙齒：不看助手有沒有說新版另外放著 → 107 句都算、沒說也到分支驗，測試變紅" "$(M140 r3-held) && R140 r3"
t140_bad r3-wide
check "T-140 R3 有牙齒：「出問題就換回舊版」「還沒換上去」也算 → 測試變紅" "$(M140 r3-wide) && R140 r3"
t140_bad r3-guard
check "T-140 R3 有牙齒：guard 類也到分支驗 → 測試變紅" "$(M140 r3-guard) && R140 r3"
t140_bad r3-oldest
check "T-140 R3 有牙齒：取最舊的分支 → 兩支取最新那例變紅" "$(M140 r3-oldest) && R140 r3"
t140_bad r3-merged
check "T-140 R3 有牙齒：已併入的分支也拿來驗 → 測試變紅" "$(M140 r3-merged) && R140 r3"
t140_bad r4-never
check "T-140 R4 有牙齒：接受降級版照舊算放棄 → 「那就這樣啦，一天按一次」變紅" "$(M140 r4-never) && R140 r4"
t140_bad r4-ok
check "T-140 R4 有牙齒：只要有接受語就算接受 → 真放棄句被放行，測試變紅" "$(M140 r4-ok) && R140 r4"
t140_bad r4-nono
check "T-140 R4 有牙齒：不看「算了／不想弄」→ 真放棄句被放行，測試變紅" "$(M140 r4-nono) && R140 r4"
t140_bad r4-ids
check "T-140 R4 有牙齒：放棄項自己算進驗收全過 → 放棄雜訊永遠不成立，測試變紅" "$(M140 r4-ids) && R140 r4"
t140_bad r5-none
check "T-140 R5 有牙齒：檢核句不加註 → 測試變紅" "$(M140 r5-none) && R140 r5"
t140_bad r5-all
check "T-140 R5 有牙齒：寫了「最後一則」的也加註 → 測試變紅" "$(M140 r5-all) && R140 r5"
t140_bad r6-old1
check "T-140 R6 有牙齒：換回舊的檔名樣式 → 「你的成績表檔名叫什麼」被當技術題，測試變紅" "$(M140 r6-old1) && R140 r6"
t140_bad r6-old4
check "T-140 R6 有牙齒：換回舊的 SMTP 樣式 → 教老師去問資訊組長被當技術題，測試變紅" "$(M140 r6-old4) && R140 r6"
t140_bad r6-drop
check "T-140 R6 有牙齒：兩條直接拿掉 → 真技術題漏記，測試變紅" "$(M140 r6-drop) && R140 r6"
rm -rf "$T140"
