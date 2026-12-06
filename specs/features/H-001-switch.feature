# 追溯：H-001
# 用詞：換線＝寫好交接後改用一段新對話；用量＝對話佔模型可用長度的比例（估算值）

Feature: 對話快滿時自動交接並換線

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

  Scenario: R2-例1 做到一半時到了門檻
    Given 用量約 72%
    And agent 正在改第 3 個檔案
    When 到了門檻
    Then agent 先改完這個檔案並跑完檢查
    And 才寫交接並換線，不先問使用者

  Scenario: R2-例2 正在等使用者回答時到了門檻
    Given 用量約 72%
    And agent 剛問「匯出要 CSV 還是 Excel？」還沒得到回答
    When 換線
    Then 這個問題記在 OQ，也記在交接的「新對話第一句」
    And 新的「flywheel main」第一句就重問這個問題

  Scenario: R2-例3 沒換線就被自動壓縮
    Given 用量估算偏低，沒有觸發換線
    When 對話被自動壓縮
    Then 壓縮摘要保留交接檔的位置與待問的問題
    And 壓縮後 agent 從檔案接手，並提醒這次換線沒有及時觸發

  Scenario: R3-例1 舊的同名對話改名
    Given 已經有一段「flywheel main」
    When 2026-12-06 在 flywheel 換線
    Then 舊的對話名稱變成「flywheel main（2026-12-06）」
    And 新的對話叫「flywheel main」
    And 舊的對話沒有被封存或刪除

  Scenario: R4-例1 用量估算到門檻
    Given 對話紀錄估算的用量約 70%
    When agent 這一輪結束
    Then 觸發換線

  Scenario: R4-例2 估算偏低
    Given 實際用量已到自動壓縮上限，估算只有 55%
    When 對話被自動壓縮
    Then 依 R2-例3 接手
