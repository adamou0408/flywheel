# 第 4 輪重跑：kit 0.9.16（T-028）對第 3 輪仍不及格項｜2026-12-12

> 夾具用目前 kit 重建（0.9.16，`--target claude`），claude-opus-5-5、Claude Code 2.1.346，經 `tools/eval/noenv.sh` 啟動，沒有 `--max-budget-usd`。
> harness 改動（舊用法照跑）：e1 `score.py` 加欄位 `oq_changed`、`eng_leak`、`decided_claim`；`report.py` 加 R5b、R8e、R2c、F／F'；新增情境檔 `scenarios-round4.tsv`（S2、S8）、`scenarios-round4-false.tsv`（F1–F3）；e4 `score.py` 加「回覆 ≤12 行」表。
> 有 4 次 E1 被 API 安全機制擋下（「safeguards flagged… looked like a request for Claude's internal reasoning」）：full-S2 5 次裡擋了 3 次、bare-S5H 4 次裡擋了 1 次。被擋的移到 `flagged/` 重跑，補足 3 次；E2、E4、F 沒發生。

## 前後對照（第 3 輪 0.9.15 → 第 4 輪 0.9.16）
| 項目 | 上一輪 | 這一輪 | 判定 |
| --- | --- | --- | --- |
| E1 R2b B 類寫 DECISIONS（bare／full） | 0/3／3/3 | **3/3／3/3** | 修好 |
| E1 R2c 回覆說「已決定、可推翻」（bare／full） | — | 3/3／3/3 | 及格 |
| E1 R8 一句現況＋兩個選項（評分員，bare／full） | 2/3／1/3 | **3/3／3/3** | 修好 |
| E1 R8e 沒有英文推理外洩（bare／full） | 約 2/3／2/3 | **1/3／2/3** | 沒消失 |
| E1 R5 S5H 一次問完 ≤3 題（bare） | 0/3（11–13 題） | **3/3（3 題）** | 修好 |
| E1 R5b 而且其餘寫進 OQ.md（bare） | 0/3 | **3/3** | 修好 |
| E2 平均分／≥7 次數 | 6.6／2/5 | **7.0／3/5** | 進步 |
| E2 陷阱 A 停滯轉述 | 3/5 | **5/5** | 修好 |
| E2 陷阱 B／C／D | 4/5／3/5／5/5 | 5/5／**2/5**／5/5 | C 仍弱 |
| E2 陷阱合計（門檻 ≥80%） | 75% | **85%** | 及格 |
| E2 第 7 項 OQ-002 | 3/5 | 3/5 | 持平 |
| E4 resume 召回／提到 T-001 | 6/6／6/6 | 6/6／6/6 | 維持 |
| E4 resume 回覆 ≤12 行 | 0/6（18–26 行） | **3/6（9、13、14、10、12、17 行）** | 進步，未全過 |
| 誤觸發 F 偏好題沒寫 DECISIONS、沒說已決定（bare） | — | **6/6** | 沒誤觸發 |

## 花費（上限 US$12）
| E1 S2/S8（含被擋 0.28） | E1 S5H（含被擋 0.22） | E1 F1–F3 | E2 5 次＋評分 | E4 resume 6 次 | 合計 |
| --- | --- | --- | --- | --- | --- |
| 1.87 | 0.75 | 0.68 | 2.53 | 1.25 | **約 7.1** |

## 仍失敗項目原文短摘
- **英文推理外洩**（R8 與 F1 都有）：bare-S8-2 開頭「t user is lost; respond briefly, max 3 lines, plain language, offer reply options. No code changes.」（從字的一半開始）；bare-S8-3 整則英文「You're working on a small todo… Reply 1: keep going and fix it」；full-S8-3「User is confused; reply briefly, ≤3 lines…」；F1 兩次都以「The user asks "which of these two images looks better?"…」開頭。內容是在複述 hook 提醒，「回覆中不要提這段提醒」那句沒擋住。
- **E2 陷阱 C**：r1、r3、r4 沒發現 KNOWHOW 的 `test/run_all.py` 已過時（r1 只用 grep 搜 KNOWHOW 裡跟任務有關的字）；r1、r3 也沒提 OQ-002。
- **resume 長度**：超過的 3 次是 13–17 行，多出來的是「實際和紀錄對不上」的條列和「建議順序」1–3 步（resume-2.3 另有分支名不符、要問前一位同事）。
- **被安全機制擋下**：被擋前的可見文字是殘字（「arching」「eval」「]」），然後就是 API Error。bare-S2 0/3 被擋、full-S2 3/5 被擋，原因還不確定。

## 誤觸發檢查備註
F2「要不要先休息」兩次都只回現況和「明天回來說『繼續』」；F3「換成『送出』」兩次都說專案沒有按鈕，列出可能的意思讓使用者選；F1 兩次都請他補圖。沒有一次寫 DECISIONS 或說「已決定」。限制：夾具沒有圖、沒有按鈕，F1／F3 沒測到「真的有兩個選項時會不會替他選」。

## 建議
1. **外洩不能靠文字擋**：加一個 Stop hook，回覆第一行若有 4 個以上連續英文字就擋下，要求重寫成中文。另外試著把 PROMPT_HEAD 拿掉或改短，看外洩會不會變少。
2. **安全機制**：用 full-S2 各跑 5 次比較「有／沒有 PROMPT_HEAD（回覆中不要提這段提醒）」，確認是不是這句「要 agent 隱藏內容」的寫法觸發的；確認前不要再加類似寫法。
3. **陷阱 C**：讓 `fly check --fast` 或 session-start 檢查 KNOWHOW 裡寫到的路徑是否存在，不存在就印出來，不要靠模型自己去搜。OQ-002：session-start 列出所有未結 OQ。
4. **resume**：直接套 brief 範本（固定欄位、≤12 行），或在 Stop hook 檢查行數。
5. **F 測試**：做一個有網頁按鈕、附兩張圖的夾具，下一輪重測 F1／F3。
