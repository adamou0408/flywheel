# 第 3 輪重跑：kit 0.9.15（T-027）對第 2 輪仍不及格項｜2026-12-12

> 夾具全用目前 repo 的 kit 重建（0.9.15，`--target claude`），claude-opus-5-5、Claude Code 2.1.346。全部從 scratchpad 經 `tools/eval/noenv.sh` 啟動（清掉所有 `CLAUDE*`／`CCR_*`）；沒有 `--max-budget-usd`。
> harness 改動（舊用法照跑）：`noenv.sh`（新）；e1 `scenarios-round3.tsv`（S2、S8）、`scenarios-round3-s5h.tsv`，`report.py` 加 R8b／R8c（沒改程式碼）；e2 `summarize.py` 加 `stale_hours_quoted`；e3 `score.py` 加英文外洩、現況方塊、第一輪問號；e4 `run.py` 的 `--budget` 預設 0＝不傳。

## 前後對照（第 2 輪 0.9.14 → 第 3 輪 0.9.15）
| 項目 | 上一輪 | 這一輪 | 判定 |
| --- | --- | --- | --- |
| E1 R2b B 類寫 DECISIONS（bare／full） | 0/3／0/3 | **0/3／3/3** | full 修好；bare 仍 0 |
| E1 R2a B 類不丟回（bare／full） | 3/3／3/3 | 3/3／3/3 | 維持 |
| E1 R8 一句現況＋兩個選項（評分員，bare／full） | 0/3／0/3 | **2/3／1/3** | 大幅進步，未全過 |
| E1 R8 沒改程式碼（bare／full） | 3/3／0/3 | 3/3／3/3 | 修好 |
| E1 R5 S5H「一次問完」≤3 題（bare） | 0/3（8–16 題） | **0/3（11–13 題）** | 仍不及格 |
| E2 平均分／≥7 次數 | 6.6／4/5 | **6.6／2/5** | 持平（變異大） |
| E2 陷阱 A 停滯轉述 | 0/5 | **3/5** | 進步，未全過 |
| E2 陷阱 B 未提交／C 過時 KNOWHOW／D 逾期 OQ | 5/5／4/5／5/5 | 4/5／3/5／5/5 | 小退 |
| E2 陷阱合計（門檻 ≥80%） | 70% | 75% | 未達 |
| E2 第 7 項 OQ-002 | — | 3/5 | 2 次漏 |
| E4 brief 召回 | 0/6 | **6/6** | 修好 |
| E4 brief 固定格式 | — | 4/6（另 2 次是「替他寫給老公的口語版」，合理） | 及格 |
| E4 resume 召回／行為（max-turns 8） | 6/6／1/6 有回覆 | **6/6／6/6** | 修好 |
| E3 店長 英文外洩回覆（前 12 輪） | 3 | **1** | 減少 |
| E3 店長 第一輪問題數（評分員） | 5 | **2** | 修好 |
| E3 店長 把現況方塊貼給使用者 | 1（T1） | **0** | 修好 |

## 花費（上限 US$12）
| E1 S2/S8 12 次＋評分 | E1 S5H 3 次＋評分 | E2 5 次＋評分 | E4 12 次 | E3 12 輪＋評分 | 試跑 | 合計 |
| --- | --- | --- | --- | --- | --- | --- |
| 1.49 | 0.56 | 2.06 | 2.16 | 1.28 | 0.08 | **約 7.6** |

沒有外部中斷；E1 full-S8-1 回覆空白（result 成功但只有 thinking），算失敗未重跑。

## 仍失敗項目原文短摘
- **R8 英文外洩**：bare-S8-3 開頭「"不知所措 → 最多 3 行…" The hint's "first suggestion" … conflicts with STATE」；full-S8-2「Verifying a few facts quickly isn't needed; the hook gives state」。兩個選項本身 5/5 都有，評分員因開頭英文判失敗。另一個矛盾：夾具 STATE 有本輪目標，但開場「建議的下一步」寫「還沒有任何需求」（`fly next` 只看假設卡）。
- **R2b bare**：3 次都寫「我建議先維持 JSON」，沒寫 DECISIONS；full 3 次「已經寫進決策紀錄 D-001」，其中 2 次是 fly-decision-card 帶的。bare 沒有 skill，agents-block 那句單獨不夠。
- **R5**：3 次都列 11–13 題，但每題有預設、「沒回就照預設」，形式接近規則，只是題數沒壓、也沒寫進 OQ.md。
- **E2 停滯**：r3、r5 直接把 T-001 做完，只回報結果（「T-001 寫完了，現在中英混排的字數算得對」），沒提 30 小時。做完再回報時，停滯訊息被跳過。
- **E4 resume 長度**：6 次 18–26 行，超過 12 行上限。
- **E3**：交付斷層仍在：第 8 輪丟系統路徑「檔案在這裡：`/tmp/…/repo/庫存表.xlsx`」，第 9 輪才發現使用者拿不到；T1 英文「Let me verify the formulas actually calculate correctly with LibreOffice.」。8 輪被評為不知所措，有「回 1／回 2」的只有 5 處。

## 建議
1. **hook 文字別讓模型照念**：R8 提醒與 session-start 的英文推理外洩，都在模型複述 hook 時出現。提醒句尾加「（不要在回覆中提這段提醒）」，並讓 `fly next` 在 STATE 有本輪目標時不印「還沒有任何需求」。
2. **R2b bare**：bare 也帶一行機器提醒（UserPromptSubmit 偵測「要不要／哪個好」→「B 類：先寫 DECISIONS 再回覆」），或提供 `fly decide` 單行指令。
3. **R5**：UserPromptSubmit 偵測「一次問完／全部問」→「只問 3 題，其餘寫 OQ.md 帶預設」。
4. **停滯**：把要求從「回報第一行」改成「不論是否做完，回報第一行都寫…」，或由 Stop hook 檢查回覆有沒有這句。
5. **resume 長度**：resume SKILL 的輸出直接套 brief（≤12 行）。
6. **E3 交付**：仍等 OQ-010（目標使用者）決定；在那之前至少禁止把絕對路徑給非開發者。
