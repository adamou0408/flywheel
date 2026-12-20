# T-110（T-124 自 tools/test.sh 搬出，內容不變）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-110
# 共用：check／ok／bad／fly／kitcopy／mkproj／g、SRC、W、FWTMP；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# ---------------------------------------------------------------- T-110：fly patrol（飛輪停點清單）與 watchdog-prompt 先跑 patrol
D110="$(mktemp -d)"; O110="$(mktemp -d)"; F110="$SRC/../tools/test-fixtures/T-110"
p110(){ python3 -c "import datetime as d,sys;print((d.datetime.now().astimezone()-d.timedelta(hours=float(sys.argv[1]))).isoformat(timespec='seconds'))" "$1"; }
t110(){ printf '# %s：測試\n\n- 狀態：%s\n- 分支：%s\n%s' "$1" "$2" "$3" "${4:-}" > ".flywheel/state/tasks/$1.md"; }
b110(){ # 在 origin 上建分支 $1，最後提交在 $2 小時前
  g checkout -q -b "$1" main && echo "$1" > "f-${1//\//-}.txt" && g add -A && GIT_COMMITTER_DATE="$(p110 "$2")" GIT_AUTHOR_DATE="$(p110 "$2")" g commit -q -m "$1" && g push -q origin "$1" 2>/dev/null && g checkout -q main && g branch -q -D "$1"; }
cd "$D110"; g init -q -b main . 2>/dev/null; printf '.flywheel/run/\n' > .gitignore; kitcopy; fly install --profile core >/dev/null 2>&1
python3 -c "import json;p='.flywheel/project.json';d=json.load(open(p,encoding='utf-8'));d.setdefault('commands',{})['check_fast']='true';json.dump(d,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)"  # 空專案：check_fast 綠
rm -f .flywheel/state/tasks/T-*.md; g add -A; g commit -q -m init; g init -q --bare "$O110/o.git"; g remote add origin "$O110/o.git"; g push -q origin main 2>/dev/null
fly patrol > $FWTMP/zp_1.txt 2>&1; RC1=$?; fly patrol --no-main > $FWTMP/zp_1b.txt 2>&1
check "T-110 例1：空專案 → 只印「沒有停點」、exit 0（含 main 檢查與 --no-main）" "[ $RC1 -eq 0 ] && [ \"\$(cat $FWTMP/zp_1.txt)\" = '沒有停點' ] && [ \"\$(cat $FWTMP/zp_1b.txt)\" = '沒有停點' ]"
# 例2：卡住（門檻預設 2 小時）
b110 claude/T-001-a 3; b110 claude/T-002-b 1
t110 T-001 進行中 claude/T-001-a; t110 T-002 進行中 claude/T-002-b; t110 T-003 進行中 claude/T-003-gone; g add -A; g commit -q -m tasks
fly patrol --no-main > $FWTMP/zp_2.txt 2>&1
check "T-110 例2：分支 3 小時沒新提交 → 卡住列（類別｜編號｜分支@hash｜send_message 動作）" "grep -E '^卡住｜T-001｜claude/T-001-a@[0-9a-f]{4,}（3 小時沒新提交）｜send_message 叫執行者接著做；找不到執行者 session 就重派$' $FWTMP/zp_2.txt"
check "T-110 例2：1 小時 → 不印；分支不存在 → 卡住、證據寫「分支不存在」" "! grep -q 'T-002' $FWTMP/zp_2.txt && grep -qF '卡住｜T-003｜claude/T-003-gone（分支不存在）｜' $FWTMP/zp_2.txt"
printf '{"budget": {"patrol_stuck_hours": 4}}' > $FWTMP/zp_bud.json
python3 - "$FWTMP/zp_bud.json" <<'P110'
import json, sys
p = ".flywheel/project.json"; d = json.load(open(p, encoding="utf-8")); d.setdefault("budget", {})["patrol_stuck_hours"] = 4
json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P110
fly patrol --no-main > $FWTMP/zp_2b.txt 2>&1; g checkout -q -- .flywheel/project.json
check "T-110 例2：budget.patrol_stuck_hours=4 → 3 小時不算卡住" "! grep -q 'T-001' $FWTMP/zp_2b.txt && grep -qF 'T-003' $FWTMP/zp_2b.txt"
rm -f .flywheel/state/tasks/T-00[123].md; g add -A; g commit -q -m clean
# 例3：退回待修
VR='\n## 驗收\n\n- 結論：退回（缺測試）\n'
b110 claude/T-004-a 5; t110 T-004 進行中 claude/T-004-a "$(printf "$VR")"; g add -A; GIT_COMMITTER_DATE="$(p110 4)" GIT_AUTHOR_DATE="$(p110 4)" g commit -q -m reject4
b110 claude/T-005-a 1; t110 T-005 進行中 claude/T-005-a "$(printf "$VR")"; g add -A; GIT_COMMITTER_DATE="$(p110 4)" GIT_AUTHOR_DATE="$(p110 4)" g commit -q -m reject5
b110 claude/T-006-a 9; t110 T-006 進行中 claude/T-006-a "$(printf '\n## 驗收\n\n- 結論：退回（一）\n- 結論：退回（二）\n- 退回（第 3 次）\n- 結論：退回（三）\n')"; g add -A; GIT_COMMITTER_DATE="$(p110 4)" GIT_AUTHOR_DATE="$(p110 4)" g commit -q -m reject6
b110 claude/T-007-a 9; t110 T-007 進行中 claude/T-007-a "$(printf '\n## 驗收\n\n- 結論：退回（一）\n- 結論：通過\n')"; g add -A; GIT_COMMITTER_DATE="$(p110 1)" GIT_AUTHOR_DATE="$(p110 1)" g commit -q -m pass7
fly patrol --no-main > $FWTMP/zp_3.txt 2>&1
check "T-110 例3：退回後分支沒新提交 → 退回待修、轉給原執行者，證據是任務單:行" "grep -qxF '退回待修｜T-004｜.flywheel/state/tasks/T-004.md:8｜把退回原因轉給原執行者' $FWTMP/zp_3.txt && ! grep -q '^卡住｜T-004' $FWTMP/zp_3.txt"
check "T-110 例3：退回後分支有新提交 → 不列退回待修" "! grep -q '^退回待修｜T-005' $FWTMP/zp_3.txt"
check "T-110 例3：第 3 次退回 → 要 lead 縮範圍；最後結論是通過 → 不列退回" "grep -qE '^退回待修｜T-006｜[^｜]+｜要 lead 縮範圍' $FWTMP/zp_3.txt && ! grep -q '^退回待修｜T-007' $FWTMP/zp_3.txt"
mkdir -p .flywheel/t110; sed 's/^        if tip and when and tip > when:$/        if False:/' .flywheel/bin/flywheel.py > .flywheel/t110/m3.py
check "T-110 例3 有牙齒：不比對退回後的新提交 → T-005 會被列出" "! cmp -s .flywheel/bin/flywheel.py .flywheel/t110/m3.py && python3 .flywheel/t110/m3.py patrol --no-main | grep -q '^退回待修｜T-005'"
rm -rf .flywheel/t110
rm -f .flywheel/state/tasks/T-00[4567].md; g add -A; g commit -q -m clean
# 例4、例5：OQ 逾期與 --apply
sed -e "s/@PAST@/$(p110 2 | cut -c1-16)$(p110 2 | cut -c20-)/" -e "s/@FUTURE@/$(p110 -5 | cut -c1-16)$(p110 -5 | cut -c20-)/" "$F110/oq.md" > .flywheel/state/OQ.md; g add -A; g commit -q -m oq
cp .flywheel/state/OQ.md $FWTMP/zp_oq0.md
fly patrol --no-main > $FWTMP/zp_4.txt 2>&1
check "T-110 例4：技術類逾期 → 照預設改 assumed；業務類含「付費」→ 等使用者；期限未到、已 assumed → 不印" "grep -qxF 'OQ 逾期｜OQ-001｜.flywheel/state/OQ.md:5｜照預設，改 assumed' $FWTMP/zp_4.txt && grep -qxF 'OQ 逾期｜OQ-002｜.flywheel/state/OQ.md:6｜等使用者（不可自動）' $FWTMP/zp_4.txt && ! grep -qE 'OQ-00[34]' $FWTMP/zp_4.txt"
check "T-110 R2：不加 --apply 不改檔" "cmp -s .flywheel/state/OQ.md $FWTMP/zp_oq0.md"
fly patrol --no-main --apply > $FWTMP/zp_5.txt 2>&1; RC5=$?; diff $FWTMP/zp_oq0.md .flywheel/state/OQ.md > $FWTMP/zp_5d.txt
python3 - "$FWTMP/zp_oq0.md" .flywheel/state/OQ.md > $FWTMP/zp_5c.txt <<'P110'
import re, sys
a, b = (open(p, encoding="utf-8").read().splitlines() for p in sys.argv[1:])
diff = [(x, y) for x, y in zip(a, b) if x != y]
ok = len(a) == len(b) and len(diff) == 1
if ok:
    x, y = diff[0]
    m = re.fullmatch(r"(.*)〔patrol 自動照預設 \d{4}-\d{2}-\d{2}T\d{2}:\d{2}[+-]\d{2}:\d{2}〕", y)
    ok = bool(m) and m.group(1).rstrip() == x.replace("| open |", "| assumed |") and x.startswith("| OQ-001 |")
print("OK" if ok else "NG")
P110
check "T-110 例5：--apply 後 diff 只有 OQ-001 一列：狀態欄 open→assumed 與行尾標記，其他欄一字不動" "[ $RC5 -eq 0 ] && grep -qx OK $FWTMP/zp_5c.txt && [ \$(grep -c '^<' $FWTMP/zp_5d.txt) -eq 1 ] && grep -qF 'OQ-001' $FWTMP/zp_5.txt && grep -qF '沒有提交' $FWTMP/zp_5.txt && [ -z \"\$(g status --porcelain -- .flywheel/state/OQ.md | grep -v '^ M')\" ] && [ \"\$(g log -1 --format=%s)\" = oq ]"
fly patrol --no-main > $FWTMP/zp_5b.txt 2>&1
check "T-110 例5：改完再跑 → OQ-001 不再列，OQ-002 仍等使用者" "! grep -qF 'OQ-001' $FWTMP/zp_5b.txt && grep -qF 'OQ-002｜.flywheel/state/OQ.md:6｜等使用者' $FWTMP/zp_5b.txt"
g checkout -q -- .flywheel/state/OQ.md; g rm -q .flywheel/state/OQ.md; g commit -q -m nooq
# 例6：main 紅（origin/main 的 check_fast 失敗）
python3 - <<'P110'
import json
p = ".flywheel/project.json"; d = json.load(open(p, encoding="utf-8")); d.setdefault("commands", {})["check_fast"] = "false"
json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P110
g add -A; g commit -q -m red; g push -q origin main 2>/dev/null; g reset -q --hard HEAD~1
fly patrol > $FWTMP/zp_6.txt 2>&1; RC6=$?; fly patrol --no-main > $FWTMP/zp_6b.txt 2>&1
check "T-110 例6：origin/main 的 check --fast 紅 → main 紅列（證據含失敗段 check_fast）、exit 0" "[ $RC6 -eq 0 ] && grep -E '^main 紅｜main｜origin/main@[0-9a-f]{4,}：check_fast｜開修 main 的任務單排最前$' $FWTMP/zp_6.txt"
check "T-110 例6：--no-main 不印；暫存 worktree 已移除（git worktree list 只剩一個）" "! grep -q 'main 紅' $FWTMP/zp_6b.txt && [ \$(g worktree list | wc -l) -eq 1 ] && ! ls -d \"\${TMPDIR:-/tmp}\"/fly-patrol-* 2>/dev/null | grep -q ."
mkdir -p .flywheel/t110; sed -e '/^        subprocess.run(\["git", "worktree", "remove"/d' -e '/^        subprocess.run(\["git", "worktree", "prune"\]/d' .flywheel/bin/flywheel.py > .flywheel/t110/m6.py
check "T-110 例6 有牙齒：不移除暫存 worktree → git worktree list 多出一個" "! cmp -s .flywheel/bin/flywheel.py .flywheel/t110/m6.py && { python3 .flywheel/t110/m6.py patrol > /dev/null 2>&1; true; } && [ \$(g worktree list | wc -l) -gt 1 ]"
g worktree prune; rm -rf .flywheel/t110
# 例7：某一類偵測丟例外 → 印偵測失敗、其他類照印、exit 0
b110 claude/T-008-a 6; t110 T-008 進行中 claude/T-008-a; t110 T-009 待收 —; g add -A; g commit -q -m t89
python3 "$F110/boom.py" .flywheel/bin/flywheel.py patrol_stuck > $FWTMP/zp_7.txt 2>&1; RC7=$?
check "T-110 例7：卡住偵測丟例外 → 「卡住：偵測失敗（…）」、待收照印、exit 0、沒有 Traceback" "[ $RC7 -eq 0 ] && grep -qE '^卡住：偵測失敗（.*測試注入）$' $FWTMP/zp_7.txt && grep -qE '^待收｜T-009｜' $FWTMP/zp_7.txt && ! grep -q '^卡住｜' $FWTMP/zp_7.txt && ! grep -q 'Traceback' $FWTMP/zp_7.txt && ! grep -qx '沒有停點' $FWTMP/zp_7.txt"
python3 "$F110/boom.py" .flywheel/bin/flywheel.py patrol_ready > $FWTMP/zp_7b.txt 2>&1; RC7B=$?
check "T-110 例7：待收偵測丟例外 → 卡住照印、exit 0" "[ $RC7B -eq 0 ] && grep -q '^待收：偵測失敗' $FWTMP/zp_7b.txt && grep -q '^卡住｜T-008｜' $FWTMP/zp_7b.txt"
fly patrol --bogus > $FWTMP/zp_7c.txt 2>&1; RC7C=$?
check "T-110 R5：參數錯誤 → exit 2" "[ $RC7C -eq 2 ]"
rm -f .flywheel/state/tasks/T-00[89].md; g add -A; g commit -q -m clean
# R4：超過 40 行 → 每類只印最舊的幾件，最後一行「還有 N 件」
for i in $(seq 10 59); do t110 "T-0$i" 待收 —; done; g add -A; g commit -q -m many
fly patrol --no-main > $FWTMP/zp_8.txt 2>&1; fly patrol --no-main --all > $FWTMP/zp_8b.txt 2>&1
check "T-110 R4：50 件待收 → 共 40 行，最後一行「還有 11 件，\`fly patrol --all\` 看全部」；--all 印 50 行" "[ \$(wc -l < $FWTMP/zp_8.txt) -eq 40 ] && [ \"\$(tail -1 $FWTMP/zp_8.txt)\" = '還有 11 件，\`fly patrol --all\` 看全部' ] && [ \$(wc -l < $FWTMP/zp_8b.txt) -eq 50 ]"
rm -f .flywheel/state/tasks/T-0*.md; g add -A; g commit -q -m clean
# R3：watchdog-prompt 先跑 patrol
fly watchdog-prompt > $FWTMP/zp_9.txt 2>&1
check "T-110 R3：watchdog-prompt 第 1 步跑 patrol、「沒有停點」就結束；lead 在就送整段 patrol 輸出；照每列建議動作處理" "grep -qF '1. \`git fetch\`，讀 STATE「並行 session」，跑 \`python3 .flywheel/bin/flywheel.py patrol\`' $FWTMP/zp_9.txt && grep -qF '印「沒有停點」' $FWTMP/zp_9.txt && grep -qF '送出 patrol 輸出整段' $FWTMP/zp_9.txt && grep -qF '照 patrol 每列的建議動作處理' $FWTMP/zp_9.txt && grep -qF 'patrol --apply' $FWTMP/zp_9.txt && grep -qF '「要 lead 縮範圍」「等使用者」：不動手，只寫進推播' $FWTMP/zp_9.txt"
check "T-110 VERSION 至少 0.9.65" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,65))\""
cd "$SRC/.."; rm -rf "$D110" "$O110"
