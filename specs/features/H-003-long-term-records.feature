# 追溯：H-003
# 用詞：學到的事＝KNOWHOW 的條目；現行的決定＝沒有被後來的決定取代的；刪除候選＝retro 時列給使用者決定要不要刪的規則

Feature: 紀錄長期使用後仍然好用

  Scenario: R1-例1 學到的事已經過時
    Given 學到的事裡有一條 2026 年記的「測試要跑 bash tools/test.sh」
    And 2027 年專案的測試指令已經改了
    When agent 要照這條做
    Then agent 先對照現在的檔案，發現對不上
    And 不照舊指令跑
    And 在這條的行尾標上「已過時」與日期，並另寫一條新的做法

  Scenario: R1-例2 學到的事還是對的
    Given 學到的事裡有一條「測試要跑 bash tools/test.sh」
    When agent 要照這條做，對照現在的檔案後還是對的
    Then 照這條做
    And 在這條的行尾更新最後確認日期

  Scenario: R2-例1 看最近 30 天的好壞
    Given 專案已經用了一年，最近 30 天退回 3 次，再往前 30 天退回 7 次
    When 使用者問進度
    Then 看到「退回 3 次（前 30 天 7 次）」
    And 看不到一年累計的數字

  Scenario: R2-例2 剛裝不到 60 天
    Given 專案剛裝 20 天，退回 3 次
    When 使用者問進度
    Then 看到「退回 3 次（還沒有前 30 天可以比）」

  Scenario: R3-例2 太久沒發生的失敗，對應的規則列為刪除候選
    Given retro skill 有一條規則的來源是 F-007
    And F-007 這類失敗已經 12 個月沒有再發生
    When 做 retro
    Then 這條規則被列為刪除候選
    And 使用者點頭才刪

  Scenario: R3-例3 最近又發生過的失敗，規則不列候選
    Given 某條規則的來源是 F-009
    And 上個月又發生了一次 F-009 這類失敗
    When 做 retro
    Then 這條規則不列為刪除候選

  Scenario: R4-例1 查決定時只看到現行的
    Given 2026 年決定「預設不放行 git push」
    And 2028 年新的決定寫明取代了它，改成放行
    When agent 查「push 要不要問」
    Then 只看到 2028 年的決定
    And 2026 年那筆仍留在決策紀錄原檔

  Scenario: 不做的事 歷史不刪
    When 標記過時、產生現行的決定、列出刪除候選
    Then 狀態檔裡原有的每一行都還在
