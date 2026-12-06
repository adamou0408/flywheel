# spec: 紀錄長期使用後仍然好用

> 類型：規格｜讀者：實作與驗收 H-003 的 agent｜結論：KNOWHOW 用到時先驗證、在行尾標記；`fly status` 只看最近 30 天並和前 30 天比；`fly decisions` 只列現行的決定；`fly rules` 列出 12 個月沒再發生的失敗所對應的規則，給 retro 當刪除候選。歷史一行都不刪。

## 背景與術語

| 詞 | 意思 |
| --- | --- |
| 行尾標記 | 在既有那一行的最後加上 `〔…〕`，不改原本的文字；INBOX 標去向用的就是這種做法 |
| 現行的決定 | DECISIONS 裡沒有被後來任何一筆的「取代」欄點名的決定 |
| 失敗最後發生日 | 某個 `F-xxx` 自己的日期，和後來寫著「再發生：F-xxx」的失敗紀錄日期，取最晚的 |
| 刪除候選 | 規則來源是 `F-xxx`，而該失敗最後發生日距今超過 12 個月的規則 |

## 需求擁有者

adam

## 追溯來源

H-003（R1～R4）；情境檔 `specs/features/H-003-long-term-records.feature`

## 邊界

```mermaid
flowchart LR
    K[KNOWHOW.md] -- 用到時驗證 --> A[agent<br/>行尾標記]
    L[LEDGER.md] --> S[fly status<br/>30 天對比]
    D[DECISIONS.md] --> FD[fly decisions<br/>只列現行]
    FD --> R[resume、oq]
    RT[RETRO.md] --> FR[fly rules<br/>刪除候選]
    SK[kit skill 的規則來源] --> FR
    FR --> RE[retro：使用者點頭才刪]
```

- 屬於：`bin/flywheel.py`（status、新指令 `decisions`、`rules`）、`kit/agents-block.md`、`kit/skills/` 的 resume、oq、retro、build-loop、`kit/templates/` 的 KNOWHOW、RETRO、DECISIONS。
- 依賴：狀態檔的表格欄位名稱（`日期`、`任務`、`退回次數`、`問使用者次數`、`ID`、`取代`）。
- 被依賴：refine 改用 `fly rules` 的候選清單，不再以 `cases.md` 為前提。

## 模型與不變式

1. 狀態檔原有的每一行都保留；只允許新增行，或在行尾加 `〔…〕` 標記。（不做的事）
2. 照 KNOWHOW 某一條做之前，先對照現在的檔案（指令、路徑、設定是否還存在、是否還一樣）。對不上：在那一行加上 `〔已過時 YYYY-MM-DD〕`，另寫一條新的做法。對得上：加上或更新為 `〔確認 YYYY-MM-DD〕`。這是只換掉行尾最後一個 `〔確認 …〕` 的例外，原文不動。（R1）
3. 搜尋 KNOWHOW 時，略過有 `〔已過時` 標記的條目。（R1）
4. `fly status` 的成本行改為最近 30 天：`退回 N 次（前 30 天 M 次）｜問使用者 N 次（前 30 天 M 次）`。最早一筆帳本距今未滿 60 天時，括號改為「還沒有前 30 天可以比」。（R2）
5. `fly decisions` 列出現行的決定，被取代的不列；最後一行寫「另有 N 筆已被取代，見 DECISIONS.md」。resume 讀「最後 5 筆」改為讀 `fly decisions` 的輸出；oq「提問前先搜尋」改為搜尋 `fly decisions` 的輸出。（R4）
6. RETRO 新增的失敗若和舊的同類，在「發生什麼事」開頭寫 `再發生：F-xxx`。（R3 觸發的定義）
7. `fly rules` 掃描 kit 與 local 每個 skill 的「規則來源」一節，對其中每個 `F-xxx` 算最後發生日，超過 12 個月的列為刪除候選（skill、規則來源、最後發生日）；12 個月內的不列。（R3）
8. retro 把 `fly rules` 的候選逐條給使用者看，使用者點頭才刪。刪的是 kit 或 local 的 skill 檔案，不是狀態檔。（R3）
9. `fly status` 多一行「kit 規則 N 行」，算法是 kit 的所有 `SKILL.md` 加上 `agents-block.md` 的行數，對應成功指標 2。（成功指標）

## 介面契約

| 介面 | 輸入 | 輸出 |
| --- | --- | --- |
| `fly status` | 無 | 成本行依不變式 4；多一行「kit 規則 N 行」 |
| `fly decisions` | 無 | 現行決定的表格（ID、日期、等級、決定）＋「另有 N 筆已被取代」 |
| `fly rules` | `--months N`（預設 12） | 刪除候選表格（skill、規則來源、最後發生日）；沒有候選時印「沒有刪除候選」 |
| `templates/KNOWHOW.md` | — | 說明行尾標記 `〔確認 …〕`、`〔已過時 …〕` 的寫法 |
| `templates/RETRO.md` | — | 說明 `再發生：F-xxx` 的寫法 |
| `agents-block.md` | — | 「動手前先搜尋 `KNOWHOW.md`」補上「照做前先對照現況」，總行數不超過 60 |

## 驗收情境

`specs/features/H-003-long-term-records.feature`（8 個情境）

## 非功能需求

- `fly decisions`、`fly rules`、`fly status` 在 1000 筆決策、500 筆失敗、1000 列帳本時各自 1 秒內結束。
- 只用 Python 標準函式庫。

## 假設中的 OQ

無。

## 不做的事

- 不刪除任何歷史紀錄。
- 不自動刪規則；只列候選，由使用者決定。
- 不處理卡片上其餘的候選項目（RETRO 未處理項、假設卡歸檔、specs 取代、`run/` 清理、test.sh 分組）。
