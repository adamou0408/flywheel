# T-128：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-128
# 共用：check／ok／bad／fly／g、SRC、W、FWTMP；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# ── T-128：refine R1 刪 skill 裡重述 hook／agents-block 的句子；補「缺環境先造替身」 ──
echo "== T-128 refine R1"
check "T-128 R4：agents-block 有「缺環境先造替身（mock）做到可驗收，替身版要標明」" "grep -qF '缺環境（金鑰、服務、裝置）先造替身（mock）做到可驗收，替身版要標明' .flywheel/kit/agents-block.md"
check "T-128 R4：AGENTS.md 已同步同一行" "grep -qF '缺環境（金鑰、服務、裝置）先造替身（mock）做到可驗收，替身版要標明' AGENTS.md"
check "T-128 R5：kit 規則總行數 ≤987" "[ \$(cat .flywheel/kit/skills/*/SKILL.md .flywheel/kit/agents-block.md | wc -l) -le 987 ]"
check "T-128 R3：agents-block 仍有 D-222 收尾行原句" "grep -qF '做好了：<他看得到的結果>｜怎麼用：<他要做的動作或怎麼打開>｜還差：<沒做完的、要他做的一步>' .flywheel/kit/agents-block.md"
check "T-128 R3：agents-block 仍有每次最多問 3 個問題" "grep -qF '每次最多問 3 個問題' .flywheel/kit/agents-block.md"
check "T-128 R1：refine 步驟二改成比對 hook，只算對所有等級有效的" "grep -qF '## 步驟二：比對 hook' .flywheel/kit/skills/refine/SKILL.md && grep -qF '只管新手的（如 \`signup_block\`）不算' .flywheel/kit/skills/refine/SKILL.md"
