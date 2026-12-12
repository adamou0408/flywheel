# RETRO

> 每輪迭代結束由 `retro` skill 新增一段。只增不改。
> 失敗編號 `F-xxx` 是 skill 規則的來源依據。

## 失敗紀錄

| ID | 日期 | 發生什麼事 | 哪個環節漏掉 | 處置（改 skill／改 hook／改 CI／不處理） |
| --- | --- | --- | --- | --- |
| F-000 | <日期> | （範例）實作時自行新增規格沒有的欄位 | 設計→開發 | 改檢查：契約與程式碼不一致即失敗 |
| F-001 | 2026-12-06 | Windows 繁中（cp950）輸出被導向時，`fly doctor` 印 ✓ 丟 UnicodeEncodeError | 測試只在 Linux 跑過 | 改程式：輸出一律 UTF-8；加測試 |
| F-002 | 2026-12-06 | bootstrap 升級整個取代 kit；retro 卻叫專案直接改 kit 的 skill，修改會無聲遺失 | skill 與工具之間沒有對照 | 改程式：升級前比對 SHA256SUMS（D-001）；改 install.md、retro |
| F-003 | 2026-12-06 | test.sh 在 Windows 有假失敗：/tmp 路徑交給 Windows Python、stdin 以 cp950 讀取 | 測試只在 Linux 跑過 | 改測試 |
| F-004 | 2026-12-06 | `fly sync` 不記得安裝時的 `--no-perms`，把權限規則加回 settings | 旗標沒有寫進 manifest | 改程式：manifest 記 options，--no-perms 會移除之前加的；加測試 |
| F-005 | 2026-12-06 | build.py 在 Windows 把 BOOTSTRAP.md、SHA256SUMS 寫成 CRLF | 用 write_text 未指定換行 | 改程式：寫入位元組 |
| F-006 | 2026-12-06 | 在 repo 上安裝後，build 會拒絕打包（或把狀態檔發出去），測試也會複製狀態檔 | 沒預期 kit 會裝在自己身上 | 改 build 與 test 只取發行的部分（D-004） |
| F-007 | 2026-12-06 | 範本引用不存在的段落：DECISIONS 寫「AGENTS.md 第 6 節」、OQ 寫「第 7 節」；安裝回報「原檔已備份」但沒有備份 | 改規則區塊時沒同步範本 | 尚未處理 |
| F-008 | 2026-12-06 | 同名衝突跳過 kit skill 後，agent 定義仍引用 `fly-oq`，載入專案自己不相干的 skill | 投影 agent 時用「打算投影」而非「實際投影」的清單 | 改程式：只引用實際投影的 skill；加測試。F-007 同批處理（T-003） |
| F-009 | 2026-12-06 | post-edit hook 逾時只結束 shell，孫程序繼續跑 | subprocess.run 的 timeout 只殺直接子程序 | 改程式：`run_tree()` 結束整個程序樹；加測試 |
| F-010 | 2026-12-06 | test.sh 用 GNU 專用的 `sed -i`、`sha256sum`、`grep '\|'`，README 卻說只需要 Python | 測試只在 Linux 跑過 | 改測試；macOS 尚未實跑 |
| F-011 | 2026-12-06 | 投影 agent 時，frontmatter 結尾的 `---` 被黏到最後一個 skill 名稱後（`fly-oq---`），4 個 agent 的 frontmatter 都不完整 | 正規表示式的 `\s*$` 吃掉換行；測試只用 grep 找名稱，沒檢查結構 | 改程式（T-003 順帶修正）；加測試檢查結尾 `---` |
| F-012 | 2026-12-06 | dry-run 時若 manifest 有紀錄但備份檔被刪，仍回報「已備份」 | 預演時無法確認備份是否存在，條件直接放行 | 尚未處理（驗收時發現，不影響實際安裝） |
| F-013 | 2026-12-06 | 任務單的允許修改路徑漏列 `fly sync` 的衍生輸出，驗收被退回 | 寫任務單時沒想到改 kit 會連動投影 | 尚未處理；候選：任務單範本或 build-loop 提醒「改 kit 要列投影」 |
| F-014 | 2026-12-06 | 換線 hook 用字串比對找壓縮分界，對話內文提到 compact_boundary 就不觸發；怪格式會崩潰 exit 1 | 實作只測了正常格式 | 改程式：解析 JSON 判斷 type／subtype、一律放行；加測試（T-005 退回 1 次） |
| F-015 | 2026-12-06 | 紀錄檔尾端有認得的行但沒有主對話用量時，用整檔大小 ÷ 4 估算，可能高估、提早換線 | 規格的退回估算沿用了已知不可靠的檔案大小 | 尚未處理：每段只擋一次，影響有限；累積實測後再決定改成不擋 |
| F-016 | 2026-12-06 | 第一次實際換線：switch skill 說 `<repo>` 取 git 根目錄的資料夾名稱，本 repo 放在 `repo/` 底下會變成「repo main」，和使用者說的「flywheel main」不符 | 規格只考慮資料夾名稱等於 repo 名稱的情況 | 尚未處理：這次手動用「flywheel main」；建議改為優先用 git remote 的 repo 名稱 |
| F-017 | 2026-12-06 | 用 Bash heredoc 跑 Python 改檔時，字串裡的 `\t`、`\n` 被轉成真的字元：T-005 一次，T-009 兩次（`flywheel.py` 寫壞、KNOWHOW 的表格列被拆成兩行，後者由 verifier 抓到） | KNOWHOW 已有這條，lead 仍照舊寫法做；沒有檢查能在改完當下抓到 | 待使用者核准：設定 `check_fast`（OQ-001）讓改程式當下就抓到；狀態檔表格加結構檢查 |
| F-018 | 2026-12-06 | 換線後的新對話裡，`fly status` 仍顯示「對話用量約 97%」：那是上一段對話（甚至是手動測試 probe2）留下的 `run/usage.json` | 用量檔不分對話；新對話開始時沒有清掉 | 待使用者核准：session-start 遇到新對話時刪除舊的用量檔 |
| F-019 | 2026-12-06 | 換線開的新對話工作目錄是 repo 的上層 `D:\flywheel`，repo 的 `.claude/` 沒有載入：session-start、Stop（換線）、PermissionRequest（計數）hook 都沒跑，`fly-verifier` 子代理也叫不到，只能靠 lead 手動讀檔與改用一般子代理 | switch skill 只規定新對話的名稱，沒規定要在 git 根目錄開；本 repo 又放在子資料夾（同 F-016 的背景） | 待使用者核准：switch 第 5 步寫明新對話要在 git 根目錄開；新對話接手時若沒看到 session-start 的輸出就提醒使用者 |
| F-020 | 2026-12-06 | 再發生：F-017 套用 retro 修改時，用 heredoc 的 Python 寫 STATE，路徑 `D:\flywheel\repo` 裡的 `\f`、`\r` 變成控制字元 | 剛設的 check_fast 只檢查程式碼，管不到狀態檔；lead 仍沒改寫法 | 已修正；下輪 retro 考慮狀態檔控制字元檢查，或 lead 改含反斜線的內容一律用 Edit |
| F-021 | 2026-12-12 | onboard：adam 早就用過 INBOX、假設卡、OQ、換線、KNOWHOW，練習清單仍全部未勾，他問「做練習我能獲得什麼？」，最後選「1～5 標成做過，只做 6」 | onboard 開始前沒看使用紀錄判斷哪些練習已實際發生 | 先不處理；再發生一次就改 onboard：開始前對照狀態檔，已發生過的練習直接打勾 |

## 各輪回顧

<!-- retro skill 在此之下新增 -->

## 2026-12-06 第 1 輪
- 指標：問使用者 21（上輪：無，第一輪）｜退回 2（上輪：無）｜check-fast 未設定（OQ-001）｜check 27 秒（上限 300）
- 規則總行數：1093（H-003 基準 1074，T-008 +3、T-009 +16）
- H-001：換線 1／5 次，補充 0／1 次｜H-003 接手讀入行數：session-start 59 + AGENTS.md 62 = 121（基準 117，目標 ≤ 234）
- 新增失敗：F-017、F-018、F-019
- 刪除：無（`fly rules` 沒有刪除候選：所有失敗都是本週發生；15 個 skill 的規則來源仍是「初版」，無從判斷）
- 移到檢查或 hook：待核准（F-017 → check_fast；F-018 → session-start 清用量檔）
- 新增或修改：待核准（switch：在 git 根目錄開新對話、名稱優先用 git remote（src: F-016、F-019）；任務單範本：改 kit 要列 gen／sync 衍生輸出（src: F-013））
- 新增的資產：`fly decisions`、`fly rules`、30 天成本行、確認次數計數、T4c／T4d 31 個測試；KNOWHOW 4 條
- 資源觀察：問使用者集中在例子對齊（T-004 6、T-006 4、T-007 7），屬於該問的；兩次退回原因不同（F-013、F-014），不加規則；實作任務 T-008、T-009 都是 0 問 0 退回
- 核准：4 項全部（adam 2026-12-06），套用於 0.8.1：check_fast、session-start 清用量檔、switch 兩處、任務單範本一行；`fly check` PASS 106
