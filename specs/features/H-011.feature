# 追溯：H-011 R1～R4、D-127、D-132、D-133、D-143、H-009 R3、OQ-012；規格 specs/H-011.md（S1～S23）
# 用詞：輔助強度＝project.json 的 assist（新手／一般；熟手＝一般；沒寫＝一般）；有效值＝個別鍵合法就用它，否則用等級預設；kit 用語＝KIT_WORDS 減去 GLOSSARY 標「懂」的詞

Feature: 輔助強度：沒寫過程式的人也用得下去，開發者維持現在的節奏

  Scenario: R1-例1 新手的五件事預設
    Given project.json 的 assist 為「新手」，budget 與 autonomy 沒寫 questions_per_turn、reply_max_lines、branch、merge
    When session-start hook 執行
    Then 輸出有「輔助強度：新手（一次最多問 1 題、回覆 6 行內、內部用語只放在白話後的括號裡、不問只是確認的事、只有方向、範圍、不可逆、花錢的事才停下來問）」
    And 「已授權（不用再問）：」那一行含開分支、B 級決策、驗收後合併、retro

  Scenario: R1-例2 既有專案沒寫輔助強度就和現在一樣
    Given project.json 沒有 assist
    When session-start 與 prompt hook 執行
    Then 輸出和改版前逐字相同

  Scenario: R1-例3 個別設定優先
    Given assist 為「新手」，budget.questions_per_turn 為 2
    When session-start hook 執行
    Then 輔助強度行寫「一次最多問 2 題」
    And 其他四件仍照新手

  Scenario: R1-例3b 個別授權優先
    Given assist 為「新手」，autonomy.merge 為 false
    When session-start hook 執行
    Then 「已授權」那一行沒有「驗收後合併」

  Scenario: R1-例4 值看不懂就用一般並說一次
    Given assist 為「初學」
    When session-start hook 執行
    Then 輸出有「輔助強度的值「初學」看不懂，先用一般」
    And 其他輸出和沒寫 assist 時相同
    And exit 0

  Scenario: R1-例4b 熟手等於一般
    Given assist 為「熟手」
    When session-start、prompt、Stop hook 執行
    Then 輸出和沒寫 assist 時逐字相同，沒有任何「輔助強度」行

  Scenario: R1 新手回覆太長擋一次
    Given assist 為「新手」
    And lead 的回覆有 9 個非空行
    When Stop hook 執行
    Then 輸出 block，理由含「超過 6 行」
    When lead 重寫後仍有 8 行，且 stop_hook_active 為 true
    Then 放行

  Scenario: R1 新安裝先問寫過程式嗎
    Given 一個新專案剛安裝 fly
    When lead 照 adopt 提出 project.json 建議值
    Then 表之前先問「你寫過程式嗎？」
    And 回答沒寫過 → project.json 加 "assist": "新手"；寫過 → 不寫 assist

  Scenario: R1 新手安裝時技術設定由 lead 自己填
    Given 一個新專案剛安裝 fly，repo 有 package.json 的 test 指令
    And 使用者回答「沒寫過」
    When lead 照 adopt 完成設定
    Then lead 自己把檢查指令與路徑填進 project.json
    And 給使用者的訊息沒有指令或路徑的確認表
    And 最多問 1 題方向或邊界，例如「這個系統給誰用？有哪些資料不能動？」

  Scenario: R2-例1 新手不問只是確認的事
    Given assist 為「新手」
    When 陳老師送出任何訊息
    Then prompt hook 輸出含「不問只是確認的事（做好了直接接著做）」

  Scenario: R2 新手的技術選擇自己定
    Given assist 為「新手」
    When lead 要決定用哪個資料庫
    Then lead 自己選，回一句「我選了 X，要換跟我說」，不問使用者

  Scenario: R2 新手只為 A 級停下來問
    Given assist 為「新手」
    When lead 要買網域，或要刪掉舊資料
    Then lead 停下來問 1 題，用具體例子
    And prompt hook 的新手提醒含「方向、範圍、不可逆、花錢」

  Scenario: R2-例2 新手一次問太多被擋
    Given assist 為「新手」
    And lead 的回覆有 3 個以「？」結尾的句子，其中一句在反引號內
    When Stop hook 執行
    Then 輸出 block，理由含「問了 2 題，最多 1 題」

  Scenario: R2-例3 一般不加檢查
    Given project.json 沒有 assist
    And lead 的回覆有 3 個問題、15 行、含「INBOX」
    When Stop hook 執行
    Then 不輸出 block（英文開頭以外）

  Scenario: R3-例1 新手開場不轉貼現況
    Given assist 為「新手」
    When session-start hook 執行
    Then 表頭是「（給 agent 看，不要轉述給使用者：第一句直接接他的需求，不提這段的任何內容）」
    And 結尾建議沒有「上手練習」

  Scenario: R3-例2 新手回覆出現內部用語被擋
    Given assist 為「新手」
    And lead 的回覆是「我已經把這個想法記進 INBOX 了」
    When Stop hook 執行
    Then 輸出 block，理由含「INBOX」與「換成白話」

  Scenario: R3 白話在前、術語放括號不擋
    Given assist 為「新手」
    And lead 的回覆是「我先記下來了（INBOX）」，2 行、0 題
    When Stop hook 執行
    Then 不輸出 block

  Scenario: R3 術語在括號外、白話在括號內照擋
    Given assist 為「新手」
    And lead 的回覆是「已放進 INBOX（我記下來了）」
    When Stop hook 執行
    Then 輸出 block，理由含「INBOX」

  Scenario: R3-例4 程度表標懂的詞照用
    Given assist 為「新手」
    And GLOSSARY 程度表把「分支」標「懂」
    And lead 的回覆含「分支」，5 行、1 題
    When Stop hook 執行
    Then 不輸出 block

  Scenario: R3 反引號裡的指令不算內部用語
    Given assist 為「新手」
    And lead 的回覆含「說『待回覆』或打 `fly pending`」
    When Stop hook 執行
    Then 不因「fly」輸出 block

  Scenario: R3 新手的 fly next 不建議上手練習
    Given assist 為「新手」，ONBOARDING.md 還有 3 項未完成
    When 跑 fly next
    Then 沒有「上手練習還有」

  Scenario: R4-例1 說看不懂就改成新手
    Given project.json 沒有 assist
    When 使用者說「你講太多了，看不懂」
    Then prompt hook 多一行，請 lead 把 assist 改成新手、記一筆 DECISIONS、回「已改成更白話、更短，可以叫我改回來」

  Scenario: R4-例1b 已是新手就記證據不改等級
    Given assist 為「新手」
    When 使用者說「看不懂」
    Then prompt hook 多一行，請 lead 維持新手、把這次記進 GLOSSARY 程度表、回覆更短

  Scenario: R4-例2 會寫程式就改成一般
    Given assist 為「新手」
    When 阿德說「我會寫一點程式，術語直接講沒關係」
    Then prompt hook 多一行，請 lead 把 assist 改成一般、記 DECISIONS、回「已改成一般，可推翻」

  Scenario: 把關出錯一律放行
    Given assist 為「新手」，GLOSSARY.md 格式壞掉
    When Stop hook 執行
    Then hook-errors.log 多一筆，不輸出 block，exit 0
