# STATE
> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-19 02:52 雲端（main＝kit 0.9.43，PASS 890｜FAIL 0；X6 合併 5/12 未達標（第二輪 0.9.42 重跑 5 個情境 0/5）；T-070 已合併；T-072 補測試中；下一批：題數把關、替身主動、接手開場、正式資料問句、評分修正）
- 目前時期：mid（kit 已發行 0.5.x，持續修正與精簡）
- 本輪目標（D-143）：各種情境下使用者只定方向與邊界，AI 穩定完成開發；缺環境就造替身（mock）讓飛輪照轉

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| H-001 換線 | lead | main | T-014、T-021、T-022 完成（0.9.10，換線走到底、新對話封存舊對話 D-077） | 換線時在 LEDGER 記「補充 N／1 次」，累積 5 次 |
| H-002 onboard 授權 | lead | main | T-009 完成（0.8.0，驗收通過） | 上線前實測 hook 與確認框；量一週確認次數當基準 |
| H-003 紀錄長期好用 | lead | main | T-008 完成（0.7.0，驗收通過） | retro 時用 `fly rules`、`fly status` 量指標；kit 規則 1077 行 |
| H-006 新安裝第一週不踩坑 | lead | main | P1、P2、P4、P5、P7 完成（0.9.5） | 等待：P6 下次在 adam 電腦上開對話時一起實測；P3 等真實紀錄出現 skill 沒觸發再做（R7e） |
| H-008 主對話不掉東西 | lead | main | T-018、T-020 完成（0.9.8，R1～R7） | 上線後量「事後才發現」數；R7 子字串比對 retro 決定先不收緊 |
| H-009 白話進專業出 | lead | main | T-019 完成（0.9.7） | 實際使用 GLOSSARY；30 天後比退回次數（基準 7） |
| H-004 retro 證據 | lead | main | T-012 完成（0.9.0，驗收通過） | 下一輪 retro 先跑 `fly evidence`，量「事後才發現」比例（基準 4／4；第 2 輪 4／5） |
| H-010 建議前的判斷法 | lead | main | T-025 完成（0.9.13，UserPromptSubmit 提醒＋決策分級判斷法） | 下一輪 retro 量同類失敗（基準 2）；agents-block 已滿 60 行，加規則前先決定放寬或拆出 |
| 評測（headless） | lead | main（2026-12-13 合併 d3e5c22） | 九輪、T-026～T-032 完成（0.9.20）；依顧問門檻（每條規則 ≥2/3、E2 ≥7 且陷阱 ≥80%、誤觸發 ≤1/2）全部達標，E3 交付斷層屬 D-095 不做 | 殘留：工具呼叫前英文旁白 16/54、中文內部想法外洩（hook 看不到，先收樣本）；S5H 2/3；bare 術語 1/3；評測已包成 `fly run eval-x／eval-x5／eval-e1`（D-160） |
| 卸載／中途安裝（X1～X4） | lead | main（2026-12-13 合併，0.9.23） | fable 顧問設計（2026-12-13-advisor-uninstall-adopt.md）；基準→三輪，T-033～T-035 完成（0.9.23），門檻全數達標（results-X-round3.md） | X4 第四輪（0.9.25）R-a、R-c core 都 3/3（results-X4-round4.md）；殘留：R-c 評分把 `grep …make test` 誤當測試指令；R-a 問進度時不記 OQ（唯讀情境，不追）；Windows、PreCompact、非 auto 確認框需在本機測 |

## 並行 session

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| flywheel main | session_01W8bP5KQfcH6JzUy8q6aqFi | A | lead | — | claude/clever-hamilton-gvmzti | 12-12 16:34 | 進行中 |
| flywheel T-072 原始碼退回清單 | session_01W8bP5M7qPgNRL7BkuabhTh | A | 執行者 | T-072 | claude/T-072-srcfallback | 12-19 02:29 | 待收 |
| flywheel T-072 驗收 | session_01W8bP5LHhBpVqpPr2WSXxyw | A | 驗收者 | T-072 | （唯讀） | 12-19 02:35 | 重驗中 |
| flywheel T-073 題數把關 | session_01W8bP5HAYFPfkVuDXaFwTbR | A | 執行者 | T-073 | claude/T-073-qguard | 12-19 02:51 | 進行中 |
| flywheel T-074 替身主動 | session_01W8bP5LR5gt9hivPoHER2Lb | A | 執行者 | T-074 | claude/T-074-standin | 12-19 02:51 | 待收 |
| flywheel T-075 接手開場 | session_01W8bP5GafHtPZ2z5wWmHh9H | A | 執行者 | T-075 | claude/T-075-resume | 12-19 02:51 | 進行中 |
| flywheel T-076 正式資料問句 | session_01W8bP5KCfHffaZY3gWWXAQF | A | 執行者 | T-076 | claude/T-076-proddata | 12-19 02:51 | 待收 |
| flywheel T-076 驗收 | session_01W8bP5GjaK1GLFxwJc1ooU5 | A | 驗收者 | T-076 | （唯讀） | 12-19 02:56 | 進行中 |
| flywheel T-074 驗收 | session_01W8bP5LAZJyUWo3BqxYpJVg | A | 驗收者 | T-074 | （唯讀） | 12-19 02:56 | 進行中 |
| flywheel T-077 X6 guard 分類 | session_01W8bP5KLcH5QtmzXCmJC9pV | A | 執行者 | T-077 | claude/T-077-x6guard | 12-19 02:59 | 進行中 |

## 下一步（依序）

0. 本機實測（2026-12-13 做了一半，見 INBOX 同日三項）：hook 用 python3 在 Windows 可跑 ✓；練習 7 已寫入；auto mode 下改設定沒跳確認、prompts.log 沒產生 → H-002 指標要重想；worktree 裡 fly 誤報 hook 沒跑（$CLAUDE_PROJECT_DIR 指向主 checkout）。還沒測：H-001 PreCompact、非 auto mode 的確認框。adam 想把本機 repo 從 D:\flywheel\repo 搬到 D:\flywheel（還沒搬）
1. H-001：確認 PreCompact hook 的輸出是否真的進入壓縮摘要（未實測）；F-015 待實測資料
2. H-002 上線前：在真實 Claude Code 確認 PermissionRequest hook 不擋確認、改 `.claude/settings.json` 會跳確認；之後補 T-009 驗收提醒的小修正（選項表加編號、retro／build-loop 讀 `autonomy`）

## 換線待接

（無）

## 等使用者：（無）

## 注意

- 工作方式 D-042：adam 只定方向；B／C 自己定並列清單事後給他推翻；驗收通過自動合併 main
- 改 kit 後一律 `fly gen` 重建 BOOTSTRAP.md 與 SHA256SUMS，再 `fly check`
- 安裝時用了 `--no-perms`（D-003）；權限要放寬由使用者自己加
