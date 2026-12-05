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

## 各輪回顧

<!-- retro skill 在此之下新增 -->
