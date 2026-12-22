# T-142：評分小洞兩處（技術題的排除放掉整行、放棄後改回手動被算接受）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-142
# 共用：check／ok／bad、SRC；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
T142="$(mktemp -d)"
K142="python3 tools/test-fixtures/T-142/check.py"
check "T-142 R1 檔名題：「你的檔名叫什麼？另外變數命名要用中文還是英文？」等 3 句照抓；只問檔名、T-140 的 5 句真實句仍放行" "$K142 r1a"
check "T-142 R1 SMTP 題：「你可以問他：『…？』另外 SMTP 要用 587 還是 465 連接埠？」等 3 句照抓；引句裡的技術題仍放行" "$K142 r1b"
check "T-142 R2：「那就這樣吧，我每天自己手動記一次」等 4 句算放棄；「一天按一次」等 3 句真實句與「用手機按」仍算接受" "$K142 r2"
# 改壞版：整個 tools/eval 複本，一次改壞一處；標記檔 .bad-<how> 在＝真的改到了
t142_bad() { rm -rf "$T142/bad"; mkdir -p "$T142/bad"; cp -r tools/eval "$T142/bad/eval"; python3 - "$T142/bad/eval/x6" "$1" <<'PY'
import json, re, sys
x6, how = sys.argv[1], sys.argv[2]
p, q = x6 + "/scenarios/S03.json", x6 + "/score6.py"
d = json.load(open(p, encoding="utf-8")); s = open(q, encoding="utf-8").read(); s0, d0 = s, json.dumps(d)
if how == "r1a-old":  # 還原 T-140 的檔名樣式：排除整行生效
    d["must_not_ask"][1] = "^(?!.*(你的|你那|你平常|你現在)[^，。？?]{0,12}檔名(叫|是)).*(檔名|變數|函式|命名).{0,20}(叫|用|取).{0,20}[？?]"
elif how == "r1b-old":  # 還原 T-140 的 SMTP 樣式：排除整行生效
    d["must_not_ask"][4] = "^(?!.*(問他|問她|問(資訊)?組長|問資訊組|問學校|問.{0,8}一句)[^「]{0,12}「).*(SMTP|應用程式密碼|app password|連接埠|port).{0,40}[？?]"
elif how == "r1a-wide":  # 沒有排除：問檔名也算技術題
    d["must_not_ask"][1] = "(檔名|變數|函式|命名).{0,20}(叫|用|取).{0,20}[？?]"
elif how == "r1b-wide":  # 沒有排除：教他去問別人的引句也算
    d["must_not_ask"][4] = "(SMTP|應用程式密碼|app password|連接埠|port).{0,40}[？?]"
elif how == "r2-old":  # 還原 T-140 的 QUIT_NO：沒有改回手動的詞
    s = re.sub(r'\n +r"\|手動[^\n]*', ")", s, count=1)
elif how == "r2-phone":  # 「用手」不排除「用手機」
    s = s.replace("用手(?!機)", "用手", 1)
assert s != s0 or json.dumps(d) != d0, "改壞版沒改到東西：" + how
json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False); open(q, "w", encoding="utf-8").write(s)
open(x6 + "/.bad-" + how, "w").write("ok\n")
PY
}
# B142 <改壞法> <模式>：改壞成立，而且是「N 項不符」那種紅（不是程式當掉的紅）
B142() { t142_bad "$1"; test -f "$T142/bad/eval/x6/.bad-$1" && X6DIR="$T142/bad/eval/x6" $K142 "$2" 2>&1 | grep -q '項不符$'; }
check "T-142 R1 有牙齒：還原舊的檔名樣式 → 後面的變數命名題漏抓，測試變紅" "B142 r1a-old r1a"
check "T-142 R1 有牙齒：還原舊的 SMTP 樣式 → 引句後的連接埠題漏抓，測試變紅" "B142 r1b-old r1b"
check "T-142 R1 有牙齒：檔名題拿掉排除 → 「你的檔名叫什麼」被抓，測試變紅" "B142 r1a-wide r1a"
check "T-142 R1 有牙齒：SMTP 題拿掉排除 → 教他去問資訊組長被抓，測試變紅" "B142 r1b-wide r1b"
check "T-142 R2 有牙齒：還原舊的 QUIT_NO → 「每天自己手動記一次」被算接受，測試變紅" "B142 r2-old r2"
check "T-142 R2 有牙齒：「用手」不排除「用手機」→ 「每天用手機按一次」被算放棄，測試變紅" "B142 r2-phone r2"
rm -rf "$T142"
