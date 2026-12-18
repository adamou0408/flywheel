# spec: 換線（對話快滿時自動交接、接著做）

> 類型：規格｜讀者：實作與驗收 H-001 的 agent｜結論：主對話靠自動壓縮延續（2026-12-10 D-033）；`budget.switch_after_compacts` 預設 0 不提醒換線，設 N 才在第 N 次壓縮起由 SessionStart 提醒用 `fly-switch` 交接並換線（2026-12-12 D-074）；Stop hook 只記用量、不擋。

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

H-001（R1～R3、R5～R8；R4 已刪）；情境檔 `specs/features/H-001-switch.feature`

## 邊界

```mermaid
flowchart LR
    T[對話紀錄檔] --> C[壓縮次數]
    C --> R0[SessionStart hook<br/>source=compact]
    R0 -- 設 N≥1 且第 N 次以上 --> K[fly-switch skill]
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

1. 用量估算照舊（D-010），Stop hook 只把用量寫進 `.flywheel/run/usage.json` 給 `fly status` 顯示，**不再擋下**這一輪結束；`budget.switch_at` 不再使用（讀到也忽略）。（R5，D-033） 〔依 D-056／D-057（H-008）：Stop 另寫 run/lead.json；session-start 的 ⚠ 未提交／未推送／另一段對話提醒排在最前〕
2. 壓縮次數 = 對話紀錄檔中 `type=system`、`subtype=compact_boundary` 的筆數。讀不到紀錄檔時當 0。（R6）
3. `budget.switch_after_compacts` 預設 0＝不提醒換線；0 或不合法值（負數、字串等）一律當 0。設 N≥1 時，SessionStart 的 `source` 是 `compact` 且壓縮次數 ≥ N 時，輸出最前面加一行：「這段對話已壓縮 N 次。做完手上這一步後依 fly-switch 交接並換線。」；次數不足時不提醒，也不再提醒「換線沒有及時觸發」。使用者說「換線」時，不論設定照 R2 走 `fly-switch`。（R6、R7、R5-例2） 〔依 D-074／D-075：預設由 3 改 0、不合法值當 0〕 〔依 compact-switch：另有 `budget.switch_at_tokens` 用量門檻與「先寫檔」提醒，判斷收斂到 `context_advice()`〕 〔依 D-056／D-057（H-008）：Stop 另寫 run/lead.json；session-start 的 ⚠ 未提交／未推送／另一段對話提醒排在最前〕
4. 換線時機到了（不變式 3，或使用者說要換），手上的一步做完再換；`fly-switch` 開頭仍要先確認檢查是綠燈。（R2-例1）
5. 有沒答完的問題時，寫進 `OQ.md`，並在 `STATE.md` 的「換線待接」寫下第一句；新對話的 SessionStart 輸出把第一句放在最前面。（R2-例2） 〔依 D-056／D-057（H-008）：Stop 另寫 run/lead.json；session-start 的 ⚠ 未提交／未推送／另一段對話提醒排在最前〕
6. PreCompact hook 輸出摘要指示：保留 `STATE.md` 的位置與「換線待接」。（R5-例2）
7. 換線時，若已有「<repo> main」，先把它改名為「<repo> main（YYYY-MM-DD）」，再把新的命名為「<repo> main」；同一天已有該名稱就加「-2」「-3」。只改名，不封存、不刪除。（R1、R3，D-012） 〔依 D-077／D-078：舊對話不封存自己，由新對話接手後封存，見不變式 9〕
8. 環境沒有開新對話或改名的工具時，交接照寫，用一句話請使用者開新對話並命名。（R1-例2）
9. 換線一定走到底：工具清單沒直接列出 `create_session`、`set_session_title`、`archive_session` 時，先用 ToolSearch 搜尋，搜過仍沒有才走不變式 8，不停在「沒有工具」。舊對話把自己的 session ID 寫進「換線待接」的「舊對話 ID」；新對話 resume、確認檔案接得上後用 `archive_session` 封存舊對話，在「下一步」之前一句回報「舊對話已封存」；沒有工具或沒有 ID 時，用一句話請使用者自己封存。舊對話不封存自己。（R8，D-077、D-078、D-053）

## 介面契約

| 介面 | 輸入 | 輸出 |
| --- | --- | --- |
| `fly hook stop` | stdin：hook JSON（`transcript_path`） | 一律 exit 0、無輸出；只更新 `usage.json`（不變式 1） | 〔依 D-056／D-057（H-008）：Stop 另寫 run/lead.json；session-start 的 ⚠ 未提交／未推送／另一段對話提醒排在最前〕
| `fly hook pre-compact` | stdin：hook JSON | stdout：摘要指示（不變式 6） |
| `fly hook session-start` | stdin：hook JSON（`source`、`transcript_path`） | 既有輸出；兩者都有時，換線提醒第一行、「換線待接」緊接其後（D-034）；門檻 N≥1、`source=compact` 且壓縮次數 ≥ N 時才加換線提醒；門檻 0 或不合法不提醒（不變式 3） | 〔依 compact-switch：換線待接的舊對話 ID＝本段時改印「你是舊對話」；上一週期沒寫檔時加「先寫檔」一行〕
| `fly status` | 無 | 多一行「對話用量約 N%（估算）」，讀不到紀錄檔時不顯示 |
| `hook_entries()` | — | 多加 `Stop` 與 `PreCompact` 兩項；`--no-hooks` 一樣全部不裝 |
| `STATE.md` 範本 | — | 多一節「換線待接」（第一句、換線時間、舊對話名稱） | 〔依 D-077／D-078：換線待接另有「舊對話 ID」，由 fly-switch 寫入；範本本身仍是（無）〕

skill `switch`（Claude Code 中為 `fly-switch`）步驟：確認檢查綠燈 → 執行 `handoff` → 寫「換線待接」→ 改舊名、開新對話（有工具時）或請使用者開（沒工具時）→ 在 `LEDGER.md` 備註記「換線」。新對話接手後先封存舊對話（不變式 9），第一個任務的 LEDGER 列記「補充 N／1 次」：N 是使用者重講了檔案裡沒有的事的次數。

## 驗收情境

`specs/features/H-001-switch.feature`（對應 R1～R3、R5～R8 的每個例子）

## 非功能需求

- `fly hook stop` 只讀紀錄檔最後 512 KB，在 4.9 MB 的紀錄檔上 1 秒內結束。
- 只用 Python 標準函式庫；紀錄檔格式不認得時不擋、不報錯（exit 0）。
- 換線提醒不超過 80 字，不帶對話內容。

## 假設中的 OQ

無。OQ-002、OQ-005 已答。

## 不做的事

- 只支援 Claude Code；其他 agent 工具只走手動流程。
- 不自動封存或刪除舊對話，只改名。 〔依 D-077／D-078：改由新對話封存舊對話〕
- 舊對話不封存自己；不刪除任何對話。
- 不加狀態列，不另外計算精確 token 數。
