# 追溯：H-004
# 用詞：這一輪＝上一次 retro 之後到現在；訊號＝問使用者、hook 沒載入、改壞重改、verifier 退回、紅燈後說完成；
#       證據＝對話紀錄的檔名與行號；事後才發現＝不是 retro 當下靠掃描找到的失敗

Feature: retro 從對話紀錄找證據

  Scenario: R1-例1 問使用者的次數分成兩種
    Given 這一輪 lead 用例子問了使用者 6 次，另外問了 2 次
    When retro 前掃描這一輪的對話紀錄
    Then 報告「問使用者 8 次（用例子問 6、其他 2）」
    And 每一次都附上檔名與行號

  Scenario: R1-例2 整段對話沒看到 session-start 的輸出
    Given 這一輪有一段對話從頭到尾都沒有 session-start 的輸出
    When retro 前掃描這一輪的對話紀錄
    Then 報告「hook 沒載入：1 段」
    And 附上那段對話紀錄的檔名

  Scenario: R1-例3 改壞後重改
    Given 這一輪有一次，同一個檔案改完後，下一個動作又改了同一處
    When retro 前掃描這一輪的對話紀錄
    Then 報告「改壞重改 1 次」
    And 附上兩次修改的位置

  Scenario: R1-例4 verifier 退回
    Given 這一輪 verifier 回報退回 1 次
    When retro 前掃描這一輪的對話紀錄
    Then 報告「verifier 退回 1 次」
    And 附上位置

  Scenario: R1-例5 紅燈後仍說完成
    Given 這一輪有一次 fly check 顯示失敗，同一則回覆仍說「完成」
    When retro 前掃描這一輪的對話紀錄
    Then 報告「紅燈後說完成 1 次」
    And 附上位置

  Scenario: R1-例6 這一輪什麼都沒發生
    Given 這一輪沒有任何一種訊號
    When retro 前掃描這一輪的對話紀錄
    Then 五種訊號都列出來，次數都是 0

  Scenario: R1-例7 找不到紀錄或有看不懂的行
    Given 找不到這一輪的對話紀錄，或紀錄裡有一行看不懂
    When retro 前掃描
    Then 說明找不到紀錄，或略過了幾行
    And retro 照常進行

  Scenario: R2-例1 憑記憶的失敗照樣記下
    Given retro 時 lead 記得「有一次換線名稱錯了」
    And 掃描報告裡找不到對應的位置
    When 寫失敗紀錄
    Then 照樣寫進 RETRO
    And 在行尾標〔無紀錄證據〕

  Scenario: R2-例2 掃描找到的算當下發現
    Given 掃描報告列出「hook 沒載入：1 段」
    When retro 依此寫成一筆失敗
    Then 這筆的發現方式是「retro 當下找到」

  Scenario: R2-例3 事後才發現的算進指標
    Given 一筆失敗是 verifier 在任務進行中抓到的
    When retro 寫失敗紀錄
    Then 這筆的發現方式是「事後才發現」
    And 計入「事後才發現的失敗」比例
