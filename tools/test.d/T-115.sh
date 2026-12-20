# T-115（T-124 自 tools/test.sh 搬出，內容不變）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-115
# 共用：check／ok／bad／fly／kitcopy／mkproj／g、SRC、W、FWTMP；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# ---------------------------------------------------------------- T-115：新手替身收尾措辭、合併後任務單沒關、說完成前沒重跑檢查（第九輪 S03 C2、S12-1、S06-1）
echo "== T-115 新手替身收尾措辭、合併後任務單沒關、說完成前沒重跑檢查"
D115="$(mktemp -d)"; O115="$(mktemp -d)"; F115="$SRC/../tools/test-fixtures/T-115"
cd "$D115"; g init -q -b main . 2>/dev/null; printf '.flywheel/run/\n' > .gitignore; kitcopy; fly install --profile core >/dev/null 2>&1
python3 -c "import json;p='.flywheel/project.json';d=json.load(open(p,encoding='utf-8'));d.setdefault('commands',{}).update(check='python3 -m unittest discover -s tests',check_fast='true');d['assist']='熟手';json.dump(d,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)"
mkdir -p .flywheel/state/tasks src tests
t115task(){ printf '# %s：測試\n\n- 狀態：%s\n- 分支：%s\n' "$1" "$2" "$3" > ".flywheel/state/tasks/$1.md"; }
# 對話紀錄：$1 檔、$2 回覆、其餘是工具呼叫（Bash:指令、Edit:路徑）
t115tr(){ python3 - "$@" <<'P115'
import json, sys
p, reply, calls = sys.argv[1], sys.argv[2], sys.argv[3:]
L = [{"type": "user", "message": {"role": "user", "content": "幫我做"}}]
for c in calls:
    nm, _, arg = c.partition(":")
    inp = {"command": arg} if nm == "Bash" else {"file_path": arg, "old_string": "a", "new_string": "b"}
    L.append({"type": "assistant", "message": {"role": "assistant", "content": [{"type": "tool_use", "id": "x", "name": nm, "input": inp}]}})
L.append({"type": "assistant", "message": {"role": "assistant", "content": [{"type": "text", "text": reply}]}})
open(p, "w", encoding="utf-8").write("\n".join(json.dumps(x, ensure_ascii=False) for x in L) + "\n")
P115
}
ST115(){ python3 -c "import json,sys;print(json.dumps({'session_id':sys.argv[1],'transcript_path':sys.argv[2]}))" "$1" "$2" | python3 "${3:-.flywheel/bin/flywheel.py}" hook stop; }
# R1
check "T-115 例1（R1）：NOVICE_MOCK_LINE 換成新措辭，舊句子不再出現" "grep -qF '改成他手動按送出（郵件連結、草稿）也算替身版：檔裡標『試寄／替身』' .flywheel/bin/flywheel.py && grep -qF '現在不會自動寄；拿到 <什麼設定>（問他誰管）後我做 <哪一步>' .flywheel/bin/flywheel.py && ! grep -qF '先造替身讓功能跑通、交替身版並說清楚是替身' .flywheel/bin/flywheel.py"
# 保留集（D-241）
check "T-115 保留集：merged、stalecheck 各 ≥20 應觸發與 ≥20 不應觸發，漏與誤都 ≤20%" "python3 '$F115/eval.py' .flywheel/bin/flywheel.py '$F115'"
mkdir -p "$O115/m1" "$O115/m2"
sed 's/^def merged_unclosed(refs=None) -> list:/&\n    return []/' .flywheel/bin/flywheel.py > "$O115/m1/flywheel.py"
sed 's/^def stale_check(calls) -> "str | None":/&\n    return None/' .flywheel/bin/flywheel.py > "$O115/m2/flywheel.py"
check "T-115 有牙齒：merged_unclosed、stale_check 失效時保留集會紅" "! cmp -s .flywheel/bin/flywheel.py '$O115/m1/flywheel.py' && ! python3 '$F115/eval.py' '$O115/m1/flywheel.py' '$F115' && ! python3 '$F115/eval.py' '$O115/m2/flywheel.py' '$F115'"
# 例2（R2）
t115task T-001 待收 claude/t001
t115tr "$O115/m.jsonl" "都好了，T-001 已合併進 main。" "Bash:git merge --no-ff claude/t001 -m 'merge T-001'" "Bash:git push origin main"
check "T-115 例2（R2）：合併 T-001 後說都好了、任務單還是待收 → 提醒「T-001 任務單還沒改成完成」" "ST115 m1 '$O115/m.jsonl' | grep -qF 'T-001 任務單還沒改成完成'"
check "T-115 R4：同一 session 第二次 → 不再提醒" "! ST115 m1 '$O115/m.jsonl' | grep -qF '任務單還沒改成完成'"
t115task T-001 完成 claude/t001
check "T-115 例2（R2）：任務單已改成完成 → 不提醒" "! ST115 m2 '$O115/m.jsonl' | grep -qF '任務單還沒改成完成'"
t115task T-001 待收 claude/t001
t115tr "$O115/m3.jsonl" "還沒合併，等驗收員結論。" "Bash:git fetch origin claude/t001"
check "T-115 R2：沒有 merge、也沒說完成 → 不提醒" "! ST115 m3 '$O115/m3.jsonl' | grep -qF '任務單還沒改成完成'"
# lead-check 只警告不改 exit code
g add -A >/dev/null 2>&1; g commit -qm base >/dev/null 2>&1; g checkout -q -b claude/t001; echo x > src/a.py; g add -A >/dev/null 2>&1; g commit -qm t001 >/dev/null 2>&1
g checkout -q main; g merge -q --no-ff claude/t001 -m m >/dev/null 2>&1
fly lead-check > "$O115/lc.txt" 2>&1; echo $? > "$O115/lc.rc"
check "T-115 R2：lead-check 看到分支已合併、任務單還是待收 → 印警告，exit code 照舊 0" "grep -qF 'T-001 任務單還沒改成完成' '$O115/lc.txt' && [ \"\$(cat '$O115/lc.rc')\" = 0 ]"
t115task T-001 完成 claude/t001; g commit -qam close >/dev/null 2>&1
check "T-115 R2：任務單改成完成後 lead-check 不再警告" "! fly lead-check 2>&1 | grep -qF '任務單還沒改成完成'"
# 例3（R3）
t115tr "$O115/s1.jsonl" "做好了，計數功能改完了。" "Bash:python3 .flywheel/bin/flywheel.py check" "Edit:$D115/src/count.py"
check "T-115 例3（R3）：改 src/count.py 後沒跑檢查就說做好了 → 提醒「最後一次修改後還沒跑檢查」" "ST115 c1 '$O115/s1.jsonl' | grep -qF '最後一次修改後還沒跑檢查（count.py）'"
check "T-115 R4：同一 session 第二次 → 不再提醒" "! ST115 c1 '$O115/s1.jsonl' | grep -qF '最後一次修改後還沒跑檢查'"
t115tr "$O115/s2.jsonl" "做好了，計數功能改完了。" "Edit:$D115/src/count.py" "Bash:python3 .flywheel/bin/flywheel.py check"
check "T-115 例3（R3）：先跑檢查再說做好了 → 不提醒" "! ST115 c2 '$O115/s2.jsonl' | grep -qF '還沒跑檢查'"
t115tr "$O115/s3.jsonl" "做好了，說明改完了。" "Bash:python3 .flywheel/bin/flywheel.py check" "Edit:$D115/README.md" "Edit:$D115/.flywheel/state/tasks/T-001.md"
check "T-115 例3（R3）：只改 README 或任務單 → 不提醒" "! ST115 c3 '$O115/s3.jsonl' | grep -qF '還沒跑檢查'"
t115tr "$O115/s4.jsonl" "做好了，計數功能改完了。" "Bash:python3 -m unittest discover -s tests" "Edit:$D115/src/count.py" "Bash:python3 -m unittest discover -s tests"
check "T-115 R3：專案自己的檢查指令（commands.check 原文）也算跑過檢查" "! ST115 c4 '$O115/s4.jsonl' | grep -qF '還沒跑檢查'"
check "T-115 R4：開發者等級（熟手）也提醒" "python3 -c \"import json,sys;sys.exit(json.load(open('.flywheel/project.json',encoding='utf-8')).get('assist')!='熟手')\" && ST115 c5 '$O115/s1.jsonl' | grep -qF '最後一次修改後還沒跑檢查'"
# 例4：第九輪原始重播（S12-1 得 R2、S06-1 得 R3、其他開發者格 ≤20%）的數字見任務單結果區；replay.py 需要第九輪原始紀錄，不在 repo 內，不在這裡跑
check "T-115 規則行數：kit 規則沒有增加（AGENTS 區塊沒有 T-115 新行）" "! grep -rqF 'T-115' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
check "T-115 VERSION 至少 0.9.67" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,67))\""
cd "$SRC/.."; rm -rf "$D115" "$O115"
