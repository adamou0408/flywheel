# T-131：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-131
# 共用：check／ok／bad／fly／g、SRC、W、FWTMP、kitcopy；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# ── T-131：refine R2 合併 oq＋inbox-triage、handoff＋switch ──
echo "== T-131 refine R2"
T131H=.flywheel/kit/skills/handoff/SKILL.md; T131O=.flywheel/kit/skills/oq/SKILL.md; T131K=.flywheel/kit
t131sec(){ sed -n "/^## $2/,/^## /p" "$1"; }  # 取某一節（到下一個二級標題為止）
check "T-131 R1：kit 沒有 switch、inbox-triage 兩個 skill 目錄，共 15 個 skill" "[ ! -e $T131K/skills/switch ] && [ ! -e $T131K/skills/inbox-triage ] && [ \$(ls -d $T131K/skills/*/ | wc -l) -eq 15 ]"
check "T-131 R1：handoff 原六步與自我檢查都在" "[ \$(t131sec $T131H 步驟 | grep -cE '^[1-6]\. ') -eq 6 ] && grep -qx '## 自我檢查' $T131H && grep -qx '## 何時執行' $T131H"
check "T-131 R1：handoff「換線」有原 switch 七步（收尾、交接、STATE、開新對話、填 ID、舊對話改名、告訴使用者）" "( [ \$(t131sec $T131H 換線 | grep -cE '^[1-7]\. ') -eq 7 ] && for k in '**交接**' 'create_session' 'set_session_title' '換線待接' '舊對話 ID' '在「下一步」之前一句'; do t131sec $T131H 換線 | grep -qF \"\$k\" || exit 1; done )"
check "T-131 R1：handoff「換線」第 2 步指向本檔的步驟 1～5，不再指向別的 skill" "t131sec $T131H 換線 | grep -E '^2\. ' | grep -qF '照上面「步驟」1～5' && ! grep -qF '照 \`handoff\` skill' $T131H"
check "T-131 R1：handoff「新對話接手時」五步、「不要做」、「規則來源」各節都在" "[ \$(t131sec $T131H 新對話接手時 | grep -cE '^[1-5]\. ') -eq 5 ] && t131sec $T131H 不要做 | grep -qF '舊對話不要封存自己' && t131sec $T131H 規則來源 | grep -qF 'H-001 R1～R4' && t131sec $T131H 規則來源 | grep -qF 'D-033'"
check "T-131 R1：handoff description 同時含交接與換線兩種時機" "sed -n 3p $T131H | grep -F '使用者說要離開時使用' | grep -F '要換線時也用' | grep -qF 'budget.switch_after_compacts'"
check "T-131 R1：oq 原有各節都在（新增、問使用者、回答、逾期、回報）" "( for k in 'fly decisions' 'STANDIN: OQ-xxx' 'assumed' 'fly pending'; do grep -qF \"\$k\" $T131O || exit 1; done )"
check "T-131 R1：oq「新想法、新需求（INBOX）」有先記原話、分類表七列、五條規則" "t131sec $T131O 新想法 | grep -qF '**先記原話**' && t131sec $T131O 新想法 | grep -qF '**分類**' && [ \$(t131sec $T131O 新想法 | grep -cE '^\\| ') -eq 9 ] && [ \$(t131sec $T131O 新想法 | grep -cE '^- ') -eq 5 ]"
check "T-131 R1：oq 分類表七種去向都在（新目的、補充規則、修改、問題、決定、解法、無關）" "( for k in '一個新的目的或想要的結果' '併入該假設卡的「規則與例子」' '走 \`change-triage\`' '\`OQ.md\`（照上面「新增」）' '\`DECISIONS.md\`' '追問目的一次' '→ 暫不處理' '這是為了讓誰可以做到什麼？' '換個問法'; do t131sec $T131O 新想法 | grep -qF \"\$k\" || exit 1; done )"
check "T-131 R1：oq description 同時含待確認問題與新想法兩種時機" "sed -n 3p $T131O | grep -F '待回覆' | grep -qF '使用者丟出新想法、新需求、順口提到的事'"
check "T-131 R2：kit、bin、AGENTS.md、CLAUDE.md 沒有舊 skill 名（inbox-triage、fly-switch）" "! grep -rnE --exclude-dir=__pycache__ 'inbox-triage|fly-switch' $T131K .flywheel/bin AGENTS.md CLAUDE.md"
check "T-131 R2：剩下的 switch 字樣只有 git 指令、規格檔名、設定鍵與回傳值" "! grep -rnE --exclude-dir=__pycache__ 'switch／|／switch|\\bswitch\\b' $T131K .flywheel/bin AGENTS.md CLAUDE.md | grep -vE 'git switch|\`commit\`、\`switch\`|compact-switch|H-001-switch\\.md|return \"switch\"|continue／save／switch'"
check "T-131 R2：Skill 索引表列到的 skill 在 kit 都存在（agents-block 與 AGENTS.md）" "( for f in $T131K/agents-block.md AGENTS.md; do for s in \$(sed -n '/^\\*\\*Skill 索引\\*\\*/,\$p' \$f | grep -E '^\\| ' | sed -n '3,\$p' | awk -F'|' '{print \$3}' | tr '／；「」' '    ' | grep -oE '[a-z][a-z-]+'); do [ -f $T131K/skills/\$s/SKILL.md ] || exit 1; done; done )"
check "T-131 R2：索引表換線列指到 handoff「換線」，新想法列指到 oq；AGENTS.md 同步" "( for f in $T131K/agents-block.md AGENTS.md; do grep -qxF '| session 開始／結束；要換線（你說或 hook 提醒） | resume／handoff；handoff「換線」 |' \$f && grep -qxF '| 新想法、新需求；待確認問題 | oq |' \$f || exit 1; done )"
check "T-131 R2：hook 與工具裡提到的 fly-<名稱> 在 kit 都有對應 skill" "( for s in \$(grep -oE 'fly-[a-z]+(-[a-z]+)*' .flywheel/bin/flywheel.py | sort -u | sed 's/^fly-//'); do case \$s in oq|handoff|resume|brief|onboard|adopt|verify|retro|refine|teach|switch|inbox-triage) [ -f $T131K/skills/\$s/SKILL.md ] || exit 1;; esac; done )"
check "T-131 R2：agent 定義裡列的 skill 在 kit 都存在" "( for s in \$(sed -n '/^skills:/,/^[a-z]*:/p' $T131K/agents/*.md | grep -E '^  - ' | sed 's/^  - //'); do [ -f $T131K/skills/\$s/SKILL.md ] || exit 1; done )"
check "T-131 R2：skill 與文件裡用反引號引用的 skill 名都存在（resume、adopt、INBOX 範本指到合併後的節）" "grep -qF '照 \`handoff\` skill 的「新對話接手時」做' $T131K/skills/resume/SKILL.md && grep -qF '\`oq\` 的「新想法、新需求（INBOX）」' $T131K/skills/adopt/SKILL.md && grep -qF '\`oq\` 的「新想法、新需求（INBOX）」' $T131K/templates/INBOX.md"
check "T-131 R2：CORE 六個 skill 都存在" "python3 -c \"import re,os;s=open('.flywheel/bin/flywheel.py',encoding='utf-8').read();c=re.search(r'^CORE = \\[(.*)\\]',s,re.M).group(1);n=re.findall(r'\\\"([a-z-]+)\\\"',c);assert len(n)==6 and all(os.path.isfile('.flywheel/kit/skills/%s/SKILL.md'%x) for x in n),n\""
check "T-131 R3：任務單範本 <repo> 取法指向 handoff「換線」第 4 步，那一步確實在講 <repo> 取法" "grep -qF '<repo> 取法同 handoff「換線」第 4 步' $T131K/templates/tasks/_TEMPLATE.md && t131sec $T131H 換線 | grep -E '^4\. ' | grep -qF '<repo>' && grep -qF '取法同 \`handoff\`「換線」第 4 步' $T131K/skills/resume/SKILL.md"
check "T-131 R5：kit 規則總行數 ≤987（合併前 994）、agents-block ≤60 行（合併前 60；T-135 +1）" "[ \$(cat $T131K/skills/*/SKILL.md $T131K/agents-block.md | wc -l) -le 987 ] && [ \$(wc -l < $T131K/agents-block.md) -le 60 ]"
check "T-131：BOOTSTRAP.md 與 SHA256SUMS 已重建（15 個 skill、沒有舊檔）" "grep -qF '15 個 skill' BOOTSTRAP.md && ! grep -qE 'skills/(switch|inbox-triage)/' BOOTSTRAP.md $T131K/SHA256SUMS"
# R4：真實 0.9.76 舊專案（git archive 取 81c2ac9 的舊 kit 與工具）→ 舊版 bootstrap、install → 新版 bootstrap＋sync
# 淺層 clone 抓不到 81c2ac9 時前置會紅：先 git fetch --unshallow（同「5 不變式 9」）
T131OLD="$FWTMP/t131_oldkit"; rm -rf "$T131OLD"; mkdir -p "$T131OLD"
git -C "$SRC/.." archive 81c2ac9 .flywheel/kit .flywheel/bin .flywheel/README.md .flywheel/local/skills/README.md 2>/dev/null | tar -x -C "$T131OLD" 2>/dev/null
check "T-131 R4 前置：取得 0.9.76 的舊 kit（有 switch、inbox-triage 兩個 skill；淺層 clone 先 git fetch --unshallow）" "[ \"\$(cat '$T131OLD/.flywheel/kit/VERSION' 2>/dev/null)\" = 0.9.76 ] && [ -f '$T131OLD/.flywheel/kit/skills/switch/SKILL.md' ] && [ -f '$T131OLD/.flywheel/kit/skills/inbox-triage/SKILL.md' ]"
t131old(){ rm -rf "$W"; mkdir -p "$W"; cd "$W"; python3 "$T131OLD/.flywheel/bin/flywheel.py" bootstrap . > "$FWTMP/t131_old_$1.txt" 2>&1; fly install --target claude --profile "$1" >> "$FWTMP/t131_old_$1.txt" 2>&1; }  # 用舊版工具裝出舊專案
T131STALE='inbox-triage|fly-switch|switch／|／switch|\bswitch\b'  # 舊名（同 R2 的 grep）
for T131P in full:17:15 core:8:6; do
  T131N0=${T131P#*:}; T131N1=${T131N0#*:}; T131N0=${T131N0%:*}; T131P=${T131P%%:*}
  t131old $T131P
  check "T-131 R4 前置（$T131P）：0.9.76 裝好後有 $T131N0 個 skill 投影，含 fly-switch、fly-inbox-triage，manifest 有列" "[ \$(ls -d .claude/skills/fly-* | wc -l) -eq $T131N0 ] && [ -f .claude/skills/fly-switch/SKILL.md ] && [ -f .claude/skills/fly-inbox-triage/SKILL.md ] && grep -q 'fly-switch/SKILL.md' .flywheel/manifest.json && grep -q 'fly-inbox-triage/SKILL.md' .flywheel/manifest.json"
  python3 "$SRC/bin/flywheel.py" bootstrap . > $FWTMP/t131_bs.txt 2>&1; T131RC=$?
  check "T-131 R4（$T131P）：bootstrap 升級取代整個 kit，舊 skill 目錄不留" "[ $T131RC -eq 0 ] && grep -q '已升級.*0.9.76' $FWTMP/t131_bs.txt && [ ! -e .flywheel/kit/skills/switch ] && [ ! -e .flywheel/kit/skills/inbox-triage ]"
  fly sync > $FWTMP/t131_sync.txt 2>&1; T131RC=$?
  check "T-131 R4（$T131P）：sync 移除 fly-switch、fly-inbox-triage 投影與空目錄，manifest 不再列，剩 $T131N1 個 skill" "[ $T131RC -eq 0 ] && grep -q '移除.*fly-switch/SKILL.md' $FWTMP/t131_sync.txt && grep -q '移除.*fly-inbox-triage/SKILL.md' $FWTMP/t131_sync.txt && [ ! -e .claude/skills/fly-switch ] && [ ! -e .claude/skills/fly-inbox-triage ] && ! grep -qE 'fly-switch|fly-inbox-triage' .flywheel/manifest.json && [ \$(ls -d .claude/skills/fly-* | wc -l) -eq $T131N1 ]"
  check "T-131 R4（$T131P）：升級後投影與規則檔（.claude、AGENTS.md、CLAUDE.md）沒有舊名，只剩規格檔名" "! grep -rnE '$T131STALE' .claude AGENTS.md CLAUDE.md | grep -vE 'H-001-switch\\.md'"
  check "T-131 R4（$T131P）：升級後狀態檔的舊名只剩已知要手改的三處（範本兩行、INBOX 說明一行）；project.json、manifest、local 沒有" "[ \"\$(grep -rnE '$T131STALE' .flywheel/state .flywheel/local .flywheel/project.json .flywheel/manifest.json | cut -d: -f1,2 | sort | tr '\\n' ' ')\" = '.flywheel/state/INBOX.md:4 .flywheel/state/tasks/_TEMPLATE.md:42 .flywheel/state/tasks/_TEMPLATE.md:47 ' ]"
  check "T-131 R4（$T131P）：照 install.md 對照新範本改掉這三處後，整個專案（kit 以外）沒有舊名" "( cp .flywheel/kit/templates/tasks/_TEMPLATE.md .flywheel/state/tasks/_TEMPLATE.md && sed -n 4p .flywheel/kit/templates/INBOX.md > $FWTMP/t131_l4.txt && awk -v f=$FWTMP/t131_l4.txt 'NR==4{getline l < f; print l; next}{print}' .flywheel/state/INBOX.md > $FWTMP/t131_inbox.txt && cp $FWTMP/t131_inbox.txt .flywheel/state/INBOX.md && ! grep -rnE '$T131STALE' .flywheel/state .flywheel/local .flywheel/project.json .flywheel/manifest.json .claude AGENTS.md CLAUDE.md | grep -vE 'H-001-switch\\.md' )"
done
t131old full; python3 "$SRC/bin/flywheel.py" bootstrap . > /dev/null 2>&1; fly sync > /dev/null 2>&1
check "T-131 R4（full）：升級後投影裡引用的 fly-<名稱> skill 都有檔案（analyst 的 skills 清單、合併後的兩節）" "( for s in \$(sed -n '/^skills:/,/^[a-z]*:/p' .claude/agents/*.md | grep -E '^  - ' | sed 's/^  - //'); do [ -f .claude/skills/\$s/SKILL.md ] || exit 1; done; grep -qx '## 換線' .claude/skills/fly-handoff/SKILL.md && grep -q '^## 新想法、新需求' .claude/skills/fly-oq/SKILL.md )"
check "T-131 R4：升級後 doctor 說 kit 檔案完整，hook 提示指到存在的 fly-handoff" "fly doctor | grep -q 'kit 檔案完整' && echo '{}' | fly hook pre-compact | grep -qF 'fly-handoff「換線」'"
check "T-131 R4：install.md「升級」段寫明從 0.9.76 以前升上來要手改的三處與對照的新範本；full 列寫 15 個 skill" "sed -n '/^## 升級/,/^## 卸載/p' '$SRC/kit/docs/install.md' | grep -F '從 0.9.76 以前升上來' | grep -F '.flywheel/state/tasks/_TEMPLATE.md' | grep -F '.flywheel/state/INBOX.md' | grep -F '.flywheel/kit/templates/tasks/_TEMPLATE.md' | grep -qF '.flywheel/kit/templates/INBOX.md' && grep -qF '全部 15 個 skill' '$SRC/kit/docs/install.md'"
# R4：使用者改過的舊投影不刪（既有行為），sync 明說保留
t131old full; echo '我自己加的一行' >> .claude/skills/fly-switch/SKILL.md
python3 "$SRC/bin/flywheel.py" bootstrap . > /dev/null 2>&1; fly sync > $FWTMP/t131_keep.txt 2>&1
check "T-131 R4：改過的舊投影保留並明說「被改過，未移除」，kit 裡的舊 skill 目錄照樣不留" "grep -q '保留.*fly-switch/SKILL.md 被改過，未移除' $FWTMP/t131_keep.txt && grep -q '我自己加的一行' .claude/skills/fly-switch/SKILL.md && [ ! -e .flywheel/kit/skills/switch ] && fly sync | grep -q '保留.*fly-switch/SKILL.md 被改過，未移除'"
cd "$SRC/.."
