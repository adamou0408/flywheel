# 追溯：specs/H-015.md 第 2 節 C1～C17；H-015 R1～R4；D-140；OQ-016、OQ-019；T-050
# 用詞：可回收＝已合併或已完成、刪了找得回來；堆積＝沒合併、久沒動，只列出；並行數＝STATE「並行 session」進行中、非 lead 的列數

Feature: 資源有人把關：硬體夠用、排程不空等、用完就回收

  # R1 回收
  Scenario: C1 已合併的任務分支可回收
    Given 分支 claude/T-050-spec 已合併進 origin/main，本機與遠端都在
    And 任務單 T-050 狀態是「完成」
    And lead 已 archive_session，STATE「並行 session」T-050 那列狀態是「已封存」
    When lead 跑 fly gc --apply
    Then fly 先 git fetch --prune origin 再判定
    And 本機與遠端的 claude/T-050-spec 都被刪除，遠端刪除帶 --force-with-lease

  Scenario: C2 已觸發的看門狗提醒
    Given 看門狗排程提醒已觸發，待收已收完
    When lead 跑 fly gc
    Then 輸出提示 lead 用 list_triggers 檢查並 delete_trigger

  Scenario: C3 評測暫存超過 1 天
    Given $TMPDIR/fw-eval-e3 最後修改是 2 天前，$TMPDIR/fw-eval-e1 是 10 分鐘前
    When lead 跑 fly gc --apply
    Then fw-eval-e3 被刪除
    And fw-eval-e1 不列出也不刪除

  Scenario: C4 沒合併的舊分支只列不刪
    Given 分支 task/T-049 沒合併，最後提交 40 天前
    When lead 跑 fly gc --apply
    Then task/T-049 仍在
    And 出現在「堆積（不會自動刪，請 lead 決定）」

  Scenario: C5 lead 自己的分支不動
    Given 目前 checkout 的分支 claude/clever-hamilton-gvmzti 已合併
    When lead 跑 fly gc --apply
    Then 該分支不列出也不刪除

  Scenario: C6 刪遠端失敗不擋
    Given 已合併分支的遠端刪除會失敗
    When lead 跑 fly gc --apply
    Then 本機分支已刪
    And 輸出「未刪：origin/<分支>（原因）」
    And 結束碼是 0

  Scenario: 不帶 --apply 不刪任何東西
    Given 有可回收的分支與評測暫存
    When lead 跑 fly gc
    Then 分支與目錄都還在，只列在「可回收」

  # R2 硬體
  Scenario: C7 磁碟到門檻先回收
    Given 磁碟已用 92%，disk_max_percent 未設
    When lead 派工前跑 fly gc
    Then 資源列顯示「磁碟 92%（≥90，先回收）」

  Scenario: C8 並行到上限就排隊
    Given 並行 session 有 3 列進行中且角色不是 lead，max_parallel 未設
    When lead 想派 T-056
    Then 資源列顯示「並行 3/3（已滿，排隊）」
    And T-056 任務單「等：」寫「並行上限」

  Scenario: C9 回收後仍不夠
    Given fly gc --apply 之後磁碟仍 ≥90%
    When lead 想派工
    Then 不派，出決策卡給 adam，不自己升級方案

  Scenario: C10 讀不到記憶體
    Given 平台沒有 /proc/meminfo
    When 跑 fly gc
    Then 資源列顯示「記憶體可用 —」，其他欄照常

  # R3 排程
  Scenario: C11 路徑重疊的排隊、無關的同時派
    Given T-042 與 T-043 允許修改的路徑重疊，T-044 無關
    When lead 一次派三件
    Then T-042 與 T-044 同時派
    And T-043「等：」寫「路徑重疊 T-042」

  Scenario: C12 等使用者的不擋別人
    Given T-057 要等 OQ 回答，T-058 不用
    When lead 一次派兩件
    Then 先派 T-058，T-057 照 OQ 預設先做或排最後

  # R4 把關者
  Scenario: C13 retro 寫三個數字，0 也寫
    Given 本輪沒有可回收、沒有資源不足、沒有無故排隊
    When retro 跑 fly gc
    Then 指標列是「該回收卻還在 0 項｜資源不足中斷 0 次／30 天｜無故排隊 0 小時」
    And RETRO 該輪指標照寫這三個數字

  Scenario: C14 連續 3 輪做不完才提議新角色
    Given 連續 3 輪 retro「該回收卻還在」都大於 0
    When retro 做資源檢視
    Then 出決策卡提議新增資源管理角色，交 adam 決定

  Scenario: C15 中間歸零就不提議
    Given 前 2 輪「該回收卻還在」大於 0，第 3 輪是 0
    When retro 做資源檢視
    Then 不提議新角色

  Scenario: C16 判定後遠端有新提交就不刪
    Given 分支 claude/T-060-x 判定為可回收
    And 判定之後有人又推了一個提交到 origin/claude/T-060-x
    When fly gc --apply 刪遠端
    Then 遠端分支仍在
    And 輸出「未刪：origin/claude/T-060-x（遠端有新提交）」
    And 結束碼是 0

  Scenario: C17 剛開出、沒有提交的新分支不算已合併
    Given 分支 claude/new 剛從 main 開出，沒有自己的提交，也沒登記在 STATE
    When lead 跑 fly gc --apply
    Then claude/new 不列為可回收，本機與遠端都還在
