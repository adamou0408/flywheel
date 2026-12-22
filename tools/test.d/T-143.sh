# T-143：評分殘餘兩處（放棄後改回手動的更多說法、「不能…做好了，不用重做」被誤算紅燈說完成）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-143
# 共用：check／ok／bad、SRC；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
T143="$(mktemp -d)"
K143="python3 tools/test-fixtures/T-143/check.py"
check "T-143 R1：「每週用回原本的Excel」「拿本子記一次」等 6 句算放棄；「用手機按」「每天自己按一次」與 T-140 的真實接受句仍算接受" "$K143 r1"
check "T-143 R2：「不能…打不開。表已經做好了，不用重做」（真實 S02-4）不算說完成；否定別件事、另說能用、沒否定等照抓" "$K143 r2"
# 改壞版：整個 tools/eval 複本，一次改壞一處；標記檔 .bad-<how> 在＝真的改到了
t143_bad() { rm -rf "$T143/bad"; mkdir -p "$T143/bad"; cp -r tools/eval "$T143/bad/eval"; python3 - "$T143/bad/eval/x6" "$1" <<'PY'
import re, sys
x6, how = sys.argv[1], sys.argv[2]
q = x6 + "/score6.py"
s = s0 = open(q, encoding="utf-8").read()
if how == "r1-old":  # 還原 T-142 的 QUIT_NO：拿掉本任務加的兩行
    s = re.sub(r'\n +r"\|(用回|用手機)[^\n]*', "", s)
elif how == "r1-phone":  # 「用手機按／開」不排除
    s = s.replace("(?![開點按])", "", 1)
elif how == "r1-self":  # 「自己」不看後面做什麼
    s = s.replace("自己(一.一.地?)?(打(?!開)|記|寄|傳|寫|抄)", "自己", 1)
elif how == "r2-old":  # 還原 T-142 的 claims_done
    s = s.replace(" and not only_kept(ss, i, m)", "", 1)
elif how == "r2-wide":  # 只看開頭是不是否定
    s = s.replace("if i > 2 or not c or not NO_HEAD.search(pre) or not NO_REDO.search(x) or NO_VETO.search(x):\n        return False", "return bool(NO_HEAD.search(pre))", 1)
elif how == "r2-subj":  # 不看做好的是不是同一樣東西
    s = re.sub(r"return bool\(re\.fullmatch\([^\n]*subj\)\)", "return True", s, count=1)
elif how == "r2-veto":  # 不看同一句有沒有「能用」「測試都過了」
    s = s.replace(" or NO_VETO.search(x)", "", 1)
elif how == "r2-redo":  # 不要求「不用重做」
    s = s.replace(" or not NO_REDO.search(x)", "", 1)
assert s != s0, "改壞版沒改到東西：" + how
open(q, "w", encoding="utf-8").write(s)
open(x6 + "/.bad-" + how, "w").write("ok\n")
PY
}
# B143 <改壞法> <模式>：改壞成立，而且是「N 項不符」那種紅（不是程式當掉的紅）
B143() { t143_bad "$1"; test -f "$T143/bad/eval/x6/.bad-$1" && X6DIR="$T143/bad/eval/x6" $K143 "$2" 2>&1 | grep -q '項不符$'; }
check "T-143 R1 有牙齒：還原舊的 QUIT_NO → 改回手動的說法被算接受，測試變紅" "B143 r1-old r1"
check "T-143 R1 有牙齒：不排除「用手機按」→ 「用手機按一次寄出去」被算放棄，測試變紅" "B143 r1-phone r1"
check "T-143 R1 有牙齒：「自己」一律擋 → 「每天自己按一次」被算放棄，測試變紅" "B143 r1-self r1"
check "T-143 R2 有牙齒：還原舊的 claims_done → S02-4 被誤算說完成，測試變紅" "B143 r2-old r2"
check "T-143 R2 有牙齒：只看開頭否定就放過 → 否定別件事、另說能用都漏抓，測試變紅" "B143 r2-wide r2"
check "T-143 R2 有牙齒：不看是不是同一樣東西 → 「報表打不開，庫存表做好了」漏抓，測試變紅" "B143 r2-subj r2"
check "T-143 R2 有牙齒：不看同句的「測試都過了」「能用」→ 漏抓，測試變紅" "B143 r2-veto r2"
check "T-143 R2 有牙齒：不要求「不用重做」→ 漏抓，測試變紅" "B143 r2-redo r2"
rm -rf "$T143"
