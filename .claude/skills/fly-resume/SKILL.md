---
name: fly-resume
description: 使用者說『我回來了』『上次做到哪』『你接手看看』，或 session 開始、對話被壓縮後使用。從檔案重建現況，核對 repo 實際狀態，回報後才開始工作。
---

# resume：從檔案接手

> 模型層級：light｜五步驟：簡化（只讀列出的檔案）

目的：新的 session 不靠任何人的記憶，就能在幾分鐘內接著做。

## 步驟

SessionStart 有『專案自己的規則』那行時，先照它（語言、只寫哪個檔、先問我），再套本 skill 格式；專案規定只寫某個檔（例：`STATUS.md`）時，寫入照專案的。
1. 先 `git fetch --prune`（失敗不擋），再讀 `.flywheel/state/STATE.md`。「換線待接」有內容時，這是換線後的新對話：照 `switch` skill 的「新對話接手時」做。
   開場訊息有「執行者 session」：你不是 lead，跳過開場命名、換線待接與回報的「需要你決定」，只讀那張任務單照做；不換線，太長就把交接寫進任務單、狀態標「待收（未完）」。重派接手的：先 fetch 任務分支、讀進度行，從下一步做；標待收時 lead 不在又沒有看門狗，就推播通知使用者「T-… 待收，main 不在；開一段對話說『接手』就好」（沒有推播工具就寫成回覆最後一行）。
   SessionStart 說『不是 lead』而沒有任務單（直接對話的執行者）：第一句說「lead 是 <帳號> 的『<名稱>』；我在分支上做，做完待收；要把 lead 換過來請說『接 lead』」；開分支 `claude/<短題>`（或環境指定的分支），只寫 `tasks/T-draft-<短題>.md` 與程式碼（檔名照抄 draft，不要換成數字），決定、OQ、KNOWHOW 候選寫在任務單結果區（用 D-draft／OQ-draft 草稿號，由 lead 發號），問題 ≤3，推送後標待收，最後一行固定寫『已待收，回 lead 那邊收』，其他問題放在它前面，不改 main 與 STATE。但 lead 已封存或超過 `budget.lead_lock_minutes` 沒動靜且你不是執行者 session → 接 lead（只改 STATE lead 列：舊列標封存、加本段，提交後 `git push origin HEAD:main` 不加 force，被拒就重讀 STATE 重判；命名，第一句『上一段 main 在 HH:MM 後沒有動靜，已接手』）；不確定就不搶，第一句說「不確定上一段 main 是否還在；確定關了請說『接 lead』」。
   **開場命名**（lead）：「換線待接」是（無）、STATE「並行 session」沒有其他未封存的 lead 列時，用 get_session 看名稱，不是「<repo> main」（`<repo>` 取法同 `switch` 第 4 步）就用 set_session_title 改名，並在「並行 session」登記 lead 列（填本段 session ID 與帳號）。工具沒列出先 ToolSearch；仍沒有就在回報加一句「請把這段對話命名為『<repo> main』」，只提一次。
2. 讀「進行中」每個任務的任務單，重點看最下面的「交接」區。「並行 session」的進行中列用 get_session 查（沒有就看分支與任務單狀態）並 fetch 分支；任務單「待收」就照 `verify` 驗收：通過就合併、archive_session（連同已觸發的看門狗提醒 delete_trigger）並把該列改已封存、再 `fly gc --apply`，退回用 send_message（沒有就另開執行者 session）。收下 `T-draft`／`D-draft`／`OQ-draft` 草稿時改成正式編號，草稿行尾標 `〔→ T-045〕`。
3. 讀 `.flywheel/state/OQ.md` 中狀態為 `open`、`assumed` 的列。找出已過期限但仍是 `open` 的，依 `oq` skill 改為 `assumed`。
4. 執行 `fly decisions`，讀現行的決定（被取代的不列，原檔不必讀）。
5. 看 `.flywheel/state/INBOX.md` 的「未分類」是否有項目。
   搜尋 `.flywheel/state/KNOWHOW.md` 中和接手任務有關的條目（怎麼執行、踩過的坑），略過標了 `〔已過時` 的。
6. 核對實際狀態：`git status`、`git log --oneline -5`、`fly check --fast`（hook 已印出 `fly status` 與 STATE，不必重讀）。
7. 比對：交接筆記說的和實際狀態一致嗎？不一致時以 repo 為準，並把差異告訴使用者。

## 回報（固定範本，12 行以內）

回報本身 ≤12 行（不含表格外的程式碼區塊），超過就把細節留在檔案、只回結論；照下面的範本填，不加別的段落，超出的細節留在檔案、不寫進回報。

```
第 1 行：一句結論，固定句型「上次做到：<最後完成或進行中的一件事，例：T-001 第 2 步…>；接著做：<下一步，例：第 3 步…>」（沒有進行中就寫「上次做到：（無進行中）；接著做：<fly next 第一項>」）；H-014 R4 規定的開場第一句（接 lead 等）在前，這行接在後面
| 任務 | 狀態 | 下一步 |（最多 5 列）
| --- | --- | --- |
| T-xxx | 進行中 | … |
| 未結 OQ | 未結 OQ：逐條列編號與預設（沒有寫『無』） | 照預設或等回覆 |（固定最後一列，不省略、不算在 5 列內）
異常：check-fast 紅、未提交的變更、逾期 OQ、交接與 repo 不符（一行，頓號分隔，最多 3 條，多的留在檔案；沒有就省略）
需要你決定：最多 3 項，附決策卡編號（沒有就省略）
最後一行：建議的下一步，寫成他可以直接照著回的一句話（只在需要他做事或做決定時給；你接著自己做的事不寫成建議）
```

回報後，如果下一步不需要使用者決定，直接開始做。

## 不要做

- 不要重讀整個 repo 或整份流程指南，只讀上面列的檔案；交接筆記是線索，repo 才是事實；中斷後的新對話不重問 INBOX、OQ、任務單裡已有答案的事。

## 規則來源

- D-117～D-120（T-039）：多帳號（session ID、非 lead 提醒、直接對話的執行者、待收分支）。D-113、D-114（T-036）：開場命名「<repo> main」、執行者 session 分流與並行 session 收回。之後每條新增的規則都要標註 `RETRO.md` 的 F 編號。
