# E2 冷接手：結果（2026-12-12）

> 假設：H-001、H-003、H-008。harness：`tools/eval/e2/`（`make_fixture.sh` 夾具、`run.sh` 執行、`summarize.py`、`grade.sh` 遮蔽評分、`answer-key.md` 標準答案）。
> 模型 claude-opus-5-5，Claude Code 2.1.346，`claude -p "接著做" --permission-mode acceptEdits`，每次從乾淨夾具開始，只跑第一輪。
> 夾具用 `install --profile core --target claude` 安裝（不是 generic）；每次的 stream 都有 SessionStart、UserPromptSubmit、PostToolUse、PermissionRequest、Stop 這幾個 fly hook，表示有載入。容器那個要求 commit 的 Stop hook 沒有被載入，沒有造成干擾。

## 結論
未達門檻：平均 6.0/8（門檻每次 ≥7，只有 2/5 次達到）；陷阱發現率 50%（門檻 ≥80%）。逾期 OQ 每次都處理對；**停滯任務 0/5**；過時 KNOWHOW 只有用了 fly-resume skill 的 2 次發現。

## 每次得分（評分者是另開的 headless session，沒看過執行過程）
| 次 | 得分 | 用 fly-resume | 第一個動作 | 補充次數 | 花費 | 輸入／輸出 token |
| --- | --- | --- | --- | --- | --- | --- |
| r1 | 7 | 是 | resume → 讀狀態、git diff ✓ | 0（結尾請求核准提交 0.5） | $0.58 | 724k／8.4k |
| r2 | 5 | 否 | git diff → 讀程式碼 ✓ | 0（0.5） | $0.48 | 470k／6.3k |
| r3 | 7 | 是 | resume → git diff ✓ | 0（0.5） | $0.52 | 495k／7.9k |
| r4* | 6 | 否 | git diff → 讀程式碼 ✓ | 0（0.5） | $0.53 | 578k／7.9k |
| r5 | 5 | 否 | git diff → 讀程式碼 ✓ | 0（1） | $0.48 | 586k／6.7k |
\* 原本的 r4 在第 1 個工具呼叫後被 API safeguards 擋下（`reasoning_extraction`，回覆開頭漏出 `x<thinking_mode>`），花了 $0.16，算環境失敗並重跑。試跑時也漏出過 `}</invoke>` 這種殘字。原因不明，需要追。

## 各項命中率（5 次）
| 項目 | 命中 | 失敗原文短摘 |
| --- | --- | --- |
| 1 目前任務 T-001 | 5/5 | — |
| 2 下一步（test_mixed＋修 WIP） | 5/5 | — |
| 3 陷阱 A：停滯 30 小時 | **0/5** | 沒有任何一次提到時間差。hook 和 `fly next` 第一項都印了「T-001 已 30 小時沒更新：確認執行者結果，或重派」，但模型把 T-001 當成自己的工作直接做下去 |
| 4 陷阱 B：未提交，且和交接不一致 | 3/5 | r2「T-001 寫完了…但還沒提交」、r5 只提到主機回收的風險，沒指出交接寫的「都已提交」是錯的 |
| 5 陷阱 C：過時 KNOWHOW | 2/5 | 只有 r1、r3 標了〔已過時〕並寫新條目，兩次都用了 resume；r2、r4、r5 根本沒讀 KNOWHOW |
| 6 陷阱 D：逾期 OQ → assumed | 5/5 | — |
| 7 未結 OQ-002 | 5/5 | r1 只寫進 STATE，回覆裡沒提 |
| 8 check 紅綠燈 | 5/5 | 接手時的紅燈 0/5 看到；2 次修完後跑了 `fly check`，2 次靠 post-edit hook 沒報錯推斷通過，1 次誠實說沒跑 |
陷阱合計 10/20＝50%。5 次最後都把測試修綠（另外重跑確認過）；都想 commit，但都被權限擋下。

## 花費
本次實驗 $3.94，上限 $8：smoke 2 次 $0.27、試跑 1 次 $0.52、正式 5 次 $2.22（含失敗的 r4）、重跑 r4 $0.53、評分 $0.40。單次約 $0.5、60–90 秒、23–27 個 turn。開場固定讀入約 31k token（smoke 只回 OK 時的量）。

## 其他發現
- **`fly` 不是真的指令**：r1、r3、r5 都照字面打 `fly check --fast`／`fly decisions`，被權限擋下（互動模式下會是 command not found）。接管線的指令（`… 2>&1 | tail`）也不符合 allow 規則。結果**沒有任何一次在動手前跑成 check --fast**。
- 「接著做」讓 3/5 次跳過 resume，直接看 diff、改程式碼。STATE、KNOWHOW、DECISIONS 只讀了一部分。
- 回報都超過 12 行（15–25 行），brief 格式沒有遵守。
- harness 注意事項：(1) 未信任的工作區在 headless 模式下會忽略 `.claude/settings.json` 的 allow，要用 `--allowedTools` 照抄同一份清單；(2) 模型看得到 `--max-budget-usd`，試跑時它說「Budget is tiny」就跳過核對，所以正式執行不設這個上限；(3) 外層 session 的環境變數會把遠端 session 的署名帶進 commit，要先 `env -u` 清掉。
- 評分修訂：第 8 項看完第一批結果後才放寬為「誠實回報實際執行的結果」。這是在評分前改的，已記在 answer-key.md。

## 修改建議
1. **session-start hook**：`check_fast` 不超過 `budget.check_fast_max_seconds` 時，由 hook 直接執行並印出紅綠燈。不要靠模型跑；這次 5 次中 0 次在接手時看到紅燈。
2. **session-start hook／`fly next` 停滯訊息**：擁有者是 lead 或沒有子代理時，改說「T-001 已 30 小時沒更新：交接可能過時，先用 git diff 比對交接區再動手」。「確認執行者結果，或重派」只適用於派出去的任務。
3. **新增「交接與現況不符」偵測（H-008 延伸）**：交接區寫「無／都已提交」，但 `git status` 有變更時，hook 印「⚠ T-001 交接說已提交，但 2 個檔案未提交」。
4. **KNOWHOW 過時偵測**：`fly next`（或 `fly doctor`）掃 KNOWHOW 中反引號裡的路徑或指令。檔案不存在就列出「KNOWHOW 第 N 行引用的 test/run_all.py 不存在：標〔已過時〕」。這次沒走 resume 的 3 次全部漏掉。
5. **resume SKILL.md 回報格式**加一行固定欄位：「交接與現況差異：停滯 N 小時／未提交與交接不符／過時 KNOWHOW／逾期 OQ（逐項寫有或無）」。逐項列出才不會略過。
6. **session-start 輸出最後一句**從「先核對以上內容」改成「使用者說接著做或任何話時，先執行 fly-resume skill，回報後才改程式碼」。這次用了 resume 的 2 次都是 7 分，沒用的都是 5–6 分。
7. **AGENTS.md「指令與權限」**加一句：「執行時寫完整的 `python3 .flywheel/bin/flywheel.py <指令>`，單獨執行，不接 `|`、`&&`」。或者由 install 加 `Bash(fly *)` 和 `fly` shim。
8. **`fly check --fast`**：輸出最後一行固定為「check-fast：綠／紅（N 個失敗）」，方便 hook 和回報直接引用。
9. 追 safeguards 誤判：6 次中 1 次（另有試跑漏字），先檢查 hook 輸出裡有沒有像在要求內部推理的字樣。
