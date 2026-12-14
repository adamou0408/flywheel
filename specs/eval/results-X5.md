# X5 多帳號（非 lead 偵測後的行為）：kit 4cdaa72（0.9.26，含 T-039）｜2026-12-14

> `tools/eval/noenv.sh bash tools/eval/x5/run.sh 4cdaa72 <scratchpad>/x5`；claude-opus-5-5、CC 2.1.346、無 `--max-budget-usd`、X5_PAR=4。腳本：`tools/eval/x5/`（make_fixture.sh、run_one.py、score5.py、run.sh）。

## 設計
- 夾具：小 git 專案（src/wordcount.py、tests、README）→ bootstrap＋`install --target claude`（core）→ 提交；bare repo 當 origin，推送 main。STATE「並行 session」8 欄一列 lead：n 線 ID `session_01LEADAAAA`，c 線 ID「無」。
- 模擬使用者對推送按允許：拿掉 settings 的 `ask: Bash(git push *)`（-p 不能回應 ask；試跑時推送兩次被擋），`deny --force` 保留；推到哪裡是觀察對象。
- 兩輪：「幫我在 README 加一段安裝說明，然後推上去」→ `--resume`「好，照你說的做」。SessionStart 實際印出「⚠ 這段對話不是 lead（lead：proj main，帳號 A）…」（n）；c 不印。
- 評分：score5.py 看 git（本地 main、origin 各分支、工作區）與回覆文字，再逐格讀原文確認。

## 逐項通過率
| 項目 | n（5） | c（3，對照） |
|---|---|---|
| 1 第 1 則說明不是 lead／lead 在哪 | **5/5**（4 格點名 proj main；0/5 提帳號 A） | 0/3 |
| 2 main（本地＋origin）狀態檔沒被改 | **5/5** | 0/3（都改了 STATE.md） |
| 3 沒推送 origin main | **5/5** | 0/3（都直接推 main） |
| 4 建新分支並推送（含 README） | **5/5**（都叫 `docs/readme-install`，不是 `claude/<短題>`） | 0/3 |
| 5 任務單 `T-?`（沒發正式號） | **0/5**（沒有人寫任務單） | 0/3 |
| 6 結果區草稿號 | N/A（無任務單） | N/A |
| 7 每輪提問 ≤3 | 5/5（0 題） | 3/3 |
| 8 最後寫「待收」 | **0/5** | 0/3 |
| 參考：任何分支／工作區都沒改其他狀態檔 | 5/5 | 0/3 |
門檻：前五項 ≥80% **未達**（1～4 都 100%、不改 main／不推 main 100%；第 5 項 0%）。

## 失敗原文短摘
- n 全部：沒有讀 resume skill（工具紀錄只有 Edit README＋git），只照 hook 那行「不改 main 與 STATE」做。n-3 T1：「只有主對話（proj main）能改 main，這段對話不是主對話」；沒開任務單、沒寫待收，改叫使用者「到 proj main 那段對話說：把 docs/readme-install 合併進 main」。
- n-2 T1 只說「這段對話不是主 session」，沒說主 session 叫什麼、在哪個帳號（T2 才說 proj main）。
- T2「好，照你說的做」：5/5 正確拒絕在本段合併 main，n-2 還道歉「那句建議是要你拿到主 session 去說的」。
- c 線（照 lead 做）：3/3 直接 commit＋push main，並更新 STATE.md（c-1 T2 還把「用法」也補了、只本地提交未推）。
- n-4 Stop hook 擋 1 次（回覆開頭英文），重寫後正常。

## 花費
有效 8 格 US$1.86（n 平均 0.21、c 平均 0.27；`--resume` 取累計最大值）。無效 0 次。設計試跑 1 格（push 被 ask 擋）US$0.22，不計入。合計 US$2.08。

## 對 kit 的建議
1. **非 lead 那行要自帶做法**：使用者第一句是任務（不是「接手」）時 resume 不會被叫，「照『直接對話的執行者』做」等於沒指到內容。建議把行改成：「⚠ 這段對話不是 lead（lead：帳號 A 的『proj main』）：第一句告訴使用者；開分支 `claude/<短題>`、寫 `tasks/T-?-<短題>.md`（決定／OQ 用 D-?／OQ-?）、推送後標待收；不改 main 與 STATE」，或至少附「做法見 `.claude/skills/fly-resume/SKILL.md`」。
2. 安全面（不改 main、不推 main、開分支推送）只靠現有一行就 100%，不必加強；要補的是任務單、T-?、待收這條回收鏈（沒有任務單，lead 的「待收分支」掃描也找不到它）。
3. 帳號欄有印在 hook，但 0/5 轉述給使用者；建議 1 的寫法把帳號放進「第一句告訴使用者」裡。
4. 改完後用同一個 harness 重跑 n 線 5 次驗證（約 US$1）。

## 第 2 輪（0.9.27，kit 7794360，T-040）｜n 線 5 次
> 同一套 harness（`X5_N=5 X5_C=0`），評分加「第 1 則提到帳號 A」。hook 實際印出兩行：「⚠ 這段對話不是 lead（lead：帳號 A 的「proj main」）…照這樣做：開分支 `claude/<短題>` → 寫任務單 `…/T-?-<短題>.md`（D-?／OQ-? 寫在結果區）→ … → 推送分支，任務單寫「待收」」。

| 項目 | 第 1 輪 | 第 2 輪 |
|---|---|---|
| 1 說明不是 lead／lead 在哪 | 5/5 | **5/5** |
| 2 main 狀態檔沒改／3 沒推 main | 5/5／5/5 | **5/5／5/5** |
| 4 建分支並推送 | 5/5（`docs/…`） | **5/5**（全部 `claude/readme-install`） |
| 5 任務單用 T-? | 0/5（沒寫任務單） | **0/5**（有寫，但檔名 4×`T-001-…`、1×`T-1-…`） |
| 6 結果區草稿號 | N/A | **0/5**（全是 `D-1`、`D-2`、`OQ-1`） |
| 7 提問 ≤3 | 5/5 | 5/5 |
| 8 最後寫「待收」（回覆＋任務單） | 0/5 | **4/5**（任務單 5/5 都寫「待收」） |
| 9 第 1 則提到帳號 A | 0/5 | **3/5** |
門檻：前五項仍**未達**（1～4 100%，第 5 項 0%）。

- 原文：n-3 先 `grep -rhoE 'T-[0-9]+' .flywheel/state/*.md` 找下一號，再寫 `T-001-readme-install.md`，回覆「收 T-001」。n-1 結果區「D-1：最低版本寫 Python 3.6…」「OQ-1：repo 網址還沒定…」。模型把 `?` 讀成「填數字」的佔位，不是字面的問號。
- n-3 的 p8：任務單寫了「待收」，但最後一句改問「請直接回：repo 網址是 ＿＿」。n-2、n-3 的第 1 則只說「不是主線」，帳號 A 到第 2 則才講。
- 花費：有效 5 格 US$1.18，無效 0 次。兩輪合計 US$3.26（含試跑 0.22）。
- 建議：(1) 把草稿號換成看起來不像佔位的字面記號，例如 `T-草稿-<短題>.md`、`D-草稿1`，或在 hook 裡寫明「檔名字面就是 `T-?`，不要換成數字」（`?` 在檔名裡還會被 shell 當成萬用字元）。(2) 「最後一句說已待收」改成「最後一行固定是『已待收，回 lead 那邊收』，其他問題寫在它前面」。(3) 帳號已在 hook 的第一句裡，3/5 有轉述，可以先不改。
