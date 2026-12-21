# STATE
> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-21 12:30 雲端（使用者說收工。main＝kit 0.9.81，全量 PASS 1840｜FAIL 0，可上線；X6 第十三輪 9/12 未達標（D-283）；T-140、T-141 暫停在各自分支）
- 本輪目標（D-143）：各種情境下使用者只定方向與邊界，AI 穩定完成開發；缺環境就造替身（mock）讓飛輪照轉

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| H-001～H-010、評測 E/X、X1～X4 | lead | main | 已完成到各自的檢查點（細節見各假設卡、`specs/eval/results-*.md`） | 多數在等本機實測或上線資料；見下一步 0～2 |

## 並行 session

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| flywheel main | session_01W8bP5KQfcH6JzUy8q6aqFi | A | lead | — | claude/clever-hamilton-gvmzti | 12-12 16:34 | 進行中 |
| flywheel T-140 評分修正 13 | session_01W8bP5KzxcAwDF9nSB2boMY | T-140 執行者 | claude/T-140-score13 | 暫停（收工） |
| flywheel T-141 新手帶申請 | session_01W8bP5LY8M6CBjAAJB6rYfQ | T-141 執行者 | claude/T-141-novicestep | 暫停（收工） |
| flywheel 看門狗 | trig_01PVhaK3DFFkn7SPuCsD5Kkj | A | 看門狗 | — | — | 12-20 12:44 | 已停用（收工 12-21；要恢復用 update_trigger enabled=true） |

## 下一步（依序）

0. 本機實測（2026-12-13 做了一半，見 INBOX 同日三項）：hook 用 python3 在 Windows 可跑 ✓；練習 7 已寫入；auto mode 下改設定沒跳確認、prompts.log 沒產生 → H-002 指標要重想；worktree 裡 fly 誤報 hook 沒跑（$CLAUDE_PROJECT_DIR 指向主 checkout）。還沒測：H-001 PreCompact、非 auto mode 的確認框。adam 想把本機 repo 從 D:\flywheel\repo 搬到 D:\flywheel（還沒搬）
1. H-001／H-002：確認 PreCompact hook 的輸出是否真的進入壓縮摘要（未實測）；F-015 待實測資料；H-002 上線前：在真實 Claude Code 確認 PermissionRequest hook 不擋確認、改 `.claude/settings.json` 會跳確認；之後補 T-009 驗收提醒的小修正（選項表加編號、retro／build-loop 讀 `autonomy`）

## 換線待接：T-140（分支 f25c2a4：R1～R7 做完、全量 1865/0、第十三輪重算 10/12；第一步跑 eval-x6-selftest 再派驗收）、T-141（分支 c9aa94e：R1～R4 做完 kit 0.9.82、全量 1863/0；第一步 selftest 後跑 S03 S09 S10 與守門）｜巡檢 trig_01AZjf3BPmxpQKU7C1AdXspb 也已停用｜等使用者：驗收是否改一般模型（建議：不改 kit 規則的驗收改一般模型）

## 注意

- 工作方式 D-042：adam 只定方向；B／C 自己定並列清單事後給他推翻；驗收通過自動合併 main
- 改 kit 後一律 `fly gen` 重建 BOOTSTRAP.md 與 SHA256SUMS，再 `fly check`
- 安裝時用了 `--no-perms`（D-003）；權限要放寬由使用者自己加
