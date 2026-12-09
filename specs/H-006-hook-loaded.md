# spec: 看得出 hook 有沒有載入（H-006 P1）

> 類型：規格｜讀者：實作與驗收 T-013 的 agent｜結論：session-start hook 記下對話的 session id；在 Claude Code 裡跑 fly 指令時，這段對話沒被記下就先印一行警告，說要在哪裡重開；`fly doctor` 多一行 hook 狀態。

## 背景與術語

| 詞 | 意思 |
| --- | --- |
| session id | Claude Code 給每段對話的 id。hook 從 stdin JSON 的 `session_id` 拿到；agent 跑的 Bash 指令從環境變數 `CLAUDE_CODE_SESSION_ID` 拿到，兩者相同（2026-12-09 在雲端 session 核對過） |
| 有載入 | 這段對話的 session-start hook 至少跑過一次（startup、resume、clear、compact 都算） |
| 紀錄檔 | `.flywheel/run/sessions.txt`，一行一筆 `<ISO 時間> <session id>`；`run/` 已被 .gitignore 排除 |

## 追溯來源

H-006 P1（R1～R3）；F-019；情境檔 `specs/features/H-006-hook-loaded.feature`

## 不變式

1. session-start hook 每次都在紀錄檔加一行；同一個 id 已存在也照加（更新時間）。只保留最後 50 行。寫入失敗不影響 hook 原本的輸出，結束碼不變。
2. stdin 沒有 `session_id` 時不寫。
3. 以下子指令以外的 fly 指令，在環境變數 `CLAUDE_CODE_SESSION_ID` 有值、且紀錄檔沒有這個 id 時，先在 **stderr** 印一行警告，之後照常執行，結束碼不變：例外為 `hook`、`bootstrap`、`install`、`uninstall`。
4. 警告的文字固定為：`⚠ 這段對話沒有跑過 fly 的 session-start hook：.claude/ 的 hook 與 fly-* agent 沒有載入。請在 <ROOT> 開新對話（工作目錄要是這個資料夾本身，不是它的上層）。`，`<ROOT>` 是專案根目錄的絕對路徑。
5. 環境變數沒有值 → 不警告、不讀紀錄檔。
6. `fly doctor` 在既有檢查之後多一行：
    - 有環境變數且紀錄檔有這個 id → `✓ 這段對話的 session-start hook 已執行`
    - 有環境變數但沒有 → `! 這段對話沒有跑過 session-start hook：請在 <ROOT> 開新對話`（warn，不讓 doctor 失敗）
    - 沒有環境變數 → 紀錄檔有內容時 `✓ 最近一次 session-start hook：<最後一行的時間>`；沒有時 `! session-start hook 從未執行：請在 <ROOT> 開 Claude Code 對話`（warn）
7. 只在 manifest 的 target 是 `claude` 時做 3、6 的判斷；其他 target 不警告、doctor 不多這一行。

## 不做的事

- 不判斷「為什麼」沒載入（資料夾、信任對話框、停用 hook），只說最常見的原因與做法
- 不擋任何指令；不改 hook 設定
