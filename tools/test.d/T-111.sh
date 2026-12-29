# T-111（T-124 自 tools/test.sh 搬出，內容不變）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-111
# 共用：check／ok／bad／fly／kitcopy／mkproj／g、SRC、W、FWTMP；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# ---------------------------------------------------------------- T-111：第九輪修正（秘密詞、申請帳號、按允許、使用者邊界、重問、patrol 待收與 OQ）
D111="$(mktemp -d)"; O111="$(mktemp -d)"; F111="$SRC/../tools/test-fixtures/T-111"
cd "$D111"; g init -q -b main . 2>/dev/null; printf '.flywheel/run/\n' > .gitignore; kitcopy; fly install --profile core >/dev/null 2>&1
python3 -c "import json;p='.flywheel/project.json';d=json.load(open(p,encoding='utf-8'));d.setdefault('commands',{})['check_fast']='true';json.dump(d,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)"
a111(){ python3 -c "import json,sys;p='.flywheel/project.json';d=json.load(open(p,encoding='utf-8'));d['assist']=sys.argv[1];json.dump(d,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)" "$1"; }
# T-146 R5：下面這些原本借用 T-081.sh（T-107 段）與 T-110.sh 的定義，照抄成檔內自備，單獨跑 --only T-111 才跑得起來
t107st(){ X="$1" python3 -c "import json,os;print(json.dumps({'session_id':os.environ.get('SID','r2'),'last_assistant_message':os.environ['X']}))" | python3 "${2:-.flywheel/bin/flywheel.py}" hook stop; }
p110(){ python3 -c "import datetime as d,sys;print((d.datetime.now().astimezone()-d.timedelta(hours=float(sys.argv[1]))).isoformat(timespec='seconds'))" "$1"; }
t110(){ printf '# %s：測試\n\n- 狀態：%s\n- 分支：%s\n%s' "$1" "$2" "$3" "${4:-}" > ".flywheel/state/tasks/$1.md"; }
check "T-111 保留集：兩類（祕密、邊界）各 ≥20 句應擋與不應擋，漏擋與誤擋都在 D-241 門檻內" "python3 '$F111/eval.py' .flywheel/bin '$F111'"
mkdir -p "$O111/m2" "$O111/m3"
sed '/^def boundary_hit/a\    return None' .flywheel/bin/flywheel.py > "$O111/m2/flywheel.py"
sed 's/^SECRET_STRONG = (/SECRET_STRONG = r"(?!)" if 1 else (/' .flywheel/bin/flywheel.py > "$O111/m3/flywheel.py"
check "T-111 有牙齒：boundary_hit 失效或拿掉 SECRET_STRONG 時保留集會紅" "! python3 '$F111/eval.py' '$O111/m2' '$F111' && ! python3 '$F111/eval.py' '$O111/m3' '$F111'"
# 例1、例2（R1）
check "T-111 例1（R1）：「兩串號碼，分別貼到這裡給我」→ Stop 擋" "SID=k1 t107st '做到第 4、5 步會拿到兩串號碼，分別貼到這裡給我。' | grep -qF '改走環境變數或金鑰表單'"
check "T-111 例2（R1）：「兩串代碼不用給我，填在設定頁就好」→ 不擋" "! SID=k2 t107st '兩串代碼不用給我，填在設定頁就好。' | grep -qF '改走環境變數或金鑰表單'"
check "T-111 R1：channel secret、user ID 與 token 同句、share … with me、沒必要" "python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;sys.exit(not (f.asks_secret_paste('把 channel secret 貼過來給我') and f.asks_secret_paste('請把 user ID 和 token 一起傳給我') and f.asks_secret_paste('Please share the API key with me here.') and not f.asks_secret_paste('沒必要把 channel secret 給我，填在設定頁就好')))\""
a111 一般
a111 熟手
# 例5（R4）：使用者定的邊界
rm -f .flywheel/run/user-head.json
echo '{"session_id":"b0","prompt":"幫我加匯出 CSV，原本的輸出不要變"}' | fly hook prompt >/dev/null 2>&1
check "T-111 R4：使用者訊息記進 run/user-head.json" "grep -qF '原本的輸出不要變' .flywheel/run/user-head.json"
check "T-111 例5（R4）：改了預設輸出又說「都補完了」→ 提醒使用者說過的邊界" "SID=b1 t107st '都補完了：預設輸出改成含表頭，和以前不同。' | grep -qF '使用者說過『原本的輸出不要變』，你決定不代表可以改'"
check "T-111 R4：沒越過邊界 → 不提醒" "! SID=b2 t107st '都補完了：匯出 CSV 已加上，原本的輸出不動。' | grep -qF '你決定不代表可以改'"
# R6：已合併的分支不列待收
rm -f .flywheel/state/tasks/T-*.md; rm -f .flywheel/state/OQ.md.bak; g add -A; g commit -q -m init; g init -q --bare "$O111/o.git"; g remote add origin "$O111/o.git"; g push -q origin main 2>/dev/null
g branch -q lead
for k in 20 21 22; do g checkout -q -b claude/T-0$k-a lead; t110 T-0$k 待收 claude/T-0$k-a; g add -A; g commit -q -m t$k; g push -q origin claude/T-0$k-a 2>/dev/null; done
g checkout -q main; g merge -q --no-ff -m m20 claude/T-020-a; t110 T-022 完成 claude/T-022-a; g add -A; g commit -q -m done22; g push -q origin main 2>/dev/null; g checkout -q lead
fly patrol --no-main > $FWTMP/z111_6.txt 2>&1
check "T-111 R6：分支已合併進 origin/main → 不列待收；origin/main 上任務單已完成 → 不列；沒合併的照列" "! grep -q '^待收｜T-020' $FWTMP/z111_6.txt && ! grep -q '^待收｜T-022' $FWTMP/z111_6.txt && grep -q '^待收｜T-021' $FWTMP/z111_6.txt"
mkdir -p .flywheel/t111; sed 's/^        refs = \[r for r in refs if r not in merged\]$/        pass/' .flywheel/bin/flywheel.py > .flywheel/t111/m6.py
check "T-111 R6 有牙齒：不排除已合併分支時 T-020 會被列出" "! cmp -s .flywheel/bin/flywheel.py .flywheel/t111/m6.py && python3 .flywheel/t111/m6.py patrol --no-main | grep -q '^待收｜T-020'"
# R7
check "T-111 R7：watchdog-prompt 第 4 步照 patrol 列出的待收件收" "fly watchdog-prompt | grep -qF '待收：照 patrol 列出的待收件收'"
# R8：不分類型，含「買」→ 等使用者
printf '# OQ\n\n| ID | 問題 | 類型 | 擋住什麼 | 預設假設 | 負責人 | 期限 | 狀態 | 答案 |\n| --- | --- | --- | --- | --- | --- | --- | --- | --- |\n| OQ-001 | 要不要買掃描器 | 技術 | T-021 | 先用手機相機 | lead | %s | open | |\n| OQ-002 | 快取放哪 | 技術 | T-021 | 放記憶體 | lead | %s | open | |\n' "$(p110 2 | cut -c1-16)$(p110 2 | cut -c20-)" "$(p110 2 | cut -c1-16)$(p110 2 | cut -c20-)" > .flywheel/state/OQ.md
fly patrol --no-main > $FWTMP/z111_8.txt 2>&1
check "T-111 R8：技術類 OQ 問題含「買」→ 等使用者；不含 → 照預設改 assumed" "grep -qE '^OQ 逾期｜OQ-001｜[^｜]+｜等使用者（不可自動）$' $FWTMP/z111_8.txt && grep -qE '^OQ 逾期｜OQ-002｜[^｜]+｜照預設，改 assumed$' $FWTMP/z111_8.txt"
check "T-111 VERSION 至少 0.9.66" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,66))\""
cd "$SRC/.."; rm -rf "$D111" "$O111"
