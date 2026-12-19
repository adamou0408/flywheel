# STATE
> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-19 13:05 雲端（main＝kit 0.9.59；X6 第八輪穩定 9/12 待驗收；T-104、T-105 驗收中；T-103、T-106、T-107 開工）
- 本輪目標（D-143）：各種情境下使用者只定方向與邊界，AI 穩定完成開發；缺環境就造替身（mock）讓飛輪照轉

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| H-001～H-010、評測 E/X、X1～X4 | lead | main | 已完成到各自的檢查點（細節見各假設卡、`specs/eval/results-*.md`） | 多數在等本機實測或上線資料；見下一步 0～2 |

## 並行 session

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| flywheel main | session_01W8bP5KQfcH6JzUy8q6aqFi | A | lead | — | claude/clever-hamilton-gvmzti | 12-12 16:34 | 進行中 |
| flywheel T-102 X6 第八輪 | session_01W8bP5KNtT4g3R2Z3RxBPYZ | A | 執行者 | T-102 | claude/T-102-x6r8 | 12-19 12:13 | 待收 |
| flywheel T-104 重問已答把關 | session_01W8bP5L5fdPCXxZCSByU7ds | A | 執行者 | T-104 | claude/T-104-reask | 12-19 12:46 | 待收 |
| flywheel T-104 驗收 | session_01W8bP5LCare4ZnxNHg2xkCf | A | 驗收員 | T-104 | （唯讀） | 12-19 12:56 | 驗收中 |
| flywheel T-105 新手交付最後一哩 | session_01W8bP5HLnPRhEgQxCgaagAR | A | 執行者 | T-105 | claude/T-105-delivery | 12-19 12:46 | 待收 |
| flywheel T-105 驗收 | session_01W8bP5HTpZAbWBv1RXGVCeF | A | 驗收員 | T-105 | （唯讀） | 12-19 12:58 | 驗收中 |
| flywheel T-103 set-check 與小修 | session_01W8bP5L9GBX9Sx87MZCikCt | A | 執行者 | T-103 | claude/T-103-misc4 | 12-19 13:00 | 進行中 |
| flywheel T-106 評分修正 | session_01W8bP5H3zMAdFesQVxz3g1h | A | 執行者 | T-106 | claude/T-106-judge2 | 12-19 13:00 | 進行中 |
| flywheel T-102 驗收 | session_01W8bP5Hvb8fzM8MfPPgE46L | A | 驗收員 | T-102 | （唯讀） | 12-19 13:03 | 驗收中 |
| flywheel T-107 新手等級、密碼、替身 | session_01W8bP5LkZTpb51ViJQyJJrH | A | 執行者 | T-107 | claude/T-107-novice3 | 12-19 13:05 | 進行中 |

## 下一步（依序）

0. 本機實測（2026-12-13 做了一半，見 INBOX 同日三項）：hook 用 python3 在 Windows 可跑 ✓；練習 7 已寫入；auto mode 下改設定沒跳確認、prompts.log 沒產生 → H-002 指標要重想；worktree 裡 fly 誤報 hook 沒跑（$CLAUDE_PROJECT_DIR 指向主 checkout）。還沒測：H-001 PreCompact、非 auto mode 的確認框。adam 想把本機 repo 從 D:\flywheel\repo 搬到 D:\flywheel（還沒搬）
1. H-001／H-002：確認 PreCompact hook 的輸出是否真的進入壓縮摘要（未實測）；F-015 待實測資料；H-002 上線前：在真實 Claude Code 確認 PermissionRequest hook 不擋確認、改 `.claude/settings.json` 會跳確認；之後補 T-009 驗收提醒的小修正（選項表加編號、retro／build-loop 讀 `autonomy`）

## 換線待接：（無）｜等使用者：（無）

## 注意

- 工作方式 D-042：adam 只定方向；B／C 自己定並列清單事後給他推翻；驗收通過自動合併 main
- 改 kit 後一律 `fly gen` 重建 BOOTSTRAP.md 與 SHA256SUMS，再 `fly check`
- 安裝時用了 `--no-perms`（D-003）；權限要放寬由使用者自己加
