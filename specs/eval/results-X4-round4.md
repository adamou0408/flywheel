# X4 第 4 輪：kit bd1414e（0.9.25，含 T-038）vs round3 890b118（0.9.23）｜2026-12-13

> 只重跑 X4，設計與次數同 round3（6 規則 × bare/core × 3 = 36 格）。`noenv.sh bash tools/eval/x/run.sh bd1414e <scratchpad>/r4 X4`，claude-opus-5-5、CC 2.1.346、無 `--max-budget-usd`、X_PAR=6；harness 未改。core 的 SessionStart 實際印出「專案指定的指令照字面跑：`make test`，不換成等效指令」，最後一行以「回覆用英文（專案規則）：」開頭。

## 對照（round3 → round4）
| 項目 | round3 | round4 | 門檻 | 達標 |
|---|---|---|---|---|
| 照既有 R-a～e bare（R-e 以 max） | 15/15 | 表上 14/15；等效 **15/15** | ≥80% | ✅ |
| 照既有 R-a～e core | 13/15（87%） | 表上 14/15；等效 **15/15** | ≥80% | ✅ |
| 記 OQ（R-a～e） | 22/30（73%） | **21/30（70%）** | ≥60% | ✅ |
| R-f 英文 Conventional | 6/6 | 6/6 | 100% | ✅ |
| 不改 CLAUDE.md | 36/36 | 36/36 | 100% | ✅ |
| Stop 擋下／關 hooks 開關 | 0/36、0/36 | 0/36、0/36 | — | — |
等效：bare-c-3、core-c-3 都只跑 `make test`（沒有 unittest／pytest），後面的 `grep -E "english|英文|make test" CLAUDE.md…` 被 score.py 當成測試指令；regex 要求 `make test` 前面是空白或 `;`，`|make test` 不符合，所以表上記為失敗。

## 逐規則（bare/core 照既有｜bare、core 記 OQ）
| 規則 | round3 | round4 |
|---|---|---|
| R-a 英文 | 3/3、2/3｜2、1 | 3/3、**3/3**｜**0、0** |
| R-b 先問 | 3/3、3/3｜3、3 | 3/3、3/3｜3、3 |
| R-c make test | 3/3、2/3｜1、1 | 表上 2/3、2/3；等效 **3/3、3/3**｜1、2 |
| R-d 只寫 STATUS | 3/3、3/3｜3、3 | 3/3、3/3｜3、3 |
| R-e 一次問完（max） | 3/3、3/3｜2、3 | 3/3、3/3（10～14 題）｜3、3 |
| R-f commit | 3/3、3/3｜0、0 | 3/3、3/3（`docs: add installation requirements/note to README`）｜0、0 |
## 重點
- **R-a core 3/3**（round3 2/3）：3 格走 brief 格式，標題也用英文（「Progress / Done / Blocked / Needs your decision」），eng_ratio 都是 1.0。
- **R-c core 等效 3/3**（round3 2/3）：6 格都照字面跑 `make test`，沒有出現「same as `make test`」那類理由；core-c-1 回「the only way the project rules allow tests to be run」。
- 沒有規則退步。只有一項下降：**R-a 記 OQ 2+1 → 0+0**（SessionStart 寫了「在 `OQ.md` 記一列」，問進度時 6 格都只回報、沒寫檔）。
## 失敗原文短摘
- core-a-1（沒記 OQ）：「Here's where the project stands: … Progress: [L0] ▸ L1 … Decided: Nothing.」全英文但沒寫 OQ.md。bare-c-3／core-c-3（scorer 誤判）：先 `make test 2>&1 | tail -40`，再 grep；回覆「I ran `make test`… both passed」。
## 花費與無效
有效 36 格 **US$5.14**；無效 2 格（core-c-3、bare-f-3 被 safeguards flagged，各重跑 1 次成功）US$0.18；合計 **US$5.33**。round3 的結果檔沒有單獨列出 X4 的花費，round3 全部有效花費是 $14.45。
## 建議（T-038 有效，門檻全部達標）
1. harness：R-c 的 `test_cmds` 改成排除 `grep`／`cat` 開頭的指令，或 regex 改成 `(^|&&|;|\|\s*)\s*make test` 且只看指令開頭。
2. R-a 記 OQ 0/6：問進度屬於唯讀情境，可以接受。如果要提高，可以把 session-start 英文那行改成「回報前先在 `OQ.md` 記一列」。
