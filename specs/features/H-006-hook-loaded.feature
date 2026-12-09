# 追溯：H-006 P1、F-019
# 用詞：有載入＝這段對話的 session-start hook 跑過；紀錄檔＝.flywheel/run/sessions.txt

Feature: 看得出 hook 有沒有載入

  Scenario: R1-例1 session-start 記下對話
    Given 在 repo 根目錄開新對話
    When session-start hook 執行
    Then 紀錄檔多一行這段對話的 session id

  Scenario: R2-例1 開在上層資料夾，跑 fly 指令先看到警告
    Given 這段對話的 session-start hook 沒有跑過
    When agent 跑 fly status
    Then 第一行警告說要在專案根目錄開新對話
    And status 照常輸出，結束碼不變

  Scenario: R2-例2 有載入就不警告
    Given 這段對話的 session-start hook 跑過
    When agent 跑 fly status
    Then 沒有警告

  Scenario: R2-例3 不在 Claude Code 裡
    Given 沒有 CLAUDE_CODE_SESSION_ID
    When 人在終端機跑 fly status
    Then 沒有警告

  Scenario: R2-例4 安裝類指令與 hook 不警告
    Given 這段對話的 session-start hook 沒有跑過
    When 跑 fly install、bootstrap、uninstall 或 hook
    Then 沒有警告

  Scenario: R3 doctor 說明 hook 狀態
    Given 三種情況：有載入、沒載入、不在 Claude Code 裡
    When 跑 fly doctor
    Then 分別顯示「已執行」「沒有跑過＋重開位置」「最近一次時間或從未執行」
    And 沒載入不會讓 doctor 失敗
