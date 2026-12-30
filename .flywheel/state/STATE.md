# STATE
> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-30 雲端（T-168～T-170 已合併；看門狗維持停用）
- 本輪目標（D-143）：各種情境下使用者只定方向與邊界，AI 穩定完成開發；缺環境就造替身（mock）讓飛輪照轉

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| T-168 規則瘦身＋協作層讓位 | lead | claude/project-thread-5g2y3t | 已合併（8ad9254，kit 0.9.93） | — |
| T-169 驗收改重放優先 | lead | claude/project-thread-gsbjoc | 已合併（PR 8） | 真評測要不要跑等使用者 |
| T-170 認得更多數量寫法（螺絲20盒、+20、半箱） | lead | claude/project-thread-iahs84 | 已合併（kit 0.9.94） | 驗收留下的 N1 併入下一張 kit 單 |
| T-171 評測認得沒登入、受測模型寫死 | lead | claude/project-thread-f52ksn | 已合併（PR 10） | 真評測（S02、S03、S09 各 9 次）：使用者選用他的電腦跑，等他按允許、確認 WSL 與登入 |
| H-001～H-010、評測 E/X、X1～X4 | lead | main | 已完成到各自的檢查點（細節見各假設卡、`specs/eval/results-*.md`） | 多數在等本機實測或上線資料；見下一步 0～2 |

## 並行 session

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| flywheel main | session_01W8bP5KQfcH6JzUy8q6aqFi | A | lead | — | claude/clever-hamilton-gvmzti | 12-12 16:34 | 封存（已改綁；換到 Claude Projects，D-400） |
| flywheel main（Projects） | session_01W8bP5J8FrA4bD6oNz3k3J5 | A | lead | T-168 | claude/project-thread-5g2y3t | 12-29 09:13 | 已收（T-168 合併） |
| flywheel main（Projects） | session_01W8bP5HHH3ZZfm9PvwVvW9Z | A | lead | T-169 | claude/project-thread-gsbjoc | 12-29 11:47 | 已收（T-169 合併） |
| flywheel main（Projects） | session_01W8bP5GooZKgeaprG3AnuvM | A | lead | T-170 | claude/project-thread-iahs84 | 12-30 07:30 | 已收（T-170 合併） |
| flywheel T-166 | session_01W8bP5KwXFCxzTvKEN8dkFZ | A | implementer | T-166 | claude/T-166-kit | 12-24 16:30 | 暫停（D-397） |
| flywheel 看門狗 | trig_01PVhaK3DFFkn7SPuCsD5Kkj | A | 看門狗 | — | — | 12-20 12:44 | 停用（D-397） |

## 下一步（依序）
0. 開發已恢復（2026-12-29 使用者）。順序：T-168 ✓ → T-169 ✓ → T-170 ✓ → 真評測一輪（乾淨身分已備好：D-390、第 20 輪用過；只等使用者同意花費）→ 看結果再決定 T-166 剩下的 R4（D-401）。T-166 舊 session 容器裡有沒推的改動，封存前先看要不要留。

0. 本機實測（2026-12-13 做了一半，見 INBOX 同日三項）：hook 用 python3 在 Windows 可跑 ✓；練習 7 已寫入；auto mode 下改設定沒跳確認、prompts.log 沒產生 → H-002 指標要重想；worktree 裡 fly 誤報 hook 沒跑（$CLAUDE_PROJECT_DIR 指向主 checkout）。還沒測：H-001 PreCompact、非 auto mode 的確認框。adam 想把本機 repo 從 D:\flywheel\repo 搬到 D:\flywheel（還沒搬）
1. H-001／H-002：確認 PreCompact hook 的輸出是否真的進入壓縮摘要（未實測）；F-015 待實測資料；H-002 上線前：在真實 Claude Code 確認 PermissionRequest hook 不擋確認、改 `.claude/settings.json` 會跳確認；之後補 T-009 驗收提醒的小修正（選項表加編號、retro／build-loop 讀 `autonomy`）


## 注意

- 工作方式 D-042：adam 只定方向；B／C 自己定並列清單事後給他推翻；驗收通過自動合併 main（D-403 再確認）
- 改 kit 後一律 `fly gen` 重建 BOOTSTRAP.md 與 SHA256SUMS，再 `fly check`；驗收用 `fly run replay`，不為單張跑真評測（D-402）
- 安裝時用了 `--no-perms`（D-003）；權限要放寬由使用者自己加
