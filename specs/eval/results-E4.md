# E4 skill 觸發精準度（H-006 P3）結果｜2026-12-12

> harness：`tools/eval/e4/`（`run.sh [skill,...]` 可指定子集重跑；`cases.tsv` 情境、`make_fixture.sh` 夾具、`score.py` 自動評分）。
> 環境：fly 0.9.13、Claude Code 2.1.346、模型 claude-opus-5-5、`claude -p --permission-mode acceptEdits --strict-mcp-config`，每句從乾淨夾具副本跑 1 次（n=1，有雜訊）。
> 夾具：空 git 專案 → bootstrap → `install --profile full --target claude` → 放入「開發到一半」狀態（STATE、H-001 L1、OQ-001 open、T-001 進行中、上手練習全勾）。

## 結果（第 1 輪 max-turns 3，24 句；第 2 輪 max-turns 5，只重跑沒滿分的 4 個 skill）

| skill | 召回 R1 | 召回 R2 | 誤觸發 | 混淆 | 沒觸發時實際怎麼做 |
| --- | --- | --- | --- | --- | --- |
| handoff | 2/2 | — | 0/1 | 無 | — |
| inbox-triage | 2/2 | — | 0/1 | 無 | — |
| example-mapping | 2/2 | — | 0/1 | 無 | — |
| teach | 2/2 | — | 0/1 | 無 | — |
| resume | 1/2 | 1/2 | 0/1 | 無 | 「我回來了」：自己讀檔、照 brief 格式回報（行為對） |
| brief | 1/2 | 1/2 | 0/1 | 無 | 「跟老公報告」：直接寫出 brief 格式（行為對） |
| decision-card | 0/2 | 1/2 | 0/1 | 無 | 「要不要收手續費」：直接給建議，沒做成讓使用者選的卡 |
| oq | 0/2 | 0/2 | 0/1 | 無 | 照 OQ 規則口頭回答預設與期限，沒呼叫 skill（行為大致對） |

- 合計：R1 召回 10/16、誤觸發 0/8、混淆 0；R2 召回 3/8、誤觸發 0/4。兩輪結果相同處多，同一句兩次結果不同只有 decision-card-2。
- 結論：**精準度高（從未誤觸發、從未觸發錯 skill），召回偏低且集中在 oq、decision-card**。resume、brief 的「漏」多半是 SessionStart hook 已注入 STATE 並要求「用 brief 格式回報」，模型不需要 skill 就做對了；應改量「行為」而不是「有沒有呼叫 Skill」。

## 花費

| 項目 | US$ |
| --- | --- |
| 冒煙 1 句＋試跑 3 句 | 0.60 |
| 第 1 輪 24 句 | 3.83 |
| 第 2 輪 12 句 | 2.10 |
| 合計（上限 8） | **6.53**（每句約 0.13–0.21） |

## 干擾與發現

1. **`install` 的 `--target auto` 在沒有 `.claude/` 的新專案判成 generic，不裝任何 skill**；照「bootstrap → install --profile full」做完 `.claude/skills/fly-*` 不會出現，要加 `--target claude`。H-006 P3 的前提就不成立，建議另開任務檢查偵測邏輯（本實驗不改 kit）。
2. Stop hook：`-p` 執行時環境層沒有額外 Stop hook，只有 fly 自己的（exit 0，沒干擾）；但跑到 `error_max_turns` 結束的 session 不觸發 Stop hook（R1 24 句只觸發 9 次）。
3. 未信任的工作目錄會忽略 `permissions.allow`（stderr 警告），不影響 Skill 工具。
4. 環境另有約 140 個 plugin skill 一起列出，清單會把 description 截斷在約 60 字並加「…」；只有前段會被模型看到。
5. 情境偏差：example-mapping-1 用了「舉例子」字面詞，召回可能被高估。

## 從未觸發：oq（0/4）；幾乎不觸發：decision-card（1/4）

- oq 的 description 開頭是「出現還沒有答案的問題」，抽象且用內部詞 OQ；使用者實際說的是「我還不確定」「要問別人」「還有哪些沒回答」。AGENTS.md 的 OQ 段落已夠模型直接處理，skill 顯得多餘。
- decision-card 開頭是「需要使用者做 A 級決策」，「A 級」是 kit 內部分級；加上 UserPromptSubmit hook 每輪提醒「只有 A 類才問使用者」，模型傾向自己給建議。

## description 改寫建議（原則：前 60 字放使用者原話，內部詞往後放）

- **oq**：「使用者說『不確定』『要問一下別人』『還沒想好』，或問『還有哪些問題沒回答、快到期』時使用；你遇到只有使用者能答的問題也用。記成待確認問題（OQ），附預設答案與期限，工作照預設繼續。」
- **decision-card**：「使用者問『要不要…』『先做 A 還是 B』『該不該收錢、花錢、對外承諾』時使用，或要定方向、範圍、優先順序、不可逆的事（A 級決策）。不要直接替他決定：做成決策卡，列選項、各自結果、建議與期限。」
- **resume**：「使用者說『我回來了』『上次做到哪』『你接手看看』，或 session 開始、對話被壓縮後使用。從檔案重建現況，核對 repo 實際狀態，回報後才開始工作。」
- **brief**：「使用者問『現在怎樣』『進度』『幫我跟別人報告』，或每段工作收尾時使用。固定格式、12 行以內、圖表優先，30 秒看完。」

## 下一步

1. 改寫後的 description 放進夾具副本（不動 kit）跑 A/B：`FIXTURE=<改過的夾具> tools/eval/e4/run.sh oq,decision-card,resume,brief`，每句 ≥3 次。
2. 評分加「行為」指標（OQ.md 有沒有新列、有沒有給選項讓使用者選），與 skill 呼叫分開算。
