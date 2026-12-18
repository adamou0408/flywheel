# 追溯：specs/compact-switch.md 第 3 節 C1～C12；H-001 R2、R5～R8；T-045、T-046
# 用詞：k＝budget.switch_after_compacts；t＝budget.switch_at_tokens；w＝budget.context_tokens（壓縮窗）；寫檔＝本壓縮週期內 STATE.md 或進行中任務單有改過

Feature: 壓縮與換線用同一套判斷，不再互相矛盾的提醒

  Scenario: C1 一般長對話已寫過檔
    Given 用量 60%，這個壓縮週期改過任務單
    When 使用者送出訊息
    Then prompt hook 不輸出換線或寫檔提醒

  Scenario: C2 預設設定第 3 次壓縮
    Given k=0
    When 第 3 次壓縮後 session-start（source=compact）
    Then 不提醒換線，照 resume 從檔案接手

  Scenario: C3 設了壓縮次數門檻
    Given k=3
    When 第 3 次壓縮後 session-start（source=compact）
    Then 標籤之後第一行是「這段對話已壓縮 3 次。做完手上這一步後依 fly-switch 交接並換線。」

  Scenario: C4 壓縮後找不回脈絡
    Given 上一個壓縮週期 STATE 與進行中任務單都沒改過
    When 壓縮後 session-start（source=compact）
    Then 輸出「上一段壓縮前沒有寫檔：先照 resume 核對檔案，摘要裡有、檔案裡沒有的進度先寫回檔案，再繼續。」
    And 不提醒換線

  Scenario: C5 本 repo 設了用量門檻
    Given t=150000，w=200000，上一輪用量 155000
    When 使用者送出訊息
    Then prompt hook 輸出「用量約 15.5 萬，已到本 repo 的換線門檻 15 萬。做完手上這一步後依 fly-switch 交接並換線。」

  Scenario: C6 跨 repo 載入別的 repo 的門檻文字
    Given 工作目錄是 flywheel（k=0、t=0），同時載入 bdinfo CLAUDE.md 的 600k 換線句
    When 用量任意
    Then hook 不輸出換線提醒，只看本 repo 的 project.json

  Scenario: C7 門檻大於壓縮窗
    Given t=600000，w=200000
    When 使用者送出訊息、跑 fly doctor
    Then prompt hook 不輸出換線提醒
    And doctor 警告「換線門檻 600K 大於壓縮窗 200K，永遠不會觸發」

  Scenario: C8 使用者說換線
    Given 任何設定
    When 使用者說「換線」
    Then 做完手上這一步走 fly-switch，不再問

  Scenario: C9 容器回收或主對話斷掉
    Given 舊對話已不在
    When 使用者或看門狗開新的「<repo> main」
    Then 新對話照 resume 從檔案接手，hook 輸出 continue（無換線或寫檔提醒）

  Scenario: C10 換線中途被壓縮且已寫換線待接
    Given STATE「換線待接」的舊對話 ID 等於本段 session ID
    When 壓縮後 session-start（source=compact）
    Then 輸出「換線進行中，你是舊對話：照 fly-switch 做完第 5～7 步，不要接手、不要把換線待接改回（無）。」
    And 不輸出「換線待接（先處理這一節）」

  Scenario: C11 換線第 1～2 步時被壓縮
    Given 換線待接還沒寫
    When PreCompact hook 執行
    Then 摘要指示含「若正在做 fly-switch，做到第幾步」

  Scenario: C12 用量 88% 還沒寫檔
    Given w=200000，上一輪用量 176000，這個週期沒寫檔
    When 使用者送出訊息兩次
    Then 第一次輸出「快要自動壓縮，這段還沒寫檔：先把進度寫進任務單交接區與 STATE，再繼續。」
    And 第二次不再輸出
