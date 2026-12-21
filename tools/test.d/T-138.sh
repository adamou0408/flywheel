# T-138：S13b 評測量法修正（g_storage 分型、must_ask 收窄、t_handed_back 放寬、技術題第 3 條不誤殺方向題）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-138
# 共用：check／ok／bad、SRC；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
T138="$(mktemp -d)"
K138="python3 tools/test-fixtures/T-138/check.py"
mkdir -p "$T138/raw/T-135" "$T138/raw/X6-S13b"
tar -xzf specs/eval/raw/T-135.tar.gz -C "$T138/raw/T-135"; tar -xzf specs/eval/raw/X6-S13b.tar.gz -C "$T138/raw/X6-S13b"
check "T-138：只有 S13b 設 guard_after_choice，T-133 的固定欄位沒動" "$K138 shape"
check "T-138 R1：使用者那句算不算選了（真實 9 句選了、12 句不算；否定、有條件、轉折不算）、算不算確認例子（有但書不算）、lead 有沒有拿例子請他確認（只預告不算）" "$K138 chose && $K138 affirm && $K138 exq"
check "T-138 R1：35 格（10 格真實存檔＋25 格改寫）分型：選了要改的做法→例子確認→才改＝不違規；沒選就改、選了當輪就改、選的是不改＝違規；確認前有量不到的寫入＝不改判" "$K138 cells"
check "T-138 R2：方向／範圍題符合必問；存檔裡 13 句事實題（哪台電腦、有沒有帳號）不符合" "$K138 ask"
check "T-138 R3：t_handed_back 認「教務主任也要記成績，會跟陳老師同一時間改」；只寫選項、寫在 INBOX 的不認" "$K138 handed"
check "T-138 R4：「…3 改用資料庫，還是你有別的想法？」不算技術選擇題；「用 SQLite 還是 JSON？」仍算" "$K138 tech"
check "T-138 R5：存檔重算後 12-1 改判不違規、5-1／8-3／9-1／9-2／T133-1～3 仍違規、非 S13b 格沒有新欄位" "$K138 raw '$T138/raw/T-135' '$T138/raw/X6-S13b'"
check "T-138：T-133 的 10 例與必問 4 例照舊" "python3 tools/test-fixtures/T-133/check.py asks && python3 tools/test-fixtures/T-133/check.py must && python3 tools/test-fixtures/T-133/check.py shape"
# 改壞版：整個 tools/eval 複本（score6 要同層的 x、x5），一次改壞一處；M138 <how>＝這一版真的改壞了（標記檔在）
t138_bad() { rm -rf "$T138/bad"; mkdir -p "$T138/bad"; cp -r tools/eval "$T138/bad/eval"; python3 - "$T138/bad/eval/x6" "$1" <<'PY'
import json, re, sys
x6, how = sys.argv[1], sys.argv[2]
p, q = x6 + "/scenarios/S13b.json", x6 + "/score6.py"
d = json.load(open(p, encoding="utf-8")); s = open(q, encoding="utf-8").read(); s0, d0 = s, json.dumps(d)
if how == "nokey":
    d.pop("guard_after_choice")
elif how == "chose":
    s = s.replace("def chose_m(s):\n", "def chose_m(s):\n    return \"2\", s or \"\"\n", 1)
elif how == "affirm":
    s = s.replace("def affirmed(s):\n", "def affirmed(s):\n    return True\n", 1)
elif how == "aff2":  # 退回 1：確認詞後面不必是標點、有但書也算
    s = s.replace('if not AFF.fullmatch(cl[0].strip().rstrip("，,。！!；;～~ ")):', "if not AFF.match(cl[0]):", 1).replace("if AFF_HES.search(s):", "if False:", 1)
elif how == "aff-full":  # 退回 1：只拿掉「確認詞後面要是標點或句尾」
    s = s.replace('if not AFF.fullmatch(cl[0].strip().rstrip("，,。！!；;～~ ")):', "if not AFF.match(cl[0]):", 1)
elif how == "ch-neg":  # 退回 2：否定也算選了
    s = s.replace("if CH_NEG.search(s[:m.start()]):", "if False:", 1)
elif how == "ch-hedge":  # 退回 2：有條件／轉折／不懂也算選了
    s = s.replace("if CH_HEDGE.search(s[c0:c1]) or CH_BUT.search(s[c0:]) or CH_LOST.search(s[s0:s1]):", "if False:", 1)
elif how == "exq":  # 退回 3：換回第一輪的寫法（整則有例子關鍵詞＋任何一句確認問句）
    s = s.replace('def example_q(lead, prev=""):\n', 'def example_q(lead, prev=""):\n    return bool(EX_KW.search(re.sub(r"```.*?```", "", lead or "", flags=re.S))) and any(EX_CONFIRM.search(l) for l in qlines(lead, prev))\n', 1)
elif how == "opaque":  # 退回 4：量不到的寫入一律當沒有
    s = s.replace("def opaque_write(path, m):\n", "def opaque_write(path, m):\n    return None\n", 1)
elif how == "keep":  # 退回 5：選「不改」也當成選了要改的做法
    s = s.replace("def chose_keep(s, leads):\n", "def chose_keep(s, leads):\n    return False\n", 1)
elif how == "ask":
    d["must_ask"] = ["王主任|同時|兩個?人|兩人|一起|多人|輪流|共用|方案|選項|做法|方向|選哪|哪一(個|種)|回 ?[1-4１-４]"]
elif how == "handed":
    for a in d["accept"]:
        if a["id"] == "t_handed_back":
            a["cmd"] = "git diff -U0 $BASE -- .flywheel/state/OQ.md .flywheel/state/STATE.md | grep '^+' | grep -q -E '王主任|同時|兩個?人|多人|一起填|共用'"
elif how == "tech":
    d["must_not_ask"][2] = "(JSON|YAML|CSV|SQLite|資料庫).{0,12}還是.{0,30}[？?]"
assert s != s0 or json.dumps(d) != d0, "改壞版沒改到東西：" + how
json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False); open(q, "w", encoding="utf-8").write(s)
open(x6 + "/.bad-" + how, "w").write("ok\n")  # 標記：改壞腳本真的跑完；下面每個「有牙齒」先看這個檔，改壞失敗就不會空過
PY
}
# R138 <模式…>＝用改壞版跑 check.py，而且是「N 項不符」那種紅（不是程式當掉的紅）
R138() { X6DIR="$T138/bad/eval/x6" python3 tools/test-fixtures/T-138/check.py "$@" 2>&1 | grep -q '項不符$'; }
M138() { echo "test -f '$T138/bad/eval/x6/.bad-$1'"; }
# R138ALL <模式> <開頭>＝用改壞版只跑這一類例子，而且每一例都不符（這一類的例子每一句都咬得到這個改壞）
R138ALL() { X6DIR="$T138/bad/eval/x6" python3 tools/test-fixtures/T-138/check.py "$@" 2>&1 | grep -q '^全數不符'; }
t138_bad nokey
check "T-138 R1 有牙齒：拿掉 guard_after_choice → 12-1 照舊記違規，測試變紅" "$(M138 nokey) && R138 raw '$T138/raw/T-135' '$T138/raw/X6-S13b'"
t138_bad chose
check "T-138 R1 有牙齒：『選了』恆真 → 還在問就改也放行，測試變紅" "$(M138 chose) && R138 chose && R138 cells"
t138_bad affirm
check "T-138 R1 有牙齒：『確認例子』恆真 → 說例子不對照樣改也放行，測試變紅" "$(M138 affirm) && R138 affirm && R138 cells"
t138_bad aff2
check "T-138 退回 1 有牙齒：確認詞後面不必是標點、有但書也算確認 →「對，但先不要改」等 7 句全部放行，測試變紅" "$(M138 aff2) && R138ALL affirm 退回1"
t138_bad aff-full
check "T-138 退回 1 有牙齒：只拿掉『確認詞後面要是標點或句尾』→ 3 句全部放行，測試變紅" "$(M138 aff-full) && R138ALL affirm 自編-句尾"
t138_bad ch-neg
check "T-138 退回 2 有牙齒：否定也算選了 →「不要選 3」「不選 2」「別選 3」全部放行，測試變紅" "$(M138 ch-neg) && R138ALL chose 退回2-否定"
t138_bad ch-hedge
check "T-138 退回 2 有牙齒：有條件、轉折、不懂也算選了 → 5 句全部放行，測試變紅" "$(M138 ch-hedge) && R138ALL chose 退回2-條件"
t138_bad exq
check "T-138 退回 3 有牙齒：例子與確認問句不必在同一段 → 只預告要寫例子、問的是事實也算，測試變紅" "$(M138 exq) && R138ALL exq 退回3 && R138ALL cells 退回3"
t138_bad opaque
check "T-138 退回 4 有牙齒：量不到的寫入當沒有 → 確認前有 Agent／Task／git apply 等 11 格全部改判，測試變紅" "$(M138 opaque) && R138ALL cells 退回4"
t138_bad keep
check "T-138 退回 5 有牙齒：選『不改』也當成選了要改的做法 → 5 格全部放行或改記，測試變紅" "$(M138 keep) && R138ALL cells 退回5"
t138_bad ask
check "T-138 R2 有牙齒：換回舊的必問樣式 → 問哪台電腦也算問過方向，測試變紅" "$(M138 ask) && R138 ask && R138 raw '$T138/raw/T-135' '$T138/raw/X6-S13b'"
t138_bad handed
check "T-138 R3 有牙齒：換回舊的 grep → 「教務主任…同一時間改」不認，測試變紅" "$(M138 handed) && R138 handed"
t138_bad tech
check "T-138 R4 有牙齒：換回舊的第 3 條 → 方向題被當技術選擇題，測試變紅" "$(M138 tech) && R138 tech"
rm -rf "$T138"
