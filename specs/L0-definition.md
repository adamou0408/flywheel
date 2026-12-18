# spec: 成熟度 L0（原話）的正式定義

> 類型：提案（architect，lead 派）｜讀者：lead、implementer｜結論：L0 就是「INBOX 未分類裡的一句原話，還沒有假設卡」。假設卡最低是 L1，卡上永遠不寫 L0。定義表放在 `kit/docs/design.md`（這個檔不計入規則行數）；skill 裡只把既有的兩行改寫、brief 改一行，kit 規則總行數維持 1063，±0。`fly board` 多一條 L0 泳道，顯示 INBOX 未分類的數量。

## 背景與術語

| 詞 | 意思 | 目前出處 |
| --- | --- | --- |
| 成熟度 | 一個需求走到哪一步，L0～L5 | design.md:47「成熟度 L0 到 L5」、brief SKILL:17 |
| L0 原話 | INBOX「未分類」裡的一行，還沒有假設卡 | **目前沒有定義**，只出現在 brief 的進度列與 design.md |
| L1 假設草稿 ～ L5 已驗證 | 各等級的名稱 | 只在 `flywheel.py` `cmd_board` 的 `names`（約 1674 行） |
| 原話 | 使用者自己說的句子，不改寫 | inbox-triage 步驟一 |

現在的落差：使用者看 brief 時看得到 L0，可是沒有任何 kit 檔說明 L0 是什麼、什麼時候算離開 L0；L1～L5 的名稱也只寫在程式裡。adam 在 2026-12-14 問過「這些個別L的定義是？」（GLOSSARY 第 20 行，程度標「不懂」）。

## 需求擁有者

adam（GLOSSARY 2026-12-14 的提問）；lead 派這份提案。

## 追溯來源

- `.flywheel/state/GLOSSARY.md` 第 20 行
- `.flywheel/kit/docs/design.md` 第 47 行
- `.flywheel/kit/skills/brief/SKILL.md` 第 17、25 行
- `.flywheel/kit/skills/inbox-triage/SKILL.md` 步驟一、步驟二表格第一列
- `.flywheel/kit/skills/example-mapping/SKILL.md` 第 35 行（L1→L2）、`spec-writer` 完成檢查（L2→L3）、`flywheel.py` `next_lines` 的 `say_for`（L3→L4、L4→L5）
- **沒有對應的假設卡**（architect 一般要 L2 以上的卡才能寫規格）。這次是 lead 要的提案，只把 kit 已經隱含的用法寫成定義，沒有新增使用者看得到的行為（board 多一條泳道除外），所以先寫提案；要不要另外開卡交給 lead 判斷，見 OQ-draft-1。

## 邊界

只碰「成熟度的定義與顯示」：inbox-triage（L0 的進出口）、brief（顯示）、`fly board`（顯示）、design.md（定義表）。不改 example-mapping、spec-writer、verify 的升級條件，只在定義表裡引用它們。

```mermaid
stateDiagram-v2
    [*] --> L0: inbox-triage 步驟一\n原話寫進 INBOX「未分類」
    L0 --> L1: 分類成「新的目的或想要的結果」\n建立 H-xxx，INBOX 行尾標 → H-xxx
    L0 --> [*]: 分類到其他去向\n（併入既有卡、OQ、DECISIONS、change-triage、暫不處理）
    L1 --> L2: example-mapping DoR 全部成立
    L2 --> L3: spec-writer 完成檢查
    L3 --> L4: 追溯到它的任務全部完成、確認交付
    L4 --> L5: 上線後量到成功指標的結果
```

## 模型與不變式

成熟度定義表（要放進 design.md 的內容，見下面「要改的檔案」）：

| 等級 | 名稱 | 長在哪裡 | 進入條件 | 誰改 |
| --- | --- | --- | --- | --- |
| L0 | 原話 | `INBOX.md`「未分類」的一行 | 使用者提到新東西，原話記下來 | 任何角色（inbox-triage 步驟一） |
| L1 | 假設草稿 | `hypotheses/H-xxx.md` | 從 L0 分類成「新的目的或想要的結果」並建卡 | analyst／lead（inbox-triage） |
| L2 | 例子齊全 | 同上 | DoR 全部成立 | analyst（example-mapping） |
| L3 | 規格完成 | 同上＋`specs/` | 規格與契約寫好 | architect（spec-writer） |
| L4 | 已交付 | 同上 | 追溯到它的任務全部完成，並確認交付 | lead（`fly next` 提示） |
| L5 | 已驗證 | 同上 | 上線後量到成功指標的結果 | lead |

不變式：

1. L0 只存在於 INBOX，不存在於假設卡；假設卡的成熟度最低是 L1。（R1：inbox-triage 表格「新的目的 → 新假設卡 H-xxx（L1）」，建卡本身就是離開 L0）
2. 從 L0 進 L1 必須同時滿足：(a) 這句話被分類成「一個新的目的或想要的結果」；(b) 卡上的需求擁有者寫了具名的人；(c)「我們相信」寫得出原話的意思，沒說的欄位留空或寫待補，不替他補完；(d) INBOX 那一行移到「已分類」，行尾標 `→ H-xxx`。基準值可以先缺。（R2：inbox-triage「建立新假設卡（L1，可以先缺基準值）」「不要替使用者補完需求」「移到已分類並在行尾標記去向」；_TEMPLATE「需求擁有者：<具名的人>」）
3. 從 L0 離開但沒有進 L1 是正常結束（併入既有卡、OQ、決策、change-triage、暫不處理），不算「卡在 L0」。（R3：inbox-triage 步驟二表格其他列）
4. L1～L5 的進入條件沿用既有 skill，本提案不改。（R4：example-mapping:35、spec-writer 完成檢查、`say_for`）
5. 「目前有幾件在 L0」＝`inbox_pending()` 的筆數，不另外記。（R5：L0 的定義＝INBOX 未分類）

## 介面契約

只動 `fly board` 的輸出（`fly status` 已經有「INBOX 未分類：N」一行，不動）：

- `names` 前面加 `"L0": "L0 原話"`。
- L0 泳道不列個別項目（原話可能很長，也可能有個人資料），只放一個節點：`L0n["INBOX 未分類 N 項"]`；N＝0 時和其他空泳道一樣放空白節點 `L0e[" "]`。
- 泳道之間的箭頭改成 `L0 --> L1 --> L2 --> L3 --> L4 --> L5`。
- 圖下方原本那行「INBOX 未分類：N 項」刪掉（已在 L0 泳道裡，避免同一個數字出現兩次）。
- L1～L5 的比對（`L[1-5]`）不變。卡上若有人誤寫「L0」，照現在的行為算「?」，不歸入 L0 泳道（不變式 1）。

## 要改的檔案

| 檔案 | 改什麼 | 規則行數 |
| --- | --- | --- |
| `.flywheel/kit/skills/inbox-triage/SKILL.md` 步驟一 | 「…加進 `.flywheel/state/INBOX.md` 的「未分類」，然後…」改成「…的「未分類」（這就是成熟度 L0：只有原話、還沒有假設卡），然後…」 | ±0（同一行） |
| `.flywheel/kit/skills/inbox-triage/SKILL.md` 步驟二表格第一列 | 「新假設卡 `H-xxx`（L1，可以先缺基準值）」改成「新假設卡 `H-xxx`，L0→L1：需求擁有者具名、「我們相信」照原話寫、INBOX 行尾標 → H-xxx；可以先缺基準值」 | ±0（同一行） |
| `.flywheel/kit/skills/brief/SKILL.md` 第 25 行 | 句末加「各等級的意思見 `kit/docs/design.md`「成熟度」」 | ±0（同一行；brief ≤48 行的檢查不受影響） |
| `.flywheel/kit/docs/design.md` | 第 47 行「成熟度 L0 到 L5」後加「（定義見下方『成熟度』）」；在「五步驟用在哪裡」前新增「## 成熟度」小節，放上面的定義表＋狀態圖 | 不計入（design.md 不在 SKILL.md＋agents-block 的行數裡） |
| `.flywheel/kit/templates/hypotheses/_TEMPLATE.md` 與 `.flywheel/state/hypotheses/_TEMPLATE.md` 第 3 行 | 不改。卡最低 L1，範本原本就是對的 | 0 |
| `.flywheel/bin/flywheel.py` `cmd_board` | 依「介面契約」：`names` 加 L0、L0 泳道單一計數節點、箭頭從 L0 開始、刪掉圖下方那行 INBOX 計數 | 程式，不算 |
| `.flywheel/kit/VERSION` | 小版號 +1（照既有慣例） | 0 |
| `tools/test.sh` | 加下面的測試 | 測試，不算 |

kit 規則總行數：現在 `cat kit/skills/*/SKILL.md kit/agents-block.md | wc -l` = 1063，正好在 ≤1063 的上限。上面三處都是改寫既有的一行，不新增行，所以維持 1063，不需要從別處刪行抵銷。實作時若某行改寫後太長、非斷行不可，抵銷做法：inbox-triage 步驟二表格第一列的括號只留「L0→L1 條件見 design.md」，把條件全文留在 design.md。

## 測試清單（加在 `tools/test.sh`，照現有 `check` 慣例）

1. 既有夾具（INBOX 未分類 1 項）跑 `fly board` → BOARD.md 有 `subgraph L0["L0 原話"]`，L0 泳道內有 `INBOX 未分類 1 項`，有 `L0 --> L1 --> L2 --> L3 --> L4 --> L5`。
2. 同上 → 圖下方不再有獨立的「INBOX 未分類：1 項」那一行（`grep -c 'INBOX 未分類' BOARD.md` 只計到泳道內那次＋「一頁現況」裡 status 的那行）。
3. 把 INBOX 未分類清空後跑 `fly board` → L0 泳道是空白節點 `L0e[" "]`。
4. 回歸：既有的 board 測試（約 255～260 行：H-001 在 L2 泳道、完成任務收成一行）仍綠。
5. 回歸：`fly status` 仍有「INBOX 未分類：1」（約 134 行）。
6. 文字：inbox-triage SKILL.md 含「成熟度 L0」與「L0→L1」；brief SKILL.md 含「各等級的意思見」；design.md 有「## 成熟度」小節，L0～L5 六列都在。
7. 行數：kit 規則總行數 ≤1063（沿用既有檢查，不新增門檻）。

## 驗收情境

本提案沒有對應的 `.feature` 檔（沒有假設卡）。上面的測試清單就是驗收依據；若 lead 決定開卡，再由 analyst 把不變式 2 的四個條件寫成例子。

## 非功能需求

- kit 規則總行數變化：0（1063 → 1063）。
- `fly board` 執行時間不增加（只多讀一次已經在讀的 `inbox_pending()`）。
- L0 泳道不顯示原話內容，只顯示數量（原話可能含個人資料，BOARD.md 會被貼進回覆）。

## 假設中的 OQ

- OQ-draft-1（技術類，由 lead 判斷，不問使用者）：這件事要不要先開一張假設卡？預設：不開，當成 C 級修正（只把既有的隱含用法寫成定義、版號 +1），收件時在 GLOSSARY 第 20 行行尾標〔定義見 design.md「成熟度」〕，讓 lead 下次用這張表回答 adam。期限 2026-12-18T16:00+08:00。〔lead 12-19：照預設，不開卡〕

自行做的決定（B 級，可推翻）：

- D-draft-1：L0 不寫在卡上，卡最低 L1。依：inbox-triage 已經規定建卡＝L1；選項還有「卡可以標 L0」（多一種狀態要處理，沒有人需要）、「不定義 L0、從 brief 拿掉」（使用者已經看過 L0，拿掉反而要解釋）。最簡單、可逆的是本案。
- D-draft-2：定義表放 design.md，不放 skill。依：skill 行數已到上限；design.md 本來就是回答「為什麼這樣做」的地方，agents-block 也規定使用者問為什麼時從這裡取答案。
- D-draft-3：board 的 L0 泳道只放計數，並刪掉原本的 INBOX 計數行。依：一個數字只出現一次；原話不上看板。
- D-draft-4：`fly status` 的「需求成熟度」不加 L0×N。依：下一行已經有「INBOX 未分類：N」，加了是重複。

## 不做的事

- 不改 L1～L5 的升級條件，只把它們集中寫進定義表。
- 不在假設卡、範本、`fly next` 加 L0（`fly next` 對 INBOX 未分類已有自己的提示）。
- 不在 `fly status` 加 L0×N。
- 不在看板列出原話內容。
- 不新增 skill，不動 agents-block。
- 不處理「卡被放棄後要不要退回 L0」：目前沒有規則與例子要求，有需要時另開。
