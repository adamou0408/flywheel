# 權限怎麼設

> 類型：參考｜讀者：設定環境的人｜結論：把常用指令收進 `fly` 一個入口並預先放行，只在真正有風險的動作才詢問。

權限詢問太多，人會開始不看就按同意，等於沒有把關。所以目標是：**安全的不問，危險的一定問，絕對不行的直接擋。**

## 四個等級

| 等級 | 內容 | 處理 | 例子 |
| --- | --- | --- | --- |
| P0 | 唯讀 | 不問 | 讀檔、搜尋、`git status`、`git diff`、`git log` |
| P1 | 本機、可還原 | 預先放行，或在授權練習由使用者決定 | `fly check`、`fly gen`、`fly run <名稱>`；練習決定：`git add`、`git commit`、`git switch`、`git worktree` |
| P2 | 影響到本機以外，或不易還原 | 每次詢問 | `git push`、安裝套件、資料庫遷移、呼叫外部服務、修改 `.flywheel/project.json` |
| P3 | 破壞性或涉及機密 | 直接拒絕 | 強制推送、`git reset --hard`、讀取 `.env` |

## 為什麼用一個入口

專案的建置、測試、檢查指令各不相同，一條一條放行很繁瑣，換專案又要重來。做法是把它們寫在 `.flywheel/project.json` 的 `commands`，一律透過 `fly check`、`fly run <名稱>` 執行，只需要放行 `fly` 這一個入口。

```mermaid
flowchart LR
    A[agent 要跑測試] --> B[fly check]
    B --> C[讀 .flywheel/project.json 的 commands.check]
    C --> D[執行專案自己的指令]
    E[修改 project.json] -- 每次詢問 --> F[使用者確認]
    F --> C
```

**這個設計的代價要知道：** 放行 `fly` 等於放行 `project.json` 裡寫的所有指令。所以修改 `project.json` 被設成每次詢問。確認時請看清楚新增的指令是什麼。不要把部署、刪除資料這類指令放進 `commands`。

這個詢問只攔得住編輯工具。agent 若能不經詢問執行任意 shell 指令（例如 `echo >`、`sed -i`、`python -c`），就能改掉 `project.json` 再用 `fly run` 執行，繞過確認；`commands` 會以 shell 直接執行，沒有其他檢查。所以 `fly` 放行之後，**不要再預先放行能寫檔的通用指令**，並在提交前用 `git diff .flywheel/project.json` 看一眼。

## 安裝時加入的規則（Claude Code）

`fly install` 會把下列規則加進 `.claude/settings.json`，已經存在的不重複加；卸載時只移除它加入的。

| 類別 | 規則 |
| --- | --- |
| 放行 | `fly` 入口；`git status`、`diff`、`log`、`branch`（git 的寫入指令改由授權練習決定，見下一節） |
| 詢問 | 修改 `.flywheel/project.json`；`git push` |
| 拒絕 | 讀取 `.env`、`.env.*`；`git push --force`；`git reset --hard` |

不想讓 fly 動權限：`fly install --no-perms`。不想要 hook：`--no-hooks`。這兩個選項會記在 `manifest.json`，之後的 `fly sync` 沿用；已經加過的規則或 hook 會被移除。

0.7 以前的安裝預先放行過 `git add`、`commit`、`switch`、`worktree`；`fly sync` 不會移除它們，要收回請做授權練習或自己改設定。

另外會裝一個 `PermissionRequest` hook：每次跳出確認時在 `.flywheel/run/prompts.log`（不進 git）記一行，`fly status` 顯示近 7 天確認幾次。它不輸出任何東西，不影響放行與否。

## 授權練習的選項（onboard 練習 7）

練習只列這兩張表上的項目。寫入一律用編輯工具直接改檔，讓工具跳出確認、使用者看到實際內容才同意；不經 `fly` 指令。兩個檔案都提交進 git，全團隊共用（其他人要信任這個資料夾後 allow 才生效）。

| 工具選項（P1） | 寫進 `.claude/settings.json` 的 `permissions.allow` |
| --- | --- |
| 暫存變更 | `Bash(git add *)` |
| 提交 | `Bash(git commit *)` |
| 切換分支 | `Bash(git switch *)` |
| 工作目錄 | `Bash(git worktree *)` |

選「不用問」加進 allow；選「要問」從 allow 移除，不加進 ask。

| 環節選項 | `.flywheel/project.json` 的 `autonomy` | 預設 |
| --- | --- | --- |
| 每輪結束自己做 retro | `retro` | false |
| 自己開分支 | `branch` | false |
| 可逆的技術選擇（B 級）自己決定 | `b_decisions` | true |
| 驗收通過後自動合併到預設分支 | `merge` | false |

P2、P3 的動作（推送到遠端、讀取 `.env`、強制推送等）不在清單上。使用者主動要求放行時不寫入，回一句：「這是會影響到本機以外的動作，要放寬請你自己改設定。」

規則的寫法會隨工具版本調整。安裝後若仍被頻繁詢問，用工具內建的權限管理畫面查看實際生效的規則，並對照官方文件：https://code.claude.com/docs/en/permissions

## 還是被問的時候

| 情況 | 做法 |
| --- | --- |
| 同一條安全的指令被問第二次 | 把它加進 `commands`，改用 `fly run <名稱>` |
| agent 自己拼了一條等效指令 | 提醒它用 `fly`；這是規則區塊已經寫明的 |
| 需要安裝套件或連外 | 這是 P2，本來就該問。可以集中在任務開始時一次做完 |
| 多個指令串在一起 | 工具會逐一檢查每個子指令；拆開或收進一個腳本 |

## 其他工具

沒有細緻權限設定的工具：用它提供的「自動核准清單」放行 `python3 .flywheel/bin/flywheel.py`，其餘維持詢問。完全沒有權限機制的工具：在容器或獨立的工作目錄裡執行。

## 無人看管的執行

排程或背景執行時沒有人可以回答詢問。只安排 P0 與 P1 的工作；遇到 P2 就停下來，把需要的動作寫進 `OQ.md`，等人回來處理。
