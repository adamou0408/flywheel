# INBOX

> 使用者的原話與零散想法先放這裡，不必整理、不必完整。
> 只增不改。`inbox-triage` 分類後在行尾標記去向，例如 `→ H-003`、`→ OQ-012`、`→ 併入 H-001 規則 R2`、`→ 不做（D-009）`。

## 未分類


## 已分類

- 2026-12-10 adam：「我只能一步一步做嗎？ 不是透過假設卡我訂方向就好了？」（P7 的例子一題一題問、每步等確認；對應 H-006 P4「B／C 類問題還是一直問」） 〔2026-12-11 分類〕→ D-042；H-006 P4
- 2026-12-10 adam：「https://claude.com/resources/articles/how-anthropics-engineers-turn-ideas-into-ai-agents」（隨 P7 減法時機一起丟出。讀後摘要：5 階段 13 步的 agent 上線流程；減法相關：①建之前先排除「其實是確定性規則／現成工具」的工作 ②準備度不足就暫緩並列待補 ③重設計流程時有些步驟會消失 ④反覆改進前先設預算與停止規則；其他可借鏡：驗收標準建置前書面確認、失敗先分群修最常見、凍結 golden set 另留 held-out。待 P7 減法例子確認後分類） 〔2026-12-10 分類〕→ ④併入 H-006 R7g；①～③已有對應（任務前三問、DoR、refine）；其他借鏡暫不處理
- 2026-12-10 adam：「自動壓縮應該算是在主MAIN SESSION 透過壓縮的方式, 節省TOKEN 使用量, 但1M太大了. 我覺得應該要壓在 200K 可能會合適一點. 所以有壓縮, 應該就不太用換線, 其餘都是開任務出去, 照理說session 都是新的 , 要用滿或者觸發compact 與換線規則應該是很小才對.」（與 OQ-002 答案「到點直接換」不同） 〔2026-12-10 分類〕→ H-001 R5、R6（D-033）；200K → H-006 P5
- 2026-12-06 adam：「舊的main session 我可以關掉嗎？ 還是？ 好想留著會讓人不知道要不要處理」（換線後舊對話的去留讓人困惑；switch 目前規定只改名、不封存）→ 待再討論（2026-12-06 adam 決定先手動封存舊對話） 〔2026-12-10 分類〕→ 併入 H-006 P2
- 2026-12-06 adam（在 datagc 發現）：「上手練習明明 6 個都做完了，fly status 還顯示『上手還沒開始』」（初判：`next_lines()` 只要 `project.json` 的 `commands.check` 是空的就判定「還沒開始」，完全不看 ONBOARDING 的勾選；datagc 可能沒設 check 指令。待到 datagc 確認 project.json 與 ONBOARDING.md 再修）→ T-010（0.8.2） 〔2026-12-10 分類〕→ T-010 已完成
- 2026-12-06 adam：「https://github.com/obra/superpowers 幫我研究一下」（研究結果的可借鏡候選：① 用子代理跑「沒有 skill 先失敗、有 skill 才通過」的壓力情境測 skill；② 讀對話紀錄、每項發現附 `路徑:行號` 證據的診斷 skill，可給 retro 用；③ skill 大小測試：壓縮後 skill 只保留前 20,000 字元，kit 最大的 onboard 7,941 位元組，目前安全；④ 自行裁決時記「決定／理由／錯了的代價」） 〔2026-12-10 分類〕→ ①併入 H-006 P3；②T-012；③T-011；④暫不處理（下一輪 retro 再決定）
- 2026-12-08 adam：「把 P2＋P3 記進 INBOX」（來源：dc-ops 12-07 上游提案，kit 0.5.1。P2：AGENTS.md 規定 OQ 逾期照預設做並標 assumed，但 0.9.0 的 bin 與 oq／decision-card skill 都沒有任何檢查；提案在 status／next 或 check --fast 列出逾期 OQ，並加 `fly oq assume <ID>`。P3：通用的答案入帳入口 `fly answer <ID> <選項> [補充]`。lead 看法：兩者是同一個寫入動作（改 OQ 狀態＋DECISIONS 一列），合成一個入口設計；先做只讀的逾期列表；冪等鍵用 ID＋選項，不含時間，同一答案重送略過、改選記成改答並保留原列；網頁／手機入口先不進通用版。P1 只收「decision-card 必寫 OQ 列含期限與預設」，卡 JSON 留在 dc-ops；P4 不收） 〔2026-12-10 分類〕→ H-007（L1）
- 2026-12-08 adam：「把角色衝突和上線回饋記進 INBOX」（來源：adam 早期專案 github.com/adamou0408/mrpps，2026-04。① 角色衝突：mrpps 有 personas/ 與 conflicts/CONFLICT-NNN（例：大數據要開放探索、MIS 要最小權限；AI 只列 2–3 方案不裁決，人選定並記決策者與理由）；flywheel 沒有角色概念，example-mapping 只對單一使用者找例子，跨部門專案（dc-ops、datagc）會漏掉部門間對立的需求；可能做法：example-mapping 先列相關角色，再找互相對立的例子，對立點走 decision-card。② 上線回饋：mrpps 把監控告警、部署 rollback 自動建成 intake，30 分鐘內重複去重、24 小時 3 次以上升級；flywheel 循環停在 retro，process-guide 只有一行「上線後有指標」；等有專案真的上線再做，去重與升級數字可沿用。附帶：任務單「追溯」欄目前沒有檢查擋下空白，可併入之後的檢查） 〔2026-12-10 分類〕→ ①OQ-008；②暫不處理（等有專案真的上線）
- 2026-12-09 adam：「我需要讓這個flywheel 給其他人安裝後，就有讓開發飛輪轉起來的能力！ 這些事我開發的經驗累積，可以share 給其他人直接套用」（現況：只有 kit/ 會發行，state/ 的 KNOWHOW、失敗紀錄不發行；經驗要先被 retro／teach 改進 skill 才會帶給別人；別的專案回饋到 kit 沒有固定管道，dc-ops 的提案是手動帶回來的）→ 待討論（A 級：方向） 〔2026-12-10 分類〕→ OQ-009（A 級決策卡）

- 2026-12-09 adam：「P7 沒錯 P7 什麼時候可以call 第一性原理與五步驟 什麼時候該減法 待辦事項與inbox什麼時候該處理」→ H-006 P7
- 2026-12-09 adam（回答「想讓別人第一週少踩哪些坑」）：「「hook 沒載入」（F-019）／「換線後不知道舊對話怎麼處理」／skill 沒有正確觸發／b/c 類問題還是會一直問／context max 沒有下降到200K （費用的考量沒有設定好）／授權的部分也要初始化給flywheel／有些skill 很深入，需要在適當的時候建議使用，或自動使用」→ H-006（L1 草稿）
- 2026-12-09 adam：「那會worktree 目前會怎麼做呢？ sunagent 與 新開子任務session 之類的呢？」「缺口的部分已知就討論一下假設卡怎麼做」（缺口：多個 subagent 同改一個工作目錄會互蓋；雲端子 session 各自 clone，只能靠 push 交換，STATE.md 誰能寫沒規定）→ H-005（L1 草稿）
- 2026-12-06 adam：「我發現飛輪沒有去看對話紀錄是否過長，做好交接自動換線的功能」 → H-001
- 2026-12-06 adam：「onboard 是不是可以走完一輪授權或建立被允許的飛輪環節呢？」 → H-002
- 2026-12-06 adam：「應該要有skill 來換線。 而換線後的名稱可以設《repo》main」 → 併入 H-001 規則 R1
- 2026-12-03 adam：「評估 repo 是否需要或者可以加上圖片中的skill（llm-council）？我需要有跳脫思維的 agent 功能」 → D-008
- 2026-12-06 adam：「當作這個案子轉了三年後，哪些資料或者檔案會持續長大，最後失去意義，也就是那個環節沒有被好好的管理，讓一開始好用，但會越來越難用的地方呢？」 → H-003
- 2026-12-12 adam：「main session的執掌應該要有哪些，現在有哪些了呢？ 閉環要注意哪些項目，目前做到哪些呢？ main 會有哪些突發狀況，包含error handle，與HA 要怎麼做呢？」 → 已回盤點；缺口待 adam 定方向（候選 H-008）
- 2026-12-12 adam：「ZPD 最常見的意思是「近側發展區」（Zone of Proximal Development）與 query rewriting / query expansion，再加上圖書資訊學的 controlled vocabulary（受控詞彙）。醫學界的 UMLS 和 MeSH 做的就是「白話症狀 → 專業術語」這件事 有加入flywheel的必要性嗎？ 概念是我想要搜集各領域的專有名詞字典，讓使用者白話問問題的時候可以找相似的專有名詞名詞改寫prompt 給ai做出更專業的判斷。」 → 已回判斷，待 adam 定方向〔2026-12-12 adam 澄清：任務單用術語、回話探測 ZPD → H-009〕
- 2026-12-12 adam：「H8 做完」 → H-008 加 R5～R7（推送失敗做法、hook 出錯紀錄、完成沒驗收紅燈），T-020
- 2026-12-12 lead（T-020 verifier 觀察）：R7 用子字串比對，「未通過」「不通過」也會被當成通過；閘門擋下時最後一行仍印「check_fast：通過」容易看錯 → 待 retro 決定要不要收緊〔retro 2026-12-12：沒有真實誤判紀錄，先不收緊〕
- 2026-12-12 adam：「目前所有的 context window 是在两百 K 的长度，其实不用再换线。」 → lead 不再因用量百分比主動提換線；靠自動壓縮接續（同 D-033）。壓縮 3 次的換線提醒暫留，待 adam 定
- 2026-12-12 adam：「你的建議是換線還是靠壓縮？」→ lead 建議壓縮為主、提醒留著；adam：「那兩條路都要支援，default 壓縮」 → H-001 R7、T-021
- 2026-12-12 adam：「你可以換線測試嗎？」 → 照 fly-switch 換線到新雲端對話「flywheel main」
- 2026-12-12 adam：「剛剛上一個main，好像卡住在沒有技能換線，其實是可以繼續的，以及換到新的後，沒有把session 收掉」 → H-001 R8、T-022
- 2026-12-12 T-022 驗收附帶：specs/H-001-switch.md 介面表「STATE.md 範本」列的〔…〕在最後一個 `|` 之後，GitHub 顯示會丟掉，移進第 3 欄（C 級，下次動到該檔順手修）
- 2026-12-12 練習 6 新手角度發現：`fly board`「需求走到哪裡」五欄全空，但 fly status 有 9 張假設卡在 L1～L3（成熟度欄是長句，board 可能比對不到）；任務表 15 列有 14 列已完成，看不出現在誰在做 → T-023
- 2026-12-12 adam：「把 H-001～H-004 改成 L4」 → 四張卡成熟度改 L4（任務皆驗收通過）
- 2026-12-12 adam：「① ② 都核准，連同掃描誤報一起做」 → T-024（F-022 fly ledger、F-023 verify 越界、F-024 evidence 誤報）
- 2026-12-12 adam：「下次在我電腦上開對話時，提醒我一起測授權初始化」 → STATE 下一步 0 加「第一句回覆就提醒」與判斷方式
- 2026-12-12 實測 P6 前發現：adam 電腦是 Windows，D:\flywheel 不是 git repo（還沒 clone）；hook 指令寫死 `python3`，Windows 可能只有 `python` → hook 會全部失效，clone 後第一個要驗的就是這個（H-006）
- 2026-12-13 P6 實測（adam 電腦，Claude 桌面版 Code 分頁、auto mode、worktree）：hook 用 `python3` 可執行（WindowsApps 的 python3），先前的 python3 風險未發生；adam 練習 7 選「5 要問，其他不用問」並寫入；agent 改 `.claude/settings.json` 沒有跳確認框（推測 auto mode 自動放行，adam 未回覆畫面上有沒有看到）；`prompts.log` 沒有產生 → auto mode 下 H-002 的「確認次數」指標量不到（H-002、H-006 P6）
- 2026-12-13 P6 實測發現：在 worktree 裡開對話，`$CLAUDE_PROJECT_DIR` 指向主 checkout（D:\flywheel\repo），hook 把紀錄寫進主 checkout 的 `.flywheel/run/`，worktree 裡的 `fly check --fast` 找不到 → 誤報「這段對話沒有跑過 session-start hook」（H-006 P1）
- 2026-12-13 adam：「把這個 repo 搬到 D:\flywheel」 → repo 根目錄從 D:\flywheel\repo 改為 D:\flywheel（也解掉 F-019 開在上層資料夾 hook 沒載入的坑）
- 2026-12-12 adam：「請派 advisor 建議怎麼評測這個flywheel 專案. 也允許派多個測試實驗來feedback . 後迭代改進專案.」 → 雲端 session：先派 advisor 提評測框架與實驗設計，再派子代理跑實驗，依結果改 kit
- 2026-12-12 adam：「有維持著人的注意力是少得, 並且引導人給定方向嗎?」 → lead 自評：本 session 回報太碎（stop hook 觸發的「已 commit」訊息也回給他）；評測框架缺「人的注意力」維度（每任務打擾次數、要讀的字數、方向題 vs 細節題比例）；改為只在里程碑回報，並把方向題做成選項
- 2026-12-12 adam：「繼續做完, 不要管花費」 → 評測迭代不再設花費上限，做到剩餘項目達標（T-029 起）
- 2026-12-13 adam：「移除以及案子中途安裝的情境呢？ 可以請剛剛得fable也思考一下嗎？」 → 派 fable 模型顧問設計「卸載」與「專案進行中才安裝」的評測，接著照同流程跑實驗、修、驗收
- 2026-12-13 adam：「另外session 的管理與session name 的管理要怎麼做，誰負責？ 從什麼階段接入都可以嗎？」 → 已回答現況（lead 負責、switch 命名、resume 任何階段可接）；缺口：第一段對話不命名、平行 session 無登記，待他選是否補
- 2026-12-14 adam：「若用不同帳號, 開發同一個專案.  這個flywheel 要怎麼設計與處理呢?」（附截圖：兩個帳號各開一個 session 改同一 repo，其中一個發現另一帳號的 agent main 才是 lead，改到自己的 worktree） → 待他回答是否同一人，再開假設卡設計「多帳號」
- 2026-12-18 adam：「flywheel 在任務給subagent對話會有英文，有可能導致對話被拉走說英文，請改善。」 → T-042（派工文字一律用使用者語言）
- 2026-12-18 adam：「回覆的結尾還是有明明你已經在執行了，還要建議我回覆的動作」 → T-042（只有需要他做事或決定時才給最後一行建議）
- 2026-12-18 adam：「系統運行的HA 要加強」 → OQ-011（問他遇到的是哪種中斷），預設先做「每步推送＋待收逾時重派」
- 2026-12-18 adam：「系統輔助的強弱是可以調整的嗎？ 之後會給完全沒有寫程式經驗的人使用」 → D-127 推翻 D-095；H-011 輔助強度
- 2026-12-18 adam：「hypothesis的任務，是否有重疊，或者方向錯誤，是否有合適的檢查機制或者觸發條件」 → H-012 假設健檢觸發
- 2026-12-18 adam：「從第一個hypothesis出發後，程式框架就被定了，需求越來越多會有時間點做系統的技術棧重選與重構的機制嗎？」 → H-013 架構重選觸發
