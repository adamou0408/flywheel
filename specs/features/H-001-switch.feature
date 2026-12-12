# 追溯：H-001
# 用詞：換線＝寫好交接後改用一段新對話；用量＝對話佔模型可用長度的比例（估算值）；壓縮＝Claude Code 自動壓縮對話

Feature: 主對話靠壓縮延續，壓縮多次後才換線

  Scenario: R1-例1 在 flywheel repo 換線
    Given 使用者在 flywheel repo 的「flywheel main」對話中工作
    And 環境有開新對話的工具
    When 換線
    Then 交接已寫進 .flywheel/state/
    And 有一段名為「flywheel main」的新對話
    And 新對話開頭不需要使用者說明就從檔案接手

  Scenario: R1-例2 環境不能自己開新對話
    Given 使用者在純 CLI 環境工作
    When 換線
    Then 交接已寫進 .flywheel/state/
    And agent 用一句話請使用者開新對話並命名為「flywheel main」
    And 使用者在新對話開口後，agent 從檔案接手

  Scenario: R2-例1 做到一半時到了換線時機
    Given 同一段對話剛第 3 次被自動壓縮
    And agent 正在改第 3 個檔案
    When 到了換線時機
    Then agent 先改完這個檔案並跑完檢查
    And 才寫交接並換線，不先問使用者

  Scenario: R2-例2 正在等使用者回答時到了換線時機
    Given 到了換線時機
    And agent 剛問「匯出要 CSV 還是 Excel？」還沒得到回答
    When 換線
    Then 這個問題記在 OQ，也記在交接的「新對話第一句」
    And 新的「flywheel main」第一句就重問這個問題

  Scenario: R3-例1 舊的同名對話改名
    Given 已經有一段「flywheel main」
    When 2026-12-06 在 flywheel 換線
    Then 舊的對話名稱變成「flywheel main（2026-12-06）」
    And 新的對話叫「flywheel main」
    And 舊的對話沒有被封存或刪除

  Scenario: R5-例1 用量高時不擋
    Given 用量約 72%
    And agent 正在改第 3 個檔案
    When agent 這一輪結束
    Then 不擋下，也不要求換線

  Scenario: R5-例2 第 1 次自動壓縮
    Given 對話第 1 次被自動壓縮
    When 壓縮後 agent 接手
    Then 壓縮摘要保留交接檔的位置
    And agent 從檔案接手，不提醒「換線沒有及時觸發」

  Scenario: R6-例1 第 3 次壓縮後提醒換線
    Given budget.switch_after_compacts 設為 3
    And 同一段對話第 3 次被自動壓縮
    When 壓縮後 agent 接手
    Then 第一段輸出提醒做完手上這一步就依 fly-switch 換線

  Scenario: R6-例2 第 2 次壓縮不提醒
    Given budget.switch_after_compacts 設為 3
    And 同一段對話第 2 次被自動壓縮
    When 壓縮後 agent 接手
    Then 不提醒換線

  Scenario: R7-例1 預設靠壓縮延續
    Given 新安裝，budget.switch_after_compacts 預設 0
    And 同一段對話已被自動壓縮 5 次
    When 壓縮後 agent 接手
    Then 不提醒換線

  Scenario: R7-例2 設成 3 走換線路線
    Given budget.switch_after_compacts 設為 3
    And 同一段對話第 3 次被自動壓縮
    When 壓縮後 agent 接手
    Then 第一段輸出提醒做完手上這一步就依 fly-switch 換線

  Scenario: R7-例3 說換線隨時可換
    Given budget.switch_after_compacts 是任何值
    When 使用者說「換線」
    Then 照 R2 依 fly-switch 交接並換線

  Scenario: R7-例4 不合法的值當成 0
    Given budget.switch_after_compacts 是 -1 或 "x"
    And 同一段對話第 3 次被自動壓縮
    When 壓縮後 agent 接手
    Then 不提醒換線
