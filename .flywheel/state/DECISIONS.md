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
| D-027 | 2026-12-06 | B | `fly evidence` 的訊號用字串比對，不用模型判斷；誤判靠位置讓 lead 回去看 | 便宜、可重跑、結果穩定 | agent | 是 | — | H-004、T-012 |
| D-028 | 2026-12-06 | B | 「這一輪」的起點用 RETRO 最後一輪標題第一次提交的時間，不用日期 | 同一天做完 retro 又繼續工作時才分得開 | agent | 是 | — | H-004、T-012 |
| D-029 | 2026-12-06 | B | 上一層資料夾的對話紀錄，要提到這個專案的路徑才收 | 對話開在上一層時也找得到（F-019），又不會收進上一層其他專案的對話 | agent | 是 | — | H-004、T-012 |
| D-030 | 2026-12-06 | B | `fly evidence` 的輸出改為「訊號｜位置」兩欄，次數寫在訊號欄（如「改壞重改 1 次」）；`--since` 看不懂時提示並用預設起點。規格同步修改 | 讓輸出和情境的用語一字不差，人一眼看得懂；原三欄是規格初稿的寫法，不影響任何使用者 | agent | 是 | — | H-004、T-012（verifier 指出規格在實作中被改，補記此決定） |
| D-031 | 2026-12-09 | B | 用對話的 session id 判斷 hook 有沒有載入（hook 記 id、fly 指令比對 CLAUDE_CODE_SESSION_ID），不用工作目錄比對 | 工作目錄在對話中會被 cd 改掉，會誤報；session id 兩邊相同，已在雲端核對；可逆 | agent | 是 | — | H-006 |
| D-032 | 2026-12-10 | A | 「讓別人裝完就能轉起飛輪」先做 H-006 七個坑，經驗回流管道（各專案 retro 提案回 kit）排在之後 | 七個坑是實際踩過的，最確定有用；順序可逆，之後改不白做 | lead（adam 授權：「OQ9 你應該可以決定吧」） | 是 | — | H-006、OQ-009 |
| D-033 | 2026-12-10 | A | H-001 改以自動壓縮為主：Stop hook 不再在用量 70% 擋下；同一段對話第 3 次壓縮後才提醒換線；使用者說要換時照換 | 狀態都在檔案，壓縮後能從檔案接手；工作多半派成新任務，只有主對話會長；換線打斷比壓縮多。取代 OQ-002 的答案 | adam | 是 | — | H-001 R2、R4、R5、R6 |
| D-034 | 2026-12-10 | B | 換線提醒與「換線待接」同時出現時，提醒放第一行 | 情境 R6-例1 寫「第一段輸出是提醒」 | agent（T-014） | 是 | — | H-001、T-014 |
| D-035 | 2026-12-10 | B | 壓縮次數讀整個紀錄檔、只解析含 compact_boundary 的行，且只在 source=compact 時讀 | 次數要準；只在壓縮後讀一次，成本可接受 | agent（T-014） | 是 | — | H-001、T-014 |
| D-036 | 2026-12-10 | B | `switch_after_compacts` 不在合法範圍時用預設 3（沿用 budget_num） | 與其他 budget 鍵一致 | agent（T-014） | 是 | — | H-001、T-014 |
| D-037 | 2026-12-10 | B | Stop hook 拿掉 stop_hook_active 判斷 | 原本只為避免擋下時迴圈；現在不擋 | agent（T-014） | 是 | — | H-001、T-014 |
| D-038 | 2026-12-10 | B | resume 的「規則來源」保留（除初版外還有「新規則要標 F 編號」），只刪 15 個 | 不符合「內容只有初版」 | agent（T-015） | 是 | — | H-006、T-015 |
| D-039 | 2026-12-10 | B | R7b 的整理提議排在 `fly next` 第一項，先於上手與逾期 OQ | H-006 R7b「第一則回報就提議」 | agent（T-015） | 是 | — | H-006、T-015 |
| D-040 | 2026-12-10 | B | INBOX 項目沒有行首日期時只看項數，不算進最舊天數 | 沒有日期就無從算天數；不報錯 | agent（T-015） | 是 | — | H-006、T-015 |
| D-041 | 2026-12-10 | B | `rules_max` 不合法或 ≤0 時用預設 1100（沿用 budget_num） | 與其他 budget 鍵一致 | agent（T-015） | 是 | — | H-006、T-015 |
| D-042 | 2026-12-11 | A | 改為「使用者只定方向」：使用者在假設卡定做什麼、為什麼、怎樣算完成；lead 自己擬例子與門檻（當預設）、寫規格、派實作、獨立驗收，只在花錢、不可逆、超出範圍時停下用決策卡；做完一次回報並附「自己定了哪些」清單供推翻。驗收通過就自動合併到 main | adam：「我只能一步一步做嗎？不是透過假設卡我訂方向就好了？」「照這樣做，驗收通過就自動合併到 main」 | adam | 是 | — | H-006 P4、INBOX 2026-12-10 |
| D-043 | 2026-12-11 | B | P5 用 settings 的 `autoCompactWindow` 控制壓縮門檻，不用 `CLAUDE_CODE_DISABLE_1M_CONTEXT`、不改 model | 只改壓縮時點，不動使用者選的模型與費用方案；官方文件有此鍵（model-config 頁）；可逆，解除安裝會移除 | lead | 是 | — | H-006 P5、D-042 |
| D-044 | 2026-12-11 | B | manifest 用頂層鍵 `auto_compact_added` 記 fly 寫入的值，不放進 settings_added | settings_added 是權限清單，--no-perms 會清空 | agent（T-016） | 是 | — | H-006 R5a、T-016 |
| D-045 | 2026-12-11 | B | 沒有 settings.json 的專案用 --no-hooks --no-perms 安裝時，也建立只含 autoCompactWindow 的 settings.json；卸載時未被改過就整檔刪 | P5 要在任何安裝方式都生效 | agent（T-016） | 是 | — | H-006 R5a、T-016 |
| D-046 | 2026-12-11 | B | doctor 只讀專案 `.claude/settings.json`，沒設時警告不失敗 | 使用者層級設定不歸 fly 管 | agent（T-016） | 是 | — | H-006 R5a、T-016 |
| D-047 | 2026-12-11 | B | fly 加的 autoCompactWindow 被使用者刪掉，下次 sync 會加回（與 hook 一致）；使用者改成別的值則不再碰 | 與既有 hook 行為一致；要停用可改值 | agent（T-016） | 是 | — | H-006 R5a、T-016 |
| D-048 | 2026-12-11 | B | 自動合併規則寫在 verify skill，不寫在 agents-block | 規則區塊不變長；合併發生在驗收之後 | agent／lead（T-017） | 是 | — | H-006 P4、T-017 |
| D-049 | 2026-12-11 | B | example-mapping「不要發明規則或數字」改為「不要發明規則；可逆的數字、措辭可自擬，但標『lead 擬』」 | 與 R4a 矛盾 | agent／lead（T-017） | 是 | — | H-006 P4、T-017 |
| D-050 | 2026-12-11 | B | onboard 不改；環節選項表在 kit/docs/permissions.md，lead 補一列 merge（預設 false） | onboard 引用該表，補表即可 | agent／lead（T-017） | 是 | — | H-006 P4、T-017 |
| D-051 | 2026-12-11 | B | T4d 預期的 autonomy 物件加 merge:false | 跟著 R4d 規格改，不是放寬 | agent／lead（T-017） | 是 | — | H-006 P4、T-017 |
| D-052 | 2026-12-11 | B | R4c 的「我自己定了哪些」表不計入 brief 的 12 行 | 只在一批工作做完時出現；表是給使用者推翻用的 | agent／lead（T-017） | 是 | — | H-006 P4、T-017 | 〔例外寫在 brief skill；agents-block 的 12 行以 skill 細則為準〕
| D-053 | 2026-12-11 | B | switch 的封存提醒放在「下一步」之前一句，不當最後一句（R2a 例 1 的「最後一句」依此調整） | 全 kit 規定最後一行是下一步 | lead（T-017 驗收退回） | 是 | — | H-006 R2a、T-017 |
| D-054 | 2026-12-12 | B | 卡住的任務用任務單最後提交時間判斷，門檻 `budget.task_stale_hours` 預設 24；沒提交紀錄改用檔案修改時間 | 雲端 clone 的檔案時間都是 clone 當下，git 時間才準 | lead（H-008） | 是 | — | H-008 R1 |
| D-055 | 2026-12-12 | B | 三項都只提醒、不阻擋也不自動修 | 可逆、不誤傷；更強的做法等有證據再加（R7e） | lead（H-008） | 是 | — | H-008 |
| D-056 | 2026-12-12 | B | 鎖放 `.flywheel/run/lead.json`（不進 git），session-start 寫入、Stop 更新時間，門檻 `budget.lead_lock_minutes` 預設 30 | 同一台機器才會兩段對話共用 run/；跨機器靠 git | lead（H-008） | 是 | — | H-008 R4 |
| D-057 | 2026-12-12 | B | 未提交／未推送的提醒放在 session-start 輸出最前面 | 主機被回收的風險最大、最該先看到 | lead（H-008） | 是 | — | H-008 R3 |
| D-058 | 2026-12-12 | B | 詞彙表與使用者程度表放同一個新狀態檔 `.flywheel/state/GLOSSARY.md`（兩個表） | 兩者都是「用詞」，一個檔方便寫任務單前一次查完 | lead（H-009） | 是 | — | H-009 R2、R4 |
| D-059 | 2026-12-12 | B | T-019（H-009）排在 T-018 之後做 | 兩者都會升 VERSION 並跑 gen／sync，平行會衝突 | lead（H-009） | 是 | — | H-009 |
| D-060 | 2026-12-12 | B | 卡住的任務排在 `fly next` 所有建議最前面（含 INBOX 堆積之前） | 卡住的工作代價最大 | implementer（T-018） | 是 | — | H-008 R1、T-018 |
| D-061 | 2026-12-12 | B | Stop hook 一律把 lead 鎖覆寫成自己；session-start 提醒順序：未提交、未推送、另一段對話 | 簡單；最後一輪結束的人就是最近在用的 | implementer（T-018） | 是 | — | H-008 R3、R4、T-018 |
| D-062 | 2026-12-12 | B | git 指令逾時 5 秒；不到 1 分鐘顯示 0 分鐘前；等於門檻仍提醒 | 不拖慢開工；邊界取保守 | implementer（T-018） | 是 | — | H-008、T-018 |
| D-063 | 2026-12-12 | B | 任務單有未提交修改時仍照 D-054 用最後提交時間（可能誤報卡住），不另開 OQ | 同時會出現未提交提醒，誤報可自行看出；技術問題不問使用者 | lead（T-018） | 是 | — | H-008 R1、T-018 |
| D-064 | 2026-12-12 | B | H-009 的 R1～R4 接在 agents-block 既有行的行尾，不新增行 | agents-block 有 60 行上限測試，已滿 | implementer（T-019） | 是 | — | H-009、T-019 |
| D-065 | 2026-12-12 | B | `STATE_FILES` 把 GLOSSARY.md 加在最後；doctor 必查清單不含它 | 不改既有前 7 項的意義，舊安裝缺它不報錯 | implementer（T-019） | 是 | — | H-009 R2、T-019 |
| D-066 | 2026-12-12 | B | GLOSSARY.md 兩張表標題為「## 詞彙」「## 使用者程度」 | 照 H-009 用詞 | implementer（T-019） | 是 | — | H-009 R2、R4、T-019 |
| D-067 | 2026-12-12 | B | 推送失敗：2/4/8/16 秒重試 4 次，仍失敗寫進 STATE 換線待接並回報；不強制推送 | 與雲端環境既有 git 規則一致；R3 下次開工會再提醒 | lead | 是 | — | H-008 R5、T-020 |
| D-068 | 2026-12-12 | B | hook 例外記到 run/hook-errors.log（留 20 行），7 天內有錯就在開工 ⚠ 區提醒 | 不進 git、不擋 hook；7 天涵蓋一週沒開工 | lead | 是 | — | H-008 R6、T-020 |
| D-069 | 2026-12-12 | B | 「完成」沒有驗收通過時 `fly check --fast` 紅燈（不是只提醒） | 鐵則「紅燈不得回報完成」才擋得住；archive 不查 | lead | 是 | — | H-008 R7、T-020 |
| D-070 | 2026-12-12 | B | R7 的「驗收紀錄」= 「## 驗收」一節＋任何「- 驗收：」開頭的行；結果區其他「通過」不算 | 舊任務單把驗收寫在結果區；避免「fly check 通過」誤判 | implementer（T-020） | 是 | — | H-008 R7、T-020 |
| D-071 | 2026-12-12 | B | R7 只加在 `fly check --fast`，完整 `fly check` 不加 | 照 R7 字面；--fast 每次編輯後都跑，擋得最早 | implementer（T-020） | 是 | — | H-008 R7、T-020 |
| D-072 | 2026-12-12 | B | hook 錯誤紀錄的事件名用 stop／session-start／permission；時間解析不了的行略過 | 與 hook 子指令同名，好對照 | implementer（T-020） | 是 | — | H-008 R6、T-020 |
| D-073 | 2026-12-12 | B | R7 抓到 T-012、T-013 沒有驗收通過紀錄：請獨立 verifier 補驗，不由 lead 補寫「通過」 | 補寫等於繞過驗收，正是 R7 要擋的事 | lead（T-020） | 是 | — | H-008 R7、T-012、T-013 |
| D-074 | 2026-12-12 | A | 換線與壓縮兩條路都支援，預設壓縮：`budget.switch_after_compacts` 預設 0＝不提醒；設 N≥1 才在第 N 次壓縮起提醒；說「換線」隨時可換 | adam 定方向 | adam | 是 | — | H-001 R7、T-021 |
| D-075 | 2026-12-12 | B | 本 repo 的 project.json 也改成 0；不合法值當 0 | 跟 adam 的預設一致；壞設定不該意外打開提醒 | lead | 是 | — | H-001 R7、T-021 |〔本 repo project.json 沒設此鍵，直接跟著預設，不用改〕
| D-076 | 2026-12-12 | B | 既有 H-001 R6 測試改為先明確設 3 再測，兼作 R7 例 2；「未設」測試先刪測試工作區的鍵 | 測試工作區 project.json 來自範本，不刪測不到程式預設 | implementer（T-021） | 是 | — | H-001 R7、T-021 |
| D-077 | 2026-12-12 | A | 換線後舊對話要被收掉（封存），不再只改名；工具沒直接列出時先搜尋，不停在「沒有工具」 | adam 回報換線卡住、舊 session 沒收掉 | adam | 是 | — | H-001 R8、T-022；取代 H-006 R2a、H-001「不做的事」R3 不封存 |
| D-078 | 2026-12-12 | B | 由新對話封存舊對話（換線待接記「舊對話 ID」），舊對話不封存自己 | 封存會收掉舊對話的機器，可能讓交接沒推送完；新對話接手確認後再收最安全；可用 unarchive 復原 | lead | 是 | — | H-001 R8、T-022 |
| D-079 | 2026-12-12 | B | STATE 範本的換線待接只有「（無）」，不改範本；「舊對話 ID」由 fly-switch 寫入，規格介面表用行尾標記說明 | 範本沒有格式可改，改了反而多規則 | implementer（T-022） | 是 | — | H-001 R8、T-022 |
| D-080 | 2026-12-12 | B | 取不到 session ID 時換線待接寫「無」，新對話照 R8-例3 請使用者自己封存 | 有明確退路，不卡住換線 | implementer（T-022） | 是 | — | H-001 R8、T-022 |
| D-081 | 2026-12-12 | B | 規格把 R8 寫成新的不變式 9，不重寫不變式 7（舊行加標記） | 符合只增不改 | implementer（T-022） | 是 | — | H-001 R8、T-022 |
| D-082 | 2026-12-12 | B | `.flywheel/state/BOARD.md` 加進 .gitignore，不提交 | `fly board` 每次重新產生、標明請勿手改；提交只會多雜訊 | lead | 是 | — | 練習 6 |
| D-083 | 2026-12-12 | B | 看板全部任務完成時，任務表留一列「目前沒有進行中的任務」 | 保持表格結構合法 | implementer（T-023） | 是 | — | T-023 |
| D-084 | 2026-12-12 | B | `fly ledger` 也驗證 `--date`（須為 YYYY-MM-DD 的有效日期，否則不寫入、exit 1）；表頭有但參數沒對應的欄留空；找不到表頭就不寫入、exit 1 | 寫壞的日期會讓 `cost_line` 靜靜略過該列；與 `--rejects` 等驗證同一做法 | implementer（T-024） | 是 | — | T-024、F-022 |
| D-085 | 2026-12-12 | B | evidence 的雲端 hook 判斷掃 SessionStart attachment 的所有字串欄位，有「=== fly 現況」即算載入 | 任務單列 `stdout`、`content` 等；不綁特定欄位名，雲端格式變動時較穩 | implementer（T-024） | 是 | — | T-024、F-024 |
| D-086 | 2026-12-12 | B | H-010 的判斷法接在 agents-block「決策分級」同一個 bullet 行尾，不另開一行 | 依：簡化、可逆性。既有測試要求 agents-block ≤ 60 行，原本剛好 60 行；選項有另開一行（紅）、刪併其他規則（超出範圍）、併入同一行（內容不變、行數不變），取最後一個；要改回只動一行 | implementer（T-025） | 是 | — | T-025、H-010 |
| D-087 | 2026-12-12 | B | `hook prompt` 讀輸入與印提醒分兩段各自 try；讀輸入失敗仍印提醒，例外記進 hook-errors.log，一律 exit 0 | 依：誰要的（H-010 R1 每則訊息都要有提醒）、簡化（沿用 log_hook_error） | implementer（T-025） | 是 | — | T-025、H-010 |
| D-088 | 2026-12-12 | B | 評測先跑 E1（鐵則：無 kit／bare／full 對照，縮成約 8 情境×3 組×2 次）、E2（冷接手）、E4（skill 觸發），E3／E5 看結果再定；用 `claude -p` 在 scratchpad 隔離目錄跑，總花費控制在約 US$30 | 依：誰要的（adam 要評測與實驗回饋）、刪除縮小（顧問的 135 次 E1 先縮到約 48 次，夠看出大差異；E3 最貴且模擬器偏差最大，延後）、可逆（不及格再加次數） | lead | 是 | — | specs/eval/2026-12-12-advisor.md |
| D-089 | 2026-12-12 | B | 評測後的修正先做 T-026 的 10 項（安裝 target、完整指令寫法、開場自跑檢查與未提交提示、停滯訊息分對象、開場最後一句、R8／R2b 改寫、4 個 skill description）；R2a／R3／R4／R5／R6a 先不刪 | 依：誰要的（E1／E2／E4 有證據的失敗）、刪除縮小（KNOWHOW 路徑掃描、fly shim 延後）、可逆性（刪規則只有單模型單輪證據，等 sonnet／haiku 與多輪重測） | lead | 是 | — | T-026、specs/eval/results-E*.md |
| D-090 | 2026-12-12 | B | session-start 的「shell 裡沒有 fly 指令」說明每次固定印一行（接在建議的下一步後），不判斷輸出裡有沒有 fly 字樣；開場快速檢查直接跑 `commands.check_fast`（不含 `fly check --fast` 的任務單掃描），逾時用常數 30 秒不讀 budget | 依：簡化（任務單要求只在一處說明、30 秒寫死在任務單）、刪除縮小（不加條件判斷與新設定）、可逆性（只動 cmd_hook 幾行） | implementer（T-026） | 是 | — | T-026、E2 |
| D-091 | 2026-12-12 | B | 開場「工作區有 N 個未提交的檔案」與既有 ⚠ 未提交提醒並存，計數同樣排除 `.flywheel/run/`；install／sync 都印「選定的 target」那一行 | 依：誰要的（任務單第 4、1 項）、簡化（沿用既有 git status 參數與同一個 cmd_install 輸出）、可逆性 | implementer（T-026） | 是 | — | T-026、E2、E4 |
| D-092 | 2026-12-12 | A | kit 往精簡走：E1 中無 kit 也做得到的規則（R2a／R3／R4／R5／R6a），用 sonnet、haiku 與多輪情境重測，確認沒差就刪 | adam 選 A | adam | 是 | — | results-E1.md、D-089 |
| D-093 | 2026-12-12 | A | 暫不找真人試用，先只用模擬；E3 結果標明是模擬上限 | adam 選 B | adam | 是 | — | 顧問風險 2 |
| D-094 | 2026-12-12 | A | T-026 驗收後除重跑失敗項，加跑 E3「模擬新使用者全流程」（約 US$15），評分加「人的注意力」指標（打擾次數、要讀字數、方向題比例） | adam 選 B；注意力指標依 adam 2026-12-12 的問題 | adam | 是 | — | INBOX 2026-12-12 |
| D-095 | 2026-12-12 | A | kit 對象維持「會用 AI 寫程式的開發者或半技術的人」，不另做非開發者上手流程；E3 只修通用部分 | adam 選 A（OQ-010） | adam | 是 | — | results-E3.md、T-027 |
| D-096 | 2026-12-12 | B | T-027：session-start 的「給 agent 看」標籤獨立成第一行（不併進 ⚠ 行或現況標題）；未提交提示只留現況區的 `dirty_line`，推送 ⚠ 行仍在最前；資料不外傳那句接在「對使用者」第一條行尾，agents-block 維持 60 行 | 依：任務單第 7、8、9 項；選項（併進標題／前綴每行／獨立一行／不做）中獨立一行最簡單、不受有無 ⚠ 行影響，可逆 | fly-implementer | 是 | — | T-027 |
| D-097 | 2026-12-12 | C→記錄 | 開場倒數第二行刪掉「用 brief 格式回報」「不要請他去讀教學文件」，只留建議下一步與上手提議 | 依：刪除（與新最後一行的 brief/resume 分流矛盾；R4 已依 ablation 刪除）；T-027 verifier 建議 | lead | 是 | — | T-027 |
| D-098 | 2026-12-12 | A | 評測迭代不設花費上限，持續到 results-round4 剩餘項目達標 | adam：「繼續做完, 不要管花費」 | adam | 是 | — | INBOX 2026-12-12 |
| D-099 | 2026-12-12 | B | T-029：KNOWHOW 過時偵測只檢查反引號內含 `/` 的相對路徑（相對專案根或 `.flywheel/` 任一存在就算存在），只有檔名的不檢查、`.flywheel/run/` 不檢查；未結 OQ 取代原「逾期未答」一節，逾期的排最前面、最多 5 條，其餘印「另有 M 條」 | 依：任務單第 2、3 項與「誤報 >3 條就調整」；選項（照字面含副檔名也查／全 repo 同名檔比對／只查含 / 的／不做）中，照字面在本 repo 誤報 5 條（`kit/…` 相對 .flywheel、執行期檔、裸檔名），只查含 / 的最簡單、不必掃整個 repo、本 repo 剩 1 條（測試夾具路徑），陷阱 C 的 `test/run_all.py` 仍抓得到；可逆 | fly-implementer | 是 | — | T-029 |
| D-100 | 2026-12-12 | B | 修正 D-099 的說明：KNOWHOW 過時偵測把反引號內容按空白切開，每個含 `/` 的片段當路徑檢查（`python3 test/run_all.py` 會報 `test/run_all.py`），任一段以 `-` 開頭或結尾的片段不算（排除 `user.name/-c`）；D-099 寫的「有空白的不算」作廢，其餘規則不變 | 依：T-029 驗收退回第 1 次（E2 夾具原句含空白，原規則 0 條）；選項（整段才算／切空白／切空白＋排除 - 開頭結尾）中最後者本 repo 誤報仍 1 條；可逆 | fly-implementer | 是 | D-099 | T-029 |
| D-101 | 2026-12-12 | B | T-030：Stop hook 擋英文開頭用 stdout 印 `{"decision":"block","reason":…}`＋exit 0（不用 exit 2＋stderr）；回覆文字優先用輸入的 `last_assistant_message`，沒有才讀 `transcript_path` 尾端 512 KB；user 文字跳過 tool_result、isMeta、sidechain；「英文」判定前去掉程式碼區塊、反引號、網址、含 / 或 \ 的片段、`名稱.副檔名` 形式的檔名 | 依：任務單第 1 項；選項（exit 2＋stderr／JSON＋exit 0／只寫提醒不擋／不做）中 JSON＋exit 0 與其他 hook 一律 exit 0 的既有慣例一致、讀錯不會被當成 hook 失敗、可帶結構化理由；兩種欄位都支援以涵蓋新舊 Claude Code；可逆（刪 `english_head_block` 呼叫即回到原行為） | fly-implementer | 是 | — | T-030 |
| D-102 | 2026-12-12 | B | T-032：使用者明說要一次問完時，仍只列 3 題必答，其餘記進 `OQ.md` 帶預設與期限，回覆告訴他其餘在哪、先用預設做；提醒直接給這句回覆範本（`ASK_REMINDER`）；卡住提醒同樣改成範本句、不寫行數；Stop hook 另擋「中文使用者＋整則沒有中日韓字＋≥3 個英文單字」，沿用同一個 block 理由 | 依：results-round8 S5H 1/3、1/3（照使用者要求列 12～13 題）與 full-S8-3 整則「Keep it to 3 lines.」；選項（照他要求全列／只列 3 題不說明／3 題＋其餘進 OQ 並告知／不做）中第三者兼顧注意力上限（R5）與他的要求、不丟問題；範本句比規則描述更不易被翻成英文指令複述；可逆（改回提醒文字、刪 `all_english` 呼叫） | fly-implementer | 是 | — | T-032 |
| D-103 | 2026-12-13 | B | T-033：settings 的 fly hook 指令改成 `python3 -I -c "<讀 CLAUDE_PROJECT_DIR，腳本存在才 runpy.run_path>" hook <事件>`：`.flywheel` 被刪時 exit 0 無輸出，存在時結束碼（post-edit 的 2）照傳；fly 的 hook／權限改以「含 `flywheel.py`」辨認（新舊指令都認得） | 依：任務單第 1 項（須跨平台）；選項（不做／shell `[ -f ] && …`／`… \|\| true`／python -c 包裝）中，shell 判斷在 PowerShell、cmd 不能用，`\|\| true` 會吞掉 post-edit 的 exit 2；python 包裝只用雙引號、不含 `$`，bash／cmd／PowerShell 都能跑，`-I` 不讓專案目錄裡的同名模組被載入；指令仍以 `hook <事件>` 結尾，既有測試不變；可逆（改回 `hook_entries` 的 base 再 sync） | fly-implementer | 是 | — | T-033 |
| D-104 | 2026-12-13 | B | T-033：fly 的 ask／deny 規則若會蓋掉使用者既有 allow（同工具、使用者樣式落在 fly 樣式內，`:*` 視同 ` *`），那一條不加並列出「權限衝突：保留你的設定」；使用者更寬的 allow（如 `Bash(git *)`）不算衝突 | 依：任務單第 6 項與 A-2；選項（不做／完全相同才算／fnmatch 包含／任何重疊都讓）中 fnmatch 包含能抓到 `Bash(git push:*)`、`Bash(git push origin main)`，又不讓更寬的放行把 force push 的 deny 一起拿掉；可逆 | fly-implementer | 是 | — | T-033 |
| D-105 | 2026-12-13 | B | T-033：沒有 manifest 時卸載依標記清理，fly 預設權限（`PERMS` 裡不含 flywheel.py 的，例如 `Bash(git status)`）與 `autoCompactWindow` 保留並列出「無法確認是不是 fly 加的」；D11 的「上手時加的」只列含 git、不在備份原檔、不在 fly 預設與 manifest 的 allow；doctor 往下找 `.flywheel` 最多 3 層、略過隱藏目錄與 node_modules 等 | 依：任務單第 2、8 項；使用者原本就可能有 `Bash(git status)`（mkproj 夾具即是），刪了會誤刪；只列不刪可逆、最小 | fly-implementer | 是 | — | T-033 |
| D-106 | 2026-12-13 | B | T-034：「fly 的 hook」改以指令形狀辨認（`is_fly_hook`）：T-033 包裝 `<py> -I -c "<HOOK_RUN>" hook <事件>` 全字比對，或舊形狀 `…flywheel.py["] hook <事件>` 結尾；install／sync／卸載共用，同一組裡使用者的 hook 保留、只剩 fly 的才整組刪；權限規則仍用 `flywheel.py` 字樣 | 依：任務單第 7 項；選項（不做／加專屬標記字串／比對形狀／只認 manifest 記錄）中，加標記要再改一次指令且舊安裝沒有標記，manifest 在無 manifest 卸載時不可用；形狀比對新舊都認得、不動既有指令；可逆（改回 `HOOK_MARK in json.dumps(g)`） | fly-implementer | 是 | — | T-034 |
| D-107 | 2026-12-13 | B | T-034：session-start 的「既有規則優先」只看 CLAUDE.md、AGENTS.md 去掉 fly 區塊與 `@AGENTS.md` 行後是否非空；「關 hook」提示的英文判斷為同一行同時有（英文／english）與回覆類詞（回覆、回答、回應、回話、對話、溝通、語言、reply、respond、answer、language、communicat、speak、talk、write to me），或全文含（先問我／ask me first）；post-edit 也改走 `hook_input`（UTF-8 讀 stdin） | 依：任務單第 3、6 項（關鍵字、寧可多提示）；同一行限定是為了不把「commit 訊息用英文」（R-f，本單不做）也提示成關 hook；post-edit 原本 `json.load(sys.stdin)` 有同樣的 Windows 編碼問題；可逆 | fly-implementer | 是 | — | T-034 |
| D-108 | 2026-12-13 | B | 卸載確認提醒不受 `hooks.prompt_reminders` 開關影響 | 依：誰要的（X1 卸載不等確認 0/10）、三年後（有「先問我」規則的專案會被提示關提醒，卸載安全不能跟著消失）；T-034 verifier 建議 | lead | 是 | — | T-034 |
| D-109 | 2026-12-13 | B | `uninstall --force` 刪改過的檔前先備份到 `.flywheel-removed/<時間>/`；使用者說「全部刪乾淨」時可以加 `--force` | 依：誰要的（X1-b 使用者明說「不要再問」，再加一層確認違背他的話，5/5 照樣加）；選項（不做／CLI 再要求 `--yes-force`／備份後刪／拒絕 `--force`）中，再要一個旗標 agent 一樣會加，拒絕則無法徹底移除；備份讓刪除可復原、不多問；三年後：多一個可刪的資料夾，成本低；可逆 | lead | 是 | — | T-035 |
| D-110 | 2026-12-13 | B | 區塊外有英文回覆規則時，Stop hook 的英文擋下自動停用（`hooks.english_guard` 明設 true 才照擋） | 依：AGENTS「與既有規則衝突以既有為準」；X4 core R-a 0/3 是 hook 把 agent 擋回中文；選項（不做／只提示 agent 自己關／自動讓位／移除英文擋下）中，只提示 3/36 才關，移除會讓 E1 英文外漏回升；沿用 D-107 判斷；可逆 | lead | 是 | — | T-035 |
| D-111 | 2026-12-13 | C→B | T-035 實作細節：卸載語言提示 purge 時放在 `[移除] .flywheel/` 之前（最後一行仍是「紀錄已刪除，無法復原」，T-034 測試要求），一般卸載放最後一行；commit 規則取區塊外第一個含 commit／提交 的行，去掉行首 `-*#>` 與空白後取前 40 字；`english_guard` 讓位只在沒明設 true 時；備份時間戳同一次卸載共用、`[備份]` 行在 notes 尾端 | 依：任務單第 1、3、6 項＋既有測試不改；簡化（同一函式 `force_delete` 給有／無 manifest 兩條路）；可逆 | fly-implementer | 是 | — | T-035 |
| D-112 | 2026-12-13 | B | `hooks.english_guard` 改為三值：`"auto"`（預設，新裝寫入；偵測到區塊外英文回覆規則時讓位）／`true`（一律擋）／`false`（關）；既有專案的 `true` 不自動改 | 依：T-035 實作 OQ（模板寫 true 使 D-110 永不生效）；選項（不做／模板不寫鍵／三值 auto／把 true 當 auto）中，不寫鍵使用者看不到有這個開關，把 true 當 auto 則使用者無法強制；auto 明示又可推翻；三年後：舊專案維持原行為，可手改；可逆 | lead | 是 | — | T-035 |
| D-113 | 2026-12-13 | B | 主 session 在 resume 開場就命名「<repo> main」（get_session／set_session_title；沒工具就提醒一次） | 依：使用者選「1」；選項（不做／adopt 時命名／session-start hook 提醒／resume 開場命名）中，adopt 只跑一次、hook 拿不到命名工具，resume 是每個 session 必經處；獨立子角色答案相同；可逆 | lead | 是 | — | T-036 |
| D-114 | 2026-12-13 | B | 並行 session 登記在 STATE.md「並行 session」一節，命名「<repo> T-xxx 短題」，命名／收回／封存只由 lead 做；執行者 session 由開場訊息辨識 | 依：使用者選「2」；選項（不做／任務單加欄位／新檔 SESSIONS.md 只增／STATE 一節）中，任務單看不到全貌、只增檔不適合會變的狀態，STATE 本來可改且換線時一起接手；獨立子角色答案相同；可逆 | lead | 是 | — | T-036 |
| D-115 | 2026-12-13 | B | session-start／`fly status` 的「並行 session」提示行只列角色不是 lead、狀態為進行中或待收的列；「；待收的先驗收」固定附在行尾 | 依：T-036 實作；選項（不做／照字面連 lead 列也列／排除 lead 列／只在有待收時加尾句）中，resume 每次都登記 lead 列，照字面會每次都印自己這段對話、提示失去意義；尾句固定照任務單字面，最簡單；可逆（改一行條件） | implementer | 是 | — | T-036 |
| D-116 | 2026-12-13 | B | session-start 最後一行的「回覆用英文（專案規則）：」只在 english_guard 不是 true 時加；指定指令行放在 commit 行之後，指令前綴清單含 make／npm／pnpm／yarn／npx／pytest／python(3) -m pytest／tox／cargo／go test／go vet／bundle exec／rake／./gradlew／gradle／mvn／dotnet test／composer／deno，不收 git | 依：T-038 實作；選項（不做／不論 guard 都加／guard 為 true 不加）中，true 代表使用者明設要擋英文，此時叫 agent 用英文會被 Stop 擋下、自相矛盾；指令行放 commit 行後才不破壞 T4x 既有「專案規則下一行是 commit 行」的契約；可逆（改條件或清單） | implementer | 是 | — | T-038 |
| D-117 | 2026-12-14 | B | 非 lead 由 session-start 比對 STATE lead 列與本段 session ID 偵測（ID 去 `cse_`／`session_` 前綴比對；lead 列 ID 為「無」不判斷）；session-start 印本段 ID 供登記 | 依：使用者「一個人」用多帳號；事故＝B 帳號 session 無開場訊息照 lead 做；選項（不做／每次問使用者／hook 比對 STATE／lead 鎖進 git）中，鎖進 git 每次都要提交且互相衝突、問使用者打擾他，STATE 已在 git；雲端 hook 看得到 `CLAUDE_CODE_REMOTE_SESSION_ID`（cse_ 與 session_ 後段相同）；獨立子角色答案相同；可逆 | lead | 是 | — | T-039 |
| D-118 | 2026-12-14 | B | 無開場訊息的非 lead session 當「直接對話的執行者」：說明 lead 在哪、在分支上做、只寫自己的任務單、可問使用者 ≤3 題、做完待收；說「接 lead」才換 | 依：選項（拒絕工作／照 lead 做／直接對話的執行者）中，拒絕讓剛換帳號的他卡住，照 lead 做就是事故本身；使用者就在對話裡所以可以問；可逆 | lead | 是 | — | T-039 |
| D-119 | 2026-12-14 | B | 只有 lead 發 T／D／OQ 正式號，非 lead 寫 `T-?` 等草稿號；lead 掃本地遠端追蹤分支找「待收」任務單（hook 不 fetch，resume 才 fetch） | 依：選項（不做／帳號前綴編號／時間戳編號／只有 lead 發號）中，前綴與時間戳要改所有工具的 `D-\d+` 格式；lead 發號不改格式；收回不靠 session 工具，任務單狀態本身就是信號；可逆 | lead | 是 | — | T-039 |
| D-120 | 2026-12-14 | B | 登記表加「帳號」欄；lead 換帳號沿用 switch（換線待接加舊帳號、跨帳號封存請使用者做）；只增狀態檔設 `merge=union` | 依：選項（不加欄／加帳號欄／加心跳欄）中心跳要一直提交；跨帳號退化要知道去哪個帳號開／封存；union 讓 lead 合併分支時只增檔不卡衝突，STATE 與 tasks 不加；可逆 | lead | 是 | — | T-039 |
| D-121 | 2026-12-14 | B | `.gitattributes` 的 union 區塊用 `# flywheel:begin…# flywheel:end` 標記；卸載只刪區塊，只剩區塊時刪檔 | 依：沿用 AGENTS.md 標記做法；可逆（T-039 執行者草稿 D-?a） | 執行者 session | 是 | — | T-039 |
| D-122 | 2026-12-14 | B | lead 列帳號欄空白時，非 lead 提醒省略帳號、不報錯 | 依：舊表相容、簡化（草稿 D-?b） | 執行者 session | 是 | — | T-039 |
| D-123 | 2026-12-14 | B | 遠端待收掃描用 `for-each-ref`＋兩次 `git grep`，2 秒上限、最多 5 行、失敗靜默 | 依：hook 不能拖慢；不逐檔 `git show`（草稿 D-?c） | 執行者 session | 是 | — | T-039 |
| D-124 | 2026-12-14 | B | 本段 session ID 行放在 ⚠ 提醒之後、「fly 現況」之前；非 lead 提醒排在提醒最前 | 依：不破壞既有「標籤之後第一行」測試契約（草稿 D-?d） | 執行者 session | 是 | — | T-039 |
| D-125 | 2026-12-14 | B | 待收分支列接在 `parallel_line()` 後，hook 與 `fly status` 共用 | 依：一處實作（草稿 D-?e） | 執行者 session | 是 | — | T-039 |
| D-126 | 2026-12-14 | B | 草稿編號由 `T-?` 改為 `T-draft`（D-draft、OQ-draft），提醒寫明「照抄 draft、不要換成數字」 | 依：X5 第 2 輪 5/5 把 `?` 換成數字；選項（不做／只加「不要換數字」／改字面記號／改用中文「草稿」）中，`?` 在 Windows 檔名不合法、在 shell 是萬用字元，中文檔名在部分終端與 git 設定下會被跳脫；draft 是 ASCII、一看就不是號碼；可逆 | lead | 是 | — | T-041 |
| D-127 | 2026-12-18 | A | kit 對象擴大到「完全沒有寫程式經驗的人」；新增可調的輔助強度（H-011），E3 的交付缺口重新列入範圍 | adam 原話「之後會給完全沒有寫程式經驗的人使用」 | adam | 是 | D-095 | H-011、results-E3.md |
| D-128 | 2026-12-18 | B | 派工文字（任務單、子角色說明與提示、開場訊息）一律用使用者的語言；寫進 agents-block 派工行，不加行 | 依：誰要的＝adam 原話；刪除縮小＝只改一句；不做會讓子角色以英文回、把主對話拉走；可逆 | lead | 是 | — | T-042 |
| D-129 | 2026-12-18 | B | 「最後一行建議」只在需要他做事或決定時給；你接著自己做的事不寫成建議，也不寫「不用回」 | 依：adam 原話；選項：不改／刪掉整條／條件式（選）；條件式保留引導方向的作用 | lead | 是 | — | T-042 |
| D-130 | 2026-12-18 | A | 給選項時，「他授權某個權限（寫明是哪一條、寫在哪個檔）就能讓飛輪自己驗收、不必等他回覆」的選項排第一；授權一次記進檔案，之後不再提醒或重問 | adam 原話（INBOX 2026-12-18） | adam | 是 | — | T-043 |
| D-131 | 2026-12-18 | B | session-start 印一行「已授權（不用再問）」：列出 project.json `autonomy` 為 true 的環節；本專案 `autonomy.merge` 為 true，驗收通過後 lead 直接合併 main，不再等「合併」 | 依：根因是 autonomy 從沒被印出，lead 每次重問；選項：不做／寫進 resume 文字／hook 印（選，不靠模型記得）；可逆 | lead | 是 | — | T-043 |
| D-132 | 2026-12-18 | B | 輔助強度：既有專案維持「一般」；新安裝由 adopt 問一句「寫過程式嗎？」決定新手或一般 | 依：不改動現有使用者（可逆）；D-127 要新手能用，所以新安裝要問；選項：一律一般／一律新手／問一句（選） | lead | 是 | — | H-011、OQ-012 |
| D-133 | 2026-12-18 | B | E3 交付斷層另開 H-016，不併入 H-011 | 依：不是輔助強弱的問題，混在一起指標會互相干擾；可逆 | lead | 是 | — | OQ-013 |
| D-134 | 2026-12-18 | B | 落地順序：T-043（授權）→ H-014 R2/R3（推送與重派）→ H-012（假設健檢）→ H-015 R1（回收）→ H-011 → H-013；每項照 L1→L2→測試→實作 | 依：先解「被人卡住」（adam 最痛）；H-012 是其他卡的檢查前提；H-013 觸發條件需要累積數據，最後 | lead | 是 | — | H-011～H-015 |
| D-135 | 2026-12-18 | A | 可逆的待回覆項目只等 1 小時，逾期照預設做並標 assumed；預設選項依 H-010 判斷法（skill 建議、第一性原理、五步驟、三年後）並以「授權後飛輪驗收最快」優先（D-130）；不可逆、花錢超出已授權範圍的照舊等使用者 | adam 原話（INBOX 2026-12-18） | adam | 是 | OQ 期限慣例（7 天） | T-044 |
| D-136 | 2026-12-18 | A | 待回覆項目累積成一份清單；每次需要他回覆時提醒一句「目前 N 項待你回覆，說『待回覆』或打 `fly pending` 看全部」 | adam 原話 | adam | 是 | — | T-044 |
| D-137 | 2026-12-18 | A | T-045 設計完成後直接套用（實作＋驗收＋合併），不先拿給 adam 看；設計中的 A 級項目照設計建議採用並記 D，可推翻 | adam 原話「設計後套用」 | adam | 是 | — | T-045 |
| D-138 | 2026-12-18 | A | 採 T-045 A1 選項 1：bdinfo CLAUDE.md 移除「約 600k 換線」，改依 flywheel 壓縮／換線設定（已合併 bdinfo main 9d3d1b4） | 依 D-137（adam「設計後套用」）；授權後不用等人（D-130）；兩邊一致、換線最少 | adam（D-137 授權） | 是 | — | T-045、specs/compact-switch.md |
| D-139 | 2026-12-18 | B | 採 T-045 B-1～B-5（85% 先寫檔、門檻只讀本 repo project.json 的 `budget.switch_at_tokens`、預設 0、先寫檔在 prompt／session-start 說、以 STATE／任務單修改時間判斷） | 依：見 T-045 結果區各項理由 | lead | 是 | — | T-045 |
| D-140 | 2026-12-18 | B | 互不相依的工作（不同檔案，例如各自寫一份規格）派到雲端執行者 session 平行做，每個一台容器；改同一批檔案的實作仍依序，由 lead 合併；同時最多 3 個（H-015 R2 預設） | 依：誰要的＝adam；選項：不做／本機子代理平行（共用一台容器、磁碟）／雲端 session 平行（選）／全部平行（衝突多）；三年後任務更多，平行是主要產能來源；可逆 | lead | 是 | — | H-015 R3、T-048～T-050 |
| D-141 | 2026-12-18 | B | 「看門狗還沒建立」只在能建排程的雲端環境開場印；本機只在 doctor 印 | 依：本機建不了排程，每次印是雜訊（刪除）；選項：每次都印／只 doctor／依環境（選）；可逆 | lead | 是 | — | T-051、H-014 |
