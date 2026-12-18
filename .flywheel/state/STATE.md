# STATE
> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-19 02:33 雲端（main＝kit 0.9.43，PASS 890｜FAIL 0；X6 第一輪（0.9.37）7/12 未達標，新手情境掉；T-067 已合併；T-071 已合併（全新專案檢查指令提示、回復說明）；T-072 補 paths.source 空時的提示；T-070 在 0.9.42 重跑沒過的情境）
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
| flywheel T-048 運行不中斷 | session_01W8bP5GpdRh2P2sAU5RNxy6 | A | 執行者 | T-048 | claude/T-048-spec | 12-18 16:10 | 已封存 |
| flywheel T-054 輔助強度 | session_01W8bP5GpDrkaaeN7ctDtaso | A | 執行者 | T-054 | claude/T-054-spec | 12-19 00:50 | 已封存 |
| flywheel T-055 架構重選 | session_01W8bP5Ho2TkdNwcaVV95v5r | A | 執行者 | T-055 | claude/T-055-spec | 12-19 00:50 | 已封存 |
| flywheel T-056 交付斷層 | session_01W8bP5LH21PZGsK19Rc3MFe | A | 執行者 | T-056 | claude/T-056-spec | 12-19 00:50 | 已封存 |
| flywheel T-052 假設健檢實作 | session_01W8bP5Jw3ShnAiZfKgzqU5R | A | 執行者 | T-052 | claude/T-052-impl | 12-19 00:51 | 已封存 |
| flywheel T-053 資源把關實作 | session_01W8bP5LdpeSggk5RpBeLGty | A | 執行者 | T-053 | claude/T-053-impl | 12-19 00:51 | 已封存 |
| flywheel T-053 驗收 | session_01W8bP5HKCPj6z5wTGAWSBd3 | A | 驗收者 | T-053 | （唯讀） | 12-19 01:05 | 已封存 |
| flywheel T-057 替身 | session_01W8bP5Krhn9oi5aiYRMTyUM | A | 執行者 | T-057 | claude/T-057-spec | 12-19 00:53 | 已封存 |
| flywheel T-058 情境矩陣 | session_01W8bP5LsnYCLq44eNBCSUPK | A | 執行者 | T-058 | claude/T-058-eval | 12-19 00:53 | 已封存 |
| flywheel T-058 驗收 | session_01W8bP5J4kmELSkNus1nW8sK | A | 驗收者 | T-058 | （唯讀） | 12-19 01:08 | 已封存 |
| flywheel T-059 驗收 | session_01W8bP5KwcSZiUUEJGSWFXmF | A | 驗收者 | T-059 | （唯讀） | 12-19 01:10 | 已封存 |
| flywheel T-060 輔助強度實作 | session_01W8bP5HzwKmGkJCqXqu8JzS | A | 執行者 | T-060 | claude/T-060-impl | 12-19 01:02 | 已封存 |
| flywheel T-061 架構重選實作 | session_01W8bP5KMKgrJMeQHEoGy5jc | A | 執行者 | T-061 | claude/T-061-impl | 12-19 01:03 | 已封存 |
| flywheel T-062 交付斷層實作 | session_01W8bP5HDVLYsLRw5h6guHfe | A | 執行者 | T-062 | claude/T-062-impl | 12-19 01:04 | 已封存 |
| flywheel T-063 替身實作 | session_01W8bP5J86B3QP6FXZV6Dyqg | A | 執行者 | T-063 | claude/T-063-impl | 12-19 01:08 | 已封存 |
| flywheel T-064 回歸評測 | session_01W8bP5GpyFhe65uXh7dKv4K | A | 執行者 | T-064 | claude/T-064-eval | 12-19 01:11 | 已封存 |
| flywheel T-061 驗收 | session_01W8bP5KFC6bP5VkiABG4qT8 | A | 驗收者 | T-061 | （唯讀） | 12-19 01:12 | 已封存 |
| flywheel T-065 補基準數字 | session_01W8bP5J85Brn7UXE4QDn9y6 | A | 執行者 | T-065 | claude/T-065-baseline | 12-19 01:15 | 已封存 |
| flywheel T-060 驗收 | session_01W8bP5J24HVGJhKgMWtrdD8 | A | 驗收者 | T-060 | （唯讀） | 12-19 01:16 | 已封存 |
| flywheel T-062 驗收 | session_01W8bP5JAjB7Xyu9cWRXnVWw | A | 驗收者 | T-062 | （唯讀） | 12-19 01:16 | 已封存 |
| flywheel T-063 驗收 | session_01W8bP5KbCMtH6wSXyHXR7bB | A | 驗收者 | T-063 | （唯讀） | 12-19 01:25 | 已封存 |
| flywheel T-064、T-065 驗收 | session_01W8bP5KZLFFjnZp7FRmPsnM | A | 驗收者 | T-064、T-065 | （唯讀） | 12-19 01:25 | 已封存 |
| flywheel T-066 授權讀法 | session_01W8bP5JpT4nvLpGELFiNJbp | A | 執行者 | T-066 | claude/T-066-fix | 12-19 01:29 | 已封存 |
| flywheel T-067 X6 實跑 | session_01W8bP5K6n5SyKj98MWJWrtG | A | 執行者 | T-067 | claude/T-067-x6run | 12-19 01:31 | 已封存 |
| flywheel T-068 退步格重跑 | session_01W8bP5JqekSp5kmHDR9xqGc | A | 執行者 | T-068 | claude/T-068-recheck | 12-19 01:31 | 已封存 |
| flywheel T-069 帳本更正 | session_01W8bP5GW7Swc8cX6c5W18Gt | A | 執行者 | T-069 | claude/T-069-ledgerfix | 12-19 01:35 | 已封存 |
| flywheel T-066 驗收 | session_01W8bP5HeEspJ9tacyB21LCD | A | 驗收者 | T-066 | （唯讀） | 12-19 01:40 | 已封存 |
| flywheel T-069 驗收 | session_01W8bP5KrNgH9YaCxu6bxxmf | A | 驗收者 | T-069 | （唯讀） | 12-19 01:43 | 已封存 |
| flywheel T-068 驗收 | session_01W8bP5KGXDDA2njkWiUDxQx | A | 驗收者 | T-068 | （唯讀） | 12-19 02:00 | 已封存 |
| flywheel T-067 驗收 | session_01W8bP5KZ1AUfK8oLTUrYrxZ | A | 驗收者 | T-067 | （唯讀） | 12-19 02:14 | 已封存 |
| flywheel T-070 X6 第二輪 | session_01W8bP5LbFsMrBTyqHmtPZBz | A | 執行者 | T-070 | claude/T-070-x6r2 | 12-19 02:15 | 進行中 |
| flywheel T-071 檢查指令 | session_01W8bP5GV3h8pNTuWRTJTK8N | A | 執行者 | T-071 | claude/T-071-checkcmd | 12-19 02:15 | 已封存 |
| flywheel T-071 驗收 | session_01W8bP5LmTneWatGdD2fM8Lf | A | 驗收者 | T-071 | （唯讀） | 12-19 02:22 | 已封存 |
| flywheel T-072 原始碼退回清單 | session_01W8bP5M7qPgNRL7BkuabhTh | A | 執行者 | T-072 | claude/T-072-srcfallback | 12-19 02:29 | 待收 |
| flywheel T-072 驗收 | session_01W8bP5LHhBpVqpPr2WSXxyw | A | 驗收者 | T-072 | （唯讀） | 12-19 02:35 | 進行中 |
| flywheel T-049 假設健檢 | session_01W8bP5Lb4D8zYbZXPmtQBvC | A | 執行者 | T-049 | claude/T-049-spec | 12-18 16:10 | 已封存 |
| flywheel T-050 資源把關 | session_01W8bP5KsLE4U6o1fmhCkDsy | A | 執行者 | T-050 | claude/T-050-spec | 12-18 16:10 | 已封存 |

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
