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
