# STATE
> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-20 15:15 雲端（main＝kit 0.9.68；T-116 第十輪已合併：主跑 9/12、穩定 8/12 未達標；T-118 評分、T-119 把關進行中）
- 本輪目標（D-143）：各種情境下使用者只定方向與邊界，AI 穩定完成開發；缺環境就造替身（mock）讓飛輪照轉

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| H-001～H-010、評測 E/X、X1～X4 | lead | main | 已完成到各自的檢查點（細節見各假設卡、`specs/eval/results-*.md`） | 多數在等本機實測或上線資料；見下一步 0～2 |

## 並行 session

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| flywheel main | session_01W8bP5KQfcH6JzUy8q6aqFi | A | lead | — | claude/clever-hamilton-gvmzti | 12-12 16:34 | 進行中 |
| flywheel T-118 評分誤記 | session_01W8bP5HngNQSexnbRYFQn7H | A | 執行者 | T-118 | claude/T-118-score | 12-20 15:10 | 待收（修正） |
| flywheel T-119 第十輪把關 | session_01W8bP5HhAEtaa7egY2Apwfp | A | 執行者 | T-119 | claude/T-119-gates | 12-20 15:10 | 待收 |
| flywheel T-118 驗收 | session_01W8bP5Ho4CLwS7Ni9RNsoo3 | A | 驗收員 | T-118 | claude/T-118-score（唯讀） | 12-20 15:30 | 複驗中 |
| flywheel T-119 驗收 | session_01W8bP5Lt9cGn7cEGQMvqCFB | A | 驗收員 | T-119 | claude/T-119-gates（唯讀） | 12-20 15:41 | 進行中 |
| flywheel T-120 停頓對策 | session_01W8bP5JsHiC1eSnLZ68CXt4 | A | 執行者 | T-120 | claude/T-120-stalls | 12-20 15:42 | 待收 |
| flywheel T-120 驗收 | session_01W8bP5HsxNZLhQFZLumnscB | A | 驗收員 | T-120 | claude/T-120-stalls（唯讀） | 12-20 15:51 | 進行中 |
| flywheel 看門狗 | trig_01PVhaK3DFFkn7SPuCsD5Kkj | A | 看門狗 | — | — | 12-20 12:44 | 每 3 小時 |

## 下一步（依序）

0. 本機實測（2026-12-13 做了一半，見 INBOX 同日三項）：hook 用 python3 在 Windows 可跑 ✓；練習 7 已寫入；auto mode 下改設定沒跳確認、prompts.log 沒產生 → H-002 指標要重想；worktree 裡 fly 誤報 hook 沒跑（$CLAUDE_PROJECT_DIR 指向主 checkout）。還沒測：H-001 PreCompact、非 auto mode 的確認框。adam 想把本機 repo 從 D:\flywheel\repo 搬到 D:\flywheel（還沒搬）
1. H-001／H-002：確認 PreCompact hook 的輸出是否真的進入壓縮摘要（未實測）；F-015 待實測資料；H-002 上線前：在真實 Claude Code 確認 PermissionRequest hook 不擋確認、改 `.claude/settings.json` 會跳確認；之後補 T-009 驗收提醒的小修正（選項表加編號、retro／build-loop 讀 `autonomy`）

## 換線待接：（無）｜等使用者：（無）

## 注意

- 工作方式 D-042：adam 只定方向；B／C 自己定並列清單事後給他推翻；驗收通過自動合併 main
- 改 kit 後一律 `fly gen` 重建 BOOTSTRAP.md 與 SHA256SUMS，再 `fly check`
- 安裝時用了 `--no-perms`（D-003）；權限要放寬由使用者自己加
