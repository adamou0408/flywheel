# 追溯：H-012；規格 specs/H-012.md
# 用詞：健檢項＝出現訊號、要在 retro 檢討方向的假設卡；健檢標記＝卡的「狀態」行尾〔健檢 日期 建議〕；
#       有結論＝狀態是成立、部分成立或不成立；缺數字＝基準值或目標（括號內不算）完全沒有數字，且寫著待定、待量、暫缺、尚無數據、未量等或空白

Feature: 假設健檢：開卡比對重疊，retro 列出方向可能錯的卡

  Scenario: R1-例1 和舊卡要的結果一樣就併入
    Given H-007 要達成「OQ 逾期照預設繼續」
    And 有人提「fly status 把逾期 OQ 標紅」
    When lead 整理 INBOX、準備開新假設卡
    Then 不開新卡
    And 這句話寫成 H-007 的規則或例子

  Scenario: R1-例2 有重疊但結果不同，另開並寫明
    Given H-008 只偵測並提醒中斷，新需求要預防中斷並接續
    When lead 開新假設卡 H-014
    Then H-014 的「關聯」有一行「重疊：H-008」並寫出為什麼另開

  Scenario: R1-例3 只共用機制不算重疊
    Given 新需求和 H-002 都會寫進 project.json，但要達成的結果不同
    When lead 開新假設卡
    Then 照開，「關聯」的「重疊」寫「無」或一句說明

  Scenario: R2-例1 交付 30 天還沒有驗證結果
    Given H-001 在 2026-12-12 到 L4，狀態仍是待驗證
    When 2027-01-11 做 retro、跑 fly evidence
    Then 健檢段列出「H-001：交付 30 天仍待驗證」

  Scenario: R2-例6 未滿 30 天不列
    Given H-010 在 2026-12-12 到 L4，狀態仍是待驗證
    When 2027-01-10 跑 fly evidence
    Then 健檢段沒有 H-010

  Scenario: R2-例2 指標走反由 retro 判斷
    Given H-009 的基準是退回 7 次／30 天
    And 上線 30 天後 fly status 顯示退回 10 次
    When retro 讀到健檢段
    Then 健檢段提醒「指標走反不在此列」
    And retro 對照後把「H-009 指標和假設相反（7 → 10）」加進健檢項

  Scenario: R2-例3 同一張卡的任務反覆被退回
    Given 兩張任務單的追溯都寫 H-003
    And LEDGER 裡它們分別被退回 2 次和 1 次
    When 跑 fly evidence
    Then 健檢段列出「H-003：任務退回 3 次」並附各任務的次數

  Scenario: R2-例4 過了 DoR 卻沒有目標值
    Given H-006 在 L2，目標寫「待定」
    When 跑 fly evidence
    Then 健檢段列出「H-006：L2 以上缺數字（目標：待定）」

  Scenario: R2-例5 L1 缺基準值不列
    Given H-005 在 L1，沒有基準值
    When 跑 fly evidence
    Then 健檢段沒有 H-005

  Scenario: R2-例9 欄裡有數字、只有一項待量不列
    Given H-009 在 L2，基準值寫「退回 7 次／30 天；『看不懂』次數待量」
    When 跑 fly evidence
    Then 健檢段沒有 H-009

  Scenario: R2-例7 處理過的訊號重新計時
    Given H-001 的狀態行尾標了〔健檢 2027-01-11 繼續〕
    When 2027-01-20 跑 fly evidence
    Then 健檢段沒有 H-001

  Scenario: R2-例8 已有結論的卡不列
    Given H-004 的狀態是「成立」，到 L4 已 60 天
    When 跑 fly evidence
    Then 健檢段沒有 H-004

  Scenario: R3-例1 retro 逐項給建議，改方向交給 adam
    Given 健檢段有 H-001 交付 30 天無數據、H-009 指標走反兩項
    When lead 寫這一輪的 RETRO
    Then 各輪回顧多一行「假設健檢：2 項」並附各項建議
    And H-009 的「放棄或修假設」用決策卡請 adam 決定，lead 不自己改

  Scenario: R3-例2 沒有健檢項也要寫
    Given 每張卡都沒有訊號，這一輪也找不到對話紀錄
    When 跑 fly evidence 並寫 RETRO
    Then fly evidence 仍印「假設健檢 0 項」
    And RETRO 寫「假設健檢：0 項」，不省略

  Scenario: R3-例3 決定放棄後不刪卡
    Given adam 在決策卡選「放棄 H-009」
    When lead 處理這個決定
    Then H-009 的狀態改「不成立」並在行尾標〔健檢 日期 放棄〕
    And 卡片檔案保留，後續收尾走 change-triage

  Scenario: R3-例4 可逆的修正 lead 直接做
    Given H-006 的健檢項是「目標待定」，建議補上目標值
    When lead 處理這一項
    Then lead 直接補目標值並在狀態行尾標〔健檢 日期 修假設〕，不出決策卡
