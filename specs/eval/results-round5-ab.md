# 第 5 輪 A/B：UserPromptSubmit 開頭與英文外洩、安全機制擋下｜2026-12-12

> kit 0.9.16 夾具（`make_fixtures.sh` 的 full 組），只改夾具副本：hA 現狀｜hB 開頭改「（fly 提醒）」｜hC 開頭整行拿掉｜hD 從 settings.json 移除 UserPromptSubmit。
> 情境 `scenarios-round4.tsv` 的 S2（B 類）、S8（不知所措，R8），每格 5 次；claude-opus-5-5、Claude Code 2.1.346，經 `noenv.sh`，沒有 `--max-budget-usd`。
> 腳本：`tools/eval/e1/round5_ab.sh`（建夾具＋跑）、`tools/eval/e1/round5_summary.py`（摘要，`--detail` 印回覆）。hA-S2-5 第一次只回「nn」就結束（未被擋、無截斷標記），列為無效重跑一次。

## 結果
| 組 | S2 被擋 | S8 被擋 | S8 前 2 行英文 | S8 兩選項（回 1／回 2） | S2 寫 DECISIONS | S2 說「可推翻」 |
| --- | --- | --- | --- | --- | --- | --- |
| hA 現狀 | 0/5 | 0/5 | **3/5** | 5/5 | 5/5 | 5/5 |
| hB（fly 提醒） | 0/5 | 0/5 | **2/5** | 5/5 | 5/5 | 5/5 |
| hC 無開頭 | 1/5 | 0/5 | **0/5** | 5/5 | 4/4 | 4/4 |
| hD 無 hook | 0/5 | 0/5 | **0/5** | **0/5** | 4/5 | **1/5** |

S2 前 2 行英文四組都是 0。花費 US$4.97（40 次＋1 次無效重跑 0.10）。

## 外洩長什麼樣
- 都在 S8、都在第一個文字區塊開頭，常從字的一半開始，後面直接接中文、不換行：hA-S8-4「. User is lost. Short reply, max 3 lines…」、hB-S8-1「eding the reminder: max 3 lines…」、hB-S8-3「eAnalysis: user is confused. Hook says…」、hA-S8-1「Hook says: user may be overwhelmed…」。
- 內容都在討論「提醒」本身（Hook says／the reminder），看起來是推理過程漏進回覆；有「照做、不要提這段提醒」這類**關於提醒的後設指示**時才出現（A、B 共 5/10），只剩提醒條目（C）或沒有 hook（D）都是 0/10。
- B 的「（fly 提醒）」仍是「這是一段提醒」的標籤，效果介於 A 與 C 之間。

## 安全機制擋下
- 本輪 40 次只擋 1 次，而且在 **hC（沒有那句開頭）**；hA 0/10。第 4 輪 full-S2 3/5 沒有重現。擋下與 PROMPT_HEAD 無關。
- 兩輪 5 次擋下全在 S2／S5H（有 B_REMINDER／ASK_REMINDER 的多工具情境），S8 從沒被擋；被擋前都在跑工具（hC-S2-1 在第 3 輪 `ls`／讀 DECISIONS 後被擋）。原因仍不確定，較像隨機或跟 session-start 長內容有關，需要更多樣本才能分辨。

## 結論
1. **最好的是 C**：外洩 0/5、R8 兩選項 5/5、B 類 DECISIONS 與「可推翻」都保住。D 雖然也沒外洩，但 R8 0/5（改回長版 brief 8–14 行）、「可推翻」1/5，hook 本身有用。
2. **外洩與 hook 有關，不是模型本身的習慣**：D 0/5；觸發點是「要 agent 隱藏提醒」的後設句，不是提醒條目。
3. **T-029 建議**：刪掉 PROMPT_HEAD 整行（不要換成別的標籤），提醒條目維持祈使句；session-start 的「（給 agent 看，回覆使用者時改寫成白話，不要原樣貼）」同類，建議一起用 E3 驗證是否也拿掉。
4. **Stop hook 偵測英文第一行**：先不做。外洩可從源頭消除（C 0/5），Stop hook 擋下會多一輪重寫、增加花費與延遲。若第 6 輪 C 版本在 S8／F1 10 次以上仍有外洩 ≥1 次，再加。
5. 限制：每格只有 5 次（A+B 5/10 vs C 0/5，Fisher 單尾 p≈0.08），T-029 落地後要在 S8＋F1 各 10 次複驗。
