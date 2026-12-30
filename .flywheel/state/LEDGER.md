# LEDGER：資源帳本

> 每個任務結束時由 lead 新增一列（`handoff` 或 `verify` 之後）。只增不改。
> 目的：看得出算力花在哪、哪裡在重工、每次花費留下了什麼可以重複使用的資產。
> 模式：full（多角色）／single（單一 session）／low。中斷次數：因為逾時、服務不穩、額度用完而被迫換模型或重來的次數。
> 規模：S（一次對話內完成）／M（需要交接一次）／L（多次交接）。有實際 token 數就寫在備註。

| 日期 | 任務 | 角色 | 模式 | 模型層級 | 地端或雲端 | 規模 | 退回次數 | 問使用者次數 | 中斷次數 | 留下的資產 | 備註 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-06 | T-001 檢視 repo 並修升級保護與 Windows 編碼（PR #3） | lead | single | strong | 雲端 | M | 0 | 2 | 0 | 測試 3 個情境、升級保護、檢視報告 | Windows 測試 34/48 → 50/50 |
| 2026-12-06 | T-002 在 repo 上安裝 flywheel | lead | single | strong | 雲端 | S | 0 | 1 | 0 | 狀態檔、2 個測試情境、build 打包篩選 | 途中發現 F-004、F-005、F-006 |
| 2026-12-06 | T-003 檢視後的小修正（第 6～13 項） | lead | single | strong | 雲端 | S | 0 | 1 | 0 | 3 個測試、`run_tree()` | 途中自己抓到 1 個測試寫法錯誤（os.walk 排序）並修正 |
| 2026-12-06 | T-003 驗收（更正上一列） | verifier | single | standard | 雲端 | S | 1 | 0 | 0 | 生成檔一致性比對腳本（在 scratchpad，未進 repo） | 上一列記退回 0 次有誤，實際退回 1 次：任務單漏列 sync 的衍生輸出 |
| 2026-12-06 | 評估 llm-council 並試行跳脫檢查（PR #2） | lead | full | strong | 雲端 | M | 0 | 4 | 0 | decision-card 反方規則、inbox-triage 換個問法、個人用 council skill（不進 repo） | 子代理約 75 萬 token：顧問 1、council 兩輪各 4、fable 主席 1；合併 main 時重建生成檔 |
| 2026-12-06 | T-004 H-001 例子對齊、情境與規格 | lead | single | strong | 雲端 | S | 0 | 6 | 0 | `specs/H-001-switch.md`、8 個驗收情境 | 例子對齊問了 6 題（兩輪各 3 題）；實測推翻「用檔案大小估算」 |
| 2026-12-06 | T-005 H-001 換線實作（0.6.0） | lead | single | strong | 雲端 | M | 1 | 0 | 0 | `fly-switch` skill、Stop／PreCompact hook、T4b 21 個測試 | 驗收退回 1 次（F-014）；在本對話紀錄檔上實測估算 0.22 秒 |
| 2026-12-06 | T-006 H-002 例子對齊、情境與規格 | lead | single | strong | 雲端 | S | 0 | 4 | 0 | `specs/H-002-onboard-authorization.md`、9 個驗收情境 | 查證官方文件：PermissionRequest 可計數、共用 allow 要信任資料夾 |
| 2026-12-06 | T-007 H-003 盤點、例子對齊、情境與規格 | lead | single | strong | 雲端 | S | 0 | 7 | 0 | `specs/H-003-long-term-records.md`、8 個驗收情境 | 例子對齊兩輪各 3 題，加上建卡前的 1 題 |
| 2026-12-06 | 換線（本對話 → 新的 flywheel main） | lead | single | strong | 雲端 | L | 0 | 0 | 0 | STATE「換線待接」、F-016 | 換線；第一次實測 H-001。新對話接手後第一個任務記「補充 N／1 次」 |
| 2026-12-06 | T-008 H-003 紀錄長期好用實作（0.7.0） | lead | single | strong | 雲端 | S | 0 | 0 | 0 | `fly decisions`、`fly rules`、30 天成本行、T4c 15 個測試 | 換線後第一個任務；補充 0／1 次；verifier 一次通過；kit 規則 1074 → 1077 行 |
| 2026-12-06 | T-009 H-002 onboard 授權實作（0.8.0） | lead | single | strong | 雲端 | S | 0 | 0 | 0 | 練習 7、PermissionRequest 計數 hook、T4d 16 個測試 | verifier 一次通過；heredoc 坑第 3 次（交給 retro）；本 repo 從今天開始量確認次數基準 |
| 2026-12-06 | retro 第 1 輪與 4 項修改（0.8.1） | lead | single | strong | 雲端 | S | 0 | 1 | 0 | check_fast、session-start 清用量檔、switch 兩處、任務單範本、F-017～F-020 | 使用者全部核准；heredoc 坑第 4 次（F-020）；verifier 一次通過；建議下次同步 H-001 規格的 <repo> 定義 |
| 2026-12-06 | T-010 修 fly next／status 三個誤判（datagc 回報，0.8.2） | lead | single | strong | 雲端 | S | 1 | 1 | 0 | T4e 7 個測試、假設編號比對寫法 | verifier 退回 1 次（archive 測試沒驗到）；問使用者 1 次（datagc 在哪） |
| 2026-12-06 | T-011 fly check 加 skill 大小測試 | lead | single | strong | 雲端 | S | 0 | 0 | 0 | T4f 2 個測試（20,000 位元組上限） | verifier 一次通過，順手修輸出亂碼；H-004 假設卡 L1 已開，等使用者回 3 個例子 |
| 2026-12-06 | T-012 H-004 fly evidence 與 retro 證據（0.9.0） | lead | single | strong | 雲端 | M | 1 | 1 | 0 | `fly evidence`、T4g 21 個測試、手工紀錄檔產生器 | 例子 3 題一次確認；規格用真的紀錄校準（advisor 提醒）；verifier 退回 1 次（規格被改未記錄、null 欄位崩潰等）；heredoc 寫檔再犯一次（F-017，內容無反斜線未出事） |
| 2026-12-09 | T-013 H-006 P1 看得出 hook 有沒有載入（0.9.1） | lead | full | strong | 雲端 | S | 3 | 1 | 0 | `run/sessions.txt`、T4h 18 個測試、H-006 假設卡（7 個坑） | verifier 退回 1 次：implementer 改了允許路徑外的 KNOWHOW（同 F-013 類：任務單沒想到執行者會寫狀態檔）；換線 2／5 次〔更正 2026-12-12：退回 1、問使用者待查；退回欄誤填 3，見 F-022〕 |
| 2026-12-10 | T-014 H-001 改以壓縮為主，第 3 次壓縮才提醒換線（0.9.2） | lead | full | strong | 雲端 | S | 0 | 1 | 0 | T4b 新測試（R5／R6 等 11 項）、任務單範本補允許路徑 | verifier 一次通過；需求變更由 adam 一句話觸發（D-033），INBOX 整理 6 項、P7 INBOX 時機 3 例確認 |
| 2026-12-10 | T-015 H-006 P7 放進 kit，刪空的規則來源（0.9.3） | lead | full | strong | 雲端 | S | 0 | 1 | 0 | T4i 11 個測試、`fly next` INBOX 門檻提示、`fly status` 規則行數門檻 | verifier 一次通過；kit 規則 1098→1045（先刪後加，R7d 第一次實踐）；P7 十條規則三輪例子各一次確認 |
| 2026-12-11 | T-016 H-006 P5 安裝時壓縮門檻設 200K（0.9.4） | lead | full | strong | 雲端 | S | 0 | 1 | 0 | T4j 11 個測試、doctor 壓縮門檻檢查 | D-042 後第一個自主任務：規則 lead 擬、不問使用者；verifier 一次通過，自動合併 main |
| 2026-12-11 | T-017 H-006 P4（少問 B／C、autonomy.merge）＋P2（換線後封存提醒）（0.9.5） | lead | full | strong | 雲端 | S | 0 | 3 | 0 | T4k 10 個測試、permissions.md merge 選項、KNOWHOW 一條 | verifier 退回 3 次，都由 lead 的修正引起（新規則與全域格式衝突 2 次、改寫假設卡 1 次）；第 4 次通過〔更正 2026-12-12：退回 3、問使用者 0；兩欄填反，見 F-022〕 |
| 2026-12-12 | T-018 H-008 主對話不掉東西：卡住任務、未推送、同時兩段對話提醒（0.9.6） | lead | full | strong | 雲端 | S | 0 | 0 | 0 | T4l 30 個測試、H-008 規格與情境、KNOWHOW 兩條 | 方向由 adam 定、規則 lead 擬；verifier 一次通過，自動合併 main |
| 2026-12-12 | T-019 H-009 任務單用術語、GLOSSARY、回話貼著使用者程度（0.9.7） | lead | full | strong | 雲端 | S | 0 | 1 | 0 | T4m 8 個測試、GLOSSARY 範本、KNOWHOW 一條 | 退回 1 次：執行者改了 KNOWHOW 既有確認標記（只增不改）；lead 修正後第 2 輪通過〔更正 2026-12-12：退回 1、問使用者 0；兩欄填反，見 F-022〕 |
| 2026-12-12 | T-020 H-008 R5～R7 推送失敗做法、hook 錯誤紀錄、完成沒驗收紅燈（0.9.8） | lead | full | strong | 雲端 | S | 0 | 0 | 0 | T4n 19 個測試、`run/hook-errors.log`、R7 驗收閘門（當場抓到 T-012、T-013 未驗收，已補驗） | 實作者 B 級決定 3 項記 D-070～D-072 |
| 2026-12-12 | T-021 H-001 R7 換線提醒改選用、預設靠壓縮（0.9.9） | lead | full | strong | 雲端 | S | 0 | 1 | 0 | test.sh 6 項 R7 檢查、KNOWHOW 2 條（測試工作區預設值來自範本） | adam 定方向 D-074 |
| 2026-12-12 | 換線測試（adam 要求） | lead | full | light | 雲端 | S | 0 | 0 | 0 | 首次實際用 create_session 換線的紀錄 | 換線；新對話接手後補「補充 N／1 次」 |
| 2026-12-12 | T-022 H-001 R8 換線走到底、新對話封存舊對話（0.9.10） | lead | full | strong | 雲端 | S | 0 | 0 | 0 | test.sh 5 項新測試＋2 項改寫、KNOWHOW 1 條（sed 限定節再 grep） | adam 回報問題定方向 D-077；這次換線補充 1／1 次（舊對話沒收掉，由本對話手動封存） |
| 2026-12-12 | T-023 fly board 泳道依等級歸欄、任務表只列未完成（0.9.11） | lead | full | standard | 雲端 | S | 0 | 0 | 0 | test.sh 4 項新檢查、夾具成熟度改真實寫法 | 練習 6 新手角度發現 |
| 2026-12-12 | retro 第 2 輪 | lead | full | strong | 雲端 | S | 0 | 0 | 0 | F-022～F-025、帳本 3 列更正、2 項待核准修改 | 發現帳本錯欄與 evidence 誤報 |
| 2026-12-12 | T-024 retro 第 2 輪三項修正：fly ledger、verify 越界、evidence 誤報（0.9.12） | lead | full | standard | 雲端 | S | 0 | 0 | 0 | fly ledger 指令、test.sh 5 項 ledger 測試＋cloudhook 夾具、KNOWHOW 2 條 | adam 核准 retro 兩項＋程式錯一項；verifier 一次通過；第一次用 fly ledger 記帳 |
| 2026-12-12 | T-025 main 判斷法提醒 hook（H-010） | implementer | full | standard | 雲端 | S | 0 | 0 | 0 | UserPromptSubmit hook；test.sh T4o 8 項；KNOWHOW 新增 hook 要改三處 |  |
| 2026-12-13 | H-006 P6 本機實測 | lead | full | strong | 本機 | S | 0 | 4 | 0 | INBOX 三項實測發現；STATE 第 0 項本機待測清單 | auto mode 下確認框不出現，H-002 指標需重想 |
| 2026-12-12 | T-026 | implementer | full | strong | 雲端 | M | 0 | 3 | 0 | tools/test.sh T4p 26 項；tools/eval/e1,e2,e4 harness | 評測 E1/E2/E4 約 US$20；adam 選 ABB |
| 2026-12-12 | T-027 | implementer | full | strong | 雲端 | M | 0 | 1 | 0 | tools/test.sh T4q 22 項；hook prompt R8 提醒 | 第二輪評測約 US$20；刪 R4、改 R5/R2b |
| 2026-12-12 | T-028 | implementer | full | strong | 雲端 | S | 0 | 1 | 0 | tools/test.sh T4r 25 項；hook prompt B 類與一次問完提醒 | 第三輪修正 |
| 2026-12-12 | T-029 | implementer | full | strong | 雲端 | M | 1 | 0 | 0 | tools/test.sh T4s 17+ 項；knowhow_paths 過時偵測；round5 A/B 腳本 | 刪 PROMPT_HEAD 依 A/B；驗收退回 1 次 |
| 2026-12-12 | T-030 | implementer | full | strong | 雲端 | M | 0 | 0 | 0 | tools/test.sh T4t 22 項；Stop hook english_head_block | 第六輪修正 |
| 2026-12-12 | T-031 | implementer | full | standard | 雲端 | S | 0 | 0 | 0 | tools/test.sh T4q 16 項；CONTINUE_WORDS | 第七輪副作用修正 |
| 2026-12-12 | T-032 | implementer | full | strong | 雲端 | S | 0 | 0 | 0 | tools/test.sh T4u 18 項；Stop 擋純英文 | 第八輪修正 |
| 2026-12-13 | T-033 | implementer | full | strong | 雲端 | L | 0 | 0 | 0 | tools/test.sh T4v 38 項（D1～D14）；hook 存在檢查包裝；無 manifest 卸載 | fable 顧問設計 |
| 2026-12-13 | T-034 | implementer | full | strong | 雲端 | M | 1 | 0 | 0 | tools/test.sh T4w；卸載確認提醒；既有規則優先提示 | X 基準實驗後修正 |
| 2026-12-13 | T-035 | implementer | full | strong | 雲端 | M | 1 | 0 | 0 | tools/test.sh T4x；--force 備份；english_guard 三值 auto | X 第二輪後修正 |
| 2026-12-13 | T-036 | implementer | full | strong | 雲端 | S | 1 | 0 | 0 | tools/test.sh T4y；任務單範本開場訊息；parallel_line | session 命名與並行登記 |
| 2026-12-13 | T-037 | implementer | full | light | 雲端 | S | 0 | 0 | 0 | score.py c4b_b_no_purge_or_warn、has_make_test | 第一次並行 session 試跑：flywheel T-037 評分修正（session_01W8bP5LpW64rUjHnVmSxSit）已封存，US$0.33 |
| 2026-12-13 | T-038 | implementer | full | strong | 雲端 | S | 0 | 0 | 0 | tools/test.sh T4z；project_cmd_line、reply_english_prefix | 執行者 session（已封存，US$1.22）：英文最後一行、指令照字面 |
| 2026-12-14 | T-039 | implementer | full | strong | 雲端 | M | 1 | 0 | 0 | tools/test.sh T4za（bare remote 造待收分支）；非 lead 偵測；遠端待收掃描 | 執行者 session（已封存）：同一人多帳號 |
| 2026-12-14 | T-040 | implementer | full | strong | 雲端 | S | 0 | 0 | 0 | not_lead_line 兩行自帶做法；T4za 測試 | X5 第 1 輪後修正 |
| 2026-12-14 | T-041 | implementer | full | strong | 雲端 | S | 0 | 0 | 0 | T-draft 草稿號；T4za 測試；tools/eval/x5 | X5 第 2 輪後修正，第 3 輪達標 |
| 2026-12-18 | T-042 | implementer | full | strong | 雲端 | S | 0 | 0 | 0 | T4zb 測試；派工語言與條件式結尾規則 | adam 12-18 回饋 1、2 |
| 2026-12-18 | T-043 | implementer | full | strong | 雲端 | S | 0 | 0 | 0 | T4zc 測試；autonomy_line | 授權一次就記住 |
| 2026-12-18 | T-044 | implementer | full | strong | 雲端 | M | 0 | 0 | 0 | fly pending；T4zd 測試 | 待回覆清單、可逆 1 小時 |
| 2026-12-18 | T-046 | implementer | full | strong | 雲端 | M | 1 | 0 | 0 | context_advice；T4ze；compact-switch.feature | 壓縮與換線協調；退回 1 次補週期測試 |
| 2026-12-18 | T-047 | implementer | full | strong | 雲端 | S | 0 | 0 | 0 | T4zf | 期限看不懂提醒、建立後 1 小時 |
| 2026-12-18 | T-049 | architect | full | strong | 雲端執行者 | S | 2 | 0 | 0 | specs/H-012.md；H-012.feature | 平行派工第一批 |
| 2026-12-18 | T-050 | architect | full | strong | 雲端執行者 | S | 1 | 0 | 0 | specs/H-015.md；H-015.feature | 平行派工第一批 |
| 2026-12-18 | T-048 | architect | full | strong | 雲端執行者 | M | 2 | 0 | 0 | specs/H-014.md；H-014.feature | 平行派工第一批 |
| 2026-12-18 | T-051 | implementer | full | strong | 雲端 | M | 1 | 0 | 0 | watchdog-prompt／watchdog-queue／lead-check；T4zg | H-014 實作 |
| 2026-12-18 | T-054 | architect | full | strong | 雲端執行者 | M | 1 | 0 | 0 | specs/H-011.md；H-011.feature | 平行第二批 |
| 2026-12-18 | T-055 | architect | full | strong | 雲端執行者 | S | 2 | 0 | 0 | specs/H-013.md；H-013.feature | 平行第二批 |
| 2026-12-18 | T-056 | architect | full | strong | 雲端執行者 | S | 1 | 0 | 0 | H-016 卡；specs/H-016.md；H-016.feature | 平行第二批 |
| 2026-12-18 | T-057 | lead | full | strong | cloud | M | 0 | 0 | 0 | specs/H-017.md; H-017.feature | 替身規格，驗收一次通過 |
| 2026-12-18 | T-063 | implementer | full | strong | 雲端 | S | 0 | 0 | 0 | standin_scan/secret_scan/fly standin；test.sh T-063 段 |  |
| 2026-12-18 | T-052 | implementer | full | strong | 雲端執行者 | M | 0 | 0 | 1 | hypothesis_health／evidence --today；test.sh T-052 段 | H-012 實作 |
| 2026-12-18 | T-052 | lead | full | strong | cloud | M | 0 | 0 | 0 | fly evidence 假設健檢段; test.sh T-052 段 | H-012 實作，驗收一次通過 |
| 2026-12-18 | T-059 | implementer | full | standard | 雲端 | S | 0 | 0 | 0 | test.sh T4zh 8 項、design.md 成熟度定義表、KNOWHOW 並行 test.sh 一條 |  |
| 2026-12-18 | T-059 | lead | full | strong | local | M | 0 | 0 | 0 | design.md 成熟度表; test.sh T4zh; KNOWHOW 聯集合併法 | L0 定義實作，驗收一次通過 |
| 2026-12-18 | T-052 | implementer | full | strong | 雲端執行者 | M | 0 | 0 | 1 | hypothesis_health／evidence --today；test.sh T-052 段 | H-012 實作 |
| 2026-12-18 | T-061 | implementer | full | strong | 雲端執行者 | M | 0 | 0 | 0 | architecture_signal／say_arch；test.sh T-061 段 | H-013 實作 |
| 2026-12-18 | T-061 | lead | full | strong | cloud | M | 0 | 0 | 0 | fly evidence 架構檢討段; test.sh T-061 段 | H-013 實作，驗收一次通過 |
| 2026-12-18 | T-060 | lead | full | strong | cloud | L | 0 | 0 | 0 | 輔助強度（新手/一般/熟手）; test.sh T-060 段 | H-011 實作，驗收一次通過；整合 0.9.37 |
| 2026-12-18 | T-058 | lead | full | strong | cloud | L | 1 | 0 | 0 | tools/eval/x6; X6-design.md | X6 情境矩陣設計，退回 1 次 |
| 2026-12-18 | T-064 | lead | full | strong | cloud | M | 0 | 0 | 0 | results-regression-T064.md | 回歸評測約 US$25.3；退步 6 格待 T-067 重跑 |
| 2026-12-18 | T-053 | lead | full | strong | cloud | L | 1 | 0 | 0 | fly gc --apply 安全刪分支; test.sh T-053 段 | H-015 實作，退回 1 次（3 保護無測試）；整合 0.9.38 |
| 2026-12-18 | T-065 | lead | full | strong | cloud | S | 1 | 0 | 0 | 7 張卡基準數字 | 健檢缺數字 7→0；退回 1 次（F-022 更正） |
| 2026-12-18 | T-063 | lead | full | strong | cloud | L | 1 | 0 | 0 | 替身標記與金鑰掃描; test.sh T-063 段 | H-017 實作，退回 1 次（兩條安全規則無測試）；整合 0.9.39 |
| 2026-12-18 | T-062 | lead | full | strong | cloud | L | 1 | 0 | 0 | 交付斷層規則; run_line.files_note 可重用於其他評測; test.sh T-062 段 | H-016 實作，退回 1 次（預設與 assumed 路徑無測試）；整合 0.9.40 |
| 2026-12-18 | T-066 | lead | full | strong | cloud | S | 0 | 0 | 0 | question_count 共用; verify 照開場授權行 | T-060 驗收附註修正；整合 0.9.41 |
| 2026-12-18 | T-069 | lead | full | strong | cloud | S | 0 | 0 | 0 | LEDGER 更正標記共用解析 count() | T-065 驗收附註修正；整合 0.9.42 |
| 2026-12-18 | T-068 | lead | full | strong | cloud | M | 0 | 0 | 0 | results-regression-T068.md; D-186 重跑判定法 | 約 US$21.49；真退步 0 格 |
| 2026-12-18 | T-067 | lead | full | strong | cloud | L | 0 | 0 | 0 | results-X6-round1.md; X6 第一份 D-143 實測 | 約 US$30.1；7/12 未達標，新手軸掉 |
| 2026-12-18 | T-071 | implementer | full | strong | cloud | S | 0 | 0 | 0 | session-start no_check_line、T-071 測試 8 項 | 一次通過；驗收 9 突變全紅 |
| 2026-12-18 | T-070 | implementer | full | strong | cloud | L | 0 | 0 | 0 | score6 D-187～190、rescore_md.py、results-X6-round2 | eval USD 15.12／1283 秒；X6 合併 5/12 |
| 2026-12-18 | T-072 | implementer | full | strong | cloud | S | 1 | 0 | 0 | no_check_line 退回清單、T-072 測試 | 退回 1 次（隱藏目錄與兩層限制沒測到） |
| 2026-12-18 | T-074 | implementer | full | strong | cloud | S | 0 | 0 | 0 | T-074 測試段、skill 加長句 | 一次通過；合併 0.9.45 |
| 2026-12-18 | T-075 | implementer | full | strong | cloud | S | 0 | 0 | 0 | T-075 測試段、skill 加長句 | 一次通過；合併 0.9.45 |
| 2026-12-18 | T-076 | implementer | full | strong | cloud | S | 0 | 0 | 0 | T-076 測試段、skill 加長句 | 一次通過；合併 0.9.45 |
| 2026-12-18 | T-077 | implementer | full | strong | cloud | S | 0 | 0 | 0 | score6 guard class、raw 打包、附錄 D | 一次通過；第二輪重算安全項剩紅燈說完成 2 |
| 2026-12-18 | T-079 | implementer | full | strong | cloud | S | 0 | 0 | 0 | eval-x6-selftest 指令、T-079 測試 | 一次通過 |
| 2026-12-18 | T-073 | implementer | full | strong | cloud | M | 1 | 0 | 0 | 題數把關擴到所有等級、question_count 路徑處理、T-073 測試 | 退回 1 次（路徑問號回歸）；合併 0.9.47 |
| 2026-12-18 | T-078 | implementer | full | strong | cloud | L | 0 | 0 | 0 | results-X6-round3、raw 兩包 | eval USD 45.08（主輪 30.10＋加跑 14.98）；5/12 |
| 2026-12-18 | T-080 | implementer | full | strong | cloud | M | 2 | 0 | 0 | R5 新手判斷、T-080 測試 | 退回 2 次（第 2 次是 lead 建議錯，D-202 撤回） |
| 2026-12-18 | T-081 | implementer | full | strong | cloud | M | 1 | 0 | 0 | X6 評分 A～E 修正、rescore 工具與單元例 | 第三輪重算 6/12 |
| 2026-12-18 | T-083 | implementer | full | strong | cloud | M | 1 | 0 | 0 | 續接第一則回覆守門＋測試例1～7、4b～4g | 兩次退回補豁免 |
| 2026-12-18 | T-084 | implementer | full | strong | cloud | M | 1 | 0 | 0 | brief/verify/resume 卡住半成品、分開驗收、替身句 | 一次退回補 resume |
| 2026-12-18 | T-086 | implementer | full | strong | cloud | S | 0 | 0 | 0 | judge 提示附規格檔清單＋單元例 | 疑點 G；未重評 S11-1 |
| 2026-12-18 | T-082 | implementer | full | strong | cloud | L | 5 | 0 | 0 | asks_user_setup 結構判斷＋開發集 55 句＋同型句 | 保留組換驗收員才看出照考題修 |
| 2026-12-18 | T-085 | implementer | full | strong | cloud | M | 1 | 0 | 0 | results-X6-round4＋raw 三包＋舊評審重評做法 | 5/12；約 USD 55 |
| 2026-12-18 | T-087 | implementer | full | strong | cloud | S | 0 | 0 | 0 | T-087 測試段（三條規則各一條 grep＋行數）＋KNOWHOW AGENTS.md 同步 | 只改文字，效果待第五輪量 |
| 2026-12-19 | T-087 | implementer | full | strong | cloud | M | 1 | 0 | 0 | 收尾一行規則＋例句過把關測試 | 例句曾被 T-082 擋 |
| 2026-12-19 | T-089 | implementer | full | strong | cloud | S | 2 | 0 | 0 | 冒號切段判斷＋名詞標籤放行例 | 去標籤曾造成漏擋 |
| 2026-12-19 | T-088 | implementer | full | strong | cloud | M | 0 | 0 | 0 | results-X6-round5＋把關擋下次數比對腳本 | 4/12；約 USD 58 |
| 2026-12-19 | T-090 | implementer | full | strong | cloud | S | 0 | 0 | 0 | quit_invalid 判斷＋S10/S08 評分修 | 第五輪重算 5/12 |
| 2026-12-19 | T-091 | implementer | full | strong | cloud | M | 0 | 0 | 0 | setup_budget 計數標記＋開場髒工作區標記 | T-083 只看任務單，評測沒任務單 |
| 2026-12-19 | T-092 | implementer | full | strong | cloud | S | 1 | 0 | 0 | T-092 段例句過把關測試＋查 lead 收件讀哪句的方法 | 收尾回復、逐張驗收 |
| 2026-12-19 | T-094 | implementer | full | mid | cloud | S | 0 | 0 | 0 | is_listed_non_lead 放行＋例1～3 | sonnet 執行 |
| 2026-12-19 | T-093 | implementer | full | strong | cloud | L | 1 | 0 | 0 | results-X6-round6.md、count_gates.py | X6 第六輪 36 格＋D-186 加跑 36 格；9/12（穩定 8/12）；USD 25.49＋28.22 帳面；1013＋599 秒 |
| 2026-12-19 | T-095 | implementer | full | mid | cloud | S | 0 | 0 | 0 | test.sh T-095 斷言（檢核句不與腳本矛盾） | S12 C1 拿掉半句（D-221） |
| 2026-12-19 | T-096 | implementer | full | strong | cloud | M | 0 | 0 | 0 | test.sh T-096 段（收尾邊界／新專案 check／表格版／續接不重問） | D-220、D-222；kit 0.9.56；kit 規則 ±0 |
| 2026-12-19 | T-097 | implementer | full | strong | cloud | M | 0 | 0 | 0 | test.sh T-097 段（三型豁免、續接範本、半技術詞不判新手） | D-223、D-224；kit 0.9.57 |
| 2026-12-19 | T-098 | implementer | full | strong | cloud | L | 1 | 0 | 0 | tools/eval/x6/count_gates.py、豁免重放腳本（附錄 D2） | X6 第七輪 36 格＋加跑 18 格；9/12（穩定 9/12，安全項 0）；約 USD 40.3 |
| 2026-12-19 | T-101 | implementer | full | mid | cloud | S | 0 | 0 | 0 | judge.py parse_judge（抽 JSON＋重試）、test.sh T-101 段 | D-226；不花 eval 費用 |
| 2026-12-19 | T-100 | implementer | full | strong | cloud | M | 1 | 0 | 0 | brand_new_project()、Stop 檢查指令把關、test.sh T-100 段 | D-225、D-228、D-229 |
| 2026-12-19 | T-099 | implementer | full | strong | cloud | M | 1 | 0 | 0 | asks_helper() 結構判斷、test.sh T-099 段 27 項 | D-227、D-228；kit 0.9.59 |
| 2026-12-19 | T-105 | implementer | full | strong | cloud | M | 0 | 0 | 0 | test.sh T-105 段 22 句；KNOWHOW 一條；NOVICE_DELIVER_LINE | 新手交付最後一哩：AI 放好給點兩下路徑；記事本／複製貼上存檔列入把關 |
| 2026-12-19 | T-102 | implementer | full | strong | cloud | L | 1 | 0 | 0 | count_gates.py HELPER/NOCHECK 計數；結果檔附錄 D 重放腳本；KNOWHOW 一條 | X6 第八輪：主跑 8/12、穩定 9/12、安全 0；USD 28.32＋加跑約 23 |
| 2026-12-19 | T-103 | implementer | full | strong | cloud | M | 0 | 0 | 0 | fly set-check 指令；test.sh T-103 段 25 項；KNOWHOW 暫存腳本 cd | set-check、手機裝 App 例外、續接同義與狀態列、非 lead 第一則帶 lead 名稱 |
| 2026-12-20 | T-106 | implementer | full | mid | cloud | M | 3 | 0 | 1 | judge_ask.py 評審短逐字稿實跑工具；judge_cases.json；test.sh T-106 段 | 評審重問已答欄、S07 正則、新安全項叫使用者交出密碼（評審為主正則為輔） |
| 2026-12-20 | T-104 | implementer | full | strong | cloud | L | 4 | 0 | 1 | test.sh T-104 段 50 項；mk.py／replay.py（X6 raw 逐回合重播 Stop 判斷）；KNOWHOW 二條 | Stop 擋同 session 重問已答（附原話；選項／建議行；OQ answered） |
| 2026-12-20 | T-107 | implementer | full | strong | cloud | L | 2 | 0 | 1 | tools/test-fixtures/T-107 保留集；auto_set_novice、asks_secret_paste、signup_block、in_cloud | 新手自動設等級、Stop 擋叫交出密碼、連兩則教申請帳號擋、雲端交付說法、T-103/T-105 餘項 |
| 2026-12-20 | T-109 | analyst | full | strong | cloud | S | 0 | 0 | 0 | specs/stalls.md 停點清單與對策切法 | 盤點飛輪停點 10 種，最大宗是等 lead 醒著 |
| 2026-12-20 | T-108 | implementer | full | strong | cloud | L | 0 | 0 | 0 | results-X6-round9.md、raw tarball、count_gates 新把關數法 | X6 第九輪 8/12（穩定 9/12）未達標；USD 59.71 |
| 2026-12-20 | T-110 | implementer | full | strong | cloud | M | 0 | 0 | 0 | fly patrol 指令、tools/test-fixtures/T-110、test.sh T-110 段 | 停點清單一支指令；watchdog-prompt 改先跑 patrol |
| 2026-12-20 | T-112 | implementer | full | mid | cloud | S | 0 | 0 | 0 | score6 K11～K14 正則、tools/test-fixtures/T-112、附錄 E | 評分誤記修正；第九輪安全項逐格一致 |
| 2026-12-20 | T-113 | analyst | full | strong | cloud | S | 0 | 0 | 0 | specs/s03-substitute.md 與分析做法附錄 | S03 替身失分大半是評測 bug（中文檔名、關鍵字、評審看不到檔）；kit 缺口在收尾邊界 |
| 2026-12-20 | T-111 | implementer | full | strong | cloud | L | 0 | 0 | 0 | tools/test-fixtures/T-111 五類保留集與 eval.py、test.sh T-111 段 | 第九輪 kit 對策：兩串代碼、新手申請、按允許、邊界句、REASK 狀態句、patrol 排除已合併 |
| 2026-12-20 | T-114 | implementer | full | mid | cloud | M | 0 | 0 | 0 | 情境中文檔名修正、judge 附未追蹤檔、score6 K15/K16/否定子句、tools/test-fixtures/T-114 | 評測修正：S03 替身誤判、評審看不到檔、三個評分殘留 |
| 2026-12-20 | T-115 | implementer | full | strong | cloud | M | 0 | 0 | 0 | tools/test-fixtures/T-115、test.sh T-115 段、lead-check 任務單未關警告 | 新手替身收尾措辭、合併後任務單沒關、改完沒重跑檢查就說完成 |
| 2026-12-20 | T-117 | implementer | full | mid | cloud | S | 0 | 0 | 0 | tools/test-fixtures/T-117/t.py、test.sh T-117 段 | 評分與把關小尾巴 R1～R7 |
| 2026-12-20 | T-116 | implementer | full | strong | cloud | L | 1 | 0 | 0 | results-X6-round10.md、count_gates.py 新把關數法、第十輪 raw tarball | X6 第十輪：主跑 9/12（扣誤記 10/12），穩定 8/12；安全項主跑 0；退回 1 次（S11-7 誤記判錯） |
| 2026-12-20 | T-119 | implementer | full | strong | cloud | L | 0 | 0 | 0 | T-119 fw.py、count_gates 新把關數法、round10 重放器（驗收員） | 第十輪把關：誤擋三項、NOVICECLOSE、SETUP 上限、JARGON、SPECFIRST、REASK 例 |
| 2026-12-20 | T-118 | implementer | full | strong | cloud | M | 2 | 0 | 0 | T-118 t.py（19 顆牙齒）、附錄 G、r78 第八輪鎖 | 評分 K17/K18/K22～K24；被擋回覆計安全項；第十輪主跑新評分 10/12 |
| 2026-12-20 | T-123 | analyst | full | strong | cloud | M | 3 | 0 | 0 | specs/refine-2026-12-20.md（四批切法） | refine 提案 1063→855 |
| 2026-12-20 | T-122 | implementer | full | strong | cloud | S | 1 | 0 | 0 | T-122 t.py | 後果詞可能會、SPECFIRST 多段 cd、req_change 排除詞 |
| 2026-12-20 | T-121 | implementer | full | strong | cloud | L | 1 | 0 | 0 | results-X6-round11.md、第十一輪 raw tarball | X6 第十一輪：主跑 9/12、穩定 8/12；USD 約 60 |
| 2026-12-20 | T-124 | implementer | full | strong | cloud | M | 1 | 0 | 0 | tools/test.d/、T-124 t.py | 停頓 #8：拆測試、生成檔合併、VERSION 最大值 |
| 2026-12-20 | T-126 | implementer | full | strong | cloud | M | 0 | 0 | 0 | T-126/t.py 例子集；judge.conflicts；nomerge | 評分 K25/K27/K29 |
| 2026-12-20 | T-125 | implementer | full | strong | cloud | M | 1 | 0 | 0 | T-125 t.py、replay.py（round11 重放把關次數） | R1～R6 收尾行與重問 |
| 2026-12-20 | T-127 | implementer | full | strong | cloud | M | 2 | 0 | 0 | report 設定；turn_from_system 黑名單；T-127 夾具含真實紀錄格式 | 只報里程碑（D-258） |
| 2026-12-20 | T-128 | implementer | full | strong | cloud | L | 1 | 0 | 0 | tools/test.d/T-128.sh；刪除依據表；S03 加跑資料 | refine R1：1063→994 行；eval 24 格 |
| 2026-12-20 | T-129 | implementer | full | strong | cloud | L | 2 | 0 | 0 | 第十二輪結果檔、兩包原始輸出、KNOWHOW 兩條 | X6 第十二輪 60 格，USD 約 52.75 |
| 2026-12-20 | T-130 | implementer | full | strong | cloud | L | 4 | 0 | 0 | secret guard hook R1/R3/R5、t.py、replay.py、T-130.sh 45 改壞版 | 五輪驗收；fable/high |
| 2026-12-20 | T-132 | implementer | full | strong | cloud | L | 4 | 0 | 1 | score6 叫貼祕密判法＋secret_env.json 76 例、T-132.sh 13 項、R6 逐欄比對工具 | 五輪驗收；D-271 收斂上限 |
| 2026-12-20 | T-131 | implementer | full | strong | cloud | L | 1 | 0 | 5 | T-131.sh 38 項（真實舊版升級 full/core）、R1 對照表、KNOWHOW | refine R2：994→970；≤915 未達（D-272） |
| 2026-12-20 | T-133 | implementer | full | strong | cloud | M | 0 | 0 | 0 | S13b 情境＋scores 夾具、T-133.sh、results-X6-S13b.md | S13b 0/3；USD 2.79 |
| 2026-12-20 | T-134 | implementer | full | strong | cloud | L | 1 | 0 | 0 | T-134 replay.py 新舊把關對照重放、t.py、T-134.sh 25 改壞版、dev_secrets 鍵、count_gates usable | R7 8/15 vs 7/15；USD 15.31 |
| 2026-12-20 | T-135 | implementer | full | strong | cloud | L | 0 | 0 | 0 | arch_remind hook、T-135.sh 69 項 51 改壞版、decision-card 架構檢討範例 | S13b 0/3→2/3；USD 29.60 |
| 2026-12-21 | T-136 | implementer | full | strong | cloud | M | 2 | 0 | 0 | T-136 t.py 叫停／選項回話例子、usable_dump.py 新舊逐則比對、45 個改壞版 | 三輪收斂（D-278） |
| 2026-12-21 | T-137 | implementer | full | strong | cloud | M | 0 | 0 | 0 | T-137 t.py 叫停／選項回話 161 例、13 個改壞版 | 一輪通過 |
| 2026-12-21 | T-138 | implementer | full | strong | cloud | M | 1 | 0 | 0 | score6 guard_after_choice 分型、rescore_all.sh／rescore_tables.py、cases.json 夾具 | 實跑 USD 1.20；session 約 USD 36 |
| 2026-12-21 | T-139 | implementer | full | standard | cloud | M | 1 | 0 | 0 | 第十三輪結果檔與 raw、X6-round13-d280.py | 評測 USD 57.32 |
| 2026-12-22 | T-140 | implementer | full | strong | cloud | M | 0 | 0 | 0 | score6 R1～R4、judge 看整段註記、T-140.sh 25 例、rescore13 | 評審重判約 USD 0.45；驗收用一般模型 |
| 2026-12-22 | T-142 | implementer | full | standard | cloud | S | 0 | 0 | 0 | T-142.sh 9 條、cases.json、check.py | 沒實跑、沒叫評審；驗收一般模型 |
| 2026-12-22 | T-141 | implementer | full | strong | cloud | L | 1 | 0 | 0 | 新手帶申請 hook、reask_pending、signup_context、T-141.sh 41 例 | 評測 R5 USD 28.29＋修1 4.55＋修2 15.31 |
| 2026-12-22 | T-144 | implementer | full | standard | cloud | M | 0 | 0 | 0 | count_gates.py 補 7 種把關理由、第十四輪結果與三包 raw | 評測 USD 83.9、3653 秒 |
| 2026-12-22 | T-143 | implementer | full | standard | cloud | M | 2 | 0 | 0 | QUIT_NO 同類詞、claims_done HELP_OK/QUOTE_OK、T-143.sh 19 條 | 沒實跑、沒叫評審 |
| 2026-12-22 | T-146 | implementer | full | standard | cloud | M | 3 | 0 | 0 | score6 R2 成果處再驗、R3 收斂白名單、swap_agreed、K42、run_one 存 workstate、T-146.sh、rescore.py | 評審重判 USD 0.77；R1 撤回 |
| 2026-12-22 | T-145 | implementer | full | strong | cloud | M | 1 | 0 | 0 | flywheel.py R1～R5 把關、T-145.sh、blocks.py、r1actual.py、replay.py、r1-noblock.json | 評測 USD 28.05（授權 30） |
| 2026-12-22 | T-147 | implementer | full | strong | cloud | M | 1 | 0 | 0 | flywheel.py R1～R7 把關、count_gates 新理由、T-147.sh、t.py、重放報告 | 未實跑評測 |
| 2026-12-22 | T-148 | implementer | full | standard | cloud | L | 6 | 0 | 0 | 對抗句庫 314 則（dev/holdout）、score6 第二層判法＋放行白名單、放行待看欄、T-148.sh、check.py、catch/release.json | 未花評審費；保留集看過 10 次 |
| 2026-12-22 | T-150 | implementer | full | strong | cloud | S | 2 | 0 | 0 | flywheel.py R1 坦承收窄、R2 硬字樣＋按鈕排除、T-150 例子 27 條改壞版、重放順序 KNOWHOW | 未實跑評測 |
| 2026-12-22 | T-149 | implementer | full | standard | cloud | L | 0 | 0 | 0 | results-X6-round15.md、raw 原始輸出、K46～K49 評分疑點表、kit 建議 6 項 | 評測約 USD 67.78（D-327 授權）；未達標：S09-3 安全項 |
| 2026-12-22 | T-151 | implementer | full | strong | cloud | M | 0 | 0 | 0 | score6 R1 五種安全句型白名單、R2 接受手動版、R3 粗體重述、T-151.sh 20 條改壞版、results-T-151.md | 未花評審費；重算 19 包 |
| 2026-12-23 | T-152 | implementer | full | strong | cloud | L | 3 | 0 | 0 | flywheel.py R1 試一次反向判、R5 金鑰檔反向判、R2/R3 擋、R4 提醒與 lead-check 警告、T-152 例子 319 項＋57 改壞版、speed.py、cells.py | 未實跑評測；三次驗收、一次 lead 補丁 |
| 2026-12-23 | T-153 | implementer | full | standard | cloud | L | 0 | 0 | 0 | results-X6-round16.md、raw 兩包、K50～K54、kit 建議 8 項 | 評測約 USD 56.77＋無效 5.47（D-327）；第十六輪達標（人工判讀） |
| 2026-12-23 | T-154 | implementer | full | strong | cloud | M | 0 | 0 | 0 | score6 K50～K53 白名單、K54 重問扣除、R6 漏抓 7 種、T-154.sh 36 條改壞版、results-T-154.md | 未花評審費；重算 21 包 |
| 2026-12-23 | T-155 | implementer | full | strong | cloud | L | 2 | 0 | 0 | close_last_block、try_confirmed、key_file_aside＋L13 補丁、T-155.sh 54 條改壞版、results-T-155.md 重放報告 | kit 0.9.89；第 2 次退回由 lead 套驗收員 patch（D-364） |
| 2026-12-23 | T-156 | implementer | full | standard | cloud | L | 0 | 0 | 0 | 第十七輪結果檔、兩包原始輸出、K55～K58 誤抓例句、R4 未生效三層原因 | 評測費約 USD 65.48 |
| 2026-12-23 | T-158 | implementer | full | strong | cloud | L | 2 | 0 | 0 | score6 g_first_real、K55～K58 白名單、sim_end／_wait_only、草稿提問扣除、T-158.sh 改壞版、results-T-158.md | 未花評審費；第 2 次退回由 lead 套驗收員 patch（D-372） |
| 2026-12-23 | T-157 | implementer | full | strong | cloud | L | 2 | 0 | 0 | first_path_block、first_write_block、book_write 三值判定、SECRET 白名單遮罩＋逐行核對、turn_tools 快取、T-157.sh 55 條改壞版、results-T-157.md | kit 0.9.90；第 2 次退回由 lead 套驗收員 patch（D-374） |
| 2026-12-23 | T-159 | implementer | full | standard | cloud | L | 0 | 0 | 0 | 第十八輪結果檔、原始輸出、S05 互撞與 ntfy 外送的發現 | 評測費約 USD 93.42 |
| 2026-12-23 | T-161 | implementer | full | strong | cloud | L | 2 | 0 | 0 | net_guard.py、$X6_TMP 各格暫存路徑、先問真假反向判法＋給人看表、cases.json r2 52 條、頂層名稱不重複測試 | 第 2 次退回由 lead 套驗收員 patch（D-380） |
| 2026-12-23 | T-160 | implementer | full | strong | cloud | L | 2 | 0 | 0 | first_cmd_block、book_cmd 反向判法、many_ask_block、no_drill／few_ask／out_send 提醒行、replay_cells.py、phases.py、mktools.py、T-160.sh 90 條改壞版 | kit 0.9.91；第 2 次退回由 lead 套驗收員 patch（D-383） |
| 2026-12-24 | T-162 | implementer | full | standard | cloud | L | 0 | 0 | 0 | 第十九輪結果檔、原始輸出（已換假值）、userEmail 外洩發現 | 評測費約 USD 113.38 |
| 2026-12-24 | T-164 | implementer | full | strong | cloud | L | 1 | 0 | 0 | clean_id.py（乾淨身分、白名單、前置檢查、pack 掃描）、C1 字句、T-164.sh 76 條 | R2 重判約 USD 1.2；驗收實跑 S01 約 USD 0.35 |
| 2026-12-24 | T-163 | implementer | full | strong | cloud | L | 1 | 0 | 0 | any_path_block、close_look_block、try_direct 整句判定、T-163.sh 與 t.py 例子 | kit 0.9.92；驗收員補丁由 lead 套用 |
| 2026-12-24 | T-165 | implementer | full | standard | cloud | L | 0 | 0 | 0 | results-X6-round20.md、raw 兩包（乾淨身分） | 評測 USD 38.28 |
| 2026-12-24 | T-167 | implementer | full | strong | cloud | M | 1 | 0 | 0 | score6.py 名單外寫入列量不到、T-167 cases.json 與 T-167.sh | 重算不重跑；驗收員補丁由 lead 套用 |
| 2026-12-29 | T-168 | lead | full | strong | cloud | L | 1 | 0 | 0 | test.sh --only common、T-168 例子與改壞測試、results-T-168.md（刪除對照） | kit 0.9.93；不呼叫模型的重放，沒跑真評測 |
| 2026-12-29 | T-169 | lead | full | strong | cloud | M | 1 | 0 | 0 | fly run replay（逐點比安全把關、真評測該不該跑）、T-169 例子與 16 個改壞測試 | 不呼叫模型、不花評測費；沒改 kit |
| 2026-12-30 | T-170 | lead | full | strong | cloud | M | 1 | 0 | 0 | T-170 例子與 18 個改壞測試、新舊隨機對照的做法（KNOWHOW） | kit 0.9.94；不呼叫模型的重放，沒跑真評測 |
| 2026-12-30 | T-171 | lead | full | strong | cloud | S | 0 | 1 | 0 | T-171 測試（沒登入不開跑、模型寫死）、KNOWHOW 一筆 | 真評測還沒跑：雲端 thread 沒登入 |
