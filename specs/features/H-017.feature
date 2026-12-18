# 追溯：H-017 R1～R6、D-143；規格 specs/H-017.md（S1～S20）
# 用詞：替身＝站在介面契約後面代替環境回答的程式或資料；環境 OQ＝OQ.md 類型「環境」的一列；換真條件＝環境變數 <NAME> 存在

Feature: 缺環境不停：在介面後面造替身，真環境到了再換上

  Scenario: R1-例1 缺 API 金鑰就造替身繼續
    Given 規格有「付款成功回訂單編號」「卡片被拒回 declined」兩個情境
    And 環境變數沒有 PAYMENT_API_KEY
    When 執行者實作金流
    Then OQ.md 新增一列類型「環境」，預設假設「先用替身 tests/fakes/payment_fake.py；換真條件：環境變數 PAYMENT_API_KEY 存在」，期限建立後 1 小時
    And tests/fakes/payment_fake.py 前 5 行有「STANDIN: OQ-031」
    And 用到它的 Scenario 標 @standin-OQ-031
    And 執行者同一回合繼續寫測試與實作，沒有停下等回覆

  Scenario: R1-例2 缺的是需求就不造替身
    Given 要做「寄提醒信」，沒人說過幾天前寄、寄給誰
    When 執行者判斷
    Then 寫業務 OQ，用例子問「訂單 3 天沒付款，要寄給買家還是業務？」
    And 不建立替身檔

  Scenario: R1-例3 本機能跑真的資料庫就用真的
    Given 容器可以執行 docker run postgres
    When 執行者需要資料庫
    Then 用真的 postgres
    And 不新增環境 OQ、不建立 STANDIN 標記

  Scenario: S3 缺資料庫且本機跑不起來
    Given 資料庫只在公司內網，容器沒有 docker
    When 執行者需要資料庫
    Then 新增環境 OQ，換真條件「環境變數 DATABASE_URL 存在」
    And 用記憶體內的 fake repository 照常開發

  Scenario: R6-例2 缺硬體裝置
    Given 讀卡機不在手上，有裝置文件
    When 執行者實作讀卡
    Then 照文件錄 fixture 當替身
    And 環境 OQ 預設「等裝置接上再跑契約測試」，期限建立後 1 小時

  Scenario: R5-例4 缺使用者資料但知道欄位
    Given 客戶名單還沒給，已知欄位是姓名與電話
    When 執行者需要測試資料
    Then 照欄位造假資料（假名、假電話）
    And 不從網路抓別人的真資料

  Scenario: S6 缺使用者資料且連欄位都不知道
    Given 不知道一筆客戶資料有哪些欄位
    When 執行者判斷
    Then 寫業務 OQ 請 adam 給一筆打碼的範例
    And 不建立替身

  Scenario: R6-例1 付費服務照 A 級問但不停下
    Given 簡訊服務要付費帳號
    When 執行者實作簡訊通知
    Then 環境 OQ 期限 7 天，預設「先用替身，不開帳號」
    And 功能與測試照做
    And AI 不自己註冊或付費

  Scenario: R4-例1 真環境到了提示換真
    Given OQ-031 類型環境、狀態 assumed、換真條件「環境變數 PAYMENT_API_KEY 存在」
    And 環境變數 PAYMENT_API_KEY 已設定
    When session-start 執行
    Then 輸出含「OQ-031」與「換真條件已成立：開任務換真並跑契約測試」
    And fly 不自動改 OQ、不自動改程式

  Scenario: R4-例2 換真後契約測試綠燈就收尾
    Given 換真任務把設定切到真的金流接頭
    When 執行 fly run contract-payment 對真環境綠燈
    Then OQ-031 標 answered
    And 所有 @standin-OQ-031 標籤移除
    And 替身檔的 STANDIN 標記改為 TEST-DOUBLE 或刪檔
    And fly standin 不再列 OQ-031

  Scenario: R4-例3 真的和替身不一致
    Given 真的金流回傳金額單位是分，替身是元
    When 契約測試對真環境紅燈
    Then 走 change-triage：先改契約與替身，再改功能
    And 不修改測試去遷就

  Scenario: R4-例4 契約測試會花錢
    Given 契約測試有一條會真的扣款，對方沒有沙盒
    When 換真
    Then 只跑唯讀的契約測試
    And 扣款那條寫 A 級 OQ 問能否小額測試，期間替身照用

  Scenario: S20 已回答但標記沒拿乾淨
    Given OQ-031 狀態 answered
    And 程式與情境仍有 2 處 OQ-031 的替身標記
    When fly status 執行
    Then 輸出含「OQ-031 已回答但還有替身標記 2 處：換真任務沒收尾」

  Scenario: R3-例1 以替身驗證可以通過並合併
    Given T-070 的情境都標 @standin-OQ-031 且全部綠燈
    When verifier 驗收
    Then 結論是「通過（以替身驗證：OQ-031）」
    And 給使用者的一句話含「目前用假的金流測過」
    And autonomy.merge 為 true 時照常合併 main

  Scenario: R3-例4 漏寫以替身驗證要退回
    Given 差異中有 @standin-OQ-031
    And verifier 結論只寫「通過」
    When lead 收件
    Then 退回補寫「以替身驗證：OQ-031」

  Scenario: R3-例3 有替身不能標 L5
    Given 假設卡仍有一個情境標 @standin-OQ-031
    When 有人要把假設卡標 L5「成立」
    Then 不可以；fly standin 列出殘留的標籤

  Scenario: R2-例3 標記對不上就紅燈
    Given 程式有「STANDIN: OQ-040」
    And OQ.md 沒有 OQ-040，或 OQ-040 類型不是環境
    When 執行 fly check --fast
    Then 紅燈，訊息含「替身標記對不上」與檔名
    And fly standin 結束碼非 0

  Scenario: R2-例4 共用替身只算一項
    Given 兩個情境檔都標 @standin-OQ-031，只有一個替身檔
    When 執行 fly status
    Then 「替身中」只算 1 項

  Scenario: R5-例2 金鑰寫進 repo 就擋下
    Given adam 在對話貼了金鑰，執行者把它寫進 config.py
    When 執行 fly check --fast
    Then 紅燈，訊息含「金鑰樣式：config.py:<行號>」
    And 訊息不含金鑰字串本身
    And 執行者改請 adam 放進環境設定

  Scenario: R5-例3 正式設定缺環境要明確失敗
    Given 正式設定沒有 PAYMENT_API_KEY
    When 程式啟動
    Then 啟動失敗，錯誤訊息寫缺 PAYMENT_API_KEY
    And 不默默改用替身

  @assumed-OQ-draft-1
  Scenario: R5-例1 替身資料對外要標示範資料
    Given 要給客戶 demo，訂單資料來自替身
    When 產生畫面與輸出
    Then 畫面與輸出標「示範資料」
    And 不說成真實結果
