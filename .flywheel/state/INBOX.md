# INBOX

> 使用者的原話與零散想法先放這裡，不必整理、不必完整。
> 只增不改。`inbox-triage` 分類後在行尾標記去向，例如 `→ H-003`、`→ OQ-012`、`→ 併入 H-001 規則 R2`、`→ 不做（D-009）`。

## 未分類

- 2026-12-06 adam：「舊的main session 我可以關掉嗎？ 還是？ 好想留著會讓人不知道要不要處理」（換線後舊對話的去留讓人困惑；switch 目前規定只改名、不封存）→ 待再討論（2026-12-06 adam 決定先手動封存舊對話）
- 2026-12-06 adam（在 datagc 發現）：「上手練習明明 6 個都做完了，fly status 還顯示『上手還沒開始』」（初判：`next_lines()` 只要 `project.json` 的 `commands.check` 是空的就判定「還沒開始」，完全不看 ONBOARDING 的勾選；datagc 可能沒設 check 指令。待到 datagc 確認 project.json 與 ONBOARDING.md 再修）→ T-010（0.8.2）
- 2026-12-06 adam：「https://github.com/obra/superpowers 幫我研究一下」（研究結果的可借鏡候選：① 用子代理跑「沒有 skill 先失敗、有 skill 才通過」的壓力情境測 skill；② 讀對話紀錄、每項發現附 `路徑:行號` 證據的診斷 skill，可給 retro 用；③ skill 大小測試：壓縮後 skill 只保留前 20,000 字元，kit 最大的 onboard 7,941 位元組，目前安全；④ 自行裁決時記「決定／理由／錯了的代價」）
- 2026-12-08 adam：「把 P2＋P3 記進 INBOX」（來源：dc-ops 12-07 上游提案，kit 0.5.1。P2：AGENTS.md 規定 OQ 逾期照預設做並標 assumed，但 0.9.0 的 bin 與 oq／decision-card skill 都沒有任何檢查；提案在 status／next 或 check --fast 列出逾期 OQ，並加 `fly oq assume <ID>`。P3：通用的答案入帳入口 `fly answer <ID> <選項> [補充]`。lead 看法：兩者是同一個寫入動作（改 OQ 狀態＋DECISIONS 一列），合成一個入口設計；先做只讀的逾期列表；冪等鍵用 ID＋選項，不含時間，同一答案重送略過、改選記成改答並保留原列；網頁／手機入口先不進通用版。P1 只收「decision-card 必寫 OQ 列含期限與預設」，卡 JSON 留在 dc-ops；P4 不收）

## 已分類

- 2026-12-06 adam：「我發現飛輪沒有去看對話紀錄是否過長，做好交接自動換線的功能」 → H-001
- 2026-12-06 adam：「onboard 是不是可以走完一輪授權或建立被允許的飛輪環節呢？」 → H-002
- 2026-12-06 adam：「應該要有skill 來換線。 而換線後的名稱可以設《repo》main」 → 併入 H-001 規則 R1
- 2026-12-03 adam：「評估 repo 是否需要或者可以加上圖片中的skill（llm-council）？我需要有跳脫思維的 agent 功能」 → D-008
- 2026-12-06 adam：「當作這個案子轉了三年後，哪些資料或者檔案會持續長大，最後失去意義，也就是那個環節沒有被好好的管理，讓一開始好用，但會越來越難用的地方呢？」 → H-003
