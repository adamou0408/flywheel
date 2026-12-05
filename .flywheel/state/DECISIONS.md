# 決策紀錄

> 只增不改。推翻舊決策時新增一筆，在「取代」欄註明。等級定義見 `AGENTS.md` 第 6 節。

| ID | 日期 | 等級 | 決定 | 理由 | 誰決定 | 可逆 | 取代 | 關聯 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| D-000 | <日期> | A | （範例）採用 fly，profile core，階段 mid | 需要跨 session 交接與 OQ 管理 | 使用者 | 是 | — | — |
| D-001 | 2026-12-06 | A | 升級時發現 kit 被改過就停下並列出，`--force` 才覆蓋 | 保護照 retro 指示改過 kit 的專案；與「只改 local」不衝突 | 使用者 | 是 | — | F-002 |
| D-002 | 2026-12-06 | A | flywheel repo 自己安裝 flywheel，profile full、target claude、階段 mid | 沒有紀錄，retro／refine 無法判斷規則該不該留 | 使用者 | 是（fly uninstall） | — | — |
| D-003 | 2026-12-06 | B | 安裝時加 `--no-perms` | agent 不替自己放寬權限；使用者要的話自行加 | agent | 是 | — | F-004 |
| D-004 | 2026-12-06 | B | build 只打包 README、bin、kit、local/skills/README | 裝上 flywheel 後 `.flywheel/` 有 repo 自己的狀態，不能發給使用者 | agent | 是 | — | F-006 |
| D-005 | 2026-12-06 | B | `commands.check_fast` 先不設定，列為 OQ-001 | adopt：只填專案已經在用的指令，不發明 | agent | 是 | — | OQ-001 |
