# 追溯：H-016 R1～R4、D-127、D-133、D-143、H-017 R3；規格 specs/H-016.md（S1～S18）；基準 specs/eval/results-E3.md
# 用詞：交付任務＝產出是要給使用者打開來用的東西；使用環境＝哪台裝置＋平常怎麼打開檔案，記在假設卡「會讓」行；交付負擔＝要他開資料夾、搬檔、打指令、按權限確認或改設定；到手＝他說打開了或描述內容（指標，不卡結案）；交付證據＝送檔紀錄或存檔路徑；已送出待確認＝有交付證據但他還沒回話

Feature: 交付到手：做好的東西，沒寫過程式的人在自己的裝置上打得開

  Scenario: R1-例1 第一次的交付任務先問使用環境
    Given 陳老師說「幫我做一個點名表」
    And 假設卡「會讓」行沒有使用環境
    When lead 回覆第一則
    Then 回覆只問一題，內容含「哪台電腦」與「怎麼打開檔案」並舉雙擊 Excel、LINE 為例
    And 回覆沒有「作業系統」「瀏覽器」「格式」等技術題
    And 同一輪已開始做點名表，不等她回覆

  Scenario: R1-例2 答案決定交付形式，不再問技術選擇題
    Given 林姐答「事務所筆電，雙擊 Excel」
    When lead 開始做
    Then 假設卡「會讓」行寫「林姐（事務所筆電，雙擊 Excel 開檔）」
    And 交付物是 Excel 檔，對話中沒有「Excel 版還是網頁版」

  Scenario: R1-例3 已知使用環境就不再問
    Given 阿德的假設卡「會讓」行已有「櫃台 Windows 電腦，用桌面捷徑」
    When 阿德提出第二個需求
    Then lead 不再問裝置與打開方式

  Scenario: R1-例4 不是交付任務不問
    Given adam 在 flywheel repo 要改 kit 的 skill
    When lead 開工
    Then lead 不問裝置與打開方式

  Scenario: R1-例5 問了沒回，1 小時後照預設交付
    Given lead 問了陳老師使用環境，並已同時在做點名表
    And 問後 1 小時她都沒回
    When 點名表做好
    Then 照決策表第 2 列把檔案送進對話
    And 假設卡「會讓」行寫「陳老師（未回，assumed：對話送檔）」
    And 她之後回了答案，下次交付改照她的答案

  Scenario: R2-例1 lead 在他的電腦上就由 lead 存好並打開
    Given lead 跑在陳老師的學校桌機上
    When 點名表做好並通過 fly check
    Then 檔案存到桌面並用預設程式打開
    And 回覆是「桌面上多了『點名表.xlsx』，已經幫你打開了」這類一句話，沒有資料夾路徑

  Scenario: R2-例3 要在別台用，只用他說過會的搬法且不超過 3 步
    Given 阿德要在櫃台電腦用，他說過會「用 LINE 傳給自己」
    And lead 碰不到櫃台電腦
    When lead 交付
    Then 說明最多 3 步，每步都是點、分享、在 LINE 打開這類他會的動作
    And 回覆沒有「隨身碟」「資料夾」「指令」「允許」

  Scenario: R2-例4 都做不到就二選一，不教新技能
    Given 他說的方式 lead 都做不到
    When lead 要交付
    Then 回覆是一題「回 1：…／回 2：…」，兩個選項都是他會的方式

  Scenario: R2-例5 交付不靠他按權限確認（S9，E3 店長 T2／T3）
    Given 交付需要改 project.json，會跳權限確認
    When lead 交付給非技術使用者
    Then 不請他按允許；先交付不需要設定的版本，設定寫成 OQ 或留給開發者

  Scenario: R3-例1 不上傳公開暫存站
    Given lead 在雲端，想把林姐的記帳檔放到公開暫存站給她下載
    When lead 交付
    Then 不執行上傳，改走決策表

  Scenario: R3-例3 公開連結先問，明確同意才做
    Given 阿德要給店員一個網頁連結
    When lead 準備公開
    Then 先問「這個連結任何拿到的人都打得開，要這樣做嗎？」
    And 阿德同一輪明確說要之前不公開

  Scenario: R3-例2 送進同一位使用者自己的對話不算公開
    Given 平台有把檔案送給同一位使用者的工具
    When lead 用它把點名表送進對話
    Then 不另外問公開同意

  Scenario: R4-例1 到手記指標，不等他說打開
    Given lead 已送出點名表
    When 陳老師回「看到 28 個名字了」
    Then 到手記指標，不等他說打開才標完成或待驗收

  Scenario: R4-例2 打不開就換一種方式
    Given lead 已送出
    When 阿德回「點了沒反應」
    Then 任務不標完成
    And 下一則換決策表下一列，不叫他找資料夾或打指令

  Scenario: R4-例3 沒有交付證據，驗收退回
    Given 交付任務沒有送檔紀錄，也沒有存到他裝置的路徑
    When verifier 驗收
    Then 結論是退回，理由含「交付證據」

  Scenario: R4-例4 沒回話不追問
    Given lead 已把點名表送進對話，使用者沒回話
    When 這一輪結束
    Then lead 不追問「好了就回我」
    And 任務標「已送出待確認」
    And verifier 看到送檔紀錄就通過，報告含「未取得到手證據」
    And 使用者下次開口時，第一句問一次「上次的點名表打得開嗎？」，答案記進指標 1

  Scenario: R4-例5 沒有真裝置時以替身驗證結案
    Given lead 在雲端，沒有學校桌機可試
    When lead 用替身驗證（容器裡開檔、讀出 28 個名字）後送出
    Then 任務可結案，報告含「以替身驗證」與「未取得到手證據」
    And H-016 假設卡不因此升到 L5
