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

## 各輪回顧

<!-- retro skill 在此之下新增 -->
