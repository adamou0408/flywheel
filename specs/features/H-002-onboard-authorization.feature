# 追溯：H-002
# 用詞：授權練習＝上手時由 agent 帶著逐項決定「哪些事不用問」；確認＝工具跳出來要使用者按同意的詢問

Feature: 上手時帶使用者完成一輪授權

  Scenario: R1-例1 決定哪些指令不用問
    Given 小林第一次在裝了 flywheel 的專案上手，做到授權練習
    And 「跑檢查」安裝時就已經不用問
    When agent 列出「暫存變更」「提交」「切換分支」三項，小林選「暫存變更、提交不用問」
    Then 這兩項之後不再跳出確認
    And 「切換分支」照舊會問

  Scenario: R1-例2 決定哪些飛輪環節 agent 可以自己做
    Given 小林做到授權練習
    When agent 列出「自己做 retro」「自己開分支」「可逆的技術選擇自己決定」，小林只選「自己開分支」
    Then 之後 agent 開分支前不再問小林
    And 每輪結束要做 retro 時，agent 仍先問小林

  Scenario: R1-例3 寫入設定前看得到內容
    Given 小林選好了
    When agent 要寫入設定
    Then 工具跳出確認，小林看得到要寫入的實際內容，同意後才寫入

  Scenario: R2-例1 授權全團隊共用
    Given 小林的選擇已寫入並提交
    When 小王拉下最新的專案並信任這個資料夾
    Then 小王也不用再確認「暫存變更」與「提交」

  Scenario: R2-例2 後來的人選得不一樣
    Given 團隊目前「提交不用問」
    When 小王上手時選「提交要問」
    Then agent 先告訴小王「這會改掉小林之前的設定，提交後全團隊生效」
    And 小王確認後，以小王的選擇為準

  Scenario: R2-例3 飛輪環節的選擇也全團隊共用
    Given 小林選了「自己開分支」並提交
    When 小王在同一個專案工作
    Then agent 開分支前也不問小王

  Scenario: R3-例1 危險的動作不列入選項
    When agent 列出可以不用問的項目
    Then 清單裡沒有「推送到遠端」「讀取 .env」「強制推送」

  Scenario: R3-例2 使用者主動要求放行危險動作
    When 小林說「git push 也不用問」
    Then agent 不寫入
    And 說明這是會影響到本機以外的動作，要放寬請他自己改設定

  Scenario: 成功指標 確認次數有紀錄
    Given 專案裝了 flywheel
    When 工具跳出一次確認
    Then 這次確認被記下來
    And 回報進度時看得到最近 7 天的確認次數
