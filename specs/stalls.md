# 飛輪會停下來等人的地方（T-109 盤點）

> 類型：盤點與對策清單｜讀者：lead（照表開對策任務）｜追溯：D-143、D-243、adam 2026-12-20「ai 的開發飛輪會暫停的地方要打通」
> 資料範圍：LEDGER（到 2026-12-20）、KNOWHOW、OQ、DECISIONS（D-143 以後與相關舊決定）、tasks/archive 與 T-1*、results-X6-round8、CHARTER、agents-block。
> 原則：打通做法優先放進程式（`flywheel.py` 子指令、hook）或排程（D-243 巡檢），**不新增 kit 規則行**（已在上限 1063）。

## 結論（一句話）

停頓的大宗不是「等使用者」，而是**等 lead 醒著**：子 session 出錯、待收、驗收退回、OQ 逾期、main 紅燈，全都要 lead 被人叫醒才會往下走。最簡單的總解是做一支 `fly patrol` 程式，讓 D-243 每小時巡檢照它的輸出逐項處理，lead 不必在場。

## 停頓清單

| # | 停下來的情況 | 等誰 | 證據 | 次數 | 最簡單的打通做法（程式／排程） | A 級？ | 優先序 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 週額度用完，所有子 session 同時失敗（usage_limit_reached），不發通知 | lead（被人叫醒） | KNOWHOW.md:130；DECISIONS.md:249（D-243）；T-039 第 12 行（額度用完換帳號） | ≥1 次全面停擺（12-19 13:21 起） | D-243 巡檢已處理。補：`fly patrol` 印出「failed 的子 session＋其任務單＋分支最後提交」，巡檢逐一 `send_message` 叫它接著做；額度未重置時巡檢只記一列，不重試 | 否（D-243 已授權） | P1 |
| 2 | 子 session 出錯或做完沒通知（send_message 沒送到、跨帳號送不到），任務單停在「待收」沒人收 | lead | KNOWHOW.md:130；T-039 第 12 行（帳號間 session 工具不通，只剩 git 共用）；STATE 開場「待收的先驗收」需 lead 主動看；T-018（卡住或沒回報的任務單，只在開工時提醒） | ≥1（12-19 全面）；跨帳號事故 1 | `fly patrol` 掃 `origin/claude/*` 分支上的任務單：狀態「待收」→ 列入「待驗收」；狀態「進行中」且分支超過 N 小時沒新提交 → 列入「卡住」。巡檢對待收的直接開驗收員（照 verify），卡住的 send_message；跨帳號只靠 git，所以以分支掃描為準，不靠通知 | 否 | P1 |
| 3 | lead 被壓縮或換線後接不回；換 lead 後巡檢排程仍綁舊 session | 使用者（開新對話、叫醒） | INBOX 原話經 T-022 第 8 行（「上一個 main 卡住在沒有技能換線…沒有把 session 收掉」）；KNOWHOW.md:132（換 lead 要改綁排程）；OQ.md OQ-011 答案（C：main 斷掉也遇過） | ≥2 | session-start hook：比對 STATE「並行 session」lead 列的 session ID 與看門狗列登記的綁定 session ID，不同就在開場第一段印「巡檢排程還綁在舊 lead，先 update_trigger」；`fly watchdog-prompt` 輸出加一步「自己不是 STATE 的 lead 就只交接、不派工」 | 否 | P1 |
| 4 | 等使用者回 OQ／決策（可逆的也在等） | 使用者 | LEDGER 問使用者欄合計 42（`fly status` 成本行）；OQ.md OQ-018～020 期限 1 小時（D-135）；OQ.md 全部 OQ 都要人回（無一筆 assumed） | 42 次提問；OQ 20 筆 | D-135 已定「可逆的 1 小時逾期照預設」，但標 `assumed` 要 lead 在場。`fly patrol --apply` 把逾期且類型非「不可逆／花錢」的 OQ 狀態改 `assumed`（只改狀態欄，符合只增不改），並印出受影響任務單，巡檢照預設續派 | 否（D-135 已授權） | P1 |
| 5 | 權限確認：lead 或執行者寫設定檔被權限擋、或跳確認框等人按 | 使用者 | results-X6-round8.md:55、:205～206（S02-2、S03-2 Edit `project.json` 被拒 → fly check 3，卡住）；STATE「下一步 0」（auto mode 下確認框行為與預期不同）；T-097 R1（「被權限擋下」要報） | X6 第八輪 2/6 格；本機 ≥1 | 已有 `fly set-check`（D-230）。補：凡 kit 要求 AI 改的設定（`assist`、`autonomy`、`commands.*`）都給 `fly set <鍵> <值>` 子指令，走既有 `fly` 權限，不需 Edit；巡檢開子 session 時 `create_session` 帶與 lead 相同的 `permission_mode`（寫進 `fly watchdog-prompt` 與任務單範本產生器，不是規則行） | 否 | P2 |
| 6 | 需要使用者的帳號或裝置（本機實測、外部服務帳號、多帳號） | 使用者（動手，不是決定） | STATE「下一步 0～1」本機實測從 12-13 掛到現在（H-001 PreCompact、H-002 確認框）；X6 第八輪 S09-4～7 一直帶他開 LINE 帳號、使用者放棄（results-X6-round8.md:141）；T-039 多帳號 | 本機實測 1 項掛 7 天；X6 S09 放棄 4 格 | 產品面已有替身（H-017、D-238、Stop hook 擋連兩則教申請帳號）。kit 自身：`fly pending` 增加「要你動手」一類，把所有本機實測步驟合成一張清單（一次做完、一次回報），STATE 不再逐項掛；能在雲端模擬的（Linux 上的 hook 行為）先由巡檢跑，只留真的要 Windows／本機的 | 否（要他動手；排時間是他的事） | P2 |
| 7 | 驗收退回循環：每次退回都要 lead 讀結論、再派一次 | lead | LEDGER 退回欄合計 59（`fly status` 61 含更正）；T-082 退回 5、T-104 4、T-106 3、T-017 3；D-241（門檻事後才改，T-104 第三輪） | 59～61 次 | `fly patrol` 讀任務單「驗收」區：結論「退回」且執行者分支沒有更新的提交 → 巡檢把退回原因 send_message 給原執行者（lead 的代理動作，agent 間仍不直接對話）；同一張退回 ≥3 次時改列「要 lead 縮範圍」，不再自動送回。門檻寫在任務單開工前（派工產生器帶「驗收門檻」欄），避免事後改門檻再跑一輪 | 否 | P1 |
| 8 | 合併衝突（並行分支都改 `tools/test.sh` 尾端、VERSION、生成檔） | lead（手動合） | KNOWHOW.md:92（T-059 三版合併做法）；T-106 交接（test.sh 衝突已解）；T-060 第 70 行（預告衝突點）；T-099 交接 | ≥3 | 程式化：`tools/test.sh` 改成依序執行 `tools/test.d/T-xxx.sh`，各任務只新增自己的檔，不再搶同一行尾；`.gitattributes` 對 SHA256SUMS、BOOTSTRAP.md、manifest 設 `merge=ours`，合併後一律 `fly gen` 重建；VERSION 由 `fly gen` 取「各分支最大值＋1」 | 否 | P2 |
| 9 | main 斷掉（main 上 `fly check` 紅），所有分支合併後都紅、執行者以為是自己弄壞 | lead | git 7f88e55（`fly gc` 歸檔任務單後 T-087 段紅）；T-099 交接第 72 行；OQ.md OQ-011 答案（main 斷掉也遇過） | ≥1（7f88e55）；使用者自述多次 | `fly patrol` 在 `origin/main` 的乾淨 worktree 跑 `fly check --fast`，紅了就印「main 紅：<哪段>」，巡檢開修 main 的任務單排最前；`fly lead-check` 已在推 main 前跑，維持 | 否 | P1 |
| 10 | 不穩定紅燈（高負載逾時、hook 測試時序），驗收員卡住或誤退回 | lead／驗收員 | KNOWHOW.md:87、:91 | ≥2 類 | `fly check` 對失敗段自動重跑一次，重跑轉綠就標「不穩定」不算紅（並記一列到 run/flaky.log 給 retro）；巡檢錯開派驗收員的時間 | 否 | P3 |

## 優先序理由

- P1（#1、#2、#3、#4、#7、#9）：同一支 `fly patrol` 程式＋D-243 已在跑的排程就能全部接上，不新增規則行、不花新授權；等的都是 lead，正好是 D-243 要拿掉的。
- P2（#5、#6、#8）：要改程式結構（設定子指令、test.d 拆檔、pending 分類），範圍較大；#6 最終仍要使用者動手，只能壓成一次。
- P3（#10）：發生時多半重跑就過，損失小。

## 建議的對策任務切法（給 lead）

1. `fly patrol`（唯讀＋`--apply` 只改 OQ 狀態欄）：#1、#2、#4、#7、#9 的偵測；`fly watchdog-prompt` 改成「跑 `fly patrol`，照輸出逐項做」。一張任務單。
2. session-start 綁定檢查與巡檢的 permission_mode：#3、#5 後半。小任務。
3. `fly set <鍵> <值>`：#5 前半。小任務。
4. test.d 拆檔＋gitattributes＋VERSION 取最大：#8。中任務，需和所有進行中分支錯開（會動 test.sh 結構）。
5. `fly pending`「要你動手」清單：#6。小任務。
6. `fly check` 失敗段自動重跑：#10。小任務。

## 推測（沒有直接證據，不列入上表）

- 巡檢本身也會碰到週額度：lead session 額度用完時排程照樣觸發但無法執行，要等重置。推測影響小（重置後下一次巡檢就接上），不另做。
- 雲端容器被回收、沒推的工作不見（OQ-011 的 A）：使用者勾選過，但盤點範圍內沒找到實際遺失的紀錄；handoff 已要求每步推送（T-020 R5）。
- 並行到上限而排隊（D-176、D-177 定義了「無故排隊」量法）：沒有找到排隊時數的實測數字，可能存在但量級不明；`fly patrol` 可順便印出「等：」為空且超過 1 小時沒開工的任務單。
- 規則本身造成的等待：agents-block 要求「需要他做事或做決定時，最後一行給一個建議」與 OQ 帶預設，本身不造成停頓；但「寫的人不自己驗收」「agent 之間不直接對話」讓每次交接都繞經 lead，是 #2、#7 的根因。不改規則，靠巡檢代 lead 轉送即可。
