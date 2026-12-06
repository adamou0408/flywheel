# 決策紀錄

> 只增不改。推翻舊決策時新增一筆，在「取代」欄註明。等級定義見 `AGENTS.md` fly 區塊的「決策分級」。

| ID | 日期 | 等級 | 決定 | 理由 | 誰決定 | 可逆 | 取代 | 關聯 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| D-000 | <日期> | A | （範例）採用 fly，profile core，階段 mid | 需要跨 session 交接與 OQ 管理 | 使用者 | 是 | — | — |
| D-001 | 2026-12-06 | A | 升級時發現 kit 被改過就停下並列出，`--force` 才覆蓋 | 保護照 retro 指示改過 kit 的專案；與「只改 local」不衝突 | 使用者 | 是 | — | F-002 |
| D-002 | 2026-12-06 | A | flywheel repo 自己安裝 flywheel，profile full、target claude、階段 mid | 沒有紀錄，retro／refine 無法判斷規則該不該留 | 使用者 | 是（fly uninstall） | — | — |
| D-003 | 2026-12-06 | B | 安裝時加 `--no-perms` | agent 不替自己放寬權限；使用者要的話自行加 | agent | 是 | — | F-004 |
| D-004 | 2026-12-06 | B | build 只打包 README、bin、kit、local/skills/README | 裝上 flywheel 後 `.flywheel/` 有 repo 自己的狀態，不能發給使用者 | agent | 是 | — | F-006 |
| D-005 | 2026-12-06 | B | `commands.check_fast` 先不設定，列為 OQ-001 | adopt：只填專案已經在用的指令，不發明 | agent | 是 | — | OQ-001 |
| D-006 | 2026-12-06 | B | BOOTSTRAP 的 `updated` 用建置當天的日期 | 寫死的日期每次發版都過時；只在 kit 改動時才重建，不會多出無謂的差異 | agent | 是 | — | T-003 |
| D-007 | 2026-12-06 | B | `process-guide.md` 保留，只把第 0 節的回覆格式改成指向 fly 區塊 | 只有 `.flywheel/README.md` 引用、不會自動載入；整份刪除屬於 refine 的判斷 | agent | 是 | — | T-003 |
| D-008 | 2026-12-06 | A | 不引入外部 llm-council skill；改在 decision-card 加隔離脈絡的反方與「不做」選項、inbox-triage 加「換個問法」備註，標為試行（PR #2） | 三輪實驗：同模型多角色意見高度重複，分歧來自不給脈絡與不由提案者綜合；外部 skill 無 LICENSE | 使用者 | 是（前 5 次反方都沒改變決定就刪） | — | PR #2 |
| D-009 | 2026-12-06 | B | 規格放 `specs/`，驗收情境放 `specs/features/`（設進 `project.json` 的 `paths`） | repo 原本沒有規格目錄；放根目錄不會被 build 打包 | agent | 是 | — | H-001 |
| D-010 | 2026-12-06 | B | 用量改用紀錄檔裡最後一則回覆的 token 用量估算，檔案大小只當備援 | 實測 4.9 MB 的紀錄檔依大小換算約 120 萬 token，實際約 11.7 萬，大小不能用；仍是從紀錄檔估、不加狀態列，符合 R4 的意思 | agent | 是 | — | H-001 R4 |
| D-011 | 2026-12-06 | B | 換線由 Stop hook 擋下這一輪結束來觸發，每段對話只擋一次 | 擋在一輪結束時，手上的一步一定做完（R2-例1）；不靠模型自己察覺 | agent | 是 | — | H-001 R2 |
| D-012 | 2026-12-06 | C | 同一天第二次換線，舊名加「-2」「-3」 | R3 沒說同一天換兩次怎麼辦；避免重名 | agent | 是 | — | H-001 R3 |
| D-013 | 2026-12-06 | B | `fly status` 的用量讀 Stop hook 上次寫的 `.flywheel/run/usage.json`，不去猜紀錄檔位置 | `status` 沒有 hook 輸入，猜路徑在不同啟動目錄下會錯 | agent | 是 | — | T-005 |
| D-014 | 2026-12-06 | B | 執行期紀錄放 `.flywheel/run/`，目錄自帶只含 `*` 的 `.gitignore` | 不能動使用者專案的 `.gitignore`；這些檔案不該進 git | agent | 是 | — | T-005 |
| D-015 | 2026-12-06 | B | 「已擋過」標記以 session_id 為鍵，沒有時用紀錄檔路徑的雜湊，兩者都沒有就不擋；標記在擋下時建立 | 避免所有對話共用一個標記；擋過一次就不再擋，符合「只擋一次」 | agent | 是 | — | T-005（verifier 建議） |
| D-016 | 2026-12-06 | B | 確認次數用 `PermissionRequest` hook 計數，不用 Notification 的 permission_prompt | 官方文件：PermissionRequest 在每次要詢問前觸發；permission_prompt 要等約 6 秒才觸發，快速按同意的會漏算；hook 不輸出就不改變決定 | agent | 是 | — | H-002、OQ-006 |
| D-017 | 2026-12-06 | B | 新安裝不再預先放行 `git add／commit／switch／worktree`，改由授權練習決定；已安裝的專案不動 | H-002 的前提就是「不要安裝時一次全給」；只影響新安裝，可逆 | agent | 是 | — | H-002 |
| D-018 | 2026-12-06 | B | KNOWHOW 的過時與確認用行尾標記 `〔…〕`，原文不改；`〔確認 …〕` 可以換成較新的日期 | 「不刪歷史」與「標記過時」兩者都要；INBOX 標去向已經是同樣做法 | agent | 是 | — | H-003 R1 |
| D-019 | 2026-12-06 | B | 規則「被觸發」定義為它的來源失敗再發生；RETRO 同類失敗寫 `再發生：F-xxx` | retro 寫「三輪沒被觸發就刪」，但沒定義觸發；這是唯一能從檔案算出來的定義 | agent | 是 | — | H-003 R3 |
| D-020 | 2026-12-06 | B | refine 的刪除候選改用 `fly rules`，不再以 `cases.md` 為前提 | 17 個 skill 只有 2 個有 `cases.md`，refine 實際無法執行 | agent | 是 | — | H-003 R3 |
| D-021 | 2026-12-06 | B | `fly status` 的 30 天統計沿用原本只算「任務」以 `T-` 開頭的帳本列；`fly rules` 遇到 RETRO 找不到的 F-xxx 不列候選 | 換線等非任務列不是重工指標；算不出最後發生日就不能說它太久沒發生，從嚴不刪 | agent | 是 | — | T-008 |
| D-022 | 2026-12-06 | B | test.sh T4 的帳本測試列改用當天日期，斷言改為新的 30 天格式 | 成本只算最近 30 天，寫死的日期一個月後就會讓測試假失敗；斷言隨規格的新格式更新 | agent | 是 | — | T-008 |
| D-023 | 2026-12-06 | C | 新增 `fly decisions`、`fly rules` 兩個指令，版本升為 0.7.0 | 新增指令屬於次版號 | agent | 是 | — | T-008 |
| D-024 | 2026-12-06 | B | `PermissionRequest` hook 不設 matcher，所有工具的確認都計數；`tool_name` 缺少時記為 `?` | 成功指標是全部確認次數，不分工具；壞輸入也是一次確認 | agent | 是 | — | T-009 |
| D-025 | 2026-12-06 | C | 文件與網頁裡的「六個練習」一併改為「七個」；版本升為 0.8.0 | 練習數改了，說明不能不一致；新增 hook 與練習屬於次版號 | agent | 是 | — | T-009 |
| D-026 | 2026-12-06 | A | 套用 retro 第 1 輪的 4 項修改：設定 check_fast；新對話清掉舊用量檔；switch 規定在 git 根目錄開新對話、名稱優先用 git remote；任務單範本提醒列出衍生輸出 | 防 F-013、F-016～F-019 再發生 | 使用者 | 是 | D-005 | RETRO 第 1 輪 |
