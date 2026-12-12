# 追溯：H-008 R1～R7、D-054～D-057、D-067～D-069
# 用詞：卡住＝進行中或待驗收超過 budget.task_stale_hours 沒更新；鎖＝.flywheel/run/lead.json

Feature: 主對話出狀況時不掉東西

  Scenario: R1-例1 任務單 30 小時沒更新排在第一項
    Given T-020 狀態「進行中」，任務單最後一次提交在 30 小時前
    When 跑 fly next
    Then 第一項是「T-020 已 30 小時沒更新：確認執行者結果，或重派」

  Scenario: R1-例2 剛提交的任務單不提醒
    Given T-021 狀態「進行中」，2 小時前剛提交
    When 跑 fly next
    Then 沒有 T-021 的「沒更新」提醒

  Scenario: R1-例3 沒有提交紀錄改用檔案修改時間
    Given 任務單還沒提交過，檔案修改時間在 30 小時前
    When 跑 fly next
    Then 第一項是它的「已 30 小時沒更新」提醒

  Scenario: R1-例4 已完成的任務單不提醒
    Given 狀態「完成」的任務單，最後提交在 100 小時前
    When 跑 fly next
    Then 沒有它的「沒更新」提醒

  Scenario: R2-例1 待驗收但結果沒填
    Given T-022 狀態「待驗收」，「- 改動的檔案：」後面沒字
    When 跑 fly next
    Then 看到「T-022 標了待驗收但結果沒填：執行者沒有回報，先補結果再驗收」

  Scenario: R2-例2 結果已填照原本提醒
    Given T-022 狀態「待驗收」，結果已填
    When 跑 fly next
    Then 看到「T-022 等待驗收」，沒有「結果沒填」

  Scenario: R3-例1 有檔案沒提交
    Given git repo 裡有 2 個檔案沒提交
    When session-start hook 執行
    Then 輸出第一行是「⚠ 有 2 個檔案還沒提交：先提交並推送，主機被回收就會遺失」

  Scenario: R3-例2 比遠端多提交
    Given 工作區乾淨但比上游多 3 個提交
    When session-start hook 執行
    Then 輸出第一行是「⚠ 有 3 個提交還沒推上去：先推送」

  Scenario: R3-例3 不是 git repo、沒有上游或 git 失敗
    Given 不是 git repo、沒有上游分支、沒有 git 或 git 指令失敗
    When session-start hook 執行
    Then 沒有未提交／未推送的提醒，現況照常輸出，exit 0

  Scenario: R3-例4 只有 run/ 底下的檔案
    Given 只有 .flywheel/run/ 底下有新檔案
    When session-start hook 執行
    Then 沒有未提交的提醒

  Scenario: R4-例1 另一段對話 10 分鐘前還在用
    Given 鎖是對話 A（a1b2c3d4…），時間在 10 分鐘前
    When 對話 B 的 session-start hook 執行
    Then 看到「⚠ 另一段對話（a1b2c3d4）10 分鐘前還在用這個 repo：先確認它已結束，避免兩邊同時改狀態檔」
    And 鎖改成對話 B

  Scenario: R4-例2 另一段對話 2 小時前最後一輪
    Given 鎖是對話 A，時間在 2 小時前
    When 對話 B 的 session-start hook 執行
    Then 沒有另一段對話的提醒

  Scenario: R4-例3 同一段對話壓縮後重新開工
    Given 鎖是對話 B 自己
    When 對話 B 壓縮後 session-start hook 執行
    Then 沒有另一段對話的提醒

  Scenario: R4-例4 B 接手後換 A 被提醒
    Given 對話 B 開工後鎖是 B
    When 對話 A 再開工
    Then A 看到另一段對話（B）的提醒

  Scenario: R4 Stop 更新鎖的時間
    Given 鎖是很久以前的時間
    When 對話 B 的 Stop hook 執行
    Then 鎖是對話 B、時間是現在，Stop 不輸出

  # R5～R7（追溯：H-008 R5～R7、D-067～D-069）

  Scenario: R5-例1 推送網路錯誤時重試
    Given git push 因網路錯誤失敗
    When lead 依 handoff skill 提交
    Then 間隔 2、4、8、16 秒重試，最多 4 次

  Scenario: R5-例2 4 次都失敗
    Given 重試 4 次仍推送失敗
    When lead 依 handoff skill 提交
    Then STATE.md「換線待接」寫「未推送：分支、N 個提交、錯誤一句話」並回報使用者

  Scenario: R5-例3 遠端有自己沒有的提交
    Given 遠端有自己沒有的提交
    When lead 依 handoff skill 提交
    Then 先合併再推，不強制推送；合併衝突寫成 OQ，不自己挑一邊

  Scenario: R6-例1 stop hook 出例外留下紀錄
    Given stop hook 內部出例外
    When stop hook 執行
    Then 照樣放行、不輸出、exit 0
    And .flywheel/run/hook-errors.log 多一行「時間 stop 錯誤類型: 訊息」，只留最近 20 行

  Scenario: R6-例2 7 天內有錯誤時開工提醒
    Given hook-errors.log 有 2 筆 7 天內的錯誤，最後一筆是 stop
    When session-start hook 執行
    Then ⚠ 區（R3、R4 提醒之後）印「⚠ fly 的 hook 最近出錯 2 次（最後：stop，<時間>）：細節在 .flywheel/run/hook-errors.log」

  Scenario: R6-例3 沒有近期錯誤或紀錄寫不進去
    Given 沒有 hook-errors.log、或紀錄都超過 7 天、或紀錄檔寫不進去
    When hook 執行
    Then 沒有 hook 出錯的提醒；hook 照常輸出、exit 0

  Scenario: R7-例1 完成但沒有驗收通過
    Given T-030 狀態「完成」，驗收一節沒有「通過」
    When 跑 fly check --fast
    Then 印「T-030 標了完成但沒有驗收通過的紀錄：先請獨立 verifier 驗收」，結束碼非 0

  Scenario: R7-例2 驗收通過
    Given T-030 狀態「完成」，驗收結論「通過」或「退回 1 … 通過」
    When 跑 fly check --fast
    Then 沒有 T-030 的提醒，結束碼 0

  Scenario: R7-例3 不檢查的任務單
    Given 狀態「進行中」「待驗收」的任務單，或 tasks/archive/ 裡的任務單，驗收沒有「通過」
    When 跑 fly check --fast
    Then 不提醒，結束碼 0
