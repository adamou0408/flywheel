# spec: 上手時的授權練習

> 類型：規格｜讀者：實作與驗收 H-002 的 agent｜結論：onboard 加第 7 個練習，由 agent 列出固定的低風險選項讓使用者勾選，用編輯工具寫進共用設定（使用者看得到內容才同意）；安裝不再預先放行 git 的寫入指令；`PermissionRequest` hook 計數確認次數。

## 背景與術語

| 詞 | 意思 |
| --- | --- |
| 授權練習 | onboard 的第 7 個練習：逐項決定哪些事不用問 |
| 工具選項 | 可以改成不用問的指令，只限 P1（見 `kit/docs/permissions.md`） |
| 環節選項 | agent 可以不先問就做的飛輪環節 |
| 確認 | Claude Code 要使用者按同意的詢問 |

## 需求擁有者

adam

## 追溯來源

H-002（R1～R3）；情境檔 `specs/features/H-002-onboard-authorization.feature`；OQ-003、OQ-004、OQ-006

## 邊界

```mermaid
flowchart LR
    O[onboard 練習 7] --> L[固定選項清單<br/>kit/docs/permissions.md]
    O -- 編輯工具，跳出確認 --> S[.claude/settings.json<br/>permissions.allow]
    O -- 編輯工具，跳出確認 --> P[.flywheel/project.json<br/>autonomy]
    S --> G[git 提交 → 全團隊]
    P --> G
    H[PermissionRequest hook] --> R[.flywheel/run/prompts.log]
    R --> ST[fly status：近 7 天確認次數]
```

- 屬於：`kit/skills/onboard`、`kit/templates/ONBOARDING.md`、`kit/templates/project.json`、`kit/docs/permissions.md`、`kit/agents-block.md`、`bin/flywheel.py`（PERMS、hook、status）。
- 依賴：Claude Code 的 `PermissionRequest` hook 與 `permissions.allow` 規則格式；共用設定的 allow 規則要使用者信任資料夾後才生效（官方權限文件）。
- 被依賴：`retro`、`build-loop` 讀 `autonomy` 決定要不要先問。

## 模型與不變式

1. 選項清單固定寫在 `kit/docs/permissions.md`，練習只列清單上的項目。（R1、R3）
    - 工具選項：暫存變更 `Bash(git add *)`、提交 `Bash(git commit *)`、切換分支 `Bash(git switch *)`、工作目錄 `Bash(git worktree *)`。
    - 環節選項（`project.json` 的 `autonomy`）：`retro`（每輪結束自己做 retro，預設 false）、`branch`（自己開分支，預設 false）、`b_decisions`（可逆的技術選擇自己決定，預設 true，與規則區塊現行做法相同）。
2. P2、P3 的動作不在清單上；使用者主動要求放行時不寫入，回一句「這是會影響到本機以外的動作，要放寬請你自己改設定」。（R3）
3. 寫入一律用編輯工具直接改檔，不經 `fly` 指令，讓工具跳出確認、使用者看得到內容。（R1-例3）
4. 工具選項寫進 `.claude/settings.json` 的 `permissions.allow`；選「要問」的從 allow 移除，不加進 ask。環節選項寫進 `project.json` 的 `autonomy`。兩者都提交進 git。（R2-例1、例3）
5. 寫入前若和現有設定不同，先說「這會改掉之前的設定，提交後全團隊生效」，使用者確認後以這次的選擇為準。（R2-例2）
6. `fly install` 的 PERMS 不再預先放行 `git add`、`git commit`、`git switch`、`git worktree`；`fly` 入口與唯讀的 git 指令、ask、deny 不變。已經安裝的專案，`fly sync` 不移除之前加過的規則。（H-002「不做會怎樣」）
7. `PermissionRequest` hook 每次觸發時在 `.flywheel/run/prompts.log` 加一行（日期時間、工具名稱），不輸出任何東西、一律 exit 0，不影響放行與否。（成功指標，OQ-006，D-016）
8. `fly status` 多一行「近 7 天確認 N 次」；沒有紀錄時不顯示。

## 介面契約

| 介面 | 輸入 | 輸出 |
| --- | --- | --- |
| `fly hook permission` | stdin：hook JSON（`tool_name`） | 無輸出、exit 0；`prompts.log` 加一行 `<ISO 時間>\t<tool_name>` |
| `hook_entries()` | — | 多加 `PermissionRequest`；`--no-hooks` 一樣不裝 |
| `fly status` | 無 | 「近 7 天確認 N 次」 |
| `templates/ONBOARDING.md` | — | 加「- [ ] 7 決定哪些事不用問，看設定被寫進專案」 |
| `templates/project.json` | — | 加 `autonomy`：`{"retro": false, "branch": false, "b_decisions": true}` |
| `agents-block.md` | — | 決策分級那一行補「`project.json` 的 `autonomy` 為 true 的環節不先問」，總行數不超過 60 |

onboard 練習 7 步驟：列出工具選項與環節選項（各一張表，標出目前設定）→ 使用者用編號回答 → 與現有設定不同時先提醒（不變式 5）→ 用編輯工具寫入 → 提交 → 一兩句話說明：設定在哪、全團隊生效、其他人要信任資料夾。

## 驗收情境

`specs/features/H-002-onboard-authorization.feature`（9 個情境）

## 非功能需求

- `fly hook permission` 在 0.5 秒內結束；任何錯誤都 exit 0、不輸出。
- 上線前在 Claude Code 實測一次：hook 不輸出時，確認照常跳出（官方通則寫「不輸出就走原本的權限流程」，未逐字針對這個事件寫明）。

## 假設中的 OQ

- OQ-007（assumed 前）：已經做完上手的專案，要不要主動提議補做練習 7？預設：不主動提，使用者說「授權」或「重做上手」時才做。

## 不做的事

- 不放行 P2、P3 的動作。
- 不移除已安裝專案之前加過的權限規則。
- 不經 `fly` 指令寫入設定（避免繞過確認）。
- 不支援 Claude Code 以外的工具的權限設定。
