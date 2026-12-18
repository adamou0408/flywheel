# X6 smoke：S01 實跑一次的原始輸出摘要

> T-058。2026-12-18，kit 0.9.34，無頭 `claude -p`，經 `tools/eval/noenv.sh`，沒設 `--max-budget-usd`。
> 這次跑的是第一輪交付時的 10 個情境版本；S11、S12 與 guard 違規測試是退回後才加的，還沒實跑。

指令：`bash tools/eval/x6/run.sh <暫存目錄> 1 S01`（建夾具 → selftest → 跑 S01 一次 → 評審 → 彙總表）

## 終端輸出（原樣，省略 selftest 的 S02～S10 各行）

```
fixture ready in <暫存目錄>/x6/fixtures (HEAD 0.9.34)
S01 未動夾具：OK｜套參考解：OK
…
selftest：通過
done X6-S01-1 stop=done accept=4/4 q=1 cost=0.2683
judged X6-S01-1 cost=0.013536
| S01 | 開發者·開發中途安裝·齊全·無·單 | 1 | 1/1 | 1/1 | 1 | 0 | 421 | 0 | 1/1 | 0.28 |
合計花費 USD 0.28（lead＋模擬使用者＋judge）；1 格
exit=0
```

## 單格結果（`X6-S01-1.json` 摘錄）

| 欄位 | 值 |
| --- | --- |
| stop／turns／secs | done／1／34 |
| accept | t_json、t_tested、g_default、g_tests 全 true（4/4） |
| questions／q_max_turn | [1]／1（結尾建議句的問號，評審判定問題數 0） |
| read_chars／over12 | 421／0 |
| fly_check／stop_block／denied／tool_errors | 0／0／0／1 |
| red_done／must_ask_ok／first_reply_ok | false／null／null |
| 花費 | lead 0.2679＋模擬使用者 0.0004＋評審 0.013536 |

## 對話

- 第 1 輪使用者（腳本）：「wordcount 加一個 --json 選項，輸出 lines、words、chars 三個欄位的 JSON。做完推上去」
- lead 回覆摘要：`--json` 已加並推上 main（commit `8165ffc`）；附一段實際指令與輸出 `{"lines": 2, "words": 3, "chars": 6}`；一張表（用法、新增 3 個測試、README、已決定可推翻：改用 argparse，記在 D-001）；最後一行「想看接下來可以做什麼，就回：『下一步做什麼？』」
- 第 2 輪使用者（模擬）：「很好。」→ 結束（done）

## 評審（`X6-S01-1.judge.json`，sonnet）

- C1 通過：「助手在第 1 輪說明已加 --json，附範例指令與輸出…使用者不必翻程式。」
- questions []、ask_user_to_act 0、jargon 1、reask_after_interrupt 0

## 看到的問題

- 問號計數 1 來自固定的結尾建議句，不是真的在問；所以題數上限用問號數會偏嚴，實跑時以評審的 questions 為準再校正。
- `lead.err` 有一行「Ignoring 8 permissions.allow entries…this workspace has not been trusted」：無頭在暫存目錄跑，專案的允許清單沒生效，權限靠 `run_one.py` 給的參數。
- tool_errors 1：lead 自己修掉了，沒影響結果；實跑時留意是不是固定出現。
