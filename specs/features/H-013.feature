# 追溯：H-013；規格 specs/H-013.md
# 用詞：重看條件＝DECISIONS 決定欄的「重看條件：…」；架構檢討紀錄＝決定欄以「架構檢討：」開頭的一筆；
#       起算日＝最晚一筆架構檢討紀錄的日期，沒有就用 DECISIONS 第一筆；架構訊號行＝INBOX「- 日期 …架構訊號：<繞路｜牽動｜重看條件>：…」

Feature: 需求累積到一定程度，就啟動架構檢討

  Scenario: R1-例1 第一次選技術棧時寫重看條件
    Given 陳老師的成績表第一版要選資料放在哪裡
    When architect 寫規格、決定做成 Excel 檔
    Then DECISIONS 那一筆的決定欄有「重看條件：兩個人以上同時填，或資料超過一學期」

  Scenario: R1-例2 沿用既有 repo 的技術棧
    Given adopt 一個已經開發中的 repo
    When adopt 在 DECISIONS 記採用 fly 的那一步
    Then 另記一筆「沿用現有技術棧」且決定欄有「重看條件：」
    And 不重選技術棧

  Scenario: R2-例1 上次檢討後新進 L4 的卡達 5 張
    Given 起算日是 2027-01-01，之後有 5 張假設卡進 L4
    When retro 跑 fly evidence
    Then 架構檢討段印「架構檢討：列出（新增 L4 卡 5 張（…））」

  Scenario: R2-例6 未達門檻不列
    Given 起算日之後只有 4 張卡進 L4，INBOX 沒有架構訊號行
    When retro 跑 fly evidence
    Then 印「架構檢討：不列（新增 L4 卡 4 張／門檻 5；架構訊號 0 項）」

  Scenario: R2-例2 同一種繞路第 3 次
    Given KNOWHOW 已有兩條「某檔太大，只能分段讀」
    When retro 看到第 3 條
    Then retro 在 INBOX 加一行「架構訊號：繞路：某檔太大只能分段讀，3 次」
    And 重跑 fly evidence 時架構檢討段列出繞路

  Scenario: R2-例3 一個規則變更牽動 3 個不相干的模組
    Given change-triage 列出的影響範圍跨成績、出缺席、通知三個模組
    When change-triage 完成步驟二
    Then INBOX 多一行「架構訊號：牽動：…」
    And 下一次 retro 的架構檢討段列出牽動

  Scenario: R2-例4 重看條件成立
    Given DECISIONS 有一筆「選 Excel 檔；重看條件：兩個人以上同時填」
    When 陳老師說「下學期要讓教務處的王主任也一起填」，lead 整理 INBOX
    Then INBOX 多一行「架構訊號：重看條件：D-xxx …」

  Scenario: R2-例5 冷卻：同一種訊號 30 天內不重複列
    Given 2027-01-01 的紀錄是「架構檢討：不改（訊號：繞路）」
    And 2027-01-10 INBOX 又有一行繞路訊號
    When 2027-01-13 跑 fly evidence
    Then 印「架構檢討：不列（…）」與「冷卻至 2027-01-31：繞路」

  Scenario: R2-例5 冷卻只擋同一種，別的訊號照列
    Given 2027-01-01 的紀錄是「架構檢討：不改（訊號：繞路）」
    And 2027-01-10 INBOX 有一行牽動訊號
    When 2027-01-13 跑 fly evidence
    Then 架構檢討段列出牽動

  Scenario: R2-例5 冷卻過了 30 天就再列
    Given 2027-01-01 的紀錄是「架構檢討：不改（訊號：繞路）」
    And 2027-01-10 INBOX 又有一行繞路訊號
    When 2027-02-01 跑 fly evidence
    Then 架構檢討段列出繞路

  Scenario: R2-例7 flywheel 本身第一次觸發
    Given DECISIONS 沒有架構檢討紀錄，第一筆是 2026-12-06
    And H-001～H-004、H-010 都在 2026-12-12 進 L4
    When 下一輪 retro 跑 fly evidence
    Then 架構檢討段列出「新增 L4 卡 5 張」
    And 印「上次：無（起算 2026-12-06，DECISIONS 第一筆）」

  Scenario: R3-例1 有花錢選項就是 A 級
    Given 架構檢討列出
    When lead 列出選項「不改／拆檔／改用付費資料庫服務／從零重選」
    Then 用 decision-card 請 adam 選
    And 選項含「不改」與「從零重選」

  Scenario: R3-例2 都可逆、不花錢就是 B 級
    Given 架構檢討列出，選項「不改／拆檔／把重複的繞路寫成共用函式／從零重選」都可逆、不花錢
    When lead 依 H-010 判斷後選了拆檔
    Then DECISIONS 記一筆 B 級，回報「已決定 拆檔，可推翻」

  Scenario: R3-例4 選從零重選或改變範圍屬 A 級
    Given 架構檢討列出，選項「不改／拆檔／從零重選」都不花錢
    When lead 判斷該從零重選，改成網頁版給全校老師用
    Then 不自己定，用 decision-card 請 adam 選
    And 不記成 B 級，不回報「已決定」

  Scenario: R3-例3 不論結論都留紀錄，作為下次起算
    Given 架構檢討的結論是不改
    When lead 記 DECISIONS
    Then 決定欄是「架構檢討：不改（訊號：卡數）」
    And 下一次 fly evidence 的新 L4 卡從這一天之後重數

  Scenario: R4-例1 行為不變的重構，前後都綠燈
    Given 選了「拆檔」，使用者看到的行為不變
    When 開任務單實作
    Then 驗收情境不改
    And 改之前與改之後 fly check 都是綠燈才算完成

  Scenario: R4-例2 行為會變的就先回假設卡
    Given 選了「換資料庫」，改完可以兩人同時填
    When lead 開始處理
    Then 先改假設卡與規格（change-triage 規則變），不直接寫程式
