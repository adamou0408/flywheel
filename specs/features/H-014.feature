# 追溯：H-014 R1～R4、D-130、D-131、OQ-015、OQ-018；規格 specs/H-014.md（S1～S27）
# 用詞：進度行＝任務單「- 進度：第 N 步完成（一句話）」；活著的 lead＝最後動靜 ≤ budget.lead_lock_minutes；看門狗＝每 budget.watchdog_hours 小時開新對話的排程

Feature: 運行不中斷：不被人的回覆卡住，任何一段斷掉都接得回來

  Scenario: R1-例1 已授權合併就不再問
    Given project.json 的 autonomy.merge 為 true
    And T-050 驗收通過
    When lead 收件
    Then 直接合併 main，回報沒有「要合併嗎」
    And session-start 有一行「已授權（不用再問）：」列出合併

  Scenario: R1-例2 可授權的選項排第一
    Given lead 要請 adam 決定「每輪檢討要不要先問你」
    When lead 給選項
    Then 第一個選項是授權 retro，寫明改 project.json 的 autonomy.retro

  Scenario: R1-例3 A 級照樣問但不整個停下
    Given 有一件花錢的 A 級事項等 adam 回覆
    When lead 問 adam
    Then 沒被這件擋住的其他工作照常繼續

  Scenario: R2-例1 每完成一步就推送並寫進度
    Given 執行者在任務分支 task/T-050 做 T-050
    When 完成第 2 步、fly check --fast 綠燈並提交
    Then 同一回合推送 task/T-050
    And 任務單有「- 進度：第 2 步完成（…）」

  Scenario: R2-例2 標待收時連結果一起推送，不推 main
    Given 執行者做完 T-050
    When 任務單改成「待收」
    Then 結果與狀態一起推送到 task/T-050
    And main 沒有新提交

  Scenario: R2-例4 沒有遠端時開工說一次
    Given git repo 沒有任何 remote
    When session-start hook 執行
    Then 輸出有「⚠ 這個專案沒有遠端備份：主機被回收就會遺失沒備份的工作」
    And exit 0

  Scenario: R3-例1 逾時提醒附上最後推到第幾步
    Given T-051 狀態「進行中」，分支欄是 task/T-051，最後更新在 30 小時前
    And 遠端 task/T-051 上的任務單進度行是「第 3 步完成（寫測試）」
    When 跑 fly next
    Then 第一項是「T-051 已 30 小時沒更新，最後推上去：第 3 步完成（寫測試）（task/T-051）；確認執行者還在，或重派從下一步接著做」

  Scenario: R3-例2 遠端分支剛推過就不提醒
    Given T-052 在 main 上的任務單 30 小時沒提交
    And 遠端 task/T-052 2 小時前有提交
    When 跑 fly next
    Then 沒有 T-052 的「沒更新」提醒

  Scenario: R3-例3 lead 確認仍在做
    Given T-051 已 30 小時沒更新，任務單有「- 確認仍在做：」5 小時前
    When 跑 fly next
    Then 沒有 T-051 的「沒更新」提醒

  Scenario: R3-例5 沒有進度行時用最後提交標題
    Given T-051 逾時，遠端 task/T-051 存在但任務單沒有進度行，最後提交標題「加入解析器測試」
    When 跑 fly next
    Then 提醒含「最後推上去：提交『加入解析器測試』（task/T-051）」

  Scenario: R3-降級 沒有分支或 git 失敗
    Given T-051 逾時，分支欄空白或遠端沒有該分支或 git 失敗
    When 跑 fly next
    Then 提醒是「T-051 已 30 小時沒更新：確認執行者結果，或重派」

  Scenario: R3-重派 新執行者從下一步接著做
    Given T-051 重派給新的執行者 session，遠端進度行是「第 3 步完成」
    When 新執行者開工
    Then 先 fetch task/T-051 並讀進度行
    And 從第 4 步開始，不重做第 1～3 步

  Scenario: R3-例4 原執行者也推了就寫 OQ
    Given 重派後原執行者也推了第 4 步
    When 新執行者推送遇到衝突
    Then 先合併，衝突寫成 OQ 交 lead，不強制推送

  Scenario: R4-例1 舊 lead 已斷，adam 開的新對話接回 lead
    Given STATE 並行 session 的 lead 列是舊對話，最後動靜在 2 小時前（14:05）
    And 開場訊息不是執行者 session
    When adam 開新對話
    Then 新對話把 lead 列改成自己的 ID 並命名「flywheel main」
    And 回報第一句是「上一段 main 在 14:05 後沒有動靜，已接手」

  Scenario: R4-例2 舊 lead 還活著不搶
    Given lead 列的對話 10 分鐘前還有動靜
    When adam 開新對話
    Then 不改 lead 列，提醒另一段對話還在用，請 adam 確認關了再說「接 lead」

  Scenario: R4-例2b 動靜不確定也不搶
    Given get_session 與本機鎖都拿不到舊 lead 的動靜
    When adam 開新對話
    Then 不改 lead 列，第一句說「不確定上一段 main 是否還在；確定關了請說『接 lead』」

  Scenario: R4-例3 問 adam 的事同時寫進 OQ
    Given lead 問 adam「報表要給誰看？」
    When 問題送出的同一回合
    Then OQ.md 有這一題，附預設與期限
    And lead 之後斷掉，新 lead 開場第一句重問這一題

  Scenario: R4-例4 執行者找不到 lead 照常待收
    Given 執行者做完 T-053，lead 已斷
    When 執行者收尾
    Then 推送任務分支、任務單標「待收」後結束
    And 不寫 main、不改 STATE

  Scenario: R4-例5 看門狗收件
    Given autonomy.watchdog 為 true，看門狗每 3 小時觸發
    And T-053 標「待收」已 6 小時，lead 最後動靜在 6 小時前
    When 看門狗觸發
    Then 接 lead，照 verify 驗收 T-053，通過就合併 main、封存執行者 session
    And 通知 adam 一則「看門狗收了 1 件：T-053（通過）」
    And 不開始新任務

  Scenario: R4-例5b 看門狗沒事可收就結束
    Given 沒有任何「待收」任務單
    When 看門狗觸發
    Then 立即結束，不寫檔、不推送、不通知

  Scenario: R4-例5c lead 閒置 2 小時但還在，看門狗只叫醒
    Given T-053 待收，lead session 閒置 2 小時，get_session 狀態是 idle（未封存）
    When 看門狗觸發
    Then 用 send_message 對 lead 送「看門狗：有 1 件待收：T-053；請收件」
    And 不改 lead 列、不封存 lead、不寫檔，然後結束

  Scenario: R4-例5c2 查不到 lead 狀態也只叫醒
    Given T-053 待收，get_session 本身出錯
    When 看門狗觸發
    Then 當作 lead 還在，用 send_message 叫醒
    And send_message 也失敗時推播 adam「有 1 件待收，main 叫不醒」，不搶 lead

  Scenario: R4-例5c3 lead 已封存才搶
    Given T-053 待收，get_session 回 lead session 為 archived
    When 看門狗觸發
    Then 搶 lead，收 T-053，放 lead，推播一則

  Scenario: R4-例5d 該有看門狗但還沒建
    Given autonomy.watchdog 為 true，並行 session 沒有看門狗列
    When session-start hook 執行
    Then 輸出一行請 lead 用 create_trigger 建立看門狗（每 3 小時、開新對話、prompt 用 fly watchdog-prompt）

  Scenario: R4-例5e 環境不能自動開對話時由執行者通知
    Given 環境沒有 create_trigger（不是雲端對話）
    And 執行者把 T-053 標「待收」並推送時，lead 已斷或不確定
    When 執行者收尾
    Then 用推播通知 adam 一則「T-053 待收，main 不在；開一段對話說『接手』就好」
    And 沒有推播工具時，這句寫成回覆的最後一行
    And fly doctor 有一行「看門狗沒有設定：這個環境不能自動開對話，待收改由執行者通知你」

  Scenario: R4-例5f 每次最多收 watchdog_max_tasks 件
    Given budget.watchdog_max_tasks 為 3，lead 已斷
    And 有 5 件「待收」，標待收的時間各不相同
    When 看門狗觸發
    Then 只收最舊的 3 件，另 2 件仍是「待收」
    And 通知是「看門狗收了 3 件：…；還有 2 件留到下次：T-…、T-…」

  Scenario: R4-例5g 兩段同時接 lead，推送被拒的那段不做事
    Given 舊 lead session 已封存，兩段看門狗從同一個 origin/main 出發，都看到 T-053 待收
    When 兩段都提交一個只改 STATE lead 列的變更並 git push origin HEAD:main（不加 --force）
    Then 先推上的那段接手收件
    And 後推的那段推送被拒，立即結束，不驗收、不寫檔、不通知

  Scenario: R4-例5h 看門狗收完放掉 lead
    Given 看門狗收完 2 件
    When 看門狗結束前
    Then 把自己的 lead 列標「封存（看門狗收完放掉）」並推送 main
    And 30 分鐘後 adam 開新對話，直接當 lead，不提醒「另一段對話還在用」

  Scenario: R4-例6 舊 lead 醒來發現已被接手就不推 main
    Given 舊 lead 閒置 2 小時後，adam 開的新對話已把 STATE lead 列改成自己並推上 main
    And 舊 lead 醒來，有一個還沒推的提交
    When 舊 lead 要推 main，先 git fetch 並跑 fly lead-check
    Then fly lead-check exit 1，印「這段 main 已被 <新 ID> 接手：不要推 main」
    And 舊 lead 不推 main，把提交推到 claude/<短題>
    And 告訴 adam「這段 main 已被 <新 ID> 接手，沒推的內容在分支 claude/<短題>」

  Scenario: R4-例6b 自己仍是 lead 就照常推
    Given origin/main 的 STATE lead 列是本段且未封存
    When lead 推 main 前跑 fly lead-check
    Then exit 0、沒有輸出，照常推 main
