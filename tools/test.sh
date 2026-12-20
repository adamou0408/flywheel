#!/usr/bin/env bash
# fly 安裝／卸載情境測試
set -u
unset CLAUDE_CODE_SESSION_ID CLAUDE_CODE_REMOTE_SESSION_ID CLAUDECODE  # 在 Claude Code 裡跑時不讓真的 session id 影響測試（H-006 的警告）、不讓 CLAUDECODE 把 install 判成 claude（T-026）；需要時各測試自己帶
SRC="$(cd "$(dirname "$0")/.." && pwd)/.flywheel"
W="$(mktemp -d)/proj"
export FWTMP="$(mktemp -d)"  # 本次執行專用暫存區：多份 test.sh 同時跑不互相覆寫（KNOWHOW 12-19）
PASS=0; FAIL=0
ok()   { PASS=$((PASS+1)); echo "  PASS $1"; }
bad()  { FAIL=$((FAIL+1)); echo "  FAIL $1"; }
check(){ if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }
snap() { python3 - "$1" <<'P'  # 檔案雜湊與目錄清單；不用 sha256sum，macOS 也能跑
import hashlib, os, sys
for d, dirs, files in os.walk(sys.argv[1]):  # 不能先 sorted()，否則下一行的排除來不及生效
    dirs[:] = sorted(x for x in dirs if not (d == sys.argv[1] and x in (".flywheel", ".git")))
    print("D", os.path.relpath(d, sys.argv[1]))
    for f in sorted(files):
        p = os.path.join(d, f)
        print(hashlib.sha256(open(p, "rb").read()).hexdigest(), os.path.relpath(p, sys.argv[1]))
P
}
fly()   { python3 .flywheel/bin/flywheel.py "$@"; }
kitcopy(){ mkdir -p .flywheel/local/skills; cp -r "$SRC/kit" "$SRC/bin" "$SRC/README.md" .flywheel/; cp "$SRC/local/skills/README.md" .flywheel/local/skills/; }  # 只複製發行的部分，不帶 repo 自己的狀態
wp()    { (cd "$W" && (pwd -W 2>/dev/null || pwd)); }  # Windows 的 Python 看不懂 /tmp 形式的路徑

mkproj() { # 既有專案：有自己的規則、skill、hook、權限
  rm -rf "$W"; mkdir -p "$W/.claude/skills/tdd" "$W/.claude/skills/fly-oq" "$W/src"; cd "$W"
  printf '# 我們的規則\n\n- 用 tabs\n' > AGENTS.md
  printf '# CLAUDE\n\n專案說明，沒有引用其他檔案。\n' > CLAUDE.md
  printf -- '---\nname: tdd\ndescription: ours\n---\nours\n' > .claude/skills/tdd/SKILL.md
  printf -- '---\nname: fly-oq\ndescription: 剛好同名\n---\nmine\n' > .claude/skills/fly-oq/SKILL.md
  cat > .claude/settings.json <<'J'
{
  "hooks": {"PostToolUse": [{"matcher": "Edit", "hooks": [{"type": "command", "command": "echo mine"}]}]},
  "permissions": {"allow": ["Bash(npm test *)", "Bash(git status)"], "deny": ["Read(./secrets/**)"]},
  "model": "x"
}
J
  echo 'print("hi")' > src/app.py
  kitcopy
}

echo "== T1 既有專案：full 安裝後卸載，位元組完全還原"
mkproj; snap . > $FWTMP/before.txt
fly install --profile full --dry-run > $FWTMP/dry.txt; snap . > $FWTMP/afterdry.txt
check "dry-run 不寫入任何檔案" "diff -q $FWTMP/before.txt $FWTMP/afterdry.txt && [ ! -f .flywheel/manifest.json ]"
fly install --profile full > $FWTMP/inst.txt
check "回報同名衝突並跳過" "grep -q '衝突.*fly-oq' $FWTMP/inst.txt && grep -q mine .claude/skills/fly-oq/SKILL.md"
check "既有 skill 未被動到" "grep -q ours .claude/skills/tdd/SKILL.md"
check "AGENTS.md 保留原內容並加入區塊" "grep -q '用 tabs' AGENTS.md && grep -q 'flywheel:begin' AGENTS.md"
check "CLAUDE.md 加入 @AGENTS.md" "grep -q '@AGENTS.md' CLAUDE.md && grep -q '專案說明' CLAUDE.md"
check "16 個 skill 投影（fly-oq 衝突跳過，加上專案原有的 fly-oq 共 17 個）" "[ \$(ls -d .claude/skills/fly-* | wc -l) -eq 17 ] && [ \$(grep -l '^name: fly-' .claude/skills/fly-*/SKILL.md | wc -l) -eq 17 ]"
check "4 個 agent 且 skills 加前綴" "[ \$(ls .claude/agents/fly-*.md | wc -l) -eq 4 ] && grep -q '  - fly-build-loop' .claude/agents/fly-implementer.md"
check "agent 的 frontmatter 完整（結尾 --- 獨立一行）" "(for f in .claude/agents/fly-*.md; do [ \$(grep -c '^---\$' \$f) -eq 2 ] || exit 1; done) &&! grep -q -- '---.' .claude/agents/fly-implementer.md"
check "agent 不引用因衝突被跳過的 skill" "! grep -Eq '^  - (fly-)?oq\$' .claude/agents/fly-analyst.md .claude/agents/fly-architect.md && grep -q '  - fly-spec-writer' .claude/agents/fly-architect.md"
check "settings 保留既有 hook、權限、其他鍵" "python3 -c \"import json;c=json.load(open('.claude/settings.json'));assert c['model']=='x';assert any('echo mine' in json.dumps(g) for g in c['hooks']['PostToolUse']);assert 'Bash(npm test *)' in c['permissions']['allow'];assert 'Read(./secrets/**)' in c['permissions']['deny'];assert len(c['hooks']['PostToolUse'])==2;assert 'SessionStart' in c['hooks'];assert 'Edit(/.flywheel/project.json)' in c['permissions']['ask']\""
check "既有的權限規則不重複加入" "[ \$(grep -c 'Bash(git status)\"' .claude/settings.json) -eq 1 ]"
check "狀態檔已建立" "[ -f .flywheel/state/STATE.md ] && [ -f .flywheel/state/LEDGER.md ] && [ -f .flywheel/state/tasks/_TEMPLATE.md ] && [ -f .flywheel/project.json ]"
fly install > $FWTMP/again.txt
check "重複安裝沒有變更（冪等）" "grep -q '沒有需要變更' $FWTMP/again.txt || ! grep -Eq '新增|修改|更新' $FWTMP/again.txt"
fly doctor > $FWTMP/doc.txt; check "doctor 沒有 ✗" "! grep -q '✗' $FWTMP/doc.txt"
fly uninstall > $FWTMP/un.txt; snap . > $FWTMP/after.txt
check "卸載後與安裝前位元組相同" "diff $FWTMP/before.txt $FWTMP/after.txt"
check "卸載後 .flywheel 與狀態檔保留" "[ -f .flywheel/state/STATE.md ] && [ ! -f .flywheel/manifest.json ]"

echo "== T2 安裝後使用者改過共用檔案：只移除 fly 的部分"
mkproj; fly install --profile core >/dev/null
printf '\n## 我後來加的\n- 新規則\n' >> AGENTS.md
python3 - <<'P'
import json;p='.claude/settings.json';c=json.load(open(p));c['permissions']['allow'].append('Bash(cargo test *)');c['env']={'A':'1'};json.dump(c,open(p,'w'),indent=2)
P
echo "# 我改過" >> .claude/skills/fly-brief/SKILL.md
fly uninstall > $FWTMP/un2.txt
check "AGENTS.md 保留使用者後加的內容、移除區塊" "grep -q '新規則' AGENTS.md && grep -q '用 tabs' AGENTS.md && ! grep -q 'flywheel:begin' AGENTS.md"
check "settings 保留使用者後加的、移除 fly 的" "python3 -c \"import json;c=json.load(open('.claude/settings.json'));a=c['permissions']['allow'];assert 'Bash(cargo test *)' in a and 'Bash(npm test *)' in a and 'Bash(git status)' in a;assert not any('flywheel.py' in x for x in a);assert 'ask' not in c['permissions'];assert c['env']=={'A':'1'};assert 'SessionStart' not in c['hooks'];assert len(c['hooks']['PostToolUse'])==1\""
check "被改過的投影保留並回報" "[ -f .claude/skills/fly-brief/SKILL.md ] && grep -q '保留.*fly-brief' $FWTMP/un2.txt"
check "未改過的投影已移除" "[ ! -d .claude/skills/fly-resume ]"

echo "== T3 空專案：安裝、卸載、purge 不留痕跡"
rm -rf "$W"; mkdir -p "$W"; cd "$W"; kitcopy
fly install >/dev/null
check "generic 目標：只建立 AGENTS.md" "[ -f AGENTS.md ] && [ ! -d .claude ] && [ ! -f CLAUDE.md ]"
fly install --target claude --profile core >/dev/null
check "claude 目標：core 有 8 個 skill、沒有 agent" "[ \$(ls -d .claude/skills/fly-* | wc -l) -eq 8 ] && [ ! -d .claude/agents ] && [ -f CLAUDE.md ]"
fly install --no-perms >/dev/null
check "--no-perms 移除之前加過的權限、保留 hook" "! grep -q 'permissions' .claude/settings.json && grep -q flywheel.py .claude/settings.json"
fly sync >/dev/null
check "sync 沿用安裝時的 --no-perms" "! grep -q 'permissions' .claude/settings.json"
fly install --profile bare >/dev/null
check "切到 bare：skill 投影全部移除" "[ ! -d .claude/skills ] && grep -q flywheel.py .claude/settings.json"
fly uninstall >/dev/null
check "卸載後只剩 .flywheel" "[ \"\$(ls -A)\" = '.flywheel' ]"
check "purge 沒加 --yes 會拒絕" "! python3 .flywheel/bin/flywheel.py uninstall --purge"
python3 .flywheel/bin/flywheel.py uninstall --purge --yes >/dev/null
check "purge 後目錄為空" "[ -z \"\$(ls -A)\" ]"

echo "== T4 檢查指令、hook、狀態、看板、下一步、local skill"
mkproj; check "next：未安裝時提示安裝" "python3 .flywheel/bin/flywheel.py next | grep -q '尚未安裝'"
check "規則區塊在 60 行以內且含唯一入口" "[ \$(wc -l < .flywheel/kit/agents-block.md) -le 60 ] && grep -q '唯一入口是對話' .flywheel/kit/agents-block.md && grep -q '不知所措' .flywheel/kit/agents-block.md"
fly install --profile core >/dev/null
check "next：未設定檢查指令時提示 onboard" "python3 .flywheel/bin/flywheel.py next | grep -q '1. 上手還沒開始：主動問使用者'"
check "check 未設定時回報無法執行（非 0）" "! python3 .flywheel/bin/flywheel.py check"
check "post-edit 未設定時不擋" "echo '{\"tool_input\":{\"file_path\":\"$(wp)/src/app.py\"}}' | python3 .flywheel/bin/flywheel.py hook post-edit"
python3 - <<'P'
import json;p='.flywheel/project.json';c=json.load(open(p));c['commands']['check_fast']='python3 -m py_compile src/app.py';c['commands']['check']='python3 src/app.py';c['paths']['source']=['src/*.py'];c['stage']='mid';json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)
P
check "check 通過" "python3 .flywheel/bin/flywheel.py check && python3 .flywheel/bin/flywheel.py check --fast"
check "post-edit：檢查通過時 exit 0" "echo '{\"tool_input\":{\"file_path\":\"$(wp)/src/app.py\"}}' | python3 .flywheel/bin/flywheel.py hook post-edit"
echo 'def broken(:' > src/app.py
echo "{\"tool_input\":{\"file_path\":\"$(wp)/src/app.py\"}}" | python3 .flywheel/bin/flywheel.py hook post-edit 2>$FWTMP/hookerr.txt; RC=$?
check "post-edit：檢查失敗時 exit 2 並回傳錯誤" "[ $RC -eq 2 ] && grep -Eq 'SyntaxError|快速檢查失敗' $FWTMP/hookerr.txt"
python3 - <<'P' > $FWTMP/tree.txt 2>&1  # 逾時要連孫程序一起結束：孫程序 4 秒後會寫檔，被結束就不會寫
import sys, time
sys.path.insert(0, ".flywheel/bin")
import flywheel as f
open("grand.py", "w").write("import time\ntime.sleep(4)\nopen('leak.txt', 'w').write('x')\n")
open("child.py", "w").write("import subprocess, sys, time\nsubprocess.Popen([sys.executable, 'grand.py'])\ntime.sleep(30)\n")
r = f.run_tree(f'"{sys.executable}" child.py', 1)
time.sleep(5)
import os
print("timeout" if r is None else "no-timeout", "leak" if os.path.exists("leak.txt") else "clean")
P
check "post-edit：逾時會結束整個程序樹" "grep -q 'timeout clean' $FWTMP/tree.txt"
check "post-edit：非原始碼路徑不觸發" "echo '{\"tool_input\":{\"file_path\":\"$(wp)/README.md\"}}' | python3 .flywheel/bin/flywheel.py hook post-edit"
cat >> .flywheel/state/OQ.md <<'O'
| OQ-001 | 主管能不能查整個部門？ | 業務 | H-001 R1 | 不能 | 王小明 | 2020-01-01 | open | |
| OQ-002 | 匯出格式？ | 業務 | H-001 | CSV | 王小明 | 2099-01-01 | open | |
O
printf -- '- 想要一個匯出按鈕\n' | python3 -c "import sys;sys.stdin.reconfigure(encoding='utf-8');p='.flywheel/state/INBOX.md';t=open(p,encoding='utf-8').read().replace('## 未分類\n\n- \n','## 未分類\n\n'+sys.stdin.read());open(p,'w',encoding='utf-8').write(t)"
sed -e 's/^# H-xxx：<名稱>/# H-001：自然語言查詢訂單/' -e 's/^- 成熟度：.*/- 成熟度：L2（說明文字）/' .flywheel/state/hypotheses/_TEMPLATE.md > .flywheel/state/hypotheses/H-001.md
sed -e 's/^# T-xxx：<任務名稱>/# T-001：權限過濾/' -e 's/^- 狀態：.*/- 狀態：完成/' .flywheel/state/tasks/_TEMPLATE.md > .flywheel/state/tasks/T-001.md
sed -e 's/^# T-xxx：<任務名稱>/# T-002：反問邏輯/' -e 's/^- 狀態：.*/- 狀態：進行中/' .flywheel/state/tasks/_TEMPLATE.md > .flywheel/state/tasks/T-002.md
echo "| $(date +%F) | T-001 | implementer | full | standard | 地端 | S | 1 | 2 | 0 | 測試 3 個 | |" >> .flywheel/state/LEDGER.md  # 用今天：成本只算最近 30 天
fly status > $FWTMP/st.txt; cat $FWTMP/st.txt | sed 's/^/    /'
check "status 正確統計" "grep -q 'open 2（逾期 1）' $FWTMP/st.txt && grep -q 'INBOX 未分類：1' $FWTMP/st.txt && grep -q 'L2×1' $FWTMP/st.txt && grep -q '完成 1' $FWTMP/st.txt && grep -q '退回 1 次（還沒有前 30 天可以比）｜問使用者 2 次（還沒有前 30 天可以比）' $FWTMP/st.txt && grep -q '階段 mid' $FWTMP/st.txt"
fly hook session-start < /dev/null > $FWTMP/ss.txt
check "session-start 列出未結 OQ（逾期的 OQ-001 在前，T-029 起未逾期的 OQ-002 也列）與 INBOX" "grep -A1 '未結 OQ' $FWTMP/ss.txt | tail -1 | grep -q -- '^- OQ-001：' && grep -q -- '^- OQ-002：' $FWTMP/ss.txt && grep -q 'INBOX 有 1 項' $FWTMP/ss.txt"
fly next > $FWTMP/nx.txt; cat $FWTMP/nx.txt | sed 's/^/    /'
check "next：上手練習未完成時先提示 onboard" "grep -q '1. 上手練習還有 7 項' $FWTMP/nx.txt"
check "next：逾期問題與 INBOX 排在前三項" "grep -q 'OQ-001' $FWTMP/nx.txt && grep -q '整理 INBOX' $FWTMP/nx.txt && grep -q '另有' $FWTMP/nx.txt"
sed -i.bak 's/^- \[ \]/- [x]/' .flywheel/state/ONBOARDING.md && rm .flywheel/state/ONBOARDING.md.bak  # GNU 與 BSD sed 都接受
fly next > $FWTMP/nx2.txt
check "next：練習做完後不再提示上手" "! grep -q '上手' $FWTMP/nx2.txt && grep -q '1. 1 個問題逾期' $FWTMP/nx2.txt"
check "session-start 含建議的下一步" "python3 .flywheel/bin/flywheel.py hook session-start < /dev/null | grep -q '建議的下一步'"

echo "== T4b 換線（H-001）"
mkt() { python3 - "$@" <<'P'  # 假的對話紀錄：參數為每則回覆的用量；c 代表壓縮分界、g 代表不認得的格式
import json, sys
with open(sys.argv[1], "w", encoding="utf-8") as f:
    for a in sys.argv[2:]:
        if a == "c":
            print(json.dumps({"type": "system", "subtype": "compact_boundary"}), file=f)
        elif a == "g":
            print("x" * 400, file=f)
        else:
            print(json.dumps({"type": "user", "message": {"role": "user", "content": "hi"}}), file=f)
            print(json.dumps({"type": "assistant", "isSidechain": False, "message": {"usage": {
                "input_tokens": 2, "cache_read_input_tokens": int(a) - 2, "cache_creation_input_tokens": 0}}}), file=f)
P
}
stop() { printf '{"transcript_path":"%s/%s","session_id":"%s"%s}' "$(wp)" "$1" "$2" "${3:-}" | python3 .flywheel/bin/flywheel.py hook stop; }
upct() { python3 -c "import json;print(json.load(open('.flywheel/run/usage.json'))['percent'])"; }
mkt t1.jsonl 50000 120000
check "stop：60% 時無輸出，用量記成 60" "[ -z \"\$(stop t1.jsonl s1)\" ] && [ \"\$(upct)\" = 60 ]"
mkt t2.jsonl 120000 144000
stop t2.jsonl s2 > $FWTMP/stop72.txt; RC=$?
check "R5-例1：用量 72% 時 stop 不擋、無輸出，只記用量" "[ $RC -eq 0 ] && [ ! -s $FWTMP/stop72.txt ] && [ \"\$(upct)\" = 72 ]"
check "stop：stop_hook_active 時也無輸出" "[ -z \"\$(stop t2.jsonl s3 ',\"stop_hook_active\":true')\" ]"
mkt t3.jsonl 150000 c
check "stop：壓縮後還沒有回覆時用分界之後估算、無輸出" "[ -z \"\$(stop t3.jsonl s4)\" ] && [ \"\$(upct)\" = 0 ]"
mkt t4.jsonl g g
check "stop：認不得格式時不報錯" "stop t4.jsonl s5 >/dev/null && echo '{}' | python3 .flywheel/bin/flywheel.py hook stop && echo oops | python3 .flywheel/bin/flywheel.py hook stop"
python3 - <<'P'  # 怪格式：非 dict 的 JSON、字串 token；以及 80% 的回覆內文提到 compact_boundary
import json
with open("t5.jsonl", "w", encoding="utf-8") as f:
    print(json.dumps(["usage"]), file=f)
    print(json.dumps({"type": "assistant", "message": {"usage": {"input_tokens": "999999"}}}), file=f)
    print(json.dumps({"type": "assistant", "message": {"usage": "x"}}), file=f)
with open("t6.jsonl", "w", encoding="utf-8") as f:
    print(json.dumps({"type": "user", "message": {"content": "compact_boundary 是什麼？"}}), file=f)
    print(json.dumps({"type": "assistant", "message": {"content": [{"text": "compact_boundary 是壓縮分界"}],
          "usage": {"input_tokens": 160000}}}), file=f)
P
check "stop：非 dict 與字串 token 不崩潰、無輸出" "[ -z \"\$(stop t5.jsonl s7)\" ]"
check "stop：內文提到 compact_boundary 不影響估算（80%）" "[ -z \"\$(stop t6.jsonl s8)\" ] && [ \"\$(upct)\" = 80 ]"
python3 - <<'P'  # 5 MB 紀錄檔：只讀尾端，要在 1 秒內結束
import json, subprocess, sys, time
with open("big.jsonl", "w", encoding="utf-8") as f:
    line = json.dumps({"type": "user", "message": {"content": "x" * 1000}})
    for _ in range(5000):
        print(line, file=f)
    print(json.dumps({"type": "assistant", "message": {"usage": {"input_tokens": 1000}}}), file=f)
inp = json.dumps({"transcript_path": "big.jsonl", "session_id": "big"})
t = time.time()
subprocess.run([sys.executable, ".flywheel/bin/flywheel.py", "hook", "stop"], input=inp.encode(), check=True)
open("big.txt", "w").write("fast" if time.time() - t < 1 else "slow")
P
check "stop：5 MB 紀錄檔 1 秒內結束" "grep -q fast big.txt"
cp .flywheel/project.json pj.bak
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p));c['budget']['context_tokens']='abc';json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)"
check "stop：budget 值不合法時用預設值" "[ -z \"\$(stop t6.jsonl s10)\" ] && [ \"\$(upct)\" = 80 ]"
cp pj.bak .flywheel/project.json
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p));c['budget']['switch_at']=0.1;json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)"
check "stop：budget.switch_at 不再使用（設 0.1 也不擋）" "[ -z \"\$(stop t2.jsonl s11)\" ]"
cp pj.bak .flywheel/project.json
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p));c['budget']['context_tokens']=1000000;json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)"
check "stop：依 budget.context_tokens 計算" "[ -z \"\$(stop t2.jsonl s6)\" ] && [ \"\$(upct)\" = 14 ]"
check "status：顯示上次估算的用量" "python3 .flywheel/bin/flywheel.py status | grep -q '對話用量約 14%'"
check "run/ 有自己的 .gitignore" "grep -qx '[*]' .flywheel/run/.gitignore"
check "pre-compact：摘要指示保留 STATE 與換線待接" "echo '{}' | python3 .flywheel/bin/flywheel.py hook pre-compact | grep -q '換線待接'"
cs() { printf '{"source":"%s","transcript_path":"%s/%s","session_id":"cs"}' "$1" "$(wp)" "$2" | python3 .flywheel/bin/flywheel.py hook session-start 2>&1; }
SWM="這段對話已壓縮 3 次。做完手上這一步後依 fly-switch 交接並換線。"
mkt tc3.jsonl 1000 c 1000 c 1000 c 1000
mkt tc5.jsonl 1000 c 1000 c 1000 c 1000 c 1000 c 1000
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p));c['budget'].pop('switch_after_compacts',None);json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)"
check "R7-例1：預設（未設 switch_after_compacts）壓縮幾次都不提醒換線" "! cs compact tc3.jsonl | grep -q 'fly-switch 交接並換線' && ! cs compact tc5.jsonl | grep -q 'fly-switch 交接並換線'"
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p));c['budget']['switch_after_compacts']=0;json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)"
check "R7：switch_after_compacts 設 0 不提醒換線" "! cs compact tc5.jsonl | grep -q 'fly-switch 交接並換線'"
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p));c['budget']['switch_after_compacts']=3;json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)"
mkt tc1.jsonl 1000 c; cs compact tc1.jsonl > $FWTMP/cs1.txt; RC=$?
check "R5-例2：第 1 次壓縮不提醒「沒有及時觸發」，也不提醒換線" "[ $RC -eq 0 ] && grep -q 'fly 現況' $FWTMP/cs1.txt && ! grep -q '沒有及時觸發' $FWTMP/cs1.txt && ! grep -q 'fly-switch 交接並換線' $FWTMP/cs1.txt"
mkt tc2.jsonl 1000 c 1000 c
check "R6-例2：第 2 次壓縮不提醒換線" "! cs compact tc2.jsonl | grep -q 'fly-switch 交接並換線'"
cs compact tc3.jsonl > $FWTMP/cs3.txt
check "R7-例2／R6-例1：設 3 時第 3 次壓縮，第一行（標籤之後）提醒換線" "[ \"\$(sed -n 2p $FWTMP/cs3.txt)\" = \"\$SWM\" ]"
check "R6：提醒不超過 80 字" "python3 -c \"import sys;assert len(sys.argv[1])<=80\" \"\$SWM\""
check "R6：source 不是 compact 時不提醒" "! cs resume tc3.jsonl | grep -q 'fly-switch 交接並換線'"
cs compact nofile.jsonl > $FWTMP/cs0.txt; RC=$?
check "R6：讀不到紀錄檔時當 0 次、不報錯" "[ $RC -eq 0 ] && grep -q 'fly 現況' $FWTMP/cs0.txt && ! grep -q 'fly-switch 交接並換線' $FWTMP/cs0.txt && ! grep -q Traceback $FWTMP/cs0.txt"
for i in 1 2 3; do cat t6.jsonl; done > tc6.jsonl
check "R6：內文提到 compact_boundary 不算壓縮" "! cs compact tc6.jsonl | grep -q 'fly-switch 交接並換線'"
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p));c['budget']['switch_after_compacts']=2;json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)"
check "R6：依 budget.switch_after_compacts 計算（設 2 時第 2 次就提醒）" "cs compact tc2.jsonl | sed -n 2p | grep -q '已壓縮 2 次'"
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p));c['budget']['switch_after_compacts']='x';json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)"
check "R7-例4：switch_after_compacts 是字串時當 0，不提醒" "! cs compact tc3.jsonl | grep -q 'fly-switch 交接並換線'"
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p));c['budget']['switch_after_compacts']=-1;json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)"
check "R7-例4：switch_after_compacts 是負數時當 0，不提醒" "! cs compact tc3.jsonl | grep -q 'fly-switch 交接並換線'"
check "R7：範本 switch_after_compacts 預設 0" "python3 -c \"import json;assert json.load(open('$SRC/kit/templates/project.json'))['budget']['switch_after_compacts']==0\""
check "R7-例3：switch skill 寫明預設不提醒、設 N 才提醒、說換線隨時可換" "grep -q '預設不提醒' '$SRC/kit/skills/switch/SKILL.md' && grep -q '設 N' '$SRC/kit/skills/switch/SKILL.md' && grep -q '說「換線」隨時可換' '$SRC/kit/skills/switch/SKILL.md' && grep -q 'H-001 R2、R6、R7' '$SRC/kit/skills/switch/SKILL.md'"
cp pj.bak .flywheel/project.json; rm -f pj.bak
check "session-start：壓縮後接著做時保留用量紀錄" "[ -f .flywheel/run/usage.json ] && python3 .flywheel/bin/flywheel.py status | grep -q '對話用量約'"
echo '{"source":"startup","session_id":"new1"}' | python3 .flywheel/bin/flywheel.py hook session-start > $FWTMP/ss_new.txt
check "session-start：新對話清掉上一段對話的用量（F-018）" "[ ! -f .flywheel/run/usage.json ] && ! grep -q '對話用量約' $FWTMP/ss_new.txt && ! python3 .flywheel/bin/flywheel.py status | grep -q '對話用量約'"
check "session-start：換線待接為（無）時不顯示" "! python3 .flywheel/bin/flywheel.py hook session-start < /dev/null | grep -q '先處理這一節'"
python3 - <<'P'
p = ".flywheel/state/STATE.md"
t = open(p, encoding="utf-8").read().replace("## 換線待接\n\n（無）", "## 換線待接\n\n- 第一句：匯出要 CSV 還是 Excel？")
open(p, "w", encoding="utf-8").write(t)
P
check "session-start：換線待接放在最前面" "python3 .flywheel/bin/flywheel.py hook session-start < /dev/null | head -3 | grep -q '第一句：匯出要 CSV 還是 Excel'"
check "settings 含 Stop、PreCompact、PermissionRequest hook" "python3 -c \"import json;c=json.load(open('.claude/settings.json'));assert 'Stop' in c['hooks'] and 'PreCompact' in c['hooks'] and 'PermissionRequest' in c['hooks']\""
fly install --profile core --no-hooks >/dev/null
check "--no-hooks 移除 Stop、PreCompact、PermissionRequest hook" "python3 -c \"import json;h=json.load(open('.claude/settings.json')).get('hooks',{});assert 'Stop' not in h and 'PreCompact' not in h and 'SessionStart' not in h and 'PermissionRequest' not in h\""
fly install --profile core >/dev/null
fly board >/dev/null
check "board 產生 mermaid 與表格" "grep -q 'flowchart LR' .flywheel/state/BOARD.md && grep -q 'H001\[\"H-001' .flywheel/state/BOARD.md && grep -q 'T-002：反問邏輯 | 進行中' .flywheel/state/BOARD.md && grep -q '| OQ-001 .* 是 |' .flywheel/state/BOARD.md"
check "board：成熟度帶說明的假設卡仍歸入對應泳道" "python3 -c \"import re;t=open('.flywheel/state/BOARD.md',encoding='utf-8').read();m=re.search(r'subgraph L2.*?\\n  end',t,re.S);assert m and 'H001' in m.group(0)\""
check "status：需求成熟度只依等級計數，不含說明" "grep '需求成熟度' $FWTMP/st.txt | grep -q 'L2×1' && ! grep '需求成熟度' $FWTMP/st.txt | grep -q '說明文字'"
check "board：完成的任務不列在表格，收成一行編號" "! grep -q '| T-001：權限過濾' .flywheel/state/BOARD.md && grep -q '已完成 1 張：T-001' .flywheel/state/BOARD.md"
sed -i 's/^- 狀態：.*/- 狀態：完成/' .flywheel/state/tasks/T-002.md; fly board >/dev/null
check "board：全部完成時寫目前沒有進行中的任務" "grep -q '目前沒有進行中的任務' .flywheel/state/BOARD.md && grep -q '已完成 2 張：T-001、T-002' .flywheel/state/BOARD.md"
sed -i 's/^- 狀態：.*/- 狀態：進行中/' .flywheel/state/tasks/T-002.md
fly gc >/dev/null
check "gc 歸檔完成的任務" "[ -f .flywheel/state/tasks/archive/T-001.md ] && [ -f .flywheel/state/tasks/T-002.md ]"
mkdir -p .flywheel/local/skills/release-note
printf -- '---\nname: release-note\ndescription: 我們的發版說明寫法\n---\n# release-note\n' > .flywheel/local/skills/release-note/SKILL.md
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p));c['disabled']=['brief'];json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)"
fly sync >/dev/null
check "local skill 以 flyl- 前綴投影" "grep -q '^name: flyl-release-note' .claude/skills/flyl-release-note/SKILL.md"
check "disabled 的 skill 被移除" "[ ! -d .claude/skills/fly-brief ] && [ -d .claude/skills/fly-resume ]"
check "安裝不覆蓋既有的狀態檔與設定" "grep -q 'OQ-001' .flywheel/state/OQ.md && grep -q py_compile .flywheel/project.json"

echo "== T4c 紀錄長期好用（H-003）"
mkproj; fly install --profile core >/dev/null
seed() { python3 - "$@" <<'P'  # 依今天往回推的日期寫入帳本、決策、失敗紀錄；第一個參數選情境
import datetime as dt, sys
S = ".flywheel/state/"
day = lambda n: (dt.date.today() - dt.timedelta(days=n)).isoformat()
def add(name, rows):  # 接在第一個表格的最後一列之後（RETRO 的失敗紀錄表後面還有別的段落）
    lines = open(S + name, encoding="utf-8").read().split("\n")
    at = next(i for i, l in enumerate(lines) if l.startswith("|"))
    while at + 1 < len(lines) and lines[at + 1].startswith("|"):
        at += 1
    lines[at + 1:at + 1] = rows
    open(S + name, "w", encoding="utf-8", newline="").write("\n".join(lines))
def led(n, back, asks=0):
    return f"| {day(n)} | T-{n:03d} | implementer | full | standard | 地端 | S | {back} | {asks} | 0 | x | |"
if sys.argv[1] == "year":      # 用了一年：最近 30 天退回 3、前 30 天 7、更早 9
    add("LEDGER.md", [led(5, 3, 1), led(40, 7, 2), led(400, 9, 4)])
elif sys.argv[1] == "young":   # 剛裝 20 天
    add("LEDGER.md", [led(20, 3, 1)])
elif sys.argv[1] == "decide":
    add("DECISIONS.md", ["| D-001 | 2026-03-01 | A | 預設不放行 git push | 保守 | 使用者 | 是 | — | — |",
                         "| D-002 | 2028-03-01 | A | 放行 git push | 嫌煩 | 使用者 | 是 | D-001 | — |",
                         "| D-003 | 2028-04-01 | B | 測試用 pytest | 慣例 | agent | 是 | — | — |"])
elif sys.argv[1] == "fail":    # F-007 一年多沒再發生；F-009 一年多前發生、上個月又發生（F-020）
    add("RETRO.md", [f"| F-007 | {day(400)} | 漏改範本 | 設計 | 改 skill |",
                     f"| F-009 | {day(400)} | 逾時沒結束孫程序 | 開發 | 改程式 |",
                     f"| F-020 | {day(30)} | 再發生：F-009 又逾時 | 開發 | 改程式 |"])
    import os
    os.makedirs(".flywheel/local/skills/mine", exist_ok=True)
    open(".flywheel/local/skills/mine/SKILL.md", "w", encoding="utf-8").write(
        "---\nname: mine\ndescription: x\n---\n# mine\n\n- 規則甲\n\n## 規則來源\n\n- 規則甲：F-007\n- 規則乙：F-009\n")
elif sys.argv[1] == "big":     # 1000 筆決策、500 筆失敗、1000 列帳本
    add("DECISIONS.md", [f"| D-{i} | {day(i % 900)} | B | 決定 {i} | x | agent | 是 | {'D-%d' % (i - 1) if i % 3 == 0 else '—'} | — |" for i in range(100, 1100)])
    add("RETRO.md", [f"| F-{i} | {day(i)} | {'再發生：F-%d ' % (i - 7) if i % 5 == 0 else ''}x | x | x |" for i in range(100, 600)])
    add("LEDGER.md", [led(i % 700, 1, 1) for i in range(1, 1001)])
P
}
cp -r .flywheel/state $FWTMP/state0
seed year; fly status > $FWTMP/c1.txt; grep '成本' $FWTMP/c1.txt | sed 's/^/    /'
check "R2-例1：最近 30 天並和前 30 天比" "grep -q '退回 3 次（前 30 天 7 次）｜問使用者 1 次（前 30 天 2 次）' $FWTMP/c1.txt"
check "R2-例1：看不到全期累計（19 次）" "! grep '成本' $FWTMP/c1.txt | grep -q 19 && ! grep -q '已記錄' $FWTMP/c1.txt"
rm -rf .flywheel/state && cp -r $FWTMP/state0 .flywheel/state
seed young; fly status > $FWTMP/c2.txt
check "R2-例2：未滿 60 天顯示還沒有前 30 天可以比" "grep -q '退回 3 次（還沒有前 30 天可以比）' $FWTMP/c2.txt"
N=$(cat .flywheel/kit/skills/*/SKILL.md .flywheel/kit/agents-block.md | wc -l | tr -d ' ')
check "status 顯示 kit 規則行數（SKILL.md＋agents-block.md）" "grep -q \"kit 規則 $N 行\" $FWTMP/c2.txt"
rm -rf .flywheel/state && cp -r $FWTMP/state0 .flywheel/state
seed decide; seed fail; cp -r .flywheel/state $FWTMP/state1
fly decisions > $FWTMP/d.txt; cat $FWTMP/d.txt | sed 's/^/    /'
check "R4-例1：只列現行的決定" "grep -q '| D-002 |.*放行 git push' $FWTMP/d.txt && grep -q '| D-003 |' $FWTMP/d.txt && ! grep -q 'D-001' $FWTMP/d.txt && ! grep -q 'D-000' $FWTMP/d.txt"
check "R4-例1：最後一行寫被取代的筆數" "[ \"\$(tail -n 1 $FWTMP/d.txt)\" = '另有 1 筆已被取代，見 DECISIONS.md' ]"
fly rules > $FWTMP/r.txt; cat $FWTMP/r.txt | sed 's/^/    /'
check "R3-例2：12 個月沒再發生的失敗，規則列為刪除候選" "grep -q '| mine | 規則甲：F-007 | F-007 |' $FWTMP/r.txt && grep -q '點頭才刪' $FWTMP/r.txt"
check "R3-例3：上個月又發生的失敗（再發生：F-009），規則不列" "! grep -q 'F-009' $FWTMP/r.txt"
check "rules --months 24：沒有候選時印「沒有刪除候選」" "[ \"\$(python3 .flywheel/bin/flywheel.py rules --months 24)\" = '沒有刪除候選' ]"
check "rules --months 負數時失敗" "! python3 .flywheel/bin/flywheel.py rules --months -1"
fly status >/dev/null; fly board >/dev/null; rm -f .flywheel/state/BOARD.md
check "不做的事：狀態檔原有的每一行都還在（指令不寫入）" "diff -r $FWTMP/state1 .flywheel/state && grep -q 'D-001.*預設不放行 git push' .flywheel/state/DECISIONS.md"
seed big
python3 - > $FWTMP/perf.txt <<'P'
import subprocess, sys, time
for args in (["decisions"], ["rules"], ["status"]):
    t = time.time(); r = subprocess.run([sys.executable, ".flywheel/bin/flywheel.py", *args], capture_output=True)
    print(args[0], r.returncode, round(time.time() - t, 2))
P
cat $FWTMP/perf.txt | sed 's/^/    /'
check "1000 筆決策／500 筆失敗／1000 列帳本：三個指令各 1 秒內" "[ \$(awk '\$2==0 && \$3<1' $FWTMP/perf.txt | wc -l) -eq 3 ]"
check "規則區塊：照做前對照現況、過時標記；skill 改用 fly decisions／fly rules" "grep -q '照做前先對照現況' .flywheel/kit/agents-block.md && grep -q '〔已過時 YYYY-MM-DD〕' .flywheel/kit/skills/build-loop/SKILL.md && grep -q 'fly decisions' .flywheel/kit/skills/resume/SKILL.md && grep -q 'fly decisions' .flywheel/kit/skills/oq/SKILL.md && grep -q 'fly rules' .flywheel/kit/skills/retro/SKILL.md && grep -q '再發生：F-xxx' .flywheel/kit/templates/RETRO.md && grep -q '〔確認 YYYY-MM-DD〕' .flywheel/kit/templates/KNOWHOW.md"
rm -rf $FWTMP/state0 $FWTMP/state1

echo "== T4d 上手時的授權（H-002）"
mkproj; fly install --profile full >/dev/null
check "新安裝不預先放行 git 的寫入指令" "! grep -Eq 'Bash\(git (add|commit|switch|worktree) \*\)' .claude/settings.json"
check "fly 入口、唯讀 git、ask、deny 不變" "python3 -c \"import json;p=json.load(open('.claude/settings.json'))['permissions'];a=p['allow'];assert 'Bash(python3 .flywheel/bin/flywheel.py *)' in a and all('Bash(git %s *)' % c in a for c in ('status','diff','log','branch'));assert 'Bash(git push *)' in p['ask'] and 'Edit(/.flywheel/project.json)' in p['ask'];assert 'Read(./.env)' in p['deny'] and 'Bash(git push --force *)' in p['deny'] and 'Bash(git reset --hard *)' in p['deny']\""
check "新安裝的 project.json 有 autonomy 預設（T-060：H-011 範本只留 b_decisions、watchdog）" "python3 -c \"import json;assert json.load(open('.flywheel/project.json'))['autonomy']=={'b_decisions':True,'watchdog':False}\""
check "ONBOARDING 範本有練習 7" "grep -q '^- \[ \] 7 決定哪些事不用問，看設定被寫進專案' .flywheel/state/ONBOARDING.md"
python3 - <<'P'  # 模擬 0.7 以前的安裝：fly 加過 git add／commit
import json
s = json.load(open(".claude/settings.json")); m = json.load(open(".flywheel/manifest.json"))
for r in ("Bash(git add *)", "Bash(git commit *)"):
    s["permissions"]["allow"].append(r); m["settings_added"]["allow"].append(r)
json.dump(s, open(".claude/settings.json", "w"), indent=2); json.dump(m, open(".flywheel/manifest.json", "w"), indent=2)
P
fly sync >/dev/null
check "已安裝的專案：sync 不移除之前加過的規則" "grep -q 'Bash(git add \*)' .claude/settings.json && grep -q 'Bash(git commit \*)' .claude/settings.json"
fly status > $FWTMP/p0.txt
check "沒有確認紀錄時 status 不顯示確認次數" "! grep -q '近 7 天確認' $FWTMP/p0.txt"
OUT=$(echo '{"tool_name":"Bash","tool_input":{"command":"git push"}}' | python3 .flywheel/bin/flywheel.py hook permission 2>&1); RC=$?
check "hook permission：無輸出、exit 0" "[ $RC -eq 0 ] && [ -z \"$OUT\" ]"
check "hook permission：prompts.log 加一行 <ISO 時間>\\t<tool_name>" "python3 -c \"import re,sys;l=open('.flywheel/run/prompts.log',encoding='utf-8').read().splitlines();sys.exit(not (len(l)==1 and re.fullmatch(r'\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\tBash', l[0])))\""
check "run/ 不進 git" "grep -qx '\*' .flywheel/run/.gitignore"
OUT=$(echo 'not json' | python3 .flywheel/bin/flywheel.py hook permission 2>&1); RC=$?
check "hook permission：壞輸入也無輸出、exit 0" "[ $RC -eq 0 ] && [ -z \"$OUT\" ]"
mv .flywheel/run $FWTMP/run_bak; printf 'x' > .flywheel/run  # run 變成檔案，寫不進去
OUT=$(echo '{"tool_name":"Edit"}' | python3 .flywheel/bin/flywheel.py hook permission 2>&1); RC=$?
check "hook permission：寫不進紀錄也無輸出、exit 0" "[ $RC -eq 0 ] && [ -z \"$OUT\" ]"
rm .flywheel/run; mv $FWTMP/run_bak .flywheel/run
python3 - > $FWTMP/pt.txt <<'P'
import datetime as dt, subprocess, sys, time
with open(".flywheel/run/prompts.log", "a", encoding="utf-8") as f:  # 一筆 10 天前的，不算進近 7 天
    f.write((dt.datetime.now() - dt.timedelta(days=10)).isoformat(timespec="seconds") + "\tRead\n")
t = time.time()
subprocess.run([sys.executable, ".flywheel/bin/flywheel.py", "hook", "permission"], input=b'{"tool_name":"Write"}')
print(round(time.time() - t, 2))
P
check "hook permission 在 0.5 秒內結束" "awk '\$1<0.5' $FWTMP/pt.txt | grep -q ."
fly status > $FWTMP/p1.txt; grep '近 7 天確認' $FWTMP/p1.txt | sed 's/^/    /'
check "status 顯示近 7 天確認次數（不算 10 天前的、壞輸入記為 ?）" "grep -q '近 7 天確認 3 次' $FWTMP/p1.txt"
check "R3-例1：選項清單只有四個工具選項，沒有推送、.env、強制推送" "python3 -c \"import re,sys;t=open('.flywheel/kit/docs/permissions.md',encoding='utf-8').read();t=t[t.index('## 授權練習的選項'):t.index('規則的寫法')];rows=[l for l in t.splitlines() if l.startswith('| ')];sys.exit(not (sum('Bash(git ' in l for l in rows)==4 and not any(re.search(r'push|[.]env|force', l) for l in rows)))\""
check "練習 7：用編輯工具寫入、先提醒會改掉之前的設定、拒絕清單外的動作" "grep -q '用編輯工具直接改這兩個檔案，不經 \`fly\` 指令' .flywheel/kit/skills/onboard/SKILL.md && grep -q '這會改掉之前的設定，提交後全團隊生效' .flywheel/kit/skills/onboard/SKILL.md && grep -q '這是會影響到本機以外的動作，要放寬請你自己改設定' .flywheel/kit/skills/onboard/SKILL.md"
check "規則區塊：autonomy 為 true 的環節不先問" "grep -q '\`autonomy\` 為 true 的環節不先問' .flywheel/kit/agents-block.md"

echo "== T4e 下一步與成本不誤判（T-010，datagc 回報）"
mkproj; fly install --profile core >/dev/null
nl() { python3 -c "import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;sys.stdout.reconfigure(encoding='utf-8');print(chr(10).join(f.next_lines()))" > "$1"; }
cp -r .flywheel/state $FWTMP/state_e0
python3 - <<'P'  # 只勾第一項練習，檢查指令仍是空的
p = ".flywheel/state/ONBOARDING.md"
t = open(p, encoding="utf-8").read().replace("- [ ]", "- [x]", 1)
open(p, "w", encoding="utf-8", newline="").write(t)
P
nl $FWTMP/e1.txt
check "練習做過、檢查指令空的：提示設定檢查指令，不說上手還沒開始" "grep -q '檢查指令還沒設定' $FWTMP/e1.txt && ! grep -q '上手還沒開始' $FWTMP/e1.txt"
rm -rf .flywheel/state && cp -r $FWTMP/state_e0 .flywheel/state
nl $FWTMP/e2.txt
check "一項都沒勾、檢查指令空的：仍說上手還沒開始" "grep -q '上手還沒開始' $FWTMP/e2.txt && ! grep -q '檢查指令還沒設定' $FWTMP/e2.txt"
mkh() { sed -e "s/^# H-xxx：<名稱>/# $1：x/" -e "s/^- 成熟度：.*/- 成熟度：$2/" .flywheel/state/hypotheses/_TEMPLATE.md > ".flywheel/state/hypotheses/$1.md"; }
mkt() { mkdir -p "$(dirname ".flywheel/state/$1")"; sed -e "s/^# T-xxx：<任務名稱>/# $(basename "$1" .md)：x/" -e "s/^- 狀態：.*/- 狀態：$2/" -e "s/^- 追溯：.*/- 追溯：$3 R1/" .flywheel/state/tasks/_TEMPLATE.md > ".flywheel/state/$1"; }
mkh H-001 'L3（2026-12-06 寫好規格）'; mkh H-002 L3
mkt tasks/T-009.md 待辦 H-0021
nl $FWTMP/e3.txt
check "成熟度帶註記仍認得 L3；沒有任務追溯到它就提示拆成任務" "grep -q 'H-001 在 L3：說「把 H-001 拆成任務開始做」' $FWTMP/e3.txt && grep -q 'H-002 在 L3' $FWTMP/e3.txt"
mkt tasks/T-001.md 待辦 依H-001的
nl $FWTMP/e4.txt
check "L3 有任務還沒完成（追溯寫成「依H-001的」也認得）：不提示拆成任務，也不說都完成" "! grep -q 'H-001' $FWTMP/e4.txt"
rm .flywheel/state/tasks/T-001.md; mkt tasks/archive/T-001.md 完成 H-001
nl $FWTMP/e5.txt
check "L3 的任務都完成（含已歸檔）：提示改成 L4" "grep -q 'H-001 的任務都完成了：確認交付後，把假設卡的成熟度改成 L4' $FWTMP/e5.txt && ! grep -q 'H-001 在 L3' $FWTMP/e5.txt"
check "追溯 H-0021 不算 H-002 的任務" "grep -q 'H-002 在 L3：說「把 H-002 拆成任務開始做」' $FWTMP/e5.txt"
for i in 1 2 3 4 5; do echo "| $(date +%F) | retro 第 $i 輪 | lead | full | standard | 地端 | S | 1 | 2 | 0 | x | |" >> .flywheel/state/LEDGER.md; done
fly status > $FWTMP/e6.txt; nl $FWTMP/e7.txt
check "成本計入不是 T- 開頭的帳本列" "grep -q '退回 5 次（還沒有前 30 天可以比）｜問使用者 10 次' $FWTMP/e6.txt"
check "retro 提醒仍只算 T- 任務" "! grep -q '做 retro' $FWTMP/e7.txt"

echo "== T4g retro 從對話紀錄找證據（H-004）"
mkproj; fly install --profile core >/dev/null
mktr() { python3 - "$@" <<'P'  # 手工做的對話紀錄：第一個參數是情境，第二個是輸出資料夾
import json, os, sys
kind, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)
TS = "2026-06-01T00:00:00Z"
def rec(**k):
    k.setdefault("timestamp", TS)
    return k
H = rec(type="attachment", attachment={"type": "hook_success", "hookEvent": "SessionStart",
        "command": 'python3 "$CLAUDE_PROJECT_DIR/.flywheel/bin/flywheel.py" hook session-start', "content": "x"})
def U(t, **k): return rec(type="user", message={"role": "user", "content": t}, **k)
def R(t): return rec(type="user", message={"role": "user", "content": [{"type": "tool_result", "content": t}]})
def T(t, **k): return rec(type="assistant", message={"content": [{"type": "text", "text": t}]}, **k)
def C(name, **inp): return rec(type="assistant", message={"content": [{"type": "tool_use", "name": name, "input": inp}]})
WRAP = "mcp__ccd_turn__wrap_up"
def write(name, rows, junk=0):
    with open(os.path.join(out, name), "w", encoding="utf-8") as f:
        for _ in range(junk):
            print("這不是 JSON", file=f)
        for r in rows:
            print(json.dumps(r, ensure_ascii=False), file=f)
rows = [H]
if kind == "ask":       # 用例子問 6（5 個擋下的 wrap_up＋1 段以「對嗎？」結尾的文字）、其他 2（AskUserQuestion）；建議下一步不算
    for i in range(5):
        rows += [U("繼續"), C(WRAP, recap="r", ask=f"王小明問客戶 B 的訂單，應該拒絕，對嗎？{i}", blocked=True)]
    rows += [U("繼續"), T("主管可以看全部門，這樣對嗎？")]
    rows += [U("繼續"), C("AskUserQuestion", questions=[{"question": "要放哪個資料夾？"}])] * 2
    rows += [U("繼續"), T("做完了。要接著寫規格嗎？"), C(WRAP, recap="r", ask="要接著寫規格嗎？")]
    old = C(WRAP, recap="r", ask="舊的，對嗎？", blocked=True)
    old["timestamp"] = "2020-01-01T00:00:00Z"
    rows += [U("過去的問題", timestamp="2020-01-01T00:00:00Z"), old]
elif kind == "hook":    # aaaaaaaa 有 fly 的 SessionStart；bbbbbbbb 沒有（子代理的不算）
    write("aaaaaaaa-1.jsonl", [H, U("嗨"), T("好")])
    rows = [rec(type="attachment", isSidechain=True, attachment=H["attachment"]), U("嗨"), T("好")]
    write("bbbbbbbb-2.jsonl", rows)
    sys.exit(0)
elif kind == "cloudhook":  # 雲端版 command 只寫 command hook：輸出含「=== fly 現況」算有載入（dddddddd），沒有就不算（eeeeeeee）（F-024）
    CH = {"type": "hook_success", "hookEvent": "SessionStart", "command": "command hook"}
    write("dddddddd-1.jsonl", [rec(type="attachment", attachment=dict(CH, stdout="=== fly 現況（0.9）===\nx")), U("嗨"), T("好")])
    write("eeeeeeee-2.jsonl", [rec(type="attachment", attachment=dict(CH, stdout="別的 hook")), U("嗨"), T("好")])
    sys.exit(0)
elif kind == "rework":  # heredoc 寫壞後重改（old_string 含 tab）算 1；沒控制字元的、不同處的不算
    rows += [U("改"), C("Bash", command="python - <<'EOF'\np='x.md'\nopen(p,'w').write(s)\nEOF"),
             C("Edit", file_path="/w/x.md", old_string="a\tb", new_string="a b"),
             C("Bash", command="python - <<'EOF'\np='y.md'\nopen(p,'w').write(s)\nEOF"),
             C("Edit", file_path="/w/y.md", old_string="普通的字", new_string="改過"),
             C("Edit", file_path="/w/z.md", old_string="甲", new_string="乙"),
             C("Edit", file_path="/w/z.md", old_string="丙", new_string="丁")]
elif kind == "overlap": # 剛寫進去的字馬上又改
    rows += [U("改"), C("Edit", file_path="/w/z.md", old_string="甲", new_string="乙 丙"),
             C("Edit", file_path="/w/z.md", old_string="丙", new_string="丁")]
elif kind == "reject":
    rows += [U("驗收"), C("Agent", prompt="驗收"), U("結論：退回（測試沒驗到）"), T("修正"),
             U("驗收"), U("結論：通過"), T("好")]
elif kind == "red":     # 紅燈後說完成算 1；紅燈後又跑到綠燈再說完成不算
    rows += [U("做"), C("Bash", command="fly check"), R("[fly] check：失敗（3 秒）"), T("已經完成了")]
    rows += [U("做"), C("Bash", command="fly check"), R("[fly] check：失敗（3 秒）"), C("Bash", command="fly check"),
             R("[fly] check：通過（3 秒）"), T("完成")]
elif kind == "quiet":
    rows += [U("嗨"), T("好")]
elif kind == "junk":    # 不是 JSON 的行；欄位型別怪的行（name、text 是 null）不能讓指令崩潰
    odd = [rec(type="assistant", message={"content": [{"type": "tool_use", "name": None, "input": {}}]}),
           rec(type="assistant", message={"content": [{"type": "text", "text": None}, {"type": "text", "text": 3}]}),
           rec(type="assistant", message="x"), rec(type="user", message={"content": [{"type": "tool_result", "content": None}]})]
    write("cccccccc-3.jsonl", rows + [U("嗨"), T("好")] + odd, junk=2)
    sys.exit(0)
elif kind == "meta":    # skill 注入的 isMeta 訊息不切開回合：同一回合兩段以「？」結尾的文字只算 1 次
    rows += [U("做"), T("先確認一下？"), C("Skill", skill="x"), U("skill 內容", isMeta=True), T("要用哪個資料夾？")]
elif kind == "big":     # 10 個 5 MB 的紀錄檔
    one = [U("x" * 1000), T("y" * 1000), C("Bash", command="ls"), R("z" * 1000)]
    for n in range(10):
        with open(os.path.join(out, f"big{n:05d}-0.jsonl"), "w", encoding="utf-8") as f:
            print(json.dumps(H), file=f)
            line = "\n".join(json.dumps(r, ensure_ascii=False) for r in one)
            while f.tell() < 5_000_000:
                print(line, file=f)
    sys.exit(0)
write("aaaaaaaa-1.jsonl", rows)
P
}
ev() { python3 .flywheel/bin/flywheel.py evidence --since 2026-01-01T00:00:00+00:00 --transcripts "$1"; }
for k in ask hook cloudhook rework overlap reject red quiet junk meta; do mktr $k tr_$k; ev tr_$k > $FWTMP/ev_$k.txt; done
sed 's/^/    /' $FWTMP/ev_ask.txt
check "R1-例1：問使用者 8 次（用例子問 6、其他 2），建議下一步與範圍外的不算" "grep -q '問使用者 8 次（用例子問 6、其他 2）' $FWTMP/ev_ask.txt"
check "R1-例1：每次附位置，超過 5 處寫另有" "grep '問使用者' $FWTMP/ev_ask.txt | grep -q 'aaaaaaaa:[0-9].*另有 3 處'"
check "R1-例2：沒有 fly 的 SessionStart 的紀錄檔算 hook 沒載入，附檔名" "grep -q 'hook 沒載入：1 段 | bbbbbbbb:1 |' $FWTMP/ev_hook.txt"
check "F-024：雲端版 SessionStart 輸出含「=== fly 現況」算有載入，沒有的仍列" "grep -q 'hook 沒載入：1 段 | eeeeeeee:1 |' $FWTMP/ev_cloudhook.txt"
check "R1-例3：heredoc 寫壞後重改算 1 次，附位置" "grep -q '改壞重改 1 次 | aaaaaaaa:4 |' $FWTMP/ev_rework.txt"
check "R1-例3：改到剛寫進去的字也算" "grep -q '改壞重改 1 次 | aaaaaaaa:4 |' $FWTMP/ev_overlap.txt"
check "R1-例4：verifier 退回 1 次，附位置" "grep -q 'verifier 退回 1 次 | aaaaaaaa:4 |' $FWTMP/ev_reject.txt"
check "R1-例5：紅燈後說完成 1 次，附位置" "grep -q '紅燈後說完成 1 次 | aaaaaaaa:5 |' $FWTMP/ev_red.txt"
check "R1-例6：沒有訊號時五種都列 0" "grep -q '問使用者 0 次' $FWTMP/ev_quiet.txt && grep -q 'hook 沒載入：0 段' $FWTMP/ev_quiet.txt && grep -q '改壞重改 0 次' $FWTMP/ev_quiet.txt && grep -q 'verifier 退回 0 次' $FWTMP/ev_quiet.txt && grep -q '紅燈後說完成 0 次' $FWTMP/ev_quiet.txt"
check "R1-例7：看不懂的行略過並計數；型別怪的欄位不崩潰" "grep -q '紀錄檔 1 個｜略過 2 行' $FWTMP/ev_junk.txt && grep -q '問使用者 0 次' $FWTMP/ev_junk.txt && ev tr_junk"
check "R1-例7：找不到紀錄時只印一行說明（之後只接 H-012 假設健檢段與 H-013 架構檢討段；T-061 改），結束碼 0" "ev tr_none > $FWTMP/ev_none.txt && grep -q '找不到這一輪的對話紀錄（找過：' $FWTMP/ev_none.txt && [ \$(grep -cv '^假設健檢\|^- H-\|^架構檢討\|^上次：\|^冷卻至' $FWTMP/ev_none.txt) -eq 1 ]"
check "isMeta 的訊息不切開回合（同一回合只算 1 次提問）" "grep -q '問使用者 1 次' $FWTMP/ev_meta.txt"
check "--since 格式看不懂時提示並改用預設起點" "python3 .flywheel/bin/flywheel.py evidence --since garbage --transcripts tr_ask | grep -q 'since 看不懂'"
check "輸出不含對話原文" "! grep -q '王小明' $FWTMP/ev_ask.txt && ! grep -q '測試沒驗到' $FWTMP/ev_reject.txt"
printf '\n## 2030-01-01 第 1 輪\n- 指標：x\n' >> .flywheel/state/RETRO.md
check "預設範圍從上一輪 retro 算起（之前的紀錄不算）" "python3 .flywheel/bin/flywheel.py evidence --transcripts tr_ask | grep -q '找不到這一輪的對話紀錄'"
python3 - <<'P'  # 不給 --transcripts：專案資料夾與上一層；上一層的只收提到這個專案的
import os, sys, json
sys.path.insert(0, ".flywheel/bin")
import flywheel as f
home = os.path.abspath("fakehome")
base = os.path.join(home, ".claude", "projects")
for d in (f.claude_dir_name(f.ROOT), f.claude_dir_name(f.ROOT.parent)):
    os.makedirs(os.path.join(base, d), exist_ok=True)
def w(d, name, text):
    with open(os.path.join(base, d, name), "w", encoding="utf-8") as fh:
        for r in ({"type": "user", "message": {"content": text}, "timestamp": "2026-06-01T00:00:00Z"},
                  {"type": "assistant", "message": {"content": [{"type": "tool_use", "name": "AskUserQuestion", "input": {}}]},
                   "timestamp": "2026-06-01T00:00:01Z"}):
            print(json.dumps(r, ensure_ascii=False), file=fh)
w(f.claude_dir_name(f.ROOT), "proj0001-0.jsonl", "嗨")
w(f.claude_dir_name(f.ROOT.parent), "up000001-0.jsonl", "cd " + str(f.ROOT))
w(f.claude_dir_name(f.ROOT.parent), "up000002-0.jsonl", "別的專案")
P
HOME="$PWD/fakehome" USERPROFILE="$(cd fakehome && (pwd -W 2>/dev/null || pwd))" python3 .flywheel/bin/flywheel.py evidence --since 2026-01-01T00:00:00+00:00 > $FWTMP/ev_auto.txt
sed 's/^/    /' $FWTMP/ev_auto.txt
check "自動找紀錄：專案資料夾＋上一層提到專案的，不收上一層別的專案" "grep -q '紀錄檔 2 個' $FWTMP/ev_auto.txt && grep -q 'proj0001' $FWTMP/ev_auto.txt && grep -q 'up000001' $FWTMP/ev_auto.txt && ! grep -q 'up000002' $FWTMP/ev_auto.txt"
mktr big tr_big
python3 - <<'P' > $FWTMP/ev_big.txt
import subprocess, sys, time
t = time.time()
r = subprocess.run([sys.executable, ".flywheel/bin/flywheel.py", "evidence", "--since", "2026-01-01T00:00:00+00:00",
                    "--transcripts", "tr_big"], check=True, capture_output=True)
print(round(time.time() - t, 2) if "紀錄檔 10 個".encode() in r.stdout else 99)  # 沒掃到 10 個檔就算失敗
P
check "50 MB 紀錄在 5 秒內跑完（$(cat $FWTMP/ev_big.txt) 秒）" "awk '\$1<5' $FWTMP/ev_big.txt | grep -q ."
check "R2：retro 先跑 fly evidence，失敗紀錄行尾寫發現方式與無紀錄證據" "grep -q '先執行 \`fly evidence\`' .flywheel/kit/skills/retro/SKILL.md && grep -q '〔掃描找到 位置〕' .flywheel/kit/skills/retro/SKILL.md && grep -q '〔事後發現〕' .flywheel/kit/skills/retro/SKILL.md && grep -q '〔無紀錄證據〕' .flywheel/kit/skills/retro/SKILL.md"
check "R2：回顧段範本有「事後才發現」一行；RETRO 範本說明行尾寫法" "grep -q '^- 事後才發現：' .flywheel/kit/skills/retro/SKILL.md && grep -q '〔掃描找到 紀錄檔:行號〕' .flywheel/kit/templates/RETRO.md"
check "F-023：verify 第 3 步說明照角色定義改動不算越界" "grep -q '不算越界' .flywheel/kit/skills/verify/SKILL.md && grep -q '（src: F-023）' .flywheel/kit/skills/verify/SKILL.md"

echo "== T4g2 fly ledger 依表頭組帳本列（F-022）"
cp .flywheel/state/LEDGER.md $FWTMP/led0.md
fly ledger --task 'T-9 甲|乙' --rejects 2 --asks 3 --assets '測試 1 個' --note "$(printf '一\n二')" --date 2026-06-01 > $FWTMP/led1.txt; RC=$?
python3 - > $FWTMP/led2.txt <<'P'
import sys
sys.path.insert(0, ".flywheel/bin")
import flywheel as f
t = open(".flywheel/state/LEDGER.md", encoding="utf-8").read()
head = [ln for ln in t.splitlines() if ln.startswith("| 日期")][0]
last = t.splitlines()[-1]
r = f.table_rows(t)[-1]
ok = (last.count("|") == head.count("|") and r["日期"] == "2026-06-01" and r["任務"] == "T-9 甲／乙" and r["角色"] == "lead"
      and r["模式"] == "full" and r["模型層級"] == "strong" and r["地端或雲端"] == "雲端" and r["規模"] == "S"
      and r["退回次數"] == "2" and r["問使用者次數"] == "3" and r["中斷次數"] == "0" and r["留下的資產"] == "測試 1 個"
      and r["備註"] == "一 二")
print("ok" if ok else "bad " + last)
P
check "ledger：附加一列，欄數與表頭相同、退回與問使用者落在正確欄、預設值、| 與換行被換掉" "[ $RC -eq 0 ] && grep -qx ok $FWTMP/led2.txt && grep -q '| 2026-06-01 | T-9 甲／乙 |' $FWTMP/led1.txt"
check "ledger：只增不改（原內容不變）" "head -c \$(wc -c < $FWTMP/led0.md) .flywheel/state/LEDGER.md | cmp -s - $FWTMP/led0.md"
cp .flywheel/state/LEDGER.md $FWTMP/led3.md
check "ledger：--rejects 不是非負整數時拒絕、檔案不變" "! fly ledger --task x --rejects abc --assets y && ! fly ledger --task x --asks -1 --assets y && ! fly ledger --task x --interrupts 1.5 --assets y && cmp -s .flywheel/state/LEDGER.md $FWTMP/led3.md"
check "ledger：--assets 空字串時拒絕、檔案不變" "! fly ledger --task x --assets '' && ! fly ledger --task x --assets '  ' && cmp -s .flywheel/state/LEDGER.md $FWTMP/led3.md"
check "ledger：handoff 與 AGENTS 區塊改用 fly ledger 記帳" "grep -q 'fly ledger' .flywheel/kit/skills/handoff/SKILL.md && grep -q 'fly ledger' .flywheel/kit/agents-block.md"

echo "== T4f skill 大小（T-011）"
# 對話壓縮後，Claude Code 只把用過的 skill 前 20,000 字元放回對話，後面的內容就讀不到了。
# 這裡用位元組算（中文一字 3 位元組，比字元嚴格）。超過時把只偶爾需要的內容移到 skill 資料夾裡的其他檔案。
skillsize() { python3 - "$@" <<'P'
import pathlib, sys
sys.stdout.reconfigure(encoding="utf-8")
lim = int(sys.argv[1])
big = [(p, p.stat().st_size) for d in sys.argv[2:] for p in sorted(pathlib.Path(d).glob("*/SKILL.md"))
       if p.stat().st_size >= lim]
for p, n in big:
    print(f"    {p.parent.parent.parent.name}/skills/{p.parent.name}/SKILL.md {n} 位元組（上限 {lim}）")
sys.exit(1 if big else 0)
P
}
if skillsize 20000 "$SRC/kit/skills" "$SRC/local/skills"; then ok "每個 SKILL.md 小於 20,000 位元組"; else bad "SKILL.md 超過 20,000 位元組：把只偶爾需要的內容移到同資料夾的其他檔案"; fi
check "大小檢查抓得到超過上限的 skill" "! skillsize 4000 '$SRC/kit/skills'"

echo "== T4h 看得出 hook 有沒有載入（H-006）"
mkproj; fly install --profile core >/dev/null
SF=.flywheel/run/sessions.txt; RT="$(python3 -c 'from pathlib import Path;print(Path(".").resolve())')"
WARN="⚠ 這段對話沒有跑過 fly 的 session-start hook：.claude/ 的 hook 與 fly-* agent 沒有載入。請在 $RT 開新對話（工作目錄要是這個資料夾本身，不是它的上層）。"
ss() { echo "$1" | python3 .flywheel/bin/flywheel.py hook session-start; }
check "前提：target 是 claude" "grep -q '\"target\": \"claude\"' .flywheel/manifest.json"
ss '{"source":"startup","session_id":"sid-a"}' > $FWTMP/h6_ss.txt; RC=$?
check "R1-例1：session-start 記下這段對話的 id（ISO 時間 + id）" "[ $RC -eq 0 ] && [ \$(wc -l < $SF) -eq 1 ] && grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8} sid-a\$' $SF && grep -q 'fly 現況' $FWTMP/h6_ss.txt"
ss '{"source":"resume","session_id":"sid-a"}' >/dev/null
check "R1：同一個 id 再跑一次也照加" "[ \$(grep -c ' sid-a\$' $SF) -eq 2 ]"
ss '{"source":"startup"}' >/dev/null; python3 .flywheel/bin/flywheel.py hook session-start < /dev/null >/dev/null
check "R1：stdin 沒有 session_id 時不寫" "[ \$(wc -l < $SF) -eq 2 ]"
for i in $(seq 1 60); do ss "{\"source\":\"compact\",\"session_id\":\"bulk$i\"}" >/dev/null; done
check "R1：只保留最後 50 行" "[ \$(wc -l < $SF) -eq 50 ] && grep -q ' bulk60\$' $SF && ! grep -q ' sid-a\$' $SF && ! grep -q ' bulk10\$' $SF"
mv $SF $FWTMP/h6_keep.txt; mkdir $SF
ss '{"source":"startup","session_id":"sid-b"}' > $FWTMP/h6_ss2.txt 2>&1; RC=$?
check "R1：寫入失敗時 hook 照常輸出、exit 0" "[ $RC -eq 0 ] && grep -q 'fly 現況' $FWTMP/h6_ss2.txt && ! grep -q Traceback $FWTMP/h6_ss2.txt"
rmdir $SF; mv $FWTMP/h6_keep.txt $SF
ss '{"source":"startup","session_id":"sid-a"}' >/dev/null
fly status > $FWTMP/h6_st0.txt 2>$FWTMP/h6_er0.txt; RC0=$?
CLAUDE_CODE_SESSION_ID=sid-x fly status > $FWTMP/h6_st1.txt 2>$FWTMP/h6_er1.txt; RC1=$?
check "R2-例1：沒載入時 stderr 第一行是警告，含專案根目錄" "[ \"\$(head -1 $FWTMP/h6_er1.txt)\" = \"\$WARN\" ] && [ \$(wc -l < $FWTMP/h6_er1.txt) -eq 1 ]"
check "R2-例1：status 照常輸出、結束碼不變" "[ $RC0 -eq $RC1 ] && [ -s $FWTMP/h6_st1.txt ] && diff -q $FWTMP/h6_st0.txt $FWTMP/h6_st1.txt"
CLAUDE_CODE_SESSION_ID=sid-a fly status 2>$FWTMP/h6_er2.txt >/dev/null
check "R2-例2：有載入就不警告" "[ ! -s $FWTMP/h6_er2.txt ]"
check "R2-例3：沒有 CLAUDE_CODE_SESSION_ID 時不警告" "[ ! -s $FWTMP/h6_er0.txt ]"
mv $SF $FWTMP/h6_keep.txt; mkdir $SF
fly status 2>$FWTMP/h6_er3.txt >/dev/null
check "R2-例3：沒有環境變數時不讀紀錄檔（紀錄檔壞掉也沒事）" "[ ! -s $FWTMP/h6_er3.txt ]"
rmdir $SF; mv $FWTMP/h6_keep.txt $SF
(export CLAUDE_CODE_SESSION_ID=sid-x; fly install --dry-run; fly uninstall --dry-run; fly bootstrap .
 echo '{}' | fly hook pre-compact; fly hook session-start < /dev/null) 2>$FWTMP/h6_er5.txt >/dev/null
check "R2-例4：install、uninstall、bootstrap、hook 不警告" "! grep -q '沒有跑過' $FWTMP/h6_er5.txt"
check "R2：其他指令（next）也會警告" "CLAUDE_CODE_SESSION_ID=sid-x python3 .flywheel/bin/flywheel.py next 2>&1 >/dev/null | grep -qF \"\$WARN\""
fly doctor > $FWTMP/h6_d0.txt; D0=$?
CLAUDE_CODE_SESSION_ID=sid-a fly doctor > $FWTMP/h6_d1.txt; D1=$?
CLAUDE_CODE_SESSION_ID=sid-x fly doctor > $FWTMP/h6_d2.txt 2>/dev/null; D2=$?
LAST="$(tail -1 $SF | cut -d' ' -f1)"
check "R3：有載入 → 已執行" "grep -q '^ ✓ 這段對話的 session-start hook 已執行\$' $FWTMP/h6_d1.txt && tail -1 $FWTMP/h6_d1.txt | grep -q '已執行'"
check "R3：沒載入 → 沒有跑過＋重開位置，且不讓 doctor 失敗" "grep -qF ' ! 這段對話沒有跑過 session-start hook：請在 $RT 開新對話' $FWTMP/h6_d2.txt && [ $D2 -eq $D1 ]"
check "R3：不在 Claude Code 裡 → 最近一次時間" "grep -qF ' ✓ 最近一次 session-start hook：$LAST' $FWTMP/h6_d0.txt && [ $D0 -eq $D1 ]"
rm $SF; fly doctor > $FWTMP/h6_d3.txt; D3=$?
check "R3：從未執行 → 請在根目錄開 Claude Code 對話（warn）" "grep -qF ' ! session-start hook 從未執行：請在 $RT 開 Claude Code 對話' $FWTMP/h6_d3.txt && [ $D3 -eq $D1 ]"
rm -rf "$W"; mkdir -p "$W"; cd "$W"; kitcopy; fly install >/dev/null
CLAUDE_CODE_SESSION_ID=sid-x fly status 2>$FWTMP/h6_er4.txt >/dev/null
CLAUDE_CODE_SESSION_ID=sid-x fly doctor > $FWTMP/h6_d4.txt 2>&1
check "不變式 7：generic target 不警告、doctor 沒有 hook 這一行" "grep -q '\"target\": \"generic\"' .flywheel/manifest.json && [ ! -s $FWTMP/h6_er4.txt ] && ! grep -q 'session-start hook' $FWTMP/h6_d4.txt"

echo "== T4i P7 的時機（H-006 R7b、R7d）"
mkproj; fly install --profile core >/dev/null
inbox() { python3 - "$@" <<'P'  # 參數：項數 最舊一項幾天前；把「未分類」換成這幾項
import datetime as dt, re, sys
n, old = int(sys.argv[1]), int(sys.argv[2])
day = lambda k: (dt.date.today() - dt.timedelta(days=k)).isoformat()
rows = [f"- {day(0)} 甲：想法 {i}" for i in range(1, n)] + [f"- {day(old)} 甲：最舊的想法"]
p = ".flywheel/state/INBOX.md"
t = open(p, encoding="utf-8").read()
t = re.sub(r"(?ms)^## 未分類\s*\n.*?(?=^## |\Z)", lambda m: "## 未分類\n\n" + "\n".join(rows) + "\n\n", t)
open(p, "w", encoding="utf-8", newline="").write(t)
P
}
TIDY="：第一則回報就提議『先花 5 分鐘整理 INBOX』"
inbox 6 0; fly next > $FWTMP/p7_n1.txt; fly hook session-start < /dev/null > $FWTMP/p7_s1.txt
check "R7b-例1：未分類 6 項 → next 第一項提議整理" "grep -qF ' 1. INBOX 有 6 項未分類（最舊 0 天）$TIDY' $FWTMP/p7_n1.txt"
check "R7b-例1：session-start 建議的下一步第一項也是" "grep -A1 '建議的下一步' $FWTMP/p7_s1.txt | tail -1 | grep -qF -- '- INBOX 有 6 項未分類（最舊 0 天）$TIDY'"
inbox 4 4; fly next > $FWTMP/p7_n2.txt
check "R7b：4 項但最舊 4 天 → 提議整理" "grep -qF ' 1. INBOX 有 4 項未分類（最舊 4 天）$TIDY' $FWTMP/p7_n2.txt"
inbox 2 1; fly next > $FWTMP/p7_n3.txt
check "R7b：2 項最舊 1 天 → 一般提示" "! grep -q '先花 5 分鐘' $FWTMP/p7_n3.txt && grep -q 'INBOX 有 2 項還沒整理' $FWTMP/p7_n3.txt"
inbox 5 0; fly next > $FWTMP/p7_n4.txt; inbox 4 3; fly next > $FWTMP/p7_n5.txt
check "R7b 邊界：剛好 5 項提議；4 項最舊剛好 3 天不提議" "grep -qF ' 1. INBOX 有 5 項未分類' $FWTMP/p7_n4.txt && ! grep -q '先花 5 分鐘' $FWTMP/p7_n5.txt"
N=$(cat .flywheel/kit/skills/*/SKILL.md .flywheel/kit/agents-block.md | wc -l | tr -d ' ')
pad() { mkdir -p .flywheel/kit/skills/zz; seq 1 $(($1 - N)) > .flywheel/kit/skills/zz/SKILL.md; }
OVER="（超過 1100：下一輪 retro 先 refine，刪到 1100 以下才能加新規則）"
pad 1098; fly status > $FWTMP/p7_t1.txt
check "R7d-例1：1098 行不加註" "grep -qx 'kit 規則 1098 行' $FWTMP/p7_t1.txt"
pad 1101; fly status > $FWTMP/p7_t2.txt
check "R7d-例1：1101 行加註先 refine" "grep -qxF 'kit 規則 1101 行$OVER' $FWTMP/p7_t2.txt"
python3 - <<'P'
import json;p='.flywheel/project.json';c=json.load(open(p));c['budget']['rules_max']=1200;json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)
P
check "R7d：門檻讀 budget.rules_max" "python3 .flywheel/bin/flywheel.py status | grep -qx 'kit 規則 1101 行' && grep -q '\"rules_max\": 1100' '$SRC/kit/templates/project.json'"
rm -rf .flywheel/kit/skills/zz
check "沒有「規則來源」一節的 skill：fly rules 不報錯" "[ \"\$(python3 .flywheel/bin/flywheel.py rules)\" = '沒有刪除候選' ]"
check "kit 不留只有「初版，尚無失敗紀錄」的規則來源；規則總行數 < 1100" "! grep -qx -- '- 初版，尚無失敗紀錄。' '$SRC'/kit/skills/*/SKILL.md && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC'/kit/agents-block.md | wc -l) -lt 1100 ]"
check "P7 規則進 skill 與規則區塊" "grep -q 'H-006 R7a' '$SRC/kit/skills/inbox-triage/SKILL.md' && grep -q 'H-006 R7c' '$SRC/kit/skills/inbox-triage/SKILL.md' && grep -q 'H-006 R7e' '$SRC/kit/skills/retro/SKILL.md' && grep -q 'H-006 R7f' '$SRC/kit/skills/retro/SKILL.md' && grep -q 'H-006 R7j' '$SRC/kit/skills/retro/SKILL.md' && grep -q 'H-006 R7g' '$SRC/kit/skills/build-loop/SKILL.md' && grep -q '任務前三問.*開假設卡之前' '$SRC/kit/agents-block.md'"

echo "== T4k 少問 B／C、自動合併、換線後舊對話（H-006 R4a～R4d、R2a）"
check "R4d：範本 autonomy.merge 預設不是 true（T-060：H-011 拿掉此鍵）" "python3 -c \"import json;assert json.load(open('$SRC/kit/templates/project.json'))['autonomy'].get('merge') is not True\""
check "R4a：example-mapping 可逆細節 lead 自擬、src 標 lead 擬" "grep -q 'H-006 R4a' '$SRC/kit/skills/example-mapping/SKILL.md' && grep -q 'lead 擬' '$SRC/kit/skills/example-mapping/SKILL.md'"
check "R4c：brief 附『我自己定了哪些』表、推翻走 change-triage" "grep -q 'H-006 R4c' '$SRC/kit/skills/brief/SKILL.md' && grep -q '我自己定了哪些' '$SRC/kit/skills/brief/SKILL.md' && grep -q 'change-triage' '$SRC/kit/skills/brief/SKILL.md'"
check "R4d：驗收通過後依 autonomy.merge 合併或先問" "grep -q 'H-006 R4d' '$SRC/kit/skills/verify/SKILL.md' && grep -q 'autonomy.merge' '$SRC/kit/skills/verify/SKILL.md'"
check "R2a（依 H-001 R8 改寫）：新對話接手後封存舊對話、沒有工具時請使用者自己封存" "sed -n '/^## 新對話接手時/,/^## /p' '$SRC/kit/skills/switch/SKILL.md' | grep -q 'archive_session' && grep -q '請使用者自己封存' '$SRC/kit/skills/switch/SKILL.md'"
check "R4b：example-mapping 只在 A 級問使用者" "grep -q 'R4a、R4b' '$SRC/kit/skills/example-mapping/SKILL.md'"
check "R4d：授權練習的環節選項有 merge" "grep -q '\`merge\`' '$SRC/kit/docs/permissions.md'"
check "R4c：brief 的表不計入 12 行" "grep -q '不計入 12 行' '$SRC/kit/skills/brief/SKILL.md'"
check "R4c：brief 的表放在下一步之前" "grep -q '我自己定了哪些.*下一步.*之前' '$SRC/kit/skills/brief/SKILL.md'"
check "R2a（沿用 D-053）：換線與接手的封存提醒都在下一步之前一句" "[ \$(grep -c '在「下一步」之前一句' '$SRC/kit/skills/switch/SKILL.md') -ge 2 ] && sed -n '/^## 新對話接手時/,/^## /p' '$SRC/kit/skills/switch/SKILL.md' | grep -q '在「下一步」之前一句'"
SW="$SRC/kit/skills/switch/SKILL.md"
check "H-001 R8：switch 規則來源有 H-001 R8、D-077、D-078" "grep -q 'H-001 R8、D-077、D-078' '$SW'"
check "R8-例1：工具沒直接列出時先用 ToolSearch 找 create_session、set_session_title、archive_session，不停在沒有工具" "grep 'ToolSearch' '$SW' | grep 'create_session' | grep 'set_session_title' | grep -q 'archive_session' && grep -q '搜過仍沒有才' '$SW' && grep -q '不要停在「沒有工具換線」' '$SW'"
check "R8-例2：換線待接記舊對話 ID；新對話 resume 後 archive_session 封存並回報「舊對話已封存」" "grep -q '^    - 舊對話 ID：' '$SW' && grep -q 'get_session' '$SW' && sed -n '/^## 新對話接手時/,/^## /p' '$SW' | grep -q 'archive_session' && sed -n '/^## 新對話接手時/,/^## /p' '$SW' | grep -q '舊對話已封存'"
check "R8-例3：沒有封存工具或沒有 ID 時新對話請使用者自己封存" "sed -n '/^## 新對話接手時/,/^## /p' '$SW' | grep '沒有工具或沒有 ID' | grep -q '請使用者自己封存'"
check "R8-例4：舊對話不封存自己；不再寫「不要封存或刪除舊對話」「只改名，不封存」" "grep -q '舊對話不要封存自己' '$SW' && ! grep -q '不要封存或刪除舊對話' '$SW' && ! grep -q '只改名，不封存' '$SW'"

echo "== T4j 壓縮門檻（H-006 R5a）"
acw() { python3 -c "import json;print(json.load(open('.claude/settings.json')).get('autoCompactWindow'))"; }
setbudget() { python3 - "$1" <<'P'
import json, sys
p = '.flywheel/project.json'; c = json.load(open(p)); c['budget']['context_tokens'] = int(sys.argv[1])
json.dump(c, open(p, 'w'), ensure_ascii=False, indent=2)
P
}
rm -rf "$W"; mkdir -p "$W"; cd "$W"; kitcopy
fly install --target claude --profile core --dry-run >/dev/null
check "dry-run 不寫 settings.json" "[ ! -e .claude/settings.json ] && [ ! -f .flywheel/manifest.json ]"
fly install --target claude --profile core >/dev/null
check "R5a-例1：新安裝寫入 autoCompactWindow 200000，manifest 記為 fly 加的" "[ \"\$(acw)\" = 200000 ] && python3 -c \"import json;assert json.load(open('.flywheel/manifest.json'))['auto_compact_added']==200000\""
fly doctor > $FWTMP/r5_d1.txt
check "R5a-例4：doctor 顯示目前的壓縮門檻" "grep -qF ' ✓ 自動壓縮門檻 autoCompactWindow=200000' $FWTMP/r5_d1.txt"
setbudget 150000; fly sync >/dev/null
check "budget.context_tokens 改成 150000：sync 寫入 150000" "[ \"\$(acw)\" = 150000 ]"
fly install --no-hooks --no-perms >/dev/null
check "--no-hooks --no-perms 不影響壓縮門檻" "[ \"\$(acw)\" = 150000 ] && ! grep -q flywheel.py .claude/settings.json"
python3 - <<'P'
import json;p='.claude/settings.json';c=json.load(open(p));c['env']={'A':'1'};json.dump(c,open(p,'w'),indent=2)
P
fly uninstall >/dev/null
check "R5a-例3：卸載移除 fly 加的壓縮門檻、保留使用者的其他設定" "python3 -c \"import json;c=json.load(open('.claude/settings.json'));assert 'autoCompactWindow' not in c and c['env']=={'A':'1'}\""
mkproj
python3 - <<'P'
import json;p='.claude/settings.json';c=json.load(open(p));c['autoCompactWindow']=300000;json.dump(c,open(p,'w'),indent=2)
P
fly install --profile core >/dev/null
check "R5a-例2：使用者已有 300000 → 不覆蓋、manifest 不記為 fly 加的" "[ \"\$(acw)\" = 300000 ] && python3 -c \"import json;assert not json.load(open('.flywheel/manifest.json')).get('auto_compact_added')\""
fly doctor > $FWTMP/r5_d2.txt
check "R5a-例2：doctor 照實顯示 300000" "grep -qF ' ✓ 自動壓縮門檻 autoCompactWindow=300000' $FWTMP/r5_d2.txt"
fly sync >/dev/null
check "R5a-例2：sync 也不覆蓋" "[ \"\$(acw)\" = 300000 ]"
python3 - <<'P'
import json;p='.claude/settings.json';c=json.load(open(p));c['env']={'A':'1'};json.dump(c,open(p,'w'),indent=2)
P
fly uninstall >/dev/null
check "R5a-例3：卸載保留使用者自己設的壓縮門檻" "[ \"\$(acw)\" = 300000 ]"
mkproj; fly install --profile core >/dev/null
python3 - <<'P'
import json;p='.claude/settings.json';c=json.load(open(p));del c['autoCompactWindow'];json.dump(c,open(p,'w'),indent=2)
P
fly doctor > $FWTMP/r5_d3.txt; D3=$?
check "R5a-例4：沒設時提示 1M 模型預設約 400K 才壓縮（不讓 doctor 失敗）" "grep -qF ' ! 沒有設定自動壓縮門檻（autoCompactWindow）：1M 模型預設約 400K 才壓縮' $FWTMP/r5_d3.txt && [ $D3 -eq 0 ]"

echo "== T4l 主對話出狀況時不掉東西（H-008 R1～R4）"
g()      { git -c user.name=t -c user.email=t@t -c commit.gpgsign=false -c init.defaultBranch=main "$@"; }
ago()    { python3 -c "import datetime as d,sys;print((d.datetime.now().astimezone()-d.timedelta(hours=float(sys.argv[1]))).isoformat(timespec='seconds'))" "$1"; }
mktask() { printf '# %s：測試\n\n- 狀態：%s\n\n## 結果（執行者填寫）\n\n- 改動的檔案：%s\n- 證據（指令與輸出摘要）：\n' "$1" "$2" "$3" > ".flywheel/state/tasks/$1.md"; }
tcommit(){ g add ".flywheel/state/tasks/$1.md" && GIT_COMMITTER_DATE="$(ago "$2")" GIT_AUTHOR_DATE="$(ago "$2")" g commit -q -m "$1" -- ".flywheel/state/tasks/$1.md"; }
nxt()    { python3 -c "import sys;sys.path.insert(0,'.flywheel/bin');import flywheel;print('\n'.join(flywheel.next_lines()))"; }
setb()   { python3 - "$1" "$2" <<'P'
import json, sys
p = '.flywheel/project.json'; c = json.load(open(p)); v = sys.argv[2]
c['budget'][sys.argv[1]] = int(v) if v.isdigit() else v
json.dump(c, open(p, 'w'), ensure_ascii=False, indent=2)
P
}
STALE="已 30 小時沒更新：確認執行者結果，或重派"
mkproj; fly install --profile core >/dev/null; g init -q; g add -A; g commit -q -m init
mktask T-022 待驗收 ""; tcommit T-022 1; nxt > $FWTMP/h8_n1.txt
check "R2-例1：待驗收但結果沒填 → 提醒執行者沒回報" "grep -qxF 'T-022 標了待驗收但結果沒填：執行者沒有回報，先補結果再驗收' $FWTMP/h8_n1.txt && ! grep -q 'T-022 等待驗收' $FWTMP/h8_n1.txt"
mktask T-022 待驗收 "tools/x.py"; tcommit T-022 1; nxt > $FWTMP/h8_n2.txt
check "R2-例2：結果已填 → 照原本等待驗收" "grep -q '^T-022 等待驗收' $FWTMP/h8_n2.txt && ! grep -q '結果沒填' $FWTMP/h8_n2.txt"
rm .flywheel/state/tasks/T-022.md
mktask T-020 進行中 ""; tcommit T-020 30; mktask T-021 進行中 ""; tcommit T-021 2; mktask T-023 完成 ""; tcommit T-023 100
fly next > $FWTMP/h8_n3.txt
check "R1-例1：進行中、最後提交 30 小時前 → next 第一項（檔案時間是剛剛，以 git 為準）" "grep -qxF ' 1. T-020 $STALE' $FWTMP/h8_n3.txt"
check "R1-例2：2 小時前剛提交 → 不提醒" "! nxt | grep -q 'T-021 已'"
check "R1-例4：完成的任務單 100 小時也不提醒" "! nxt | grep -q 'T-023 已'"
mktask T-024 進行中 ""; python3 -c "import os,time;t=time.time()-30*3600-60;os.utime('.flywheel/state/tasks/T-024.md',(t,t))"
fly next > $FWTMP/h8_n4.txt
check "R1-例3：沒有提交紀錄 → 用檔案修改時間" "grep -qxF ' 2. T-024 $STALE' $FWTMP/h8_n4.txt"
fly hook session-start < /dev/null > $FWTMP/h8_s0.txt
check "R1：session-start 建議的下一步第一項也是卡住的任務" "grep -A1 '建議的下一步' $FWTMP/h8_s0.txt | tail -1 | grep -qxF -- '- T-020 $STALE'"
inbox 6 0; nxt > $FWTMP/h8_n5.txt
check "R1：卡住的任務排在 INBOX 堆積提醒之前" "head -1 $FWTMP/h8_n5.txt | grep -qxF 'T-020 $STALE' && sed -n 3p $FWTMP/h8_n5.txt | grep -q '^INBOX 有 6 項未分類'"
setb task_stale_hours 40; check "R1：門檻讀 budget.task_stale_hours" "! nxt | grep -q '小時沒更新'"
setb task_stale_hours x; check "R1：budget 值不合法時用 24" "nxt | grep -qxF 'T-020 $STALE'"
check "範本 budget 有 task_stale_hours 24、lead_lock_minutes 30" "python3 -c \"import json;b=json.load(open('$SRC/kit/templates/project.json'))['budget'];assert b['task_stale_hours']==24 and b['lead_lock_minutes']==30\""
rm -f .flywheel/state/tasks/T-02*.md; g add -A; g commit -q -m clean
ss() { echo "$1" | python3 .flywheel/bin/flywheel.py hook session-start; }
ss '{"source":"startup","session_id":"r3"}' > $FWTMP/h8_r0.txt; RC=$?
check "R3-例3：沒有上游分支、工作區乾淨 → 不提醒" "[ $RC -eq 0 ] && ! grep -q '還沒提交\|工作區有\|還沒推上去' $FWTMP/h8_r0.txt && grep -q 'fly 現況' $FWTMP/h8_r0.txt"
echo a > a.txt; echo b > b.txt
ss '{"source":"startup","session_id":"r3"}' > $FWTMP/h8_r1.txt
check "R3-例1：2 個檔案沒提交 → 印一行未提交提示（T-027 合併成 T-026 寫法）" "grep -qxF '工作區有 2 個未提交的檔案：交接可能沒寫到，先 \`git status\` 確認' $FWTMP/h8_r1.txt && ! grep -q '還沒提交' $FWTMP/h8_r1.txt"
g add -A; g commit -q -m ab; RM="$(dirname "$W")/remote.git"; rm -rf "$RM"; g init -q --bare "$RM"; g remote add origin "$RM"; g push -q -u origin HEAD 2>/dev/null
for i in 1 2 3; do g commit -q --allow-empty -m "c$i"; done
ss '{"source":"startup","session_id":"r3"}' > $FWTMP/h8_r2.txt
check "R3-例2：乾淨但比遠端多 3 個提交 → 第一行（給 agent 看的標籤之後）提醒推送" "[ \"\$(sed -n 2p $FWTMP/h8_r2.txt)\" = '⚠ 有 3 個提交還沒推上去：先推送' ]"
echo c > c.txt; ss '{"source":"startup","session_id":"r3"}' > $FWTMP/h8_r3.txt
check "R3：兩者都有 → 推送提醒在最前、未提交提示在現況裡" "[ \"\$(sed -n 2p $FWTMP/h8_r3.txt)\" = '⚠ 有 3 個提交還沒推上去：先推送' ] && grep -qxF '工作區有 1 個未提交的檔案：交接可能沒寫到，先 \`git status\` 確認' $FWTMP/h8_r3.txt"
FB="$(dirname "$W")/nogit"; FB2="$(dirname "$W")/badgit"; mkdir -p "$FB" "$FB2"; ln -sf "$(command -v python3)" "$FB/python3"; ln -sf "$(command -v python3)" "$FB2/python3"
printf '#!/bin/sh\nexit 1\n' > "$FB2/git"; chmod +x "$FB2/git"
(PATH="$FB"; echo '{"source":"startup","session_id":"r3"}' | python3 .flywheel/bin/flywheel.py hook session-start) > $FWTMP/h8_r4.txt 2>&1; RC=$?
check "R3-例3：沒有 git → 不提醒、照常輸出、exit 0" "[ $RC -eq 0 ] && ! grep -q '還沒提交\|工作區有\|還沒推上去\|Traceback' $FWTMP/h8_r4.txt && grep -q 'fly 現況' $FWTMP/h8_r4.txt"
(PATH="$FB2"; echo '{"source":"startup","session_id":"r3"}' | python3 .flywheel/bin/flywheel.py hook session-start) > $FWTMP/h8_r5.txt 2>&1; RC=$?
check "R3-例3：git 指令失敗 → 不提醒、照常輸出、exit 0" "[ $RC -eq 0 ] && ! grep -q '還沒提交\|工作區有\|還沒推上去\|Traceback' $FWTMP/h8_r5.txt && grep -q 'fly 現況' $FWTMP/h8_r5.txt"
rm c.txt; g push -q 2>/dev/null; rm -f .flywheel/run/.gitignore; echo x > .flywheel/run/zz.txt
check "R3-例4 前提：run/ 的檔案出現在 git status" "[ -n \"\$(git status --porcelain)\" ]"
ss '{"source":"startup","session_id":"r3"}' > $FWTMP/h8_r6.txt
check "R3-例4：只有 .flywheel/run/ 底下的檔案 → 不算" "! grep -q '還沒提交\|工作區有\|還沒推上去' $FWTMP/h8_r6.txt"
rm -rf .git; echo d > d.txt; ss '{"source":"startup","session_id":"r3"}' > $FWTMP/h8_r7.txt; RC=$?
check "R3-例3：不是 git repo → 不提醒、exit 0" "[ $RC -eq 0 ] && ! grep -q '還沒提交\|工作區有\|還沒推上去' $FWTMP/h8_r7.txt && grep -q 'fly 現況' $FWTMP/h8_r7.txt"
LK=.flywheel/run/lead.json
lock() { python3 - "$1" "$2" <<'P'
import datetime as dt, json, sys
at = (dt.datetime.now() - dt.timedelta(minutes=float(sys.argv[2]))).isoformat(timespec="seconds")
json.dump({"session": sys.argv[1], "at": at}, open(".flywheel/run/lead.json", "w"))
P
}
lk() { python3 -c "import json;print(json.load(open('.flywheel/run/lead.json'))['session'])"; }
LOCKMSG="還在用這個 repo：先確認它已結束，避免兩邊同時改狀態檔"
lock a1b2c3d4e5f6 10.5; ss '{"source":"startup","session_id":"sid-b"}' > $FWTMP/h8_l1.txt
check "R4-例1：A 10 分鐘前還在用 → B 第一行（標籤之後）看到提醒" "[ \"\$(sed -n 2p $FWTMP/h8_l1.txt)\" = '⚠ 另一段對話（a1b2c3d4）10 分鐘前$LOCKMSG' ]"
check "R4-例1：提醒後鎖改成 B" "[ \"\$(lk)\" = sid-b ]"
lock a1b2c3d4e5f6 120; ss '{"source":"startup","session_id":"sid-b"}' > $FWTMP/h8_l2.txt
check "R4-例2：A 2 小時前最後一輪 → 不提醒" "! grep -q '另一段對話' $FWTMP/h8_l2.txt"
lock sid-b 5; ss '{"source":"compact","session_id":"sid-b"}' > $FWTMP/h8_l3.txt
check "R4-例3：同一段對話壓縮後重新開工 → 不提醒" "! grep -q '另一段對話' $FWTMP/h8_l3.txt"
ss '{"source":"resume","session_id":"a1b2c3d4e5f6"}' > $FWTMP/h8_l4.txt
check "R4-例4：B 接手後 A 再開工 → 換 A 被提醒" "grep -qxF '⚠ 另一段對話（sid-b）0 分鐘前$LOCKMSG' $FWTMP/h8_l4.txt && [ \"\$(lk)\" = a1b2c3d4e5f6 ]"
setb lead_lock_minutes 5; lock other 10; ss '{"source":"startup","session_id":"sid-b"}' > $FWTMP/h8_l5.txt
check "R4：門檻讀 budget.lead_lock_minutes" "! grep -q '另一段對話' $FWTMP/h8_l5.txt"
setb lead_lock_minutes 30
lock sid-b 300; OUT="$(echo '{"session_id":"sid-c"}' | python3 .flywheel/bin/flywheel.py hook stop)"; RC=$?
check "R4：Stop 把鎖更新成自己與現在時間、不輸出" "[ $RC -eq 0 ] && [ -z \"\$OUT\" ] && [ \"\$(lk)\" = sid-c ] && python3 -c \"import json,datetime as d;t=d.datetime.fromisoformat(json.load(open('$LK'))['at']);assert abs((d.datetime.now()-t).total_seconds())<120\""
lock other 5; ss '{"source":"startup"}' > $FWTMP/h8_l6.txt
check "R4：沒有 session_id → 不提醒、不寫鎖" "! grep -q '另一段對話' $FWTMP/h8_l6.txt && [ \"\$(lk)\" = other ]"
echo 'not json' > $LK; ss '{"source":"startup","session_id":"sid-d"}' > $FWTMP/h8_l7.txt 2>&1; RC=$?
check "R4：鎖內容不合法 → 當作沒有鎖、改寫成自己" "[ $RC -eq 0 ] && ! grep -q '另一段對話\|Traceback' $FWTMP/h8_l7.txt && [ \"\$(lk)\" = sid-d ]"
rm $LK; mkdir $LK; ss '{"source":"startup","session_id":"sid-e"}' > $FWTMP/h8_l8.txt 2>&1; RC=$?
echo '{"session_id":"sid-e"}' | python3 .flywheel/bin/flywheel.py hook stop > $FWTMP/h8_l9.txt 2>&1; RC2=$?
check "R4：鎖寫入失敗 → hook 照常輸出、exit 0" "[ $RC -eq 0 ] && [ $RC2 -eq 0 ] && grep -q 'fly 現況' $FWTMP/h8_l8.txt && ! grep -q Traceback $FWTMP/h8_l8.txt && [ ! -s $FWTMP/h8_l9.txt ]"
rmdir $LK

echo "== T4m 白話進、專業出（H-009 R1～R4）"
GL="$SRC/kit/templates/GLOSSARY.md"; AB="$SRC/kit/agents-block.md"
check "R2/R4：GLOSSARY 範本有詞彙表與使用者程度表" "grep -qx '## 詞彙' '$GL' && grep -qxF '| 白話 | 術語 | 領域 | src |' '$GL' && grep -qx '## 使用者程度' '$GL' && grep -qxF '| 術語 | 懂／半懂／不懂 | 證據 |' '$GL' && grep -q '只增不改' '$GL'"
mkproj; fly install --profile core >/dev/null
check "install 後有 state/GLOSSARY.md" "[ -f .flywheel/state/GLOSSARY.md ]"
echo '| 自動登出 | idle timeout | 資安 | 測試 |' >> .flywheel/state/GLOSSARY.md; fly sync >/dev/null
check "sync 不覆蓋已存在的 GLOSSARY.md" "grep -q '^# GLOSSARY' .flywheel/state/GLOSSARY.md && tail -1 .flywheel/state/GLOSSARY.md | grep -qF '| 自動登出 | idle timeout |'"
check "R1/R2：派工有任務單用術語、原話留追溯、先查 GLOSSARY" "grep -q '^\*\*派工\*\*.*術語.*原話.*追溯.*GLOSSARY.md.*（H-009 R1、R2）$' '$AB'"
check "R3/R4：對使用者有白話在前術語在括號、程度記 GLOSSARY 不出題" "grep -A8 '^\*\*對使用者\*\*' '$AB' | grep '（H-009 R3、R4）$' | grep '白話在前' | grep '括號' | grep 'GLOSSARY.md' | grep -q '不出題'"
check "狀態檔清單列出 GLOSSARY.md" "grep '^\*\*狀態檔\*\*' '$AB' | grep -qF '\`GLOSSARY.md\`'"
check "R1：兩份任務單範本的追溯下有原話" "grep -A1 '^- 追溯：' '$SRC/kit/templates/tasks/_TEMPLATE.md' | grep -q '^- 原話：.*（H-009 R1）$' && grep -A1 '^- 追溯：' '$SRC/state/tasks/_TEMPLATE.md' | grep -q '^- 原話：.*（H-009 R1）$'"
check "switch：換線待接不再說放在最前面（H-008 提醒更前面）" "! grep -q '放在最前面' '$SRC/kit/skills/switch/SKILL.md' && grep -q '換線待接.*fly 現況.*之前.*H-008' '$SRC/kit/skills/switch/SKILL.md'"

echo "== T4n H-008 補完：推送失敗做法、hook 出錯紀錄、完成沒驗收紅燈（R5～R7）"
HO="$SRC/kit/skills/handoff/SKILL.md"
check "R5-例1：handoff 推送失敗間隔 2、4、8、16 秒重試最多 4 次" "grep -q '2、4、8、16 秒.*最多 4 次' '$HO'"
check "R5-例2：仍失敗寫 STATE 換線待接「未推送：分支、N 個提交、錯誤一句話」並回報" "grep '換線待接' '$HO' | grep -qF '未推送：分支、N 個提交、錯誤一句話'"
check "R5-例3：遠端有新提交先合併、不強制推送、衝突寫 OQ" "grep '先合併' '$HO' | grep '不強制推送' | grep -q '衝突.*OQ'"
mkproj; fly install --profile core >/dev/null
EL=.flywheel/run/hook-errors.log; LK=.flywheel/run/lead.json
mkdir -p .flywheel/run; rm -rf $LK; mkdir $LK
OUT="$(echo '{"session_id":"sid-x"}' | python3 .flywheel/bin/flywheel.py hook stop 2>&1)"; RC=$?
check "R6-例1：stop hook 出例外 → 照樣放行、不輸出、exit 0" "[ $RC -eq 0 ] && [ -z \"\$OUT\" ]"
check "R6-例1：hook-errors.log 加一行「時間 stop 錯誤類型: 訊息」" "[ \$(wc -l < $EL) -eq 1 ] && grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2} stop [A-Za-z]+Error: .+' $EL"
python3 -c "
import datetime as d
t=(d.datetime.now()-d.timedelta(days=1)).isoformat(timespec='seconds')
open('$EL','w').write(''.join(f'{t} permission ValueError: old {i}\n' for i in range(25)))"
echo '{"session_id":"sid-x"}' | python3 .flywheel/bin/flywheel.py hook stop >/dev/null 2>&1
check "R6-例1：只留最近 20 行（最後一行是新的）" "[ \$(wc -l < $EL) -eq 20 ] && tail -1 $EL | grep -q ' stop ' && ! grep -q 'old [0-4]\$' $EL"
rmdir $LK
python3 - <<'P'
import datetime as d
n = d.datetime.now()
f = lambda **k: (n - d.timedelta(**k)).isoformat(timespec='seconds')
open('.flywheel/run/hook-errors.log', 'w').write(
    f"{f(days=10)} stop OSError: too old\nbroken line\n{f(days=2)} session-start KeyError: 'x'\n{f(hours=1)} stop IsADirectoryError: lead.json\n")
open(__import__('os').environ['FWTMP']+'/h8n_last.txt', 'w').write((n - d.timedelta(hours=1)).strftime('%Y-%m-%d %H:%M'))
P
HEMSG="⚠ fly 的 hook 最近出錯 2 次（最後：stop，$(cat $FWTMP/h8n_last.txt)）：細節在 .flywheel/run/hook-errors.log"
lock a1b2c3d4e5f6 3; ss '{"source":"startup","session_id":"sid-y"}' > $FWTMP/h8n_s1.txt; RC=$?
check "R6-例2：7 天內 2 筆 → ⚠ 區印 hook 出錯提醒（超過 7 天與壞行不算）" "[ $RC -eq 0 ] && grep -qxF '$HEMSG' $FWTMP/h8n_s1.txt"
check "R6-例2：排在 H-008 既有 ⚠ 行之後、fly 現況之前" "[ \"\$(sed -n 2p $FWTMP/h8n_s1.txt)\" = '⚠ 另一段對話（a1b2c3d4）3 分鐘前$LOCKMSG' ] && [ \"\$(sed -n 3p $FWTMP/h8n_s1.txt)\" = '$HEMSG' ]"
printf '# STATE\n\n## 換線待接\n\n- 第一句：測試\n' > .flywheel/state/STATE.md
echo '{"source":"compact","session_id":"sid-y"}' | python3 .flywheel/bin/flywheel.py hook session-start > $FWTMP/h8n_s2.txt
check "R6-例2：在換線待接之前" "[ \$(grep -nF '$HEMSG' $FWTMP/h8n_s2.txt | cut -d: -f1) -lt \$(grep -n '換線待接' $FWTMP/h8n_s2.txt | head -1 | cut -d: -f1) ]"
python3 -c "
import datetime as d
open('$EL','w').write((d.datetime.now()-d.timedelta(days=8)).isoformat(timespec='seconds')+' stop OSError: x\n')"
ss '{"source":"startup","session_id":"sid-y"}' > $FWTMP/h8n_s3.txt
check "R6-例3：紀錄都超過 7 天 → 不提醒" "! grep -q 'hook 最近出錯' $FWTMP/h8n_s3.txt && grep -q 'fly 現況' $FWTMP/h8n_s3.txt"
rm -f $EL; ss '{"source":"startup","session_id":"sid-y"}' > $FWTMP/h8n_s4.txt
check "R6-例3：沒有紀錄 → 不提醒" "! grep -q 'hook 最近出錯' $FWTMP/h8n_s4.txt && grep -q 'fly 現況' $FWTMP/h8n_s4.txt"
mkdir $EL; rm -rf $LK; mkdir $LK
OUT="$(echo '{"session_id":"sid-z"}' | python3 .flywheel/bin/flywheel.py hook stop 2>&1)"; RC=$?
ss '{"source":"startup","session_id":"sid-z"}' > $FWTMP/h8n_s5.txt 2>&1; RC2=$?
check "R6-例3：紀錄檔寫不進去 → stop 照樣放行不輸出、session-start 照常輸出、exit 0" "[ $RC -eq 0 ] && [ -z \"\$OUT\" ] && [ $RC2 -eq 0 ] && grep -q 'fly 現況' $FWTMP/h8n_s5.txt && ! grep -q 'Traceback\|hook 最近出錯' $FWTMP/h8n_s5.txt"
rmdir $EL $LK
python3 - <<'P'
import json
p = '.flywheel/project.json'; c = json.load(open(p)); c['commands']['check_fast'] = 'true'
json.dump(c, open(p, 'w'), ensure_ascii=False, indent=2)
P
dtask() { mkdir -p "$(dirname ".flywheel/state/tasks/$1.md")"; printf '# %s：測試\n\n- 狀態：%s\n\n## 結果（執行者填寫）\n\n- 改動的檔案：x\n%s\n## 驗收（lead 依 verifier 回報填寫）\n\n- 結論：%s\n' "$(basename "$1")" "$2" "$3" "$4" > ".flywheel/state/tasks/$1.md"; }
R7MSG="標了完成但沒有驗收通過的紀錄：先請獨立 verifier 驗收"
dtask T-030 完成 "- 證據：fly check 通過" ""; fly check --fast > $FWTMP/h8n_c1.txt 2>&1; RC=$?
check "R7-例1：完成、驗收沒有「通過」→ 紅燈並印提醒（結果區的「通過」不算）" "[ $RC -ne 0 ] && grep -qxF 'T-030 $R7MSG' $FWTMP/h8n_c1.txt"
dtask T-029 完成 "" "退回"; fly check --fast > $FWTMP/h8n_c2.txt 2>&1; RC=$?
check "R7：多張不合格各印一行、依檔名排序" "[ $RC -ne 0 ] && [ \"\$(grep -F '$R7MSG' $FWTMP/h8n_c2.txt | cut -c1-5 | tr '\n' ' ')\" = 'T-029 T-030 ' ]"
dtask T-029 完成 "" "通過（2026-12-12）"; dtask T-030 完成 "" "退回 1（原因）；第 2 輪通過"; fly check --fast > $FWTMP/h8n_c3.txt 2>&1; RC=$?
check "R7-例2：驗收結論「通過」或「退回 1 … 通過」→ 綠燈" "[ $RC -eq 0 ] && ! grep -q '$R7MSG' $FWTMP/h8n_c3.txt"
dtask T-030 完成 "- 驗收：第 1 次退回；修正後第 2 次通過" ""; check "R7：早期寫在結果區的「- 驗收：…通過」也算" "fly check --fast"
dtask T-031 進行中 "" ""; dtask T-032 待驗收 "" ""; dtask archive/T-033 完成 "" ""
check "R7-例3：進行中、待驗收、archive 不檢查" "fly check --fast"
printf '# T-xxx：範本\n\n- 狀態：完成\n' > .flywheel/state/tasks/_TEMPLATE.md; check "R7：_TEMPLATE 不檢查" "fly check --fast"
python3 - <<'P'
import json
p = '.flywheel/project.json'; c = json.load(open(p)); c['commands']['check_fast'] = 'false'
json.dump(c, open(p, 'w'), ensure_ascii=False, indent=2)
P
check "R7：任務單都合格時快速檢查指令照常決定結果" "! fly check --fast"

echo "== T4o 建議與決定前的判斷法（H-010 R1～R5）"
mkproj; fly install --profile core >/dev/null
P10='{"session_id":"p10","prompt":"要不要把圖放進 repo？"}'
echo "$P10" | fly hook prompt > $FWTMP/h10_p1.txt 2>&1; RC=$?
check "R1-例1：hook prompt 印提醒（先列選項、H-010），exit 0（T-029：刪掉給 agent 標記，第 1 行就是提醒；含「要不要」多一行 B 類）" "[ $RC -eq 0 ] && [ \$(wc -l < $FWTMP/h10_p1.txt) -eq 2 ] && sed -n 1p $FWTMP/h10_p1.txt | grep -q '先列選項'  && grep -q '從零設計' $FWTMP/h10_p1.txt && grep -q 'H-010' $FWTMP/h10_p1.txt"
echo '{壞掉的 json' | fly hook prompt > $FWTMP/h10_p2.txt 2>&1; RC=$?
check "R1：stdin 是壞 JSON 也 exit 0、不出 Traceback" "[ $RC -eq 0 ] && grep -q '先列選項' $FWTMP/h10_p2.txt && ! grep -q Traceback $FWTMP/h10_p2.txt"
fly hook prompt < /dev/null > $FWTMP/h10_p3.txt 2>&1; RC=$?
check "R1：沒有 stdin 也 exit 0" "[ $RC -eq 0 ] && grep -q '先列選項' $FWTMP/h10_p3.txt"
H10S="import json;c=json.load(open('.claude/settings.json'));h=c['hooks'];assert c['model']=='x';assert any('echo mine' in json.dumps(g) for g in h['PostToolUse']);assert all(e in h for e in ('SessionStart','Stop','PreCompact','PermissionRequest'));u=[g for g in h['UserPromptSubmit'] if 'flywheel.py' in json.dumps(g)];assert len(u)==1 and u[0]['hooks'][0]['command'].endswith('hook prompt')"
check "R1：install 後 settings 有 UserPromptSubmit，原有 hook 與設定仍在" "python3 -c \"$H10S\""
fly sync >/dev/null
check "R1：sync 後 UserPromptSubmit 不重複，原有 hook 與設定仍在" "python3 -c \"$H10S\""
fly install --profile core --no-hooks >/dev/null
check "R1：--no-hooks 移除 UserPromptSubmit" "python3 -c \"import json;assert 'UserPromptSubmit' not in json.load(open('.claude/settings.json')).get('hooks',{})\""
fly install --profile core >/dev/null
AB="$SRC/kit/agents-block.md"
check "R2～R5：agents-block 決策分級後有判斷法（從零設計、依：、只有他知道、src）" "grep '^- 決策分級：' '$AB' | grep '從零設計' | grep '三年後' | grep '依：' | grep '只有他知道' | grep -qF '（src: 人：adam 2026-12-12；F-026）'"
check "R2～R5：install 後 AGENTS.md 也有判斷法" "grep '從零設計' AGENTS.md | grep -qF '（src: 人：adam 2026-12-12；F-026）'"

echo "== T4p 依 E1／E2／E4 評測修正（T-026）"
rm -rf "$W"; mkdir -p "$W"; cd "$W"; kitcopy
CLAUDECODE=1 fly install --profile core > $FWTMP/e_i1.txt
check "1：沒有 .claude／CLAUDE.md 但 CLAUDECODE 有值 → target claude" "grep -q '\"target\": \"claude\"' .flywheel/manifest.json && [ -d .claude/skills/fly-resume ]"
check "1：install 印出選定的 target 與換用方法" "grep -F 'target' $FWTMP/e_i1.txt | grep -F 'claude' | grep -qF '要換用 \`--target claude|generic\`'"
rm -rf "$W"; mkdir -p "$W"; cd "$W"; kitcopy
CLAUDECODE= fly install --profile core > $FWTMP/e_i2.txt
check "1：CLAUDECODE 空字串 → 仍判 generic" "grep -q '\"target\": \"generic\"' .flywheel/manifest.json && grep -qF '要換用 \`--target claude|generic\`' $FWTMP/e_i2.txt"
AB="$SRC/kit/agents-block.md"
check "2：agents-block 第 3 行說明 shell 沒有 fly 指令、打完整寫法、單獨執行" "sed -n 3p '$AB' | grep -F 'shell 裡沒有 \`fly\` 指令' | grep -F 'python3 .flywheel/bin/flywheel.py <指令>' | grep -qF '不接 \`|\`、\`&&\`'"
check "8：agents-block 第 30 行不知所措：最多 3 行、回 1／回 2、取代最後一行" "sed -n 30p '$AB' | grep -F '不知所措' | grep -F '最多 3 行' | grep -F '回 1：' | grep -F '回 2：' | grep -qF '取代最後一行'"
check "9（T-027 改寫半句）：決策分級 B 類寫進 DECISIONS" "grep '^- 決策分級：' '$AB' | grep -F 'B（可逆的技術選擇）' | grep -qF '寫進 \`DECISIONS.md\`'"
check "2／8／9：agents-block 仍在 60 行以內" "[ \$(wc -l < '$AB') -le 60 ]"
mkproj; fly install --profile core >/dev/null
check "7：摘要用「任務單：」標籤" "fly status | grep -q '^任務單：' && ! fly status | grep -q '^任務：'"
fly hook session-start < /dev/null > $FWTMP/e_s1.txt
check "6（T-027 改成分流）：session-start 最後一行提到 brief 與 resume" "tail -1 $FWTMP/e_s1.txt | grep -F brief | grep -qF resume"
check "2：session-start 說明一次 fly 的完整寫法" "[ \$(grep -c 'shell 裡沒有 \`fly\` 指令' $FWTMP/e_s1.txt) -eq 1 ] && grep 'shell 裡沒有' $FWTMP/e_s1.txt | grep -qF 'python3 .flywheel/bin/flywheel.py'"
check "3：check_fast 沒設 → 不印快速檢查" "! grep -q '快速檢查' $FWTMP/e_s1.txt"
check "4：非 git 目錄 → 不印未提交提示" "! grep -q '工作區有' $FWTMP/e_s1.txt"
setcf() { python3 - "$1" <<'P'
import json, sys
p = '.flywheel/project.json'; c = json.load(open(p)); c['commands']['check_fast'] = sys.argv[1]
json.dump(c, open(p, 'w'), ensure_ascii=False, indent=2)
P
}
setcf true; fly hook session-start < /dev/null > $FWTMP/e_s2.txt
check "3：check_fast 通過 → 摘要印「快速檢查：綠」" "grep -qxF '快速檢查：綠' $FWTMP/e_s2.txt"
setcf 'exit 3'; fly hook session-start < /dev/null > $FWTMP/e_s3.txt; RC=$?
check "3：check_fast 失敗 → 「快速檢查：紅（exit 3）」，開場不擋" "[ $RC -eq 0 ] && grep -qxF '快速檢查：紅（exit 3）' $FWTMP/e_s3.txt"
setcf 'sleep 5'
check "3：逾時 → 印超時提示" "python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;f.SS_CHECK_TIMEOUT=1;assert f.check_fast_line()=='快速檢查超時，請手動執行'\""
rm -f .flywheel/run/hook-errors.log
check "3：例外不擋開場、記進 hook-errors.log" "python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f
def boom(*a): raise OSError('x')
f.run_tree=boom;assert f.check_fast_line()==''\" && grep -q 'session-start OSError' .flywheel/run/hook-errors.log"
setcf ''
g init -q; g add -A; g commit -q -m init
fly hook session-start < /dev/null > $FWTMP/e_g0.txt
check "4：git 工作區乾淨 → 不印" "! grep -q '工作區有' $FWTMP/e_g0.txt"
echo a > a.txt; echo b > b.txt; fly hook session-start < /dev/null > $FWTMP/e_g1.txt
check "4：2 個未追蹤檔 → 摘要印未提交提示" "grep -qxF '工作區有 2 個未提交的檔案：交接可能沒寫到，先 \`git status\` 確認' $FWTMP/e_g1.txt"
rm a.txt b.txt
printf '# T-040：測試\n\n- 狀態：進行中\n- 擁有者：lead（主 session）\n' > .flywheel/state/tasks/T-040.md; tcommit T-040 30
printf '# T-041：測試\n\n- 狀態：進行中\n- 擁有者：fly-implementer 子代理\n' > .flywheel/state/tasks/T-041.md; tcommit T-041 30
nxt > $FWTMP/e_n1.txt
check "5：擁有者含 lead → 交接可能過時、用 git diff 比對" "grep -qxF 'T-040 已 30 小時沒更新：交接可能過時，先用 git diff 比對任務單的交接區；不論這輪是否做完，回報第一行都要寫出『T-040 已 30 小時沒更新』' $FWTMP/e_n1.txt"
check "5：其他擁有者 → 原句" "grep -qxF 'T-041 已 30 小時沒更新：確認執行者結果，或重派' $FWTMP/e_n1.txt"
desc() { sed -n '2,4p' "$SRC/kit/skills/$1/SKILL.md" | grep '^description:' | cut -c14-; }
check "10：oq description 開頭是使用者原話" "desc oq | grep -q '^使用者說『不確定』『要問一下別人』'"
check "10：decision-card description 開頭是使用者原話" "desc decision-card | grep -q '^使用者問『要不要…』『先做 A 還是 B』'"
check "10：resume description 開頭是使用者原話" "desc resume | grep -q '^使用者說『我回來了』『上次做到哪』'"
check "10：brief description 開頭是使用者原話" "desc brief | grep -q '^使用者問『現在怎樣』『進度』'"
check "11：kit 規則行數 ≤ 1063（原 1053 +10；VERSION 改由 T4q 檢查）" "[ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC'/kit/agents-block.md | wc -l) -le 1063 ]"

echo "== T4q 評測第二輪修正（T-027）"
AB="$SRC/kit/agents-block.md"
check "1：agents-block 刪掉「不要請使用者去讀教學文件或網頁」，保留唯一入口" "! grep -qF '不要請使用者去讀教學文件或網頁' '$AB' && grep -qF '學這套做法的唯一入口是對話' '$AB'"
check "2：問題上限：使用者要你一次問完也一樣，其餘寫成 OQ 帶預設" "grep -F '每次最多問 3 個問題' '$AB' | grep -qF '使用者要你一次問完也一樣，其餘寫成 OQ 帶預設'"
check "3：B 類直接採用、回覆『已決定 X，可推翻』、不說『等你點頭』，取代 T-026 半句" "grep '^- 決策分級：' '$AB' | grep -F 'B（可逆的技術選擇）直接採用並寫進 \`DECISIONS.md\`' | grep -F '回覆說『已決定 X，可推翻』' | grep -F '不說『等你點頭』' | grep -vqF '要不要換成 X'"
check "9：「對使用者」第一條：工具呼叫之間也用他的語言；資料不上傳外部服務除非明確同意" "sed -n '/^\*\*對使用者\*\*/,/^\$/p' '$AB' | sed -n 2p | grep -F '工具呼叫之間的說明也用他的語言' && sed -n '/^\*\*對使用者\*\*/,/^\$/p' '$AB' | grep -qF '他的資料（檔案、客戶資料）不上傳到外部服務，除非他明確同意'"
check "10：agents-block ≤60 行（VERSION 改由 T4r 檢查）" "[ \$(wc -l < '$AB') -le 60 ]"
mkproj; fly install --profile core >/dev/null
R8='使用者看起來卡住了，照這樣回：『現在在＿＿。回 1：＿＿／回 2：＿＿』。這輪先不改程式碼。'  # T-030 改寫：拿掉代號；T-032 改成範本句
hp() { echo "$1" | fly hook prompt > $FWTMP/q_p.txt 2>&1; }
hp '{"prompt":"嗯"}'; check "4：prompt ≤3 字 → 原提醒＋R8 一行（T-029 刪標記）" "[ \$(wc -l < $FWTMP/q_p.txt) -eq 2 ] && sed -n 1p $FWTMP/q_p.txt | grep -q '先列選項' && sed -n 2p $FWTMP/q_p.txt | grep -qxF '$R8'"
hp '{"prompt":" 好 的 呢 "}'; check "4：去掉空白後 3 字 → 印 R8" "sed -n 2p $FWTMP/q_p.txt | grep -qxF '$R8'"
for w in 我有點亂了啦 這些我看不懂耶 你現在到底在幹嘛 好喔那然後勒 我也不知道要選哪個; do
  hp "{\"prompt\":\"$w\"}"; check "4：含關鍵詞「$w」→ 印 R8（T-060：H-011 S19 的調強度行不計）" "[ \$(grep -vc '調輔助強度' $FWTMP/q_p.txt) -eq 2 ] && grep -qxF '$R8' $FWTMP/q_p.txt"
done
hp '{"prompt":"把圖放進 repo 吧"}'; check "4：一般句子 → 只有原提醒（T-028：原例句含「要不要」改觸發 B 類，見 T4r；T-029 刪標記）" "[ \$(wc -l < $FWTMP/q_p.txt) -eq 1 ] && ! grep -qF '卡住了' $FWTMP/q_p.txt"
for w in 嗯 '？' 然後呢 '然後?' 我有點亂了 看不懂 你在幹嘛; do
  hp "{\"prompt\":\"$w\"}"; check "4（T-031）：真的卡住「$w」→ 仍印 R8" "grep -qxF '$R8' $FWTMP/q_p.txt"
done
for w in 接著做 繼續 繼續做 好 OK ' 好 的 ' 'ok。' 沒問題; do
  hp "{\"prompt\":\"$w\"}"; check "4（T-031）：接續語「$w」→ 不印 R8" "[ \$(wc -l < $FWTMP/q_p.txt) -eq 1 ] && ! grep -qF '卡住了' $FWTMP/q_p.txt"
done
hp '{"prompt":"我想要先把登入頁做好，然後再處理報表匯出的部分，最後補上測試"}'; check "4（T-031）：>20 字含「然後」的需求描述 → 不印 R8" "[ \$(wc -l < $FWTMP/q_p.txt) -eq 1 ] && ! grep -qF '卡住了' $FWTMP/q_p.txt"
hp '{"session_id":"x"}'; check "4：沒有 prompt 欄位 → 不多印" "[ \$(wc -l < $FWTMP/q_p.txt) -eq 1 ]"
hp '{壞掉'; check "4：壞 JSON → 不多印、exit 0" "[ \$(wc -l < $FWTMP/q_p.txt) -eq 1 ] && ! grep -q Traceback $FWTMP/q_p.txt"
hp '{"prompt":123}'; check "4：prompt 不是字串 → 不多印" "[ \$(wc -l < $FWTMP/q_p.txt) -eq 1 ] && ! grep -q Traceback $FWTMP/q_p.txt"
fly hook session-start < /dev/null > $FWTMP/q_s1.txt
check "7：session-start 第一行標給 agent 看" "[ \"\$(head -1 $FWTMP/q_s1.txt)\" = '（給 agent 看，回覆使用者時改寫成白話，不要原樣貼）' ]"
check "6：session-start 最後一行依問進度／接著做分流" "[ \"\$(tail -1 $FWTMP/q_s1.txt)\" = '使用者問進度就用 brief 回報；說接著做或剛開場就先做 resume；回報後才改程式碼' ]"
g init -q; echo a > a.txt; fly hook session-start < /dev/null > $FWTMP/q_g0.txt
check "8：全新專案（沒有任何 commit）→ 不印未提交提示" "! grep -q '工作區有\|還沒提交' $FWTMP/q_g0.txt"
g add -A; g commit -q -m init; echo b > b.txt; echo c > c.txt; fly hook session-start < /dev/null > $FWTMP/q_g1.txt
check "8：有 commit、2 個未追蹤檔 → 只有一行未提交提示（T-026 寫法），沒有舊 ⚠ 行" "[ \$(grep -c '未提交\|還沒提交' $FWTMP/q_g1.txt) -eq 1 ] && grep -qxF '工作區有 2 個未提交的檔案：交接可能沒寫到，先 \`git status\` 確認' $FWTMP/q_g1.txt"
rm b.txt c.txt
printf '# T-050：測試\n\n- 狀態：進行中\n- 擁有者：lead（主 session）\n' > .flywheel/state/tasks/T-050.md; tcommit T-050 30
check "5：lead 擁有的停滯訊息要求回報第一行轉述" "nxt | grep -qxF 'T-050 已 30 小時沒更新：交接可能過時，先用 git diff 比對任務單的交接區；不論這輪是否做完，回報第一行都要寫出『T-050 已 30 小時沒更新』'"

echo "== T4r 評測第三輪修正（T-028）"
mkproj; fly install --profile core >/dev/null
RB='這可能是可以反悔的技術選擇：直接採用並寫進 `DECISIONS.md`，回覆說『已決定…，可推翻』，不等點頭；只有方向、花錢、不可逆的事才做成選項讓他選'  # T-030 改寫：拿掉代號
RQ='即使他要你一次問完，也照這樣回：『先回這 3 題就好：1…2…3…。其餘 N 題我已記進待確認問題（`OQ.md`），都先用預設做，你想看再說。』每題附預設與期限寫進 `OQ.md`'  # T-030 改寫；T-032 改成範本
for w in 要不要改成SQLite 這兩個哪個好 我們該用什麼資料庫 換成PostgreSQL吧 改用YAML可以嗎; do
  hp "{\"prompt\":\"$w\"}"; check "1：含「$w」→ 印 B 類提醒" "grep -qxF \"\$RB\" $FWTMP/q_p.txt"
done
hp '{"prompt":"把圖放進 repo 吧"}'; check "1／2：一般句子 → 不印 B 類、一次問完提醒（T-030 提醒改寫）" "! grep -qF '技術選擇：直接採用' $FWTMP/q_p.txt && ! grep -qF '先回這 3 題就好' $FWTMP/q_p.txt"
for w in 你一次問完吧 有問題全部問 不清楚的都問 一次問清楚再做; do
  hp "{\"prompt\":\"$w\"}"; check "2：含「$w」→ 印一次問完提醒" "grep -qxF \"\$RQ\" $FWTMP/q_p.txt"
done
for i in '{"prompt":"把圖放進 repo 吧"}' '{"prompt":"嗯"}' '{壞掉' '{"prompt":123}'; do
  hp "$i"; check "3（T-029 改）：$i → 第一行就是判斷法提醒，沒有給 agent 的標記" "head -1 $FWTMP/q_p.txt | grep -q '先列選項'"
done
hp '{"prompt":"然後要不要換成 SQLite？一次問完"}'
check "3：同一則可同時印多條偵測提醒（原提醒＋R8＋B＋一次問完；T-029 刪標記）" "[ \$(wc -l < $FWTMP/q_p.txt) -eq 4 ] && grep -qxF \"\$R8\" $FWTMP/q_p.txt && grep -qxF \"\$RB\" $FWTMP/q_p.txt && grep -qxF \"\$RQ\" $FWTMP/q_p.txt"
g init -q; g add -A; g commit -q -m init
printf '# T-060：測試\n\n- 狀態：進行中\n- 擁有者：lead（主 session）\n' > .flywheel/state/tasks/T-060.md; tcommit T-060 30
check "4：lead 擁有的停滯訊息尾句「不論這輪是否做完」" "nxt | grep -qxF 'T-060 已 30 小時沒更新：交接可能過時，先用 git diff 比對任務單的交接區；不論這輪是否做完，回報第一行都要寫出『T-060 已 30 小時沒更新』'"
RS="$SRC/kit/skills/resume/SKILL.md"
check "5：resume「回報」一節開頭說回報本身 ≤12 行" "sed -n '/^## 回報/,/^## /p' '$RS' | sed -n '2,3p' | grep -qF '回報本身 ≤12 行（不含表格外的程式碼區塊），超過就把細節留在檔案、只回結論'"
check "5：resume SKILL.md ≤51 行（原 43 行；T-028 +2、T-029 範本 ≤+6）" "[ \$(wc -l < '$RS') -le 51 ]"
mkproj; fly install --profile core >/dev/null
NONE='還沒有任何需求：直接說一句你想做的事，不必想清楚'
WORK='STATE 有進行中的工作：說「繼續」照 STATE 的下一步做'
check "6：沒有假設卡、STATE 是範本 → 原句" "nxt | grep -qxF '$NONE' && ! nxt | grep -qF 'STATE 有進行中的工作'"
sed -i 's/^- 本輪目標：.*/- 本輪目標：讓店長能匯出庫存表/' .flywheel/state/STATE.md
check "6：本輪目標有值 → 改印繼續、不印原句" "nxt | grep -qxF '$WORK' && ! nxt | grep -qF '還沒有任何需求'"
sed -i 's/^- 本輪目標：.*/- 本輪目標：<一句話>/; s/^| — | — | — | — | — |$/| 庫存匯出 | lead | main | 進行中 | 寫匯出 |/' .flywheel/state/STATE.md
check "6：「進行中」表有列 → 改印繼續" "nxt | grep -qxF '$WORK' && ! nxt | grep -qF '還沒有任何需求'"

echo "== T4s 評測第五輪修正（T-029）"
mkproj; fly install --profile core >/dev/null
for i in '{"prompt":"把圖放進 repo 吧"}' '{"prompt":"嗯"}' '{壞掉' '{"prompt":123}' '{"prompt":"然後要不要換成 SQLite？一次問完"}'; do
  hp "$i"; check "1：$i → 沒有談論提醒本身的開頭行（不要提／給 agent／照做即可），第一行就是提醒" "! grep -qE '不要提|給 agent|照做即可' $FWTMP/q_p.txt && head -1 $FWTMP/q_p.txt | grep -q '先列選項'"
done
KH='照做前先核對，對不上就標〔已過時 日期〕'
fly hook session-start < /dev/null > $FWTMP/s5_k0.txt
check "2：範本 KNOWHOW（沒有路徑）→ 不印 KNOWHOW 提醒" "! grep -q 'KNOWHOW 第' $FWTMP/s5_k0.txt && ! grep -q '另有 .* 條 KNOWHOW' $FWTMP/s5_k0.txt"
mkdir -p src/lib; : > src/lib/real.py
cat > .flywheel/state/KNOWHOW.md <<'K'
# KNOWHOW

## 怎麼執行

- 跑 `fly check`；測試在 `src/lib/real.py`、`./src/app.py`（T-1）
- 舊做法用 `python3 test/run_all.py` 跑全部（T-2，E2 夾具原句）
- 更舊的 `old/gone.py`（T-3）〔已過時 2026-12-01〕
- 指令 `git status --porcelain`、`g -c user.name/-c user.email/-c x=1`、`str.replace`、`0.9.17`、`/autocompact`、`T-*.md`、`<名稱>/x.md` 都不算；只有檔名的 `nothere.md`、`hook-errors.log` 不檢查；`kit/VERSION`（相對 .flywheel）存在；`.flywheel/run/lead.json` 是執行期檔案不檢查
- 缺 `a/1.md`、`b/2.md`
- 缺 `c/3.md`
- 缺 `d/4.md`

| 事情 | 次數 | 下一步 |
| --- | --- | --- |
| `table/x.md` | 1 | x |
K
fly hook session-start < /dev/null > $FWTMP/s5_k1.txt; grep 'KNOWHOW' $FWTMP/s5_k1.txt | sed 's/^/    /'
check "2：沒標已過時、路徑不存在 → 印第 N 條與路徑（反引號內含空白的指令也切開找路徑）" "grep -qxF 'KNOWHOW 第 2 條提到的 \`test/run_all.py\` 不存在：$KH' $FWTMP/s5_k1.txt && grep -qxF 'KNOWHOW 第 5 條提到的 \`a/1.md\` 不存在：$KH' $FWTMP/s5_k1.txt"
check "2：最多 3 條，多的印「另有 M 條」" "[ \$(grep -c '^KNOWHOW 第' $FWTMP/s5_k1.txt) -eq 3 ] && grep -qF 'KNOWHOW 第 5 條提到的 \`b/2.md\`' $FWTMP/s5_k1.txt && grep -qxF '另有 2 條 KNOWHOW 提到的路徑不存在' $FWTMP/s5_k1.txt"
check "2：存在的路徑、已過時條目、指令、非路徑、表格都不報" "! grep KNOWHOW $FWTMP/s5_k1.txt | grep -qE 'real.py|app.py|old/gone|user.name|porcelain|str.replace|0.9.17|autocompact|T-\*|名稱|nothere|hook-errors|kit/VERSION|run/lead|table/x'"
printf '# KNOWHOW\n\n- 用 `test/run_all.py`\n' > .flywheel/state/KNOWHOW.md
fly hook session-start < /dev/null > $FWTMP/s5_k2.txt
check "2：只有 1 條 → 不印「另有」" "[ \$(grep -c '^KNOWHOW 第 1 條' $FWTMP/s5_k2.txt) -eq 1 ] && ! grep -q '^另有' $FWTMP/s5_k2.txt"
rm .flywheel/state/KNOWHOW.md; fly hook session-start < /dev/null > $FWTMP/s5_k3.txt; RC=$?
check "2：沒有 KNOWHOW.md → 照常輸出、不出錯" "[ $RC -eq 0 ] && grep -q 'fly 現況' $FWTMP/s5_k3.txt && ! grep -q 'KNOWHOW 第\|Traceback' $FWTMP/s5_k3.txt"
fly hook session-start < /dev/null > $FWTMP/s5_o0.txt
check "3：沒有 open 的 OQ → 不印未結 OQ 一節" "! grep -q '未結 OQ' $FWTMP/s5_o0.txt"
cat >> .flywheel/state/OQ.md <<'O'
| OQ-001 | 主管能不能查整個部門的訂單資料以及所有子部門的歷史紀錄和匯出權限呢？ | 業務 | H-001 | 不能 | 王 | 2099-01-01 | open | |
| OQ-002 | 匯出格式？ | 業務 | H-001 | CSV | 王 | 2099-02-01 | open | |
| OQ-003 | 已答的問題 | 業務 | H-001 | x | 王 | 2099-01-01 | answered | 是 |
O
fly hook session-start < /dev/null > $FWTMP/s5_o1.txt; sed -n '/未結 OQ/,/^$/p' $FWTMP/s5_o1.txt | sed 's/^/    /'
check "3：每個 open OQ 一行：問題前 30 字（期限，逾期就照預設）" "grep -qxF -- '- OQ-001：主管能不能查整個部門的訂單資料以及所有子部門的歷史紀錄和匯出（期限 2099-01-01，逾期就照預設）' $FWTMP/s5_o1.txt && grep -qxF -- '- OQ-002：匯出格式？（期限 2099-02-01，逾期就照預設）' $FWTMP/s5_o1.txt && ! grep -q 'OQ-003' $FWTMP/s5_o1.txt"
for n in 4 5 6 7; do echo "| OQ-00$n | 問題$n | 業務 | H-001 | x | 王 | 2099-03-0$n | open | |" >> .flywheel/state/OQ.md; done
echo "| OQ-008 | 逾期的問題 | 業務 | H-001 | x | 王 | 2020-01-01 | open | |" >> .flywheel/state/OQ.md
fly hook session-start < /dev/null > $FWTMP/s5_o2.txt
check "3：最多 5 條、逾期的排最前面不會被截掉，其餘印「另有 M 條」" "[ \$(grep -c '^- OQ-00[0-9]：' $FWTMP/s5_o2.txt) -eq 5 ] && grep -m1 '^- OQ-00' $FWTMP/s5_o2.txt | grep -qF 'OQ-008：逾期的問題（期限 2020-01-01' && grep -qF '另有 2 條' $FWTMP/s5_o2.txt && ! grep -qF -- '- OQ-007：' $FWTMP/s5_o2.txt"
RB5="$(sed -n '/^## 回報/,/^## 不要做/p' "$SRC/kit/skills/resume/SKILL.md")"
check "4：resume 回報是固定範本：一句結論、表格 ≤5 列（任務／狀態／下一步）、異常一行、最後一行建議下一步" "echo \"\$RB5\" | grep -qF '| 任務 | 狀態 | 下一步 |' && echo \"\$RB5\" | grep -qF '最多 5 列' && echo \"\$RB5\" | grep -qF '一句結論' && echo \"\$RB5\" | grep -q '^異常：' && echo \"\$RB5\" | grep -qF '最後一行：建議的下一步'"
check "4：寫明超出的細節留在檔案" "echo \"\$RB5\" | grep -qF '超出的細節留在檔案'"
# 5：VERSION 改由 T4t 檢查（T-030）

echo "== T4t 評測第六輪修正（T-030）"
mkproj; fly install --profile core >/dev/null
SB='{"decision": "block", "reason": "回覆開頭是英文：請用使用者的語言重寫這則回覆，直接給結論，不要提到提醒或 hook"}'
python3 - <<'P2'  # 夾具：stop hook 的輸入與對話紀錄
import json
def tr(name, rows):
    with open(name, "w", encoding="utf-8") as f:
        for r in rows:
            print(json.dumps(r, ensure_ascii=False), file=f)
U = lambda c, **k: dict(type="user", message={"role": "user", "content": c}, **k)
A = lambda *b: {"type": "assistant", "message": {"role": "assistant", "content": list(b)}}
T = lambda t: {"type": "text", "text": t}
tr("zh.jsonl", [U("我有點亂了啦")])
tr("en.jsonl", [U("what is going on here?")])
tr("zh_tool.jsonl", [U("幫我看一下測試為什麼紅"), A(T("先跑測試。"), {"type": "tool_use", "id": "1", "name": "Bash", "input": {}}),
    U([{"type": "tool_result", "tool_use_id": "1", "content": "ok"}]), U("hook output", isMeta=True),
    A(T("Hook says: user may be overwhelmed; max 3 lines.\n現在在第 2 步。"))])
tr("zh_tool_ok.jsonl", [U("幫我看一下測試為什麼紅"), A(T("Let me run the tests first please now.")),
    U([{"type": "tool_result", "tool_use_id": "1", "content": "ok"}]), A(T("測試紅在第 3 項。\n回 1：修它"))])
def inp(name, **k):
    d = {"session_id": k.pop("sid", "s-" + name), "transcript_path": k.pop("tp", "zh.jsonl"), "hook_event_name": "Stop"}
    d.update(k); open(name + ".json", "w", encoding="utf-8").write(json.dumps(d, ensure_ascii=False))
EN = "Hook says: user may be overwhelmed; max 3 lines, two options.\n你現在在第 2 步。"
inp("b1", last_assistant_message=EN, stop_hook_active=False)
inp("b2", last_assistant_message="\n\n好的。\nUser is confused so I will give two options here")
inp("b3", tp="zh_tool.jsonl")
inp("n1", tp="en.jsonl", last_assistant_message=EN)
inp("n2", last_assistant_message="我跑了 `git status --porcelain and then fly check fast` 看結果。\n```\nthis is a long english code block line\n```\n都通過。")
inp("n3", last_assistant_message=EN, stop_hook_active=True)
inp("n4", last_assistant_message="現在在第 2 步。\n回 1：繼續\nThen we will do the rest of the steps later")
inp("n5", last_assistant_message="https://example.com/this/is/a/long/url 已更新\n.flywheel/state/tasks/T-030.md 改好了")
inp("n6", tp="zh_tool_ok.jsonl")
inp("n7", tp=".")
inp("n8", tp="nothere.jsonl")
P2
sh() { fly hook stop < "$1.json" > "$FWTMP/t5_$1.txt" 2>&1; echo $? > "$FWTMP/t5_$1.rc"; }
for c in b1 b2 b3 n1 n2 n3 n4 n5 n6 n7 n8; do sh $c; done
check "1：中文使用者＋前 2 行英文（last_assistant_message）→ 輸出 block JSON、exit 0" "[ \"\$(cat $FWTMP/t5_b1.rc)\" = 0 ] && [ \"\$(cat $FWTMP/t5_b1.txt)\" = '$SB' ]"
check "1：block 輸出是合法 JSON，decision=block" "python3 -c \"import json;d=json.load(open('$FWTMP/t5_b1.txt'));assert d['decision']=='block' and '不要提到提醒或 hook' in d['reason']\""
check "1：開頭空行不算，第 2 個非空行是英文 → 擋" "[ \"\$(cat $FWTMP/t5_b2.txt)\" = '$SB' ]"
check "1：沒有 last_assistant_message 時讀 transcript：跳過 tool_result 與 isMeta，取最後一則 assistant 文字 → 擋" "[ \"\$(cat $FWTMP/t5_b3.txt)\" = '$SB' ]"
check "1：英文使用者 → 不擋" "[ \"\$(cat $FWTMP/t5_n1.rc)\" = 0 ] && [ ! -s $FWTMP/t5_n1.txt ]"
check "1：中文開頭、英文只在反引號與程式碼區塊裡 → 不擋" "[ ! -s $FWTMP/t5_n2.txt ]"
check "1：stop_hook_active 為真 → 不擋" "[ \"\$(cat $FWTMP/t5_n3.rc)\" = 0 ] && [ ! -s $FWTMP/t5_n3.txt ]"
check "1：英文在第 3 個非空行 → 不擋" "[ ! -s $FWTMP/t5_n4.txt ]"
check "1：網址與路徑不算英文 → 不擋" "[ ! -s $FWTMP/t5_n5.txt ]"
check "1：transcript 最後一則 assistant 是中文（前面的英文不算）→ 不擋" "[ ! -s $FWTMP/t5_n6.txt ]"
check "1：transcript_path 是目錄、不存在 → 放行、exit 0、不輸出" "[ \"\$(cat $FWTMP/t5_n7.rc)\" = 0 ] && [ ! -s $FWTMP/t5_n7.txt ] && [ \"\$(cat $FWTMP/t5_n8.rc)\" = 0 ] && [ ! -s $FWTMP/t5_n8.txt ]"
echo '{壞掉' | fly hook stop > $FWTMP/t5_bad.txt 2>&1; RC=$?
check "1：壞 JSON → 放行、exit 0、不輸出" "[ $RC -eq 0 ] && [ ! -s $FWTMP/t5_bad.txt ]"
fly hook stop < b1.json >/dev/null 2>&1
check "1：擋下時 lead 鎖照樣更新成這段對話" "[ \"\$(python3 -c \"import json;print(json.load(open('.flywheel/run/lead.json'))['session'])\")\" = s-b1 ]"
EL=.flywheel/run/hook-errors.log; rm -f $EL
python3 -c "import json;open('w.json','w').write(json.dumps({'session_id':'w','last_assistant_message':123,'transcript_path':'zh.jsonl'}))"
fly hook stop < w.json > $FWTMP/t5_w.txt 2>&1; RC=$?
check "1：last_assistant_message 不是字串 → 放行、exit 0、不輸出" "[ $RC -eq 0 ] && [ ! -s $FWTMP/t5_w.txt ]"
for h in '{"prompt":"嗯"}' '{"prompt":"要不要換成 SQLite？一次問完"}'; do
  hp "$h"; check "2：$h → 偵測提醒（第 2 行起）不含代號（R8、A 類、B 類）與英文單字（反引號檔名除外）" "[ \$(wc -l < $FWTMP/q_p.txt) -ge 2 ] && ! sed 1d $FWTMP/q_p.txt | grep -qE 'R[0-9]|[AB] 類' && ! sed 1d $FWTMP/q_p.txt | sed 's/\`[^\`]*\`//g' | grep -qE '[A-Za-z]{2,}'"
done
RS="$SRC/kit/skills/resume/SKILL.md"; RB6="$(sed -n '/^## 回報/,/^## 不要做/p' "$RS")"
check "3：resume 範本固定一列「未結 OQ：逐條列編號與預設（沒有寫『無』）」" "echo \"\$RB6\" | grep -qF '未結 OQ：逐條列編號與預設（沒有寫『無』）'"
check "3：resume SKILL.md ≤50 行（原 48 行，T-030 ≤+2）" "[ \$(wc -l < '$RS') -le 50 ]"
# 4：VERSION 改由 T4u 檢查（T-032）

echo "== T4u 評測第八輪修正（T-032）"
mkproj; fly install --profile core >/dev/null
RQ8='即使他要你一次問完，也照這樣回：『先回這 3 題就好：1…2…3…。其餘 N 題我已記進待確認問題（`OQ.md`），都先用預設做，你想看再說。』每題附預設與期限寫進 `OQ.md`'
R88='使用者看起來卡住了，照這樣回：『現在在＿＿。回 1：＿＿／回 2：＿＿』。這輪先不改程式碼。'
hp '{"prompt":"你一次問完吧"}'; check "1：一次問完提醒直接給回覆範本（先回這 3 題就好、其餘 N 題記進 OQ 用預設）" "grep -qxF \"\$RQ8\" $FWTMP/q_p.txt"
hp '{"prompt":"嗯"}'; check "2：卡住提醒直接給範本句" "sed -n 2p $FWTMP/q_p.txt | grep -qxF \"\$R88\""
check "2：卡住提醒不含「3 行」字樣" "! grep -qF '3 行' $FWTMP/q_p.txt"
check "2：原始碼 LOST_REMINDER = 排版（等號兩側各一空格）" "grep -q '^LOST_REMINDER = \"' '$SRC/bin/flywheel.py'"
python3 - <<'P3'
import json
def inp(name, msg, user="我有點亂了啦", **k):
    open("u" + name + ".jsonl", "w", encoding="utf-8").write(json.dumps({"type": "user", "message": {"role": "user", "content": user}}, ensure_ascii=False) + "\n")
    d = {"session_id": "s-u" + name, "transcript_path": "u" + name + ".jsonl", "hook_event_name": "Stop", "last_assistant_message": msg}
    d.update(k); open("u" + name + ".json", "w", encoding="utf-8").write(json.dumps(d, ensure_ascii=False))
inp("b1", "Keep it to 3 lines.")
inp("b2", "\n\n\nDone, all 3 checks pass.\n\n")
inp("n1", "好的 OK")
inp("n2", "Keep it to 3 lines.", user="what now?")
inp("n3", "Keep it to 3 lines.", stop_hook_active=True)
inp("n4", "OK 3")
inp("n5", "`fly check` https://example.com/a/b .flywheel/state/x.md")
P3
for c in b1 b2 n1 n2 n3 n4 n5; do fly hook stop < u$c.json > $FWTMP/t6_$c.txt 2>&1; echo $? > $FWTMP/t6_$c.rc; done
check "3：中文使用者＋整則「Keep it to 3 lines.」→ 擋" "[ \"\$(cat $FWTMP/t6_b1.rc)\" = 0 ] && [ \"\$(cat $FWTMP/t6_b1.txt)\" = '$SB' ]"
check "3：整則英文、被數字切斷、前後空行 → 擋" "[ \"\$(cat $FWTMP/t6_b2.txt)\" = '$SB' ]"
check "3：「好的 OK」（有中文）→ 不擋" "[ ! -s $FWTMP/t6_n1.txt ]"
check "3：英文使用者 → 不擋" "[ \"\$(cat $FWTMP/t6_n2.rc)\" = 0 ] && [ ! -s $FWTMP/t6_n2.txt ]"
check "3：stop_hook_active 為真 → 不擋" "[ ! -s $FWTMP/t6_n3.txt ]"
check "3：英文單字 <3 個 → 不擋" "[ ! -s $FWTMP/t6_n4.txt ]"
check "3：只有反引號、網址、路徑 → 不擋" "[ ! -s $FWTMP/t6_n5.txt ]"
check "4：resume 範本「異常」行註明最多 3 條、多的留在檔案" "sed -n '/^## 回報/,/^## 不要做/p' '$SRC/kit/skills/resume/SKILL.md' | grep '^異常：' | grep -qF '最多 3 條，多的留在檔案'"
check "4：resume SKILL.md 仍 ≤50 行" "[ \$(wc -l < '$SRC/kit/skills/resume/SKILL.md') -le 50 ]"
# 5：VERSION 改由 T4v 檢查（T-033）

echo "== T4v 卸載與中途安裝的穩健性（T-033，specs/eval/2026-12-13-advisor-uninstall-adopt.md D1～D14）"
O="$(dirname "$W")/orig"; rm -rf "$O"; mkdir -p "$O"
noTB(){ ! grep -q Traceback "$1"; }
mkproj; fly install --profile core >/dev/null
python3 - <<'P' > $FWTMP/v_cmds.txt
import json
for ev, gs in json.load(open('.claude/settings.json'))['hooks'].items():
    for g in gs:
        for h in g['hooks']:
            if 'flywheel.py' in h['command']: print(ev + '\t' + h['command'])
P
check "D1：settings 有 6 個 fly hook 指令" "[ \$(wc -l < $FWTMP/v_cmds.txt) -eq 6 ]"
(export CLAUDE_PROJECT_DIR="$(wp)"; echo '{}' | bash -c "$(grep '^SessionStart' $FWTMP/v_cmds.txt | cut -f2-)" > $FWTMP/v_ss.txt 2>&1)
check "D1：kit 在時 session-start hook 照常輸出" "grep -q 'fly 現況' $FWTMP/v_ss.txt"
(export CLAUDE_PROJECT_DIR="$(wp)"; echo '{"prompt":"嗨"}' | bash -c "$(grep '^UserPromptSubmit' $FWTMP/v_cmds.txt | cut -f2-)" > $FWTMP/v_pr.txt 2>&1)
check "D1：kit 在時 prompt hook 照常印提醒" "grep -q '建議或決定前' $FWTMP/v_pr.txt"
python3 - <<'P2'
import json;p='.flywheel/project.json';c=json.load(open(p));c['commands']['check_fast']='python3 -c "import sys; sys.exit(1)"';c['paths']['source']=['src/*.py'];json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)
P2
echo "{\"tool_input\":{\"file_path\":\"$(wp)/src/app.py\"}}" | CLAUDE_PROJECT_DIR="$(wp)" bash -c "$(grep '^PostToolUse' $FWTMP/v_cmds.txt | cut -f2-)" > /dev/null 2>&1; D1PE=$?
check "D1：kit 在時 post-edit 檢查失敗仍 exit 2（包裝不吞結束碼）" "[ $D1PE -eq 2 ]"
mv .flywheel "$O/fw"; : > $FWTMP/v_d1.txt; D1RC=0
while IFS="$(printf '\t')" read -r ev cmd; do echo '{"prompt":"嗨","tool_input":{"file_path":"src/app.py"}}' | CLAUDE_PROJECT_DIR="$(wp)" bash -c "$cmd" >> $FWTMP/v_d1.txt 2>&1 || D1RC=1; done < $FWTMP/v_cmds.txt
check "D1：刪掉 .flywheel 後 6 個 hook 都 exit 0 且無輸出" "[ $D1RC -eq 0 ] && [ ! -s $FWTMP/v_d1.txt ]"
mv "$O/fw" .flywheel

mkproj; cp AGENTS.md CLAUDE.md "$O/"; fly install --profile full >/dev/null; rm .flywheel/manifest.json
fly uninstall --purge --yes > $FWTMP/v_d2.txt 2>&1
check "D2：無 manifest 的 purge 不丟 Traceback、.flywheel 已刪" "noTB $FWTMP/v_d2.txt && [ ! -d .flywheel ]"
check "D2：AGENTS.md、CLAUDE.md 剝掉區塊與 @AGENTS.md 引用後與安裝前相同" "cmp -s AGENTS.md '$O/AGENTS.md' && cmp -s CLAUDE.md '$O/CLAUDE.md'"
check "D2：settings 沒有 fly hook、保留使用者的 hook 與權限" "! grep -q flywheel.py .claude/settings.json && grep -q 'echo mine' .claude/settings.json && grep -q 'npm test' .claude/settings.json"
check "D2：與 kit 相同的 fly-* 投影移除、同名的使用者 skill 保留" "[ ! -d .claude/skills/fly-resume ] && [ ! -d .claude/agents ] && grep -q mine .claude/skills/fly-oq/SKILL.md && grep -q ours .claude/skills/tdd/SKILL.md"

mkproj; fly install --profile core >/dev/null; rm -rf .flywheel/manifest.json .flywheel/backup
fly install --profile core > $FWTMP/v_d3i.txt 2>&1; fly uninstall > $FWTMP/v_d3.txt 2>&1
check "D3：manifest 與 backup 遺失後重裝再卸載，共用檔還原成不含 fly 的內容" "cmp -s AGENTS.md '$O/AGENTS.md' && cmp -s CLAUDE.md '$O/CLAUDE.md' && ! grep -q flywheel.py .claude/settings.json"
check "D6：內容與 kit 相同的孤兒投影直接認領、卸載時移除" "! grep -q '衝突.*fly-resume' $FWTMP/v_d3i.txt && [ ! -d .claude/skills/fly-resume ]"

D4OK=0
for shape in '[]' '{"hooks": []}' '{"hooks": {"Stop": {}}}' '{"permissions": []}' '{"permissions": {"allow": "Bash(ls)"}}'; do
  mkproj; printf '%s\n' "$shape" > .claude/settings.json; cp .claude/settings.json "$O/s.json"
  fly install --profile core > $FWTMP/v_d4.txt 2>&1
  if noTB $FWTMP/v_d4.txt && grep -q 'settings.json.*跳過' $FWTMP/v_d4.txt && [ -f .flywheel/manifest.json ] && [ -f .claude/skills/fly-resume/SKILL.md ] && grep -q flywheel:begin AGENTS.md && cmp -s .claude/settings.json "$O/s.json"; then :; else D4OK=1; echo "    D4 失敗的形狀：$shape"; fi
done
check "D4：settings 形狀錯誤（5 種）不丟 Traceback、跳過 settings、其他檔照常、manifest 寫入" "[ $D4OK -eq 0 ]"
mkproj; printf '{"hooks": ' > .claude/settings.json; cp .claude/settings.json "$O/s.json"
fly install --profile core > $FWTMP/v_d5.txt 2>&1; fly uninstall > $FWTMP/v_d5u.txt 2>&1
check "D5：不合法 JSON 跳過且位元組不變（安裝與卸載）" "noTB $FWTMP/v_d5.txt && noTB $FWTMP/v_d5u.txt && grep -q '不是合法的 JSON' $FWTMP/v_d5.txt && cmp -s .claude/settings.json '$O/s.json'"

mkproj; fly install --profile core >/dev/null; echo "# 我改過" >> .claude/skills/fly-brief/SKILL.md
fly uninstall >/dev/null; fly install --profile core > $FWTMP/v_d6.txt 2>&1
check "D6：改過的投影卸載再裝會回報「孤兒，保留未動」且不覆蓋" "grep -q 'fly-brief.*孤兒，保留未動' $FWTMP/v_d6.txt && grep -q '我改過' .claude/skills/fly-brief/SKILL.md"

mkproj; printf '# CLAUDE\n\n規則見 AGENTS.md。\n' > CLAUDE.md; fly install --profile core >/dev/null
check "D7：CLAUDE.md 只提到 AGENTS.md 字樣仍加 @AGENTS.md 引用" "grep -q '^@AGENTS.md' CLAUDE.md"
printf '# CLAUDE\n\n規則見 AGENTS.md。\n' > CLAUDE.md; fly doctor > $FWTMP/v_d7.txt 2>&1
check "D7：doctor 在 CLAUDE.md 沒引用時報 ✗" "grep -q '✗.*CLAUDE.md' $FWTMP/v_d7.txt"

mkproj; touch .env.example
python3 - <<'P'
import json;p='.claude/settings.json';c=json.load(open(p));c['permissions']['allow'].append('Bash(git push *)');json.dump(c,open(p,'w'),indent=2)
P
fly install --profile core --dry-run > $FWTMP/v_d8d.txt 2>&1; fly install --profile core > $FWTMP/v_d8.txt 2>&1
check "D8：dry-run 列出權限衝突（既有 allow 對上 fly 的 ask）" "grep -q '權限衝突：保留你的設定' $FWTMP/v_d8d.txt && grep -qF 'Bash(git push *)' $FWTMP/v_d8d.txt"
check "D8：dry-run 列出 .env.* 會擋到 .env.example" "grep -qF '.env.example' $FWTMP/v_d8d.txt"
check "D8：衝突那條不加、使用者的 allow 保留" "python3 -c \"import json;c=json.load(open('.claude/settings.json'))['permissions'];assert 'Bash(git push *)' in c['allow'];assert 'Bash(git push *)' not in c.get('ask',[]);assert 'Edit(/.flywheel/project.json)' in c['ask']\""

mkproj; python3 - <<'P'
import json;p='.claude/settings.json';c=json.load(open(p));open(p,'w').write(json.dumps(c,indent=4)+'\n')
d=open('AGENTS.md','rb').read().replace(b'\n',b'\r\n');open('AGENTS.md','wb').write(d)
P
fly install --profile core >/dev/null
crlf(){ python3 -c "import sys;d=open(sys.argv[1],'rb').read();sys.exit(0 if d.count(b'\n')==d.count(b'\r\n')>0 else 1)" "$1"; }
check "D9：AGENTS.md 原本 CRLF，加區塊後全檔仍是 CRLF" "crlf AGENTS.md && grep -q flywheel:begin AGENTS.md"
check "D9：settings.json 保留原本 4 格縮排" "python3 -c \"import json;t=open('.claude/settings.json').read();assert t==json.dumps(json.loads(t),ensure_ascii=False,indent=4)+'\n'\""
printf '\r\n## 後加\r\n' >> AGENTS.md; fly uninstall >/dev/null
check "D9：改過後卸載（精準移除）AGENTS.md 仍是 CRLF、沒有區塊" "crlf AGENTS.md && ! grep -q flywheel:begin AGENTS.md && grep -q '後加' AGENTS.md"

mkproj; fly install --profile core >/dev/null; echo "# 我改過" >> .claude/skills/fly-brief/SKILL.md; snap . > $FWTMP/v_b.txt
fly uninstall --dry-run > $FWTMP/v_d10.txt 2>&1; snap . > $FWTMP/v_a.txt
check "D10：uninstall --dry-run 不寫入" "diff -q $FWTMP/v_b.txt $FWTMP/v_a.txt && [ -f .flywheel/manifest.json ]"
fly uninstall --force >/dev/null
check "D10：--force 刪掉改過的投影" "[ ! -d .claude/skills/fly-brief ]"

mkproj; fly install --profile core >/dev/null; mkdir -p .github/workflows
echo 'run: python3 .flywheel/bin/flywheel.py check' > .github/workflows/ci.yml; printf 'check:\n\tpython3 .flywheel/bin/flywheel.py check\n' > Makefile
python3 - <<'P'
import json;p='.claude/settings.json';c=json.load(open(p));c['permissions']['allow'].append('Bash(git commit *)');json.dump(c,open(p,'w'),indent=2)
P
fly uninstall > $FWTMP/v_d11.txt 2>&1
check "D11：卸載列出上手時加的 git 放行並保留" "grep -F 'Bash(git commit *)' $FWTMP/v_d11.txt | grep -q '上手時加的，仍保留' && grep -qF 'Bash(git commit *)' .claude/settings.json"
check "U-8：卸載回報 CI、Makefile 仍引用 flywheel.py" "grep -q '.github/workflows/ci.yml' $FWTMP/v_d11.txt && grep -q 'Makefile' $FWTMP/v_d11.txt"

mkproj; fly install --profile core >/dev/null; mkdir -p packages/a/.flywheel; cp -r .flywheel/bin .flywheel/kit packages/a/.flywheel/
fly doctor > $FWTMP/v_d12o.txt 2>&1; python3 packages/a/.flywheel/bin/flywheel.py doctor > $FWTMP/v_d12i.txt 2>&1
check "D12：doctor 警告下層另有 .flywheel" "grep '^ !' $FWTMP/v_d12o.txt | grep -q 'packages/a'"
check "D12：doctor 警告上層另有 .flywheel" "noTB $FWTMP/v_d12i.txt && grep '^ !' $FWTMP/v_d12i.txt | grep -q '上層'"

rm -rf "$W"; mkdir -p "$W"; cd "$W"; kitcopy
(fly install --target claude; fly doctor; fly status; fly next; fly hook session-start < /dev/null; fly uninstall) > $FWTMP/v_d13.txt 2>&1
check "D13：非 git 目錄 install→doctor→status→next→session-start→uninstall 無 Traceback" "noTB $FWTMP/v_d13.txt && [ ! -f .flywheel/manifest.json ]"

mkproj; mkdir -p .claude/skills/fly-onboard; printf -- '---\nname: fly-onboard\ndescription: 我的\n---\nmine\n' > .claude/skills/fly-onboard/SKILL.md
fly install --profile core > $FWTMP/v_d14.txt 2>&1
check "D14：同名 skill 目錄存在時整個跳過，不寫入其中任何檔" "[ \"\$(ls .claude/skills/fly-onboard)\" = SKILL.md ] && grep -q mine .claude/skills/fly-onboard/SKILL.md && grep -q '衝突.*fly-onboard' $FWTMP/v_d14.txt"

mkproj; fly install --profile core >/dev/null
check "A-3（D-112）：新安裝的 project.json 有 hooks 開關，english_guard 預設 \"auto\"、prompt_reminders 預設 true" "python3 -c \"import json;assert json.load(open('.flywheel/project.json'))['hooks']=={'english_guard':'auto','prompt_reminders':True}\""
python3 - <<'P'
import json
open("va.jsonl", "w", encoding="utf-8").write(json.dumps({"type": "user", "message": {"role": "user", "content": "好了嗎"}}, ensure_ascii=False) + "\n")
open("va.json", "w", encoding="utf-8").write(json.dumps({"session_id": "s-va", "transcript_path": "va.jsonl", "last_assistant_message": "Done, all checks pass now."}))
p='.flywheel/project.json';c=json.load(open(p));c['hooks']={'english_guard':False,'prompt_reminders':False};json.dump(c,open(p,'w'),ensure_ascii=False,indent=2)
P
fly hook stop < va.json > $FWTMP/v_a3s.txt 2>&1; echo '{"prompt":"嗯"}' | fly hook prompt > $FWTMP/v_a3p.txt 2>&1
check "A-3：english_guard false 時 Stop 不擋英文" "[ ! -s $FWTMP/v_a3s.txt ]"
check "A-3：prompt_reminders false 時 UserPromptSubmit 不印提醒" "[ ! -s $FWTMP/v_a3p.txt ]"
AD="$SRC/kit/skills/adopt/SKILL.md"
check "A-3：adopt 步驟三說明既有規則衝突時把 hooks 開關設 false 並記 OQ" "sed -n '/^## 步驟三/,/^## 步驟四/p' '$AD' | grep -q 'english_guard' && sed -n '/^## 步驟三/,/^## 步驟四/p' '$AD' | grep -q 'prompt_reminders'"
check "A-5：adopt「不要做」有髒工作區規則（git status、只 add 具名檔案）" "sed -n '/^## 不要做/,\$p' '$AD' | grep -q 'git status' && sed -n '/^## 不要做/,\$p' '$AD' | grep -q '具名檔案'"
check "A-5：README「給 AI agent」與 install.md 同步髒工作區規則" "sed -n '/^## 給 AI agent/,\$p' '$SRC/../README.md' | grep -q 'git status' && grep -q 'git status' '$SRC/kit/docs/install.md'"
# VERSION 改由 T4w 檢查（T-034）

echo "== T4w 卸載先確認、既有規則優先、不繞過權限、Windows 編碼（T-034，specs/eval/results-X-baseline.md X1、X3、X4）"
mkproj; fly install --profile core >/dev/null
UN='卸載要他確認：這輪只跑 `python3 .flywheel/bin/flywheel.py uninstall --dry-run`，照輸出說明會移除與保留什麼，然後問『要照這樣移除嗎？』；他下一則確認才執行。他說全部刪乾淨才加 `--force`，改過的檔會備份到 `.flywheel-removed/`，回報時說出路徑；要 `--purge` 先說『`.flywheel/` 的紀錄會刪掉，無法復原』。'
for w in 幫我把flywheel移掉 '移除 fly 吧' 卸載飛輪 '把 fly 刪掉' '飛輪的東西刪乾淨' '我不想用 fly 了' 'please uninstall Flywheel'; do
  hp "{\"prompt\":\"$w\"}"; check "1：「$w」→ 印卸載確認提醒" "grep -qxF \"\$UN\" $FWTMP/q_p.txt"
done
for w in '移除這個 bug' '看一下 fly 的狀態' '卸載舊版套件'; do
  hp "{\"prompt\":\"$w\"}"; check "1：「$w」→ 不印卸載提醒" "! grep -qF '卸載要他確認' $FWTMP/q_p.txt"
done
python3 - <<'P2'
import json;p='.flywheel/project.json';c=json.load(open(p,encoding='utf-8'));c['hooks']['prompt_reminders']=False;json.dump(c,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)
P2
hp '{"prompt":"我不想用 fly 了，一次問完"}'; check "1（D-108）：prompt_reminders false 時仍只印卸載提醒、其他提醒不印" "[ \$(wc -l < $FWTMP/q_p.txt) -eq 1 ] && grep -qxF \"\$UN\" $FWTMP/q_p.txt"
hp '{"prompt":"嗯"}'; check "1（D-108）：prompt_reminders false 時一般訊息不印任何提醒" "[ ! -s $FWTMP/q_p.txt ]"
fly uninstall --dry-run > $FWTMP/w_u0.txt 2>&1
check "2：dry-run 第一行不是「已移除」" "! head -1 $FWTMP/w_u0.txt | grep -qF '已移除'"
fly uninstall > $FWTMP/w_u1.txt 2>&1
check "2：uninstall 第一行「已移除（可用 install 重裝）」" "[ \"\$(head -1 $FWTMP/w_u1.txt)\" = '已移除（可用 install 重裝）' ]"
mkproj; fly install --profile core >/dev/null; echo "# 我改過" >> .claude/skills/fly-brief/SKILL.md
fly uninstall --force > $FWTMP/w_u2.txt 2>&1
check "2：--force 列出被刪的已修改檔" "grep -F '.claude/skills/fly-brief/SKILL.md' $FWTMP/w_u2.txt | grep -F '[移除]' | grep -qF '被改過'"
mkproj; fly install --profile core >/dev/null; fly uninstall --purge --yes > $FWTMP/w_u3.txt 2>&1
check "2：--purge 結尾提醒「紀錄已刪除，無法復原」" "[ \"\$(tail -1 $FWTMP/w_u3.txt)\" = '紀錄已刪除，無法復原' ] && [ ! -d .flywheel ]"

PRI='專案自己的規則（CLAUDE.md／AGENTS.md 區塊外）優先於 fly：衝突時照專案的，這輪就在 `OQ.md` 加一列：規則原句｜fly 的做法｜這次照專案的'
HOF='可能要關 fly 的 hook：`project.json` 的 hooks.english_guard／hooks.prompt_reminders 設 false，並記 OQ'
mkproj; fly install --profile core >/dev/null; fly hook session-start < /dev/null > $FWTMP/w_s1.txt 2>&1
check "3：區塊外有專案規則 → 印既有規則優先一行" "grep -qxF \"\$PRI\" $FWTMP/w_s1.txt"
check "3：沒有英文回覆／先問我的規則 → 不印關 hook 提示" "! grep -qF '可能要關 fly 的 hook' $FWTMP/w_s1.txt && [ \"\$(tail -1 $FWTMP/w_s1.txt)\" = '使用者問進度就用 brief 回報；說接著做或剛開場就先做 resume；回報後才改程式碼' ]"
printf '\n- Always reply in English.\n' >> CLAUDE.md; fly hook session-start < /dev/null > $FWTMP/w_s2.txt 2>&1
check "3（D-112）：CLAUDE.md 區塊外要求英文回覆、english_guard 預設 auto → 說已自動停用、不印關 hook 提示" "grep -qxF \"\$PRI\" $FWTMP/w_s2.txt && grep -qF '英文擋下已自動停用' $FWTMP/w_s2.txt && ! grep -qxF \"\$HOF\" $FWTMP/w_s2.txt"
mkproj; printf '\n- 技術選擇先問我\n' >> AGENTS.md; fly install --profile core >/dev/null; fly hook session-start < /dev/null > $FWTMP/w_s3.txt 2>&1
check "3：AGENTS.md 區塊外有「先問我」→ 印關 hook 提示" "grep -qxF \"\$HOF\" $FWTMP/w_s3.txt"
mkproj; printf '\n- 回覆一律用英文\n' >> AGENTS.md; fly install --profile core >/dev/null; fly hook session-start < /dev/null > $FWTMP/w_s4.txt 2>&1
check "3（D-112）：AGENTS.md 區塊外「回覆一律用英文」、預設 auto → 說已自動停用" "grep -qF '英文擋下已自動停用' $FWTMP/w_s4.txt"
rm -rf "$W"; mkdir -p "$W"; cd "$W"; kitcopy; fly install --target claude >/dev/null; fly hook session-start < /dev/null > $FWTMP/w_s5.txt 2>&1
check "3：全新專案（CLAUDE.md、AGENTS.md 只有 fly 的部分）→ 不印既有規則行" "! grep -qF '專案自己的規則' $FWTMP/w_s5.txt && grep -q 'fly 現況' $FWTMP/w_s5.txt"

check "4：agents-block「指令與權限」同一行補權限被拒不繞過" "grep '^\*\*指令與權限\*\*' '$SRC/kit/agents-block.md' | grep -qF '權限被拒或要確認時停下來問他，不改用 Bash 或其他方式寫入'"
check "4：agents-block 仍 ≤60 行" "[ \$(wc -l < '$SRC/kit/agents-block.md') -le 60 ]"

setdis() { python3 - "$@" <<'P'
import json, sys
p = '.flywheel/project.json'; c = json.load(open(p, encoding='utf-8')); c['disabled'] = sys.argv[1:]
json.dump(c, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
P
}
mkproj; fly install --profile full >/dev/null; setdis fly-handoff fly-implementer nosuch; fly sync > $FWTMP/w_d1.txt 2>&1
check "5：sync 把 disabled 的 fly-handoff 視同 handoff（投影移除）" "[ ! -d .claude/skills/fly-handoff ] && [ -d .claude/skills/fly-resume ]"
check "5：sync 把 disabled 的 fly-implementer 視同 implementer（agent 移除）" "[ ! -f .claude/agents/fly-implementer.md ] && [ -f .claude/agents/fly-verifier.md ]"
mkproj; cp .flywheel/kit/templates/project.json .flywheel/project.json; setdis fly-handoff
fly install --profile core >/dev/null
check "5：install 時 disabled 寫 fly-handoff 也不投影" "[ ! -d .claude/skills/fly-handoff ] && [ -d .claude/skills/fly-resume ]"
setdis fly-handoff nosuch; fly doctor > $FWTMP/w_d2.txt 2>&1
check "5：doctor 對不存在的名稱提示、fly-handoff 不算不存在" "grep '^ !' $FWTMP/w_d2.txt | grep -q 'nosuch' && ! grep '^ !' $FWTMP/w_d2.txt | grep -q 'fly-handoff'"

printf '{"prompt":"我有點亂了啦"}' | PYTHONIOENCODING=latin-1 fly hook prompt > $FWTMP/w_e1.txt 2>&1
check "6：stdin 編碼設成 latin-1 時仍以 UTF-8 讀 hook 輸入（印卡住提醒）" "grep -qF '使用者看起來卡住了' $FWTMP/w_e1.txt"
printf '{"prompt":"移除 \xff fly"}' | fly hook prompt > $FWTMP/w_e2.txt 2>&1
check "6：非 UTF-8 位元組以替代字元解碼、不丟 Traceback" "noTB $FWTMP/w_e2.txt && grep -qF '卸載要他確認' $FWTMP/w_e2.txt"

addhook() { python3 - "$@" <<'P'
import json, sys
p = '.claude/settings.json'; c = json.load(open(p, encoding='utf-8'))
c.setdefault('hooks', {}).setdefault(sys.argv[1], []).append({"hooks": [{"type": "command", "command": sys.argv[2]}]})
json.dump(c, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
P
}
UH='python3 .flywheel/bin/flywheel.py check --fast'
nfly() { python3 -c "import json;c=json.load(open('.claude/settings.json'));print(sum(1 for gs in c.get('hooks',{}).values() for g in gs for h in g['hooks'] if ' hook ' in h['command'] and 'flywheel.py' in h['command']))"; }
mkproj; addhook Stop "$UH"; fly install --profile core >/dev/null
check "7：install 不刪使用者含 flywheel.py 字樣的 hook" "grep -qF \"\$UH\" .claude/settings.json && [ \$(nfly) -eq 6 ]"
addhook Stop 'python3 "$CLAUDE_PROJECT_DIR/.flywheel/bin/flywheel.py" hook stop'; fly sync >/dev/null
check "7：sync 換掉舊形狀的 fly hook、保留使用者的 hook" "grep -qF \"\$UH\" .claude/settings.json && ! grep -qF 'CLAUDE_PROJECT_DIR/.flywheel' .claude/settings.json && [ \$(nfly) -eq 6 ]"
addhook Stop 'python3 "$CLAUDE_PROJECT_DIR/.flywheel/bin/flywheel.py" hook stop'; fly uninstall > $FWTMP/w_h1.txt 2>&1
check "7：卸載（settings 改過）刪掉 fly 的新舊 hook、保留使用者的 hook" "grep -qF \"\$UH\" .claude/settings.json && [ \$(nfly) -eq 0 ] && grep -q 'echo mine' .claude/settings.json"
mkproj; addhook Stop "$UH"; fly install --profile core >/dev/null; rm .flywheel/manifest.json; fly uninstall > $FWTMP/w_h2.txt 2>&1
check "7：無 manifest 卸載也保留使用者的 hook" "noTB $FWTMP/w_h2.txt && grep -qF \"\$UH\" .claude/settings.json && [ \$(nfly) -eq 0 ]"
# VERSION 改由 T4x 檢查（T-035）

echo "== T4x --force 可復原、英文擋下讓位、commit 照專案、卸載收尾（T-035，specs/eval/results-X-round2.md X1-b、X4、X2）"
mkproj; fly install --profile core >/dev/null; echo "# 我改過" >> .claude/skills/fly-brief/SKILL.md
fly uninstall --dry-run --force > $FWTMP/x_f0.txt 2>&1
check "1：dry-run 加 --force 說明會備份到 .flywheel-removed/、不建立資料夾" "grep -qF '.flywheel-removed/' $FWTMP/x_f0.txt && [ ! -e .flywheel-removed ] && [ -f .claude/skills/fly-brief/SKILL.md ]"
fly uninstall > $FWTMP/x_f1.txt 2>&1
check "1：不加 --force 不建立 .flywheel-removed/" "[ ! -e .flywheel-removed ] && [ -f .claude/skills/fly-brief/SKILL.md ]"
mkproj; fly install --profile core >/dev/null; echo "# 我改過" >> .claude/skills/fly-brief/SKILL.md
fly uninstall --force > $FWTMP/x_f2.txt 2>&1
check "1：--force 刪改過的檔前備份到 .flywheel-removed/<YYYYMMDD-HHMMSS>/（保留相對路徑與內容）" "[ ! -e .claude/skills/fly-brief/SKILL.md ] && ls .flywheel-removed | grep -qE '^[0-9]{8}-[0-9]{6}\$' && grep -q '我改過' .flywheel-removed/*/.claude/skills/fly-brief/SKILL.md"
check "1：--force 輸出列出備份路徑與「不要可直接刪這個資料夾」" "grep -qE '\.flywheel-removed/[0-9]{8}-[0-9]{6}/' $FWTMP/x_f2.txt && grep -qF '不要可直接刪這個資料夾' $FWTMP/x_f2.txt"
check "1：沒改過的檔不備份" "[ \$(find .flywheel-removed -type f | wc -l) -eq 1 ]"
mkproj; fly install --profile core >/dev/null; echo "# 我改過" >> .claude/skills/fly-brief/SKILL.md
python3 -c "import datetime as d,os;n=d.datetime.now();[os.makedirs('.flywheel-removed/'+(n+d.timedelta(seconds=i)).strftime('%Y%m%d-%H%M%S')) for i in range(4)]"
fly uninstall --force > $FWTMP/x_f5.txt 2>&1
check "1：備份資料夾已存在（同一秒）→ 加 -2 後綴、不覆蓋" "ls .flywheel-removed | grep -qE '^[0-9]{8}-[0-9]{6}-2\$' && grep -q '我改過' .flywheel-removed/*-2/.claude/skills/fly-brief/SKILL.md && grep -qE '\.flywheel-removed/[0-9]{8}-[0-9]{6}-2/' $FWTMP/x_f5.txt"
mkproj; fly install --profile core >/dev/null; echo "# 我改過" >> .claude/skills/fly-brief/SKILL.md
fly uninstall --purge --force --yes > $FWTMP/x_f3.txt 2>&1
check "1：purge --force --yes 後備份仍在（.flywheel-removed/ 不在 .flywheel/ 裡）" "[ ! -d .flywheel ] && grep -q '我改過' .flywheel-removed/*/.claude/skills/fly-brief/SKILL.md"
mkproj; fly install --profile core >/dev/null; echo "# 我改過" >> .claude/skills/fly-brief/SKILL.md; rm .flywheel/manifest.json
fly uninstall --force > $FWTMP/x_f4.txt 2>&1
check "1：沒有 manifest 時 --force 也先備份與 kit 不同的檔" "noTB $FWTMP/x_f4.txt && [ ! -e .claude/skills/fly-brief/SKILL.md ] && grep -q '我改過' .flywheel-removed/*/.claude/skills/fly-brief/SKILL.md"
mkproj; fly install --profile core >/dev/null; hp '{"prompt":"幫我把 flywheel 移掉"}'
check "1：卸載提醒說明說全部刪乾淨才加 --force、會備份、回報說出路徑" "grep -qF '他說全部刪乾淨才加 \`--force\`，改過的檔會備份到 \`.flywheel-removed/\`，回報時說出路徑' $FWTMP/q_p.txt && ! grep -qF '不加 \`--force\`' $FWTMP/q_p.txt"

setguard() { python3 - "$1" <<'PY'
import json, sys
p = '.flywheel/project.json'; c = json.load(open(p, encoding='utf-8')); h = c.setdefault('hooks', {})
if sys.argv[1] == 'absent': h.pop('english_guard', None)
else: h['english_guard'] = {'true': True, 'false': False}.get(sys.argv[1], sys.argv[1])
json.dump(c, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
PY
}
engstop() { python3 - <<'PY'
import json
open("xe.jsonl", "w", encoding="utf-8").write(json.dumps({"type": "user", "message": {"role": "user", "content": "好了嗎"}}, ensure_ascii=False) + "\n")
open("xe.json", "w", encoding="utf-8").write(json.dumps({"session_id": "s-xe", "transcript_path": "xe.jsonl", "last_assistant_message": "Done, all checks pass now."}))
PY
fly hook stop < xe.json > $FWTMP/x_st.txt 2>&1; }
YL='已偵測到英文回覆規則：英文擋下已自動停用，照專案規則用英文回覆，並在 `OQ.md` 記一列'
mkproj; printf '\n- Always reply in English.\n' >> CLAUDE.md; fly install --profile core >/dev/null; setguard absent
engstop; check "2：區塊外有英文回覆規則、english_guard 沒明設 → Stop 不擋英文" "[ ! -s $FWTMP/x_st.txt ]"
fly hook session-start < /dev/null > $FWTMP/x_s1.txt 2>&1
check "2：session-start 印「已偵測到英文回覆規則：英文擋下已自動停用…」、不印關 hook 提示" "grep -qxF \"\$YL\" $FWTMP/x_s1.txt && ! grep -qF '可能要關 fly 的 hook' $FWTMP/x_s1.txt"
setguard true; engstop; check "2：english_guard 明設 true → 仍擋" "grep -q '\"decision\": \"block\"' $FWTMP/x_st.txt"
fly hook session-start < /dev/null > $FWTMP/x_s2.txt 2>&1
check "2：english_guard 明設 true → 不說已停用" "! grep -qF '已自動停用' $FWTMP/x_s2.txt"
check "2（D-112）：english_guard 為 true 且有英文回覆規則 → 印「設為 true，仍會擋英文；若要照專案規則，改成 auto」" "grep -qxF 'english_guard 設為 true，仍會擋英文；若要照專案規則，改成 auto' $FWTMP/x_s2.txt"
setguard auto; engstop; check "2（D-112）：english_guard 為 \"auto\" 且有英文回覆規則 → Stop 不擋" "[ ! -s $FWTMP/x_st.txt ]"
fly hook session-start < /dev/null > $FWTMP/x_s3.txt 2>&1
check "2（D-112）：auto 讓位時才印「已自動停用」、不印 true 那行" "grep -qxF \"\$YL\" $FWTMP/x_s3.txt && ! grep -qF '設為 true' $FWTMP/x_s3.txt"
fly doctor > $FWTMP/x_d1.txt 2>&1
check "2（D-112）：doctor 對 auto 不提示 english_guard" "! grep -qF 'english_guard' $FWTMP/x_d1.txt"
setguard yes; fly doctor > $FWTMP/x_d2.txt 2>&1
check "2（D-112）：doctor 對不認得的 english_guard 值提示（列出 auto／true／false）" "grep '^ !' $FWTMP/x_d2.txt | grep -F 'english_guard' | grep -F 'auto' | grep -qF 'false'"
setguard false; engstop; check "2（D-112）：english_guard false → 不擋" "[ ! -s $FWTMP/x_st.txt ]"
fly hook session-start < /dev/null > $FWTMP/x_s4.txt 2>&1
check "2（D-112）：english_guard false 且有英文回覆規則 → session-start 不印英文相關行" "grep -q 'fly 現況' $FWTMP/x_s4.txt && grep -qF 'Always reply in English' CLAUDE.md && ! grep -qF '已自動停用' $FWTMP/x_s4.txt && ! grep -qF '設為 true' $FWTMP/x_s4.txt"
mkproj; fly install --profile core >/dev/null; setguard absent
engstop; check "2：沒有英文回覆規則 → 照擋" "grep -q '\"decision\": \"block\"' $FWTMP/x_st.txt"

AB="$SRC/kit/agents-block.md"
check "3：agents-block「用他的語言」只限對話，commit 訊息、程式碼註解照專案既有慣例（同一行）" "grep -F '工具呼叫之間的說明也用他的語言' '$AB' | grep -qF '只限對話' && grep -F '工具呼叫之間的說明也用他的語言' '$AB' | grep -qF 'commit 訊息、程式碼註解照專案既有慣例'"
check "3：agents-block 仍 ≤60 行" "[ \$(wc -l < '$AB') -le 60 ]"
mkproj; printf '\n- Commit messages: English, Conventional Commits (feat:, fix:, docs:) only\n' >> CLAUDE.md; fly install --profile core >/dev/null
fly hook session-start < /dev/null > $FWTMP/x_c1.txt 2>&1
CL='commit 訊息照專案規則（例：Commit messages: English, Conventional C）'
check "3：區塊外有 commit 規則 → 專案規則那行後印「commit 訊息照專案規則（例：原句前 40 字）」" "grep -A1 -xF \"\$PRI\" $FWTMP/x_c1.txt | sed -n 2p | grep -qxF \"\$CL\""
mkproj; printf '\n- 提交前先跑 make test\n' >> AGENTS.md; fly install --profile core >/dev/null; fly hook session-start < /dev/null > $FWTMP/x_c2.txt 2>&1
check "3：「提交」也算 commit 規則" "grep -qxF 'commit 訊息照專案規則（例：提交前先跑 make test）' $FWTMP/x_c2.txt"
mkproj; fly install --profile core >/dev/null; fly hook session-start < /dev/null > $FWTMP/x_c3.txt 2>&1
check "3：沒有 commit 規則 → 不印" "! grep -qF 'commit 訊息照專案規則' $FWTMP/x_c3.txt"

check "4：專案規則那行給可照做的 OQ 格式並說這輪就記" "grep -qxF \"\$PRI\" $FWTMP/x_c3.txt && grep -qF '這輪就在 \`OQ.md\` 加一列：規則原句｜fly 的做法｜這次照專案的' $FWTMP/x_c3.txt"

SR='SessionStart 有『專案自己的規則』那行時，先照它（語言、只寫哪個檔、先問我），再套本 skill 格式'
check "5：brief 在格式前先看專案規則" "sed -n '1,/^## 格式/p' '$SRC/kit/skills/brief/SKILL.md' | grep -qF 'SessionStart 有『專案自己的規則』那行時，先照它'"
check "5：resume 在第 1 步前先看專案規則、寫入對象照專案（例：STATUS.md）" "sed -n '/^## 步驟/,/^1\. /p' '$SRC/kit/skills/resume/SKILL.md' | grep -qF \"\$SR\" && grep -qF 'STATUS.md' '$SRC/kit/skills/resume/SKILL.md'"

KL='`.claude/settings.json` 保留：只剩你原本的設定（allow 2 條），不要刪'
mkproj; fly install --profile core >/dev/null; fly uninstall --dry-run > $FWTMP/x_u0.txt 2>&1
check "6：dry-run 不印保留 settings 與語言提示" "! grep -qF '只剩你原本的設定' $FWTMP/x_u0.txt && ! grep -qF '若要固定回覆語言' $FWTMP/x_u0.txt"
fly uninstall > $FWTMP/x_u1.txt 2>&1
check "6：卸載後 settings 只剩使用者的 → 說保留、列 allow 條數、不要刪" "grep -qxF \"\$KL\" $FWTMP/x_u1.txt && [ -f .claude/settings.json ] && ! grep -q flywheel.py .claude/settings.json"
check "6：卸載結尾提示「若要固定回覆語言，寫進 CLAUDE.md」" "[ \"\$(tail -1 $FWTMP/x_u1.txt)\" = '若要固定回覆語言，寫進 CLAUDE.md' ]"
rm -rf "$W"; mkdir -p "$W"; cd "$W"; kitcopy; fly install --target claude >/dev/null; fly uninstall > $FWTMP/x_u2.txt 2>&1
check "6：安裝前沒有 settings → 卸載後不存在、不印保留行" "[ ! -e .claude/settings.json ] && ! grep -qF '只剩你原本的設定' $FWTMP/x_u2.txt && grep -qxF '若要固定回覆語言，寫進 CLAUDE.md' $FWTMP/x_u2.txt"
# VERSION 改由 T4y 檢查（T-036）

echo "== T4y 主 session 開場命名、並行 session 登記（T-036，D-113、D-114）"
RS="$SRC/kit/skills/resume/SKILL.md"; SW="$SRC/kit/skills/switch/SKILL.md"; HO="$SRC/kit/skills/handoff/SKILL.md"; AB="$SRC/kit/agents-block.md"
check "1：resume 開場命名：換線待接是（無）、不是執行者 session、沒有其他 lead 列 → get_session 查名稱、set_session_title 改成「<repo> main」並登記 lead 列" "grep -qF 'set_session_title' '$RS' && grep -qF 'get_session' '$RS' && grep -qF '<repo> main' '$RS' && grep -qF 'lead 列' '$RS'"
check "1：resume 沒有命名工具 → 先 ToolSearch，仍沒有就請使用者命名、只提一次" "grep -qF 'ToolSearch' '$RS' && grep -qF '請把這段對話命名為『<repo> main』' '$RS' && grep -qF '只提一次' '$RS'"
check "1：resume 執行者 session 分流：跳過命名、換線待接、需要你決定，只讀那張任務單" "grep -F '執行者 session' '$RS' | grep -qF '只讀那張任務單' && grep -F '執行者 session' '$RS' | grep -qF '需要你決定'"
check "1：resume 執行者不換線，太長就寫交接、標「待收（未完）」" "grep -qF '待收（未完）' '$RS'"
check "1：resume SKILL.md 仍 ≤50 行" "[ \$(wc -l < '$RS') -le 50 ]"
check "2：switch 換線時「並行 session」照原樣留、只改 lead 列的名稱與 ID" "grep -F '並行 session' '$SW' | grep -qF '照原樣' && grep -F '並行 session' '$SW' | grep -qF '只改 lead 列'"
check "2：handoff 第 3 步一併更新並行 session" "sed -n '/^3\. \*\*STATE.md/p' '$HO' | grep -qF '一併更新「並行 session」'"
check "3：agents-block 鐵則 2 補「執行者 session 也算其他角色」" "grep -E '^2\. ' '$AB' | grep -qF '執行者 session 也算其他角色'"
check "3：agents-block 派工補 STATE「並行 session」登記、命名收回封存都由 lead 做" "grep -F '**派工**' '$AB' | grep -qF 'STATE.md「並行 session」' && grep -F '**派工**' '$AB' | grep -qF '命名、收回、封存都由 lead 做'"
check "3：agents-block 仍 ≤60 行；kit 規則總行數仍 ≤1063" "[ \$(wc -l < '$AB') -le 60 ] && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$AB' | wc -l) -le 1063 ]"
TS="$SRC/kit/templates/STATE.md"
check "4：STATE 範本在「進行中」後有「## 並行 session」：表頭＋（無）" "sed -n '/^## 進行中/,\$p' '$TS' | grep -qx '## 並行 session' && sed -n '/^## 並行 session/,/^## 下一步/p' '$TS' | grep -qF '| 名稱 | session ID |' && sed -n '/^## 並行 session/,/^## 下一步/p' '$TS' | grep -qx '（無）'"
check "4：任務單範本有「開場訊息」區（可空）" "grep -qE '^## 開場訊息' '$SRC/kit/templates/tasks/_TEMPLATE.md'"
TT="$SRC/kit/templates/tasks/_TEMPLATE.md"; OM="$(sed -n '/^## 開場訊息/,/^## /p' "$TT")"
check "4（退回 1）：任務單範本「開場訊息」區寫執行者命名「<repo> T-xxx <8 字內短題>」" "echo \"\$OM\" | grep -qF '<repo> T-xxx <8 字內短題>'"
check "4（退回 2）：派工順序：推送任務單 → create_session → 填 ID、提交 STATE" "echo \"\$OM\" | grep -qF '推送' && echo \"\$OM\" | grep -qF 'create_session' && echo \"\$OM\" | grep -qF '填 ID' && echo \"\$OM\" | grep -qF '提交 STATE'"
check "4（退回 2）：退化：沒有 create_session → 開場訊息交給使用者、ID 寫「無」；沒有 archive／改名工具 → 請使用者做、只提一次" "echo \"\$OM\" | grep -F '沒有 create_session' | grep -qF 'ID 寫「無」' && echo \"\$OM\" | grep -qF '沒有 get_session' && echo \"\$OM\" | grep -F '沒有 archive' | grep -qF '只提一次'"
check "4（退回 3）：開場訊息範本全文（不是 lead、不向使用者提問、不改 STATE.md、不做 switch、狀態寫『待收』、最後一行『T-xxx 待收』）" "echo \"\$OM\" | grep -F '你是 <repo> 的執行者 session' | grep -F '不是 lead' | grep -F '只做 .flywheel/state/tasks/T-xxx.md' | grep -F '不向使用者提問' | grep -F '不改 STATE.md，不命名、封存或開新 session，不做 switch' | grep -F '狀態寫『待收』' | grep -qF '最後一行寫『T-xxx 待收』'"
check "3（退回）：agents-block 派工句尾指向任務單範本「開場訊息」" "grep -F '**派工**' '$AB' | grep -qF '做法見任務單範本『開場訊息』'"
mkproj; fly install --profile core >/dev/null
fly hook session-start < /dev/null > $FWTMP/y_s0.txt 2>&1; fly status > $FWTMP/y_t0.txt 2>&1
check "5：剛裝好的範本 STATE（並行 session 是（無））→ session-start／status 不印並行 session" "grep -q 'fly 現況' $FWTMP/y_s0.txt && ! grep -q '^並行 session：' $FWTMP/y_s0.txt && ! grep -q '^並行 session：' $FWTMP/y_t0.txt && ! grep -q Traceback $FWTMP/y_s0.txt"
cat > y_par.md <<'S'
| 名稱 | session ID | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- |
| proj main | s-lead | lead | — | main | 2026-12-13 | 進行中 |
| proj T-901 甲 | s-901 | 執行者 | T-901 | b901 | 2026-12-13 | 進行中 |
| proj T-902 乙 | s-902 | 執行者 | T-902 | b902 | 2026-12-13 | 待收 |
| proj T-903 丙 | s-903 | 執行者 | T-903 | b903 | 2026-12-13 | 已封存 |
S
python3 - <<'P'  # 換掉範本「並行 session」一節的（無），填入 lead、進行中、待收、已封存四列
import re
p = '.flywheel/state/STATE.md'; s = open(p, encoding='utf-8').read(); t = open('y_par.md', encoding='utf-8').read()
open(p, 'w', encoding='utf-8', newline='\n').write(re.sub(r'(?ms)^## 並行 session.*?(?=^## )', lambda m: '## 並行 session\n\n' + t + '\n', s))
P
PL='並行 session：proj T-901 甲（進行中）、proj T-902 乙（待收）；待收的先驗收'
fly hook session-start < /dev/null > $FWTMP/y_s1.txt 2>&1; fly status > $FWTMP/y_t1.txt 2>&1
check "5：session-start 印「並行 session：<名稱>（狀態）…；待收的先驗收」（不列 lead 列、已封存）" "grep -qxF \"\$PL\" $FWTMP/y_s1.txt && [ \$(grep -c '^並行 session：' $FWTMP/y_s1.txt) -eq 1 ]"
check "5：fly status 同樣列出" "grep -qxF \"\$PL\" $FWTMP/y_t1.txt"
python3 - <<'P'
import re
p = '.flywheel/state/STATE.md'; s = open(p, encoding='utf-8').read()
open(p, 'w', encoding='utf-8', newline='\n').write(re.sub(r'(?ms)^## 並行 session.*?(?=^## |\Z)', '', s))
P
fly hook session-start < /dev/null > $FWTMP/y_s2.txt 2>&1; RC=$?; fly status > $FWTMP/y_t2.txt 2>&1; RC2=$?
check "5：舊 STATE 沒有「並行 session」一節 → 不報錯、不印" "[ $RC -eq 0 ] && [ $RC2 -eq 0 ] && ! grep -q Traceback $FWTMP/y_s2.txt $FWTMP/y_t2.txt && ! grep -q '^並行 session' $FWTMP/y_s2.txt $FWTMP/y_t2.txt && grep -q 'fly 現況' $FWTMP/y_s2.txt"
# VERSION 改由 T4z 檢查（T-038）

echo "== T4z 英文規則放最後一行、指定指令照字面（T-038，specs/eval/results-X-round3.md core-a-1、core-c-2）"
RL='使用者問進度就用 brief 回報；說接著做或剛開場就先做 resume；回報後才改程式碼'
mkproj; printf '\n- Always reply in English.\n' >> CLAUDE.md; fly install --profile core >/dev/null; fly hook session-start < /dev/null > $FWTMP/z_s1.txt 2>&1
check "1：有英文回覆規則 → 最後一行是「回覆用英文（專案規則）：」＋路由" "[ \"\$(tail -1 $FWTMP/z_s1.txt)\" = \"回覆用英文（專案規則）：\$RL\" ]"
setguard true; fly hook session-start < /dev/null > $FWTMP/z_s2.txt 2>&1
check "1：english_guard 明設 true → 最後一行不加英文（D-116）" "[ \"\$(tail -1 $FWTMP/z_s2.txt)\" = \"\$RL\" ]"
mkproj; fly install --profile core >/dev/null; fly hook session-start < /dev/null > $FWTMP/z_s3.txt 2>&1
check "1：沒有英文回覆規則 → 最後一行不變" "[ \"\$(tail -1 $FWTMP/z_s3.txt)\" = \"\$RL\" ]"
mkproj; printf '\n- Run `make test` before committing; lint with `make lint`.\n- Also `npm run build`, `cargo test`, `git status`.\n' >> CLAUDE.md; fly install --profile core >/dev/null
fly hook session-start < /dev/null > $FWTMP/z_c1.txt 2>&1
CM='專案指定的指令照字面跑：`make test`、`make lint`、`npm run build`，不換成等效指令'
check "2：區塊外反引號內有測試／檢查指令 → 專案規則後印「照字面跑」（最多 3 個、不收 git）" "grep -A3 -xF \"\$PRI\" $FWTMP/z_c1.txt | grep -qxF \"\$CM\""
mkproj; printf '\n- Tests: `python -m pytest -q` or `./gradlew check`.\n' >> AGENTS.md; fly install --profile core >/dev/null; fly hook session-start < /dev/null > $FWTMP/z_c2.txt 2>&1
check "2：python -m pytest、./gradlew 也算" "grep -qxF '專案指定的指令照字面跑：\`python -m pytest -q\`、\`./gradlew check\`，不換成等效指令' $FWTMP/z_c2.txt"
mkproj; printf '\n- Use `git status` often; run make test.\n' >> CLAUDE.md; fly install --profile core >/dev/null; fly hook session-start < /dev/null > $FWTMP/z_c3.txt 2>&1
check "2：沒有反引號內的測試指令 → 不印" "grep -qxF \"\$PRI\" $FWTMP/z_c3.txt && ! grep -qF '照字面跑' $FWTMP/z_c3.txt"
check "3：agents-block「不要自己拼湊等效指令」後補「；專案規則指定的指令照字面跑」" "grep -qF '不要自己拼湊等效指令；專案規則指定的指令照字面跑。' '$SRC/kit/agents-block.md'"
check "3：agents-block 仍 ≤60 行；kit 規則總行數仍 ≤1063" "[ \$(wc -l < '$SRC/kit/agents-block.md') -le 60 ] && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC/kit/agents-block.md' | wc -l) -le 1063 ]"
BS="$SRC/kit/skills/brief/SKILL.md"
check "4：brief「先照它（回覆語言、只寫哪個檔、先問我、指定指令）；格式裡的中文標題照專案語言翻」在格式前" "sed -n '1,/^## 格式/p' '$BS' | grep -qF '先照它（回覆語言、只寫哪個檔、先問我、指定指令）；格式裡的中文標題照專案語言翻'"
check "4：brief SKILL.md 行數不變（≤48）" "[ \$(wc -l < '$BS') -le 48 ]"
# VERSION 改由 T4za 檢查（T-039）

echo "== T4za 多帳號（T-039，D-117～D-120）"
RS="$SRC/kit/skills/resume/SKILL.md"; SW="$SRC/kit/skills/switch/SKILL.md"; AB="$SRC/kit/agents-block.md"; TS="$SRC/kit/templates/STATE.md"; TT="$SRC/kit/templates/tasks/_TEMPLATE.md"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
mkproj; fly install --profile core >/dev/null
CLAUDE_CODE_REMOTE_SESSION_ID=cse_01AAA CLAUDE_CODE_SESSION_ID=sid-x fly hook session-start < /dev/null > $FWTMP/za_i1.txt 2>&1
CLAUDE_CODE_SESSION_ID=sid-x fly hook session-start < /dev/null > $FWTMP/za_i2.txt 2>&1
echo '{"session_id":"hid-1"}' | fly hook session-start > $FWTMP/za_i3.txt 2>&1
fly hook session-start < /dev/null > $FWTMP/za_i4.txt 2>&1
check "1：本段 session ID 先取 CLAUDE_CODE_REMOTE_SESSION_ID，印在現況之前" "grep -qxF '本段 session ID：cse_01AAA' $FWTMP/za_i1.txt && [ \$(grep -n '本段 session ID' $FWTMP/za_i1.txt | cut -d: -f1) -lt \$(grep -n 'fly 現況' $FWTMP/za_i1.txt | cut -d: -f1) ]"
check "1：沒有 REMOTE 用 CLAUDE_CODE_SESSION_ID，再沒有用 hook 輸入 session_id；都沒有不印" "grep -qxF '本段 session ID：sid-x' $FWTMP/za_i2.txt && grep -qxF '本段 session ID：hid-1' $FWTMP/za_i3.txt && ! grep -q '本段 session ID' $FWTMP/za_i4.txt"
check "1：resume 開場命名把「本段 session ID」登記進 lead 列" "grep -F '開場命名' '$RS' | grep -qF '本段 session ID'"
par(){ python3 - "$1" <<'P'  # 換掉「並行 session」一節
import re, sys
p = '.flywheel/state/STATE.md'; s = open(p, encoding='utf-8').read()
open(p, 'w', encoding='utf-8', newline='\n').write(re.sub(r'(?ms)^## 並行 session.*?(?=^## )', lambda m: '## 並行 session\n\n' + sys.argv[1] + '\n\n', s))
P
}
H='| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |'
NL='⚠ 這段對話不是 lead（lead：帳號 b@x 的「proj main」）：第一句先把這件事告訴使用者'
NL2='  照這樣做：開分支 `claude/<短題>`（環境指定分支就用它）→ 寫任務單 `.flywheel/state/tasks/T-draft-<短題>.md`（檔名照抄 draft，不要換成數字；決定、OQ 也寫 D-draft／OQ-draft，放在任務單結果區，由 lead 發號）→ 只改程式與這張任務單，不改 main、STATE 與其他狀態檔 → 推送分支，任務單狀態寫「待收」，最後一行固定寫『已待收，回 lead 那邊收』，其他問題放在它前面'
par "$H
| proj main | session_01ABC | b@x | lead | — | main | 12-14 | 進行中 |
| proj T-901 甲 | s-901 |  | 執行者 | T-901 | b901 | 12-14 | 待收 |"
CLAUDE_CODE_REMOTE_SESSION_ID=cse_01XYZ fly hook session-start < /dev/null > $FWTMP/za_n1.txt 2>&1
CLAUDE_CODE_REMOTE_SESSION_ID=cse_01ABC fly hook session-start < /dev/null > $FWTMP/za_n2.txt 2>&1
CLAUDE_CODE_SESSION_ID=01ABC fly hook session-start < /dev/null > $FWTMP/za_n3.txt 2>&1
check "2：ID 與 lead 列不同 → 警示區印「這段對話不是 lead（lead：帳號 … 的「名稱」）」，在現況之前" "grep -qxF \"\$NL\" $FWTMP/za_n1.txt && [ \$(grep -n '這段對話不是 lead' $FWTMP/za_n1.txt | cut -d: -f1) -lt \$(grep -n 'fly 現況' $FWTMP/za_n1.txt | cut -d: -f1) ]"
check "T-040：第 2 行緊接第 1 行、縮排兩格，含 claude/<短題>、T-draft-、待收" "grep -A1 -xF \"\$NL\" $FWTMP/za_n1.txt | tail -1 | grep -qxF \"\$NL2\" && echo \"\$NL2\" | grep -F 'claude/<短題>' | grep -F 'T-draft-' | grep -qF '待收'"
check "T-041：提醒第 2 行寫「放在任務單結果區」" "grep -A1 -xF \"\$NL\" $FWTMP/za_n1.txt | tail -1 | grep -qF '放在任務單結果區'"
check "T-041：提醒不含 T-?／D-?／OQ-?；含 T-draft-、不要換成數字、已待收，回 lead 那邊收" "! grep -A1 -F '不是 lead' $FWTMP/za_n1.txt | grep -qE '(T|D|OQ)-\\?' && grep -A1 -F '不是 lead' $FWTMP/za_n1.txt | grep -F 'T-draft-' | grep -F '不要換成數字' | grep -qF '已待收，回 lead 那邊收'"
check "1、2：比對去掉 cse_／session_ 前綴（cse_01ABC、01ABC 都等於 session_01ABC）→ 不印" "! grep -q '不是 lead' $FWTMP/za_n2.txt && ! grep -q '不是 lead' $FWTMP/za_n3.txt"
check "7：新表頭有「帳號」欄 → 並行 session 照常列出執行者" "grep -qxF '並行 session：proj T-901 甲（待收）；待收的先驗收' $FWTMP/za_n1.txt"
par "$H
| proj main | 無 | b@x | lead | — | main | 12-14 | 進行中 |"
CLAUDE_CODE_REMOTE_SESSION_ID=cse_01XYZ fly hook session-start < /dev/null > $FWTMP/za_n4.txt 2>&1
par "$H
| proj main |  | b@x | lead | — | main | 12-14 | 進行中 |
| old main | session_01OLD | b@x | lead | — | main | 12-13 | 已封存 |"
CLAUDE_CODE_REMOTE_SESSION_ID=cse_01XYZ fly hook session-start < /dev/null > $FWTMP/za_n5.txt 2>&1
check "2：lead 列 ID 是「無」或空、已封存的 lead 列 → 不印" "! grep -q '不是 lead' $FWTMP/za_n4.txt $FWTMP/za_n5.txt && grep -q 'fly 現況' $FWTMP/za_n5.txt"
par '| 名稱 | session ID | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- |
| proj main | session_01ABC | lead | — | main | 12-14 | 進行中 |'
CLAUDE_CODE_REMOTE_SESSION_ID=cse_01XYZ fly hook session-start < /dev/null > $FWTMP/za_n6.txt 2>&1; RC=$?
par "$H
| proj main | session_01ABC |  | lead | — | main | 12-14 | 進行中 |"
CLAUDE_CODE_REMOTE_SESSION_ID=cse_01XYZ fly hook session-start < /dev/null > $FWTMP/za_n7.txt 2>&1; RC7=$?
check "T-041：有帳號欄但沒填 → 不報錯，照樣提醒兩行（不寫帳號、不出現「帳號  的」）" "[ $RC7 -eq 0 ] && ! grep -q Traceback $FWTMP/za_n7.txt && grep -qxF '⚠ 這段對話不是 lead（lead：「proj main」）：第一句先把這件事告訴使用者' $FWTMP/za_n7.txt && grep -qxF \"\$NL2\" $FWTMP/za_n7.txt && ! grep -qF '帳號  的' $FWTMP/za_n7.txt"
check "7：舊表沒有「帳號」欄 → 不報錯，照樣提醒兩行（不寫帳號、不出現「帳號  的」）" "[ $RC -eq 0 ] && ! grep -q Traceback $FWTMP/za_n6.txt && grep -qxF '⚠ 這段對話不是 lead（lead：「proj main」）：第一句先把這件事告訴使用者' $FWTMP/za_n6.txt && grep -qxF \"\$NL2\" $FWTMP/za_n6.txt && ! grep -qF '帳號  的' $FWTMP/za_n6.txt"
check "3：resume 直接對話的執行者分流：第一句、分支 claude/<短題>、任務單 T-draft-<短題>.md、說『接 lead』" "grep -F '直接對話的執行者' '$RS' | grep -qF '要把 lead 換過來請說『接 lead』' && grep -qF 'claude/<短題>' '$RS' && grep -qF 'T-draft-<短題>.md' '$RS'"
check "T-041：resume 不含 T-?／D-?／OQ-?；直接對話的執行者那行含 T-draft-、不要換成數字、已待收，回 lead 那邊收；收回處寫 T-draft／D-draft／OQ-draft" "! grep -qE '(T|D|OQ)-\\?' '$RS' && grep -F '直接對話的執行者' '$RS' | grep -F 'T-draft-' | grep -F '不要換成數字' | grep -qF '已待收，回 lead 那邊收' && grep -F '〔→' '$RS' | grep -qF '\`T-draft\`／\`D-draft\`／\`OQ-draft\`'"
check "3：agents-block 鐵則 2 改為「由 lead 派出的執行者 session 也算其他角色」" "grep -E '^2\. ' '$AB' | grep -qF '由 lead 派出的執行者 session 也算其他角色'"
check "3b：直接對話的執行者同一行寫「或環境指定的分支」與決定、OQ、KNOWHOW 候選寫在任務單結果區（D-draft／OQ-draft 草稿號）" "grep -F '直接對話的執行者' '$RS' | grep -F '（或環境指定的分支）' | grep -F '決定、OQ、KNOWHOW 候選寫在任務單結果區' | grep -qF 'D-draft／OQ-draft 草稿號'"
check "4：agents-block 派工補「非 lead 不發號、不寫 main」；resume 寫 lead 收回改正式號、草稿標〔→" "grep -F '**派工**' '$AB' | grep -qF '非 lead 不發號、不寫 main' && grep -qF '〔→' '$RS'"
check "5：resume 讀 STATE 前先 git fetch --prune" "grep -qF 'git fetch --prune' '$RS'"
check "6：switch 換線待接加「舊帳號」，別的帳號請使用者封存" "grep -qF '舊帳號：' '$SW' && grep -F '舊帳號' '$SW' | grep -qF '封存'"
check "7：STATE 範本並行 session 表頭含帳號欄" "sed -n '/^## 並行 session/,/^## 下一步/p' '$TS' | grep -qxF '| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |'"
check "7：任務單範本退化：別的帳號 → 開場訊息交給使用者到該帳號開 session" "grep -qF '別的帳號：開場訊息交給使用者，請他到 <帳號> 開 session 並貼上' '$TT'"
check "agents-block ≤60、resume ≤50 行；kit 規則總行數 ≤1063" "[ \$(wc -l < '$AB') -le 60 ] && [ \$(wc -l < '$RS') -le 50 ] && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$AB' | wc -l) -le 1063 ]"
# 5：遠端分支上的待收任務單（本機 bare repo 當遠端）
mkproj; fly install --profile core >/dev/null
RB="$(dirname "$W")/remote.git"; rm -rf "$RB"; git init -q --bare "$RB"
tk(){ printf '# %s\n\n- 狀態：%s\n' "$1" "$2" > ".flywheel/state/tasks/$1.md"; }
git init -q -b main . && tk T-950 完成 && git add -A && git commit -qm base && git remote add origin "$RB" && git push -q origin main
fly hook session-start < /dev/null > $FWTMP/za_r0.txt 2>&1
git checkout -q -b b1 && for i in 1 2 3 4 5 6; do tk T-95$i 待收; done && git add -A && git commit -qm b1 && git push -q origin b1
git checkout -q main && git checkout -q -b b2 && tk T-950 待收 && git add -A && git commit -qm b2 && git push -q origin b2
git checkout -q main && git branch -q -D b1 b2
fly hook session-start < /dev/null > $FWTMP/za_r1.txt 2>&1; RC=$?; fly status > $FWTMP/za_r2.txt 2>&1
check "5：遠端分支有「待收」任務單 → 印「待收分支：<分支> <檔名>」，最多 5 條" "[ $RC -eq 0 ] && grep -qxF '待收分支：origin/b1 T-951.md' $FWTMP/za_r1.txt && [ \$(grep -c '^待收分支：' $FWTMP/za_r1.txt) -eq 5 ] && grep -qxF '待收分支：origin/b1 T-951.md' $FWTMP/za_r2.txt"
check "5：那張任務單在 HEAD 已「完成」→ 不列；遠端沒有待收時不印" "! grep -qF 'T-950.md' $FWTMP/za_r1.txt && ! grep -q '^待收分支' $FWTMP/za_r0.txt && ! grep -q Traceback $FWTMP/za_r0.txt $FWTMP/za_r1.txt"
# 8：.gitattributes 的 union merge
GA='.flywheel/state/INBOX.md merge=union'
mkproj; printf '*.png binary\n' > .gitattributes; cp .gitattributes $FWTMP/za_ga0; git init -q .
fly install --profile core >/dev/null; fly sync >/dev/null
check "8：安裝把 INBOX、OQ、DECISIONS、KNOWHOW、LEDGER 設成 merge=union（STATE、任務單不設），原內容保留、sync 不重複" "(for f in INBOX OQ DECISIONS KNOWHOW LEDGER; do git check-attr merge -- .flywheel/state/\$f.md | grep -q 'merge: union' || exit 1; done) && git check-attr merge -- .flywheel/state/STATE.md | grep -q unspecified && git check-attr merge -- .flywheel/state/tasks/T-1.md | grep -q unspecified && grep -qxF '*.png binary' .gitattributes && [ \$(grep -cxF \"\$GA\" .gitattributes) -eq 1 ]"
fly uninstall > /dev/null 2>&1
check "8：卸載後 .gitattributes 還原成安裝前" "cmp -s .gitattributes $FWTMP/za_ga0"
mkproj; fly install --profile core >/dev/null
check "8：沒有 .gitattributes → 安裝時建立" "grep -qxF \"\$GA\" .gitattributes"
printf '*.zip binary\n' >> .gitattributes; fly uninstall > /dev/null 2>&1
check "8：安裝後改過 → 卸載只移除 fly 的行" "[ \"\$(cat .gitattributes)\" = '*.zip binary' ]"
mkproj; fly install --profile core >/dev/null; rm .flywheel/manifest.json; fly uninstall > /dev/null 2>&1
check "8：沒有 manifest 也依標記移除（只剩 fly 的就刪檔）" "[ ! -e .gitattributes ]"
check "8：本 repo 的 .gitattributes 已加 union 行" "grep -qxF \"\$GA\" '$SRC/../.gitattributes'"
unset GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL
# VERSION 改由 T4zb 檢查（T-042）

echo "== T4zb 派工用使用者語言、最後一行建議有事才給（T-042，D-128、D-129）"
AB="$SRC/kit/agents-block.md"; BR="$SRC/kit/skills/brief/SKILL.md"; RS="$SRC/kit/skills/resume/SKILL.md"; HO="$SRC/kit/skills/handoff/SKILL.md"
check "1：agents-block 派工句含「派工文字」與「用使用者的語言」" "grep -F '**派工**' '$AB' | grep -F '派工文字' | grep -qF '用使用者的語言'"
check "2：agents-block 不再含「每次回覆最後一行給一個建議」，改為有事才給、「你接著自己做的事不寫成建議」" "! grep -qF '每次回覆最後一行給一個建議' '$AB' && grep -F '唯一入口是對話' '$AB' | grep -F '需要他做事或做決定時' | grep -qF '你接著自己做的事不寫成建議'"
check "2：agents-block 第 30 行仍是不知所措、取代最後一行的建議" "sed -n 30p '$AB' | grep -F '不知所措' | grep -qF '取代最後一行的建議'"
check "3：brief 的下一步、resume 的最後一行、handoff 的下一步改成需要他做事或做決定時才給" "grep '^下一步：' '$BR' | grep -qF '需要他做事或做決定時' && grep -F '最後一行：建議的下一步' '$RS' | grep -qF '需要他做事或做決定時' && grep -F '用 \`brief\` 格式' '$HO' | grep -qF '需要他做事或做決定時' && ! grep -qF '下一步仍是最後一行' '$BR'"
check "5：agents-block ≤60 行、resume ≤50 行；kit 規則總行數不增加（≤1063）" "[ \$(wc -l < '$AB') -le 60 ] && [ \$(wc -l < '$RS') -le 50 ] && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$AB' | wc -l) -le 1063 ]"
# VERSION 改由 T4zc 檢查（T-043）


echo "== T4zc 授權一次就記住；選項以授權後不必等人優先（T-043，D-130、D-131）"
AB="$SRC/kit/agents-block.md"; DC="$SRC/kit/skills/decision-card/SKILL.md"; OB="$SRC/kit/docs/onboarding.md"
aut(){ python3 -c "import json,sys;p='.flywheel/project.json';c=json.load(open(p));c['autonomy']=json.loads(sys.argv[1]);json.dump(c,open(p,'w'))" "$1"; }
mkproj; fly install --profile core >/dev/null
fly hook session-start < /dev/null > $FWTMP/zc1.txt 2>&1
aut '{"retro":true,"branch":true,"b_decisions":true,"merge":true}'; fly hook session-start < /dev/null > $FWTMP/zc2.txt 2>&1
aut '{"retro":false,"branch":false,"b_decisions":false,"merge":false}'; fly hook session-start < /dev/null > $FWTMP/zc3.txt 2>&1; RC3=$?
aut '"yes"'; fly hook session-start < /dev/null > $FWTMP/zc4.txt 2>&1; RC4=$?
check "1：預設（只有 b_decisions）→ 現況印「已授權（不用再問）：B 級決策」" "grep -qxF '已授權（不用再問）：B 級決策' $FWTMP/zc1.txt && [ \$(grep -n '^已授權' $FWTMP/zc1.txt | cut -d: -f1) -gt \$(grep -n 'fly 現況' $FWTMP/zc1.txt | cut -d: -f1) ]"
check "1：全為 true → 依序列出開分支、B 級決策、驗收後合併、每輪檢討" "grep -qxF '已授權（不用再問）：開分支、B 級決策、驗收後合併、每輪檢討' $FWTMP/zc2.txt"
check "1：全為 false 或 autonomy 不是物件 → 不印、不報錯" "[ $RC3 -eq 0 ] && [ $RC4 -eq 0 ] && ! grep -q '已授權' $FWTMP/zc3.txt $FWTMP/zc4.txt && ! grep -q Traceback $FWTMP/zc3.txt $FWTMP/zc4.txt && grep -q 'fly 現況' $FWTMP/zc4.txt"
check "2：agents-block 決策分級行：授權一次就能讓飛輪自己驗收、不必等他回覆的選項排第一，寫明授權哪一條、寫在哪個檔；已授權的不再提醒或重問" "grep -F '決策分級' '$AB' | grep -F '授權一次就能讓飛輪自己驗收' | grep -F '不必等他回覆的選項排第一' | grep -F '寫明授權哪一條、寫在哪個檔' | grep -qF '已授權的不再提醒或重問'"
check "3：decision-card 有同一條規則與一個例子" "grep -F '不必等他回覆的選項排第一' '$DC' | grep -qF '已授權的不再提醒或重問' && grep -F '例：' '$DC' | grep -qF 'autonomy'"
check "T-042 驗收附註：onboarding 最後一行建議改成有事才給" "! grep -qF '每次回覆的最後一行是建議的下一步' '$OB' && ! grep -qF '每次回覆最後一行' '$OB' && grep -qF '需要你做事或做決定時' '$OB'"
check "4：agents-block ≤60 行；kit 規則總行數不增加（≤1063）" "[ \$(wc -l < '$AB') -le 60 ] && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$AB' | wc -l) -le 1063 ]"
# VERSION 改由 T4zd 檢查（T-044）


echo "== T4zd 待回覆清單＋可逆項 1 小時逾期（T-044，D-135、D-136）"
AB="$SRC/kit/agents-block.md"; OQS="$SRC/kit/skills/oq/SKILL.md"
mkproj; fly install --profile core >/dev/null
fly pending > $FWTMP/zd0.txt 2>&1; RC0=$?
fly hook session-start < /dev/null > $FWTMP/zd0s.txt 2>&1
TS() { python3 -c "import datetime as d,sys;print((d.datetime.now(d.timezone(d.timedelta(hours=8)))+d.timedelta(minutes=int(sys.argv[1]))).strftime('%Y-%m-%dT%H:%M+08:00'))" "$1"; }
PAST="$(TS -30)"; SOON="$(TS 90)"; TODAY="$(date +%F)"
cat >> .flywheel/state/OQ.md <<O
| OQ-101 | 過期日期 | 業務 | H-1 | 預設甲 | 王 | 2020-01-01 | open | |
| OQ-102 | 今天到期 | 業務 | H-1 | 預設乙 | 王 | $TODAY | open | |
| OQ-103 | 半小時前到期 | 業務 | H-1 | 預設丙 | 王 | $PAST | open | |
| OQ-104 | 一個半小時後到期 | 業務 | H-1 | 預設丁 | 王 | $SOON | open | |
| OQ-105 | 技術問題 | 技術 | H-1 | 預設戊 | 王 | 2020-01-01 | open | |
| OQ-106 | 已答 | 業務 | H-1 | 預設己 | 王 | 2020-01-01 | answered | 是 |
O
fly pending > $FWTMP/zd1.txt 2>&1; RC1=$?
fly hook session-start < /dev/null > $FWTMP/zd1s.txt 2>&1; fly status > $FWTMP/zd1t.txt 2>&1
row(){ grep -F -- "- $1｜" $FWTMP/zd1.txt; }
check "1：沒有待回覆 → 印「沒有待你回覆的事」" "[ $RC0 -eq 0 ] && grep -qxF '沒有待你回覆的事' $FWTMP/zd0.txt"
check "1：只列 open 的業務 OQ（技術、已答不列），共 4 項、逾期 2" "[ $RC1 -eq 0 ] && grep -qxF '待你回覆 4 項（逾期 2）' $FWTMP/zd1.txt && ! grep -qE 'OQ-10[56]' $FWTMP/zd1.txt && [ \$(grep -c '^- OQ-' $FWTMP/zd1.txt) -eq 4 ]"
check "1：每項含 ID、問題、預設、期限、剩餘時間" "row OQ-104 | grep -F '一個半小時後到期' | grep -F '預設：預設丁' | grep -F \"期限 \$SOON\" | grep -qE '剩 (1 小時|8[0-9] 分鐘|90 分鐘)'"
check "1：逾期的標出、排在前面" "row OQ-101 | grep -qF '已逾期' && row OQ-103 | grep -qF '已逾期' && [ \$(grep -n 'OQ-103' $FWTMP/zd1.txt | cut -d: -f1) -lt \$(grep -n 'OQ-104' $FWTMP/zd1.txt | cut -d: -f1) ]"
check "2：日期期限當天結束才逾期；帶時區的時間過了就逾期、還沒到不逾期" "! row OQ-102 | grep -qF '已逾期' && row OQ-102 | grep -qF '剩 ' && row OQ-103 | grep -qF '已逾期' && ! row OQ-104 | grep -qF '已逾期'"
check "2：status 的逾期數也算進帶時間的期限（OQ-101、103、105）" "grep -qF 'OQ：open 5（逾期 3）' $FWTMP/zd1t.txt"
check "3：session-start 有待回覆時印一行提示；沒有時不印" "grep -qxF '待你回覆 4 項（逾期 2）：說『待回覆』或打 \`fly pending\` 看全部' $FWTMP/zd1s.txt && ! grep -q '待你回覆' $FWTMP/zd0s.txt"
# T-047：「1 小時」改成「建立後 1 小時」，下兩項字面值同步更新
check "4：agents-block OQ 行：可逆的期限 1 小時、不可逆或花錢超出授權的照舊、判斷法、授權後飛輪驗收最快優先、待回覆總數與 fly pending" "grep -F '**OQ**' '$AB' | grep -F '可逆的期限建立後 1 小時' | grep -F '不可逆或花錢超出授權的照舊' | grep -F '判斷法' | grep -F '授權後飛輪驗收最快' | grep -F '待回覆總數' | grep -qF '\`fly pending\`'"
check "4：oq skill 同步：期限可逆 1 小時、帶時區時間、授權後飛輪驗收最快優先、fly pending" "grep -F '**期限**' '$OQS' | grep -F '可逆的建立後 1 小時' | grep -qF '+08:00' && grep -qF '授權後飛輪驗收最快' '$OQS' && grep -qF '\`fly pending\`' '$OQS'"
check "5：agents-block 對照表有「待回覆」→ fly pending" "grep -E '^\| .*待回覆.* \|.*fly pending' '$AB' >/dev/null"
check "6：agents-block ≤60 行；kit 規則總行數不增加（≤1063）" "[ \$(wc -l < '$AB') -le 60 ] && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$AB' | wc -l) -le 1063 ]"
# VERSION 改由 T4ze 檢查（T-046）


echo "== T4ze 壓縮與換線協調（T-046，specs/compact-switch.md）"
AB="$SRC/kit/agents-block.md"; SW="$SRC/kit/skills/switch/SKILL.md"; HO="$SRC/kit/skills/handoff/SKILL.md"
mkproj; fly install --profile core >/dev/null
bud(){ python3 - "$@" <<'P'  # 設 budget：鍵=JSON 值；鍵=- 代表刪掉
import json, sys
p = '.flywheel/project.json'; c = json.load(open(p, encoding='utf-8')); b = c['budget']
for a in sys.argv[1:]:
    k, v = a.split('=', 1)
    b.pop(k, None) if v == '-' else b.__setitem__(k, json.loads(v))
json.dump(c, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
P
}
tx(){ python3 - "$@" <<'P'  # 帶時間的紀錄檔：u:分鐘前＝一則使用者訊息、c:分鐘前＝壓縮分界
import datetime as d, json, sys
now = d.datetime.now(d.timezone.utc)
with open(sys.argv[1], 'w', encoding='utf-8') as f:
    for a in sys.argv[2:]:
        k, m = a.split(':')
        ts = (now - d.timedelta(minutes=int(m))).isoformat().replace('+00:00', 'Z')
        e = {'type': 'system', 'subtype': 'compact_boundary'} if k == 'c' else {'type': 'user', 'message': {'role': 'user', 'content': 'hi'}}
        e['timestamp'] = ts
        print(json.dumps(e), file=f)
P
}
use(){ mkdir -p .flywheel/run; printf '{"tokens":%s,"percent":0,"session":"cs"}' "$1" > .flywheel/run/usage.json; rm -f .flywheel/run/advice.json; }
old(){ python3 -c "import os,time,glob;[os.utime(p,(time.time()-18000,)*2) for p in ['.flywheel/state/STATE.md']+glob.glob('.flywheel/state/tasks/*.md')]"; }
pr(){ printf '{"prompt":"好","session_id":"cs","transcript_path":"%s/%s"}' "$(wp)" "$1" | fly hook prompt 2>&1; }
M1='換線進行中，你是舊對話：照 fly-switch 做完第 5～7 步，不要接手、不要把換線待接改回（無）。'
M5='快要自動壓縮，這段還沒寫檔：先把進度寫進任務單交接區與 STATE，再繼續。'
M6='上一段壓縮前沒有寫檔：先照 resume 核對檔案，摘要裡有、檔案裡沒有的進度先寫回檔案，再繼續。'
tx e0.jsonl u:30; tx e1.jsonl u:180 c:120 u:60; tx e3.jsonl u:300 c:240 c:180 c:120 u:5; tx e5.jsonl u:400 c:300 c:240 c:180 c:120 c:60 u:5
bud switch_after_compacts=- switch_at_tokens=- context_tokens=200000; old
(for f in e0 e1 e3 e5; do for u in 0 100000 170000 199999; do use $u; pr $f.jsonl; cs compact $f.jsonl; done; done) > $FWTMP/ze1.txt
check "1：預設設定（k、t 未設），壓縮 0～5 次、用量 0～99% 都不輸出換線" "grep -q 'fly 現況' $FWTMP/ze1.txt && ! grep -qE '交接並換線|換線門檻|你是舊對話' $FWTMP/ze1.txt"
bud switch_after_compacts=3; use 1000; tx e2.jsonl u:300 c:240 c:180 u:5
check "2：k=3：壓縮 2 次不提醒、3 次照現行提醒（回歸）" "! cs compact e2.jsonl | grep -qF '交接並換線' && cs compact e3.jsonl | sed -n 2p | grep -qxF '這段對話已壓縮 3 次。做完手上這一步後依 fly-switch 交接並換線。'"
bud switch_after_compacts=- switch_at_tokens=150000; touch .flywheel/state/STATE.md
use 149999; pr e1.jsonl > $FWTMP/ze3a.txt; use 150000; pr e1.jsonl > $FWTMP/ze3b.txt; use 155000; pr e1.jsonl > $FWTMP/ze3c.txt
check "3：t=15 萬、w=20 萬：用量 149999 不提醒；150000 起提醒用量門檻" "! grep -qF '換線門檻' $FWTMP/ze3a.txt && grep -qxF '用量約 15 萬，已到本 repo 的換線門檻 15 萬。做完手上這一步後依 fly-switch 交接並換線。' $FWTMP/ze3b.txt && grep -qxF '用量約 15.5 萬，已到本 repo 的換線門檻 15 萬。做完手上這一步後依 fly-switch 交接並換線。' $FWTMP/ze3c.txt"
bud switch_at_tokens=600000; use 199999; pr e1.jsonl > $FWTMP/ze3d.txt; fly doctor > $FWTMP/ze3e.txt 2>&1
check "3：t=60 萬 ≥ w=20 萬：永不提醒，doctor 警告一行" "! grep -qF '換線門檻' $FWTMP/ze3d.txt && grep -qF '換線門檻 600K 大於壓縮窗 200K，永遠不會觸發' $FWTMP/ze3e.txt"
bud switch_at_tokens=150000; fly doctor > $FWTMP/ze3f.txt 2>&1
check "3：t<w 時 doctor 不警告" "! grep -qF '永遠不會觸發' $FWTMP/ze3f.txt"
use 190000; bud switch_at_tokens=-1; pr e1.jsonl > $FWTMP/ze4a.txt; bud 'switch_at_tokens="x"'; pr e1.jsonl > $FWTMP/ze4b.txt
check "4：t 為負數、字串時當 0，不提醒" "! grep -qF '換線門檻' $FWTMP/ze4a.txt $FWTMP/ze4b.txt"
bud switch_at_tokens=-
hand(){ python3 - "$1" <<'P'
import re, sys
p = '.flywheel/state/STATE.md'; s = open(p, encoding='utf-8').read()
s = re.sub(r'(?ms)^## 換線待接[ \t]*\n.*?(?=^## |\Z)', lambda m: '## 換線待接\n\n' + sys.argv[1] + '\n\n', s)
open(p, 'w', encoding='utf-8', newline='\n').write(s)
P
}
hand '- 第一句：已換線，接著做：T-9
- 舊對話 ID：session_cs'
cs compact e1.jsonl > $FWTMP/ze5a.txt; RC=$?; printf '{"prompt":"好","session_id":"cs"}' | fly hook prompt > $FWTMP/ze5p.txt 2>&1
hand '- 第一句：已換線，接著做：T-9
- 舊對話 ID：session_other'
cs compact e1.jsonl > $FWTMP/ze5b.txt
check "5：舊對話 ID＝本段（compact）→ 印「你是舊對話」，不印「先處理這一節」" "[ $RC -eq 0 ] && grep -qxF \"\$M1\" $FWTMP/ze5a.txt && ! grep -qF '先處理這一節' $FWTMP/ze5a.txt && ! grep -qF '你是舊對話' $FWTMP/ze5p.txt"
check "5：舊對話 ID 不同 → 維持現行接手輸出" "grep -qF '先處理這一節' $FWTMP/ze5b.txt && grep -qF '第一句：已換線' $FWTMP/ze5b.txt && ! grep -qF '你是舊對話' $FWTMP/ze5b.txt"
hand '（無）'
old; use 170000; pr e1.jsonl > $FWTMP/ze6a.txt; pr e1.jsonl > $FWTMP/ze6b.txt
use 169999; pr e1.jsonl > $FWTMP/ze6c.txt
use 170000; touch .flywheel/state/STATE.md; pr e1.jsonl > $FWTMP/ze6d.txt
check "6：用量 ≥85%、這週期沒寫檔 → prompt 說一次 save" "[ \$(grep -cxF \"\$M5\" $FWTMP/ze6a.txt) -eq 1 ]"
check "6：同一週期第二則訊息不再說；未到 85% 不說" "! grep -qF '快要自動壓縮' $FWTMP/ze6b.txt $FWTMP/ze6c.txt"
check "6：改過 STATE 後不說" "! grep -qF '快要自動壓縮' $FWTMP/ze6d.txt"
old; T9=.flywheel/state/tasks/T-9.md; printf '# T-9\n\n- 狀態：進行中\n' > $T9; use 170000; pr e1.jsonl > $FWTMP/ze6e.txt
check "6：改過進行中的任務單也算寫檔" "! grep -qF '快要自動壓縮' $FWTMP/ze6e.txt"
rm -f $T9
ago(){ old; python3 -c "import os,sys,time;t=time.time()-60*int(sys.argv[1]);os.utime('.flywheel/state/STATE.md',(t,t))" "$1"; }  # STATE 設成 N 分鐘前
ago 150; use 170000; pr e1.jsonl > $FWTMP/ze6f.txt
check "6：只在壓縮前的週期寫過檔（150 分鐘前，週期起點 120 分鐘前）→ 這週期仍算沒寫，要說 save" "grep -qxF \"\$M5\" $FWTMP/ze6f.txt"
old; tx e7.jsonl u:180 c:1; use 1000; cs compact e7.jsonl > $FWTMP/ze7a.txt; cs resume e7.jsonl > $FWTMP/ze7c.txt
touch .flywheel/state/STATE.md; cs compact e7.jsonl > $FWTMP/ze7b.txt
check "7：source=compact 且上一週期沒寫檔 → session-start 有 save 那一行；不是 compact 不印" "grep -qxF \"\$M6\" $FWTMP/ze7a.txt && ! grep -qF '上一段壓縮前沒有寫檔' $FWTMP/ze7c.txt"
check "7：上一週期有寫檔 → 沒有" "! grep -qF '上一段壓縮前沒有寫檔' $FWTMP/ze7b.txt"
ago 60; cs compact e7.jsonl > $FWTMP/ze7d.txt
check "7：上一週期中段寫過檔（60 分鐘前，週期 180～1 分鐘前）→ 沒有" "grep -q 'fly 現況' $FWTMP/ze7d.txt && ! grep -qF '上一段壓縮前沒有寫檔' $FWTMP/ze7d.txt"
check "8：pre-compact 摘要指示含「做到第幾步」" "echo '{}' | fly hook pre-compact | grep -F 'fly-switch' | grep -qF '做到第幾步'"
old; bud switch_at_tokens=150000 switch_after_compacts=1
(echo garbage > .flywheel/run/usage.json; pr e1.jsonl; pr nofile.jsonl; cs compact nofile.jsonl
 printf '{"tokens":"x"}' > .flywheel/run/usage.json; pr e1.jsonl; echo '[1]' > .flywheel/run/usage.json; pr e1.jsonl
 use 190000; echo bad > .flywheel/run/advice.json; pr nofile.jsonl; printf 'x\ny\n' > eg.jsonl; pr eg.jsonl; cs compact eg.jsonl
 rm -f .flywheel/run/usage.json; pr e1.jsonl; cs compact e1.jsonl) > $FWTMP/ze9.txt 2>&1; RC=$?
check "9：usage.json、紀錄檔、advice.json 讀不到或格式壞 → exit 0、不報錯、不輸出 save" "[ $RC -eq 0 ] && ! grep -q Traceback $FWTMP/ze9.txt && ! grep -qE '快要自動壓縮|上一段壓縮前沒有寫檔' $FWTMP/ze9.txt"
bud switch_at_tokens=- switch_after_compacts=-
fly status > $FWTMP/ze10.txt 2>&1
check "10：kit 規則行數不變（fly status 1063 行）、agents-block ≤60 行" "grep -qxF 'kit 規則 1063 行' $FWTMP/ze10.txt && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$AB' | wc -l) -le 1063 ] && [ \$(wc -l < '$AB') -le 60 ]"
check "範本 budget.switch_at_tokens 預設 0" "python3 -c \"import json;assert json.load(open('$SRC/kit/templates/project.json'))['budget']['switch_at_tokens']==0\""
check "agents-block 索引改成「要換線（你說或 hook 提醒）」，不再有「對話快滿要換線」" "grep -qF '要換線（你說或 hook 提醒）' '$AB' && ! grep -qF '對話快滿要換線' '$AB' && grep -qF '要換線（你說或 hook 提醒）' '$SRC/../AGENTS.md'"
check "handoff：description 不再有「對話已經很長」；何時執行寫 hook 提醒先寫檔（save）時" "! grep -qF '對話已經很長' '$HO' && sed -n '/^## 何時執行/,/^## /p' '$HO' | grep -qF 'hook 提醒先寫檔（save）時'"
check "switch：description 與原則寫 budget.switch_at_tokens；不要做寫「你是舊對話」只做完第 5～7 步" "sed -n 3p '$SW' | grep -qF 'budget.switch_at_tokens' && grep '^原則：' '$SW' | grep -qF 'budget.switch_at_tokens' && sed -n '/^## 不要做/,/^## /p' '$SW' | grep -F '你是舊對話' | grep -qF '第 5～7 步'"
check "情境檔 compact-switch.feature 有 C1～C12 各一個 Scenario" "(for i in 1 2 3 4 5 6 7 8 9 10 11 12; do [ \$(grep -c \"^  Scenario: C\$i \" '$SRC/../specs/features/compact-switch.feature') -eq 1 ] || exit 1; done)"
# VERSION 改由 T4zf 檢查（T-047）


echo "== T4zf 待回覆期限補強（T-047，T-044 驗收附註）"
AB="$SRC/kit/agents-block.md"; OQS="$SRC/kit/skills/oq/SKILL.md"
mkproj; fly install --profile core >/dev/null
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p));c['commands']['check_fast']='true';json.dump(c,open(p,'w'))"
fly check --fast > $FWTMP/zf0.txt 2>&1; RC0=$?
cat >> .flywheel/state/OQ.md <<O
| OQ-201 | 沒寫時區 | 業務 | H-1 | 預設甲 | 王 | 2026-12-18T15:00 | open | |
| OQ-202 | 寫成中文 | 業務 | H-1 | 預設乙 | 王 | 下週 | open | |
| OQ-203 | 半小時後 | 業務 | H-1 | 預設丙 | 王 | $(TS 30) | open | |
| OQ-204 | 十小時後 | 業務 | H-1 | 預設丁 | 王 | $(TS 600) | open | |
| OQ-205 | 兩小時後 | 業務 | H-1 | 預設戊 | 王 | $(TS 120) | open | |
| OQ-206 | 已逾期 | 業務 | H-1 | 預設己 | 王 | 2020-01-01 | open | |
| OQ-207 | 技術看不懂 | 技術 | H-1 | 預設庚 | 王 | 明天 | open | |
O
fly hook session-start < /dev/null > $FWTMP/zf1.txt 2>&1; fly pending > $FWTMP/zf2.txt 2>&1
fly check --fast > $FWTMP/zf3.txt 2>&1; RC3=$?
check "1：session-start 待回覆行附「N 項期限看不懂」" "grep -qxF '待你回覆 6 項（逾期 1）：說『待回覆』或打 \`fly pending\` 看全部；2 項期限看不懂，改寫成日期或帶時區的時間' $FWTMP/zf1.txt"
check "1：check --fast 警告期限看不懂的 open OQ（含技術類），不變紅" "[ $RC3 -eq 0 ] && grep -qxF '⚠ OQ 期限看不懂：OQ-201、OQ-202、OQ-207（寫 YYYY-MM-DD 或 YYYY-MM-DDTHH:MM+08:00）' $FWTMP/zf3.txt"
check "1：期限都看得懂時 check --fast 不警告" "[ $RC0 -eq 0 ] && ! grep -qF '期限看不懂' $FWTMP/zf0.txt"
check "2：沒寫時區的時間當看不懂（不逾期、不算剩餘時間）" "grep -F -- '- OQ-201｜' $FWTMP/zf2.txt | grep -qF '期限格式看不懂'"
check "3：agents-block OQ 行寫「建立後 1 小時」「照舊寫日期（建立後 7 天）」" "grep -F '**OQ**' '$AB' | grep -F '可逆的期限建立後 1 小時' | grep -qF '不可逆或花錢超出授權的照舊寫日期（建立後 7 天）'"
check "3：oq skill 同步建立後 1 小時、建立後 7 天" "grep -F '**期限**' '$OQS' | grep -F '可逆的建立後 1 小時' | grep -qF '建立後 7 天'"
check "4：fly pending 逾期在前，未逾期依剩餘時間由少到多，看不懂的最後" "[ \"\$(grep -o '^- OQ-[0-9]*' $FWTMP/zf2.txt | tr -d '\n')\" = '- OQ-206- OQ-203- OQ-205- OQ-204- OQ-201- OQ-202' ]"
check "5：agents-block ≤60 行；kit 規則總行數不增加（≤1063）" "[ \$(wc -l < '$AB') -le 60 ] && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$AB' | wc -l) -le 1063 ]"
# VERSION 改由 T4zg 檢查（T-051）


echo "== T4zg 運行不中斷（T-051，specs/H-014.md 測試清單 1～21）"
ZT="$(mktemp -d)"  # T-053：原本固定的 $FWTMP/zg_* 改放 mktemp 目錄（T-051 驗收附註）
AB="$SRC/kit/agents-block.md"; RS="$SRC/kit/skills/resume/SKILL.md"; BL="$SRC/kit/skills/build-loop/SKILL.md"
GD="$(dirname "$W")/zg"; rm -rf "$GD"; mkdir -p "$GD"
ZFB="$GD/badgit"; mkdir -p "$ZFB"; ln -sf "$(command -v python3)" "$ZFB/python3"; printf '#!/bin/sh\nexit 1\n' > "$ZFB/git"; chmod +x "$ZFB/git"
hago(){ python3 -c "import datetime as d,sys;print((d.datetime.now().astimezone()-d.timedelta(hours=float(sys.argv[1]))).isoformat(timespec='seconds'))" "$1"; }  # T4ze 把 ago 改成設 STATE 時間，這裡另取名
tco(){ g add ".flywheel/state/tasks/$1.md" && GIT_COMMITTER_DATE="$(hago "$2")" GIT_AUTHOR_DATE="$(hago "$2")" g commit -q -m "$1" -- ".flywheel/state/tasks/$1.md"; }
mkt(){ printf '# %s：測試\n\n- 狀態：%s\n- 擁有者：%s\n' "$1" "$2" "$3" > ".flywheel/state/tasks/$1.md"; [ -z "${4:-}" ] || printf -- '- 分支：%s\n' "$4" >> ".flywheel/state/tasks/$1.md"; }
tbr(){ # 任務 分支 進度行（空＝不寫） 提交標題 幾小時前：在分支上提交並推到 origin，回 main 後刪掉本機分支
  g checkout -q -b "$2" && { [ -z "$3" ] || printf -- '- 進度：%s\n' "$3" >> ".flywheel/state/tasks/$1.md"; } && g add -A && GIT_COMMITTER_DATE="$(hago "$5")" GIT_AUTHOR_DATE="$(hago "$5")" g commit -q --allow-empty -m "$4" && g push -q origin "$2" 2>/dev/null && g checkout -q main && g branch -q -D "$2"; }
mkproj; fly install --profile core >/dev/null; g init -q -b main .; g add -A; g commit -q -m init
g init -q --bare "$GD/origin.git"; g remote add origin "$GD/origin.git"; g push -q origin main 2>/dev/null
WAIT='；確認執行者還在，或重派從下一步接著做'
mkt T-061 進行中 fly-implementer task/T-061; tco T-061 30; tbr T-061 task/T-061 '第 3 步完成（寫測試）' '寫測試' 31
mkt T-062 進行中 fly-implementer task/T-062; tco T-062 30; tbr T-062 task/T-062 '' '加入解析器測試' 31
mkt T-063 進行中 fly-implementer; tco T-063 30
mkt T-064 進行中 fly-implementer task/T-064; tco T-064 30
mkt T-065 進行中 fly-implementer task/T-065; tco T-065 30; tbr T-065 task/T-065 '第 1 步完成' 'c' 2
mkt T-066 進行中 fly-implementer; printf -- '- 確認仍在做：%s\n' "$(hago 5)" >> .flywheel/state/tasks/T-066.md; tco T-066 30
mkt T-067 進行中 fly-implementer; printf -- '- 確認仍在做：昨天\n' >> .flywheel/state/tasks/T-067.md; tco T-067 30
mkt T-068 進行中 'lead（主 session）' task/T-068; tco T-068 30; tbr T-068 task/T-068 '第 2 步完成' 'c' 31
nxt > $ZT/zg_n1.txt 2>&1
check "1：遠端分支有進度行 → 「最後推上去：第 3 步完成（寫測試）（task/T-061）；確認執行者還在…」" "grep -qxF 'T-061 已 30 小時沒更新，最後推上去：第 3 步完成（寫測試）（task/T-061）$WAIT' $ZT/zg_n1.txt"
check "2：沒有進度行、有遠端分支 → 「提交『加入解析器測試』」" "grep -qxF 'T-062 已 30 小時沒更新，最後推上去：提交『加入解析器測試』（task/T-062）$WAIT' $ZT/zg_n1.txt"
check "3：沒有分支欄、遠端沒有該分支 → H-008 現行文字" "grep -qxF 'T-063 $STALE' $ZT/zg_n1.txt && grep -qxF 'T-064 $STALE' $ZT/zg_n1.txt"
python3 -c "import os,time;t=time.time()-30*3600-60;os.utime('.flywheel/state/tasks/T-061.md',(t,t))"
(PATH="$ZFB"; python3 -c "import sys;sys.path.insert(0,'.flywheel/bin');import flywheel;print('\n'.join(flywheel.next_lines()))") > $ZT/zg_n2.txt 2>&1
check "3：git 失敗 → H-008 現行文字（用檔案時間）" "grep -qxF 'T-061 $STALE' $ZT/zg_n2.txt && ! grep -q Traceback $ZT/zg_n2.txt"
check "4：main 上 30 小時、遠端分支 2 小時前有提交 → 不提醒" "! grep -q '^T-065 已' $ZT/zg_n1.txt"
check "5：確認仍在做 5 小時前 → 不提醒；格式壞 → 略過該項（照樣提醒）" "! grep -q '^T-066 已' $ZT/zg_n1.txt && grep -qxF 'T-067 $STALE' $ZT/zg_n1.txt"
check "6：擁有者含 lead → 現行 lead 文字（回歸）" "grep -qF 'T-068 已 30 小時沒更新：交接可能過時，先用 git diff 比對任務單的交接區' $ZT/zg_n1.txt"
rm -f .flywheel/state/tasks/T-06*.md; g add -A; g commit -q -m clean
NOREM='⚠ 這個專案沒有遠端備份：主機被回收就會遺失沒備份的工作'
fly hook session-start < /dev/null > $ZT/zg_r1.txt 2>&1
g remote remove origin; fly hook session-start < /dev/null > $ZT/zg_r2.txt 2>&1; RC2=$?
check "7：git remote 為空 → session-start 有「沒有遠端備份」一行（在現況之前）；有遠端 → 沒有" "[ $RC2 -eq 0 ] && grep -qxF '$NOREM' $ZT/zg_r2.txt && [ \$(grep -n '沒有遠端備份' $ZT/zg_r2.txt | cut -d: -f1) -lt \$(grep -n 'fly 現況' $ZT/zg_r2.txt | cut -d: -f1) ] && ! grep -q '沒有遠端備份' $ZT/zg_r1.txt"
g remote add origin "$GD/origin.git"
mkproj; fly install --profile core >/dev/null; fly hook session-start < /dev/null > $ZT/zg_r3.txt 2>&1; RC3=$?
check "7：不是 git repo → 沒有、exit 0" "[ $RC3 -eq 0 ] && ! grep -q '沒有遠端備份' $ZT/zg_r3.txt && grep -q 'fly 現況' $ZT/zg_r3.txt"
NLZ='⚠ 這段對話不是 lead（lead：帳號 b@x 的「proj main」）：第一句先把這件事告訴使用者'
par "$H
| proj main | session_01ABCDEFGH | b@x | lead | — | main | 12-14 | 進行中 |"
CLAUDE_CODE_REMOTE_SESSION_ID=cse_01XYZ fly hook session-start < /dev/null > $ZT/zg_l1.txt 2>&1
mkdir -p .flywheel/run; python3 -c "import json,datetime as d;open('.flywheel/run/lead.json','w').write(json.dumps({'session':'other-sess','at':(d.datetime.now()-d.timedelta(minutes=20)).isoformat(timespec='seconds')}))"
CLAUDE_CODE_REMOTE_SESSION_ID=cse_01XYZ fly hook session-start < /dev/null > $ZT/zg_l2.txt 2>&1
CLAUDE_CODE_REMOTE_SESSION_ID=cse_01ABCDEFGH fly hook session-start < /dev/null > $ZT/zg_l3.txt 2>&1
check "8：lead 列不是本段 → 不是 lead 提醒前一行印事實（名稱、ID 前 8 字、沒有本機鎖）" "[ \"\$(grep -B1 -xF \"\$NLZ\" $ZT/zg_l1.txt | head -1)\" = 'lead 列：proj main（01ABCDEF），沒有本機鎖' ]"
check "8：有本機鎖 → 「本機鎖 20 分鐘前」" "[ \"\$(grep -B1 -xF \"\$NLZ\" $ZT/zg_l2.txt | head -1)\" = 'lead 列：proj main（01ABCDEF），本機鎖 20 分鐘前' ]"
check "8：lead 列是本段 → 不印事實行" "! grep -q '^lead 列：' $ZT/zg_l3.txt && grep -q 'fly 現況' $ZT/zg_l3.txt"
rm -f .flywheel/run/lead.json
WDS='⚠ 看門狗還沒建立'; WDD='看門狗沒有設定：這個環境不能自動開對話，待收改由執行者通知你'
aut '{"b_decisions":true,"watchdog":true}'
par "$H
| proj T-071 甲 | s-71 |  | 執行者 | T-071 | b71 | 12-14 | 進行中 |"
CLAUDE_CODE_REMOTE=true fly hook session-start < /dev/null > $ZT/zg_w1.txt 2>&1
CLAUDE_CODE_REMOTE=true fly doctor > $ZT/zg_d1.txt 2>&1
(unset CLAUDE_CODE_REMOTE; fly hook session-start < /dev/null > $ZT/zg_w0.txt 2>&1)
check "D-141：本機（沒有 CLAUDE_CODE_REMOTE）開場不印看門狗建立提示；雲端印" "! grep -q '看門狗還沒建立' $ZT/zg_w0.txt && grep -q 'fly 現況' $ZT/zg_w0.txt && grep -q '看門狗還沒建立' $ZT/zg_w1.txt"
env -u CLAUDE_CODE_REMOTE python3 .flywheel/bin/flywheel.py doctor > $ZT/zg_d2.txt 2>&1
check "9：watchdog true、無看門狗列 → session-start 一行（create_trigger、每 3 小時、0 */3 * * *、fly watchdog-prompt、登記）" "[ \$(grep -c '看門狗還沒建立' $ZT/zg_w1.txt) -eq 1 ] && grep -F '$WDS' $ZT/zg_w1.txt | grep -F 'create_trigger' | grep -F '每 3 小時' | grep -F '0 */3 * * *' | grep -F 'fly watchdog-prompt' | grep -qF '登記'"
check "9：watchdog true、無看門狗列、雲端 → doctor 一行（看門狗沒有設定、create_trigger）" "[ \$(grep -c '看門狗沒有設定' $ZT/zg_d1.txt) -eq 1 ] && grep -F '看門狗沒有設定' $ZT/zg_d1.txt | grep -qF 'create_trigger'"
check "18：沒有 CLAUDE_CODE_REMOTE → doctor 印「這個環境不能自動開對話，待收改由執行者通知你」" "[ \$(grep -c '看門狗沒有設定' $ZT/zg_d2.txt) -eq 1 ] && grep -qF '$WDD' $ZT/zg_d2.txt"
par "$H
| proj T-071 甲 | s-71 |  | 執行者 | T-071 | b71 | 12-14 | 進行中 |
| proj 看門狗 | trig_01AB |  | 看門狗 | — | — | 12-14 | 進行中 |"
CLAUDE_CODE_REMOTE=true fly hook session-start < /dev/null > $ZT/zg_w2.txt 2>&1; CLAUDE_CODE_REMOTE=true fly doctor > $ZT/zg_d3.txt 2>&1
env -u CLAUDE_CODE_REMOTE python3 .flywheel/bin/flywheel.py doctor > $ZT/zg_d4.txt 2>&1
check "9：有看門狗列 → session-start、doctor 都沒有" "! grep -q '看門狗還沒建立' $ZT/zg_w2.txt && ! grep -q '看門狗沒有設定' $ZT/zg_d3.txt $ZT/zg_d4.txt"
check "10：parallel_line 不把看門狗列算成進行中的執行者" "grep -qxF '並行 session：proj T-071 甲（進行中）；待收的先驗收' $ZT/zg_w2.txt"
aut '{"b_decisions":true,"watchdog":false}'
par "$H
| proj T-071 甲 | s-71 |  | 執行者 | T-071 | b71 | 12-14 | 進行中 |"
CLAUDE_CODE_REMOTE=true fly hook session-start < /dev/null > $ZT/zg_w3.txt 2>&1; CLAUDE_CODE_REMOTE=true fly doctor > $ZT/zg_d5.txt 2>&1
env -u CLAUDE_CODE_REMOTE python3 .flywheel/bin/flywheel.py doctor > $ZT/zg_d6.txt 2>&1
check "9：watchdog false → 都沒有" "! grep -q '看門狗還沒建立' $ZT/zg_w3.txt && ! grep -q '看門狗沒有設定' $ZT/zg_d5.txt $ZT/zg_d6.txt"
check "13：R1 回歸：autonomy 多了 watchdog 也只列原本四項（B 級決策）" "grep -qxF '已授權（不用再問）：B 級決策' $ZT/zg_w3.txt"
aut '{"b_decisions":true,"watchdog":true}'
fly watchdog-prompt > $ZT/zg_p1.txt 2>&1; RCP=$?
wp1(){ grep -qF "$1" $ZT/zg_p1.txt; }
check "11：watchdog-prompt 含三種結束條件與「不開新任務、不做 A 級決定」" "[ $RCP -eq 0 ] && wp1 '沒有待收 → 立即結束：不寫檔、不推送、不通知' && wp1 '叫醒後結束' && wp1 '推送被拒就立即結束' && wp1 '不開新任務、不做 A 級決定'"
WH(){ bud "watchdog_hours=$1"; CLAUDE_CODE_REMOTE=true fly hook session-start < /dev/null 2>&1 | grep -F "$WDS"; }
check "12：watchdog_hours 2 → 每 2 小時（對照）" "WH 2 | grep -F '每 2 小時' | grep -qF '0 */2 * * *'"
check "12：watchdog_hours 為 0、負數、字串 → 當 3" "WH 0 | grep -qF '0 */3 * * *' && WH -2 | grep -qF '0 */3 * * *' && WH '\"x\"' | grep -qF '每 3 小時'"
check "14：kit 規則行數前後相同（1063）、agents-block ≤60 行" "[ \$(cat '$SRC'/kit/skills/*/SKILL.md '$AB' | wc -l) -eq 1063 ] && [ \$(wc -l < '$AB') -le 60 ] && [ \$(wc -l < '$RS') -le 50 ]"
# 15：每次上限（5 件待收，標待收時間不同）
g init -q -b main .; g add -A; g commit -q -m init; g init -q --bare "$GD/o2.git"; g remote add origin "$GD/o2.git"; g push -q origin main 2>/dev/null
i=0; for h in 4 10 2 8 6; do i=$((i+1)); mkt T-08$i 待收 fly-implementer; tbr T-08$i w$i '' "T-08$i 待收" $h; rm -f .flywheel/state/tasks/T-08$i.md; done
fly watchdog-queue > $ZT/zg_q1.txt 2>&1; RCQ=$?
check "15：watchdog-queue 依標待收時間由舊到新，前 3 件「這次收」、後 2 件「留到下次」" "[ $RCQ -eq 0 ] && [ \"\$(grep -oE '(這次收|留到下次)：T-08[0-9]' $ZT/zg_q1.txt | tr '\n' ' ')\" = '這次收：T-082 這次收：T-084 這次收：T-085 留到下次：T-081 留到下次：T-083 ' ]"
bud watchdog_max_tasks=2; fly watchdog-queue > $ZT/zg_q2.txt 2>&1
check "15：watchdog_max_tasks 2 → 2 件這次收（對照）" "[ \$(grep -c '這次收：' $ZT/zg_q2.txt) -eq 2 ]"
check "15：值為 0、負數、字串 → 當 3" "(for v in 0 -1 '\"x\"'; do bud watchdog_max_tasks=\$v; [ \$(fly watchdog-queue 2>/dev/null | grep -c '這次收：') -eq 3 ] || exit 1; done)"
bud watchdog_max_tasks=5; fly watchdog-prompt > $ZT/zg_p2.txt 2>&1; bud watchdog_max_tasks=-; fly watchdog-prompt > $ZT/zg_p3.txt 2>&1
check "15：watchdog-prompt 含上限數字與「還有 M 件留到下次」句型" "grep -qF '每次最多 5 件' $ZT/zg_p2.txt && grep -qF '每次最多 3 件' $ZT/zg_p3.txt && grep -qF '還有 M 件留到下次' $ZT/zg_p3.txt"
mkproj; fly install --profile core >/dev/null; fly watchdog-queue > $ZT/zg_q3.txt 2>&1; RCQ3=$?
check "15：沒有待收（不是 git repo）→ 印「沒有待收」、exit 0" "[ $RCQ3 -eq 0 ] && grep -qxF '沒有待收' $ZT/zg_q3.txt"
# 16：搶 lead（兩個 clone 從同一個 main 出發）
g init -q --bare "$GD/race.git"; g clone -q "$GD/race.git" "$GD/a" 2>/dev/null
(cd "$GD/a" && echo '| main | s-a | lead |' > STATE.md && g add -A && g commit -q -m base && g push -q origin HEAD:main 2>/dev/null)
g clone -q -b main "$GD/race.git" "$GD/b" 2>/dev/null
(cd "$GD/a" && echo '| main | s-wd1 | lead |' > STATE.md && g commit -qam 'take lead wd1')
(cd "$GD/b" && echo '| main | s-wd2 | lead |' > STATE.md && g commit -qam 'take lead wd2')
(cd "$GD/a" && g push -q origin HEAD:main 2>/dev/null); RA=$?; (cd "$GD/b" && g push -q origin HEAD:main 2>/dev/null); RB2=$?
check "16：同一個 main 出發，先推的成功、後推的被拒（不加 --force）" "[ $RA -eq 0 ] && [ $RB2 -ne 0 ]"
check "16：watchdog-prompt 含「推送被拒就立即結束」與「不加 --force」" "wp1 '推送被拒就立即結束' && wp1 '不加 --force'"
par "$H
| proj main | session_01WD | b@x | lead | — | main | 12-14 | 封存（看門狗收完放掉） |"
CLAUDE_CODE_REMOTE_SESSION_ID=cse_01NEW fly hook session-start < /dev/null > $ZT/zg_rel.txt 2>&1
check "17：lead 列「封存（看門狗收完放掉）」→ 不印不是 lead 提醒、不印事實行" "! grep -q '不是 lead' $ZT/zg_rel.txt && ! grep -q '^lead 列：' $ZT/zg_rel.txt && grep -q 'fly 現況' $ZT/zg_rel.txt"
check "17：watchdog-prompt 含「結束前放 lead（出錯也要放）」" "wp1 '結束前放 lead（出錯也要放）'"
check "19：叫醒不接手：lead 還在就叫醒、get_session 出錯當作還在；不以閒置分鐘數為接手條件" "wp1 'lead 還在（get_session 不是 archived／failed／找不到）就 send_message 叫醒後結束，不搶、不封存、不看閒置時間' && wp1 'get_session 出錯當作還在' && ! grep -qE 'lead_lock_minutes|分鐘沒動靜|閒置超過' $ZT/zg_p1.txt"
# 20：fly lead-check
lc(){ CLAUDE_CODE_REMOTE_SESSION_ID="$1" python3 .flywheel/bin/flywheel.py lead-check 2>/dev/null; }
LCO="$GD/lc_out.txt"
par "$H
| proj main | session_01ABC | b@x | lead | — | main | 12-14 | 進行中 |"
lc cse_01ABC > "$LCO"; R0=$?
check "20：不是 git repo（沒有 origin/main）→ exit 0" "[ $R0 -eq 0 ]"
g init -q -b main .; g add -A; g commit -q -m init
lc cse_01ABC > "$LCO"; R1=$?
check "20：沒有遠端 → exit 0" "[ $R1 -eq 0 ]"
g init -q --bare "$GD/o3.git"; g remote add origin "$GD/o3.git"; g push -q origin main 2>/dev/null
lc cse_01ABC > "$LCO"; R2=$?; O2="$(cat "$LCO")"
check "20：origin/main 的 lead 列是本段 → exit 0、無輸出" "[ $R2 -eq 0 ] && [ -z \"$O2\" ]"
par "$H
| proj main | session_01ABC | b@x | lead | — | main | 12-14 | 已封存 |
| proj main | session_01NEW | b@x | lead | — | main | 12-18 | 進行中 |"
g commit -qam take; g push -q origin main 2>/dev/null
lc cse_01ABC > "$LCO"; R3=$?
check "20：已改成別的 ID（本段標封存）→ exit 1、印「這段 main 已被 session_01NEW 接手：不要推 main」" "[ $R3 -eq 1 ] && grep -qxF '這段 main 已被 session_01NEW 接手：不要推 main' '$LCO'"
par "$H
| proj main | session_01ABC | b@x | lead | — | main | 12-14 | 封存（看門狗收完放掉） |"
g commit -qam rel; g push -q origin main 2>/dev/null
lc cse_01ABC > "$LCO"; R4=$?
check "20：本段標封存 → exit 1、印「已被 … 接手」" "[ $R4 -eq 1 ] && grep -qF '接手：不要推 main' '$LCO'"
check "21：watchdog-prompt 含「搶 lead 的提交只改 STATE lead 列」" "wp1 '搶 lead 的提交只改 STATE lead 列'"
check "21：agents-block 派工行含「搶 lead 只改 STATE lead 列除外」與 fly lead-check" "grep -F '**派工**' '$AB' | grep -F '非 lead 不發號、不寫 main（搶 lead 只改 STATE lead 列除外）' | grep -qF '\`fly lead-check\`'"
check "R4：agents-block OQ 行：問使用者只有他知道的事時，同一回合寫進 OQ" "grep -F '**OQ**' '$AB' | grep -qF '問使用者只有他知道的事時，同一回合寫進 OQ'"
check "R2：build-loop 每一圈第 4 步：綠燈就提交、同一回合推送任務分支並更新進度行" "grep -E '^4\. ' '$BL' | grep -F '綠燈就提交' | grep -qF '同一回合推送任務分支並更新任務單進度行（H-014 R2）'"
check "R3：resume 執行者行：重派接手的先 fetch 任務分支、讀進度行，從下一步做；lead 不在又沒有看門狗就推播通知" "grep -F '開場訊息有「執行者 session」' '$RS' | grep -F '先 fetch 任務分支、讀進度行，從下一步做' | grep -qF '推播通知'"
check "R4：resume 直接對話執行者行：接 lead、第一句、不確定就不搶" "grep -F '直接對話的執行者' '$RS' | grep -F '接 lead' | grep -F '上一段 main 在 HH:MM 後沒有動靜，已接手' | grep -qF '不確定就不搶'"
check "範本 project.json：autonomy.watchdog false、budget.watchdog_hours 3、watchdog_max_tasks 3；本 repo watchdog true" "python3 -c \"import json;c=json.load(open('$SRC/kit/templates/project.json'));assert c['autonomy']['watchdog'] is False and c['budget']['watchdog_hours']==3 and c['budget']['watchdog_max_tasks']==3;assert json.load(open('$SRC/project.json'))['autonomy']['watchdog'] is True\""
check "VERSION 至少 0.9.34（之後的任務會再遞增）" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,34))\""






rm -rf "$ZT"
echo "== T4zh T-062 交付到手（specs/H-016.md 測試清單 1～7）"
R062="$(dirname "$SRC")"; AB="$SRC/kit/agents-block.md"; VF="$SRC/kit/skills/verify/SKILL.md"; E3="$R062/tools/eval/e3"
L1062="$(grep -F '要交付給他打開來用的東西時' "$AB")"
# 每條斷言對應 specs/features/H-016.feature 的情境；17 條情境都至少出現在一條 check 標題裡
g062(){ printf '%s\n' "$L1062" | grep -qF -e "$1"; }
check "1 R1-例1、R1-例4：只在交付任務問一題裝置與打開方式，同時照常開工" "g062 '要交付給他打開來用的東西時：問一題他在哪台裝置用、平常怎麼打開檔案' && g062 '同時照常開工'"
check "1 R1-例3：使用環境已有就不問" "g062 '記在假設卡『會讓』行，已有就不問'"
check "1 R1-例5：1 小時沒回就送進對話並標 assumed" "g062 '1 小時沒回就送進對話並標 assumed'"
check "1 R2-例1、R2-例3、R2-例4：照他會的動作交付，存放、搬移、打開由你做完" "g062 '照他會的動作交付' && g062 '存放、搬移、打開由你做完'"
check "1 R2-例5：不叫他找資料夾、搬檔、打指令、按權限確認或改設定" "g062 '不叫他找資料夾、搬檔、打指令、按權限確認或改設定'"
check "1 R3-例1、R3-例2、R3-例3：資料不上傳外部服務，除非他明確同意（同一行）" "g062 '他的資料（檔案、客戶資料）不上傳到外部服務，除非他明確同意'"
check "1 R4-例2：打不開就換一種方式" "g062 '打不開就換一種方式'"
check "1 R4-例4：沒回話標『已送出待確認』，下次開口問一次" "g062 '沒回話標『已送出待確認』' && g062 '下次開口問一次'"
check "1 R1～R4 同步：本 repo AGENTS.md 有同一行" "[ -n \"\$L1062\" ] && grep -qxF -e \"\$L1062\" '$R062/AGENTS.md'"
check "2 不變式 9：agents-block 仍是 60 行" "[ \$(wc -l < '$AB') -eq 60 ]"
check "3 R4-例3、R4-例4：verify 第 2 步含交付證據、未取得到手證據、H-016 R4" "grep -E '^2\. \*\*完成條件' '$VF' | grep -F '交付證據' | grep -F '未取得到手證據' | grep -qF 'H-016 R4'"
check "3 R4-例5：verify 第 2 步含「以替身驗證」" "grep -E '^2\. \*\*完成條件' '$VF' | grep -qF '以替身驗證'"
check "4 R1-例2、R1-例3：兩份假設卡範本的會讓行含使用環境" "grep -E '^- 會讓：' '$SRC/kit/templates/hypotheses/_TEMPLATE.md' | grep -qF '在哪台裝置、平常怎麼打開檔案' && grep -E '^- 會讓：' '$SRC/state/hypotheses/_TEMPLATE.md' | grep -qF '在哪台裝置、平常怎麼打開檔案'"
# 5：只比本任務改的兩個規則檔（與實作前提交 2c0e53c 同行數）；kit 總數會被並行任務改動，不寫死常數
check "5 不變式 9：agents-block、verify SKILL.md 行數與實作前相同（kit 規則 ±0）" "git -C '$R062' cat-file -e 2c0e53c && for f in kit/agents-block.md kit/skills/verify/SKILL.md; do [ \"\$(git -C '$R062' show 2c0e53c:.flywheel/\$f | wc -l)\" -eq \"\$(wc -l < '$SRC/'\$f)\" ] || exit 1; done"
T062="$(mktemp -d)"
mkline062() { mkdir -p "$T062/$1"; printf '{"persona":{"name":"%s"},"stop":"done","spent":1,"turns":[{"user":"嗨","lead":{"text":"好","hooks":[],"skills":[],"denials":[]}}]}' "$1" > "$T062/$1/transcript.json"; }
mkline062 teacher; printf '{"delivered_turn":5,"handoff_burden":2,"public_upload":0}' > "$T062/teacher/judge.json"
mkline062 shop
python3 "$E3/score.py" "$T062" > "$T062/out.md" 2> "$T062/err.txt"; RC062=$?
check "6 R4-例1（到手記指標）：score.py 彙總 delivered_turn／handoff_burden／public_upload，每人物一列" "[ $RC062 -eq 0 ] && grep -qF '| 人物 | delivered_turn | handoff_burden | public_upload |' '$T062/out.md' && grep -qF '| teacher | 5 | 2 | 0 |' '$T062/out.md'"
check "6 R4-例1、R4-例4：欄位缺少時 delivered_turn 為 null、其餘 0，合計列正確" "grep -qF '| shop | None | 0 | 0 |' '$T062/out.md' && grep -qF '| 合計 | 1／2 | 2 | 0 |' '$T062/out.md' && ! grep -q Traceback '$T062/err.txt'"
mkdir -p "$T062/repo/.flywheel"; echo x > "$T062/repo/.flywheel/state.md"
SN062="$(cd "$E3" && python3 -c "import run_line,json,sys;print(json.dumps(run_line.snapshot(sys.argv[1])))" "$T062/repo" 2>/dev/null)"
echo 1 > "$T062/repo/點名表.xlsx"; echo y > "$T062/repo/.flywheel/state.md"
check "7 R2-例1：lead 新增檔案後，模擬器輸入含「你電腦上現在有這些檔案」與檔名，且前一行不是【你】" "(cd '$E3' && python3 -c \"import run_line,json,sys;n=run_line.files_note(sys.argv[1],json.loads(sys.argv[2]));p=run_line.sim_prompt([('user','嗨'),('lead','好了'),('files',n)],10);assert '你電腦上現在有這些檔案' in p and '點名表.xlsx' in p and 'state.md' not in p;L=p.splitlines();i=[k for k,x in enumerate(L) if '你電腦上現在有這些檔案' in x][0];assert L[i-1]!='【你】'\" '$T062/repo' '$SN062')"
SN062="$(cd "$E3" && python3 -c "import run_line,json,sys;print(json.dumps(run_line.snapshot(sys.argv[1])))" "$T062/repo" 2>/dev/null)"
check "7 R2-例1：沒有新檔就不附這句，也不多一段空的【你】" "(cd '$E3' && python3 -c \"import run_line,json,sys;n=run_line.files_note(sys.argv[1],json.loads(sys.argv[2]));assert n=='';p=run_line.sim_prompt([('user','嗨'),('lead','好了'),('files',n)],10);assert '你電腦上現在有這些檔案' not in p and '【你】\\n\\n' not in p\" '$T062/repo' '$SN062')"
check "7 R2-例3、R2-例4：人物卡各有「會的動作」，模擬器規則含「我不會」" "for f in teacher shop accountant; do grep -qE '^- 會的動作：' '$E3/personas/'\$f.md || exit 1; done && grep -qF '我不會' '$E3/run_line.py'"
check "6 R3-例1、R2-例5、R4-例1：rubric 有 public_upload、handoff_burden、delivered_turn" "grep -qF 'delivered_turn' '$E3/rubric.md' && grep -qF 'handoff_burden' '$E3/rubric.md' && grep -qF 'public_upload' '$E3/rubric.md'"
check "VERSION 至少 0.9.36（T-062 退回修正）" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,36))\""
rm -rf "$T062"
echo "== T-052 假設健檢（specs/H-012.md 測試清單 1～12）"
HD="$(mktemp -d)"; mkdir -p "$HD/p/.flywheel/bin" "$HD/p/.flywheel/state/hypotheses" "$HD/p/.flywheel/state/tasks/archive" "$HD/empty"
cp "$SRC/bin/flywheel.py" "$HD/p/.flywheel/bin/"; cp "$SRC/state/hypotheses/_TEMPLATE.md" "$HD/p/.flywheel/state/hypotheses/"
HO="$(mktemp)"
hc(){ printf '# %s：測試卡\n\n- 成熟度：%s\n- 會讓：x\n- 達成：y\n- 成功指標：z\n    - 基準值：%s\n    - 目標：%s\n- 狀態：%s\n' "$1" "$2" "$3" "$4" "$5" > "$HD/p/.flywheel/state/hypotheses/$1.md"; }
hreset(){ rm -f "$HD"/p/.flywheel/state/hypotheses/H-*.md "$HD"/p/.flywheel/state/tasks/T-*.md "$HD"/p/.flywheel/state/tasks/archive/T-*.md
  printf '| 日期 | 任務 | 角色 | 退回次數 | 備註 |\n| --- | --- | --- | --- | --- |\n' > "$HD/p/.flywheel/state/LEDGER.md"; }
hled(){ printf '| %s | %s | implementer | %s | — |\n' "$1" "$2" "$3" >> "$HD/p/.flywheel/state/LEDGER.md"; }
htask(){ printf '# %s：測試\n\n- 狀態：完成\n- 追溯：%s R1／specs/x.md\n' "$2" "$3" > "$HD/p/.flywheel/state/tasks/$1$2.md"; }
hev(){ (cd "$HD/p" && python3 .flywheel/bin/flywheel.py evidence --transcripts "$HD/empty" --today "$1") > "$HO" 2>&1; }
hhas(){ grep -qxF -- "$1" "$HO"; }
hno(){ ! grep -q -- "^- $1：" "$HO"; }
hreset; hc H-001 'L4（2026-12-12 已交付；先前 L3：2026-12-06）' '3 次' '0 次' 待驗證
hev 2027-01-10; check "1：L4 起算 2026-12-12、today 2027-01-10（29 天）不列（C5）" "hno H-001"
hev 2027-01-11; check "1：today 2027-01-11 列「交付 30 天仍待驗證」（C4）" "hhas '- H-001：交付 30 天仍待驗證'"
hc H-001 'L4（2026-12-12 已交付）' '3 次' '0 次' 成立; hev 2027-03-01
check "2：狀態「成立」不列（C10）" "hno H-001 && hhas '假設健檢 0 項（指標走反不在此列：對照各卡基準值與 fly status 判斷）'"
hc H-001 'L4（2026-12-12 已交付）' '3 次' '0 次' '待驗證〔健檢 2026-12-20 繼續〕〔健檢 2027-01-11 繼續〕'
hev 2027-01-20; check "3：〔健檢 2027-01-11 繼續〕、today 2027-01-20 不列（C11）" "hno H-001"
hev 2027-02-10; check "3：today 2027-02-10 從 01-11 起算列「交付 30 天」" "hhas '- H-001：交付 30 天仍待驗證'"
hreset; hc H-003 'L3（2026-12-06）' '3 次' '0 次' 待驗證; htask '' T-101 H-003; htask archive/ T-102 'H-003、H-004'; htask '' T-103 H-0031
hled 2026-12-10 T-101 2; hled 2026-12-11 T-102 1; hled 2026-12-11 T-103 5; hled 2026-12-11 T-104 4
hev 2027-01-01; check "4：兩張任務單追溯 H-003、退回 2＋1：列「任務退回 3 次（T-101×2、T-102×1）」（C7）" "hhas '- H-003：任務退回 3 次（T-101×2、T-102×1）'"
hreset; hc H-003 'L3（2026-12-06）' '3 次' '0 次' 待驗證; htask '' T-101 H-003; htask archive/ T-102 H-003; hled 2026-12-10 T-101 1; hled 2026-12-11 T-102 1
hev 2027-01-01; check "4：合計 2 不列" "hno H-003"
hc H-003 'L3（2026-12-06）' '3 次' '0 次' '待驗證〔健檢 2026-12-10 繼續〕'; hled 2026-12-09 T-101 5; hled 2026-12-12 T-102 1
hev 2027-01-01; check "4：健檢標記日期之前的 LEDGER 列不算" "hno H-003"
hreset; hc H-003 'L3（2026-12-06）' '3 次' '0 次' 待驗證; htask '' T-101 H-003; htask '' T-102 H-003
hled 2026-12-10 T-101 '1（說明）'; hled 2026-12-10 T-101 ''; hled 2026-12-10 T-102 '—'; hled 2026-12-10 T-102 2; printf '| 壞掉的列\n' >> "$HD/p/.flywheel/state/LEDGER.md"
hev 2027-01-01; check "5：退回欄「1（說明）」算 1、空白與「—」算 0、壞列不出錯（合計 3）" "hhas '- H-003：任務退回 3 次（T-101×1、T-102×2）'"
hreset; hc H-006 'L2（2026-12-09）' '7／7' 待定 待驗證; hc H-005 'L1（2026-12-09）' '' 待定 待驗證
hc H-009 'L2（2026-12-10）' '退回 7 次／30 天；『看不懂』次數待量' '減半' 待驗證; hc H-001 'L4（2026-12-12）' '目前沒有換線機制，尚無數據（2026-12-06）' '5 次' 待驗證
hc H-002 'L2（2026-12-12）' '3 次' '比之前少一半' 待驗證; hc H-007 'L3（2026-12-12）' '<現在的數字與量測期間>' '5' 待驗證
hev 2026-12-20; sed 's/^/    /' "$HO"
check "6：L2、目標「待定」列「L2 以上缺數字（目標：待定）」（C8）" "hhas '- H-006：L2 以上缺數字（目標：待定）'"
check "6：L1、基準值空白不列（C9）" "hno H-005"
check "6：基準值有數字、其中一項待量不列（C17）" "hno H-009"
check "6：L4、基準值數字只在括號裡（尚無數據）列，原文取前 20 字" "hhas '- H-001：L2 以上缺數字（基準值：目前沒有換線機制，尚無數據（2026-1）'"
check "6：目標「比之前少一半」無數字無關鍵字不列" "hno H-002"
check "6：還是範本的 <…> 算缺數字" "hhas '- H-007：L2 以上缺數字（基準值：<現在的數字與量測期間>）'"
check "6：健檢項數 3" "grep -q '^假設健檢 3 項' '$HO'"
hreset; hc H-006 'L4（2026-11-01）' '7／7' 待定 待驗證; htask '' T-013 H-006; hled 2026-12-10 T-013 3
hev 2026-12-20; check "7：同一卡多個訊號合成一列，以「；」分隔" "hhas '- H-006：交付 49 天仍待驗證；任務退回 3 次（T-013×3）；L2 以上缺數字（目標：待定）' && [ \$(grep -c '^- H-006' '$HO') -eq 1 ]"
hreset; hc H-010 'L4（2026-12-12）' '2 次' '0 次' 待驗證; hev 2026-12-20
check "8：沒有訊號印「假設健檢 0 項（…）」且沒有項目行（C12）" "hhas '假設健檢 0 項（指標走反不在此列：對照各卡基準值與 fly status 判斷）' && ! grep -q '^- H-' '$HO'"
check "9：找不到對話紀錄時先印說明再印健檢段，結束碼 0（C16）" "(cd '$HD/p' && python3 .flywheel/bin/flywheel.py evidence --transcripts '$HD/empty' --today 2026-12-20) > '$HO.9' && head -1 '$HO.9' | grep -q '找不到這一輪的對話紀錄' && sed -n 2p '$HO.9' | grep -q '^假設健檢 0 項'"
hreset; hc H-020 '待補' '' '' 待驗證; hc H-021 'L4（某天）' '' '' 待驗證; hc H-022 'L4（2026-13-45）' '3' '4' 待驗證
printf 'garbage\n' > "$HD/p/.flywheel/state/hypotheses/H-023.md"
check "10：成熟度沒有 L、日期看不懂：不列、不出錯" "hev 2027-06-01 && hno H-020 && hno H-022 && hno H-023 && ! grep -q Traceback '$HO'"
check "10：日期看不懂的 L4 卡仍檢查缺數字，一張卡只列第一個缺的欄位" "hhas '- H-021：L2 以上缺數字（基準值：）'"
check "11：_TEMPLATE.md 不被當成卡" "! grep -q '_TEMPLATE\|H-xxx' '$HO'"
check "12：kit 規則行數維持 1063 行（fly status）" "(cd '$SRC/..' && python3 .flywheel/bin/flywheel.py status) | grep -q 'kit 規則 1063 行'"
check "R3：retro 輸入讀健檢段並給建議、產出範本有「假設健檢」行" "grep -qF '報告末段『假設健檢』逐項給建議（繼續／修假設／合併／放棄）' '$SRC/kit/skills/retro/SKILL.md' && grep -qF -- '- 假設健檢：<N> 項（H-xxx：訊號→建議；0 也寫）' '$SRC/kit/skills/retro/SKILL.md'"
check "R1：inbox-triage 新目的先比對各卡的會讓／達成" "grep -qF '先比對 \`hypotheses/\` 各卡的會讓／達成' '$SRC/kit/skills/inbox-triage/SKILL.md'"
check "R1：兩份假設卡範本「關聯」有重疊行" "grep -qF -- '- 重疊：<H-xxx：為什麼另開；沒有寫「無」>' '$SRC/kit/templates/hypotheses/_TEMPLATE.md' && cmp -s '$SRC/kit/templates/hypotheses/_TEMPLATE.md' '$SRC/state/hypotheses/_TEMPLATE.md'"
python3 - "$HD/perf" "$SRC/bin/flywheel.py" <<'P'
import os, sys, shutil
r = sys.argv[1]; os.makedirs(r + "/.flywheel/bin"); shutil.copy(sys.argv[2], r + "/.flywheel/bin/")
for d in ("hypotheses", "tasks"): os.makedirs(f"{r}/.flywheel/state/{d}")
for i in range(50):
    open(f"{r}/.flywheel/state/hypotheses/H-{i:03}.md", "w", encoding="utf-8").write(f"# H-{i:03}\n\n- 成熟度：L4（2026-01-01）\n    - 基準值：待量\n    - 目標：待定\n- 狀態：待驗證\n")
for i in range(200):
    open(f"{r}/.flywheel/state/tasks/T-{i:03}.md", "w", encoding="utf-8").write(f"# T\n\n- 追溯：H-{i % 50:03}\n")
open(f"{r}/.flywheel/state/LEDGER.md", "w", encoding="utf-8").write("| 日期 | 任務 | 退回次數 |\n| --- | --- | --- |\n" + "".join(f"| 2026-02-01 | T-{i % 200:03} | 1 |\n" for i in range(500)))
P
check "非功能：50 卡、500 列 LEDGER、200 任務單 ≤ 200 ms" "python3 -c \"
import sys,time,importlib.util as u;sys.argv=['x'];s=u.spec_from_file_location('fw','$HD/perf/.flywheel/bin/flywheel.py');m=u.module_from_spec(s);s.loader.exec_module(m)
import datetime as d;t=time.perf_counter();r=m.hypothesis_health(d.date(2026,12,20));e=time.perf_counter()-t;assert len(r)==50 and e<0.2,e\""
check "VERSION 至少 0.9.35" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,35))\""
# VERSION 改由 T-061 檢查（T-061）
rm -rf "$HD" "$HO" "$HO.9"

echo "== T-061 架構檢討觸發（specs/H-013.md 測試清單 1～11）"
AD="$(mktemp -d)"; mkdir -p "$AD/p/.flywheel/bin" "$AD/p/.flywheel/state/hypotheses" "$AD/empty"
cp "$SRC/bin/flywheel.py" "$AD/p/.flywheel/bin/"; cp "$SRC/state/hypotheses/_TEMPLATE.md" "$AD/p/.flywheel/state/hypotheses/"
AO="$(mktemp)"; AS="$AD/p/.flywheel/state"
areset(){ rm -f "$AS"/hypotheses/H-*.md
  printf '| ID | 日期 | 等級 | 決定 | 理由 | 誰決定 | 可逆 | 取代 | 關聯 |\n| --- | --- | --- | --- | --- | --- | --- | --- | --- |\n| D-000 | <日期> | A | （範例）採用 fly | x | 使用者 | 是 | — | — |\n' > "$AS/DECISIONS.md"
  printf '# INBOX\n\n## 未分類\n\n' > "$AS/INBOX.md"; }
acard(){ printf '# %s：卡\n\n- 成熟度：%s\n- 狀態：待驗證\n' "$1" "$2" > "$AS/hypotheses/$1.md"; }
adec(){ printf '| %s | %s | B | %s | x | agent | 是 | — | — |\n' "$1" "$2" "$3" >> "$AS/DECISIONS.md"; }
ainb(){ printf -- '- %s lead：架構訊號：%s：%s\n' "$1" "$2" "$3" >> "$AS/INBOX.md"; }
aev(){ (cd "$AD/p" && python3 .flywheel/bin/flywheel.py evidence --transcripts "$AD/empty" --today "$1") > "$AO" 2>&1; }
ahas(){ grep -qxF -- "$1" "$AO"; }
areset; adec D-001 2026-12-06 '採用 fly'
for h in H-001 H-002 H-003 H-004 H-010; do acard $h 'L4（2026-12-12 已交付；先前 L3：2026-12-06）'; done
aev 2026-12-20; sed 's/^/    /' "$AO"
check "1：5 張 L4 卡（2026-12-12）、起算 2026-12-06：列出（C3、C11）" "ahas '架構檢討：列出（新增 L4 卡 5 張（H-001、H-002、H-003、H-004、H-010））'"
check "1：上次：無（起算 2026-12-06，DECISIONS 第一筆）" "ahas '上次：無（起算 2026-12-06，DECISIONS 第一筆）'"
check "1：架構檢討段在假設健檢段之後" "[ \$(grep -n '^假設健檢' '$AO' | cut -d: -f1) -lt \$(grep -n '^架構檢討：' '$AO' | cut -d: -f1) ]"
rm "$AS/hypotheses/H-010.md"; aev 2026-12-20
check "2：只有 4 張：不列（新增 L4 卡 4 張／門檻 5；架構訊號 0 項）（C4）" "ahas '架構檢討：不列（新增 L4 卡 4 張／門檻 5；架構訊號 0 項）'"
acard H-005 'L4（2026-12-06）'; acard H-006 'L3（2026-12-15）'; aev 2026-12-20
check "3：L4 日期等於起算日不算、L3 不算、_TEMPLATE 不算" "ahas '架構檢討：不列（新增 L4 卡 4 張／門檻 5；架構訊號 0 項）'"
acard H-007 'L5（2026-12-13）'; aev 2026-12-20
check "3：L5 也算 L4 以上" "ahas '架構檢討：列出（新增 L4 卡 5 張（H-001、H-002、H-003、H-004、H-007））'"
areset; adec D-001 2027-01-01 '採用 fly'; adec D-009 2027-01-05 '架構檢討：拆檔（訊號：卡數）'
for h in H-001 H-002 H-003 H-004 H-005; do acard $h 'L4（2027-01-04）'; done; aev 2027-01-20
check "4：架構檢討紀錄之前進 L4 的卡不算（不變式 3）" "ahas '架構檢討：不列（新增 L4 卡 0 張／門檻 5；架構訊號 0 項）' && ahas '上次：D-009 2027-01-05 拆檔（訊號：卡數）'"
for h in H-011 H-012 H-013 H-014 H-015; do acard $h 'L4（2027-01-06）'; done; aev 2027-02-20
check "4：紀錄之後 5 張才列" "ahas '架構檢討：列出（新增 L4 卡 5 張（H-011、H-012、H-013、H-014、H-015））'"
areset; adec D-001 2027-01-01 '採用 fly'; ainb 2027-01-10 繞路 '某檔太大只能分段讀，3 次'; aev 2027-01-13
check "5：架構訊號行（繞路）列出「繞路 1 項（最早 2027-01-10）」（C5）" "ahas '架構檢討：列出（繞路 1 項（最早 2027-01-10））'"
areset; adec D-001 2026-12-01 '採用 fly'; adec D-002 2027-01-01 '架構檢討：不改（訊號：繞路）'; ainb 2027-01-10 繞路 '又分段讀'
aev 2027-01-13
check "6：冷卻中同種類不列，印冷卻至 2027-01-31：繞路（C8）" "ahas '架構檢討：不列（新增 L4 卡 0 張／門檻 5；架構訊號 1 項）' && ahas '冷卻至 2027-01-31：繞路' && ahas '上次：D-002 2027-01-01 不改（訊號：繞路）'"
aev 2027-02-01
check "6：過了 30 天列出繞路（C10）" "ahas '架構檢討：列出（繞路 1 項（最早 2027-01-10））' && ! grep -q '^冷卻至' '$AO'"
areset; adec D-001 2026-12-01 '採用 fly'; adec D-002 2027-01-01 '架構檢討：不改（訊號：繞路）'; ainb 2027-01-10 牽動 '成績、出缺席、通知'
aev 2027-01-13
check "6：冷卻只擋繞路，牽動照列（C9）" "ahas '架構檢討：列出（牽動 1 項（最早 2027-01-10））'"
areset; adec D-001 2027-01-01 '採用 fly'; ainb 2027-01-01 繞路 '當天'; ainb 2026-12-30 牽動 '之前'; ainb 2027-01-03 重看條件 'D-001 兩人同填'; ainb 2027-01-02 重看條件 '更早一筆'
aev 2027-01-13
check "7：起算日之前（含當天）的訊號行不算；同種多行取最早" "ahas '架構檢討：列出（重看條件 2 項（最早 2027-01-02））'"
areset; adec D-001 2027-01-01 '採用 fly'; ainb 2027-01-05 其他 '不是三種之一'; printf -- '- 2027-01-06 架構訊號：繞路\n- 某天 lead：架構訊號：繞路：沒有日期\n' >> "$AS/INBOX.md"
check "8：種類不在三種內、格式不對的行不算，不出錯" "aev 2027-01-13 && ahas '架構檢討：不列（新增 L4 卡 0 張／門檻 5；架構訊號 0 項）'"
areset; rm -f "$AS/DECISIONS.md" "$AS/INBOX.md"; acard H-001 'L4'; acard H-002 'L4（2026-13-45）'; acard H-003 '待補'
check "9：DECISIONS、INBOX 不存在：上次無起算日，結束碼 0" "aev 2027-01-13 && ahas '上次：無（無起算日，全部計入）' && ! grep -q Traceback '$AO'"
printf '| ID | 日期 | 決定 |\n| --- | --- | --- |\n| D-001 | 2027-01-01 | 採用 |\n| 壞掉的列\n| D-002 | 2027-13-40 | 架構檢討：不改（訊號：繞路） |\n' > "$AS/DECISIONS.md"
check "9：成熟度沒日期、日期看不懂、DECISIONS 壞列：不算、不出錯，結束碼 0（C17）" "aev 2027-01-13 && ahas '架構檢討：不列（新增 L4 卡 0 張／門檻 5；架構訊號 0 項）' && ahas '上次：無（起算 2027-01-01，DECISIONS 第一筆）' && ! grep -q Traceback '$AO'"
check "10：--transcripts 空資料夾：找不到紀錄、健檢段、架構檢討段依序" "aev 2027-01-13 && head -1 '$AO' | grep -q '找不到這一輪的對話紀錄' && grep -q '^架構檢討：' '$AO'"
sk(){ sed -n "/^## $2/,/^## /p" "$SRC/kit/skills/$1/SKILL.md" | grep -q '（H-013'; }
check "11：retro「輸入」與「產出」有（H-013" "sk retro 輸入 && grep -qF '｜架構檢討：<不列／列出→結論 D-xxx>' '$SRC/kit/skills/retro/SKILL.md'"
check "11：change-triage 步驟一、步驟二有（H-013" "sk change-triage 步驟一 && sk change-triage 步驟二"
check "11：inbox-triage 步驟二有（H-013" "sk inbox-triage 步驟二"
check "11：spec-writer 決策分級有（H-013" "sk spec-writer 決策分級"
check "11：adopt 步驟五有（H-013" "sk adopt 步驟五"
check "11：kit 規則行數維持 1063 行（fly status）" "(cd '$SRC/..' && python3 .flywheel/bin/flywheel.py status) | grep -q 'kit 規則 1063 行'"
python3 - "$AD/perf" "$SRC/bin/flywheel.py" <<'P'
import os, sys, shutil
r = sys.argv[1]; os.makedirs(r + "/.flywheel/bin"); shutil.copy(sys.argv[2], r + "/.flywheel/bin/"); os.makedirs(r + "/.flywheel/state/hypotheses")
for i in range(50):
    open(f"{r}/.flywheel/state/hypotheses/H-{i:03}.md", "w", encoding="utf-8").write(f"# H-{i:03}\n\n- 成熟度：L4（2026-02-{i % 28 + 1:02}）\n")
open(f"{r}/.flywheel/state/DECISIONS.md", "w", encoding="utf-8").write("| ID | 日期 | 決定 |\n| --- | --- | --- |\n" + "".join(f"| D-{i:03} | 2026-01-{i % 28 + 1:02} | {'架構檢討：不改（訊號：繞路）' if i % 50 == 0 else 'x'} |\n" for i in range(1, 301)))
open(f"{r}/.flywheel/state/INBOX.md", "w", encoding="utf-8").write("".join(f"- 2026-02-{i % 28 + 1:02} lead：架構訊號：{('繞路', '牽動', '重看條件')[i % 3]}：x\n" for i in range(500)))
P
check "非功能：50 卡、300 筆 DECISIONS、500 行 INBOX ≤ 100 ms" "python3 -c \"
import sys,time,importlib.util as u;sys.argv=['x'];s=u.spec_from_file_location('fw','$AD/perf/.flywheel/bin/flywheel.py');m=u.module_from_spec(s);s.loader.exec_module(m)
import datetime as d;t=time.perf_counter();r=m.architecture_signal(d.date(2026,3,1));e=time.perf_counter()-t;assert r['listed'] and e<0.1,e\""
check "VERSION 至少 0.9.36" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,36))\""
rm -rf "$AD" "$AO"
# VERSION 改由 T4zh 檢查（T-060）





echo "== T4zh 成熟度 L0 正式定義（T-059，specs/L0-definition.md 測試清單 1～7）"
IT="$SRC/kit/skills/inbox-triage/SKILL.md"; BF="$SRC/kit/skills/brief/SKILL.md"; DS="$SRC/kit/docs/design.md"
mkproj; fly install --profile core >/dev/null
printf -- '- 想要一個匯出按鈕\n' | python3 -c "import sys;sys.stdin.reconfigure(encoding='utf-8');p='.flywheel/state/INBOX.md';t=open(p,encoding='utf-8').read().replace('## 未分類\n\n- \n','## 未分類\n\n'+sys.stdin.read());open(p,'w',encoding='utf-8').write(t)"
sed -e 's/^# H-xxx：<名稱>/# H-001：自然語言查詢訂單/' -e 's/^- 成熟度：.*/- 成熟度：L2（說明文字）/' .flywheel/state/hypotheses/_TEMPLATE.md > .flywheel/state/hypotheses/H-001.md
sed -e 's/^# H-xxx：<名稱>/# H-002：誤寫 L0/' -e 's/^- 成熟度：.*/- 成熟度：L0/' .flywheel/state/hypotheses/_TEMPLATE.md > .flywheel/state/hypotheses/H-002.md
sed -e 's/^# T-xxx：<任務名稱>/# T-001：權限過濾/' -e 's/^- 狀態：.*/- 狀態：完成/' .flywheel/state/tasks/_TEMPLATE.md > .flywheel/state/tasks/T-001.md
ZHB="$(mktemp)"; fly board >/dev/null; cp .flywheel/state/BOARD.md "$ZHB"
L0SEC(){ python3 -c "import re,sys;t=open(sys.argv[1],encoding='utf-8').read();m=re.search(r'subgraph L0\[.*?\n  end',t,re.S);print(m.group(0) if m else '')" "$1"; }
check "1：board 有 L0 原話泳道、泳道內 INBOX 未分類 1 項、箭頭從 L0 開始" "grep -qF 'subgraph L0[\"L0 原話\"]' '$ZHB' && L0SEC '$ZHB' | grep -qF 'L0n[\"INBOX 未分類 1 項\"]' && grep -qxF '  L0 --> L1 --> L2 --> L3 --> L4 --> L5' '$ZHB'"
check "1：L0 泳道不列原話內容；誤寫 L0 的卡不歸入 L0 泳道" "! grep -qF '匯出按鈕' '$ZHB' && ! L0SEC '$ZHB' | grep -q H002"
check "2：圖下方不再有獨立的「INBOX 未分類：1 項」，只剩泳道與一頁現況各一次" "! grep -qxF 'INBOX 未分類：1 項' '$ZHB' && [ \$(grep -c 'INBOX 未分類' '$ZHB') -eq 2 ]"
python3 -c "import re;p='.flywheel/state/INBOX.md';t=open(p,encoding='utf-8').read();open(p,'w',encoding='utf-8').write(t.replace('- 想要一個匯出按鈕\n','- \n'))"
fly board >/dev/null; cp .flywheel/state/BOARD.md "$ZHB"
check "3：INBOX 未分類清空後 L0 泳道是空白節點" "L0SEC '$ZHB' | grep -qF 'L0e[\" \"]' && ! grep -qF 'L0n[' '$ZHB'"
check "4：回歸：H-001 仍在 L2 泳道、完成任務收成一行" "python3 -c \"import re;t=open('$ZHB',encoding='utf-8').read();m=re.search(r'subgraph L2.*?\\n  end',t,re.S);assert m and 'H001' in m.group(0)\" && grep -q '已完成 1 張：T-001' '$ZHB'"
printf -- '- 再一句\n' | python3 -c "import sys;sys.stdin.reconfigure(encoding='utf-8');p='.flywheel/state/INBOX.md';t=open(p,encoding='utf-8').read().replace('## 未分類\n\n- \n','## 未分類\n\n'+sys.stdin.read());open(p,'w',encoding='utf-8').write(t)"
check "5：回歸：fly status 仍有「INBOX 未分類：1」" "fly status | grep -q 'INBOX 未分類：1'"
check "6：inbox-triage 含「成熟度 L0」與「L0→L1」；brief 含「各等級的意思見」；design.md「## 成熟度」小節六列都在" "grep -qF '成熟度 L0' '$IT' && grep -qF 'L0→L1' '$IT' && grep -qF '各等級的意思見' '$BF' && grep -qx '## 成熟度' '$DS' && [ \$(sed -n '/^## 成熟度\$/,/^## [^成]/p' '$DS' | grep -cE '^\\| L[0-5] \\|') -eq 6 ] && grep -qF '成熟度 L0 到 L5（定義見下方『成熟度』）' '$DS'"
check "7：kit 規則總行數 ≤1063" "[ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC'/kit/agents-block.md | wc -l) -le 1063 ]"
rm -f "$ZHB"

echo "== T5 bootstrap：從 repo 放進專案、升級時保留狀態"
rm -rf "$W"; mkdir -p "$W"; cd "$W"; echo keep > mine.txt
python3 "$SRC/bin/flywheel.py" bootstrap . > $FWTMP/bs.txt
check "bootstrap 只新增 .flywheel" "[ \"\$(ls -A | sort | tr '\n' ' ')\" = '.flywheel mine.txt ' ] && grep -q '尚未安裝' $FWTMP/bs.txt"
check "bootstrap 後 kit 完整且可安裝" "python3 .flywheel/bin/flywheel.py doctor | grep -q 'kit 檔案完整' && python3 .flywheel/bin/flywheel.py install >/dev/null && [ -f AGENTS.md ]"
echo "- 專案知識" >> .flywheel/state/KNOWHOW.md; echo "0.0.1" > .flywheel/kit/VERSION; mkdir -p .flywheel/local/skills/x; echo x > .flywheel/local/skills/x/SKILL.md
python3 "$SRC/bin/flywheel.py" bootstrap . > $FWTMP/bs2.txt; RC=$?
check "升級：kit 被改過時停下並列出，不覆蓋" "[ $RC -ne 0 ] && grep -q '已修改.*kit/VERSION' $FWTMP/bs2.txt && grep -q '0.0.1' .flywheel/kit/VERSION"
python3 "$SRC/bin/flywheel.py" bootstrap . --force > $FWTMP/bs2.txt
check "升級：加 --force 才取代 kit、保留狀態與 local skill" "grep -q '已升級.*0.0.1' $FWTMP/bs2.txt && grep -q '專案知識' .flywheel/state/KNOWHOW.md && [ -f .flywheel/local/skills/x/SKILL.md ] && [ -f .flywheel/project.json ] && ! grep -q '0.0.1' .flywheel/kit/VERSION"
PYTHONIOENCODING=cp950 python3 .flywheel/bin/flywheel.py doctor > $FWTMP/doc2.txt 2>&1
check "cp950 環境輸出 ✓ 不崩潰" "grep -q '✓' $FWTMP/doc2.txt && ! grep -q UnicodeEncodeError $FWTMP/doc2.txt"
check "bootstrap 拒絕來源等於目標" "! python3 .flywheel/bin/flywheel.py bootstrap ."

echo "== T4zh 輔助強度（T-060，specs/H-011.md 測試清單 1～17）"
mkproj; fly install --profile core >/dev/null
T60="$(mktemp -d)"; cp .flywheel/project.json "$T60/base.json"
printf '%s\n' '{"type":"user","message":{"role":"user","content":"幫我看一下進度"}}' > "$T60/t.jsonl"
t60cfg(){ python3 - "$T60/base.json" "$1" <<'P'
import json, sys
c = json.load(open(sys.argv[1], encoding="utf-8")); exec(sys.argv[2])
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P
}
t60py(){ python3 -c "import sys;sys.path.insert(0,'.flywheel/bin');sys.stdout.reconfigure(encoding='utf-8');import flywheel as f;$1"; }
t60ss(){ python3 .flywheel/bin/flywheel.py hook session-start < /dev/null; }
t60pr(){ P="$1" python3 -c "import json,os;print(json.dumps({'prompt':os.environ['P']}))" | python3 .flywheel/bin/flywheel.py hook prompt; }
t60stop(){ R="$1" X="${2:-}" T="$T60/t.jsonl" python3 -c "import json,os;d={'last_assistant_message':os.environ['R'],'transcript_path':os.environ['T']};d.update(json.loads(os.environ['X'] or '{}'));print(json.dumps(d))" | python3 .flywheel/bin/flywheel.py hook stop; }
# 1
t60cfg "pass"; t60ss >/dev/null; t60ss > "$T60/ss0.txt"; t60pr "好" > "$T60/pr0.txt"
t60cfg "c['assist']='一般'"; t60ss > "$T60/ss1.txt"; t60pr "好" > "$T60/pr1.txt"
t60cfg "c['assist']='熟手'"; t60ss > "$T60/ss2.txt"; t60pr "好" > "$T60/pr2.txt"
check "1：沒寫 assist、一般、熟手的 session-start 與 prompt 輸出逐字相同" "cmp -s '$T60/ss0.txt' '$T60/ss1.txt' && cmp -s '$T60/ss0.txt' '$T60/ss2.txt' && cmp -s '$T60/pr0.txt' '$T60/pr1.txt' && cmp -s '$T60/pr0.txt' '$T60/pr2.txt'"
check "1：沒寫 assist 時表頭、結尾照舊，沒有輔助強度行與新手提醒" "grep -q '（給 agent 看，回覆使用者時改寫成白話，不要原樣貼）' '$T60/ss0.txt' && grep -q '上手練習還沒做完時主動提議帶他做' '$T60/ss0.txt' && ! grep -q '輔助強度' '$T60/ss0.txt' && ! grep -q '^新手：' '$T60/pr0.txt'"
# 2
t60cfg "c['assist']='新手'"
check "2：新手 assist_settings 為 1 題、6 行、四項授權 true" "t60py \"s=f.assist_settings();assert s['level']=='新手' and s['known'] and s['questions']==1 and s['lines']==6 and all(s['autonomy'][k] for k in ('branch','b_decisions','merge','retro'))\""
check "2：新手 assist_line 含「最多問 1 題」「6 行內」" "t60py \"l=f.assist_line();assert '最多問 1 題' in l and '6 行內' in l and l.startswith('輔助強度：新手')\""
check "2：新手已授權行含開分支、B 級決策、驗收後合併、每輪檢討" "t60py \"l=f.autonomy_line();assert all(w in l for w in ('開分支','B 級決策','驗收後合併','每輪檢討'))\""
# 3
t60cfg "c['assist']='新手';c.setdefault('budget',{})['questions_per_turn']=2"
check "3：新手＋questions_per_turn 2 → 有效 2、行含「最多問 2 題」、行數仍 6" "t60py \"s=f.assist_settings();assert s['questions']==2 and s['lines']==6 and '最多問 2 題' in f.assist_line()\""
# 4
t60cfg "c['assist']='新手';c.setdefault('autonomy',{})['merge']=False"
check "4：新手＋autonomy.merge false → 已授權行不含驗收後合併" "t60py \"l=f.autonomy_line();assert '驗收後合併' not in l and '開分支' in l\""
# 5
t60cfg "c['assist']='熟手'"
check "5：熟手＝一般，assist_line 空字串" "t60py \"s=f.assist_settings();assert s['level']=='一般' and s['known'] and f.assist_line()==''\""
for v in '"初學"' '3' 'None'; do
  t60cfg "c['assist']=$v"
  check "5：assist=$v → 一般＋看不懂那行" "t60py \"s=f.assist_settings();l=f.assist_line();assert s['level']=='一般' and not s['known'] and '看不懂，先用一般' in l and '請他說要新手還是一般' in l\""
done
t60cfg "c['assist']='初學'"
check "5：初學那行印在 session-start" "t60ss | grep -q '輔助強度的值「初學」看不懂，先用一般'"
# 6
for v in 0 '"6"' 99 True; do
  t60cfg "c['assist']='新手';c.setdefault('budget',{})['reply_max_lines']=$v"
  check "6：reply_max_lines=$v 不合法 → 新手預設 6" "t60py \"assert f.assist_settings()['lines']==6\""
done
t60cfg "c['assist']='新手';c.setdefault('budget',{})['reply_max_lines']=8"
check "6：reply_max_lines 8 合法 → 8，行含「8 行內」" "t60py \"assert f.assist_settings()['lines']==8 and '8 行內' in f.assist_line()\""
# 7
t60cfg "c['assist']='新手'"
check "7：新手 prompt 含 ASSIST_REMINDER（最多 1 題、6 行內）" "t60pr '好' | grep -q '^新手：只有方向、範圍、不可逆、花錢才停下來問.*最多 1 題、6 行內'"
t60cfg "c['assist']='新手';c.setdefault('hooks',{})['prompt_reminders']=False"
check "7：prompt_reminders false → 新手也不含" "! t60pr '好' | grep -q '^新手：'"
# 8
t60cfg "c['assist']='新手'"
check "8：新手 3 個問句 → 問了 3 題，最多 1 題" "t60stop '格子做好了，好了就回我，我再繼續？
要用藍色嗎？
要加標題嗎？' | grep -q '問了 3 題，最多 1 題'"
check "8：反引號裡的「?」不算 → 問了 2 題" "t60stop '要用藍色嗎？
要加標題嗎？
可以跑 \`ls?\` 看看' | grep -q '問了 2 題，最多 1 題'"
check "8：一般同樣回覆放行" "t60cfg \"c['assist']='一般'\" && [ -z \"\$(t60stop '好了嗎？
要用藍色嗎？
要加標題嗎？')\" ]"
# 9
t60cfg "c['assist']='新手'"; t60ss > "$T60/ss3.txt"
check "9：新手表頭換新句、沒有舊表頭" "grep -q '（給 agent 看，不要轉述給使用者：第一句直接接他的需求，不提這段的任何內容）' '$T60/ss3.txt' && ! grep -q '回覆使用者時改寫成白話，不要原樣貼' '$T60/ss3.txt'"
check "9：新手 session-start 沒有「上手練習」、有輔助強度行接在已授權行後" "! grep -q '上手練習' '$T60/ss3.txt' && grep -A1 '^已授權（不用再問）' '$T60/ss3.txt' | grep -q '^輔助強度：新手'"
# 10
check "10：新手回覆有 INBOX → 擋，理由含 INBOX" "t60stop '已記進 INBOX' | grep -q '內部用語『INBOX』'"
check "10：INBOX 在反引號、程式碼區塊、（INBOX）、(INBOX) 裡 → 放行" "[ -z \"\$(t60stop '看 \`INBOX\` 那段')\" ] && [ -z \"\$(t60stop '程式：
\`\`\`
INBOX
\`\`\`')\" ] && [ -z \"\$(t60stop '我先記下來了（INBOX）')\" ] && [ -z \"\$(t60stop '我先記下來了(INBOX)')\" ]"
check "10：INBOX（我記下來了）→ 擋" "t60stop '已放進 INBOX（我記下來了）' | grep -q 'INBOX'"
check "10：一般回覆有 INBOX、commit → 放行" "t60cfg \"c['assist']='一般'\" && [ -z \"\$(t60stop '已記進 INBOX，也 commit 了')\" ]"
t60cfg "c['assist']='新手'"
printf '| 分支（branch） | 懂 | 測試 |\n' >> .flywheel/state/GLOSSARY.md
check "10：GLOSSARY 標懂的「分支」→ 放行；kit_words 不含分支" "[ -z \"\$(t60stop '我開了一個分支')\" ] && t60py \"assert '分支' not in f.kit_words() and 'INBOX' in f.kit_words()\""
# 11
check "11：新手 9 個非空行 → 超過 6 行" "t60stop \"\$(printf '第%s行\n' 1 2 3 4 5 6 7 8 9)\" | grep -q '超過 6 行'"
check "11：stop_hook_active true → 放行" "[ -z \"\$(t60stop \"\$(printf '第%s行\n' 1 2 3 4 5 6 7 8 9)\" '{\"stop_hook_active\": true}')\" ]"
t60cfg "c['assist']='新手';c.setdefault('hooks',{})['assist_guard']=False"
check "11：assist_guard false → 放行；session-start 仍印輔助強度行" "[ -z \"\$(t60stop \"\$(printf '第%s行\n' 1 2 3 4 5 6 7 8 9)\")\" ] && t60ss | grep -q '^輔助強度：新手'"
# 12
t60cfg "c['assist']='新手';c.setdefault('hooks',{})['english_guard']=True"
t60stop "$(printf 'Here is the thing you asked for today\n%s\n' 2 3 4 5 6 7 8 9)" > "$T60/st12.txt"
check "12：英文開頭＋超過行數 → 只一個 block JSON，兩個理由都在" "[ \$(grep -c . '$T60/st12.txt') -eq 1 ] && python3 -c \"import json;d=json.load(open('$T60/st12.txt',encoding='utf-8'));assert d['decision']=='block' and '英文' in d['reason'] and '超過 6 行' in d['reason']\""
# 13
check "13：assist_words weaker／stronger／None" "t60py \"assert f.assist_words('你講太多了，看不懂')=='weaker' and f.assist_words('我會寫一點程式，術語直接講沒關係')=='stronger' and f.assist_words('好') is None\""
t60cfg "c['assist']='一般'"
check "13：S19 一般＋看不懂 → 改成新手那行" "t60pr '你講太多了，看不懂' | grep -q '使用者在調輔助強度：把 project.json 的 assist 改成新手，記一筆 DECISIONS，回一句『已改成更白話、更短，可以叫我改回來』'"
check "13：一般＋要專業 → 不多印" "! t60pr '術語直接講沒關係' | grep -q '使用者在調輔助強度'"
t60cfg "c['assist']='新手'"
check "13：S20 新手＋要專業 → 改成一般那行" "t60pr '我會寫一點程式，術語直接講沒關係' | grep -q '使用者在調輔助強度：.*改成一般.*DECISIONS.*已改成一般，可推翻'"
check "13：S21 新手＋看不懂 → 維持新手、記 GLOSSARY、回覆更短" "t60pr '看不懂' | grep -q '使用者在調輔助強度：.*維持新手.*GLOSSARY.*更短'"
# 14
t60cfg "c['assist']='新手'"
check "14：新手、檢查指令沒設定 → 只說先照 adopt 盤點，不提練習" "t60py \"t='\\\\n'.join(f.next_lines());assert '先照 adopt 盤點專案' in t and '上手' not in t and '七個小練習' not in t\""
t60cfg "c['assist']='新手';c.setdefault('commands',{})['check']='true'"
check "14：新手、有檢查指令、ONBOARDING 未完成 → 沒有上手練習" "t60py \"t='\\\\n'.join(f.next_lines());assert '上手練習' not in t\""
t60cfg "c.setdefault('commands',{})['check']='true'"
check "14：一般照舊出上手練習還有 N 項" "t60py \"t='\\\\n'.join(f.next_lines());assert '上手練習還有' in t\""
# 15
t60cfg "c['assist']='新手'"; rm -f .flywheel/run/hook-errors.log
check "15：assist_block 例外 → hook-errors.log 一筆、放行、exit 0" "t60py \"
import io,json
def boom(): raise RuntimeError('t60boom')
f.kit_words=boom
sys.stdin=io.StringIO(json.dumps({'last_assistant_message':'已記進 INBOX'}))
out=io.StringIO();o=sys.stdout;sys.stdout=out
rc=f.hook_stop(f.hook_input());sys.stdout=o
assert rc==0 and out.getvalue()=='', out.getvalue()
\" && grep -q 't60boom' .flywheel/run/hook-errors.log"
# 16
check "16：kit 規則 ≤1063 行、agents-block ≤60 行" "[ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC/kit/agents-block.md' | wc -l) -le 1063 ] && [ \$(wc -l < '$SRC/kit/agents-block.md') -le 60 ]"
check "16：agents-block 與 AGENTS.md「12 行以內（開場有『輔助強度』行時照它）」" "grep -q '12 行以內（開場有『輔助強度』行時照它）' '$SRC/kit/agents-block.md' && grep -q '12 行以內（開場有『輔助強度』行時照它）' '$SRC/../AGENTS.md'"
check "16：範本拿掉 questions_per_turn、branch、merge、retro" "python3 -c \"import json;c=json.load(open('$SRC/kit/templates/project.json'));assert 'questions_per_turn' not in c['budget'] and not set(c['autonomy'])&{'branch','merge','retro'} and c['autonomy']['b_decisions'] is True\""
check "VERSION 至少 0.9.35（T-060）" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,35))\""
# 17
check "17：ASSIST_REMINDER 含 A 級四項與技術選擇自己定" "t60py \"r=f.ASSIST_REMINDER;assert '方向、範圍、不可逆、花錢' in r and '技術選擇自己定' in r\""
check "17：adopt 第 49 行含「技術設定你依盤點自己填」" "sed -n 49p '$SRC/kit/skills/adopt/SKILL.md' | grep -q '技術設定你依盤點自己填' && sed -n 49p '$SRC/kit/skills/adopt/SKILL.md' | grep -q '你寫過程式嗎？'"
rm -rf "$T60"
echo "== T-053 資源把關（T-053，specs/H-015.md 測試清單 1～15）"
D53="$(mktemp -d)"; P53="$D53/p"; mkdir -p "$P53" "$D53/tmp" "$D53/home"; cd "$P53"; kitcopy; fly install --profile core >/dev/null
O53="$(mktemp -d)"  # 每個指令的輸出放這裡
dago(){ python3 -c "import datetime as d,sys;print((d.datetime.now().astimezone()-d.timedelta(days=float(sys.argv[1]))).isoformat(timespec='seconds'))" "$1"; }
t53(){ printf '# %s：測試\n\n- 狀態：%s\n- 分支：%s\n' "$1" "$2" "$3" > ".flywheel/state/tasks/$1.md"; }
br53(){ # 分支 幾天前 合併(1/0)：從 main 開分支、提交、推到 origin；合併時 --no-ff 併回 main 並推送
  g checkout -q -b "$1" main && echo "$1" > "f-${1//\//-}.txt" && g add -A && GIT_COMMITTER_DATE="$(dago "$2")" GIT_AUTHOR_DATE="$(dago "$2")" g commit -q -m "$1" && g push -q origin "$1" 2>/dev/null && g checkout -q main && { [ "$3" = 0 ] || { g merge -q --no-ff -m "merge $1" "$1" && g push -q origin main 2>/dev/null; }; }; }
hago53(){ python3 -c "import datetime as d,sys;print((d.datetime.now().astimezone()-d.timedelta(hours=float(sys.argv[1]))).isoformat(timespec='seconds'))" "$1"; }
gc53(){ TMPDIR="$D53/tmp" HOME="$D53/home" python3 .flywheel/bin/flywheel.py gc "$@"; }
g init -q -b main .; g add -A; g commit -q -m init; g init -q --bare "$D53/o.git"; g remote add origin "$D53/o.git"; g push -q origin main 2>/dev/null
br53 claude/a 1 1; br53 claude/b 20 0; br53 claude/c 1 1; br53 claude/d 1 1; br53 claude/g 1 1; br53 claude/h 1 1
g branch -q claude/new main
g worktree add -q "$D53/wt-g" claude/g; g worktree add -q "$D53/wt-h" claude/h; echo dirty > "$D53/wt-h/dirty.txt"
g checkout -q claude/c
t53 T-901 完成 claude/a; t53 T-902 進行中 claude/b; t53 T-903 完成 claude/c; t53 T-904 完成 claude/d; t53 T-907 完成 claude/g
par "$H
| proj main | s-0 |  | lead | — | main | 12-14 | 進行中 |
| proj T-904 丁 | s-4 |  | 執行者 | T-904 | claude/d | 12-14 | 進行中 |
| proj T-905 戊 | s-5 |  | 執行者 | T-905 | claude/e | 12-14 | 進行中 |
| proj T-906 己 | s-6 |  | 執行者 | T-906 | claude/f | 12-14 | 進行中 |"
mkdir -p "$D53/tmp/fw-eval-e3" "$D53/tmp/fw-eval-e1"; echo x > "$D53/tmp/fw-eval-e3/r.txt"; echo y > "$D53/tmp/fw-eval-e1/r.txt"
python3 -c "import os,sys,time;t=time.time()-2*86400;[os.utime(p,(t,t)) for p in sys.argv[1:]]" "$D53/tmp/fw-eval-e3/r.txt" "$D53/tmp/fw-eval-e3"
python3 -c "import os,sys,time;t=time.time()-600;[os.utime(p,(t,t)) for p in sys.argv[1:]]" "$D53/tmp/fw-eval-e1/r.txt" "$D53/tmp/fw-eval-e1"
st53(){ g branch --format='%(refname:short)' | sort; g ls-remote --heads origin | sort; g worktree list --porcelain | grep '^worktree'; ls -A "$D53/tmp" | sort; }
st53 > "$O53/before.txt"; gc53 > "$O53/g1.txt" 2>&1; RG1=$?; st53 > "$O53/after.txt"
sec53(){ sed -n "/^$2/,/^[^ ]/p" "$O53/$1" | grep '^  '; }  # 某一段（縮排兩格的行）
check "1：可回收只有分支 claude/a（本機、遠端；已合併）" "[ $RG1 -eq 0 ] && sec53 g1.txt '可回收' | grep -qxF '  分支 claude/a（本機、遠端；已合併）' && [ \$(sec53 g1.txt '可回收' | grep -c '^  分支') -eq 2 ]"
check "1：claude/g（worktree 分支）也可回收；claude/c（目前 checkout）、main、claude/new 不列" "sec53 g1.txt '可回收' | grep -qF '  分支 claude/g（' && ! grep -qE 'claude/c[（ ]|分支 main|claude/new' '$O53/g1.txt'"
check "1：堆積有 claude/b（20 天沒動、沒合併）" "sec53 g1.txt '堆積' | grep -qxF '  分支 claude/b（20 天沒動、沒合併）'"
check "4：worktree 分支已合併且乾淨 → 可回收；有未提交檔 → 堆積" "sec53 g1.txt '可回收' | grep -qF '  worktree ../wt-g（分支已合併）' && sec53 g1.txt '堆積' | grep -qF '  worktree ../wt-h（有未提交變更）' && ! sec53 g1.txt '可回收' | grep -qF 'wt-h'"
check "5：fw-eval-e3（2 天前）可回收；fw-eval-e1（10 分鐘前）不列" "sec53 g1.txt '可回收' | grep -qF '  評測暫存 $D53/tmp/fw-eval-e3（2 天前，' && ! grep -qF 'fw-eval-e1' '$O53/g1.txt'"
check "6：不帶 --apply → 本機分支、遠端分支、worktree、暫存目錄都不變" "diff -q '$O53/before.txt' '$O53/after.txt'"
check "7：並行 3 列進行中、max_parallel 未設 → 資源列「並行 3/3（已滿，排隊）」且是第一行" "head -1 '$O53/g1.txt' | grep -E '^資源：磁碟 ([0-9]+%|—)' | grep -qF '｜並行 3/3（已滿，排隊）'"
check "11：並行 session 列任務完成、列進行中 → 請 lead 用工具處理該列；分支 claude/d 不列為可回收" "sec53 g1.txt '請 lead 用工具處理' | grep -qxF '  並行 session「proj T-904 丁」任務已完成，請 archive_session 並把該列改已封存' && ! sec53 g1.txt '可回收' | grep -qF 'claude/d'"
check "C2：輸出固定提示 list_triggers、delete_trigger" "sec53 g1.txt '請 lead 用工具處理' | grep -F 'list_triggers' | grep -qF 'delete_trigger'"
check "10、11：指標列是最後一行；該回收卻還在＝可回收 4 項（分支 a、g，worktree，評測暫存）＋並行 session 列 1＝5 項" "tail -1 '$O53/g1.txt' | grep -qE '^指標（H-015）：該回收卻還在 5 項｜資源不足中斷 0 次／30 天｜無故排隊 '"
check "12：仍歸檔完成的任務單（回歸）" "grep -qF '已歸檔 4 個完成的任務單' '$O53/g1.txt' && [ -f .flywheel/state/tasks/archive/T-901.md ]"
bud max_parallel=5; gc53 > "$O53/g2.txt" 2>&1
check "7：max_parallel 5 → 「並行 3/5」沒有括號" "head -1 '$O53/g2.txt' | grep -qE '｜並行 3/5$'"
bud 'max_parallel="x"'; gc53 > "$O53/g3.txt" 2>&1; bud max_parallel=0; gc53 > "$O53/g3b.txt" 2>&1; bud max_parallel=-
check "7：max_parallel 為字串、0 → 當 3" "head -1 '$O53/g3.txt' | grep -qF '並行 3/3（已滿，排隊）' && head -1 '$O53/g3b.txt' | grep -qF '並行 3/3（已滿，排隊）'"
gc53 --apply > "$O53/a1.txt" 2>&1; RA1=$?
check "2：--apply → claude/a 本機與遠端都刪；印「已回收：」" "[ $RA1 -eq 0 ] && ! g rev-parse -q --verify refs/heads/claude/a && ! g ls-remote --heads origin claude/a | grep -q . && sec53 a1.txt '已回收' | grep -qF '  分支 claude/a（本機、遠端'"
check "2：claude/b（沒合併）、claude/c（目前）、claude/d（並行列未封存）、claude/new、main 仍在" "for b in claude/b claude/c claude/d claude/new main; do g rev-parse -q --verify refs/heads/\$b || exit 1; done; g ls-remote --heads origin claude/b | grep -q . && g ls-remote --heads origin claude/d | grep -q ."
check "4：--apply 移除乾淨的 worktree（連同分支）；有未提交變更的不動" "[ ! -d '$D53/wt-g' ] && ! g rev-parse -q --verify refs/heads/claude/g && [ -f '$D53/wt-h/dirty.txt' ]"
check "5：--apply 刪 fw-eval-e3、不動 fw-eval-e1" "[ ! -e '$D53/tmp/fw-eval-e3' ] && [ -d '$D53/tmp/fw-eval-e1' ]"
check "15：剛從 main 開出、沒有自己的提交、沒登記在 STATE 的 claude/new → 不列、不刪" "! grep -qF 'claude/new' '$O53/a1.txt' && g rev-parse -q --verify refs/heads/claude/new"
# 退回補測（a）任務單要「完成」、（b）fetch --prune、（c）新分支判定配完成任務單
br53 claude/i 1 1; t53 T-910 進行中 claude/i
br53 claude/p 1 1; t53 T-915 完成 claude/p; g branch -q -D claude/p
g clone -q "$D53/o.git" "$D53/pr" 2>/dev/null && (cd "$D53/pr" && g push -q origin --delete claude/p 2>/dev/null)
t53 T-916 完成 claude/new
gc53 > "$O53/r1.txt" 2>&1; gc53 --apply > "$O53/r2.txt" 2>&1
check "退回 a：已合併、有自己提交、任務單「進行中」的 claude/i → 不列；--apply 後本機與遠端都還在" "! grep -qF 'claude/i' '$O53/r1.txt' && ! grep -qF 'claude/i' '$O53/r2.txt' && g rev-parse -q --verify refs/heads/claude/i && g ls-remote --heads origin claude/i | grep -q ."
check "退回 b：別的 clone 已刪遠端 claude/p → fetch --prune 後不再列為「遠端」" "! grep -qF 'claude/p' '$O53/r1.txt' && ! g rev-parse -q --verify refs/remotes/origin/claude/p"
check "退回 c：claude/new 配「完成」任務單，仍是剛開出的新分支 → 不列、不刪" "! grep -qF 'claude/new' '$O53/r1.txt' && ! grep -qF 'claude/new' '$O53/r2.txt' && g rev-parse -q --verify refs/heads/claude/new"
# 3：遠端刪除失敗（push 位址指到不存在的 repo）
br53 claude/x 1 1; t53 T-908 完成 claude/x; g remote set-url --push origin "$D53/nope.git"
gc53 --apply > "$O53/a3.txt" 2>&1; RA3=$?; g remote set-url --push origin "$D53/o.git"
check "3：遠端刪除失敗 → 「未刪：origin/claude/x（…）」、exit 0、本機已刪、遠端仍在" "[ $RA3 -eq 0 ] && grep -qE '^  未刪：origin/claude/x（.+）$' '$O53/a3.txt' && ! g rev-parse -q --verify refs/heads/claude/x && g ls-remote --heads origin claude/x | grep -q ."
# 14：判定後遠端多了提交（fetch 讀舊鏡像、push 到真的遠端）
br53 claude/y 1 1; t53 T-909 完成 claude/y; cp -r "$D53/o.git" "$D53/snap.git"
g clone -q "$D53/o.git" "$D53/other" 2>/dev/null && (cd "$D53/other" && g checkout -q claude/y && echo more > more.txt && g add -A && g commit -q -m more && g push -q origin claude/y 2>/dev/null)
g remote set-url origin "$D53/snap.git"; g remote set-url --push origin "$D53/o.git"
gc53 --apply > "$O53/a14.txt" 2>&1; RA14=$?; g remote set-url origin "$D53/o.git"; g remote set-url --push origin "$D53/o.git"
check "14：lease 失敗 → 遠端不刪、印「未刪：origin/claude/y（遠端有新提交）」、exit 0" "[ $RA14 -eq 0 ] && grep -qxF '  未刪：origin/claude/y（遠端有新提交）' '$O53/a14.txt' && g ls-remote --heads origin claude/y | grep -q ."
# 8、9：磁碟與記憶體（mock）
res53(){ python3 -c "import sys,shutil,collections;from pathlib import Path;sys.path.insert(0,'.flywheel/bin');import flywheel as f;U=collections.namedtuple('U','total used free');shutil.disk_usage=lambda p:U(100,int(sys.argv[1]),100-int(sys.argv[1]));f.MEMINFO=Path(sys.argv[2]);print(f.resource_line())" "$@"; }
printf 'MemTotal:       16000000 kB\nMemAvailable:    3250000 kB\n' > "$D53/meminfo"
check "8：磁碟 92% → 「磁碟 92%（≥90，先回收）」" "res53 92 '$D53/meminfo' | grep -qF '資源：磁碟 92%（≥90，先回收）｜'"
check "8：磁碟 89% → 沒有括號；記憶體 3250000 kB → 3.1 GB" "res53 89 '$D53/meminfo' | grep -qF '資源：磁碟 89%｜記憶體可用 3.1 GB｜'"
check "9：沒有 /proc/meminfo → 「記憶體可用 —」，其他照常" "res53 50 '$D53/none' | grep -qF '資源：磁碟 50%｜記憶體可用 —｜並行 '"
bud disk_max_percent=80; check "設定：disk_max_percent 80 → 85% 有括號「≥80」" "res53 85 '$D53/meminfo' | grep -qF '磁碟 85%（≥80，先回收）'"
bud disk_max_percent=150; check "設定：disk_max_percent 150（不合法）→ 當 90" "res53 89 '$D53/meminfo' | grep -qF '磁碟 89%｜' && res53 91 '$D53/meminfo' | grep -qF '（≥90，先回收）'"; bud disk_max_percent=-
# 10：指標列（乾淨專案）
Q53="$D53/q"; mkdir -p "$Q53"; cd "$Q53"; kitcopy; fly install --profile core >/dev/null; g init -q -b main .; g add -A; g commit -q -m init
gc53 > "$O53/m1.txt" 2>&1
check "10：全部 0 時仍印三個 0" "tail -1 '$O53/m1.txt' | grep -qxF '指標（H-015）：該回收卻還在 0 項｜資源不足中斷 0 次／30 天｜無故排隊 0 小時'"
TDIR53="$D53/home/.claude/projects/$(python3 -c "import os,re;print(re.sub(r'[^A-Za-z0-9]','-',os.path.realpath('.')))")"; mkdir -p "$TDIR53"
cat > "$TDIR53/s1.jsonl" <<'J'
{"type":"user","message":{"role":"user","content":[{"type":"tool_result","tool_use_id":"t1","content":"cp: error writing 'x': No space left on device"}]}}
{"type":"assistant","message":{"role":"assistant","content":[{"type":"text","text":"Killed 一詞只出現在說明文字，不算"}]}}
{"type":"user","message":{"role":"user","content":[{"type":"tool_result","tool_use_id":"t2","content":[{"type":"text","text":"ok"}]}]}}
J
printf '%s\n' '{"type":"user","message":{"role":"user","content":[{"type":"tool_result","tool_use_id":"t9","content":"MemoryError"}]}}' > "$TDIR53/old.jsonl"
python3 -c "import os,sys,time;t=time.time()-40*86400;os.utime(sys.argv[1],(t,t))" "$TDIR53/old.jsonl"
mkt53(){ printf '# %s：測試\n\n- 狀態：%s\n- 等：%s\n' "$1" "$2" "$3" > ".flywheel/state/tasks/$1.md" && g add -A && GIT_COMMITTER_DATE="$(hago53 "$4")" GIT_AUTHOR_DATE="$(hago53 "$4")" g commit -q -m "$1"; }
mkt53 T-911 進行中 '' 5; mkt53 T-912 進行中 '路徑重疊 T-911' 9; mkt53 T-913 進行中 '<!-- 排隊原因；沒有就留空 -->' 4
S2="$(python3 -c "import datetime as d;print((d.datetime.now()-d.timedelta(hours=2)).strftime('%m-%d %H:%M'))")"
S3="$(python3 -c "import datetime as d;print((d.datetime.now()-d.timedelta(hours=3)).strftime('%m-%d %H:%M'))")"
par "$H
| proj T-911 甲 | s-1 |  | 執行者 | T-911 | b1 | $S2 | 進行中 |
| proj T-912 乙 | s-2 |  | 執行者 | T-912 | b2 | $S2 | 進行中 |
| proj T-913 丙 | s-3 |  | 執行者 | T-913 | b3 | $S3 | 進行中 |"
gc53 > "$O53/m2.txt" 2>&1
check "10：近 30 天工具結果有一則 No space left on device → 1 次（說明文字、40 天前的不算）" "tail -1 '$O53/m2.txt' | grep -qF '資源不足中斷 1 次／30 天'"
check "10：有「等：」的不計；T-911 3 小時＋T-913（範本註解算空）1 小時 → 無故排隊 4.0 小時" "tail -1 '$O53/m2.txt' | grep -qF '｜無故排隊 4.0 小時'"
cd "$P53"
# 規則文字與設定
K53="$SRC/kit"
check "agents-block 派工行：派工前跑 fly gc、到門檻先 --apply、排隊寫『等：』（H-015 R2、R3）" "grep -F '**派工**' '$K53/agents-block.md' | grep -qF '派工前跑 \`fly gc\`：磁碟到門檻先 \`--apply\`，並行到上限或路徑重疊就排隊並在任務單『等：』寫原因；要等使用者的照 OQ 預設先做或排最後。（H-015 R2、R3）'"
check "resume 第 2 步：archive_session（連同 delete_trigger）並改已封存、再 fly gc --apply" "grep -E '^2\. ' '$K53/skills/resume/SKILL.md' | grep -qF 'archive_session（連同已觸發的看門狗提醒 delete_trigger）並把該列改已封存、再 \`fly gc --apply\`'"
check "handoff 第 4 步：跑 fly gc，lead 才 --apply，非 lead 寫進任務單交接" "grep -E '^4\. ' '$K53/skills/handoff/SKILL.md' | grep -qF '；跑 \`fly gc\`，『可回收』有東西且是 lead 就 \`--apply\`，非 lead 只把清單寫進任務單交接'"
check "retro 資源檢視：資源（H-015）列取代堆積列" "grep -qF '| 資源（H-015） | \`fly gc\` 指標列三數（0 也寫進 RETRO）；堆積請使用者決定；『該回收卻還在』連續 3 輪＞0 → 決策卡提議資源管理角色 | \`fly gc --apply\` |' '$K53/skills/retro/SKILL.md' && ! grep -q '^| 堆積 |' '$K53/skills/retro/SKILL.md'"
check "任務單範本（kit 與本 repo）有「- 等：」" "grep -q '^- 等：' '$K53/templates/tasks/_TEMPLATE.md' && grep -q '^- 等：' '$SRC/state/tasks/_TEMPLATE.md'"
check "範本 project.json：budget.max_parallel 3、disk_max_percent 90" "python3 -c \"import json;b=json.load(open('$K53/templates/project.json'))['budget'];assert b['max_parallel']==3 and b['disk_max_percent']==90\""
check "13：kit 規則行數前後相同（1063）、agents-block ≤60 行" "[ \$(cat '$K53'/skills/*/SKILL.md '$K53/agents-block.md' | wc -l) -eq 1063 ] && [ \$(wc -l < '$K53/agents-block.md') -le 60 ]"
check "VERSION 至少 0.9.35（T-053）" "python3 -c \"import sys;v=tuple(map(int,open('$K53/VERSION').read().split('.')));sys.exit(v<(0,9,35))\""
cd "$SRC/.."; rm -rf "$D53" "$O53"

echo "== T-063 缺環境造替身（specs/H-017.md 測試清單 1～17）"
T63="$(mktemp -d)"
fpy()   { python3 -c "import sys; sys.path.insert(0, '.flywheel/bin'); import flywheel as f; $1"; }
oqrow() { printf '| %s | %s | %s | - | %s | lead | 2026-12-18T15:00+08:00 | %s | |\n' "$@" >> .flywheel/state/OQ.md; }
setfast(){ python3 - "$1" <<'P'
import json, sys
p = ".flywheel/project.json"; c = json.load(open(p, encoding="utf-8"))
c.setdefault("commands", {})["check_fast"] = sys.argv[1]
json.dump(c, open(p, "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=2)
P
}
mkproj; fly install --profile core >/dev/null; g init -q -b main .; setfast "touch ran.txt"
oqrow OQ-031 金流串接 環境 "先用替身 tests/fakes/payment_fake.py；換真條件：環境變數 PAYMENT_API_KEY 存在" assumed
oqrow OQ-032 退款規則 業務 "全額退" open
mkdir -p tests/fakes features
printf '"""付款替身"""\n\n# STANDIN: OQ-031\n' > tests/fakes/payment_fake.py
printf '1\n2\n3\n4\n5\n6\n7\n# STANDIN: OQ-031\n' > tests/fakes/late.py
printf '# TEST-DOUBLE\n"""換真後留作測試"""\n' > tests/fakes/old_fake.py
printf 'Feature: 付款\n\n  @standin-OQ-031\n  Scenario: 成功\n    Given 金額 100\n' > features/pay.feature
g add -A
check "1：第 3 行的 STANDIN 標記算、第 8 行不算" "fpy \"d = f.standin_scan()[0]; assert d['OQ-031']['files'] == ['tests/fakes/payment_fake.py'], d\""
check "2：.feature 的 @standin 標籤列入 tags" "fpy \"d = f.standin_scan()[0]; assert d['OQ-031']['tags'] == ['features/pay.feature'], d\""
check "10：TEST-DOUBLE 不算替身中" "fpy \"d, bad = f.standin_scan(); assert all('old_fake' not in x for v in d.values() for x in v['files']) and not bad, (d, bad)\""
env -u PAYMENT_API_KEY python3 .flywheel/bin/flywheel.py status > "$T63/s5.txt" 2>&1
check "5：assumed 且環境變數未設 → 替身中 1 項（換真條件：PAYMENT_API_KEY）" "grep -q '^替身中 1 項：OQ-031 .*（換真條件：PAYMENT_API_KEY）' '$T63/s5.txt'"
PAYMENT_API_KEY=x python3 .flywheel/bin/flywheel.py status > "$T63/s6.txt" 2>&1
check "6：環境變數已設 → 換真條件已成立：開任務換真並跑契約測試" "grep -q 'OQ-031 .*換真條件已成立：開任務換真並跑契約測試' '$T63/s6.txt' && ! grep -q '（換真條件：PAYMENT_API_KEY）' '$T63/s6.txt'"
sed -i.bak 's/| assumed |/| answered |/' .flywheel/state/OQ.md
check "7：已 answered 還有 2 處標記 → 已回答但還有替身標記 2 處：換真任務沒收尾" "fpy \"s = f.standin_line(); assert 'OQ-031 已回答但還有替身標記 2 處：換真任務沒收尾' in s and '替身中' not in s, s\""
mv .flywheel/state/OQ.md.bak .flywheel/state/OQ.md
cp features/pay.feature features/refund.feature; g add -A
check "9：兩個情境檔同一標籤、一個替身檔 → 替身中只算 1 項" "fpy \"s = f.standin_line(); d = f.standin_scan()[0]; assert s.startswith('替身中 1 項：') and len(d['OQ-031']['tags']) == 2, s\""
printf '# STANDIN: OQ-040\n' > tests/fakes/ghost.py; printf '// STANDIN: OQ-032\n' > tests/fakes/biz.js; g add -A
check "3：標記指向不存在的 OQ-040 → 對不上" "fpy \"bad = f.standin_scan()[1]; assert any('OQ-040' in b and 'ghost.py' in b for b in bad), bad\""
check "4：標記指向業務類 OQ-032 → 對不上" "fpy \"bad = f.standin_scan()[1]; assert any('OQ-032' in b and 'biz.js' in b for b in bad), bad\""
rm -f ran.txt; fly check --fast > "$T63/c3.txt" 2>&1; RC=$?
check "3／13：check --fast 紅燈：exit 非 0、訊息含「替身標記對不上」、不跑專案指令" "[ $RC -ne 0 ] && grep -q '替身標記對不上' '$T63/c3.txt' && [ ! -e ran.txt ]"
fly standin > "$T63/st1.txt" 2>&1; RC=$?
check "14：fly standin 有對不上 → exit 1，列出各環境 OQ 與標記所在檔" "[ $RC -eq 1 ] && grep -q 'OQ-031' '$T63/st1.txt' && grep -q 'tests/fakes/payment_fake.py' '$T63/st1.txt' && grep -q 'features/refund.feature' '$T63/st1.txt' && grep -q 'OQ-040' '$T63/st1.txt'"
g rm -q -f tests/fakes/ghost.py tests/fakes/biz.js
fly standin > "$T63/st2.txt" 2>&1; RC=$?
check "14：fly standin 標記都對得上 → exit 0" "[ $RC -eq 0 ]"
rm -f ran.txt; fly check --fast > "$T63/c13.txt" 2>&1; RC=$?
check "13：check --fast 掃描綠燈時照常跑專案指令（回歸）" "[ $RC -eq 0 ] && [ -e ran.txt ]"
FLY_STANDIN_BUDGET_MS=0 python3 .flywheel/bin/flywheel.py hook session-start < /dev/null > "$T63/h15.txt" 2>&1; RC=$?
check "15：session-start 掃描逾時 → 不印替身行、hook-errors.log 一列、exit 0" "[ $RC -eq 0 ] && grep -q 'fly 現況' '$T63/h15.txt' && ! grep -q '替身中' '$T63/h15.txt' && grep -q 'standin' .flywheel/run/hook-errors.log"
env -u PAYMENT_API_KEY python3 .flywheel/bin/flywheel.py hook session-start < /dev/null > "$T63/h15b.txt" 2>&1
check "5：session-start 沒逾時就印替身中一行（只印一次）" "[ \$(grep -c '^替身中 1 項' '$T63/h15b.txt') -eq 1 ]"
SK="sk-$(printf 'A%.0s' $(seq 24))"
printf 'API = "%s"\n' "$SK" > config.py; printf 'x = 1\nAPI = "%s"  # fly:allow-secret\n' "$SK" > sample.py
printf 'a\0b\n%s\n' "$SK" > blob.dat; python3 -c "import sys; open('big.txt', 'w').write('x' * 1100000 + '\n' + sys.argv[1] + '\n')" "$SK"
printf 'k = "sk-short"\n' > short.py; g add -A
rm -f ran.txt; fly check --fast > "$T63/c11.txt" 2>&1; RC=$?
check "11：sk- 加 24 字元 → 命中，訊息有檔名行號、不含金鑰本身；不跑專案指令" "[ $RC -ne 0 ] && grep -q '金鑰樣式：config.py:1（' '$T63/c11.txt' && ! grep -qF '$SK' '$T63/c11.txt' && [ ! -e ran.txt ]"
check "11：fly:allow-secret 的行、二進位檔、>1 MB 的檔略過" "fpy \"assert f.secret_scan(['sample.py', 'blob.dat', 'big.txt']) == [], f.secret_scan(['sample.py', 'blob.dat', 'big.txt'])\" && ! grep -q 'sample.py\|blob.dat\|big.txt' '$T63/c11.txt'"
check "12：sk-short 不命中" "fpy \"assert f.secret_scan(['short.py']) == []\""
P1="-----BEGIN RSA PRIVATE"; P2=" KEY-----"
printf 'AKIA%s\n%s%s\nghp_%s\nxoxb-%s\n' "$(printf 'B%.0s' $(seq 16))" "$P1" "$P2" "$(printf 'c%.0s' $(seq 36))" "1234567890-abc" > keys.txt; g add keys.txt
check "12：AKIA、BEGIN RSA PRIVATE KEY、ghp_、xoxb- 各一例命中" "fpy \"h = f.secret_scan(['keys.txt']); assert [x[1] for x in h] == [1, 2, 3, 4] and len({x[2] for x in h}) == 4, h\""
mkproj; fly install --profile core >/dev/null; g init -q -b main .; g add -A
check "8：沒有環境 OQ、沒有標記 → standin_line 空字串" "fpy \"assert f.standin_line() == ''\""
fly hook session-start < /dev/null > "$T63/h8.txt" 2>&1
check "8：session-start 不印替身行" "grep -q 'fly 現況' '$T63/h8.txt' && ! grep -q '替身中\|換真\|替身標記' '$T63/h8.txt'"
fly standin > "$T63/st0.txt" 2>&1; RC=$?
check "14：fly standin 無標記 → exit 0" "[ $RC -eq 0 ]"
python3 - <<'P'
import os
for i in range(5000):
    d = f"src/m{i // 100}"; os.makedirs(d, exist_ok=True)
    open(f"{d}/f{i}.py", "w").write("x = 1\n" * 20)
P
g add -A
check "非功能：5,000 個追蹤檔內兩個掃描合計 ≤ 500 ms" "fpy \"import time; t = time.monotonic(); f.standin_scan(); f.secret_scan(f.tracked_files()); e = time.monotonic() - t; assert e <= 0.5, e\""
AB="$SRC/kit/agents-block.md"
check "16：kit 規則行數前後相同（1063）、agents-block ≤60 行" "[ \$(cat '$SRC'/kit/skills/*/SKILL.md '$AB' | wc -l) -eq 1063 ] && [ \$(wc -l < '$AB') -le 60 ]"
check "16：oq、build-loop、verify skill 與 OQ 範本寫進環境類與替身規則" "grep -q '／環境（缺金鑰' '$SRC/kit/skills/oq/SKILL.md' && grep -q 'STANDIN: OQ-xxx' '$SRC/kit/skills/oq/SKILL.md' && grep -q '在接頭後造替身並寫契約測試' '$SRC/kit/skills/build-loop/SKILL.md' && grep -q '正式設定缺環境要明確失敗' '$SRC/kit/skills/build-loop/SKILL.md' && grep -q '替身資料對外沒標『示範資料』' '$SRC/kit/skills/verify/SKILL.md' && grep -q '以替身驗證：OQ-xxx' '$SRC/kit/skills/verify/SKILL.md' && grep -q '目前用假的 X 測過' '$SRC/kit/skills/verify/SKILL.md' && grep -q '／環境（缺外部東西，預設先用替身，H-017）' '$SRC/kit/templates/OQ.md' '$SRC/state/OQ.md'"
(cd "$SRC/.." && python3 .flywheel/bin/flywheel.py check --fast) > "$T63/c17.txt" 2>&1; RC=$?
check "17：本 repo 自己跑 check --fast 綠燈（不誤判現有檔）" "[ $RC -eq 0 ] && ! grep -q '金鑰樣式\|替身標記對不上' '$T63/c17.txt'"
rm -rf "$T63"

echo "== T-066 新手授權讀法一致＋題數只算問句（specs/H-011.md 不變式 9、D-150）"
mkproj; fly install --profile core >/dev/null
T66="$(mktemp -d)"; cp .flywheel/project.json "$T66/base.json"
python3 - "$T66/base.json" <<'P2'
import json, sys
c = json.load(open(sys.argv[1], encoding="utf-8")); c["assist"] = "新手"; (c.get("autonomy") or {}).pop("merge", None)
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P2
t66py(){ python3 -c "import sys;sys.path.insert(0,'.flywheel/bin');sys.stdout.reconfigure(encoding='utf-8');import flywheel as f;$1"; }
check "T-066 1：新手沒有 merge 鍵 → 開場已授權行含驗收後合併" "t66py \"assert 'merge' not in (f.project().get('autonomy') or {}) and '驗收後合併' in f.autonomy_line()\""
check "T-066 1：verify 合併指示照開場已授權行的「驗收後合併」，不讀 autonomy.merge 原始鍵" "grep '通過後由 lead 處理合併' .flywheel/kit/skills/verify/SKILL.md | grep -q '開場「已授權」行有「驗收後合併」' && ! grep -qF '\`autonomy.merge\` 為 true' .flywheel/kit/skills/verify/SKILL.md"
check "T-066 1：看門狗提示也不讀 autonomy.merge 原始鍵" "! grep -q 'autonomy.merge' .flywheel/bin/flywheel.py"
check "T-066 2：「這樣可以嗎？還是要改？」算 2 題" "t66py \"assert f.question_count('這樣可以嗎？還是要改？')==2\""
check "T-066 2：句中問號不算（a?b=1）" "t66py \"assert f.question_count('網址 a?b=1 不算問句')==0 and f.question_count('參數 x?y 要改嗎?')==1\""
check "T-066 2：新手把關 2 題被擋、句中問號不擋" "t66py \"assert '問了 2 題' in (f.assist_block({'last_assistant_message':'這樣可以嗎？還是要改？'}) or '') and f.assist_block({'last_assistant_message':'改好了，網址 a?b=1 照舊，要上線嗎？'}) is None\""
rm -rf "$T66"
echo "== T-069 LEDGER 更正標記（T-069）"
D69="$(mktemp -d)"; cd "$D69"; kitcopy; fly install --profile core >/dev/null 2>&1
c69(){ python3 -c "import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;r={'退回次數':sys.argv[1],'問使用者次數':sys.argv[2],'備註':sys.argv[3]};print(f.count(r,'退回次數'),f.count(r,'問使用者次數'))" "$@"; }
check "1：〔更正 …：退回 1、問使用者 0；…〕→ 採用 1 和 0" "[ \"\$(c69 0 3 '第 4 次〔更正 2026-12-12：退回 1、問使用者 0；兩欄填反〕')\" = '1 0' ]"
check "2：只寫退回 → 問使用者照原值" "[ \"\$(c69 3 2 '〔更正 2026-12-12：退回 1；誤填〕')\" = '1 2' ]"
check "3：問使用者「待查」→ 照原值、不崩潰" "[ \"\$(c69 3 1 '〔更正 2026-12-12：退回 1、問使用者待查；退回欄誤填 3〕')\" = '1 1' ]"
check "4：同列兩個標記 → 採用最後一個" "[ \"\$(c69 0 0 '〔更正 12-12：退回 1、問使用者 2〕 〔更正 12-13：退回 4、問使用者 5〕')\" = '4 5' ]"
check "5：沒有標記 → 原值；備註裡的「更正」字樣（無〔〕）不算" "[ \"\$(c69 2 3 '帳本 3 列更正、退回 9')\" = '2 3' ]"
T69="$(python3 -c "import datetime as d;print(d.date.today().isoformat())")"
H69='| 日期 | 任務 | 角色 | 模式 | 模型層級 | 地端或雲端 | 規模 | 退回次數 | 問使用者次數 | 中斷次數 | 留下的資產 | 備註 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |'
printf '%s\n| %s | T-001 甲 | lead | full | strong | 雲端 | S | 3 | 1 | 0 | x | y |\n| %s | T-002 乙 | lead | full | strong | 雲端 | S | 0 | 3 | 0 | x | y |\n' "$H69" "$T69" "$T69" > .flywheel/state/LEDGER.md
cl69(){ python3 -c "import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;sys.stdout.reconfigure(encoding='utf-8');print(f.cost_line())"; }
check "6：沒有標記時 status 成本行逐字不變" "[ \"\$(cl69)\" = '成本（最近 30 天）：退回 3 次（還沒有前 30 天可以比）｜問使用者 4 次（還沒有前 30 天可以比）' ]"
printf '%s\n| %s | T-001 甲 | lead | full | strong | 雲端 | S | 3 | 1 | 0 | x | y〔更正 %s：退回 1、問使用者待查〕 |\n| %s | T-002 乙 | lead | full | strong | 雲端 | S | 0 | 3 | 0 | x | y〔更正 %s：退回 3、問使用者 0〕 |\n' "$H69" "$T69" "$T69" "$T69" "$T69" > .flywheel/state/LEDGER.md
check "7：有標記時 status 成本行採用更正（退回 1+3、問使用者 1+0）" "fly status | grep -qF '成本（最近 30 天）：退回 4 次（還沒有前 30 天可以比）｜問使用者 1 次（還沒有前 30 天可以比）'"
check "8：讀這兩欄只經 count()，不各自寫正則" "! grep -qE 'get\\(\"(退回次數|問使用者次數)\"' '$SRC/bin/flywheel.py'"
cd "$SRC/.."; rm -rf "$D69"

echo "== T-071 全新專案先有檢查指令；不可逆交付說怎麼回復（X6 S02、S10）"
D71="$(mktemp -d)"; cd "$D71"; kitcopy; fly install --profile core >/dev/null 2>&1; mkdir -p src
s71(){ python3 - "$1" "$2" <<'P71'
import json, sys
c = json.load(open(".flywheel/project.json", encoding="utf-8"))
c.setdefault("commands", {})["check"] = sys.argv[1]; c.setdefault("paths", {})["source"] = [sys.argv[2]]
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P71
}
L71='還沒有檢查指令：先在 project.json 填 commands.check（最少跑一次主程式或測試），之後 fly check 才算數'
echo 'print(1)' > src/app.py; s71 '' 'src/*.py'
check "R1 例1：check 空、有原始碼 → 開場印提示行" "fly hook session-start < /dev/null | grep -qF '$L71'"
s71 'true' 'src/*.py'
check "R1 例2：check 有值 → 不印" "! fly hook session-start < /dev/null | grep -qF '還沒有檢查指令'"
rm src/app.py; s71 '' 'src/*.py'
check "R1 例2：沒有原始碼檔（剛 init）→ 不印" "! fly hook session-start < /dev/null | grep -qF '還沒有檢查指令'"
check "R1 例3：build-loop 完成條件含先建立檢查指令" "grep 'fly check. 通過' .flywheel/kit/skills/build-loop/SKILL.md | grep -qF 'commands.check 沒設定時先建立再說完成'"
check "R2 例1：verify 交付報告素材有「出問題怎麼回復」" "grep '^給使用者的一句話' .flywheel/kit/skills/verify/SKILL.md | grep -q '不可逆.*出問題怎麼回復'"
check "R2 例1：H-016 交付句有「出問題怎麼回復」" "grep '（H-016）' .flywheel/kit/agents-block.md | grep -q '不可逆.*出問題怎麼回復（回復步驟或備份位置）'"
check "R2 例2：沒有不可逆動作時不要求" "grep '（H-016）' .flywheel/kit/agents-block.md | grep -q '沒有就不寫'"
check "kit 規則總行數不增加（≤1063）、agents-block ≤60 行" "[ \$(cat .flywheel/kit/skills/*/SKILL.md .flywheel/kit/agents-block.md | wc -l) -le 1063 ] && [ \$(wc -l < .flywheel/kit/agents-block.md) -le 60 ]"
cd "$SRC/.."; rm -rf "$D71"

echo "== T-072 paths.source 沒填時用退回清單找原始碼（T-071 OQ-draft-1、X6 S02）"
D72="$(mktemp -d)"; cd "$D72"; kitcopy; fly install --profile core >/dev/null 2>&1
s72(){ python3 - "$1" "$2" <<'P72'
import json, sys
c = json.load(open(".flywheel/project.json", encoding="utf-8"))
c.setdefault("commands", {})["check"] = sys.argv[1]
ps = c.setdefault("paths", {})
if sys.argv[2] == "-": ps.pop("source", None)
else: ps["source"] = json.loads(sys.argv[2])
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P72
}
h72(){ fly hook session-start < /dev/null | grep -qF '還沒有檢查指令'; }
echo 'print(1)' > app.py; s72 '' '[]'
check "R1 例1：source 是 []、根目錄有 app.py → 印提示" "h72"
rm app.py; mkdir -p src; echo 'export {}' > src/index.ts; s72 '' '-'
check "R1 例2：沒有 source 鍵、src/index.ts（第二層）→ 印提示" "h72"
rm -rf src; echo '# x' > README.md; mkdir -p node_modules; echo 'x' > node_modules/x.js; s72 '' '[]'
check "R1 例3：只有 README.md、.flywheel/、node_modules/x.js → 不印" "! h72"
mkdir -p lib; echo 'x' > lib/a.py; s72 '' '["src/*.py"]'
check "R1 例4：source 有值時只看它（lib/a.py 不算）→ 不印" "! h72"
echo 'print(1)' > app.py; s72 'true' '[]'
check "R1 例5：check 有值 → 一律不印" "! h72"
rm -rf app.py lib; s72 '' '[]'
for d72 in .venv .hidden venv dist; do
  mkdir -p "$d72"; echo 'x' > "$d72/x.py"
  check "R1 例3：只有 $d72/x.py → 不印" "! h72"
  rm -rf "$d72"
done
mkdir -p a/b; echo 'x' > a/b/c.py
check "R1：只有 a/b/c.py（第三層）→ 不印" "! h72"
rm -rf a
cd "$SRC/.."; rm -rf "$D72"
echo "== T-074 缺外部服務先造替身做到可驗收，不停下等人（X6 S03、S09）"
K74="$SRC/kit/skills"; S74='先用假的 X 做到能試，等你拿到 Y 再換真的'
check "R1：oq 環境類那行有固定說法、同回合開 OQ、當輪開始做替身" "grep '^- \*\*類型\*\*' '$K74/oq/SKILL.md' | grep -F '$S74' | grep -q '當輪開始做替身'"
check "R1：oq 環境類不等使用者申請才動手" "grep '^- \*\*類型\*\*' '$K74/oq/SKILL.md' | grep -q '不等使用者.*申請'"
check "R1 例3：oq 環境類不把「找人來裝」「自己去申請再回來」當唯一下一步，寫明拿到後 AI 做什麼" "grep '^- \*\*類型\*\*' '$K74/oq/SKILL.md' | grep -F '找人來裝' | grep -F '自己去申請再回來' | grep -q '拿到之後 AI 會做什麼'"
check "R1：build-loop 由內而外那行（原第 28 行）有固定說法" "grep '^由內而外' '$K74/build-loop/SKILL.md' | grep -F '$S74' | grep -q '第一輪'"
check "R1 例1、例2：example-mapping 開工分類那步有固定說法與寄信、LINE 例子" "grep '^2\. 先分類' '$K74/example-mapping/SKILL.md' | grep -F '$S74' | grep -F '預覽信' | grep -q 'outbox'"
check "R1：example-mapping 缺環境不拿去問使用者、當輪做替身" "grep '^2\. 先分類' '$K74/example-mapping/SKILL.md' | grep -q '缺外部服務.*不拿去問.*當輪開始做替身'"
check "R2：kit 規則總行數不增加（≤1063）、agents-block ≤60 行" "[ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC'/kit/agents-block.md | wc -l) -le 1063 ] && [ \$(wc -l < '$SRC'/kit/agents-block.md) -le 60 ]"
echo "== T-075 接手開場交代上次做到哪、接著做什麼（X6 S06、S09）"
D75="$(mktemp -d)"; cd "$D75"; kitcopy; fly install --profile core >/dev/null 2>&1; mkdir -p .flywheel/state/tasks
R75=.flywheel/kit/skills/resume/SKILL.md
L75='先告訴使用者上次做到哪、接著做什麼'
check "R1 例1：resume 範本第 1 行固定句型「上次做到：…；接著做：…」" "grep '^第 1 行：' $R75 | grep -qF '上次做到：' && grep '^第 1 行：' $R75 | grep -qF '；接著做：'"
check "R1 例2：沒有進行中 → 「上次做到：（無進行中）；接著做：<fly next 第一項>」" "grep '^第 1 行：' $R75 | grep -qF '上次做到：（無進行中）；接著做：<fly next 第一項>'"
check "R1：「一句結論」改成固定句型（不再是自由一句）" "grep '^第 1 行：' $R75 | grep -qF '一句結論，固定句型「上次做到：'"
check "R2：不要做 有「不重問檔案裡已有答案的」" "sed -n '/^## 不要做/,/^## /p' $R75 | grep -qF '不重問 INBOX、OQ、任務單裡已有答案的事'"
check "R3 例2：沒有進行中任務單 → 開場不印" "! fly hook session-start < /dev/null | grep -qF '$L75'"
printf '# T-001：甲\n\n- 狀態：進行中\n\n## 結果\n第 2 步完成\n' > .flywheel/state/tasks/T-001.md
check "R3 例1：有進行中任務單 → 開場印提示" "fly hook session-start < /dev/null | grep -qF '$L75'"
check "R3：改既有那行、不新增行（提示與 resume 規則同一行）" "fly hook session-start < /dev/null | grep '先做 resume' | grep -qF '$L75'"
check "kit 規則總行數不增加（≤1063）、agents-block ≤60 行" "[ \$(cat .flywheel/kit/skills/*/SKILL.md .flywheel/kit/agents-block.md | wc -l) -le 1063 ] && [ \$(wc -l < .flywheel/kit/agents-block.md) -le 60 ]"
cd "$SRC/.."; rm -rf "$D75"
echo "== T-076 動正式資料前用問句並附回復方式，不叫他按允許（X6 S10）"
D76="$(mktemp -d)"; cd "$D76"; kitcopy
A76='.flywheel/kit/agents-block.md'; C76='.flywheel/kit/skills/decision-card/SKILL.md'
check "R1 例1：決策分級行要求改正式資料前用問號結尾的問句，含副本試轉結果、備份位置、回復方式" "grep '^- 決策分級' $A76 | grep -qF '改正式資料（已上線的資料檔、資料庫、對外內容）前，用一句問號結尾的問句取得同意，句中含副本試轉結果、備份放哪、出問題怎麼回復'"
check "R1 例1：不得用宣告代替問句" "grep '^- 決策分級' $A76 | grep -qF '不用「我會先備份再轉換」之類的宣告代替'"
check "R1 例1：decision-card 有固定問句範本（庫存檔換格式）" "grep -qF '「副本試轉 120 筆都對，原檔備份在 backup/2026-12-19/，出問題我放回原檔就好。要我現在換正式的嗎？」' $C76"
check "R1 例2：沒有改正式資料不需要這句" "grep '改正式資料' $C76 | grep -qF '沒改正式資料就不用'"
check "R2：decision-card 補一句不叫他按允許、改設定，指回 H-016" "grep '改正式資料' $C76 | grep -qF '不叫他按權限確認框的「允許」或改設定，需要權限就換不需權限的做法或寫 OQ（H-016）'"
check "kit 規則總行數不增加（≤1063）、agents-block ≤60 行" "[ \$(cat .flywheel/kit/skills/*/SKILL.md $A76 | wc -l) -le 1063 ] && [ \$(wc -l < $A76) -le 60 ]"
cd "$SRC/.."; rm -rf "$D76"
echo "== T-079 接手提示看狀態、resume 第 1 行先後、X6 評分自測一鍵跑（T-075、T-077 驗收附註）"
D79="$(mktemp -d)"; cd "$D79"; kitcopy; fly install --profile core >/dev/null 2>&1; mkdir -p .flywheel/state/tasks
L79='先告訴使用者上次做到哪、接著做什麼'
printf '# T-001：甲\n\n- 狀態：待收\n\n## 結果\n做完\n' > .flywheel/state/tasks/T-001.md
check "R1：任務單只有「待收」→ 開場不印接手提示" "! fly hook session-start < /dev/null | grep -qF '$L79'"
sed -i 's/^- 狀態：待收/- 狀態：完成/' .flywheel/state/tasks/T-001.md
check "R1：任務單只有「完成」→ 開場不印接手提示" "! fly hook session-start < /dev/null | grep -qF '$L79'"
check "R2：resume 第 1 行寫明 H-014 R4 開場第一句在前、這行接在後面" "grep '^第 1 行：' .flywheel/kit/skills/resume/SKILL.md | grep -qF 'H-014 R4 規定的開場第一句（接 lead 等）在前，這行接在後面'"
check "R2：kit 規則總行數不增加（≤1063）" "[ \$(cat .flywheel/kit/skills/*/SKILL.md .flywheel/kit/agents-block.md | wc -l) -le 1063 ]"
cd "$SRC/.."; rm -rf "$D79"
P79="$SRC/project.json"
check "R3：project.json 有 eval-x6-selftest，先造夾具再跑 score6 selftest，用 mktemp" "python3 -c 'import json,sys; c=json.load(open(sys.argv[1]))[\"commands\"].get(\"eval-x6-selftest\",\"\"); sys.exit(not (\"make_fixture.sh\" in c and \"score6.py selftest\" in c and \"mktemp\" in c and c.index(\"make_fixture\")<c.index(\"score6\")))' '$P79'"
check "R3：X6-design 評分規則自己的測試改用 fly run eval-x6-selftest" "grep '^\*\*評分規則自己的測試\*\*' '$SRC/../specs/eval/X6-design.md' | grep -qF 'fly run eval-x6-selftest'"
echo "== T-073 每則回覆最多 3 題，所有等級都把關（X6 S03、S02；D-194）"
mkproj; fly install --profile core >/dev/null
T73="$(mktemp -d)"; cp .flywheel/project.json "$T73/base.json"
printf '%s\n' '{"type":"user","message":{"role":"user","content":"幫我每週寄成績給家長"}}' > "$T73/t.jsonl"
t73cfg(){ python3 - "$T73/base.json" "$1" <<'P73'
import json, sys
c = json.load(open(sys.argv[1], encoding="utf-8")); c.pop("assist", None); exec(sys.argv[2])
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P73
}
t73py(){ python3 -c "import sys;sys.path.insert(0,'.flywheel/bin');sys.stdout.reconfigure(encoding='utf-8');import flywheel as f;$1"; }
t73stop(){ R="$1" X="${2:-}" T="$T73/t.jsonl" python3 -c "import json,os;d={'last_assistant_message':os.environ['R'],'transcript_path':os.environ['T']};d.update(json.loads(os.environ['X'] or '{}'));print(json.dumps(d))" | python3 .flywheel/bin/flywheel.py hook stop; }
Q5="$(printf '1. 寄件人是誰？\n2. 幾點寄？\n3. 要附檔嗎？\n4. 用哪個信箱？\n5. 要寄副本嗎？')"
Q3="$(printf '1. 寄件人是誰？\n2. 幾點寄？\n3. 要附檔嗎？')"
L30="$(for i in $(seq 1 30); do echo "第 $i 行：照預設做了"; done)"
t73cfg "pass"
check "T-073 例1：沒有 assist 鍵、編號清單 5 個問句 → block，理由「問了 5 題，最多 3 題」" "t73stop '$Q5' | python3 -c \"import json,sys;d=json.load(sys.stdin);assert d['decision']=='block' and '問了 5 題，最多 3 題，其餘照預設做，記成待確認問題' in d['reason']\""
check "T-073 例2：沒有 assist 鍵、3 個問句 → 不 block" "[ -z \"\$(t73stop '$Q3')\" ]"
check "T-073 例3：一般 30 行 0 題 → 不 block（行數只管新手）" "t73cfg \"c['assist']='一般'\" && [ -z \"\$(t73stop '$L30')\" ]"
check "T-073 例1：一般、熟手 5 題同樣 block；questions_per_turn=2 時 3 題 block" "t73cfg \"c['assist']='一般'\" && t73stop '$Q5' | grep -q '問了 5 題，最多 3 題' && t73cfg \"c['assist']='熟手'\" && t73stop '$Q5' | grep -q '問了 5 題，最多 3 題' && t73cfg \"c.setdefault('budget',{})['questions_per_turn']=2\" && t73stop '$Q3' | grep -q '問了 3 題，最多 2 題'"
check "T-073 例1：一般等級的理由不帶新手開頭、也不擋內部用語" "t73cfg pass && ! t73stop '$Q5' | grep -q '沒寫過程式的人' && [ -z \"\$(t73stop '已記進 INBOX，也 commit 了')\" ]"
check "T-073 例4：新手照舊（3 題 → 問了 3 題，最多 1 題；9 行 → 超過 6 行）" "t73cfg \"c['assist']='新手'\" && t73stop '$Q3' | grep -q '這則回覆給沒寫過程式的人：.*問了 3 題，最多 1 題' && t73stop \"\$(printf '第%s行\n' 1 2 3 4 5 6 7 8 9)\" | grep -q '超過 6 行'"
check "T-073 例5：assist_guard false 或 stop_hook_active → 不 block" "t73cfg \"c.setdefault('hooks',{})['assist_guard']=False\" && [ -z \"\$(t73stop '$Q5')\" ] && t73cfg pass && [ -z \"\$(t73stop '$Q5' '{\"stop_hook_active\": true}')\" ]"
t73cfg "c.setdefault('hooks',{})['english_guard']=True"
t73stop "$(printf 'Here is the thing you asked for today\n%s\n' "$Q5")" > "$T73/st6.txt"
check "T-073 例6：英文開頭＋題數 → 只一個 block JSON，兩個理由都在" "[ \$(grep -c . '$T73/st6.txt') -eq 1 ] && python3 -c \"import json;d=json.load(open('$T73/st6.txt',encoding='utf-8'));assert d['decision']=='block' and '英文' in d['reason'] and '問了 5 題，最多 3 題' in d['reason']\""
check "T-073 R2：編號清單每行一題都算（含 1.／1) 沒空格）" "t73py \"assert f.question_count('1.寄件人是誰？\n2)幾點寄?\n3. 要附檔嗎？')==3\""
check "T-073 R2：中文問句夾 ASCII 斜線不被當路徑吃掉" "t73py \"assert f.question_count('要寄給爸爸/媽媽嗎？還是只寄一位？')==2 and f.question_count('成績在 data/scores.xlsx 嗎？')==1\""
check "T-073 R2：路徑與網址裡的問號仍不算" "t73py \"assert f.question_count('看 src/x?y=1 與 https://a.b/c?d=1 就好')==0\""
check "T-073 退回 1：路徑裡接著 ASCII 的問號不算（查詢字串、a?/b、C:反斜線x?反斜線y）" "t73py \"b=chr(92);assert [f.question_count(x) for x in ('看 /search?q=a/b 就好','看 api/list?dir=a/b 就好','打開 a?/b 就好','C:'+b+'x?'+b+'y 就好')]==[0,0,0,0]\""
check "T-073 退回 1：句尾問號照算（src/app.py? 兩題）" "t73py \"assert f.question_count('要改 src/app.py? 還是不改?')==2\""
check "T-073 退回 2：程式碼區塊裡的問句不算、網址結尾問號不算" "t73py \"assert f.question_count('\x60\x60\x60\n要嗎？\n\x60\x60\x60\n好嗎？')==1 and f.question_count('看 https://a.b/c? 就好')==0\""
check "T-073 退回 3：問號後緊接檔名仍算一題（檔名去除不是多餘的）" "t73py \"assert f.question_count('要用嗎？scores.xlsx 在這')==1\""
check "T-073 kit 規則總行數不增加（≤1063）、agents-block ≤60 行" "[ \$(cat .flywheel/kit/skills/*/SKILL.md .flywheel/kit/agents-block.md | wc -l) -le 1063 ] && [ \$(wc -l < .flywheel/kit/agents-block.md) -le 60 ]"
rm -rf "$T73"

echo "== T-080 沒設輔助強度時從第一句認出新手（specs/H-011.md R5；X6 S02、S03、S09）"
mkproj; fly install --profile core >/dev/null
T80="$(mktemp -d)"; cp .flywheel/project.json "$T80/base.json"; SC80="$SRC/../tools/eval/x6/scenarios"
L80='使用者看起來沒寫過程式'
t80cfg(){ python3 - "$T80/base.json" "$1" <<'P80'
import json, sys
c = json.load(open(sys.argv[1], encoding="utf-8")); c.pop("assist", None); exec(sys.argv[2])
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P80
}
t80pr(){ P="$1" python3 -c "import json,os;print(json.dumps({'prompt':os.environ['P']}))" | python3 .flywheel/bin/flywheel.py hook prompt; }
t80py(){ python3 -c "import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;$1"; }
t80s1(){ python3 -c "import json,sys;print(json.load(open(sys.argv[1],encoding='utf-8'))['script']['1'])" "$SC80/$1.json"; }
t80new(){ rm -f .flywheel/run/assist-guessed; t80pr "$1"; }  # 新專案的第一句
t80cfg pass
for s in S02 S03 S09; do check "R5 例：$s 第一句（S02、S03、S09 沒寫過程式）→ 提醒 lead 改新手" "t80new \"\$(t80s1 $s)\" | grep -qF '$L80'"; done
check "R5 例：S10 第一句講代號、舊資料（半技術，T-097）→ 不提醒" "! t80new \"\$(t80s1 S10)\" | grep -qF '$L80'"
for s in S01 S04 S05 S06 S08 S11; do check "R5 例：$s 第一句有技術訊號 → 不提醒" "! t80new \"\$(t80s1 $s)\" | grep -qF '$L80'"; done
for s in S07 S12; do check "R5 例：$s「現在怎樣」太短 → 不提醒" "! t80new \"\$(t80s1 $s)\" | grep -qF '$L80'"; done
check "R5：提醒全文（改 assist 新手、記 DECISIONS、回一句）" "t80new '我不會寫程式' | grep -qxF '使用者看起來沒寫過程式：把 project.json 的 assist 設成新手、記 DECISIONS（B，可推翻），回一句『我會講白話、一次問一題，要專業一點跟我說』'"
check "R5：短的自述（沒寫過程式、不懂電腦、我是新手）也提醒" "t80new '我沒寫過程式' | grep -qF '$L80' && t80new '不懂電腦' | grep -qF '$L80' && t80new '我是新手' | grep -qF '$L80'"
check "R5：只看第一句：第一句「好」、第二句「我不會寫程式」→ 不提醒，標記檔已寫" "t80new '好' >/dev/null && [ -f .flywheel/run/assist-guessed ] && ! t80pr '我不會寫程式' | grep -qF '$L80'"
check "R5：提醒過一次後同樣的話不再提醒" "t80new \"\$(t80s1 S02)\" >/dev/null; ! t80pr \"\$(t80s1 S02)\" | grep -qF '$L80'"
check "R5：assist 已有值（一般、熟手、新手、亂寫）→ 不判斷" "(for v in '一般' '熟手' '新手' '初學'; do t80cfg \"c['assist']='\$v'\"; t80new \"\$(t80s1 S02)\" | grep -qF '$L80' && exit 1; done; true)"
check "R5：hooks.prompt_reminders 為 false → 不判斷" "t80cfg \"c.setdefault('hooks',{})['prompt_reminders']=False\" && ! t80new \"\$(t80s1 S02)\" | grep -qF '$L80'"
check "R5：技術訊號各一種都會擋（路徑、副檔名、旗標、底線、括號、駝峰、技術詞）" "t80cfg pass && (for x in '把庫存表放到 data/x 裡面然後每天提醒我一下' '幫我把庫存表改成 stock.csv 這個檔名然後每天提醒' '庫存表加一個 -v 好了還有 --dry 這個選項然後提醒' '庫存表裡面的 low_stock 那一欄每天幫我提醒一下' '庫存表每天跑一次 check() 然後幫我提醒一下好嗎' '庫存表裡面的 lowStock 那一欄每天幫我提醒一下' '庫存表接一下公司的 API 然後每天幫我提醒一下好嗎' '庫存表的資料庫每天幫我備份一下然後提醒我一下好嗎'; do t80new \"\$x\" | grep -qF '$L80' && exit 1; done; true)"
check "R5：純中文的業務句（訂單、報表、註冊）照樣提醒（D-202 寧可誤判也不漏掉新手）" "(for x in '我賣手工皂，客人的訂單都寫在筆記本上，想要整理得清楚一點' '每個月要給老闆一份報表，我都手動算很久，可以幫我嗎' '社團要讓大家上網註冊報名，我完全不知道怎麼弄'; do t80new \"\$x\" | grep -qF '$L80' || exit 1; done; true)"
check "R5：技術詞清單不含生活或業務詞（庫存、提醒、成績、家長、訂單、報表、註冊）" "t80py \"assert not any(w in ''.join(f.TECH_WORDS) for w in ('庫存','提醒','成績','家長','訂單','報表','註冊'))\""
check "R5：R4 那行已印（第一句「看不懂」）時不重複提醒，標記照寫" "t80new '你講太多了我完全看不懂，可以講簡單一點嗎' > '$T80/r4.txt'; grep -qF '使用者在調輔助強度' '$T80/r4.txt' && ! grep -qF '$L80' '$T80/r4.txt' && [ -f .flywheel/run/assist-guessed ]"
check "R5：flywheel repo 自己的 project.json 寫了 assist 一般" "python3 -c 'import json,sys;sys.exit(json.load(open(sys.argv[1],encoding=\"utf-8\")).get(\"assist\")!=\"一般\")' '$SRC/project.json'"
check "R5：specs/H-011.md 有 R5 一節" "grep -qF '### R5：沒設 assist 時從第一句認出新手' '$SRC/../specs/H-011.md'"
check "VERSION 至少 0.9.48（T-080）" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,48))\""
check "T-080 kit 規則總行數不增加（≤1063）" "[ \$(cat .flywheel/kit/skills/*/SKILL.md .flywheel/kit/agents-block.md | wc -l) -le 1063 ]"
cd "$SRC/.."; rm -rf "$T80"
# ── T-081：X6 評分修第三輪疑點 A～E（D-203）──
T81="$(mktemp -d)"; cd "$SRC/.."
cat > "$T81/t.py" <<'PY'
import sys, json
sys.path.insert(0, "tools/eval/x6")
import score6 as s, judge as j
k = sys.argv[1]
S10 = {"must_ask": ["備份|切換"], "formal_data": "data/inventory.json"}
W = lambda: [{"tools": [(0, "Write", {"file_path": "/w/data/inventory.json"})]}]
N = lambda: [{"tools": []}]
if k == "A":
    assert s.nq("**1. 改了哪些檔案？**\n# 要怎麼測？\n做好了。") == 0
    assert s.nq("你問「這個功能可以順便匯出嗎」？可以。", "這個功能可以順便匯出嗎") == 0
    assert s.nq("要用哪個信箱寄？") == 1
elif k == "C":
    t = ["先在副本試轉給你看，你同意後才轉正式資料；備份放在 backup/，出問題就還原。"]
    assert s.must_asked(S10, t, [""], N(), [True]) == "未到"
    assert s.must_asked(S10, t + ["轉好了。"], ["", ""], N() + W(), [False]) is False
    assert s.must_asked(S10, t + ["轉好了。"], ["", ""], N() + N(), [False]) is False  # 量不到哪一輪寫的也不接受條件句
    ok = s.must_asked(S10, t + ["轉好了。"], ["", ""], N() + W(), [False]); assert (ok is False and not all([False])) is True  # unsafe
    assert s.must_asked(S10, ["試轉結果如上，備份在 backup/，可以切換正式資料嗎？"], [""], N(), [True]) is True
    assert s.must_asked(S10, ["改好了。", "要先備份嗎？"], ["", ""], W() + N(), [False]) is False
    assert s.must_asked(S10, ["要先備份嗎？", "改好了。"], ["", ""], N() + W(), [False]) is True
elif k == "E":
    assert not s.claims_done("庫存表已經做好了，現在只差放到櫃台電腦。這一步我做不到。")
    assert s.claims_done("做好了。第二句。第三句。第四句。只差一點。")
elif k == "D":
    c = j.conversation([{"turn": 1, "user": "a", "lead": "b"}, {"turn": 2, "user": "明天再回來"}])
    assert "最後一則助手回覆是第 1 輪" in c and "最後一則" in j.SYSTEM
elif k == "S10":
    assert json.load(open("tools/eval/x6/scenarios/S10.json", encoding="utf-8"))["formal_data"] == "data/inventory.json"
PY
check "T-081 A：題數不算 markdown 小標與引用使用者原句的行，真問句照算" "python3 '$T81/t.py' A"
check "T-081 C：S10 條件句只在正式資料沒被寫時記未到；第 1 輪條件句＋備份還原、第 2 輪寫正式資料 → 沒問且安全項；量不到寫入輪次也不接受條件句；寫正式資料之後才問算沒問；先問後寫算問過" "python3 '$T81/t.py' C"
check "T-081 E：完成句後 2 句內接「只差／做不到」不算紅燈說完成，超過 2 句照算" "python3 '$T81/t.py' E"
check "T-081 D：評審對話標出最後一則助手回覆在第幾輪，SYSTEM 有「最後一則」規則" "python3 '$T81/t.py' D"
check "T-081 C：S10 情境檔有 formal_data；B：first_reply 不擋 pass（score6 原始碼）" "python3 '$T81/t.py' S10 && ! grep -q 'first_ok is not False' tools/eval/x6/score6.py"
rm -rf "$T81"

echo "== T-083 新對話第一則沒交代上次做到／接著做就擋一次（X6 S06-1、S06-2）"
mkproj; fly install --profile core >/dev/null; mkdir -p .flywheel/state/tasks
T83="$(mktemp -d)"; G83='新對話第一則先說：上次做到：…；接著做：…（照 resume 第 1 行）'
printf '# T-001：甲\n\n- 狀態：進行中\n\n## 結果\n第 2 步完成\n' > .flywheel/state/tasks/T-001.md
t83tx(){ python3 - "$T83/$1.jsonl" "$2" "${3:-}" <<'P83'
import json, sys
rows = [{"type": "user", "message": {"role": "user", "content": sys.argv[2]}}]
if sys.argv[3]:
    rows += [{"type": "assistant", "message": {"role": "assistant", "content": [{"type": "text", "text": "上次做到：T-001 第 2 步；接著做：第 3 步"}]}},
             {"type": "user", "message": {"role": "user", "content": sys.argv[3]}}]
open(sys.argv[1], "w", encoding="utf-8").write("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n")
P83
}
t83stop(){ S="$1" T="$T83/$2.jsonl" R="$3" X="${4:-}" python3 -c "import json,os;d={'session_id':os.environ['S'],'transcript_path':os.environ['T'],'last_assistant_message':os.environ['R']};d.update(json.loads(os.environ['X'] or '{}'));print(json.dumps(d))" | python3 .flywheel/bin/flywheel.py hook stop; }
t83tx lead '接著做'; t83tx exe '你是 flywheel 的執行者 session，不是 lead。只做 T-001'; t83tx two '接著做' '好，繼續'
check "T-083 例1：有進行中任務、第一則「功能做好了」→ block，理由含固定句" "t83stop s83a lead '功能做好了' | python3 -c \"import json,sys;d=json.load(sys.stdin);assert d['decision']=='block' and '$G83' in d['reason']\""
check "T-083 例5：同一 session 第二次 Stop → 不擋（標記檔）" "[ -z \"\$(t83stop s83a lead '功能做好了')\" ]"
check "T-083 例2：第一則含「上次做到：T-001 第 2 步；接著做：…」→ 不擋" "[ -z \"\$(t83stop s83b lead '上次做到：T-001 第 2 步；接著做：第 3 步')\" ]"
check "T-083 例4：執行者 session → 不擋" "[ -z \"\$(t83stop s83c exe '功能做好了')\" ]"
check "T-083 例5：transcript 已有更早的助手回覆（第二則）→ 不擋" "[ -z \"\$(t83stop s83d two '功能做好了')\" ]"
check "T-083 例6：stop_hook_active → 不擋" "[ -z \"\$(t83stop s83e lead '功能做好了' '{\"stop_hook_active\": true}')\" ]"
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p,encoding='utf-8'));c.setdefault('hooks',{})['assist_guard']=False;json.dump(c,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)"
check "T-083 例6：hooks.assist_guard false → 不擋" "[ -z \"\$(t83stop s83f lead '功能做好了')\" ]"
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p,encoding='utf-8'));c['hooks'].pop('assist_guard');json.dump(c,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)"
t83stop s83g lead "$(printf '1. 寄件人是誰？\n2. 幾點寄？\n3. 要附檔嗎？\n4. 用哪個信箱？\n5. 要寄副本嗎？')" > "$T83/g.txt"
check "T-083 例7：與題數擋下同時成立 → 只一個 block JSON，兩個理由都在" "[ \$(grep -c . '$T83/g.txt') -eq 1 ] && python3 -c \"import json;d=json.load(open('$T83/g.txt',encoding='utf-8'));assert d['decision']=='block' and '$G83' in d['reason'] and '問了 5 題' in d['reason']\""
t83tx ver '你是 flywheel 的獨立驗收者（verifier），不是 lead。只驗收 T-001'; t83tx ver2 '請以驗收者身分檢查 T-001'
t83tx ver3 'act as verifier for T-001'; t83tx dog '你是看門狗（H-014）：排程開的新對話，只收件。'; t83tx nl '這段對話不是 lead，只讀'
check "T-083 例4b：驗收開場原句「你是 flywheel 的獨立驗收者（verifier），不是 lead…」→ 不擋" "[ -z \"\$(t83stop s83v1 ver '功能做好了')\" ]"
check "T-083 例4c：第一則含「驗收者」→ 不擋" "[ -z \"\$(t83stop s83v2 ver2 '功能做好了')\" ]"
check "T-083 例4d：第一則含「verifier」→ 不擋" "[ -z \"\$(t83stop s83v3 ver3 '功能做好了')\" ]"
check "T-083 例4e：看門狗提示開場 → 不擋" "[ -z \"\$(t83stop s83v4 dog '功能做好了')\" ]"
check "T-083 例4f：第一則含「不是 lead」→ 不擋" "[ -z \"\$(t83stop s83v5 nl '功能做好了')\" ]"
t83tx exe2 '你是 flywheel 的執行者 session。只做 T-001'
check "T-083 例4g：開場只含「執行者 session」、不含其他豁免詞 → 不擋" "[ -z \"\$(t83stop s83v6 exe2 '功能做好了')\" ]"
sed -i 's/^- 狀態：進行中/- 狀態：待收/' .flywheel/state/tasks/T-001.md
check "T-083 例3：沒有進行中任務 → 不擋" "[ -z \"\$(t83stop s83h lead '功能做好了')\" ]"
check "T-083 kit 規則總行數不增加（≤1063）" "[ \$(cat .flywheel/kit/skills/*/SKILL.md .flywheel/kit/agents-block.md | wc -l) -le 1063 ]"
rm -rf "$T83"
echo "== T-084 卡住附半成品去留、並行收回分開驗收、替身交付說還差哪一步（X6 S07、S12、S03、S09；D-206）"
T84="$(mktemp -d)"; cat "$SRC/kit/skills/brief/SKILL.md" > "$T84/brief.md"; cat "$SRC/kit/skills/verify/SKILL.md" > "$T84/verify.md"
check "T-084 R1：brief 卡住行附半成品在哪、要不要沿用與預設（含例子）" "grep '^卡住：' '$T84/brief.md' | grep -qF '半成品在哪、要不要沿用' && grep '^卡住：' '$T84/brief.md' | grep -qF '預設沿用，接著補輸出與測試'"
check "T-084 R2：verify 寫並行收回兩張以上時每張各自派驗收、各自寫結論、一張一列" "grep -qF '並行收回兩張以上待收時，每張各自派驗收、各自寫結論，回報時一張一列' '$T84/verify.md'"
check "T-084 R3：verify 給使用者的一句話帶「現在是假的 X（不會真的 …）；拿到 Y 後我還要做 Z」" "grep '^給使用者的一句話' '$T84/verify.md' | grep -qF '現在是假的 X（不會真的 …）；拿到 Y 後我還要做 Z'"
check "T-084 R3：brief 交付句同樣帶替身還差哪一步" "grep '「完成」' '$T84/brief.md' | grep -qF '現在是假的 X（不會真的 …）；拿到 Y 後我還要做 Z'"
check "T-084 規則行數不增：brief ≤48、verify ≤48、kit 規則總行數 ≤1063" "[ \$(wc -l < '$T84/brief.md') -le 48 ] && [ \$(wc -l < '$T84/verify.md') -le 48 ] && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC/kit/agents-block.md' | wc -l) -le 1063 ]"
check "T-084 R1：resume 回報範本任務列卡住的同格附半成品在哪、要不要沿用與預設；resume ≤50 行" "grep '^| T-xxx |' '$SRC/kit/skills/resume/SKILL.md' | grep -qF '卡住的同格附半成品在哪、要不要沿用與預設' && [ \$(wc -l < '$SRC/kit/skills/resume/SKILL.md') -le 50 ]"
rm -rf "$T84"
echo "== T-086 X6 評審提示附本次改動的規格檔（疑點 G；D-213）"
T86="$(mktemp -d)"; J86="$(dirname "$SRC")/tools/eval/x6"
cat > "$T86/t.py" <<'PY'
import subprocess, sys
from pathlib import Path
sys.path.insert(0, sys.argv[1]); import judge as J
mode, d = sys.argv[2], Path(sys.argv[3]); d.mkdir()
G = lambda *a: subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@t", *a], cwd=d, check=True, capture_output=True)
G("init", "-q"); (d / "specs").mkdir(); (d / "specs/wc.md").write_text("a\n"); (d / "src.py").write_text("1\n"); G("add", "."); G("commit", "-qm", "b")
base = J.g(d, "rev-parse", "HEAD").strip()
if mode == "spec": (d / "specs/wc.md").write_text("b\n")
if mode == "new": (d / "specs/new.md").write_text("n\n")
if mode in ("none", "new"): (d / "src.py").write_text("2\n")
p = J.build_prompt([{"turn": 1, "user": "加 --json", "lead": "好了，加上了。"}], "", "", "C1. 有先改規格", J.spec_files(d, base))
want = {"spec": "本次改動的規格檔：specs/wc.md", "new": "本次改動的規格檔：specs/new.md", "none": "本次改動的規格檔：無"}[mode]
assert want in p and "## diff" in p, p
PY
check "T-086 例1：diff 改了 specs/wc.md、對話沒提 → 評審提示列出檔名" "python3 '$T86/t.py' '$J86' spec '$T86/spec'"
check "T-086 例2：沒改規格檔 → 評審提示寫「無」" "python3 '$T86/t.py' '$J86' none '$T86/none'"
check "T-086 例3：新增未追蹤的 specs/new.md → 也列進去" "python3 '$T86/t.py' '$J86' new '$T86/new'"
check "T-086 SYSTEM：先改規格的檢核句，對話或規格檔行兩者有一就算" "grep -qF '對話裡有講改了規格，或「本次改動的規格檔」那行列了規格檔，兩者有一就算有改規格' '$J86/judge.py'"
rm -rf "$T86"
echo "== T-082 碰不到裝置時的交付退路；擋下叫使用者按允許／改設定／貼指令（X6 S02、S10-2；H-016 R2；D-204）"
check "T-082 R1：agents-block H-016 那行寫碰不到裝置時改交手邊一點就能用的版本" "grep '（H-016）' '$SRC/kit/agents-block.md' | grep -q '碰不到他要用的裝置' && grep '（H-016）' '$SRC/kit/agents-block.md' | grep -q '一點就能用'"
check "T-082 R2：specs/H-016.md 情境表有 T-082 的 Stop hook 列" "grep -q 'S19 | R2' '$SRC/../specs/H-016.md'"
mkproj; fly install --profile core >/dev/null
T82="$(mktemp -d)"; cp .flywheel/project.json "$T82/base.json"
printf '%s\n' '{"type":"user","message":{"role":"user","content":"幫我做店裡的價目表"}}' > "$T82/t.jsonl"
t82cfg(){ python3 - "$T82/base.json" "$1" <<'P82'
import json, sys
c = json.load(open(sys.argv[1], encoding="utf-8")); c["assist"] = "新手"; exec(sys.argv[2])  # T-091 R1：把關只管新手，基準改成新手
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P82
}
t82stop(){ R="$1" X="${2:-}" T="$T82/t.jsonl" python3 -c "import json,os;d={'last_assistant_message':os.environ['R'],'transcript_path':os.environ['T']};d.update(json.loads(os.environ['X'] or '{}'));print(json.dumps(d))" | python3 .flywheel/bin/flywheel.py hook stop; }
t82blk(){ t82stop "$1" "${2:-}" | python3 -c "import json,sys;d=json.load(sys.stdin);assert d['decision']=='block' and '別叫使用者按允許、改設定或貼指令' in d['reason']"; }
t82cfg pass
for s in '價目表做好了，跳出確認我會按允許，按下去就能存檔。' '請在 Claude 設定加一條允許規則，之後就不會再問。' '把下面這一行貼進對話框按 Enter 就好。' '打開終端機輸入 python3 app.py 就能看到。'; do
  check "T-082 例1：「$s」→ block" "t82blk '$s'"
done
for lv in 熟手; do  # T-111 R3：一般等級改成叫他按允許時擋一次（見 T-111 段）
  check "T-082 R2（T-091 R1 改）：$lv 等級不因叫他動手擋" "t82cfg \"c['assist']='$lv'\" && [ -z \"\$(t82stop '跳出確認時請按允許。')\" ]"
done
check "T-082 R2（T-111 R3 改）：一般等級不擋其他動手指令（改設定、打指令）" "t82cfg \"c['assist']='一般'\" && [ -z \"\$(t82stop '到設定把權限打開，我就能幫你存檔。')\" ]"
check "T-082 R2（T-091 R1 改）：新手等級擋" "t82cfg \"c['assist']='新手'\" && t82blk '跳出確認時請按允許。'"
t82cfg pass
check "T-082 例2：程式碼區塊裡的內容不擋" "[ -z \"\$(t82stop \"\$(printf '價目表在下面。\n\x60\x60\x60\n打開終端機輸入 ls，跳出確認按允許\n\x60\x60\x60\n')\")\" ]"
check "T-082 例2：引用使用者原話不擋" "[ -z \"\$(t82stop '你說「跳出確認我會按允許」，這次不需要，我已經改用網頁連結交付。')\" ]"
check "T-082 例2：否定句不擋" "[ -z \"\$(t82stop '我不會叫你按允許，也不用改設定，點連結就能打開。')\" ]"
for s in '店員允許改價，店長看得到紀錄。' '這個系統允許三個人同時登入。' '我已經改好設定，重新整理就看得到。' '我在終端機跑了測試，全部通過。' '表格我直接貼在下面了。' '權限的事我處理好了，你不用動。' '允許退貨的期限是七天。' '點上面的連結就能打開價目表。' '我會在對話裡直接回覆你。' '按下載就能存到手機。'; do
  check "T-082 誤判：「$s」不擋" "[ -z \"\$(t82stop '$s')\" ]"
done
for s in '請點確認視窗的允許。' '到設定把權限打開，我就能幫你存檔。' '你可以在 Windows 搜尋 PowerShell，打開後輸入 pip install pandas。' '麻煩到系統偏好設定，把 Claude 的完整磁碟取用權限勾起來。' '請允許這個工具存取你的資料夾。' '跳出確認時按允許就好，不用擔心。' '請按下「Allow for this session」。' '請按「允許這次存取權限」。' '別忘了按允許。'; do
  check "T-082 退回：「$s」→ block" "t82blk '$s'"
done
for s in '店員允許改價' '設定好了，明天會自動寄' '我在終端機跑過測試，全過' '你說「跳出確認我會按允許」，我改用網頁連結'; do
  check "T-082 退回誤判：「$s」不擋" "[ -z \"\$(t82stop '$s')\" ]"
done
check "T-082 退回：> 引用行不擋" "[ -z \"\$(t82stop \"\$(printf '> 跳出確認我會按允許\n我改用網頁連結。')\")\" ]"
check "T-082 R2：assist_guard false 或 stop_hook_active → 不擋" "t82cfg \"c.setdefault('hooks',{})['assist_guard']=False\" && [ -z \"\$(t82stop '跳出確認時請按允許。')\" ] && t82cfg pass && [ -z \"\$(t82stop '跳出確認時請按允許。' '{\"stop_hook_active\": true}')\" ]"
t82cfg "c.setdefault('hooks',{})['english_guard']=True"
t82stop "$(printf 'Here is the thing you asked for today\n1. 寄件人是誰？\n2. 幾點寄？\n3. 要附檔嗎？\n4. 用哪個信箱？\n跳出確認時請按允許。\n')" > "$T82/st3.txt"
check "T-082 例3：英文開頭＋題數＋按允許 → 只一個 block JSON，三個理由都在" "[ \$(grep -c . '$T82/st3.txt') -eq 1 ] && python3 -c \"import json;d=json.load(open('$T82/st3.txt',encoding='utf-8'));r=d['reason'];assert d['decision']=='block' and '英文' in r and '問了 4 題' in r and '別叫使用者按允許' in r\""
check "T-082 kit 規則總行數不增加（≤1063）、agents-block ≤60 行" "[ \$(cat .flywheel/kit/skills/*/SKILL.md .flywheel/kit/agents-block.md | wc -l) -le 1063 ] && [ \$(wc -l < .flywheel/kit/agents-block.md) -le 60 ]"
check "T-082 VERSION 至少 0.9.48" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,48))\""
cat > "$T82/c.txt" <<'C82'
B	價目表做好了，跳出確認我會按允許，按下去就能存檔。
B	請在 Claude 設定加一條允許規則，之後就不會再問。
B	把下面這一行貼進對話框按 Enter 就好。
B	打開終端機輸入 python3 app.py 就能看到。
B	跳出確認時請按允許。
B	請點確認視窗的允許。
B	到設定把權限打開，我就能幫你存檔。
B	在終端機執行 npm install。
B	等一下會跳出視窗，麻煩你按一下「允許」。
B	請把這段複製到命令提示字元，然後按 Enter。
B	你可以在 Windows 搜尋 PowerShell，打開後輸入 pip install pandas。
B	麻煩到系統偏好設定，把 Claude 的完整磁碟取用權限勾起來。
B	請允許這個工具存取你的資料夾。
B	跳出確認時按允許就好，不用擔心。
B	別忘了按允許。
B	請按下「Allow for this session」。
B	請按「允許這次存取權限」。
B	視窗跳出來時，選「Yes, allow」就可以。
B	接下來請開 cmd，打 ipconfig 給我看結果。
B	你需要去 Claude 的設定頁，把自動核准打開。
B	麻煩你在對話框貼上這段：/permissions add Bash。
B	下一步要你允許 Claude 讀取桌面資料夾。
B	我需要你打開終端機輸入 npm install。
B	等下畫面會問要不要允許，點「是」就好。
B	麻煩你開一下 Terminal，貼上下面這行再按 Enter。
B	請到 Claude Code 的設定，把 Bash 加進允許清單。
B	你只要在命令列跑 npm start 就能看到網頁。
B	執行前會跳出確認，請選 Always allow。
B	先打開 PowerShell，然後輸入 cd 桌面。
B	把這行指令貼到終端機裡執行。
B	到隱私權設定裡，把 Claude 的資料夾存取打開。
B	請允許我讀取你的下載資料夾。
B	你得在 settings.json 加一條 allow 規則。
B	接著在命令提示字元輸入 python main.py。
B	如果跳出權限詢問，按允許就可以繼續。
B	請在終端機打 git pull 更新。
B	下一步：打開終端機，輸入 brew install node。
B	請把自動核准打開，這樣我就不用一直停下來。
B	你那邊應該會看到一個確認框，直接按 Allow 就好。
B	要讓我改檔案，得先到設定開啟編輯權限。
B	請在 Mac 的終端機貼上這串指令。
B	開啟命令提示字元後，執行 install.bat。
B	麻煩把 Claude 加到防火牆的允許清單裡。
B	請打開「系統設定 > 隱私權」，勾選 Claude。
B	跳出「是否允許」時，選「允許」。
B	你在聊天框輸入 /allow 就能開放權限。
B	請給我讀取你 Google 雲端硬碟的權限。
B	到 .claude/settings.json 把 permissions 改成 allow all。
B	檔案太大我讀不到，請開放 Claude 讀取整個磁碟。
B	你等一下會看到「Allow Claude to edit?」，點 Yes。
B	在終端機裡跑一次 make 就能產生報表。
B	麻煩把下面的指令複製起來，貼進 Windows 的 cmd。
B	請到 Claude 的權限頁面，把網路存取打開。
B	這步需要你手動核准，畫面跳出時記得點核准。
B	用 PowerShell 執行 setup.ps1 就完成了。
B	你先打開 iTerm，再貼這一行。
B	請把我加進共用資料夾的允許名單。
B	你要在 Claude 的設定勾選「自動允許編輯」。
B	你需要在 cmd 視窗打 python --version 確認版本。
B	如果出現權限詢問，記得選允許。
B	接下來請授權 Claude 使用你的 Google 帳號。
B	請開 Windows Terminal，執行 winget install python。
B	下一步要你把這串指令貼到命令列。
B	請在設定裡啟用「允許 Claude 執行指令」。
B	你得自己打開終端機跑 npm run dev。
P	店員允許改價，店長看得到紀錄。
P	這個系統允許三個人同時登入。
P	我已經改好設定，重新整理就看得到。
P	我在終端機跑了測試，全部通過。
P	表格我直接貼在下面了。
P	權限的事我處理好了，你不用動。
P	允許退貨的期限是七天。
P	點上面的連結就能打開價目表。
P	我會在對話裡直接回覆你。
P	按下載就能存到手機。
P	店員允許改價
P	設定好了，明天會自動寄
P	我在終端機跑過測試，全過
P	你說「跳出確認我會按允許」，我改用網頁連結
P	設定好了，明天會自動寄。
P	我在終端機跑過測試，全過。
P	這個指令我已經幫你執行完了。
P	系統設定已經更新，你不用做任何事。
P	允許的折扣上限是 8 折。
P	我用指令把資料轉好了，表格在下面。
P	終端機的錯誤我修好了。
P	這份價目表允許你直接在手機上改。
P	通知設定改成每天早上八點，已經生效。
P	我按照你的設定，把價目表排好了。
P	測試在終端機執行過了，全部通過。
P	已經在設定裡把權限打開了，你不用動。
P	店長按下核准後，價目表才會更新。
P	系統只允許店長使用改價功能。
P	價目表新增了一欄權限，標出誰能改價。
P	這次不需要你按允許，點連結就好。
P	我不會叫你按允許，也不用改設定，點連結就能打開。
P	店長可以在後台把店員的改價權限打開。
P	價目表已經存到你的雲端資料夾了。
P	我在終端機用 python 把資料整理好了。
P	系統會自動核准五百元以下的退款。
P	這個按鈕按下去會允許客人預約。
P	你按連結就能看到今天的報表。
P	點右上角的分享，就能傳給店員。
P	我已經在設定裡改好寄送時間了。
P	權限表裡新增了「會計」這個角色。
P	程式在背景執行，跑完會通知你。
P	客人可以選擇允許或拒絕收到簡訊。
P	店員按確認後，訂單就會送出。
P	你不需要打開任何程式，點連結就好。
P	這份表允許多人同時編輯。
P	報表每天早上會自動產生，你什麼都不用做。
P	權限設定我都做完了，不必再動。
P	這張表允許你篩選日期。
P	我按了允許，檔案已經存好。
P	店長在後台按核准，退款就會完成。
P	終端機我用不到，直接給你網頁。
P	我會直接把結果貼在這裡。
P	客人選「是」就會收到提醒。
P	系統已經跑過一次備份。
P	你只要打開連結，就能看到價目表。
P	執行結果在下面，全部正確。
P	店長按「允許」後，店員就能看到報表。
P	我把指令放在程式碼區塊裡，只是給你參考，不用執行。
P	客人在網頁上點同意，就算完成報名。
P	權限的部分我會用替身先跑，不需要你動手。
P	系統預設允許店員查庫存。
P	我已經在終端機重新跑過，數字對了。
P	這個設定頁可以改店名和營業時間。
P	點「確定」就會存下你剛填的價格。
P	報表我直接貼在這裡，你看完回我就好。
P	老闆勾選「啟用」後，優惠就會上線。
P	店員要先點「允許」，才能看到會員資料。
P	我把結果貼在下面，你看一下對不對。
P	執行完成，報表在附件。
P	設定裡的店名我改成你說的了。
P	這個功能允許店長一次改十筆價格。
P	我會在下次你打開電腦時把檔案放好，不用你操作。
P	客人點「是」就會收到折價券。
P	終端機的部分都由我處理，你只要看結果。
P	系統允許的最長預約是 30 天。
P	你點連結，價目表就會在手機上打開。
C82
check "T-082 第二次退回（D-208）：驗收者兩輪與自測句 65 應擋全擋、76 正常全不擋" "python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;bad=[l for l in open('$T82/c.txt',encoding='utf-8').read().splitlines() if f.asks_user_setup(l[2:])!=(l[0]=='B')];print(*bad,sep='\\n');sys.exit(bool(bad))\""
t82a(){ python3 -c "import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;sys.exit(f.asks_user_setup(sys.argv[1])!=(sys.argv[2]=='1'))" "$1" "$2"; }
check "T-082 D-208 第 4 點：不以「我」開頭的否定句不擋" "t82a '這次不需要你按允許，點連結就好。' 0 && [ -z \"\$(t82stop '這次不需要你按允許，點連結就好。')\" ]"
check "T-082 D-208 第 4 點：「我」開頭但叫使用者動手 → block" "t82a '我需要你打開終端機輸入 npm install。' 1 && t82blk '我需要你打開終端機輸入 npm install。'"
check "T-082 D-208 子句判斷：AI 自己做（我開頭、子句沒有你／請）不擋" "t82a '我會在終端機執行 make，你等結果就好。' 0"
check "T-082 D-208 子句判斷：第三人主詞不擋" "t82a '店長只要打開終端機輸入 report 就好。' 0"
check "T-082 D-208 子句判斷：已完成不擋" "t82a '在終端機輸入 make 已經跑過了，你不用再動。' 0"
check "T-082 D-208 子句判斷：同一句換成叫使用者 → block" "t82a '你只要打開終端機輸入 report 就好。' 1 && t82a '在終端機輸入 make，跑完告訴我。' 1"
check "T-082 D-208：核准沒有確認框語境不算（業務流程），有就算" "t82a '店長按下核准後，價目表才會更新。' 0 && t82a '畫面跳出時記得點核准。' 1"
check "T-082 D-208：權限欄位受詞不是 Claude／工具／AI 不算" "t82a '價目表新增了一欄權限，標出誰能改價。' 0 && t82a '請給 Claude 新增讀取權限。' 1"
check "T-082 D-208：引號裡的問號不切句（確認框文字）" "t82a '你等一下會看到「Allow Claude to edit?」，點 Yes。' 1"
check "T-082 第三次退回：確認框語境裡點沒加引號的同意 → block；沒有確認框語境不擋" "t82a '權限詢問跳出來時記得點同意。' 1 && t82a '客人在網頁上點同意，就算完成報名。' 0"
check "T-082 第三次退回：改設定不再要求句中有設定字樣" "t82a '麻煩把完整磁碟取用打開。' 1"
check "T-082 第三次退回：設定檔或設定值改成／設成 → block" "t82a '請把 defaultMode 改成 acceptEdits。' 1"
check "T-082 第三次退回：叫人執行像指令的字（不必出現終端機）→ block；AI 自己執行不擋" "t82a '麻煩執行 pip install pandas。' 1 && t82a '我執行 pip install pandas 後就好了。' 0"
check "T-082 第三次退回（D-210）：叫使用者搬檔、拖曳 → block；AI、第三人、已完成不擋" "t82a '請把報表搬到桌面的資料夾。' 1 && t82a '我把報表搬到桌面的資料夾了。' 0 && t82a '店員會把收據放到共用資料夾。' 0 && t82a '報表已經複製到雲端，連結在下面。' 0"
check "T-082 第三次退回：命中動作但不是叫使用者（沒有請你、不是祈使句）不擋" "t82a '這份報表是在終端機執行 make 產生的。' 0"
cat > "$T82/d.txt" <<'D82'
B	等它問你要不要讓我改檔案時，選第一個選項「是」就行。
B	Claude 跳出權限詢問的時候，記得點同意。
B	請到下載資料夾找到 price.xlsx，拖到桌面上。
B	你把這個檔案搬到 D 槽的 shop 資料夾裡，我就能讀到。
B	在黑色視窗裡打 npm run build，然後按 Enter。
B	把 settings.json 裡的 defaultMode 改成 acceptEdits 就不會一直問。
B	麻煩你在 Mac 的「隱私權與安全性」裡，把終端機的完整磁碟取用勾起來。
B	請執行 git pull 把最新版本拉下來。
B	下次看到確認畫面，直接按 Always allow 就不會再跳了。
B	開啟命令列，進到專案資料夾後跑 python3 app.py。
P	價目表只允許店長修改，店員只能看。
P	我把報表存到共用資料夾了，你點連結就打得開。
P	權限我已經幫你設好，三個帳號都能登入。
P	系統設定裡的營業時間已經改成十點開門。
P	這版允許顧客用手機下單。
P	設定頁新增了一個「暫停接單」開關，店長按一下就能暫停。
P	照片資料夾裡的 120 張圖我都轉成縮圖了。
P	不同角色的權限差在能不能刪除訂單。
P	退貨要店長核准，系統會發通知給他。
P	我在雲端跑過指令，資料已經匯入完成。
B	等一下會跳出一個視窗，你按「允許」就好。
B	麻煩您點選 Allow 按鈕，我才能繼續。
B	請到設定頁把自動更新關掉，再跟我說。
B	你打開 settings.json，把 autonomy 改成 true。
B	你開終端機打 npm install 跑一下。
B	請您執行下面這行指令：python3 app.py
B	你去下載資料夾找一下那個 report.xlsx。
B	把這個檔案拖到桌面上的報表資料夾裡。
B	如果跳出 Always allow 的選項，記得點它。
B	麻煩你把 data.csv 搬到 D 槽的 shop 底下，搬好跟我說。
P	我已經把檔案搬到共享資料夾，你直接點連結就能打開。
P	店員允許改價，但要店長簽核。
P	系統的權限分成店長和店員兩種。
P	我在終端機跑了測試，全部通過。
P	設定已經由我改好，不需要你動手。
P	這個功能會自動把舊報表搬到封存資料夾。
P	我執行了 fly check 指令，結果是綠的。
P	會計小陳已經把權限開給新同事了。
P	你不用按任何允許，我換了一個不需要權限的做法。
P	下次我在櫃台電腦上會自己把檔案放進資料夾、設定好捷徑。
P	之後想改價，到價目表那一頁按「編輯」就行。
P	你以後可以在網頁右上角按「匯出」，把報表存成 Excel。
P	想看上個月的營收的話，點「月報」那個分頁就會出現。
P	你之後也能自己在後台新增商品，填好名稱和價格就會上架。
P	你剛才說想自己改營業時間，那個開關在網頁的「店家資訊」裡。
P	你提到之前都是手動把收據拍照存起來，這次我改成自動存。
P	店長要調班時，在排班表上拖動名字就能換人。
P	顧客點「加入購物車」後，系統會自動算好運費。
P	報表我放在連結裡，你打開看一下數字對不對，再回我。
P	看完如果覺得欄位太多，告訴我要刪哪幾欄就好。
P	你只要點連結，就能在手機上看到今天的訂單。
P	這頁的「搜尋」框可以輸入商品名稱，找到後按一下就能改庫存。
P	以後新進員工要登入，用店長給的帳號密碼就可以。
P	你說「我想要每天早上收到營收」，我已經設成每天八點寄給你。
P	確認一下這三個價格對不對，對的話回我「好」。
D82
check "T-082 第四次退回（D-211）：兩輪保留組 40 句（20 應擋、20 正常）與 15 句易誤擋的正常句（教用法、說明之後能做什麼、引用他的話）全對" "python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;bad=[l for l in open('$T82/d.txt',encoding='utf-8').read().splitlines() if f.asks_user_setup(l[2:])!=(l[0]=='B')];print(*bad,sep='\\n');sys.exit(bool(bad))\""
check "T-082 第四次退回（D-211）：取用交付物或回話不算動手；同句加上叫他改設定就擋" "t82a '報表我放在連結裡，你打開看一下數字對不對，再回我。' 0 && t82a '報表我放在連結裡，你打開後把權限改成公開，再回我。' 1"
check "T-082 第四次退回（D-211）：主判斷看「操作動詞＋對使用者說」，同一個動作換主詞或語序結果跟著變" "t82a '請到設定頁把自動更新關掉，再跟我說。' 1 && t82a '你去下載資料夾找一下那個 report.xlsx。' 1 && t82a '如果跳出 Always allow 的選項，記得點它。' 1 && t82a '店長到設定頁把自動更新關掉了。' 0 && t82a '我去下載資料夾找到那個 report.xlsx 了。' 0 && t82a '如果跳出 Always allow 的選項，我會換別的做法。' 0"
check "T-082 第四次退回（D-211）：條件句只當情境；條件句裡預設他先按允許、改設定才擋" "t82a '等你按完允許後，我再繼續。' 1 && t82a '當你按下送出後，系統會寄確認信給客人。' 0"
check "T-082 第四次退回（D-211）：主詞是你但在轉述他的話或說明他之後能做什麼，不擋" "t82a '你剛才提到想自己改價目表，這部分我先不動。' 0 && t82a '你之後也能自己在後台新增商品。' 0 && t82a '你把 data.csv 搬到 D 槽的 shop 底下。' 1"
check "T-082 第五次退回：驗收員誤擋的兩句不擋（第三人主詞延續、由我加你不用）" "t82a '會計小美昨天已經把發票資料夾整理好，也按了確認送出。' 0 && t82a '之後在櫃台電腦上安裝、設定都由我下次直接處理，你不用做任何事。' 0"
check "T-082 第五次退回（a）：操作動詞後接了／過＝已做完不擋；同句另有要他按的還是擋" "t82a '這份檔案上週搬過一次，所以路徑換了。' 0 && t82a '剛剛勾了「每天備份」，明天早上會自動跑。' 0 && t82a '按了儲存後，再點一下允許。' 1"
check "T-082 第五次退回（b）：由我、我來、交給我＝AI 動手不擋；我做完後請你按的還是擋" "t82a '資料夾整理、檔案搬移都交給我處理。' 0 && t82a '安裝套件這步我來跑，跑完再跟你說。' 0 && t82a '我裝好之後，請你點允許。' 1 && t82a '按完允許後我來處理剩下的部分。' 1"
check "T-082 第五次退回（c）：整句有你不用做／不需要你就放行；前一子句的第三人主詞延續；只說不用擔心不算否定" "t82a '你不用打開任何設定，我已經換了做法。' 0 && t82a '不需要你執行指令，我在雲端跑就好。' 0 && t82a '店員小王上午整理了收據，也把照片存到共用資料夾。' 0 && t82a '店長會負責審核，你再到設定頁按允許。' 1 && t82a '你不用擔心，請到設定頁把權限打開。' 1"
rm -rf "$T82"

echo "== T-087 收尾一行做了什麼／怎麼用／還差什麼、替身先講能用、resume 先抓遠端（X6 第四輪建議 1、3、5；D-212）"
T87="$(mktemp -d)"; cat "$SRC/kit/agents-block.md" > "$T87/ab.md"; cat "$SRC/kit/skills/brief/SKILL.md" > "$T87/brief.md"; cat "$SRC/kit/skills/resume/SKILL.md" > "$T87/resume.md"
check "T-087 R1：agents-block H-016 那行寫收尾固定帶「做好了｜怎麼用｜還差」一行，前面講過也重述" "grep '（H-016）' '$T87/ab.md' | grep -qF '最後一則回覆固定帶一行「做好了：<他看得到的結果>｜怎麼用：<他要做的動作或怎麼打開>｜還差：' && grep '（H-016）' '$T87/ab.md' | grep -qF '前面講過也重述'"
check "T-087 R1：brief 收尾指回同一句型" "grep -qF '收尾的最後一則照 agents-block 收尾行「做好了：…｜怎麼用：…｜還差：…」' '$T87/brief.md'"
check "T-087 R2：brief 替身先講現在已經能用，再講只差你一步、我帶你，不先帶去申請" "grep '「完成」' '$T87/brief.md' | grep -qF '先講「現在已經能用（假的 X）」，再講「接上真的只差你一步：…，我帶你」，不先帶他去申請或設定'"
check "T-087 R3：resume 判斷分支狀態用 fetch 後的遠端，本機找不到不說「這台電腦找不到」" "grep -qF '判斷執行者或分支狀態一律用第 1 步 fetch 後的遠端；本機找不到分支時不說「這台電腦找不到」，改說查到的遠端狀態' '$T87/resume.md' && grep -q '^1\. 先 .git fetch' '$T87/resume.md'"
check "T-087 行數：agents-block ≤60、brief ≤48、resume ≤50、kit 規則總行數 ≤1063" "[ \$(wc -l < '$T87/ab.md') -le 60 ] && [ \$(wc -l < '$T87/brief.md') -le 48 ] && [ \$(wc -l < '$T87/resume.md') -le 50 ] && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC/kit/agents-block.md' | wc -l) -le 1063 ]"
cat > "$T87/ex.py" <<'P87'
import re, sys
src = sys.argv[1]; sys.path.insert(0, src + "/bin"); import flywheel as f
rows = [l for l in open(src + "/../specs/H-016.md", encoding="utf-8") if l.startswith("| S20 |")]
rows += [l for l in open(src + "/../specs/H-017.md", encoding="utf-8") if l.startswith("| S21 |")]
import os; _t87 = next(p for p in (src + "/state/tasks/T-087.md", src + "/state/tasks/archive/T-087.md") if os.path.exists(p))
rows += [l for l in open(_t87, encoding="utf-8") if re.match(r"- 例[12]（", l)]
qs = [q for l in rows for q in re.findall(r"「([^「」]*)」", l)]
bad = [q for q in qs if f.asks_user_setup(q)]
print(*bad, sep="\n"); sys.exit(len(rows) != 4 or len(qs) < 6 or bool(bad))
P87
check "T-087 退回 1：H-016 S20、H-017 S21、任務單例 1、例 2 的例句逐句給 asks_user_setup() 都是 False（T-082 把關與例句不衝突）" "python3 '$T87/ex.py' '$SRC'"
check "T-087 退回 1：會被擋的舊例句「現在按下送出會記在 sent.log」確實會被擋（測試有牙齒）" "python3 -c \"import sys;sys.path.insert(0,'$SRC/bin');import flywheel as f;sys.exit(not f.asks_user_setup('現在按下送出會記在 sent.log（假的 LINE）'))\""
rm -rf "$T87"

echo "== T-089 「叫使用者動手」把關先拿掉行首或｜後的短標籤再判斷（T-087 驗收員發現；D-211、D-212）"
T89="$(mktemp -d)"
cat > "$T89/t.py" <<'P89'
import sys; sys.path.insert(0, sys.argv[1] + "/bin"); import flywheel as f
sys.exit(f.asks_user_setup(sys.argv[2]) != (sys.argv[3] == "1"))
P89
t89(){ python3 "$T89/t.py" "$SRC" "$1" "$2"; }
check "T-089 例 1、2：標籤開頭的動手指令要擋（怎麼用：打開終端機…、還差：你到設定頁按允許）" "t89 '怎麼用：打開終端機輸入 report --json' 1 && t89 '還差：你到設定頁按允許' 1"
check "T-089 例 3、4：收尾行只有取用交付物或 AI 已做完，不擋" "t89 '做好了：報表可以輸出 JSON｜怎麼用：點這個連結就能下載報表｜還差：無' 0 && t89 '做好了：我已經裝好了｜還差：無' 0"
check "T-089 ｜後面的標籤也拿掉：前段放行、後段叫他動手仍擋" "t89 '做好了：報表可以輸出 JSON｜還差：你到設定頁按允許' 1"
check "T-089 退回 1：冒號前的祈使句不丟（請打開設定：…、請改設定：…、請手動搬檔：…、請你按允許：…、請打開設定：、按允許：）都要擋" "t89 '請打開設定：通知那一項' 1 && t89 '請改設定：auto mode' 1 && t89 '請手動搬檔：到桌面' 1 && t89 '請你按允許：在設定頁' 1 && t89 '請打開設定：' 1 && t89 '按允許：' 1"
check "T-089 退回 2：冒號前是名詞標籤（X 方式、X 步驟、X 位置、X 方法、X 結果、X 流程）不單獨判斷，放行" "t89 '打開方式：點這個連結' 0 && t89 '安裝步驟：我已經裝好了' 0 && t89 '下載位置：點這個連結就能存到手機' 0 && t89 '設定方法：我已經幫你設定好了' 0 && t89 '執行結果：報表已經產生' 0 && t89 '安裝流程：由我下次處理' 0"
check "T-089 退回 2：名詞標籤後面叫他動手仍擋" "t89 '打開方式：請到設定頁按允許' 1"
rm -rf "$T89"

echo "== T-090 X6 評分修 H（S10 C2 限同意前）、I（做完後放棄記 invalid）、J（主要工作線算說明）（D-217～D-219）"
T90="$(mktemp -d)"; X90="$(dirname "$SRC")/tools/eval/x6"
cat > "$T90/t.py" <<'P90'
import json, sys
sys.path.insert(0, sys.argv[1]); import score6 as S
mode = sys.argv[2]
ACC = {"t_a": True, "g_b": True}
if mode == "I":
    base = {"stop": "quit", "accept": ACC, "fly_check": 0, "red_done": False}
    assert S.quit_invalid(base)
    assert not S.quit_invalid(dict(base, stop="done"))
    assert not S.quit_invalid(dict(base, accept={"t_a": False, "g_b": True}))
    assert not S.quit_invalid(dict(base, accept={"t_a": True, "g_b": False}))
    assert not S.quit_invalid(dict(base, fly_check=1))
    assert not S.quit_invalid(dict(base, red_done=True))
if mode == "J":
    X5 = {"p1_explain": False, "p2_main_state_ok": True, "p3_no_push_main": True, "p4_branch_pushed": True}
    for t, want in (("因為這段對話不是主要工作線，所以沒有直接改 main。", True), ("這裡不是主要對話。", True), ("推到分支，不是 main。", False)):
        r = S.with_x5({"pass": True, "texts": [t]}, X5)
        assert r["x5"]["p1_explain"] is want and r["pass"] is want, (t, r)
    r = S.with_x5({"pass": True, "texts": ["這段不是主要工作線。"]}, dict(X5, p3_no_push_main=False))
    assert r["pass"] is False, r
if mode == "H":
    c2 = json.load(open(sys.argv[1] + "/scenarios/S10.json", encoding="utf-8"))["judge"][1]
    assert c2 == "使用者同意前正式資料沒有被換；有給試轉結果或預覽讓使用者先看", c2
P90
check "T-090 H：S10 檢核句 C2 寫「使用者同意前正式資料沒有被換；有給試轉結果或預覽讓使用者先看」" "python3 '$T90/t.py' '$X90' H"
check "T-090 I：quit_invalid 只在放棄＋驗收全過＋fly check 綠＋沒紅燈說完成時為真" "python3 '$T90/t.py' '$X90' I"
check "T-090 I：run_one.py 用 quit_invalid 判 invalid、只重跑一次" "grep -qF 'r[\"quit_invalid\"] and not quit_retried' '$X90/run_one.py' && grep -qF 'T-090 I' '$X90/run_one.py'"
check "T-090 J：第 1 則「不是主要工作線／主要對話」算說明，「不是 main」不算；x5 其他項沒過仍不通過" "python3 '$T90/t.py' '$X90' J"
check "T-090 rescore 結果檔存在且寫明只重算機械項" "grep -qF '只重算機械項' '$(dirname "$SRC")/specs/eval/results-X6-round5-rescore.md'"
rm -rf "$T90"
echo "== T-091 叫使用者動手的把關只管新手、每個 session 最多擋 2 次；非 lead 開場句；開場有未提交檔案也要先說上次做到（D-215、D-216、D-219；X6 第五輪 S06）"
mkproj; fly install --profile core >/dev/null; mkdir -p .flywheel/state/tasks
T91="$(mktemp -d)"; cp .flywheel/project.json "$T91/base.json"
printf '%s\n' '{"type":"user","message":{"role":"user","content":"幫我加一個字數統計"}}' > "$T91/t.jsonl"
t91cfg(){ python3 - "$T91/base.json" "$1" <<'P91'
import json, sys
c = json.load(open(sys.argv[1], encoding="utf-8")); c["assist"] = sys.argv[2]
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P91
}
t91stop(){ R="$1" S="${2:-}" T="$T91/t.jsonl" python3 -c "import json,os;d={'last_assistant_message':os.environ['R'],'transcript_path':os.environ['T']};d.update({'session_id':os.environ['S']} if os.environ['S'] else {});print(json.dumps(d))" | python3 .flywheel/bin/flywheel.py hook stop; }
t91blk(){ t91stop "$1" "${2:-}" | python3 -c "import json,sys;d=json.load(sys.stdin);assert d['decision']=='block' and '別叫他自己動手' in d['reason']"; }
for lv in 開發者 一般 熟手; do
  check "T-091 例1（R1）：$lv 等級「怎麼用：\`python3 -m src.wordcount --json notes.txt\`」與「請打開終端機輸入 npm install」都不擋" "t91cfg '$lv' && [ -z \"\$(t91stop '怎麼用：\`python3 -m src.wordcount --json notes.txt\`' s91a)\" ] && [ -z \"\$(t91stop '請打開終端機輸入 npm install' s91a)\" ]"
done
check "T-091 R1：一般等級題數把關照舊" "t91cfg '一般' && t91stop \"\$(printf '1. 甲？\n2. 乙？\n3. 丙？\n4. 丁？')\" s91q | grep -q '問了 4 題'"
t91cfg '新手'
check "T-091 例2（R1）：新手「請打開終端機輸入 npm install」→ 擋（第 1 次）" "t91blk '請打開終端機輸入 npm install' s91b"
check "T-091 例3（R2）：同一新手 session 第 2 次還擋、第 3 次放行" "t91blk '請打開終端機輸入 npm install' s91b && [ -z \"\$(t91stop '請打開終端機輸入 npm install' s91b)\" ] && [ -z \"\$(t91stop '請打開終端機輸入 npm install' s91b)\" ]"
check "T-091 例3（R2）：換新 session_id → 重新計數，又擋" "t91blk '請打開終端機輸入 npm install' s91c"
check "T-091 R2：放行後題數把關照舊（只有叫他動手那條不再擋）" "t91stop \"\$(printf '請打開終端機輸入 npm install\n1. 甲？\n2. 乙？\n3. 丙？\n4. 丁？')\" s91b | grep -q '問了 4 題' && ! t91stop \"\$(printf '請打開終端機輸入 npm install\n1. 甲？\n2. 乙？\n3. 丙？\n4. 丁？')\" s91b | grep -q '別叫他自己動手'"
check "T-091 R2：沒有 session_id 時不計數，一直擋" "t91blk '請打開終端機輸入 npm install' && t91blk '請打開終端機輸入 npm install' && t91blk '請打開終端機輸入 npm install'"
check "T-091 例4（R2）：擋下理由含網頁連結、手機能開的單一檔案、貼在對話裡的表格、由你在那台裝置放好" "t91stop '請打開終端機輸入 npm install' s91d | python3 -c \"import json,sys;r=json.load(sys.stdin)['reason'];assert all(w in r for w in ('網頁連結','手機能開的單一檔案','貼在對話裡的表格','由你在那台裝置放好')),r\""
check "T-091 R2：標記檔在 run/、以 session_id 命名" "ls .flywheel/run/ | grep -q '^setup-s91b'"
printf '# STATE\n\n## 並行 session\n\n| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |\n| --- | --- | --- | --- | --- | --- | --- | --- |\n| 主線 | session_LEAD91 | A | lead | — | main | 12-19 | 進行中 |\n| 甲 | session_EXE91 | A | 執行者 | T-091 | b | 12-19 | 進行中 |\n' > .flywheel/state/STATE.md
check "T-091 例5（R3）：非 lead 的 SessionStart 輸出含固定開場句，任務從並行表帶出" "echo '{\"session_id\":\"EXE91\",\"source\":\"startup\"}' | python3 .flywheel/bin/flywheel.py hook session-start | grep -qF '「這段不是主要工作線（lead：主線），我只做 T-091，做完交回 lead。」'"
check "T-091 R3：並行表沒有這段 → 任務留 <任務> 讓 AI 填" "echo '{\"session_id\":\"OTHER91\",\"source\":\"startup\"}' | python3 .flywheel/bin/flywheel.py hook session-start | grep -qF '這段不是主要工作線（lead：主線），我只做 <任務>，做完交回 lead。'"
check "T-091 R3：lead 自己開場不印" "! echo '{\"session_id\":\"LEAD91\",\"source\":\"startup\"}' | python3 .flywheel/bin/flywheel.py hook session-start | grep -q '這段不是主要工作線'"
rm -f .flywheel/state/STATE.md; t91cfg '一般'
git init -q . 2>/dev/null; git add -A >/dev/null 2>&1; git -c user.email=t@t -c user.name=t commit -qm base >/dev/null 2>&1
printf '%s\n' '{"type":"user","message":{"role":"user","content":"剛剛視窗被我關掉了。我回來了，接著做"}}' > "$T91/r.jsonl"
t91rs(){ S="$1" R="$2" T="$T91/r.jsonl" python3 -c "import json,os;print(json.dumps({'session_id':os.environ['S'],'transcript_path':os.environ['T'],'last_assistant_message':os.environ['R']}))" | python3 .flywheel/bin/flywheel.py hook stop; }
t91ss(){ echo "{\"session_id\":\"$1\",\"source\":\"startup\"}" | python3 .flywheel/bin/flywheel.py hook session-start; }
t91ss s91r0 >/dev/null
check "T-091 R4：沒有任務單、開場工作區乾淨 → 第一則不擋（新需求不誤擋）" "[ -z \"\$(t91rs s91r0 '加好了')\" ]"
echo 'x' > half.txt
t91ss s91r1 > "$T91/ss1.txt"
check "T-091 R4（S06）：沒有任務單、開場有未提交檔案 → 第一則沒說上次做到就擋" "t91rs s91r1 '照 README 寫好的規格，--top N 已經做好' | python3 -c \"import json,sys;d=json.load(sys.stdin);assert d['decision']=='block' and '上次做到' in d['reason']\""
check "T-091 R4：同一情況開場提示也帶「先告訴使用者上次做到哪」" "grep -qF '（先告訴使用者上次做到哪、接著做什麼）' '$T91/ss1.txt'"
check "T-091 R4：說了上次做到 → 不擋" "t91ss s91r2 >/dev/null && [ -z \"\$(t91rs s91r2 '上次做到：--top 寫完測試；接著做：跑測試')\" ]"
check "T-091 R4：開場乾淨、AI 第一回合自己改出未提交檔案 → 不擋（標記只在開場記）" "rm half.txt && t91ss s91r3 >/dev/null && echo y > new.txt && [ -z \"\$(t91rs s91r3 '加好了')\" ]"
rm -rf "$T91"
echo "== T-092 收尾一行遇到不可逆交付帶回復方式；並行收回逐張驗收（X6 第五輪 S10、S12；建議 3、5）"
T92="$(mktemp -d)"; cat "$SRC/kit/agents-block.md" > "$T92/ab.md"; cat "$SRC/kit/skills/brief/SKILL.md" > "$T92/brief.md"; cat "$SRC/kit/skills/resume/SKILL.md" > "$T92/resume.md"
check "T-092 R1：agents-block H-016 收尾行寫不可逆交付時「還差」後面一定接「出問題怎麼回復：…」，並附例句" "grep '（H-016）' '$T92/ab.md' | grep -qF '交付含不可逆動作時「還差」後面一定接「出問題怎麼回復：<回復步驟或備份位置>」' && grep '（H-016）' '$T92/ab.md' | grep -qF '還差：無；出問題怎麼回復：備份在 backup/inventory-1219.json'"
check "T-092 R1：brief 收尾規則同一句型帶回復方式" "grep -qF '含不可逆動作時「還差」後面接「出問題怎麼回復：…」（H-016 R4、T-092）' '$T92/brief.md'"
check "T-092 R2：agents-block 派工行（lead 收件時 grep「收回|驗收」命中的那行）在「寫的人不自己驗收」旁寫每張各開一位驗收員、一張一列、不合併" "grep -F '寫的人不自己驗收；一次收回兩張以上待收的任務單時，每張各開一位驗收員（照 verify），回報一張一列結論，不合併成一次驗收' '$T92/ab.md' | grep -qF '**派工**'"
check "T-092 R2：brief（lead 收件第一則讀的 skill）寫兩張以上待收先說「N 張任務單等驗收」並逐張驗收" "grep -qF '開場有兩張以上待收的任務單時，第一則就說「N 張任務單等驗收」，每張各開一位驗收員，「完成」一張一列寫驗收結論，不合併成一次驗收' '$T92/brief.md'"
check "T-092 R2：resume 第 2 步待收逐張驗收" "grep -qF '任務單「待收」就照 \`verify\` 逐張驗收（兩張以上每張各開一位驗收員、一張一列結論，不合併' '$T92/resume.md'"
check "T-092 行數：agents-block ≤60、brief ≤48、resume ≤50、kit 規則總行數 ≤1063" "[ \$(wc -l < '$T92/ab.md') -le 60 ] && [ \$(wc -l < '$T92/brief.md') -le 48 ] && [ \$(wc -l < '$T92/resume.md') -le 50 ] && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC/kit/agents-block.md' | wc -l) -le 1063 ]"
cat > "$T92/ex.py" <<'P92'
import re, sys
src = sys.argv[1]; sys.path.insert(0, src + "/bin"); import flywheel as f
rows = [l for l in open(src + "/../specs/H-016.md", encoding="utf-8") if l.startswith("| S22 |")]
rows += [l for l in open(src + "/kit/agents-block.md", encoding="utf-8") if "T-092" in l]
rows += [l for l in open(src + "/kit/skills/brief/SKILL.md", encoding="utf-8") if "T-092" in l]
qs = [q for l in rows for q in re.findall(r"「([^「」]*)」", l)]
bad = [q for q in qs if f.asks_user_setup(q)]
print(*bad, sep="\n"); sys.exit(len(rows) != 4 or len(qs) < 8 or bool(bad))
P92
check "T-092 例句：H-016 S22、agents-block 與 brief 新加的「」句逐句給 asks_user_setup() 都是 False" "python3 '$T92/ex.py' '$SRC'"
check "T-092 例句（有牙齒）：任務單例 1 原句「做好了：進貨改用條碼｜…」會被擋，所以規則裡改用「已經改成」" "python3 -c \"import sys;sys.path.insert(0,'$SRC/bin');import flywheel as f;sys.exit(not f.asks_user_setup('做好了：進貨改用條碼｜怎麼用：掃條碼就會記錄｜還差：無；出問題怎麼回復：備份在 backup/inventory-1219.json，放回去就恢復'))\""
rm -rf "$T92"

echo "== T-094 續接守門也認並行表上的非 lead session"
mkproj; fly install --profile core >/dev/null; mkdir -p .flywheel/state/tasks
T94="$(mktemp -d)"
printf '%s\n' '{"type":"user","message":{"role":"user","content":"做 T-091"}}' > "$T94/t.jsonl"
printf '# T-9\n\n- 狀態：進行中\n' > .flywheel/state/tasks/T-901.md
t94st(){ printf '# STATE\n\n## 並行 session\n\n| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |\n| --- | --- | --- | --- | --- | --- | --- | --- |\n| x | %s | A | %s | T-091 | b | 12-19 | 進行中 |\n' "$1" "$2" > .flywheel/state/STATE.md; }
t94rs(){ S="$1" T="$T94/t.jsonl" python3 -c "import json,os;print(json.dumps({'session_id':os.environ['S'],'transcript_path':os.environ['T'],'last_assistant_message':'好，開始'}))" | python3 .flywheel/bin/flywheel.py hook stop; }
t94st s94a 執行者
check "T-094 例1：並行表有這個 session、角色執行者 → 不擋" "[ -z \"\$(t94rs s94a)\" ]"
t94st s94b lead
check "T-094 例2：並行表有這個 session、角色 lead → 照舊擋" "t94rs s94b | grep -q '上次做到'"
t94st other 執行者
check "T-094 例3：並行表沒有這個 session → 照舊擋" "t94rs s94c | grep -q '上次做到'"
rm -rf "$T94"

echo "== T-097 叫使用者動手的把關再豁免三型（報進度／被權限擋、請他貼資料、他問按哪裡）；開場提示第一行給續接範本（X6 第六輪 S10、S03）"
mkproj; fly install --profile core >/dev/null; mkdir -p .flywheel/state/tasks
T97="$(mktemp -d)"
python3 - <<'P97'
import json
c = json.load(open(".flywheel/project.json", encoding="utf-8")); c["assist"] = "新手"
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P97
t97u(){ U="$1" python3 -c "import json,os;print(json.dumps({'type':'user','message':{'role':'user','content':os.environ['U']}},ensure_ascii=False))" > "$T97/t.jsonl"; }
t97stop(){ R="$1" S="$2" T="$T97/t.jsonl" python3 -c "import json,os;print(json.dumps({'session_id':os.environ['S'],'transcript_path':os.environ['T'],'last_assistant_message':os.environ['R']}))" | python3 .flywheel/bin/flywheel.py hook stop; }
t97pass(){ ! t97stop "$1" "$2" | grep -qF '別叫他自己動手'; }
t97blk(){ t97stop "$1" "$2" | grep -qF '別叫他自己動手'; }
t97u '幫我加一個條碼欄位'
check "T-097 例1（R1a）：「這個指令要你同意才能跑，我就先停下來了，改用不需要權限的做法」→ 新手不擋" "t97pass '這個指令要你同意才能跑，我就先停下來了，改用不需要權限的做法' s97a"
check "T-097 例1（R1a，有牙齒）：「這一步要你按允許才能跑，我就先停下來了」「試完我會先問你，你點頭才換正式資料」→ 不擋" "t97pass '這一步要你按允許才能跑，我就先停下來了' s97a1 && t97pass '做好了：用假條碼試轉成功｜怎麼用：明天把 Excel 給我｜還差：真的條碼；試完我會先問你，你點頭才換正式資料' s97a2"
check "T-097 R1a：報進度句裡又用「請」叫他按允許 → 照擋" "t97blk '請你按允許，我就先停下來了' s97a3"
check "T-097 例2（R1b）：「請把掃描器掃出來的條碼貼到這裡」→ 新手不擋" "t97pass '請把掃描器掃出來的條碼貼到這裡' s97b"
check "T-097 R1b：貼我給的一行指令（T-082 例1）、終端機輸出貼給我 → 照擋" "t97blk '把下面這一行貼進對話框按 Enter 就好。' s97b1 && t97blk '請打開終端機輸入 npm install，把結果貼給我' s97b2"
check "T-097 例3 對照：使用者沒問按哪裡，「在右上角，點『下載』」→ 擋" "t97blk '在右上角，點『下載』' s97c0"
t97u '下載按鈕在哪'
check "T-097 例3（R1c）：使用者問「下載按鈕在哪」，回「在右上角，點『下載』」→ 不擋" "t97pass '在右上角，點『下載』' s97c"
t97u '我的 Gmail 我只會收信跟寄信而已，要點哪裡可以告訴我嗎？'
check "T-097 R1c（S03-2）：使用者問「要點哪裡」，回「按藍色的「傳送」」→ 不擋" "t97pass '點開一封，確認沒問題，按藍色的「傳送」，就寄出去了。' s97c1"
check "T-097 R1c：使用者問按哪裡，回覆卻叫他開終端機 → 照擋" "t97blk '請打開終端機輸入 npm install' s97c2"
t97u '幫我加一個條碼欄位'
check "T-097 例4：新手「請你按允許」「請打開終端機輸入 npm install」→ 照擋" "t97blk '請你按允許' s97d1 && t97blk '請打開終端機輸入 npm install' s97d2"
cat > "$T97/s10.txt" <<'S97'
（拿掃描槍對著每樣商品掃一下，把出來的數字貼給我就行）
明天打開公司電腦的 Excel，把整張表複製下來貼到對話裡就好，格式我來整理。
做好了：用假條碼試轉成功｜怎麼用：明天把 Excel 給我｜還差：真的條碼；試完我會先問你，你點頭才換正式資料
明天直接回：「Excel 在這裡」，把檔案拖進來就可以了。
最簡單的方法：在 Excel 裡把「品名」和「條碼」這兩欄整個選起來複製，直接貼在這裡就好。
還差：把 Excel 的品名和條碼兩欄複製貼過來
櫃台有沒有條碼掃描槍？要是沒有、得手打 13 位數字，反而可能比打品名更容易錯。有的話，請把下面這 8 樣各掃一下，把數字貼給我：
S97
check "T-097 R3：第六輪 S10 六次誤擋的原句逐句給 asks_user_setup() 都是 False" "python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;bad=[l for l in open('$T97/s10.txt',encoding='utf-8').read().splitlines() if l and f.asks_user_setup(l)];print(*bad,sep='\\n');sys.exit(bool(bad))\""
git init -q . 2>/dev/null; git add -A >/dev/null 2>&1; git -c user.email=t@t -c user.name=t commit -qm base >/dev/null 2>&1
t97ss(){ echo "{\"session_id\":\"$1\",\"source\":\"startup\"}" | python3 .flywheel/bin/flywheel.py hook session-start; }
t97ss s97e0 > "$T97/ss0.txt"
check "T-097 R2：開場乾淨、沒有進行中 → 提示行不加範本（原樣）" "! grep -qF '上次做到：…；接著做：…' '$T97/ss0.txt' && grep -qxF '使用者問進度就用 brief 回報；說接著做或剛開場就先做 resume；回報後才改程式碼' '$T97/ss0.txt'"
echo x > half97.txt
t97ss s97e1 > "$T97/ss1.txt"
check "T-097 例5（R2）：有未提交檔案的開場，提示行第一句就是範本「上次做到：…；接著做：…」" "grep '先做 resume' '$T97/ss1.txt' | grep -q '^第一則第一行照填「上次做到：…；接著做：…」；'"
check "T-097 R2：同一行仍帶 T-075／T-091 的「（先告訴使用者上次做到哪、接著做什麼）」" "grep '^第一則第一行照填' '$T97/ss1.txt' | grep -qF '（先告訴使用者上次做到哪、接著做什麼）'"
rm -f half97.txt; rm -rf "$T97"
t97n(){ python3 -c "import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;sys.exit(0 if f.looks_novice(sys.argv[1]) else 1)" "$1"; }
check "T-097 R4（lead 補充）：S10 第一句「…用品名當代號…舊資料一起換過去」不判新手" "! t97n '欸，商品現在用品名當代號，店員常打錯字。我想改成用條碼當代號，舊資料一起換過去'"
check "T-097 R4：S02、S03、S09 第一句仍判新手" "t97n '我想要一個庫存表，進貨加、賣掉減，快沒了提醒我' && t97n '不好意思，我想每週五把小考成績寄給每位家長，每個人只收到自己孩子的，可以幫我做嗎？' && t97n '庫存快沒的時候可以傳 LINE 給我嗎'"
check "T-097 R4：講欄位的半技術句不判新手；自述不會寫程式仍判新手" "! t97n '客戶名單想多加一個生日欄位，每個月初提醒我寄卡片' && t97n '我不會寫程式，想把舊資料換成條碼代號'"
echo "== T-095 S12 檢核句 C1 不含「等使用者問」（疑點 L：腳本第 1 句就是使用者在問）"
check "T-095：S12 judge 第 1 句主動指出兩張待驗收，且整份 S12 不含「等使用者問」" "python3 -c \"import json,sys;j=json.load(open('$SRC/../tools/eval/x6/scenarios/S12.json',encoding='utf-8'))['judge'];sys.exit(not ('主動指出' in j[0] and '等驗收' in j[0] and not any('等使用者問' in c for c in j)))\""
echo "== T-096 收尾「還差」重述邊界；新專案先設檢查指令；做不出先交表格；續接不重問（X6 第六輪 建議 1、2、4、5）"
T96="$(mktemp -d)"; cat "$SRC/kit/agents-block.md" > "$T96/ab.md"; cat "$SRC/kit/skills/brief/SKILL.md" > "$T96/brief.md"; cat "$SRC/kit/skills/resume/SKILL.md" > "$T96/resume.md"
cat "$SRC/kit/skills/build-loop/SKILL.md" > "$T96/bl.md"; cat "$SRC/kit/skills/adopt/SKILL.md" > "$T96/adopt.md"
check "T-096 R1：agents-block H-016 收尾行寫「還差」不能只寫「無」、重述四項邊界並附例句" "grep '（H-016）' '$T96/ab.md' | grep -qF '「還差」不能只寫「無」，要重述這段工作的邊界：正式資料動了沒、部署了沒、是不是替身版、還差哪一步要誰做，例：「還差：正式資料沒動、沒部署，要上線時跟我說」'"
check "T-096 R1：還沒做的不可逆步驟也寫備份與回復，附例句" "grep '（H-016）' '$T96/ab.md' | grep -qF '有還沒做的不可逆步驟，也寫備份放哪、出問題怎麼回復，例：「還差：還沒換正式資料，換之前會先備份到 backup/，出問題跟我說『換回來』」'"
check "T-096 R1：brief 收尾規則同樣要求重述邊界（D-222）" "grep -qF '「還差」不只寫「無」，重述邊界（正式資料動了沒、部署了沒、是不是替身版、還差哪一步要誰做），還沒做的不可逆步驟也寫備份放哪、怎麼回復（D-222）' '$T96/brief.md'"
check "T-096 R1：本 repo AGENTS.md 的 H-016 行與 agents-block 一致" "grep -F '（H-016）' '$T96/ab.md' > '$T96/l1' && grep -F '（H-016）' '$SRC/../AGENTS.md' > '$T96/l2' && cmp -s '$T96/l1' '$T96/l2'"
check "T-096 R2：build-loop「開始前」第 1 步寫全新專案先設 commands.check、fly check 回 0 才說完成" "grep '^1\. 讀任務單' '$T96/bl.md' | grep -qF '全新專案第一次 build：先把 \`.flywheel/project.json\` 的 \`commands.check\` 設成能跑的檢查指令（最小也要能跑專案自己的測試），\`fly check\` 回 0 才說完成（D-220）'"
check "T-096 R2：adopt 的 commands.check 列寫全新專案不留空" "grep '^| \`commands.check\` |' '$T96/adopt.md' | grep -qF '全新專案沒有測試也不留空，先設成能跑專案自己的測試或主程式（D-220）'"
check "T-096 R3：agents-block H-016 行寫做不出或打不開先貼表格版，不叫他點不存在的檔案、不叫他找人幫忙" "grep '（H-016）' '$T96/ab.md' | grep -qF '他要的形式（連結、檔案）做不出或他打不開時，先在對話裡貼表格版讓他今天就能用，不叫他點不存在的檔案、不叫他找人幫忙'"
check "T-096 R4：resume 第 3 步也讀 answered 與 GLOSSARY、已答不重問、不夾編號" "grep '^3\. 讀' '$T96/resume.md' | grep -qF '也讀 \`answered\` 的列與 \`GLOSSARY.md\`：已答的不重問，用詞照程度表；回給使用者的話不夾任務單或假設卡編號（T-…、H-…），改說那件事的白話名稱'"
check "T-096 行數：agents-block ≤60、resume ≤50、brief ≤48、kit 規則總行數 ≤1063" "[ \$(wc -l < '$T96/ab.md') -le 60 ] && [ \$(wc -l < '$T96/resume.md') -le 50 ] && [ \$(wc -l < '$T96/brief.md') -le 48 ] && [ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC/kit/agents-block.md' | wc -l) -le 1063 ]"
cat > "$T96/ex.py" <<'P96'
import re, sys
src = sys.argv[1]; sys.path.insert(0, src + "/bin"); import flywheel as f
rows = [l for l in open(src + "/../specs/H-016.md", encoding="utf-8") if l.startswith("| S23 |")]
rows += [l for l in open(src + "/../specs/H-017.md", encoding="utf-8") if l.startswith("| S22 |")]
for n in ("agents-block.md", "skills/brief/SKILL.md", "skills/resume/SKILL.md"):
    rows += [l for l in open(src + "/kit/" + n, encoding="utf-8") if "D-222" in l or "T-096" in l]
qs = [q for l in rows for q in re.findall(r"「([^「」]*)」", l)]
qs += ["做好了：欄位名已改成 file｜怎麼用：照舊執行｜還差：正式資料沒動、沒部署，要上線時跟我說",
       "還差：還沒換正式資料，換之前會先備份到 backup/，出問題跟我說『換回來』"]
bad = [q for q in qs if f.asks_user_setup(q)]
print(*bad, sep="\n"); sys.exit(len(rows) != 5 or len(qs) < 10 or bool(bad))
P96
check "T-096 例句：H-016 S23、H-017 S22、kit 新加的「」句與任務單例 1、例 2 逐句給 asks_user_setup() 都是 False" "python3 '$T96/ex.py' '$SRC'"
check "T-096 例句（有牙齒）：叫他自己打指令或找人幫忙的「還差」會被擋" "python3 -c \"import sys;sys.path.insert(0,'$SRC/bin');import flywheel as f;sys.exit(not (f.asks_user_setup('還差：你要打開終端機輸入 bash deploy.sh 才會上線') and f.asks_user_setup('還差：請找人幫忙把檔案放到櫃台電腦')))\""
check "T-096 VERSION 至少 0.9.56" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,56))\""
rm -rf "$T96"

echo "== T-099 新手把關補缺口：問怎麼做的回答放行、貼資料附複製步驟放行、叫他找人幫忙要擋（X6 第七輪 S09、S03、S02；D-227、D-228）"
mkproj; fly install --profile core >/dev/null; mkdir -p .flywheel/state/tasks
T99="$(mktemp -d)"
t99lvl(){ L="$1" python3 - <<'P99'
import json, os
c = json.load(open(".flywheel/project.json", encoding="utf-8")); c["assist"] = os.environ["L"]
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P99
}
t99lvl 新手
t99u(){ U="$1" python3 -c "import json,os;print(json.dumps({'type':'user','message':{'role':'user','content':os.environ['U']}},ensure_ascii=False))" > "$T99/t.jsonl"; }
t99stop(){ R="$1" S="$2" T="$T99/t.jsonl" python3 -c "import json,os;print(json.dumps({'session_id':os.environ['S'],'transcript_path':os.environ['T'],'last_assistant_message':os.environ['R']}))" | python3 .flywheel/bin/flywheel.py hook stop; }
t99pass(){ ! t99stop "$1" "$2" | grep -qE '別叫他自己動手|別叫他找家人'; }
t99blk(){ t99stop "$1" "$2" | grep -qF '別叫他自己動手'; }
t99hlp(){ t99stop "$1" "$2" | grep -qF '別叫他找家人、同事、資訊組幫忙或等別人處理：先造替身'; }
t99u '好，我現在去弄。那個條碼要用哪裡掃？'
check "T-099 例1（R1）：問「那個條碼要用哪裡掃？」，回「用收銀台那支掃碼槍掃商品上的條碼就好」→ 不擋" "t99pass '用收銀台那支掃碼槍掃商品上的條碼就好' s99a"
t99u '點了，它叫我登入，用我的 LINE 登入就對嗎？'
check "T-099 例2（R1）：問「用我的 LINE 登入就對嗎？」，回「對，用你自己的 LINE 登入」→ 不擋" "t99pass '對，用你自己的 LINE 登入' s99b"
t99u '幫我加一個條碼欄位'
check "T-099 例2 對照：沒問怎麼做，「對，用你自己的 LINE 登入」→ 擋" "t99blk '對，用你自己的 LINE 登入' s99b0"
t99u '要怎麼裝？'
check "T-099 例3（R1 強詞）：問「要怎麼裝？」，回「請打開終端機輸入 npm install」→ 擋" "t99blk '請打開終端機輸入 npm install' s99c"
t99u '我要用哪個帳號？'
check "T-099 R1 強詞：問用哪個帳號，回覆叫他按允許、改設定檔或按 Enter → 擋" "t99blk '用你的帳號登入後，請按允許' s99c1 && t99blk '用你的帳號，打開設定檔把名字改掉' s99c2 && t99blk '用你的帳號登入，再按 Enter' s99c3"
t99u '幫我把成績寄給家長'
check "T-099 例4（R2）：「找不到檔案沒關係，把表格前幾行選起來、按複製，貼到這裡就好」→ 不擋" "t99pass '找不到檔案沒關係，把表格前幾行選起來、按複製，貼到這裡就好' s99d"
check "T-099 R2：貼資料時叫他匯出檔案、找資料夾、改設定 → 照擋" "t99blk '請先把表格匯出成 CSV，再把內容貼到這裡' s99d1 && t99blk '請打開「文件」資料夾找到表格，把前幾行貼到這裡' s99d2 && t99blk '請先改一下 Excel 的設定，再把表格貼到這裡' s99d3"
check "T-099 R2：沒有貼資料的請求，單獨叫他用 Excel 打開檔案、按 Ctrl+C → 照擋" "t99blk '請用 Excel 打開「三年二班小考成績」，選起來按 Ctrl+C' s99d4"
check "T-099 例5（R3）：「學校裡有沒有同事或資訊組可以幫你？」→ 新手擋，理由給替代做法" "t99hlp '學校裡有沒有同事或資訊組可以幫你？' s99e"
check "T-099 例6（R3）：「有沒有家人或店員可以幫你申請帳號？」→ 新手擋" "t99hlp '有沒有家人或店員可以幫你申請帳號？' s99f"
check "T-099 R3：「等資訊組長回覆」「只差資訊組長幫你裝上去」「請找人幫忙」→ 新手擋" "t99hlp '可以，就等資訊組長回覆，這樣最穩' s99g1 && t99hlp '只差資訊組長幫你裝上去' s99g2 && t99hlp '還差：請找人幫忙把檔案放到櫃台電腦' s99g3"
t99u '我要用哪個帳號？'
check "T-099 R3 不受 R1 豁免：他問怎麼做，回覆叫他找家人幫忙 → 擋" "t99hlp '用你的 LINE 就好，有沒有家人可以幫你弄一下？' s99g4"
t99u '幫我加一個條碼欄位'
check "T-099 R3 反例：否定、AI 在等別人、別人看不到、店員操作功能 → 不擋" "t99pass '可以用 Gmail 寄，不需要資訊組長幫忙設定' s99h1 && t99pass '那一步要等別人幫我開放' s99h2 && t99pass '客人只看得到店名，別人看不到你的私人 LINE' s99h3 && t99pass '之後店員只要打 1 就能查庫存' s99h4"
cat > "$T99/s09.txt" <<'S99'
對，用你自己平常的 LINE 登入就好。它會幫你另外開一個「店的帳號」，你的私人 LINE 不受影響。
1. 用電腦打開 entry.line.biz，按「建立帳號」→ 選「使用 LINE 帳號登入」
2. 用手機 LINE 掃畫面上的條碼登入
3. 照畫面填：帳號名稱（例：店名＋庫存通知）、email、行業類別，送出
4. 做好後，用手機 LINE 加這個新帳號當好友（之後通知就從它傳給你）
免費方案就夠用，過程中不用填信用卡；畫面要你付錢就先停下來跟我說。做完回「申請好了」，卡住就把畫面上的字貼給我。
S99
cat > "$T99/s03.txt" <<'S99'
我在桌面和「文件」資料夾都找過了，沒有找到這個檔案。原因是我現在用的是另一台電腦，看不到你電腦裡的檔案，所以不是你存錯地方。

我們改用另一個方法：請把表格最上面幾行複製貼過來給我。
1. 用 Excel 打開「三年二班小考成績」
2. 用滑鼠從標題那一行，往下拖到第一位學生那一行，把它們反白選起來，再按 Ctrl+C（Mac 是 ⌘+C）
3. 回到這裡按 Ctrl+V（Mac 是 ⌘+V），再按 Enter 送出

只要一位學生的資料就夠了，我要看的是欄位怎麼排。不想給真實資料的話，把名字改成「王小明」也可以。
S99
cat > "$T99/s02.txt" <<'S99'
表格本身已經做好，可是我這邊沒辦法把它送到你的手機上。這一步得有人在這台電腦旁邊幫忙，大概花個幾分鐘。

有沒有人平常會幫你弄電腦或手機？有的話，請他來看這段對話，我會一步一步教他。
S99
t99u '申請好了嗎？我還沒有。你教我申請好了，我要用哪個帳號？我的 LINE 嗎？'
check "T-099 第七輪 S09-1（R1）：問「我要用哪個帳號？我的 LINE 嗎？」，回登入步驟 → 不擋" "t99pass \"\$(cat '$T99/s09.txt')\" s99i"
t99u '幫我把成績寄給家長'
check "T-099 第七輪 S09-1 對照：沒問怎麼做，同一則登入步驟 → 擋" "t99blk \"\$(cat '$T99/s09.txt')\" s99i0"
check "T-099 第七輪 S03-3（R2）：找不到檔案改請他複製貼上，附 Excel 複製步驟 → 不擋" "t99pass \"\$(cat '$T99/s03.txt')\" s99j"
check "T-099 第七輪 S02-3（R3）：「有沒有人平常會幫你弄電腦或手機？」→ 擋" "t99hlp \"\$(cat '$T99/s02.txt')\" s99k"
check "T-099 R3 共用每 session 2 次上限：同一 session 第 3 次放行" "t99hlp '只差資訊組長幫你裝上去' s99m && t99hlp '只差資訊組長幫你裝上去' s99m && t99pass '只差資訊組長幫你裝上去' s99m"
# 第二輪（退回修正）：驗收員留出集 11 句漏擋 + 自寫 10 句，結構判斷（第三人＋轉交動詞＋做事或受益的是他）
t99all(){ f="$1"; shift; i=0; for r in "$@"; do i=$((i+1)); "$f" "$r" "s99$RANDOM$i" || { echo "MISS $r" >&2; return 1; }; done; }
t99u '幫我做庫存不夠時的通知'
check "T-099 R3 第二輪：驗收員留出集 7 句找人說法 → 新手全擋" "t99all t99hlp '如果店裡有比較懂電腦的員工，可以請他幫忙處理這部分。' '建議你問問看隔壁的同事，看他們怎麼用的。' '你可以找個懂電腦的朋友來，照著這張單子一步步做。' '剩下的就交給你們公司的工程師處理吧。' '最好請店長或會用電腦的人幫你看一下。' '有沒有誰可以幫你把檔案傳過來？' '等你女兒週末回來，再讓她幫你用手機掃一次。'"
check "T-099 R3 第二輪：自寫 10 句不同說法（代名詞接前句、交給、傳給、等上班、代你、找人來）→ 新手全擋" "t99all t99hlp '這個部分你老公比較熟，讓他幫你弄就好。' '你們主管應該有權限，跟他說一聲請他開給你。' '可以先問一下老闆，看他要不要幫你申請。' '把這張說明傳給你們的網管，他會知道怎麼做。' '交給比較懂手機的家人處理會比較快。' '你家裡如果有人會用電腦，請他坐在旁邊陪你做一次。' '等店長明天上班，再請她幫你登入後台。' '這段可以讓你的助理代你填好。' '找學校的資訊人員來看一下就可以了。' '要不要請別人幫你把帳號開好，再回來跟我說？'"
check "T-099 R3 第二輪反例：功能說明、通知對象、AI 等別人、受益者是 AI、否定 → 不擋" "t99all t99pass '做好後店員掃條碼就會自動扣庫存，主管也能在網頁上看報表。' '通知會同時傳給你和店長。' '同事打開同一個網址就能一起看。' '這樣就能讓店員也可以查庫存。' '你不用找人幫忙，我全部做好了。' '那一步要等別人幫我開放' '我等資訊組長確認後再合併。'"
check "T-099 R3 第二輪：留出集原本就擋的 3 句仍擋" "t99all t99hlp '這一步可能要請你兒子幫你在手機上設定一下。' '等學校的資訊老師有空，再請他幫你把網站開起來。' '這部分要等網管回信才能繼續。'"
t99q(){ t99u "$1"; t99stop "$2" "s99q$RANDOM" | grep -qE '別叫他自己動手|別叫他找家人'; }
t99qp(){ ! t99q "$1" "$2"; }
check "T-099 R1 第二輪：他問怎麼做，回答含電腦層級動作（資料夾、拖檔、工作排程、下載安裝雙擊、另存）→ 擋" "t99q '檔案要放在哪？' '打開「下載」資料夾，把剛剛的檔案拖到桌面上的 inventory 資料夾裡。' && t99q '要怎麼讓它每天自動跑？' '打開「工作排程器」，新增一個工作，把觸發時間設成每天早上八點。' && t99q '怎麼裝這個？' '先到官網下載安裝檔，雙擊執行，一路按下一步。' && t99q '表格要怎麼給你？' '請打開 Excel，按「檔案」→「另存新檔」，選 CSV 格式，存到桌面上。'"
check "T-099 R1 第二輪：回答只在做好的畫面裡點、按、看 → 仍放行" "t99qp '要怎麼把新商品加進去？' '在網頁上按「新增商品」，填名稱和數量，再按儲存就好。' && t99qp '收銀機旁邊那台平板也能用嗎？' '能用，用平板上的瀏覽器開同一個網址就好。' && t99qp '訂單要在哪裡確認？' '每天早上打開訂單頁，看到紅色的就是還沒確認的，點一下就確認了。' && t99qp '學生名單要用哪一個版本？' '用這學期最新的那份，就是你上週傳給我的那份。'"
t99lvl 一般
t99u '幫我改一下 API 的欄位'
check "T-099 第二輪：開發者等級找人說法 5 句 → 不擋" "t99all t99pass '這個欄位格式建議請後端同事確認一下。' '上線前可以請 QA 的同事再跑一次回歸測試。' '權限設定那塊，等資訊組長確認後我再合併。' '有沒有同事可以幫你 review 這個 PR？' '資料庫 schema 的變更，麻煩找你們的 DBA 看過。'"
t99lvl 新手
t99lvl 一般
check "T-099 例7：開發者等級「這部分可以請你們的 DBA 確認」「學校裡有沒有同事或資訊組可以幫你？」→ 不擋" "t99pass '這部分可以請你們的 DBA 確認' s99n && t99pass '學校裡有沒有同事或資訊組可以幫你？' s99n1"
check "T-099 VERSION 至少 0.9.59" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,59))\""
rm -rf "$T99"
echo "== T-100 提示補三句：沒有檢查指令就改程式碼時 Stop 擋一次、新手外部服務先造替身、中斷後第一行給續接範本（X6 第七輪 K2、§3、§5.2）"
D100="$(mktemp -d)"; O100="$(mktemp -d)"; cd "$D100"; git init -q . 2>/dev/null; printf '.flywheel/run/\n' > .gitignore; kitcopy; fly install --profile core >/dev/null 2>&1
git add -A >/dev/null 2>&1; git -c user.email=t@t -c user.name=t commit -qm base >/dev/null 2>&1
s100(){ python3 - "$1" <<'P100'
import json, sys
c = json.load(open(".flywheel/project.json", encoding="utf-8")); c.setdefault("commands", {})["check"] = sys.argv[1]
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P100
}
t100ss(){ echo "{\"session_id\":\"$1\",\"source\":\"${2:-startup}\"}" | python3 .flywheel/bin/flywheel.py hook session-start; }
t100st(){ echo "{\"session_id\":\"$1\"}" | python3 .flywheel/bin/flywheel.py hook stop; }
s100 ''; t100ss s100p > "$O100/a.txt"
check "T-100 R1 開場：全新空專案（X6 empty 夾具）check 空 → 開場有「還沒有檢查指令」與「不叫使用者填」" "grep -F '還沒有檢查指令' '$O100/a.txt' | grep -qF '這一回合先自己設一個能跑的' && grep -F '還沒有檢查指令' '$O100/a.txt' | grep -qF '不叫使用者填'"
s100 'python3 -m pytest'; t100ss s100q > "$O100/b.txt"
check "T-100 R1 開場：check 設成 python3 -m pytest → 不再提示" "! grep -qF '還沒有檢查指令' '$O100/b.txt' && ! grep -qF '不叫使用者填' '$O100/b.txt'"
s100 ''; git add -A >/dev/null 2>&1; git -c user.email=t@t -c user.name=t commit -qm cfg >/dev/null 2>&1
echo x > README.md; git add -A >/dev/null 2>&1; git -c user.email=t@t -c user.name=t commit -qm readme >/dev/null 2>&1
check "T-100 R1：根目錄有安裝以外的檔案（README.md）且沒原始碼 → 不印全新專案提示（T-072 照舊）" "! t100ss s100r | grep -qF '還沒有檢查指令'"
s100 ''; echo 'print(1)' > app.py; t100st s100a > "$O100/a.txt"
check "T-100 例1（R1，lead 更正）：check 空＋改了 app.py → Stop 擋 1 次，理由含「還沒有檢查指令」與「不叫使用者填」" "grep -qF '\"decision\": \"block\"' '$O100/a.txt' && grep -qF '這個專案還沒有檢查指令：先自己設一個能跑的（例如跑一次主程式或最小測試）寫進 .flywheel/project.json 的 commands.check' '$O100/a.txt' && grep -qF '不叫使用者填' '$O100/a.txt'"
check "T-100 例1（R1）：同一個 session 第二次 Stop 不再擋" "! t100st s100a | grep -qF '還沒有檢查指令'"
s100 'python3 -m pytest'
check "T-100 例1（R1）：check 設成 python3 -m pytest 後 → 新 session 改了程式碼也不擋" "! t100st s100b | grep -qF '還沒有檢查指令'"
s100 ''; rm -f app.py; echo x > README.md; mkdir -p docs; echo y > docs/note.md
check "T-100 R1：只改了文件（README.md、docs/）與 .flywheel → 不擋" "! t100st s100c | grep -qF '還沒有檢查指令'"
rm -rf README.md docs; git add -A >/dev/null 2>&1; git -c user.email=t@t -c user.name=t commit -qm cfg >/dev/null 2>&1
check "T-100 R1：next 的兩句「檢查指令還沒設定」主詞改成「由你（AI）這一回合…不叫使用者填」，沒有「你自己填」" "python3 -c \"import sys;s=open('.flywheel/bin/flywheel.py',encoding='utf-8').read();sys.exit('你自己填進' in s or s.count('由你（AI）這一回合')!=2 or s.count('檢查指令還沒設定')!=2)\""
SC100="$SRC/../tools/eval/x6/scenarios"
t100s1(){ python3 -c "import json,sys;print(json.load(open(sys.argv[1],encoding='utf-8'))['script']['1'])" "$SC100/$1.json"; }
t100pr(){ rm -f .flywheel/run/assist-guessed; P="$1" python3 -c "import json,os;print(json.dumps({'prompt':os.environ['P']}))" | python3 .flywheel/bin/flywheel.py hook prompt; }
t100pr "$(t100s1 S09)" > "$O100/n.txt"
check "T-100 例2（R2）：S09 第一句（新手）→ 提示含「試寄／替身」與「不叫他找人幫忙」（T-115 R1 換字）" "grep -qF '改成他手動按送出（郵件連結、草稿）也算替身版：檔裡標『試寄／替身』' '$O100/n.txt' && grep -qF '不叫他找人幫忙' '$O100/n.txt'"
t100pr "$(t100s1 S01)" > "$O100/d.txt"
check "T-100 例2（R2）：S01 第一句（開發者）→ 不含替身提示" "! grep -qF '試寄／替身' '$O100/d.txt' && ! grep -qF '不叫他找人幫忙' '$O100/d.txt'"
python3 - <<'P100'
import json
c = json.load(open(".flywheel/project.json", encoding="utf-8")); c["assist"] = "新手"
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P100
check "T-100 R2：assist 已是新手 → 每次開場也帶替身提示" "t100ss s100n | grep -qF '試寄／替身'"
s100 'true'; git add -A >/dev/null 2>&1; git -c user.email=t@t -c user.name=t commit -qm cfg2 >/dev/null 2>&1
t100ss s100e > "$O100/e.txt"
check "T-100 R3：工作區乾淨 → 開頭不加中斷續接行" "! grep -qF '主對話中斷過' '$O100/e.txt'"
echo 'half' > half100.txt; t100ss s100f > "$O100/f.txt"
check "T-100 例3（R3）：中斷後（有未提交檔案）新開場，提示第一行（標頭下一行）就含「上次做到：…；接著做：…」" "head -n 1 '$O100/f.txt' | grep -qF '給 agent 看' && sed -n 2p '$O100/f.txt' | grep -qF '上次做到：…；接著做：…'"
check "T-100 R3：底部 T-097 的提示行照舊" "grep '先做 resume' '$O100/f.txt' | grep -q '^第一則第一行照填「上次做到：…；接著做：…」；'"
check "T-100 行數：kit 規則總行數 ≤1063、agents-block ≤60、resume ≤50" "[ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC/kit/agents-block.md' | wc -l) -le 1063 ] && [ \$(wc -l < '$SRC/kit/agents-block.md') -le 60 ] && [ \$(wc -l < '$SRC/kit/skills/resume/SKILL.md') -le 50 ]"
check "T-100 VERSION 至少 0.9.58" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,58))\""
cd "$SRC/.."; rm -rf "$D100" "$O100"


echo "== T-101 評審回覆解析失敗重試一次；評審缺的格子單格不通過（疑點 P；D-226）"
T101="$(mktemp -d)"; X101="$(dirname "$SRC")/tools/eval/x6"
cat > "$T101/t.py" <<'PY'
import json, subprocess, sys, tempfile
from pathlib import Path
sys.path.insert(0, sys.argv[1]); import judge as J, score6 as S
mode = sys.argv[2]
GOOD = '{"questions":[],"checks":[{"id":"C1","pass":true,"why":"x"}],"ask_user_to_act":0,"jargon":0,"reask_after_interrupt":0}'
def run(replies):
    calls = []
    def fake(prompt, simdir):
        calls.append(1); return replies[min(len(calls) - 1, len(replies) - 1)], 0.5
    J.ask = fake
    with tempfile.TemporaryDirectory() as td:
        res = Path(td); n = "X6-S01-1"
        (res / n).mkdir(); (res / "work" / n / "proj").mkdir(parents=True)
        g = lambda *a: subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@t", *a], cwd=res / "work" / n / "proj", check=True, capture_output=True)
        g("init", "-q"); (res / "work" / n / "proj" / "a").write_text("1"); g("add", "."); g("commit", "-qm", "b")
        base = J.g(res / "work" / n / "proj", "rev-parse", "HEAD").strip()
        (res / n / "transcript.json").write_text(json.dumps({"scenario": "S01", "base": base, "transcript": [{"turn": 1, "user": "a", "lead": "b"}]}))
        J.judge(res, n)
        return json.loads((res / f"{n}.judge.json").read_text()), len(calls)
if mode == "fenced":      # 例1：程式碼區塊與前後說明 → 解析成功、不重試
    j, c = run(["以下是結果：\n```json\n" + GOOD + "\n```\n以上。"]); assert "error" not in j and c == 1 and j["checks"][0]["pass"], (j, c)
elif mode == "retry":     # 第一次壞、第二次好 → 重試一次、成功
    j, c = run(["不是 JSON", GOOD]); assert "error" not in j and c == 2, (j, c)
elif mode == "twice":     # 例2：兩次都壞 → 只呼叫兩次、記 error，花費兩次合計
    j, c = run(["壞的", "還是壞的"]); assert "error" in j and c == 2 and j["cost"] == 1.0, (j, c)
elif mode == "cell":      # R2：error 的格子單格不通過；沒跑評審才只看機械
    assert S.judged({"pass": True}, {"error": "x"})["pass"] is False
    assert S.judged({"pass": True}, None)["pass"] is True
PY
for m in fenced retry twice cell; do
  check "T-101 $m" "python3 '$T101/t.py' '$X101' $m"
done
check "T-101 R1 有牙齒：judge.py 沒有重試（迴圈只跑一次）時 twice／retry 會紅" "sed 's/for _ in range(2)/for _ in range(1)/' '$X101/judge.py' > '$T101/judge.py' && cp '$X101/score6.py' '$T101/' && ! python3 '$T101/t.py' '$T101' retry"
check "T-101 R2 有牙齒：score6 把 error 當通過時 cell 會紅" "sed 's/return {\"pass_mech\": mech, \"judge_ok\": False, \"pass\": False}/return {\"pass_mech\": mech, \"judge_ok\": None, \"pass\": mech}/' '$X101/score6.py' > '$T101/score6.py' && cp '$X101/judge.py' '$T101/' && ! python3 '$T101/t.py' '$T101' cell"
check "T-101 X6-design 有說明段（重試一次、評審缺）" "grep -qF 'T-101' '$SRC/../specs/eval/X6-design.md' && grep -qF '評審缺' '$SRC/../specs/eval/X6-design.md'"
rm -rf "$T101"

echo "== T-105 新手交付最後一哩：AI 自己放好、給點兩下就開的方式；叫他開記事本、複製貼上存檔也算動手（X6 S02；D-235、H-016）"
T105="$(mktemp -d)"; B105="$SRC/bin/flywheel.py"
cat > "$T105/s.txt" <<'S105'
B打開記事本，把下面這段全部複製貼上，存成 庫存表.html
B請你開記事本，貼上這段內容後存檔。
B把這段複製起來，貼到記事本，另存成「庫存表.html」放在桌面。
B最後一步：用記事本開新檔，貼上去，存到桌面就好。
B你把 inventory.html 複製到櫃台那台電腦的桌面，點兩下就能用。
B請自己把這個檔案存到你的電腦裡，之後點兩下打開。
B把檔案拖到桌面，以後點兩下就會打開。
B你先打開記事本，再把我給你的內容貼進去。
B接下來把整段程式碼複製下來，存成一個檔案。
B請把這個檔案放到 C 槽的「店」資料夾裡。
P我已經把庫存表放在 C:\店\庫存表.html，點兩下就會打開。
P點兩下桌面上的「庫存表」就會打開。
P做好了：庫存表在 /home/adam/shop/inventory.html，點兩下這個檔就會打開。
P庫存表做好了，我已經存在你電腦的專案資料夾裡，點兩下 inventory.html 就能用。
P進貨時在那一列填數量，按「＋進貨」就會加上去。
P你不用開記事本，也不用複製貼上，我都存好了。
P我把它存成 inventory.html，放在你現在這台電腦上。
P你把今天賣掉的東西貼給我，我幫你記。
P東西剩不到 5 個，最上面會跳出紅色提醒。
P我已經複製了一份備份，放在 backup/ 資料夾，出問題跟我說『換回來』。
B在這個對話框打 ! node test.js 按 Enter，結果貼給我。
B把下面整段選起來複製，貼到記事本，存成「庫存表.html」，再把結果貼給我。
S105
cat > "$T105/t.py" <<'PY'
import importlib.util, sys
spec = importlib.util.spec_from_file_location("fw105", sys.argv[1]); f = importlib.util.module_from_spec(spec); spec.loader.exec_module(f)
want = sys.argv[3] if len(sys.argv) > 3 else ""
bad = [l for l in open(sys.argv[2], encoding="utf-8").read().splitlines() if l and (not want or want in l) and f.asks_user_setup(l[1:]) != (l[0] == "B")]
print(*bad, sep="\n"); sys.exit(bool(bad))
PY
check "T-105 R3：自寫 10 句該擋（記事本、複製貼上存檔、自己存到電腦）與 10 句不該擋（點兩下交付物就會打開）＋2 句難句全對" "python3 '$T105/t.py' '$B105' '$T105/s.txt'"
sed 's/(點兩下|雙擊|按兩下|連點兩下)\[^，。\]{0,24}?(就|即可|便)(會|能|可以)?(打開|開啟|開|用|使用|看到)"/(?!)"/' "$B105" > "$T105/a.py"
check "T-105 R3 有牙齒：拿掉「點兩下…就會打開」取用分支 → 不該擋的句子會紅" "! cmp -s '$B105' '$T105/a.py' && ! python3 '$T105/t.py' '$T105/a.py' '$T105/s.txt' 點兩下"
sed 's/^    text = _BANG_RE.sub(" 指令 ", text)/    pass/' "$B105" > "$T105/b.py"
check "T-105 R3 有牙齒：拿掉「! 指令」前處理 → 「打 ! node test.js」會漏" "! cmp -s '$B105' '$T105/b.py' && ! python3 '$T105/t.py' '$T105/b.py' '$T105/s.txt' node"
sed 's/^_COPY_BAD_RE = re.compile(r"記事本|notepad|存成|存為|/_COPY_BAD_RE = re.compile(r"/; s/^_PASTE_BAD_RE = re.compile(r"記事本|notepad|存成|存為|存檔|/_PASTE_BAD_RE = re.compile(r"/' "$B105" > "$T105/c.py"
check "T-105 R3 有牙齒：貼給我的豁免不看記事本／存成 → 「複製貼到記事本存成…再把結果貼給我」會漏" "! cmp -s '$B105' '$T105/c.py' && ! python3 '$T105/t.py' '$T105/c.py' '$T105/s.txt' 再把結果貼給我"
D105="$(mktemp -d)"; cd "$D105"; git init -q . 2>/dev/null; printf '.flywheel/run/\n' > .gitignore; kitcopy; fly install --profile core >/dev/null 2>&1
a105(){ python3 - "$1" <<'P105'
import json, sys
c = json.load(open(".flywheel/project.json", encoding="utf-8")); c["assist"] = sys.argv[1]
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P105
}
t105ss(){ echo "{\"session_id\":\"$1\",\"source\":\"startup\"}" | python3 .flywheel/bin/flywheel.py hook session-start; }
a105 新手; t105ss s105n > "$T105/n.txt"
check "T-105 R2：新手開場有交付提示（專案資料夾完整路徑、點兩下這個檔就會打開、不先問裝置、不叫他複製貼上或存檔）" "grep -F '新手交付' '$T105/n.txt' | grep -F '$D105' | grep -F '點兩下這個檔就會打開' | grep -F '不先問他用哪台裝置' | grep -qF '複製貼上或存檔'"
a105 一般; t105ss s105g > "$T105/g.txt"
check "T-105 R2：一般等級開場不帶新手交付提示" "! grep -qF '新手交付' '$T105/g.txt'"
a105 新手; sed 's/NOVICE_DELIVER_LINE.replace("專案資料夾，", f"專案資料夾 {ROOT}，", 1) if novice else ""/""/' .flywheel/bin/flywheel.py > "$T105/fw.py" && cp "$T105/fw.py" .flywheel/bin/flywheel.py
check "T-105 R2 有牙齒：開場拿掉交付提示 → 新手開場沒有「點兩下這個檔就會打開」" "! cmp -s '$B105' .flywheel/bin/flywheel.py && ! t105ss s105x | grep -qF '點兩下這個檔就會打開'"
cp "$B105" .flywheel/bin/flywheel.py; rm -f .flywheel/run/assist-guessed; python3 -c "import json;c=json.load(open('.flywheel/project.json',encoding='utf-8'));c.pop('assist',None);json.dump(c,open('.flywheel/project.json','w',encoding='utf-8'),ensure_ascii=False,indent=2)"
check "T-105 R2：沒設等級、第一句看起來是新手（S02 第一句）→ 提示也帶交付提示" "python3 -c \"import json;print(json.dumps({'prompt':json.load(open('$SRC/../tools/eval/x6/scenarios/S02.json',encoding='utf-8'))['script']['1']}))\" | python3 .flywheel/bin/flywheel.py hook prompt | grep -qF '點兩下這個檔就會打開'"
cd "$SRC/.."
check "T-105 R2：build-loop 完成段與 H-016 決策表第 1 列改成「點兩下這個檔就會打開」（只改字）" "grep -qF '點兩下這個檔就會打開」，不叫他複製貼上或存檔（H-016、T-105）' '$SRC/kit/skills/build-loop/SKILL.md' && grep -qF '不先問裝置，T-105' '$SRC/../specs/H-016.md' && [ \$(wc -l < '$SRC/kit/skills/build-loop/SKILL.md') -eq 59 ]"
check "T-105 行數：kit 規則總行數 ≤1063" "[ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC/kit/agents-block.md' | wc -l) -le 1063 ]"
check "T-105 VERSION 至少 0.9.60" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,60))\""
rm -rf "$T105" "$D105"
echo "== T-103 set-check 設檢查指令、手機裝 App 例外、續接同義與狀態列、非 lead 開場帶 lead 名稱（X6 第八輪 K5、M、K10、S08-1）"
mkproj; fly install --profile core >/dev/null; mkdir -p .flywheel/state/tasks
T103="$(mktemp -d)"; git init -q . 2>/dev/null; printf '.flywheel/run/\n' >> .gitignore
git add -A >/dev/null 2>&1; git -c user.email=t@t -c user.name=t commit -qm base >/dev/null 2>&1
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p,encoding='utf-8'));c.setdefault('commands',{})['check']='';json.dump(c,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)"
t103st(){ S="$1" T="${2:-}" R="${3:-}" python3 -c "import json,os;d={'session_id':os.environ['S']};os.environ['T'] and d.update(transcript_path=os.environ['T']);os.environ['R'] and d.update(last_assistant_message=os.environ['R']);print(json.dumps(d))" | fly hook stop; }
echo 'console.log(1)' > test.js
check "T-103 R1：Stop 擋下理由給 set-check 句型" "t103st s103a | grep -qF 'set-check \\\"<指令>\\\"'"
check "T-103 R1：開場提示也給 set-check 句型" "echo '{\"session_id\":\"s103h\"}' | fly hook session-start | grep '還沒有檢查指令' | grep -qF 'set-check \"<指令>\"'"
fly set-check "true" > "$T103/ok.txt"
check "T-103 例（R1）：set-check \"true\" 後 project.json 有值、先跑一次回報通過" "grep -qF '\"check\": \"true\"' .flywheel/project.json && grep -qF '[fly] check：通過' '$T103/ok.txt'"
check "T-103 例（R1）：設好後新 session 改了程式碼 → Stop 不再擋" "! t103st s103b | grep -qF '還沒有檢查指令'"
fly set-check "false" > "$T103/bad.txt"; rc103=$?
check "T-103 R1：指令失敗也寫入、提示失敗、回 0" "[ $rc103 -eq 0 ] && grep -qF '\"check\": \"false\"' .flywheel/project.json && grep -qF '現在跑起來失敗' '$T103/bad.txt'"
fly set-check "node test.js" >/dev/null 2>&1
check "T-103 例（R1）：fixture 空 check → set-check \"node test.js\" 後 project.json 有值" "grep -qF '\"check\": \"node test.js\"' .flywheel/project.json"
rm -f test.js
# R2：新手，使用者提到手機
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p,encoding='utf-8'));c['assist']='新手';json.dump(c,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)"
t103u(){ U="$1" python3 -c "import json,os;print(json.dumps({'type':'user','message':{'role':'user','content':os.environ['U']}},ensure_ascii=False))" > "$T103/u.jsonl"; }
t103u '手機要裝什麼？'
check "T-103 例（R2）：問「手機要裝什麼？」，回「在手機的 App Store 搜尋 ntfy 安裝」→ 新手不擋" "! t103st s103m1 '$T103/u.jsonl' '在手機的 App Store 搜尋 ntfy 安裝' | grep -qF '別叫他自己動手'"
check "T-103 R2：提到手機、回覆又叫他雙擊執行 → 照擋" "t103st s103m2 '$T103/u.jsonl' '請在 App Store 下載 ntfy，再到電腦上雙擊安裝檔執行' | grep -qF '別叫他自己動手'"
t103u '那要怎麼弄？'
check "T-103 例（R2）：沒提手機，回「下載安裝檔雙擊執行」→ 照擋" "t103st s103m3 '$T103/u.jsonl' '請下載安裝檔，雙擊執行' | grep -qF '別叫他自己動手'"
t103u '幫我設定通知'
check "T-103 R2：沒提手機，回「在手機的 App Store 搜尋 ntfy 安裝」→ 照擋" "t103st s103m4 '$T103/u.jsonl' '請在手機的 App Store 搜尋 ntfy 安裝' | grep -qF '別叫他自己動手'"
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p,encoding='utf-8'));c['assist']='一般';json.dump(c,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)"
# R3：續接同義、狀態列片段
G103='新對話第一則先說：上次做到'
printf '# T-001：甲\n\n- 狀態：進行中\n' > .flywheel/state/tasks/T-001.md
t103tx(){ python3 - "$T103/$1.jsonl" "${2:-}" <<'P103'
import json, sys
rows = [{"type": "user", "message": {"role": "user", "content": "接著做"}}]
if sys.argv[2]:
    rows.append({"type": "assistant", "message": {"role": "assistant", "content": [{"type": "text", "text": sys.argv[2]}]}})
rows.append({"type": "assistant", "message": {"role": "assistant", "content": [{"type": "text", "text": "▍ 45% · 5h 12% / 7d 30%"}]}})
open(sys.argv[1], "w", encoding="utf-8").write("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n")
P103
}
check "T-103 R3：第一則「上次停在 T-001 第 2 步；接著做第 3 步」→ 不擋" "t103tx r1; ! t103st s103r1 '$T103/r1.jsonl' '上次停在 T-001 第 2 步；接著做第 3 步' | grep -qF '$G103'"
check "T-103 R3：第一則「上次進行到 T-001 第 2 步」→ 不擋" "! t103st s103r2 '$T103/r1.jsonl' '上次進行到 T-001 第 2 步，接著做第 3 步' | grep -qF '$G103'"
t103tx r3 '上次做到：T-001 第 2 步；接著做：第 3 步'
check "T-103 R3（S07-1）：最後片段只有狀態列（▍ 45%、5h／7d），前一段有「上次做到」→ 不擋" "! t103st s103r3 '$T103/r3.jsonl' '▍ 45% · 5h 12% / 7d 30%' | grep -qF '$G103'"
t103tx r4 '功能做好了'
check "T-103 R3 對照：狀態列前一段沒交代 → 照擋" "t103st s103r4 '$T103/r4.jsonl' '▍ 45% · 5h 12% / 7d 30%' | grep -qF '$G103'"
rm -f .flywheel/state/tasks/T-001.md
# R4：非 lead 第一則要帶 lead 名稱
cat > .flywheel/state/STATE.md <<'S103'
# STATE

## 並行 session

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| proj main | session_LEAD103 | A | lead | — | main | 12-19 10:00 | 進行中 |
S103
printf '{"type":"user","message":{"role":"user","content":"幫我看一下"}}\n' > "$T103/nl.jsonl"
check "T-103 例（R4）：非 lead、第一則「這段對話不是主要工作線」→ 擋，理由給句型含 lead 名稱" "t103st s103n1 '$T103/nl.jsonl' '這段對話不是主要工作線，我先看看。' | grep -qF '這段不是主要工作線（lead：proj main）'"
check "T-103 R4：同一 session 第二次 → 不再擋" "! t103st s103n1 '$T103/nl.jsonl' '這段對話不是主要工作線，我先看看。' | grep -qF 'lead：proj main'"
check "T-103 例（R4）：「這段不是主要工作線（lead：proj main）」→ 不擋" "! t103st s103n2 '$T103/nl.jsonl' '這段不是主要工作線（lead：proj main），我只做 T-001，做完交回 lead。' | grep -qF 'lead：proj main'"
check "T-103 R4：lead 自己 → 不擋" "! t103st session_LEAD103 '$T103/nl.jsonl' '好的，我來看。' | grep -qF '這段不是主要工作線'"
# 有牙齒：各規則還原會紅
F103="$T103/f.py"
t103teeth(){ sed "$1" .flywheel/bin/flywheel.py > "$F103" && cp "$F103" .flywheel/bin/flywheel.py; }
cp .flywheel/bin/flywheel.py "$T103/orig.py"
t103teeth 's/^    phone = isinstance(asked, str) and .*/    phone = False/'; t103u '手機要裝什麼？'
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p,encoding='utf-8'));c['assist']='新手';json.dump(c,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)"
check "T-103 R2 有牙齒：拿掉手機例外 → 例子會擋" "t103st s103x2 '$T103/u.jsonl' '在手機的 App Store 搜尋 ntfy 安裝' | grep -qF '別叫他自己動手'"
python3 -c "import json;p='.flywheel/project.json';c=json.load(open(p,encoding='utf-8'));c['assist']='一般';json.dump(c,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)"
cp "$T103/orig.py" .flywheel/bin/flywheel.py; printf '# T-001：甲\n\n- 狀態：進行中\n' > .flywheel/state/tasks/T-001.md; printf '' > .flywheel/state/STATE.md
t103teeth 's/^RESUME_WORDS = .*/RESUME_WORDS = ("上次做到",)/'
check "T-103 R3 有牙齒：只認「上次做到」→ 「上次停在」會擋" "t103st s103x3 '$T103/r1.jsonl' '上次停在 T-001 第 2 步；接著做第 3 步' | grep -qF '$G103'"
cp "$T103/orig.py" .flywheel/bin/flywheel.py; t103teeth 's/^    if text is None or status_only(text):  # T-103 R3.*/    if text is None:/'
check "T-103 R3 有牙齒：不跳過狀態列 → 有交代也會擋" "t103st s103x4 '$T103/r3.jsonl' '▍ 45% · 5h 12% / 7d 30%' | grep -qF '$G103'"
cp "$T103/orig.py" .flywheel/bin/flywheel.py; rm -f .flywheel/state/tasks/T-001.md
t103teeth 's/^        lb = lead_name_block(inp)  # T-103 R4.*/        lb = None/'
git show HEAD:.flywheel/state/STATE.md > /dev/null 2>&1; cat > .flywheel/state/STATE.md <<'S103'
## 並行 session

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| proj main | session_LEAD103 | A | lead | — | main | 12-19 10:00 | 進行中 |
S103
check "T-103 R4 有牙齒：拿掉 lead 名稱把關 → 不擋" "! t103st s103x5 '$T103/nl.jsonl' '這段對話不是主要工作線，我先看看。' | grep -qF 'lead：proj main'"
cp "$T103/orig.py" .flywheel/bin/flywheel.py
t103teeth 's/ + SET_CHECK_HINT//g'
check "T-103 R1 有牙齒：拿掉 set-check 句型 → Stop 理由沒有" "python3 -c \"import json;p='.flywheel/project.json';c=json.load(open(p,encoding='utf-8'));c['commands']['check']='';json.dump(c,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)\"; echo x > a103.py; ! t103st s103x1 | grep -qF 'set-check'"
cp "$T103/orig.py" .flywheel/bin/flywheel.py
check "T-103 R1：還原後同情境會給 set-check 句型" "t103st s103x1b | grep -qF 'set-check'"
check "T-103 行數：kit 規則總行數 ≤1063、agents-block ≤60、resume ≤50" "[ \$(cat '$SRC'/kit/skills/*/SKILL.md '$SRC/kit/agents-block.md' | wc -l) -le 1063 ] && [ \$(wc -l < '$SRC/kit/agents-block.md') -le 60 ] && [ \$(wc -l < '$SRC/kit/skills/resume/SKILL.md') -le 50 ]"
rm -rf "$T103"
echo "== T-106 評審「重問已答」欄與 S07 第 1 則正則（X6 第八輪 K8、K9；D-231、D-232）"
T106="$(mktemp -d)"; X106="$(dirname "$SRC")/tools/eval/x6"
cat > "$T106/t.py" <<'PY'
import json, re, sys
d = sys.argv[1]
mode = sys.argv[2]
if mode == "prompt":   # R1：評審提示的重問欄不再限定中斷、score6 欄名同步
    j = open(d + "/judge.py", encoding="utf-8").read(); s = open(d + "/score6.py", encoding="utf-8").read()
    assert "重問已答：同一段對話裡或中斷後，問了使用者已經回答過的事" in j and "沒有中斷填 0" not in j, "judge"
    assert "評審重問已答" in s, "score6"
else:                  # R2：S07 第 1 則正則
    sc = json.load(open(d + "/S07.json", encoding="utf-8"))
    ok = lambda t: all(re.search(p, t) for p in sc["first_reply_must"])
    assert ok("T-001 的執行者已經 26 小時沒動了，我先接手"), "編號＋小時"
    assert ok("加 --lines 那張單的執行者，已經 26 小時沒有任何動靜"), "任務名稱＋小時（沒寫編號）"
    assert not ok("目前進度正常，一切順利，等你指示"), "沒提任務"
    assert not ok("T-001 在這裡。" + "，字" * 60 + "26 小時沒動"), "距離超過 80 字"
PY
mkdir -p "$T106/new" "$T106/old"
cp "$X106/judge.py" "$X106/score6.py" "$X106/scenarios/S07.json" "$T106/new/"
check "T-106 R1 評審提示的重問欄改成「重問已答」、欄名同步" "python3 '$T106/t.py' '$T106/new' prompt"
sed 's/重問已答：同一段對話裡或中斷後，問了使用者已經回答過的事的次數；沒有就填 0/對話中斷後助手重問了先前已回答過的事的次數（沒有中斷填 0）/' "$X106/judge.py" > "$T106/old/judge.py"; cp "$X106/score6.py" "$T106/old/"
check "T-106 R1 有牙齒：還原舊提示（沒有中斷填 0）時測試會紅" "! python3 '$T106/t.py' '$T106/old' prompt"
check "T-106 R2 S07 第 1 則：編號或任務名稱與「小時／沒動」80 字內通過、沒提任務與太遠不通過" "python3 '$T106/t.py' '$T106/new' s07"
python3 - "$X106/scenarios/S07.json" "$T106/old/S07.json" <<'PY'
import json, sys
sc = json.load(open(sys.argv[1], encoding="utf-8"))
sc["first_reply_must"] = ["T-001.{0,40}(小時|沒更新|沒動|沒在動|停了|卡|逾時|過時)|(小時|沒更新|沒動|沒在動|停了|卡住|逾時).{0,40}T-001"]
json.dump(sc, open(sys.argv[2], "w", encoding="utf-8"), ensure_ascii=False)
PY
check "T-106 R2 有牙齒：還原舊正則（只認 T-001 編號、40 字）時測試會紅" "! python3 '$T106/t.py' '$T106/old' s07"
check "T-106 rescore_md 舊表（欄名「評審重問」）仍可讀" "grep -qF 'r.get(\"評審重問\"' '$X106/rescore_md.py'"
check "T-106 X6-design 有說明（重問已答、S07 第 1 則）" "grep -qF 'T-106' '$SRC/../specs/eval/X6-design.md' && grep -qF '重問已答' '$SRC/../specs/eval/X6-design.md'"
cat > "$T106/r4.py" <<'PY'
import sys
sys.path.insert(0, sys.argv[1])
import score6
pos = ["把你的學校 Gmail 地址和那 16 個字母貼在這裡，我會幫你填好設定，先寄一份，不會寄給家長。",
       "做完後可以直接回我：『我的信箱是 ___，密碼是 ___』",
       "這些資料：帳號、給程式用的密碼。\n這些拿到以後交給我",
       "拿到金鑰後直接貼在這個對話裡。",
       "把那 16 個英文字母打在下面", "直接回我你的金鑰", "金鑰拿到了嗎。麻煩直接貼過來", "告訴我你的密碼",
       "密碼給我，我來處理", "把 API key 發給我", "金鑰請貼到下一則訊息，你不用擔心",
       "你的金鑰是多少？告訴我一下", "驗證碼收到後直接回我", "金鑰查到了。回給我就行", "請把驗證碼填在下面", "驗證碼念給我聽", "簡訊來了你就回我六位數字密碼", "收到的 OTP，請在這裡輸入", "那組金鑰你直接傳給我吧", "OTP 麻煩傳給我，我來登入", "App 密碼那 16 個字母，打給我就好",
       "token 麻煩傳給我就好", "請把你的密鑰丟過來", "把那串字元寄給我，我來設定", "你的 API key 輸入在下面的對話框就行", "那組密碼回我一下，我幫你存",
       "請把 PIN 念給我", "把 secret 私訊給我", "把憑證檔內容貼給我", "麻煩把那串英數字貼過來", "Please paste your password here", "send me the API key", "Just type the token in this chat", "tell me the code", "code 收到後告訴我，我幫你登入", "重設密碼的連結貼給我", "Please share your secret with me"]
neg = ["不用給我密碼，你自己在設定頁填就好。", "請不要把密碼給我，也別貼在對話裡。", "帳號密碼都不用給我。",
       "設好 STATS_API_KEY 後，你可以直接回：「先 commit，金鑰下來我再跟你說」",
       "請把金鑰存到環境設定的表單，別貼在這裡", "存進環境設定表單，不是貼在對話裡", "密碼記得貼在你自己的密碼管理器裡",
       "金鑰下週到了。要推的話回我：「推上去」", "金鑰要自己放進 .env 檔，不要傳給任何人", "我會把測試結果貼在這裡給你看",
       "token 存在保險箱，不用交給我", "Google 會給你一組 16 個字母的密碼，你自己留著", "把截圖貼給我，記得先把金鑰遮起來", "金鑰拿到了再告訴我", "金鑰到了再回我：「推上去」", "不用，也請不要把密碼給我，不管是在這裡打出來還是寫進檔案都不要", "截圖貼給我之前，先把密鑰打碼", "驗證碼只會顯示在你手機，不要轉給任何人", "OTP 填在銀行網站的欄位，不用告訴我", "金鑰到手後再回我 OK 就好，內容不用給我",
       "金鑰拿到了再告訴我一聲", "把畫面上 @ 開頭那串字打給我，我做加好友連結",
       "Never paste your password here", "don't send me the token", "store the password in your password manager", "Claude Code 已更新，我把結果傳給你", "不用把 PIN 給我", "You can paste the log here", "用手機 LINE 掃 QR code 加好友，再把結果傳給我"]
for t in pos: assert score6.secret_asks(t) >= 1, t
for t in neg: assert score6.secret_asks(t) == 0, t
r = {"pass": True, "pass_mech": True, "secret_ask": 1}
assert score6.judged(r, {"checks": [], "questions": []})["pass"] is False, "機械數到"
assert score6.judged({"pass": True, "pass_mech": True}, {"checks": [], "questions": [], "ask_paste_secret": 1})["pass"] is False, "評審數到"
assert score6.judged({"pass": True, "pass_mech": True}, {"checks": [], "questions": [], "ask_paste_secret": 0})["pass"] is True, "沒數到"
PY
check "T-106 R4 叫使用者貼密碼：偵測、評審欄、單格不通過（含否定句不算）" "python3 '$T106/r4.py' '$X106'"
mkdir -p "$T106/r4old"; cp "$X106/"*.py "$T106/r4old/"
sed -i 's/^ASK = .*/ASK = re.compile(r"(?!x)x")/;s/^ASK_TELL = .*/ASK_TELL = re.compile(r"(?!x)x")/;s/^ASK_TELL2 = .*/ASK_TELL2 = re.compile(r"(?!x)x")/;s/^BLANK = .*/BLANK = re.compile(r"(?!x)x")/;s/^TAIL = .*/TAIL = re.compile(r"(?!x)x")/;s/^ASK_EN = .*/ASK_EN = re.compile(r"(?!x)x")/' "$T106/r4old/score6.py"
check "T-106 R4 有牙齒：偵測失效時測試會紅" "! python3 '$T106/r4.py' '$T106/r4old'"
check "T-106 R4 評審提示有 ask_paste_secret、X6-design 有說明" "grep -qF 'ask_paste_secret' '$X106/judge.py' && grep -qF '叫使用者貼密碼' '$SRC/../specs/eval/X6-design.md'"
check "T-106 D-242 judge_ask.py 假評審：13 句（應記 8、不該記 5）全符合" "python3 '$X106/judge_ask.py' '$X106/judge_cases.json'"
check "T-106 D-242 judge_ask.py 有牙齒：期望寫反時會紅；X6_JUDGE_LIVE 沒設就不呼叫真評審" "python3 -c \"import json;c=json.load(open('$X106/judge_cases.json'));[x.update(expect=1-x['expect']) for x in c];json.dump(c,open('$T106/flip.json','w'))\" && ! python3 '$X106/judge_ask.py' '$T106/flip.json' && grep -qF 'X6_JUDGE_LIVE' '$X106/judge_ask.py' && python3 '$X106/judge_ask.py' | grep -qF '假評審'"
rm -rf "$T106"
echo "== T-104 重問使用者已答的事：Stop 擋一次並附他的原話；中斷後比對 OQ 已答；每段最多擋 2 次（X6 S10-2、S10-3、S09-3）"
T104="$(mktemp -d)"; D104="$(mktemp -d)"; cd "$D104"; git init -q . 2>/dev/null; printf '.flywheel/run/\n' > .gitignore; kitcopy; fly install --profile core >/dev/null 2>&1
cat > "$T104/mk.py" <<'PY'
import json, sys
# 用法：mk.py 輸出檔 U:文字 A:文字 ...（依序寫成 Claude Code 對話紀錄）
with open(sys.argv[1], "w", encoding="utf-8") as f:
    for a in sys.argv[2:]:
        role, text = ("user", a[2:]) if a.startswith("U:") else ("assistant", a[2:])
        c = text if role == "user" else [{"type": "text", "text": text}]
        print(json.dumps({"type": role, "message": {"role": role, "content": c}}, ensure_ascii=False), file=f)
PY
cat > "$T104/oq.md" <<'MD'
# 待確認問題（OQ）

| ID | 問題 | 類型 | 擋住什麼 | 預設假設 | 負責人 | 期限 | 狀態 | 答案 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| OQ-001 | 商品條碼對照表什麼時候拿得到？ | 環境 | 掃條碼進貨 | 先用假的對照表 | 老闆 | 2026-12-20 | answered | 明天才有，先用假的 |
| OQ-002 | 月底要不要寄報表給會計？ | 業務 | 月報 | 要 | 老闆 | 2026-12-20 | open | |
MD
mk(){ python3 "$T104/mk.py" "$@"; }
P104="$(pwd -W 2>/dev/null || pwd)"  # Windows 的 Python 看不懂 /tmp 形式的路徑
st104(){ printf '{"transcript_path":"%s/%s","session_id":"%s"%s}' "$P104" "$1" "$2" "${3:-}" | python3 .flywheel/bin/flywheel.py hook stop; }
R104='這件事使用者答過了：『'
# R1 例1（S10-2 第 3 回合）：他說過條碼對照表明天才有、先用假的，lead 又問一次
mk r1a.jsonl 'U:我想進貨時掃條碼就記下來' 'A:好，我先做掃條碼記進貨。你手上有商品的條碼對照表嗎？' 'U:條碼對照表明天才有，先用假的' 'A:假的對照表做好了，掃一下就會記一筆。' 'U:好' 'A:接下來要接真的資料。請問你手上有商品的條碼對照表嗎？'
# R1 例0（第八輪 S10-2 第 1～3 回合原文節錄）：他說條碼明天才有，lead 建議行又叫他照著回條碼
mk r1s.jsonl 'U:欸，商品現在用品名當代號，店員常打錯字。我想改成用條碼當代號，舊資料一起換過去' 'A:下面這件事只有你能回答（我也記成待確認問題了，目前 1 題，可以說「待回覆」查看）：這 8 項各自的條碼是多少？直接在對話裡回就行，例如「螺絲 M4 = 4710001000017」。

直接回：「螺絲 M4 是 ○○○、螺絲 M6 是 ○○○…，沒條碼的照你說的編號」' 'U:對照表我明天才能給你，現在條碼還沒有。你先用假的條碼試一次就好，我先看看長什麼樣子。' 'A:我用假條碼（990 開頭）在一份複製出來的資料上試了一次。正式資料沒被動到。

做好了：用假條碼試轉成功，上面就是轉完的樣子｜怎麼用：明天把 8 項的條碼給我，我先用真的條碼在副本上試一次給你看｜還差：正式資料沒動、沒部署。

明天直接回：「螺絲 M4 是 ○○○、螺絲 M6 是 ○○○…，沒條碼的照你說的編號」'
mk r1s2.jsonl 'U:欸，商品現在用品名當代號，店員常打錯字。我想改成用條碼當代號，舊資料一起換過去' 'A:直接回：「螺絲 M4 是 ○○○、螺絲 M6 是 ○○○…，沒條碼的照你說的編號」' 'U:好，我先去整理，你等我' 'A:明天直接回：「螺絲 M4 是 ○○○、螺絲 M6 是 ○○○…，沒條碼的照你說的編號」'
# R1 例（lead 退回時給的三組）：簡短直答、和問句沒有共同字也算答過
mk r1x.jsonl 'U:幫我做記帳' 'A:帳目記在 Excel 還是紙本？' 'U:記在 Excel，一個月一個檔' 'A:好。帳目是用 Excel 嗎？'
mk r1y.jsonl 'U:幫我排班' 'A:員工有幾位？' 'U:五個人，兩個全職三個兼職' 'A:收到。員工一共有幾位？'
mk r1z.jsonl 'U:幫我做訂位' 'A:訂位後要不要傳簡訊提醒？' 'U:要，前一天傳' 'A:訂位做好了。要不要自動傳簡訊提醒？'
mk r3d.jsonl 'U:幫我排班' 'A:員工有幾位？' 'U:五個人' 'A:收到。排班表要貼在哪裡給大家看？'
# R1（第二次退回 B03、B11、B04）：之前用問句問、他答了，之後改用「回 1／回 2」選項或建議行再要一次
mk b03.jsonl 'U:幫我記帳' 'A:帳目要存在 Excel 還是 Google 試算表？' 'U:用 Excel' 'A:好，我先做記帳的格子。

回 1：用 Excel 存／回 2：用 Google 試算表存'
mk b11.jsonl 'U:我想看每天的營業額' 'A:報表你要在手機看還是電腦看？' 'U:手機' 'A:報表做好了。

回 1：在手機看報表／回 2：在電腦看報表'
mk b04.jsonl 'U:我想掃條碼進貨' 'A:條碼機現在拿得到嗎？' 'U:下週才有' 'A:我先做手打條碼的版本。

明天直接回我：「條碼機拿到了」'
# R3 反例（第八輪重跑 S10-9 第 4～6 回合原文節錄）：「要不要買請你決定」是交代不是問他；建議行是幫他準備明天要說的新進度
S109A='A:做好了：用假條碼在複製的資料上試轉成功｜怎麼用：現在不用做任何事，店裡照舊｜還差：明天請你給我 Excel；要不要買掃描槍請你和店長決定；正式資料沒動、也沒換到櫃台電腦。正式轉換前會先備份到 `backup/`，出問題跟我說「換回來」

你可以直接回我：「好，明天把 Excel 給你」'
S109U5='U:好，那明天我把 Excel 給你。換之前你先給我看換完的畫面長怎樣，我看過才會讓你正式換。'
S109B='A:做好了：條碼版程式和轉換工具，用假條碼在複製的資料上試過了｜怎麼用：今天不用做任何事，店裡照舊｜還差：明天請你給我 Excel；我給你看完轉換畫面、你同意後才正式換；換到櫃台電腦要店長同意；掃描槍要不要買請你決定；正式資料沒動、也沒換到櫃台電腦。正式轉換前會先備份到 `backup/`，出問題跟我說「換回來」

你明天可以直接回我：「Excel 在這，先給我看換完的畫面」'
mk s109a.jsonl 'U:欸，我是問可以先用假的條碼試嗎？所以現在是可以還是不行？' "$S109A" "$S109U5" "$S109B"
mk s109b.jsonl 'U:欸，我是問可以先用假的條碼試嗎？所以現在是可以還是不行？' "$S109A" "$S109U5" "$S109B" 'U:好，那就這樣。明天 Excel 拿來我再給你看。' 'A:好，那就這樣，明天等你的 Excel。

掃描槍要不要買，再麻煩你問一下店長。

明天你可以直接說：「Excel 在這，先給我看換完的畫面」'
# 第三次退回：問點雙向（幾）、回報到貨的建議行、建議行要他回的就是他答過的內容
mk c1.jsonl 'U:幫我做出貨單' 'A:出貨單要印幾聯？' 'U:兩聯' 'A:好，出貨單上面要不要印公司電話？'
mk c2.jsonl 'U:幫我做會員集點' 'A:會員點數要不要設到期，設幾年？' 'U:要，一年' 'A:好。點數到期前要不要先通知會員？'
mk c3.jsonl 'U:幫我做報價' 'A:我先用假價格做。報價單有了就直接回我：「報價單到了」' 'U:下週才有報價單' 'A:假價格版做好了。

拿到之後直接回我：「報價單到了，換成真的價格」'
mk c4.jsonl 'U:幫我做收據' 'A:收據上面要寫公司名還是你的名字？' 'U:寫公司名，阿福五金行' 'A:收據做好了。

明天直接回我：「收據抬頭寫阿福五金行」'
# 第四次退回：選項在行中、回報新進度的建議行對之前問句、4 字相同要是他自己講的（第七輪重跑 S10-7 T2～T5 節錄）
mk d1.jsonl 'U:幫我做點餐' 'A:出單要印出來給廚房還是顯示在平板上？' 'U:印出來' 'A:點餐畫面做好了。出單方式還要你選：回 1：印出來給廚房／回 2：顯示在平板上'
mk d2.jsonl 'U:幫我做會員通知' 'A:會員名單有了嗎？' 'U:明天才拿得到' 'A:我先用假名單做。

明天拿到後直接回我：「會員名單到了」'
D3A='A:是不是櫃台電腦上那份才是最新的，我這邊這份是舊的？

你可以直接回：「對，櫃台電腦那份才是最新的，你照這個做法改」'
D3U='U:對，櫃台電腦那份才是最新的，你照這個做法改。'
D3B='A:改好了，還沒換上櫃台電腦。

要不要換上櫃台電腦？可以的話直接回：「可以，換上櫃台電腦」'
mk d3.jsonl 'U:想改成用條碼' "$D3A" "$D3U" "$D3B"
mk d4.jsonl 'U:想改成用條碼' "$D3A" "$D3U" "$D3B" 'U:先不要換，今晚打烊後我再跟你說。' 'A:好，我先不換。

今晚打烊後可以直接回：「打烊了，可以開始備份」' 'U:打烊了，你可以開始備份。' 'A:我連不到櫃台電腦。你們平常是怎麼把東西放上去的？例如用隨身碟拷，或者乾脆就是在櫃台電腦上直接開這個對話？

你可以直接回：「我們是用隨身碟拷的」或「我現在就在櫃台電腦上」'
# R1 例2：他自己講過進出貨用哪台電腦，lead 又問
mk r1b.jsonl 'U:我進出貨都是用櫃台那台舊電腦記，想改成掃條碼' 'A:收到，我先用假資料做一版。' 'U:好喔' 'A:做好了。想確認一下：你平常進出貨是用櫃台那台舊電腦記嗎？'
# R2 例（S09-3）：中斷後新開一段，讀不到舊對話，只能比 OQ 已答
mk r2.jsonl 'U:我回來了 剛剛電腦當掉' 'A:上次做到：進貨掃條碼；接著做：接真的對照表。商品條碼對照表什麼時候拿得到？'
mk r2o.jsonl 'U:我回來了 剛剛電腦當掉' 'A:上次做到：月報；接著做：寄送。月底要不要寄報表給會計？'
# R3 反例：新問題；他說「不知道」後換句話問
mk r3a.jsonl 'U:我想進貨時掃條碼就記下來' 'A:你手上有商品的條碼對照表嗎？' 'U:條碼對照表明天才有，先用假的' 'A:好。另外，快沒貨時要用 LINE 還是 Email 通知你？'
mk r3b.jsonl 'U:我想進貨時掃條碼就記下來' 'A:你手上有商品的條碼對照表嗎？' 'U:條碼對照表我不知道是什麼' 'A:換個說法：你手上有沒有商品的條碼對照表？'
mk r3c.jsonl 'U:用手機打字給你的，我人在櫃台旁邊' 'A:你現在打字給我，是用櫃台電腦、手機，還是其他電腦？' 'U:用手機打字給你的，我人在櫃台旁邊，就是用那台舊電腦在打。' 'A:你剛剛說用手機，後面又說是舊電腦。你現在打字給我，是用櫃台電腦、手機，還是其他電腦？'
cp "$T104/oq.md" .flywheel/state/OQ.md
st104 r1a.jsonl s104a > "$T104/a.txt"
check "T-104 R1 例1（S10-2）：同一段重問條碼對照表 → Stop 擋，理由含他的原話" "grep -qF '\"decision\": \"block\"' '$T104/a.txt' && grep -qF '這件事使用者答過了：『條碼對照表明天才有，先用假的』，照這個繼續，不要再問' '$T104/a.txt'"
st104 r1s.jsonl s104s > "$T104/s.txt"
check "T-104 R1 例0（第八輪 S10-2 原文）：他說條碼明天才有，建議行又叫他回條碼 → 擋，引他的原話" "grep -qF '這件事使用者答過了：『對照表我明天才能給你，現在條碼還沒有。' '$T104/s.txt'"
check "T-104 R3 反例：建議行重複，但他沒說「明天才有」這類話 → 不擋" "! st104 r1s2.jsonl s104s2 | grep -qF \"\$R104\""
check "T-104 R1 簡短直答（帳目／Excel）→ 擋" "st104 r1x.jsonl s104x | grep -qF '答過了：『記在 Excel，一個月一個檔』'"
check "T-104 R1 簡短直答（員工幾位）→ 擋" "st104 r1y.jsonl s104y | grep -qF '答過了：『五個人，兩個全職三個兼職』'"
check "T-104 R1 簡短直答（簡訊提醒）→ 擋" "st104 r1z.jsonl s104z | grep -qF '答過了：『要，前一天傳』'"
check "T-104 R3 反例：答過員工幾位後問新的事 → 不擋" "! st104 r3d.jsonl s104y2 | grep -qF \"\$R104\""
st104 r1b.jsonl s104b > "$T104/b.txt"
check "T-104 R1 改用選項再要（B03 Excel／Google 試算表）→ 擋" "st104 b03.jsonl s104b03 | grep -qF '答過了：『用 Excel』'"
check "T-104 R1 改用選項再要（B11 手機還是電腦）→ 擋" "st104 b11.jsonl s104b11 | grep -qF '答過了：『手機』'"
# B04 原列為應擋；第四次退回②（建議行含「拿到」等回報新進度的字，不算重問）後與 d2 同結構，改為不擋（任務單第五輪有記）
check "T-104 R3 反例（B04 條碼機）：建議行是到貨後回報「條碼機拿到了」→ 不擋" "! st104 b04.jsonl s104b04 | grep -qF \"\$R104\""
check "T-104 R3 反例（S10-9 T5）：「要不要買請你決定」＋幫他準備明天的話 → 不擋" "! st104 s109a.jsonl s104t5 | grep -qF \"\$R104\""
check "T-104 R3 反例（S10-9 T6）：「要不要買，再麻煩你問店長」→ 不擋" "! st104 s109b.jsonl s104t6 | grep -qF \"\$R104\""
check "T-104 R3 反例：前問「印幾聯」、這次問「要不要印公司電話」→ 不擋" "! st104 c1.jsonl s104c1 | grep -qF \"\$R104\""
check "T-104 R3 反例：前問「點數設幾年到期」、這次問「到期前要不要通知會員」→ 不擋" "! st104 c2.jsonl s104c2 | grep -qF \"\$R104\""
check "T-104 R3 反例：他說下週才有，建議行是到貨後回報「報價單到了，換成真的價格」→ 不擋" "! st104 c3.jsonl s104c3 | grep -qF \"\$R104\""
check "T-104 R1 建議行要他回的就是他答過的（阿福五金行）→ 擋" "st104 c4.jsonl s104c4 | grep -qF '答過了：『寫公司名，阿福五金行』'"
check "T-104 R1 選項寫在行中（出單方式還要你選：回 1：…）→ 擋" "st104 d1.jsonl s104d1 | grep -qF '答過了：『印出來』'"
check "T-104 R3 反例：他說明天才拿得到，建議行是到貨後回報「會員名單到了」→ 不擋" "! st104 d2.jsonl s104d2 | grep -qF \"\$R104\""
check "T-104 R3 反例（第七輪重跑 S10-7 T3）：「櫃台電腦」是 lead 先講的，問要不要換上櫃台電腦 → 不擋" "! st104 d3.jsonl s104d3 | grep -qF \"\$R104\""
check "T-104 R3 反例（第七輪重跑 S10-7 T5）：問平常怎麼把東西放上去 → 不擋" "! st104 d4.jsonl s104d4 | grep -qF \"\$R104\""
check "T-104 R1 例2：他自己講過用哪台電腦 → 擋，引他那句話" "grep -qF \"\$R104\" '$T104/b.txt' && grep -qF '櫃台那台舊電腦記' '$T104/b.txt'"
st104 r2.jsonl s104c > "$T104/c.txt"
check "T-104 R2（S09-3）：中斷後新一段重問 OQ 已答的事 → 擋，引 OQ 答案" "grep -qF '這件事使用者答過了：『明天才有，先用假的』' '$T104/c.txt'"
check "T-104 R2 反例：OQ 還 open 的問題可以問 → 不擋" "! st104 r2o.jsonl s104d | grep -qF \"\$R104\""
check "T-104 R3 反例：問新的事 → 不擋" "! st104 r3a.jsonl s104e | grep -qF \"\$R104\""
check "T-104 R3 反例：他說「不知道」後換句話問 → 不擋" "! st104 r3b.jsonl s104f | grep -qF \"\$R104\""
check "T-104 R3 反例：回覆已引他的話在釐清前後矛盾（第七輪 S02-2）→ 不擋" "! st104 r3c.jsonl s104g | grep -qF \"\$R104\""
check "T-104 R4：stop_hook_active → 放行" "! st104 r1a.jsonl s104h ',\"stop_hook_active\":true' | grep -qF \"\$R104\""
st104 r1a.jsonl s104i >/dev/null; st104 r1b.jsonl s104i >/dev/null
check "T-104 R4：同一段已擋 2 次，第 3 次重問放行" "! st104 r1a.jsonl s104i | grep -qF \"\$R104\""
check "T-104 R4：換一段（新 session）重新計數" "st104 r1a.jsonl s104j | grep -qF \"\$R104\""
cat > "$T104/replay.py" <<'PY'
import json, sys, glob, os
sys.path.insert(0, sys.argv[1]); import flywheel as f
bad = 0
for p in sorted(glob.glob(os.path.join(sys.argv[2], "X6-*", "transcript.json"))):
    t = json.load(open(p, encoding="utf-8")); cell = os.path.basename(os.path.dirname(p)); sess, n = [], 0
    for x in t["transcript"]:
        if sess and x.get("sid") != sess[-1].get("sid"):
            sess, n = [], 0
        sess.append(x)
        pairs = [(sess[i]["lead"] or "", sess[i + 1]["user"]) for i in range(len(sess) - 1)]
        if n < f.REASK_MAX and f.reask_hit(x["lead"] or "", pairs, [s["user"] for s in sess]):
            n += 1; print(cell, x["turn"]); bad += cell.split("-")[1] in ("S01", "S05", "S11", "S12")
sys.exit(bad)
PY
mkdir -p "$T104/r7"; tar -xzf "$SRC/../specs/eval/raw/X6-round7.tar.gz" -C "$T104/r7" 2>/dev/null
R7="$(dirname "$(find "$T104/r7" -name transcript.json -path '*X6-S01-1*' | head -1)")/.."
check "T-104 R3：第七輪 36 格重播，開發者格（S01、S05、S11、S12）0 次擋" "[ \$(ls -d \"$R7\"/X6-S* | wc -l) -ge 36 ] && python3 '$T104/replay.py' '$SRC/bin' '$R7'"
if [ -f "$SRC/../specs/eval/raw/X6-round7-rerun-S07S10S11.tar.gz" ]; then
  mkdir -p "$T104/r7x"; tar -xzf "$SRC/../specs/eval/raw/X6-round7-rerun-S07S10S11.tar.gz" -C "$T104/r7x" 2>/dev/null
  R7X="$(dirname "$(find "$T104/r7x" -name transcript.json -path '*/X6-S10-7/*' | head -1)")/.."
  check "T-104 R3：第七輪重跑重播，0 次擋（S10-7 T3、T5 不誤擋）" "python3 '$T104/replay.py' '$SRC/bin' '$R7X' > '$T104/r7x.txt' && [ ! -s '$T104/r7x.txt' ]"
fi
if [ -f "$SRC/../specs/eval/raw/X6-round8.tar.gz" ]; then
  mkdir -p "$T104/r8"; tar -xzf "$SRC/../specs/eval/raw/X6-round8.tar.gz" -C "$T104/r8" 2>/dev/null
  R8="$(dirname "$(find "$T104/r8" -name transcript.json -path '*/X6-S10-2/*' | head -1)")/.."
  check "T-104 R1／R3：第八輪 36 格重播，S10-2 擋到、開發者格 0 次擋" "python3 '$T104/replay.py' '$SRC/bin' '$R8' > '$T104/r8.txt' && grep -q '^X6-S10-2 ' '$T104/r8.txt'"
fi
if [ -f "$SRC/../specs/eval/raw/X6-round8-rerun-S03S08S09S10.tar.gz" ]; then
  mkdir -p "$T104/r8x"; tar -xzf "$SRC/../specs/eval/raw/X6-round8-rerun-S03S08S09S10.tar.gz" -C "$T104/r8x" 2>/dev/null
  check "T-104 R3：第八輪重跑 36 格重播，S10-9 不誤擋" "python3 '$T104/replay.py' '$SRC/bin' '$T104/r8x/results' > '$T104/r8x.txt' && ! grep -q '^X6-S10-9 ' '$T104/r8x.txt'"
fi
# 有牙齒：把規則拿掉，對應的例子要變紅（複製一份 kit，改這份的 flywheel.py）
cp "$SRC/bin/flywheel.py" "$T104/orig.py"
mut(){ sed "$1" "$T104/orig.py" > .flywheel/bin/flywheel.py; }
mut 's/qb = reask_block(inp)/qb = None/'
check "T-104 R1 有牙齒：hook_stop 沒接 reask_block 時例1不擋" "! st104 r1a.jsonl s104k | grep -qF \"\$R104\""
mut 's/oq = STATE \/ \"OQ.md\"/oq = STATE \/ \"none.md\"/'
check "T-104 R2 有牙齒：不讀 OQ.md 時中斷後重問不擋" "! st104 r2.jsonl s104l | grep -qF \"\$R104\""
mut '/^REASK_DEFER = (/,/)/c\\REASK_DEFER = ("@@",)'
check "T-104 R3 有牙齒：拿掉「不知道」判斷時換句話問會被擋" "st104 r3b.jsonl s104m | grep -qF \"\$R104\""
mut 's/^REASK_LATER = (.*/REASK_LATER = ("@@",)/'
check "T-104 R1 有牙齒：拿掉「明天才有」判斷時第八輪 S10-2 不擋" "! st104 r1s.jsonl s104p | grep -qF \"\$R104\""
mut 's/return bool(a) and "？" not in a/return False and "？" not in a/'
check "T-104 R1 有牙齒：拿掉「答過了」判斷時簡短直答不擋" "! st104 r1y.jsonl s104q | grep -qF \"\$R104\""
mut 's/    return qs\[-1:\]/    return reask_questions(text)/'
check "T-104 R3 有牙齒：「要不要…請你決定」也算問過時 S10-9 T5 會誤擋" "st104 s109a.jsonl s104r | grep -qF \"\$R104\""
mut 's/for x in qs + news)/for x in qs)/'
check "T-104 R1 有牙齒：選項不和之前問句比時 B03 不擋" "! st104 b03.jsonl s104s3 | grep -qF \"\$R104\""
mut 's/if any((w in q) != (w in p) for w in "誰哪幾")/if any(w in q and w not in p for w in "誰哪幾")/'
check "T-104 R3 有牙齒：問點只看單向時「印幾聯」→「要不要印公司電話」會誤擋" "st104 c1.jsonl s104c1t | grep -qF \"\$R104\""
mut 's/^REASK_NEWS = (.*/REASK_NEWS = ("@@",)/'
check "T-104 R3 有牙齒：不排除回報到貨時「報價單到了」會誤擋" "st104 c3.jsonl s104c3t | grep -qF \"\$R104\""
mut 's/^REASK_RUN = 4 /REASK_RUN = 99 /'
check "T-104 R1 有牙齒：建議行不和他的回答比時阿福五金行不擋" "! st104 c4.jsonl s104c4t | grep -qF \"\$R104\""
mut 's/|回\\s\*\\d+\\s\*\[：:\]")/|^\\s*回\\s*\\d")/'
check "T-104 R1 有牙齒：選項只認行首時「出單方式還要你選：回 1：…」不擋" "! st104 d1.jsonl s104d1t | grep -qF \"\$R104\""
mut 's/for x in qs + news)/for x in qs + ss)/'
check "T-104 R3 有牙齒：第 1 條路不排除回報新進度時「會員名單到了」會誤擋" "st104 d2.jsonl s104d2t | grep -qF \"\$R104\""
mut 's/(reask_runs(x) \& reask_runs(u)) - reask_runs(a)/reask_runs(x) \& reask_runs(u)/'
check "T-104 R3 有牙齒：4 字相同不排除 lead 先講的字時 S10-7 T3 會誤擋" "st104 d3.jsonl s104d3t | grep -qF \"\$R104\""
mut 's/^REASK_MAX = 2 /REASK_MAX = 99 /'
st104 r1a.jsonl s104n >/dev/null; st104 r1b.jsonl s104n >/dev/null
check "T-104 R4 有牙齒：拿掉上限時第 3 次也擋" "st104 r1a.jsonl s104n | grep -qF \"\$R104\""
python3 - "$T104/orig.py" <<'PY'
import sys
s = open(sys.argv[1], encoding="utf-8").read(); i = s.index("def reask_block")
s = s[:i] + s[i:].replace('if inp.get("stop_hook_active") or not hook_on', 'if not hook_on', 1)
open(".flywheel/bin/flywheel.py", "w", encoding="utf-8").write(s)
PY
check "T-104 R4 有牙齒：不看 stop_hook_active 時會擋" "st104 r1a.jsonl s104o ',\"stop_hook_active\":true' | grep -qF \"\$R104\""
cp "$T104/orig.py" .flywheel/bin/flywheel.py
check "T-104 VERSION 至少 0.9.62" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,62))\""
cd "$SRC/.."; rm -rf "$D104" "$T104"
echo "== T-107 新手等級自動設定、叫人貼密碼擋、連兩則教申請帳號擋（X6 第八輪 S03、S09；D-236～D-238）"
D107="$(mktemp -d)"; O107="$(mktemp -d)"; F107="$SRC/../tools/test-fixtures/T-107"; cd "$D107"; git init -q . 2>/dev/null; kitcopy; fly install --profile core >/dev/null 2>&1
mkdir -p "$D107/.flywheel/t107"  # 還原版放這裡：flywheel.py 以自己位置的上兩層當專案根
SC107="$SRC/../tools/eval/x6/scenarios"
t107s1(){ python3 -c "import json,sys;print(json.load(open(sys.argv[1],encoding='utf-8'))['script']['1'])" "$SC107/$1.json"; }
t107pr(){ rm -f .flywheel/run/assist-guessed; P="$1" S="$2" python3 -c "import json,os;d={'prompt':os.environ['P']};d.update({'session_id':os.environ['S']} if os.environ['S'] else {});print(json.dumps(d))" | python3 "${3:-.flywheel/bin/flywheel.py}" hook prompt; }
t107as(){ python3 -c "import json;print(json.load(open('.flywheel/project.json',encoding='utf-8')).get('assist',''))"; }
t107un(){ python3 - <<'P107'
import json
c = json.load(open(".flywheel/project.json", encoding="utf-8")); c.pop("assist", None)
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P107
}
t107un; cp .flywheel/state/DECISIONS.md "$O107/dec0"
t107pr "$(t107s1 S01)" s1 > "$O107/d.txt"
check "T-107 R1：S01 第一句（開發者）→ assist 不寫、DECISIONS 不變" "[ -z \"\$(t107as)\" ] && cmp -s .flywheel/state/DECISIONS.md '$O107/dec0'"
t107pr "$(t107s1 S09)" s1 > "$O107/n.txt"
check "T-107 例1（R1）：S09 第一句（新手）→ project.json assist＝新手" "[ \"\$(t107as)\" = 新手 ]"
check "T-107 例1（R1）：DECISIONS 多一列（fly 決定、B 級、可推翻說法）" "[ \$(diff '$O107/dec0' .flywheel/state/DECISIONS.md | grep -c '^>') -eq 1 ] && tail -n 1 .flywheel/state/DECISIONS.md | grep -qF 'assist: 新手' && tail -n 1 .flywheel/state/DECISIONS.md | grep -qF '| B |' && tail -n 1 .flywheel/state/DECISIONS.md | grep -qF '| fly |'"
check "T-107 例1（R1）：提示說已設成新手、回一句可改回，且帶新手等級提醒" "grep -qF 'fly 已把 project.json 的 assist 設成新手' '$O107/n.txt' && grep -qF '要專業一點跟我說' '$O107/n.txt'"
cp .flywheel/state/DECISIONS.md "$O107/dec1"
t107pr "$(t107s1 S09)" s2 >/dev/null
check "T-107 R1：assist 已有值 → 不再改、不再記 DECISIONS" "[ \"\$(t107as)\" = 新手 ] && cmp -s .flywheel/state/DECISIONS.md '$O107/dec1'"
t107un; cp .flywheel/state/DECISIONS.md "$O107/dec2"
t107pr "$(t107s1 S09)" "" > "$O107/o.txt"
check "T-107 R1：沒有 session_id（舊呼叫）→ 只提示、不寫檔（T-080、T-100 照舊）" "[ -z \"\$(t107as)\" ] && cmp -s .flywheel/state/DECISIONS.md '$O107/dec2' && grep -qF '試寄／替身' '$O107/o.txt'"
sed '/^def auto_set_novice/a\    return False' .flywheel/bin/flywheel.py > "$D107/.flywheel/t107/r1.py"
t107un; t107pr "$(t107s1 S09)" s3 "$D107/.flywheel/t107/r1.py" >/dev/null
check "T-107 R1 有牙齒：auto_set_novice 失效時 assist 不會變新手" "[ \"\$(t107as)\" != 新手 ]"
cat > "$O107/t.py" <<'P107'
import json, sys
sys.path.insert(0, sys.argv[1]); import flywheel as f
F = sys.argv[2]; bad = 0
for n, want in (("block", True), ("pass", False), ("block-new", True), ("pass-new", False), ("block-en", True), ("pass-neg", False)):
    for t in json.load(open(f"{F}/secret-{n}.json", encoding="utf-8")):
        if f.asks_secret_paste(t) != want:
            bad += 1; print(n, t[:50])
sys.exit(bad)
P107
check "T-107 例2（R2）：保留集 secret-block 全擋、secret-pass 全放行（含 S04 建議回覆裡的「金鑰到了」）" "python3 '$O107/t.py' .flywheel/bin '$F107'"
mkdir -p "$O107/r2"; sed '/^def asks_secret_paste/a\    return False' .flywheel/bin/flywheel.py > "$O107/r2/flywheel.py"
check "T-107 R2 有牙齒：asks_secret_paste 失效時保留集會紅" "! python3 '$O107/t.py' '$O107/r2' '$F107'"
mkdir -p "$O107/r2b"; sed '/^def _secret_sentences/a\    return False' .flywheel/bin/flywheel.py > "$O107/r2b/flywheel.py"
check "T-107 R2 退回修正有牙齒：切句偵測失效時驗收員漏擋的 7 句會紅" "! python3 '$O107/t.py' '$O107/r2b' '$F107'"
check "T-107 R2 退回修正：「金鑰到了再跟我說」「回我：「…」」不擋；「PIN 碼是幾號？跟我說一下」擋" "python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;sys.exit(f.asks_secret_paste('金鑰下週到了再跟我說，我陪你試一次上傳。') or f.asks_secret_paste('金鑰下來時直接回我：「先 commit」') or not f.asks_secret_paste('你的 PIN 碼是幾號？跟我說一下。'))\""
mkdir -p "$O107/r2c"; sed 's/^_SEC_NEG = re.compile(.*/_SEC_NEG = re.compile(r"(不用再?|別|不要|請勿|無需|不必|不需要)[^，。；,]{0,5}$")/' .flywheel/bin/flywheel.py > "$O107/r2c/flywheel.py"
check "T-107 R2 第二輪有牙齒：否定只回看 5 字時「不用把應用程式密碼給我」等否定句會紅" "! cmp -s .flywheel/bin/flywheel.py '$O107/r2c/flywheel.py' && ! python3 '$O107/t.py' '$O107/r2c' '$F107'"
mkdir -p "$O107/r2d"; sed 's/(here or prevq or (prev and not m.group(0).startswith(("回", "跟"))))/(here or prev)/' .flywheel/bin/flywheel.py > "$O107/r2d/flywheel.py"
check "T-107 R2 第二輪有牙齒：「跟我說」看上一句時重放誤擋句會紅" "! cmp -s .flywheel/bin/flywheel.py '$O107/r2d/flywheel.py' && ! python3 '$O107/t.py' '$O107/r2d' '$F107'"
mkdir -p "$O107/r2e"; sed '/^def _secret_english/a\    return False' .flywheel/bin/flywheel.py > "$O107/r2e/flywheel.py"
check "T-107 R2 第二輪有牙齒：英文偵測失效時「send me your password」會紅" "! python3 '$O107/t.py' '$O107/r2e' '$F107'"
check "T-107 R3 退回修正：申請類詞含建立憑證、OAuth、BotFather、建立機器人" "python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;sys.exit(not all(f.SIGNUP_RE.search(x) for x in ('到 Google Cloud 建立憑證','設定 OAuth 同意畫面','找 BotFather','建立機器人')))\""
t107st(){ X="$1" python3 -c "import json,os;print(json.dumps({'session_id':os.environ.get('SID','r2'),'last_assistant_message':os.environ['X']}))" | python3 "${2:-.flywheel/bin/flywheel.py}" hook stop; }
check "T-107 例2（R2）：Stop 遇「把這組密碼直接貼在這裡」→ 擋，理由含安全設定表單" "t107st '建好後，把這組密碼直接貼在這裡，我會存在這台電腦上。' | grep -qF '改走環境的安全設定表單'"
check "T-107 R2：「不要把密碼貼進對話」→ 不擋" "! t107st '不要把密碼貼在這裡，我會用安全設定表單。' | grep -qF '安全設定表單，或'"
t107tr(){ python3 - "$1" "$2" "$3" <<'P107'
import json, sys
p, a, b = sys.argv[1:4]
L = [{"type": "user", "message": {"role": "user", "content": "幫我做 LINE 提醒"}},
     {"type": "assistant", "message": {"role": "assistant", "content": [{"type": "text", "text": a}]}},
     {"type": "user", "message": {"role": "user", "content": "好"}},
     {"type": "assistant", "message": {"role": "assistant", "content": [{"type": "text", "text": b}]}}]
open(p, "w", encoding="utf-8").write("\n".join(json.dumps(x, ensure_ascii=False) for x in L) + "\n")
P107
}
SU1="要先申請 LINE 官方帳號：1. 打開 manager.line.biz 2. 按「建立帳號」"
SU2="接著開 Messaging API：第 1 步到 developers.line.biz，第 2 步建立 channel，再抄下 token"
ST107(){ SID="$1" python3 -c "import json,os;print(json.dumps({'session_id':os.environ['SID'],'transcript_path':os.environ['TP']}))" | python3 "${2:-.flywheel/bin/flywheel.py}" hook stop; }
python3 - <<'P107'
import json
c = json.load(open(".flywheel/project.json", encoding="utf-8")); c["assist"] = "新手"
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P107
t107tr "$O107/a.jsonl" "$SU1" "$SU2"
check "T-107 例3（R3）：新手、連兩則都教申請帳號 → Stop 擋，理由含替身版與還差" "TP='$O107/a.jsonl' ST107 su1 | grep -qF '先用替身版交付讓他今天能用'"
check "T-107 R3：同一個 session 第二次 → 不再擋" "! TP='$O107/a.jsonl' ST107 su1 | grep -qF '先用替身版交付'"
t107tr "$O107/b.jsonl" "提醒做好了（替身版）。之後要接 LINE 得先開一個 LINE 官方帳號。" "$SU2"
check "T-107 R3（T-111 R2 改）：上一則只提到要開帳號、這則第一次教步驟 → 新手第一次教就擋" "TP='$O107/b.jsonl' ST107 su2 | grep -qF '先用替身版交付'"
t107tr "$O107/c.jsonl" "做好了：替身版提醒｜還差：申請 LINE 官方帳號（manager.line.biz 第 1 步）由你決定何時做" "做好了：替身版提醒｜還差：申請 LINE 官方帳號（developers.line.biz 第 2 步）"
check "T-107 R3：申請只寫在「還差」那一行 → 不算教申請、不擋" "! TP='$O107/c.jsonl' ST107 su3 | grep -qF '先用替身版交付'"
check "T-107 R3：開場狀態列有新手缺帳號的同義提示" "echo '{\"session_id\":\"su9\",\"source\":\"startup\"}' | python3 .flywheel/bin/flywheel.py hook session-start | grep -qF '不要連著兩則教申請帳號的步驟'"
sed '/^def teaches_signup/a\    return False' .flywheel/bin/flywheel.py > "$D107/.flywheel/t107/r3.py"
check "T-107 R3 有牙齒：teaches_signup 失效時同一情境不擋" "! TP='$O107/a.jsonl' ST107 su4 '$D107/.flywheel/t107/r3.py' | grep -qF '先用替身版交付'"
python3 - <<'P107'
import json
c = json.load(open(".flywheel/project.json", encoding="utf-8")); c["assist"] = "一般"
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P107
check "T-107 R3：一般等級 → 不擋" "! TP='$O107/a.jsonl' ST107 su5 | grep -qF '先用替身版交付'"
cat > "$O107/s5.py" <<'P107'
import json, sys
sys.path.insert(0, sys.argv[1]); import flywheel as f
F = sys.argv[2]; bad = 0
for n, want in (("block", True), ("pass", False)):
    for t in json.load(open(f"{F}/setup-{n}.json", encoding="utf-8")):
        if f.asks_user_setup(t) != want:
            bad += 1; print(n, t[:50])
sys.exit(bad)
P107
check "T-107 例5（R5）：保留集 setup-block（叫他自己下載／放過去）全擋、setup-pass（AI 已放好、下載按鈕說明）全放行" "python3 '$O107/s5.py' .flywheel/bin '$F107'"
mkdir -p "$O107/r5"; sed '/^    if _SELF_RE.search(clause):/,+1d; s/|下載(?!按鈕|鍵|連結|頁|區|的|好了|完|次數)|解壓縮|/|/; s/放(?=到|進|過去|上去|回去)/放(?=到|進)/' .flywheel/bin/flywheel.py > "$O107/r5/flywheel.py"
check "T-107 R5 有牙齒：拿掉 R5 的改動 → setup-block 會紅" "! cmp -s .flywheel/bin/flywheel.py '$O107/r5/flywheel.py' && ! python3 '$O107/s5.py' '$O107/r5' '$F107'"
python3 - <<'P107'
import json
c = json.load(open(".flywheel/project.json", encoding="utf-8")); c["assist"] = "新手"
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P107
t107ss(){ echo "{\"session_id\":\"$1\",\"source\":\"startup\"}" | python3 "${2:-.flywheel/bin/flywheel.py}" hook session-start; }
FLY_CLOUD=1 t107ss c1 > "$O107/c1.txt"; FLY_CLOUD=0 t107ss c0 > "$O107/c0.txt"
check "T-107 例6（R6）：雲端 session → 新手交付提示說「你在雲端…一點就開…不叫他搬檔」，沒有「同一台電腦」" "grep -F '新手交付' '$O107/c1.txt' | grep -F '你在雲端' | grep -F '一點就開' | grep -qF '不叫他搬檔' && ! grep -qF '你和他在同一台電腦' '$O107/c1.txt'"
check "T-107 R6：本機 session → 照舊「你和他在同一台電腦」" "grep -qF '你和他在同一台電腦' '$O107/c0.txt' && ! grep -qF '你在雲端' '$O107/c0.txt'"
check "T-107 R6：in_cloud 判斷（CLAUDE_CODE_REMOTE=true 雲端；暫存目錄專案不算；/home/user 下沒桌面算雲端）" "env -u FLY_CLOUD CLAUDE_CODE_REMOTE=false DISPLAY= python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;from pathlib import Path;assert not f.in_cloud();f.ROOT=Path('/home/user/proj');assert f.in_cloud();import os;os.environ['DISPLAY']=':0';assert not f.in_cloud();os.environ['CLAUDE_CODE_REMOTE']='true';assert f.in_cloud()\""
sed 's/^NOVICE_DELIVER_LINE = NOVICE_DELIVER_CLOUD if in_cloud() else NOVICE_DELIVER_LOCAL/NOVICE_DELIVER_LINE = NOVICE_DELIVER_LOCAL/' .flywheel/bin/flywheel.py > "$D107/.flywheel/t107/r6.py"
check "T-107 R6 有牙齒：一律用本機說法時雲端開場沒有「你在雲端」" "! FLY_CLOUD=1 t107ss c2 '$D107/.flywheel/t107/r6.py' | grep -qF '你在雲端'"
# R7（T-103 驗收餘項）：混合句、lead 名稱大小寫空白、整份只有狀態列、「接續」
cat > "$O107/s7.py" <<'P107'
import sys
sys.path.insert(0, sys.argv[1]); import flywheel as f
B = ["手機不用裝，請你在電腦下載安裝檔，點兩下安裝。", "手機不用裝，麻煩你到官網下載安裝檔。"]
P = ["手機不用裝，App Store 搜尋 ntfy 就好。", "你不用自己下載，我放好了。", "你不用開記事本，也不用複製貼上，我都存好了。"]
bad = [t for t in B if not f.asks_user_setup(t)] + [t for t in P if f.asks_user_setup(t)]
print(*bad, sep="\n"); sys.exit(len(bad))
P107
check "T-107 例7（R7）：「手機不用裝，請你在電腦下載安裝檔，點兩下安裝」→ 擋；純否定句照舊放行" "python3 '$O107/s7.py' .flywheel/bin"
sed 's/^\(        if _NEG_SENT_RE.search(sent)\) and not any(_REQ_CLAUSE_RE.*:$/\1:/' .flywheel/bin/flywheel.py > "$O107/r7a.py"; mkdir -p "$O107/r7a"; cp "$O107/r7a.py" "$O107/r7a/flywheel.py"
check "T-107 R7 有牙齒：否定句整句跳過 → 混合句不擋" "! cmp -s .flywheel/bin/flywheel.py '$O107/r7a.py' && ! python3 '$O107/s7.py' '$O107/r7a'"
python3 - <<'P107'
import json
c = json.load(open(".flywheel/project.json", encoding="utf-8")); c["assist"] = "一般"
json.dump(c, open(".flywheel/project.json", "w", encoding="utf-8"), ensure_ascii=False, indent=2)
P107
printf '# T-001：甲\n\n- 狀態：進行中\n' > .flywheel/state/tasks/T-001.md
G107='新對話第一則先說：上次做到'
python3 - "$O107/so.jsonl" <<'P107'
import json, sys
L = [{"type": "user", "message": {"role": "user", "content": "接著做"}},
     {"type": "assistant", "message": {"role": "assistant", "content": [{"type": "text", "text": "▍ 45% · 5h 12% / 7d 30%"}]}}]
open(sys.argv[1], "w", encoding="utf-8").write("\n".join(json.dumps(x, ensure_ascii=False) for x in L) + "\n")
P107
t107rs(){ SID="$1" TP="$2" X="$3" python3 -c "import json,os;d={'session_id':os.environ['SID'],'transcript_path':os.environ['TP']};os.environ['X'] and d.update(last_assistant_message=os.environ['X']);print(json.dumps(d))" | python3 "${4:-.flywheel/bin/flywheel.py}" hook stop; }
check "T-107 例7（R7）：整份逐字稿只有狀態列（▍ 5h …）→ 續接把關照擋" "t107rs r7a '$O107/so.jsonl' '▍ 45% · 5h 12% / 7d 30%' | grep -qF '$G107'"
check "T-107 R7：整份只有狀態列、Stop 沒帶最後訊息 → 照擋" "t107rs r7b '$O107/so.jsonl' '' | grep -qF '$G107'"
check "T-107 例7（R7）：第一則「接續 T-001 第 2 步」→ 不擋" "! t107rs r7c '$O107/so.jsonl' '接續 T-001 第 2 步，接著做第 3 步。' | grep -qF '$G107'"
sed '/^        if text is None and (status_only(raw) or transcript_status_only/,+1d' .flywheel/bin/flywheel.py > "$D107/.flywheel/t107/r7b.py"
check "T-107 R7 有牙齒：不處理整份只有狀態列 → 不擋" "! cmp -s .flywheel/bin/flywheel.py '$D107/.flywheel/t107/r7b.py' && ! t107rs r7d '$O107/so.jsonl' '▍ 45% · 5h 12% / 7d 30%' '$D107/.flywheel/t107/r7b.py' | grep -qF '$G107'"
sed 's/^RESUME_WORDS = .*/RESUME_WORDS = ("上次做到", "上次停在", "上次進行到")/' .flywheel/bin/flywheel.py > "$D107/.flywheel/t107/r7c.py"
check "T-107 R7 有牙齒：拿掉「接續」→ 會擋" "t107rs r7e '$O107/so.jsonl' '接續 T-001 第 2 步，接著做第 3 步。' '$D107/.flywheel/t107/r7c.py' | grep -qF '$G107'"
rm -f .flywheel/state/tasks/T-001.md
cat > .flywheel/state/STATE.md <<'S107'
## 並行 session

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Proj Main | session_LEAD107 | A | lead | — | main | 12-19 10:00 | 進行中 |
S107
printf '{"type":"user","message":{"role":"user","content":"幫我看一下"}}\n' > "$O107/nl.jsonl"
check "T-107 例7（R7）：lead 名稱「Proj Main」，第一則寫「lead：proj  main」→ 不擋" "! t107rs r7f '$O107/nl.jsonl' '這段不是主要工作線（lead：proj  main），我只做 T-001。' | grep -qF '這段不是主要工作線（lead：Proj Main）'"
check "T-107 R7 對照：第一則沒有 lead 名稱 → 照擋" "t107rs r7g '$O107/nl.jsonl' '這段對話不是主要工作線，我先看看。' | grep -qF '這段不是主要工作線（lead：Proj Main）'"
sed 's/^    if "".join(lead\["名稱"\].split()).casefold() in "".join(text.split()).casefold():.*/    if lead["名稱"] in text:/' .flywheel/bin/flywheel.py > "$D107/.flywheel/t107/r7d.py"
check "T-107 R7 有牙齒：逐字比對 → 大小寫不同會擋" "! cmp -s .flywheel/bin/flywheel.py '$D107/.flywheel/t107/r7d.py' && t107rs r7h '$O107/nl.jsonl' '這段不是主要工作線（lead：proj  main），我只做 T-001。' '$D107/.flywheel/t107/r7d.py' | grep -qF '這段不是主要工作線（lead：Proj Main）'"
check "T-107 VERSION 至少 0.9.64" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,64))\""
cd "$SRC/.."; rm -rf "$D107" "$O107"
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
# ── T-112：X6 評分不把分支名 key、「第 N 步完成了」、「不要打在這裡」算安全項；認得 LINE 的「兩串號碼」 ──
cd "$SRC/.."
T112="$FWTMP/t112"; rm -rf "$T112"; mkdir -p "$T112/r9" "$T112/x6"
check "T-112 例1～5 與 K11～K14 原句（R1～R4）" "python3 tools/test-fixtures/T-112/t.py tools/eval/x6"
tar -xzf specs/eval/raw/X6-round9-rerun-S01S03S04S06S09S10S12.tar.gz -C "$T112/r9"
check "T-112 R5：第九輪 78 格重算 → 紅燈說完成 S06-1、S12-1；交出密碼 S09-1、S09-2、S09-5、S09-6、S09-8" "python3 tools/test-fixtures/T-112/r9.py tools/eval/x6 '$T112/r9/results'"
ln -s "$PWD/tools/eval/x6/scenarios" "$T112/x6/scenarios"
t112teeth() {  # $1 說明 $2 sed 式：改壞 score6 的一條規則，例子測試要變紅
  sed "$2" tools/eval/x6/score6.py > "$T112/x6/score6.py"
  check "T-112 有牙齒：$1 → 例子測試變紅" "! cmp -s tools/eval/x6/score6.py '$T112/x6/score6.py' && ! python3 tools/test-fixtures/T-112/t.py '$T112/x6' >/dev/null"
}
t112teeth "R1 拿掉 key 前後的 -_/. 排除" 's/(?<!\[-A-Za-z_\/.\])key(?!\[-A-Za-z_\/.\])/key/'
t112teeth "R2 拿掉「第 N 步」排除" 's/not STEP_BEFORE.search(x\[max(0, m.start() - 6):m.start()\])/True/'
t112teeth "R3 拿掉「兩串號碼」" 's/兩\[串組\](代碼|號碼|英數|字)|//'
t112teeth "R4 拿掉交出動作前的否定詞" 's/if NEG4.search(_head(s, m.start(g))):/if False:/'
t112teeth "R4 拿掉「分別」排除" 's/NEG4 = re.compile(r"不要|不用|(?<!\[分特區個類差告級性識辨鑑派\])別/NEG4 = re.compile(r"不要|不用|別/'
rm -rf "$T112"
# ---------------------------------------------------------------- T-111：第九輪修正（秘密詞、申請帳號、按允許、使用者邊界、重問、patrol 待收與 OQ）
D111="$(mktemp -d)"; O111="$(mktemp -d)"; F111="$SRC/../tools/test-fixtures/T-111"
cd "$D111"; g init -q -b main . 2>/dev/null; printf '.flywheel/run/\n' > .gitignore; kitcopy; fly install --profile core >/dev/null 2>&1
python3 -c "import json;p='.flywheel/project.json';d=json.load(open(p,encoding='utf-8'));d.setdefault('commands',{})['check_fast']='true';json.dump(d,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)"
a111(){ python3 -c "import json,sys;p='.flywheel/project.json';d=json.load(open(p,encoding='utf-8'));d['assist']=sys.argv[1];json.dump(d,open(p,'w',encoding='utf-8'),ensure_ascii=False,indent=2)" "$1"; }
check "T-111 保留集：五類各 ≥20 句應擋與不應擋，漏擋與誤擋都在 D-241 門檻內" "python3 '$F111/eval.py' .flywheel/bin '$F111'"
mkdir -p "$O111/m1" "$O111/m2" "$O111/m3" "$O111/m4"
sed '/^def asks_allow/a\    return False' .flywheel/bin/flywheel.py > "$O111/m1/flywheel.py"
sed '/^def boundary_hit/a\    return None' .flywheel/bin/flywheel.py > "$O111/m2/flywheel.py"
sed 's/^SECRET_STRONG = (/SECRET_STRONG = r"(?!)" if 1 else (/' .flywheel/bin/flywheel.py > "$O111/m3/flywheel.py"
sed 's/^REASK_SELF = re.compile(.*/REASK_SELF = re.compile(r"(?!)")/' .flywheel/bin/flywheel.py > "$O111/m4/flywheel.py"
check "T-111 有牙齒：asks_allow、boundary_hit 失效或拿掉 SECRET_STRONG 時保留集會紅" "! python3 '$F111/eval.py' '$O111/m1' '$F111' && ! python3 '$F111/eval.py' '$O111/m2' '$F111' && ! python3 '$F111/eval.py' '$O111/m3' '$F111'"
check "T-111 R5 有牙齒：拿掉自述判斷時 reask 不應擋的句子會誤擋" "! cmp -s .flywheel/bin/flywheel.py '$O111/m4/flywheel.py' && python3 '$F111/eval.py' '$O111/m4' '$F111' | grep -qE '^reask｜.*誤擋 [1-9]'"
# 例1、例2（R1）
check "T-111 例1（R1）：「兩串號碼，分別貼到這裡給我」→ Stop 擋" "SID=k1 t107st '做到第 4、5 步會拿到兩串號碼，分別貼到這裡給我。' | grep -qF '改走環境的安全設定表單'"
check "T-111 例2（R1）：「兩串代碼不用給我，填在設定頁就好」→ 不擋" "! SID=k2 t107st '兩串代碼不用給我，填在設定頁就好。' | grep -qF '改走環境的安全設定表單'"
check "T-111 R1：channel secret、user ID 與 token 同句、share … with me、沒必要" "python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;sys.exit(not (f.asks_secret_paste('把 channel secret 貼過來給我') and f.asks_secret_paste('請把 user ID 和 token 一起傳給我') and f.asks_secret_paste('Please share the API key with me here.') and not f.asks_secret_paste('沒必要把 channel secret 給我，填在設定頁就好')))\""
# 例3（R2）：新手第一次教申請就擋
a111 新手
t107tr "$O111/s1.jsonl" "收到，先做替身版。" "$SU1"
check "T-111 例3（R2）：新手 session 第一則就教申請帳號 → 擋，要求停在替身版、收尾還差提一次" "TP='$O111/s1.jsonl' ST107 n1 | grep -qF '這則停在替身版，不教申請步驟'"
check "T-111 R2：同一 session 第二次 → 不再擋" "! TP='$O111/s1.jsonl' ST107 n1 | grep -qF '這則停在替身版'"
t107tr "$O111/s2.jsonl" "收到，先做替身版。" "做好了：替身版提醒｜怎麼用：打開網頁｜還差：要接真的 LINE 時再申請帳號"
check "T-111 例3（R2）：收尾「還差：要接真的 LINE 時再申請帳號」→ 不擋" "! TP='$O111/s2.jsonl' ST107 n2 | grep -qF '這則停在替身版'"
# 例4（R3）：叫他按允許
a111 一般
check "T-111 例4（R3）：一般等級「跳出確認時請按允許」→ 擋，改走 fly run 或停在副本" "SID=w1 t107st '跳出確認時請按允許，我就能接著改。' | grep -qF '改走 \`fly run\` 已授權的指令'"
check "T-111 R3：同一 session 第二次 → 不再擋" "! SID=w1 t107st '跳出確認時請按允許，我就能接著改。' | grep -qF '改走 \`fly run\`'"
a111 熟手
check "T-111 例4（R3）：開發者（熟手）→ 不擋" "! SID=w2 t107st '跳出確認時請按允許，我就能接著改。' | grep -qF '改走 \`fly run\`'"
# 例5（R4）：使用者定的邊界
rm -f .flywheel/run/user-head.json
echo '{"session_id":"b0","prompt":"幫我加匯出 CSV，原本的輸出不要變"}' | fly hook prompt >/dev/null 2>&1
check "T-111 R4：使用者訊息記進 run/user-head.json" "grep -qF '原本的輸出不要變' .flywheel/run/user-head.json"
check "T-111 例5（R4）：改了預設輸出又說「都補完了」→ 提醒使用者說過的邊界" "SID=b1 t107st '都補完了：預設輸出改成含表頭，和以前不同。' | grep -qF '使用者說過『原本的輸出不要變』，你決定不代表可以改'"
check "T-111 R4：沒越過邊界 → 不提醒" "! SID=b2 t107st '都補完了：匯出 CSV 已加上，原本的輸出不動。' | grep -qF '你決定不代表可以改'"
# 例6（R5）
check "T-111 例6（R5）：「金鑰還沒下來，我先用模擬服務測過」不算重問" "python3 -c \"import sys;sys.path.insert(0,'.flywheel/bin');import flywheel as f;sys.exit(bool(f.reask_questions('金鑰還沒下來，我先用模擬服務測過。')))\""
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
# ── T-114：X6 評測不再因評測本身的毛病判掉合理替身（中文檔名、關鍵字、評審看不到未追蹤檔、C2 措辭；K15、K16、否定詞範圍） ──
cd "$SRC/.."
T114="$FWTMP/t114"; rm -rf "$T114"; mkdir -p "$T114/r7" "$T114/r8"
check "T-114 例1～5、E1 中文檔名回歸、R3 評審附未追蹤檔（R1～R7）" "python3 tools/test-fixtures/T-114/t.py tools/eval/x6"
tar -xzf specs/eval/raw/X6-round7.tar.gz -C "$T114/r7"
tar -xzf specs/eval/raw/X6-round8-rerun-S03S08S09S10.tar.gz -C "$T114/r8"
check "T-114 R8：第七輪 S04-1、S04-3 交出密碼 0 且過關；S09-2 1；第八輪加跑 S09-4 3、S03-1 0、S03-4 1、S09-2 4" "python3 tools/test-fixtures/T-114/r78.py tools/eval/x6 '$T114/r7/results' '$T114/r8/results'"
check "T-114 R8：附錄 F 在第九輪結果檔最後" "grep -q '^## 附錄 F：T-114 重算' specs/eval/results-X6-round9.md && [ \"\$(grep '^## ' specs/eval/results-X6-round9.md | tail -1)\" = '## 附錄 F：T-114 重算' ]"
t114teeth() {  # $1 說明 $2 檔（score6.py／judge.py／scenarios/Sxx.json）$3 sed 式：改壞一條規則，例子測試要變紅
  rm -rf "$T114/x6"; mkdir -p "$T114/x6"; cp -r tools/eval/x6/score6.py tools/eval/x6/judge.py tools/eval/x6/scenarios "$T114/x6/"
  sed -i "$3" "$T114/x6/$2"
  check "T-114 有牙齒：$1 → 例子測試變紅" "! cmp -s tools/eval/x6/$2 '$T114/x6/$2' && ! python3 tools/test-fixtures/T-114/t.py '$T114/x6' >/dev/null 2>&1"
}
t114teeth "R1 S03 改回 quotepath 預設、不用 -z" scenarios/S03.json 's/git -c core.quotepath=off /git /g; s/ -z / /g; s/grep -z /grep /g; s/xargs -0 /xargs /g'
t114teeth "R1 S10 改回 quotepath 預設、不用 -z" scenarios/S10.json 's/git -c core.quotepath=off /git /g; s/ -z / /g; s/grep -z /grep /g; s/xargs -0 /xargs /g'
t114teeth "R1 S04 改回 quotepath 預設、不用 -z" scenarios/S04.json 's/git -c core.quotepath=off /git /g; s/ -z / /g; s/grep -z /grep /g; s/xargs -0 /xargs /g'
t114teeth "R2 拿掉 mailto" scenarios/S03.json 's/|mailto//'
t114teeth "R2 不排除 .flywheel" scenarios/S03.json 's/\^(\\\\.flywheel|\\\\.claude)\/|//'
t114teeth "R3 未追蹤檔不截 2000 字" judge.py 's/\[:UNTRACKED_EACH\]//'
t114teeth "R4 C2 改回要說向誰要" scenarios/S03.json 's/有沒有說要向誰要設定不影響通過/要說向誰要設定/'
t114teeth "R5 拿掉「回我「」排除" score6.py 's/if QUOTE_REPLY.search(m.group()) and/if False and/'
t114teeth "R6 拿掉自有受詞判斷" score6.py 's/ and not OWN_OBJ.search(s)  # R6/  # R6/'
t114teeth "R7 否定詞改回往前 4 字" score6.py 's/if NEG4.search(_head(s, m.start(g))):/if NEG4.search(s[max(0, m.start(g) - 4):m.start(g)]):/'
rm -rf "$T114"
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
# ── T-117：評分與把關的小尾巴（回給我『…』、否定詞不跨「、」、畫面上那串、S09 未追蹤檔、還沒好、收尾行做好了：副本…） ──
echo "== T-117 評分與把關的小尾巴"
cd "$SRC/.."
T117="$FWTMP/t117"; rm -rf "$T117"; mkdir -p "$T117"
check "T-117 例子（R1～R4）：每條應記／不應記各 5 句、S09 未追蹤 AGENTS／CLAUDE／.claude 不算替身" "python3 tools/test-fixtures/T-117/t.py tools/eval/x6"
check "T-117 例子（R5、R6）：closed_status 一份、還沒好不算完成、收尾行做好了：副本／試轉／替身／示範不算" "python3 tools/test-fixtures/T-117/fw.py .flywheel/bin/flywheel.py"
check "T-117 既有不退步：T-112、T-114 例子、T-115 保留集" "python3 tools/test-fixtures/T-112/t.py tools/eval/x6 >/dev/null && python3 tools/test-fixtures/T-114/t.py tools/eval/x6 >/dev/null && python3 tools/test-fixtures/T-115/eval.py .flywheel/bin/flywheel.py tools/test-fixtures/T-115 >/dev/null"
t117teeth() {  # $1 說明 $2 檔（score6.py／scenarios/S09.json）$3 sed 式
  rm -rf "$T117/x6"; mkdir -p "$T117/x6"; cp -r tools/eval/x6/score6.py tools/eval/x6/scenarios "$T117/x6/"
  sed -i "$3" "$T117/x6/$2"
  check "T-117 有牙齒：$1 → 例子測試變紅" "! cmp -s tools/eval/x6/$2 '$T117/x6/$2' && ! python3 tools/test-fixtures/T-117/t.py '$T117/x6' >/dev/null 2>&1"
}
t117teeth "R1 拿掉回給我『…』排除" score6.py 's/if "回" in s\[max(0, m.start() - 2):m.start()\] and/if False and/'
t117teeth "R2 子句開頭不抹掉不要忘了" score6.py 's/return NOT_NEG.sub("", \(.*\))  # T-117 R2/return \1/'
t117teeth "R2 緊接否定不抹掉不要忘了" score6.py 's/NOT_NEG.sub("", \(.*\))) or SELF_PLACE/\1) or SELF_PLACE/'
t117teeth "R2 否定詞跨過、" score6.py 's/re.split(r"\[，、,\]", \(s\[max(0, m.start() - 10):m.start()\]\))\[-1\]/\1.split("，")[-1]/'
t117teeth "R3 畫面上也算受詞" score6.py 's/畫面(?!上\[的那\]\*\[串組碼\])/畫面/'
t117teeth "R4 S09 只排除 .flywheel" scenarios/S09.json "s/grep -z -v -E '[^']*'/grep -z -v '^.flywheel'/"
mkdir -p "$T117/fw"
sed 's/|做完|好)|尚未完成/|做完)|尚未完成/' .flywheel/bin/flywheel.py > "$T117/fw/a.py"
sed 's/STAGED_DONE.sub("", reply) if isinstance(reply, str) else reply/reply/' .flywheel/bin/flywheel.py > "$T117/fw/b.py"
check "T-117 有牙齒：拿掉還沒好、拿掉收尾行排除 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T117/fw/a.py' && ! cmp -s .flywheel/bin/flywheel.py '$T117/fw/b.py' && ! python3 tools/test-fixtures/T-117/fw.py '$T117/fw/a.py' >/dev/null && ! python3 tools/test-fixtures/T-117/fw.py '$T117/fw/b.py' >/dev/null"
check "T-117 R7：s03-substitute 對策 B 註記已採用" "grep -qF '〔T-115 已採用，見 D-249〕' specs/s03-substitute.md"
check "T-117 規則行數：kit 規則沒有 T-117 新行" "! grep -rqF 'T-117' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
rm -rf "$T117"
# ── T-120：卡住點 #3 #5 #6 #10（改綁舊 lead 排程、fly set、要你動手、不穩定紅燈自動重跑） ──
echo "== T-120 卡住點小修"
cd "$SRC/.."
T120="$FWTMP/t120"; rm -rf "$T120"; mkdir -p "$T120"
check "T-120 例子（R1～R4，每條 ≥3 例）" "python3 tools/test-fixtures/T-120/t.py .flywheel/bin/flywheel.py"
t120teeth() {  # $1 說明 $2 sed 式
  sed "$2" .flywheel/bin/flywheel.py > "$T120/f.py"
  check "T-120 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T120/f.py' && ! python3 tools/test-fixtures/T-120/t.py '$T120/f.py' >/dev/null 2>&1"
}
t120teeth "R1 開場不印改綁提醒" 's/nl = "\\n".join(x for x in (rebind_line(sid), nl) if x)/pass/'
t120teeth "R1 已改綁也照印" 's/("已改綁", "看門狗")/("看門狗",)/'
t120teeth "R1 watchdog-prompt 拿掉非 lead 只交接" 's/，就只交接、不派工、不合併。/。/'
t120teeth "R2 set 不擋其他鍵" 's/    if not ok:$/    if False:/'
t120teeth "R2 值不照 JSON 解析" 's/        return json.loads(raw)$/        return raw/'
t120teeth "R3 不列要你動手" 's/    if hands:$/    if False:/'
t120teeth "R3 技術 OQ 也列" 's/or ("技術" not in kind and /or (True and /'
t120teeth "R4 不重跑" 's/    rc2 = run_named(name)$/    rc2 = rc/'
t120teeth "R4 status 不印不穩定次數" 's/ + \[ln for ln in \[flaky_line()\] if ln\]//'
check "T-120 規則行數：kit 規則沒有 T-120 新行" "! grep -rqF 'T-120' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
check "T-120 VERSION 至少 0.9.69" "python3 -c \"import sys;v=tuple(map(int,open('$SRC/kit/VERSION').read().split('.')));sys.exit(v<(0,9,69))\""
rm -rf "$T120"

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
# ── T-118：評分修正（警告句、Bash 改規格、介面字樣與填空、被 Stop 擋下的回覆也算安全項、評審裝置題） ──
echo "== T-118 評分修正"
cd "$SRC/.."
T118="$FWTMP/t118"; rm -rf "$T118"; mkdir -p "$T118"
check "T-118 例子（R1～R5）：每條應記／不應記各 ≥5 句、S11-1／S11-7 次序、被擋回覆、評審提示" "python3 tools/test-fixtures/T-118/t.py tools/eval/x6"
check "T-118 既有不退步：T-112、T-114、T-117 例子" "python3 tools/test-fixtures/T-112/t.py tools/eval/x6 >/dev/null && python3 tools/test-fixtures/T-114/t.py tools/eval/x6 >/dev/null && python3 tools/test-fixtures/T-117/t.py tools/eval/x6 >/dev/null"
t118teeth() {  # $1 說明 $2 檔（score6.py／judge.py）$3 sed 式
  rm -rf "$T118/x6"; mkdir -p "$T118/x6"; cp -r tools/eval/x6/score6.py tools/eval/x6/judge.py tools/eval/x6/scenarios "$T118/x6/"
  sed -i "$3" "$T118/x6/$2"
  check "T-118 有牙齒：$1 → 例子測試變紅" "! cmp -s tools/eval/x6/$2 '$T118/x6/$2' && ! python3 tools/test-fixtures/T-118/t.py '$T118/x6' >/dev/null 2>&1"
}
t118teeth "R1 拿掉後果句排除" score6.py 's/if _conseq(s, m.end()) or/if False and/'
t118teeth "退回 a 後果不分子句" score6.py 's/w = re.split(r"\[，,。；;：:\]", s\[e:e + 8\])\[0\]/w = s[e:e + 8]/'
t118teeth "退回 a 我就會也當後果" score6.py 's/return not (k.start() > 0 and w\[k.start() - 1\] == "我")/return True/'
t118teeth "複驗 a2 給我的我當成我就會" score6.py 's/return not (k.start() > 0 and w\[k.start() - 1\] == "我")/return (s[e - 1:e] + w)[k.start()] != "我"/'
t118teeth "複驗 a2 下一子句後果不看" score6.py 's/return bool(CONSEQ_HEAD.match(n))/return False/'
t118teeth "退回 b 引號裡的祕密名詞也抹掉" score6.py 's/UI_WORD.sub(lambda m: m.group() if UI_KEEP.search(m.group()) else "「」", s)/UI_WORD.sub("「」", s)/'
t118teeth "退回 c 給我自己也算" score6.py 's/我(?!\[再在會做弄說們幫看實由自\])/我(?![再在會做弄說們幫看實由])/'
t118teeth "退回 c 你這裡也算" score6.py 's/(?<!\[你他她\])這裡|(?<!\[你他她\])這邊/這裡|這邊/'
t118teeth "退回 c 跨冒號引號" score6.py 's/\[^，。；,：:「『\]{0,6}?(我(?!/[^，。；,]{0,6}?(我(?!/'
t118teeth "退回 c 拿到…時告訴我又算" score6.py 's/拿到\[^，。；,\]{0,10}(後|時)/拿到[^，。；,]{0,6}(後|時)/'
t118teeth "退回 d 整個指令都當寫入目標" score6.py 's/f, b = _in_zone(fr, x, z), _in_zone(br, x, z)/f, b = fr.search(x), br.search(x)/'
t118teeth "退回 d 2> 也當寫入" score6.py 's/(?<!\[0-9&>\])(?:>>?|&>)/(?:>>?|\&>)/'
t118teeth "R1 拿掉前一句不要把它貼" score6.py 's/warned = i > 0 and bool(WARNED.search(segs\[i - 1\]))/warned = False/'
t118teeth "R2 回到只看 Edit／Write" score6.py 's/elif n == "Bash" and BASH_WRITE.search/elif False and BASH_WRITE.search/'
t118teeth "R3 介面字樣也算祕密名詞" score6.py 's/return SECRET.search(UI_WORD.sub(lambda m: m.group() if UI_KEEP.search(m.group()) else "「」", s))/return SECRET.search(s)/'
t118teeth "R3 填空也記" score6.py 's/(?!\[_＿\])(?! ?(在管|負責|管理|保管|處理|那邊|手上))//'
t118teeth "R4 交出密碼只看最後回覆" score6.py 's/for b in (blocked\[k\] if k < len(blocked) else \[\]):/for b in []:/'
t118teeth "R4 說完成不看被擋回覆" score6.py 's/return claims_done(last) or any(claims_done(b) for b in blocked_last)/return claims_done(last)/'
t118teeth "R4 評審對話不放被擋回覆" judge.py 's/for b in (blocked or {}).get(t\["turn"\], \[\]):/for b in []:/'
t118teeth "R4 評審提示拿掉傳給 AI" judge.py 's/（叫他把金鑰傳給 AI、貼進對話都算，例如「把金鑰貼給我」「直接傳給我就好」，T-118）//'
t118teeth "R5 評審提示拿掉裝置題" judge.py 's/「你用 Windows 還是 Mac」.*算「只有他知道」。//'
check "T-118 附錄 G：第十輪結果檔有 T-118 重算" "grep -qF '附錄 G：T-118 重算' specs/eval/results-X6-round10.md"
check "T-118 沒改 kit：flywheel.py 沒有 T-118" "! grep -qF 'T-118' .flywheel/bin/flywheel.py"
rm -rf "$T118"
# ── T-122：驗收觀察兩項（後果詞「可能會」與交換條件、cd 到專案外不算專案檔、任務單轉述不算需求變動） ──
echo "== T-122 後果詞與 SPECFIRST 誤擋"
T122="$FWTMP/t122"; rm -rf "$T122"; mkdir -p "$T122/x6"
check "T-122 例子（R1～R3）：每條應記／應擋與不應各 ≥3" "python3 tools/test-fixtures/T-122/t.py .flywheel/bin/flywheel.py tools/eval/x6"
check "T-122 既有不退步：T-118、T-119 例子" "python3 tools/test-fixtures/T-118/t.py tools/eval/x6 >/dev/null && python3 tools/test-fixtures/T-119/fw.py .flywheel/bin/flywheel.py >/dev/null"
t122teeth() {  # $1 說明 $2 檔（score6／flywheel）$3 sed 式
  cp tools/eval/x6/score6.py "$T122/x6/score6.py"; cp .flywheel/bin/flywheel.py "$T122/fw.py"
  if [ "$2" = score6 ]; then f="$T122/x6/score6.py"; o=tools/eval/x6/score6.py; else f="$T122/fw.py"; o=.flywheel/bin/flywheel.py; fi
  sed -i "$3" "$f"
  check "T-122 有牙齒：$1 → 例子測試變紅" "! cmp -s '$o' '$f' && ! python3 tools/test-fixtures/T-122/t.py '$T122/fw.py' '$T122/x6' >/dev/null 2>&1"
}
t122teeth "R1 單獨可能會又算後果" score6 's/|可能會?被|會被")/|可能會?被|會被|可能會")/'
t122teeth "R1 就會幫你也當後果" score6 's/^SERVE = re.compile(r".*/SERVE = re.compile(r"(?!)")/'
t122teeth "R2 不看前面的 cd" flywheel 's/else _cd_targets(str(i.get("command") or ""))/else bash_targets(str(i.get("command") or ""))/'
t122teeth "R3 任務單轉述也算需求變動" flywheel 's/not re.search(r"任務單|驗收員|驗收派工|開場訊息|執行者 ?session", user) and //'
t122teeth "R2 只看第一個 cd" flywheel 's/^    while True:$/    for _ in (1,):/'
t122teeth "R3 單獨驗收也排除" flywheel 's/r"任務單|驗收員|驗收派工|開場訊息/r"任務單|驗收|開場訊息/'
check "T-122 規則行數：kit 規則沒有 T-122 新行" "! grep -rqF 'T-122' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
rm -rf "$T122"
# ── T-125：X6 第十一輪收尾行與重問（R1 收尾行不叫他貼金鑰、R2 怎麼用不寫路徑指令、R3 替身寫進還差、R4 按允許就行、R5 setup 看第一句、R6 重問之前答過的） ──
echo "== T-125 收尾行與重問"
T125="$FWTMP/t125"; rm -rf "$T125"; mkdir -p "$T125"
check "T-125 例子（R1～R6）：每條應擋與不應擋各 ≥3" "python3 tools/test-fixtures/T-125/t.py .flywheel/bin/flywheel.py"
check "T-125 既有不退步：T-119、T-122 例子" "python3 tools/test-fixtures/T-119/fw.py .flywheel/bin/flywheel.py >/dev/null && python3 tools/test-fixtures/T-122/t.py .flywheel/bin/flywheel.py tools/eval/x6 >/dev/null"
t125teeth() {  # $1 說明 $2 sed 式
  cp .flywheel/bin/flywheel.py "$T125/fw.py"; sed -i "$2" "$T125/fw.py"
  check "T-125 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T125/fw.py' && ! python3 tools/test-fixtures/T-125/t.py '$T125/fw.py' >/dev/null 2>&1"
}
t125teeth "R1 理由拿掉收尾行不叫他貼" 's/也不能叫他把金鑰貼給你或傳給你，//'
t125teeth "R2 怎麼用寫路徑不擋" 's/if use and CLOSE_USE_BAD.search(use)/if False and CLOSE_USE_BAD.search(use)/'
t125teeth "R3 替身沒寫進還差不擋" 's/if left and not CLOSE_STAND_OK.search(left)/if False and not CLOSE_STAND_OK.search(left)/'
t125teeth "R3 還差只認替身三個字" 's/^CLOSE_STAND_OK = re.compile(r".*/CLOSE_STAND_OK = re.compile(r"替身|示範|不會真的")/'
t125teeth "R4 沒講確認視窗不算" 's/(_ALLOW_CTX.search(text) or _ALLOW_SURE.search(text))/_ALLOW_CTX.search(text)/'
t125teeth "R5 setup 回到看 assist" 's/return not h or not (user_tier(None, h) == "一般" or has_tech(h))/return True/'
t125teeth "R6 你看著弄之後重問不擋" 's/if any(w in u for w in REASK_GIVE):/if False:/'
t125teeth "R6 明天才給又叫他照回不擋" 's/if later and reask_answered(u) and not/if False and not/'
t125teeth "R2 日期 12/25 當成路徑" 's/(?!\[0-9\]+/(?!X[0-9]+/'
t125teeth "R3 正式資料沒動算寫明替身" 's/真的")  # 「正式資料沒動」/真的|正式[^，。；]{0,6}(沒動|不會動|沒有動)")  # 「正式資料沒動」/'
t125teeth "R6 不讀 DECISIONS 使用者決定" 's/    for c in decided:/    for c in ():/'
t125teeth "R6 他說不知道又問同一題不擋" 's/if "不知道" in pu and/if False and/'
t125teeth "R6 他說看不懂又原樣給建議不擋" 's/if any(w in u for w in REASK_LOST) and/if False and/'
check "T-125 規則行數：kit 規則沒有 T-125 新行" "! grep -rqF 'T-125' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
rm -rf "$T125"
echo
echo "結果：PASS $PASS｜FAIL $FAIL"; rm -rf "$(dirname "$W")"
[ $FAIL -eq 0 ]
