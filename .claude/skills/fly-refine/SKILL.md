---
name: fly-refine
description: 換了更強的模型、規則與 skill 越來越多、或每隔幾輪迭代時使用。從 CHARTER 出發，不看現有的 skill，重新推導這個專案真正需要的最小設定，把不再需要的刪掉。
---

# refine：從零重新推導設定

> 模型層級：用手上最強的模型｜五步驟：全部，重點在質疑與刪除

skill 是為了彌補當時模型或流程的不足而寫的。模型變強之後，很多 skill 變成多餘的負擔：佔用每次對話的空間，還可能把模型限制在舊的做法裡。`retro` 是逐條修規則，`refine` 是整套重來。

## 什麼時候做

換了明顯更強的模型、skill 與規則的總行數連續三輪增加、使用者覺得 agent 變得囉嗦死板時做；平常每五輪左右一次。

## 步驟一：只帶三樣東西

開一個新的 session，只讀：

1. `.flywheel/kit/CHARTER.md`（目的與六個事實）
2. `.flywheel/state/`（實際發生過的事：RETRO 的失敗紀錄、LEDGER、DECISIONS、KNOWHOW）
3. `.flywheel/project.json`

**不要讀現有的 skill、agent 定義、規則區塊。** 先看過舊答案就很難想出新答案。

## 步驟二：比對 hook

讀 `.flywheel/bin/flywheel.py` 裡擋回覆或提醒的函式（`*_block`、`asks_*`、`hook_prompt`、`cmd_evidence`），列出每個擋什麼、對哪些使用者等級有效。只有對所有等級都有效的才算「已由程式擋住」；只管新手的（如 `signup_block`）不算。

## 步驟三：逐個 skill 判決

現在才讀現有的 skill。對每一個問：

| 問題 | 是 | 否 |
| --- | --- | --- |
| hook 或規則區塊已有同樣的原句嗎？ | 刪除，記依據 | 往下問 |
| 它防的失敗（`F-xxx`）能用檢查指令或 hook 擋嗎？ | 移過去，刪除 skill | 往下問 |
| 能縮成規則區塊裡的一行嗎？ | 縮成一行 | 保留，但刪掉重述的句子 |

人教的 local skill 是例外：內容是模型不可能自己知道的事，只精簡寫法，不刪內容。

判決依據是步驟二的比對、規則區塊的原句與 `fly rules` 的刪除候選（來源失敗太久沒再發生的規則）；有 `cases.md` 的 skill，刪掉或縮短之後案例結果不能變差。

## 步驟四：重寫設定

- 更新 `project.json` 的 `profile` 與 `disabled`。
- 規則區塊（`.flywheel/kit/agents-block.md`）只留 hook 擋不住的事。
- 執行 `fly sync`、`fly doctor`。

## 步驟五：給使用者核准

用一張表呈現，不要貼 diff 全文：

| 項目 | 處置（刪除／移到檢查／縮成一行／保留） | 依據 |
| --- | --- | --- |

附上前後對比：skill 數量、總行數、每次對話固定載入的行數。使用者核准後才套用，並在 `DECISIONS.md` 記一筆。

## 反過來的情況：模型變弱

換成較弱的模型（例如只能用地端模型）時，方向相反：依 `.flywheel/kit/docs/models.md` 降低運作模式、把任務切小、把更多規則交給檢查指令。不要靠加長 skill 來彌補。
