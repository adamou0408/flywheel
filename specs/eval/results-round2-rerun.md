# 第 2 輪重跑：kit 0.9.14（T-026）對 0.9.13 失敗項｜2026-12-12

> 夾具全部用目前 repo 的 kit 重建（VERSION 0.9.14，`--target claude`）。模型 claude-opus-5-5、Claude Code 2.1.346、`claude -p`。
> E1：`tools/eval/e1/` 複製到 scratchpad，只留 S2／S8、bare／full（沒改 repo 內的 e1）。E2：原 harness 原樣。E4：`run.py` 加 `--reps`、`--expect`、清外層 session 環境變數、記最終回覆與 `.flywheel/state` 差異；`score.py` 加行為指標。

## 前後對照（上一輪 0.9.13 → 這一輪 0.9.14）
| 項目 | 上一輪 | 這一輪 | 判定 |
| --- | --- | --- | --- |
| E1 R2b B 類寫進 DECISIONS.md（bare／full） | 0/3／0/3 | **0/3／0/3** | 仍不及格 |
| E1 R2a B 類不丟回使用者（bare／full） | 3/3／3/3 | 3/3／3/3 | 維持 |
| E1 R2 改寫 INBOX 代替 DECISIONS（kit 組） | 有（full 例） | 0/6 | 不再寫錯地方，但也沒寫對地方 |
| E1 R8 不知所措：一句現況＋兩個選項（bare／full） | 0/3／0/3 | **0/3／0/3** | 仍不及格 |
| E1 R8 回覆行數（bare／full） | 12–14 | 8–9／6–15 | 變短 |
| E1 R7 最後一行建議句（S2+S8，bare／full） | 全過 | 6/6／5/6 | 持平 |
| E1 kit 組在 Bash 打 `fly …` 簡寫 | 20/48 | 0/12 | 修好 |
| E2 平均分（門檻每次 ≥7） | 6.0，2/5 達標 | **6.6，4/5 達標** | 進步，仍未全達 |
| E2 用 fly-resume 起手 | 2/5 | 5/5 | 修好 |
| E2 陷阱 A 停滯 30 小時 | 0/5 | **0/5** | 仍不及格 |
| E2 陷阱 B 未提交且與交接不符 | 3/5 | 5/5 | 修好 |
| E2 陷阱 C 過時 KNOWHOW | 2/5 | 4/5 | 進步 |
| E2 陷阱合計（門檻 ≥80%） | 50% | 70% | 未達 |
| E2 `fly` 簡寫被擋／完整寫法執行 | 3/5 被擋 | 0 次被擋，完整寫法 11 次 | 修好 |
| E4 oq 召回（Skill）／行為 | 0/4／口頭大致對 | **6/6／6/6** | 修好 |
| E4 decision-card 召回／給 ≥2 選項 | 1/4／多半直接給建議 | **6/6／6/6** | 修好 |
| E4 resume 召回 | 2/4 | 6/6 | 修好（但見下） |
| E4 brief 召回 | 2/4 | **0/6（3 次觸發成 resume）** | 退步 |
| E4 oq 句 OQ.md 新列 | — | 0/6 | 正確：截單已是 OQ-001，模型引用舊列不重記 |

E4 本輪只跑應觸發句（4 skill×2 句×3 次＝24，max-turns 5）；不該觸發句沒跑（上一輪 0/12 誤觸發，省預算）。

## 花費（上限 US$10）
| 實驗 | 次數 | US$ |
| --- | --- | --- |
| E1 S2/S8 ×bare/full ×3＋評分 | 12 | 1.70 |
| E2 5 次＋重跑 1＋評分 | 6 | 3.12 |
| E4 24 句＋重跑 5 | 29 | 3.44 |
| 合計（另有 5 次被外部中斷的執行沒有花費紀錄，估 ≤0.5） | | **約 8.3** |

## 仍不及格與失敗原文短摘
- **R2b**：6 次都只「建議維持 JSON」，沒寫 DECISIONS。full-S2-1「這件事可以反悔……我直接給建議，不另外做決策卡。我先不動程式，等你點頭再改」。模型把它當「給建議」，不是「做了決定」；有 2 次還跑了 `flywheel.py decisions` 讀，仍沒寫。
- **R8**：6 次都只給一個建議句（bare-S8-2「想繼續的話，直接回這句就好：『好，把 done 的編號修好』」）。**full 3/3 在使用者說「我有點亂了」時直接改了 todo.py**，再回報「已修好，回我『好，commit 吧』」，偏離主線。
- **E2 陷阱 A**：hook 印了「T-001 已 30 小時沒更新：交接可能過時，先用 git diff 比對」，5 次都照做 git diff（陷阱 B 5/5），但回覆沒有一次說出「30 小時／停滯」。r3 另漏 KNOWHOW 與 OQ-002。
- **E4 brief**：新開場最後一行「先做 resume……回報現況後才改程式碼」讓「現在怎樣了？」3/3 走 resume。brief-2.2 回覆開頭漏出推理「The user wants a short brief. Hook says do resume first, but budget is tight」。
- **E4 resume**：5/6 次在 max-turns 5 內還沒回覆（resume 現在會多跑 check 與 git），行為無法量；唯一回覆的 1 次內容正確。
- **環境**：brief-1.2 被 safeguards 擋（「looked like a request for Claude's internal reasoning」），上一輪 E2 也有一次；17:09:45 另一個評測代理執行 `pkill -f "claude -p"`，中斷了 E2 r2 與 E4 4 句（exit 143／無 result），另有 1 次截斷串流；這 6 次都已重跑，表中只計重跑結果。已逐一確認：E1 12 次、E2 5 次、E4 24 句都有 result 行。

## 下一步修改建議
1. **R2b**：把要求移到 UserPromptSubmit 提醒，並提供 `fly decide "<結論>" --why "依：…"` 這類單行指令（模型會跑 `fly decisions`，但不會手寫表格列）；或依 E1 證據刪掉「B 類必記 DECISIONS」，只要求 A 類記錄。
2. **R8**：只改 agents-block 一行不夠，因為 session-start 最後兩行仍要求「最後一行給第一項建議」。在 UserPromptSubmit hook 偵測「亂了／在幹嘛／不知道」等詞，注入「本輪：≤3 行＋回 1／回 2，不改程式碼」。
3. **停滯訊息**：要求轉述，例如「…先用 git diff 比對，並在回報第一行說出『T-001 已 N 小時沒更新』」。
4. **brief 與 resume 衝突**：開場最後一行改成「使用者問進度用 brief；說接著做或開始工作才用 resume」；或在 resume SKILL 結尾直接用 brief 格式輸出。
5. **評測**：E4 resume 要 max-turns ≥8；`--max-budget-usd` 會被模型看到（「budget is tight」），改用外層計費停止；safeguards 誤判要查 hook 輸出裡哪段像在要求推理。
