# spec: 換線（對話快滿時自動交接、接著做）

> 類型：規格｜讀者：實作與驗收 H-001 的 agent｜結論：Stop hook 依紀錄檔估算用量，到 70% 擋下這一輪結束、要求用 `fly-switch` 交接並換線；壓縮前後的 hook 兜底。

## 背景與術語

| 詞 | 意思 |
| --- | --- |
| 換線 | 寫好交接後，改用一段新的對話接著做 |
| 用量 | 對話佔模型可用長度的比例，估算值 |
| 「<repo> main」 | 目前在用的那段對話的名稱；`<repo>` 是 git 根目錄的資料夾名稱 |
| 第一句 | 交接裡記下、新對話開頭要先對使用者說的話（通常是沒答完的問題） |

## 需求擁有者

adam

## 追溯來源

H-001（R1～R4）；情境檔 `specs/features/H-001-switch.feature`

## 邊界

```mermaid
flowchart LR
    T[對話紀錄檔] --> E[用量估算]
    E --> S[Stop hook]
    S -- 到門檻 --> K[fly-switch skill]
    K --> H[handoff skill]
    H --> F[.flywheel/state/]
    K -- 有工具 --> N[開新對話「repo main」<br/>舊的改名加日期]
    K -- 沒工具 --> U[請使用者開新對話]
    P[PreCompact hook] --> F
    F --> R[SessionStart hook<br/>resume]
```

- 屬於：`bin/flywheel.py`（hook 與估算）、新的 kit skill `switch`、既有的 `handoff` 與 `resume` skill。
- 依賴：Claude Code 的 hook 輸入（`transcript_path`、`stop_hook_active`、`source`）與對話紀錄檔格式。
- 被依賴：無。其他 agent 工具不用這些 hook，只用 skill 的手動流程（不做的事 1）。

## 模型與不變式

1. 用量 =（紀錄檔中最後一則 assistant 訊息的 `input_tokens + cache_read_input_tokens + cache_creation_input_tokens`）÷ 可用長度。讀不到這些數字時，退回用最後一次壓縮之後的位元組數 ÷ 4 估 token。（R4，D-010）
2. 可用長度與門檻放在 `project.json` 的 `budget.context_tokens`（預設 200000）與 `budget.switch_at`（預設 0.70）。（R2、R4）
3. 用量 ≥ 門檻、而且 `stop_hook_active` 不是 true 時，Stop hook 擋下這一輪結束，理由要求執行 `fly-switch`；同一段對話只擋一次。（R2，D-011）
4. 擋下發生在這一輪結束時，所以手上的一步一定已經做完；`fly-switch` 開頭仍要先確認檢查是綠燈。（R2-例1）
5. 有沒答完的問題時，寫進 `OQ.md`，並在 `STATE.md` 的「換線待接」寫下第一句；新對話的 SessionStart 輸出把第一句放在最前面。（R2-例2）
6. PreCompact hook 輸出摘要指示：保留 `STATE.md` 的位置與「換線待接」。SessionStart 的 `source` 是 `compact` 而且沒有換線紀錄時，提醒「這次換線沒有及時觸發」。（R2-例3、R4-例2）
7. 換線時，若已有「<repo> main」，先把它改名為「<repo> main（YYYY-MM-DD）」，再把新的命名為「<repo> main」；同一天已有該名稱就加「-2」「-3」。只改名，不封存、不刪除。（R1、R3，D-012）
8. 環境沒有開新對話或改名的工具時，交接照寫，用一句話請使用者開新對話並命名。（R1-例2）

## 介面契約

| 介面 | 輸入 | 輸出 |
| --- | --- | --- |
| `fly hook stop` | stdin：hook JSON（`transcript_path`、`stop_hook_active`） | 未到門檻：exit 0、無輸出。到門檻：stdout `{"decision":"block","reason":"對話用量約 N%，已到換線門檻。做完這一步後依 fly-switch 交接並換線。"}` |
| `fly hook pre-compact` | stdin：hook JSON | stdout：摘要指示（不變式 6） |
| `fly hook session-start` | stdin：hook JSON（`source`） | 既有輸出；「換線待接」有內容時放在最前面；`source=compact` 時加提醒 |
| `fly status` | 無 | 多一行「對話用量約 N%（估算）」，讀不到紀錄檔時不顯示 |
| `hook_entries()` | — | 多加 `Stop` 與 `PreCompact` 兩項；`--no-hooks` 一樣全部不裝 |
| `STATE.md` 範本 | — | 多一節「換線待接」（第一句、換線時間、舊對話名稱） |

skill `switch`（Claude Code 中為 `fly-switch`）步驟：確認檢查綠燈 → 執行 `handoff` → 寫「換線待接」→ 改舊名、開新對話（有工具時）或請使用者開（沒工具時）→ 在 `LEDGER.md` 備註記「換線」。新對話接手後第一個任務的 LEDGER 列記「補充 N／1 次」：N 是使用者重講了檔案裡沒有的事的次數。

## 驗收情境

`specs/features/H-001-switch.feature`（8 個情境，對應 R1～R4 的每個例子）

## 非功能需求

- `fly hook stop` 只讀紀錄檔最後 512 KB，在 4.9 MB 的紀錄檔上 1 秒內結束。
- 只用 Python 標準函式庫；紀錄檔格式不認得時不擋、不報錯（exit 0）。
- 擋下的理由不超過 80 字，不帶對話內容。

## 假設中的 OQ

無。OQ-002、OQ-005 已答。

## 不做的事

- 只支援 Claude Code；其他 agent 工具只走手動流程。
- 不自動封存或刪除舊對話，只改名。
- 不加狀態列，不另外計算精確 token 數。
