# STATE
> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-20 17:17 雲端（main＝kit 0.9.71；T-121 第十一輪已合併：主跑 9/12、穩定 8/12；T-124、T-125、T-126 進行中；refine R1 等 T-124 合併後派）
- 本輪目標（D-143）：各種情境下使用者只定方向與邊界，AI 穩定完成開發；缺環境就造替身（mock）讓飛輪照轉

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| H-001～H-010、評測 E/X、X1～X4 | lead | main | 已完成到各自的檢查點（細節見各假設卡、`specs/eval/results-*.md`） | 多數在等本機實測或上線資料；見下一步 0～2 |

## 並行 session

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| flywheel main | session_01W8bP5KQfcH6JzUy8q6aqFi | A | lead | — | claude/clever-hamilton-gvmzti | 12-12 16:34 | 進行中 |
| flywheel T-124 test.sh 拆段 | session_01W8bP5JrN9YiJZR7DpNhkVL | A | 執行者 | T-124 | claude/T-124-testd | 12-20 17:07 | 待收 |
| flywheel T-125 收尾內容把關 | session_01W8bP5GjMRjxK6Ztd2GB2M6 | A | 執行者 | T-125 | claude/T-125-close | 12-20 17:11 | 進行中 |
| flywheel T-126 評分 K25 K27 K29 | session_01W8bP5Kbmr69fr4ZdhR7Cf1 | A | 執行者 | T-126 | claude/T-126-score | 12-20 17:11 | 待收 |
| flywheel T-124 驗收 | session_01W8bP5M2gaJWSzsgyrMCBcf | A | 驗收員 | T-124 | claude/T-124-testd（唯讀） | 12-20 17:29 | 進行中 |
| flywheel T-127 只報里程碑 | session_01W8bP5GPPd5V1UdhuBJr2fm | A | 執行者 | T-127 | claude/T-127-report | 12-20 17:38 | 進行中 |
| flywheel T-126 驗收 | session_01W8bP5LkH66tk39RK1jbjbX | A | 驗收員 | T-126 | claude/T-126-score（唯讀） | 12-20 17:40 | 進行中 |
| flywheel 看門狗 | trig_01PVhaK3DFFkn7SPuCsD5Kkj | A | 看門狗 | — | — | 12-20 12:44 | 每 3 小時 |

## 下一步（依序）

0. 本機實測（2026-12-13 做了一半，見 INBOX 同日三項）：hook 用 python3 在 Windows 可跑 ✓；練習 7 已寫入；auto mode 下改設定沒跳確認、prompts.log 沒產生 → H-002 指標要重想；worktree 裡 fly 誤報 hook 沒跑（$CLAUDE_PROJECT_DIR 指向主 checkout）。還沒測：H-001 PreCompact、非 auto mode 的確認框。adam 想把本機 repo 從 D:\flywheel\repo 搬到 D:\flywheel（還沒搬）
1. H-001／H-002：確認 PreCompact hook 的輸出是否真的進入壓縮摘要（未實測）；F-015 待實測資料；H-002 上線前：在真實 Claude Code 確認 PermissionRequest hook 不擋確認、改 `.claude/settings.json` 會跳確認；之後補 T-009 驗收提醒的小修正（選項表加編號、retro／build-loop 讀 `autonomy`）

## 換線待接：（無）｜等使用者：（無）

## 注意

- 工作方式 D-042：adam 只定方向；B／C 自己定並列清單事後給他推翻；驗收通過自動合併 main
- 改 kit 後一律 `fly gen` 重建 BOOTSTRAP.md 與 SHA256SUMS，再 `fly check`
- 安裝時用了 `--no-perms`（D-003）；權限要放寬由使用者自己加
