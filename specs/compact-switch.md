# spec: 壓縮與換線的協調（同一套判斷，不再互相矛盾的提醒）

> 類型：規格（設計，T-045）｜讀者：實作與驗收的 agent、lead｜結論：所有「繼續／先寫檔／換線」的判斷收斂成一個函式 `context_advice()`，只讀「本 repo」的 `project.json` 與對話紀錄檔；預設仍是壓縮路線（H-001 R7），換線只在「使用者說、換線進行中、或本 repo 設了門檻且到了」三種情況出現；新增「壓縮前先寫檔」一種輸出，補上壓縮後找不回脈絡的洞。

## 背景與術語

| 詞 | 意思 |
| --- | --- |
| 壓縮路線 | 主對話靠自動壓縮延續，不換線（H-001 R5、R7 預設） |
| 換線路線 | 到門檻就走 `fly-switch` 開新的「<repo> main」（H-001 R6、R7 例 2） |
| 壓縮窗 | `autoCompactWindow`，install 依 `budget.context_tokens` 寫入（預設 200000）；用量到這裡就自動壓縮 |
| 壓縮週期 | 本段對話開始或上一次壓縮之後，到下一次壓縮之前的這一段 |
| 寫檔 | 這個週期內 `STATE.md` 或任一張「進行中」任務單有被改過（看檔案修改時間） |
| 本 repo | 這段對話工作目錄所在的 git 根目錄，也就是 fly hook 執行的那個 repo |
| 建議 | `context_advice()` 的輸出，三選一：`continue`（繼續）／`save`（壓縮前先寫檔）／`switch`（做完這步換線） |

## 需求擁有者

adam（原話：「main 對話現在都用壓縮，但有時候又提醒要換線交接，這部分配合的演算法與情境可以設計後要用」，INBOX 2026-12-18）

## 追溯來源

H-001 R2、R5～R8（L4）；H-014 R4（L1，只引用中斷 C 的接手做法，不在本規格定規則）；OQ-018（看門狗 3 小時）；任務 T-045。

## 1. 現有「叫 lead 換線／交接」的來源盤點

| # | 來源 | 觸發條件 | 由誰判斷 | 與 H-001 R7（預設壓縮）矛盾？ |
| --- | --- | --- | --- | --- |
| S1 | `flywheel.py` `switch_reminder()`（session-start，`source=compact`） | `budget.switch_after_compacts`=N≥1 且壓縮次數 ≥ N | hook | 不矛盾：預設 0 不提醒；本 repo `project.json` 沒設此鍵＝0 |
| S2 | `/home/user/bdinfo/CLAUDE.md`「hand off to a new main session when context passes ~600k tokens」 | 模型自覺「用量超過約 60 萬」 | 模型 | **矛盾**：與 R7 預設相反；且被雲端 session 同時載入，flywheel 的對話也讀得到，模型不知道它只該管 bdinfo。另外壓縮窗 200K 時用量永遠到不了 600K，這條在該設定下實際上不會發生，只會讓模型偶爾「想起來」 |
| S3 | `handoff` SKILL 的 description「對話已經很長」與「何時執行」第 3 點 | 模型自覺 | 模型 | 半矛盾：「很長」沒有數字，模型會把它讀成換線訊號 |
| S4 | `AGENTS.md` Skill 索引「對話快滿要換線 → switch」 | 模型自覺 | 模型 | **矛盾**：「快滿就換線」是已刪除的 H-001 R4 說法 |
| S5 | `fly status`／session-start 的「對話用量約 N%」 | 每次 Stop 寫 `usage.json` | 模型看到數字自行聯想 | 間接：數字本身不是提醒，但沒有配套說明，高百分比會被讀成「該換了」 |
| S6 | 使用者說「換線」 | 使用者 | 模型（switch skill） | 不矛盾（R7 例 3） |
| S7 | 環境：Claude Code 的「快到自動壓縮」顯示；容器回收、主對話斷掉 | 平台 | 平台 | 不是換線提醒；斷掉屬 H-014 R4 中斷 C，由新對話 resume 接手 |

結論：會互相矛盾的是 S2、S3、S4（都靠模型自覺、沒有數字或不分 repo）；S5 是誘因。hook 本身（S1）沒有矛盾。

## 2. 協調演算法

一句話：**只有「使用者說、換線進行中、本 repo 設定的門檻到了」會換線；其餘一律繼續靠壓縮，但若這個壓縮週期還沒寫檔，就在壓縮前（或壓縮後第一件事）先寫檔。**

### 輸入訊號

| 訊號 | 來源 | 取得方式 |
| --- | --- | --- |
| `user_switch` | 使用者這則訊息說「換線」「開新對話」 | 模型（switch skill），hook 不判斷 |
| `switching_self` | STATE「換線待接」非空，且其中「舊對話 ID」＝本段 session ID | hook（`pending_handoff()` ＋ session ID） |
| `n` 壓縮次數 | 對話紀錄檔 `compact_boundary` 筆數 | hook（`compact_count()`） |
| `k` 壓縮門檻 | 本 repo `budget.switch_after_compacts`，不合法當 0 | hook |
| `used` 目前用量 | 上一輪 Stop 寫的 `run/usage.json`（`context_tokens()` 估算） | hook |
| `t` 用量門檻 | 本 repo `budget.switch_at_tokens`（新鍵，預設 0＝不用），不合法當 0 | hook |
| `w` 壓縮窗 | 本 repo `budget.context_tokens` | hook |
| `saved` 這週期有寫檔 | `STATE.md`、進行中任務單的修改時間 ≥ 週期起點（最後一筆 `compact_boundary` 的時間，沒有就用紀錄檔第一行的時間） | hook |
| `env_break` 環境中斷 | 容器回收、主對話斷掉 | 不在本段對話判斷；新對話由 resume／H-014 R4 處理 |

### 決策表（由上往下，第一列命中就停）

| 優先 | 條件 | 建議 | 說的話（hook 輸出，一行） |
| --- | --- | --- | --- |
| 1 | `switching_self` | `switch` | 「換線進行中，你是舊對話：照 fly-switch 做完第 5～7 步，不要接手、不要把換線待接改回（無）。」 |
| 2 | `user_switch` | `switch` | （由 switch skill 處理，hook 不輸出） |
| 3 | `k`≥1 且 `n`≥`k` | `switch` | 現行 S1 文字不變 |
| 4 | `t`≥1 且 `t`<`w` 且 `used`≥`t` | `switch` | 「用量約 X 萬，已到本 repo 的換線門檻 Y 萬。做完手上這一步後依 fly-switch 交接並換線。」 |
| 5 | `used` ≥ 0.85×`w` 且 not `saved`（每週期最多說一次） | `save` | 「快要自動壓縮，這段還沒寫檔：先把進度寫進任務單交接區與 STATE，再繼續。」 |
| 6 | 剛壓縮（`source=compact`）且上一週期 not `saved` | `save` | 「上一段壓縮前沒有寫檔：先照 resume 核對檔案，摘要裡有、檔案裡沒有的進度先寫回檔案，再繼續。」 |
| 7 | 其他 | `continue` | 不輸出 |

```mermaid
flowchart TD
    A[訊號] --> B{換線待接的舊對話 ID 是我?}
    B -- 是 --> SW[switch：做完換線剩下步驟]
    B -- 否 --> C{使用者說換線?}
    C -- 是 --> SW2[switch：fly-switch]
    C -- 否 --> D{本 repo 門檻到了?<br/>k≥1 且 n≥k，或 t≥1、t<w 且 used≥t}
    D -- 是 --> SW3[switch：做完這步換線]
    D -- 否 --> E{快壓縮 used≥85%w<br/>或剛壓縮，且該週期沒寫檔?}
    E -- 是 --> SV[save：先寫檔再繼續]
    E -- 否 --> CO[continue：靠壓縮]
```

### 門檻衝突的取捨

1. **只認本 repo 的 `project.json`**。其他 repo 的 CLAUDE.md（例：bdinfo 的 600k）在本段對話被載入，但本段不是那個 repo 的 main，就不採用；它只在 hook 跑在那個 repo 時生效（不變式 5）。
2. 專案規則（CLAUDE.md 等）用文字寫的 token 門檻，不由 hook 解析文字；由 lead 在 adopt 或第一次遇到時抄進本 repo 的 `budget.switch_at_tokens`，之後只看設定值。依 AGENTS.md「與既有規則衝突以既有規則為準」，專案規則的門檻優先於 kit 預設 0。
3. 同一 repo 同時設了 `k` 與 `t`：哪個先到就照哪個（兩個都是「換線」，不衝突）。
4. `t` ≥ `w`（門檻比壓縮窗大，永遠到不了）：不換線，`fly doctor` 警告一行「換線門檻 600K 大於壓縮窗 200K，永遠不會觸發」。要不要讓它生效是 A 級，見第 4 節 A1。
5. 「換線」與「繼續」同時成立時，換線優先；`save` 不擋換線（換線本身會做 handoff 寫檔）。

### 送達時機（誰說）

```mermaid
sequenceDiagram
    participant S as Stop hook
    participant P as prompt hook
    participant PC as PreCompact hook
    participant SS as SessionStart(compact)
    participant M as lead 模型
    S->>S: 寫 usage.json（用量）
    P->>M: 優先 4、5（用量門檻、快壓縮未寫檔）
    PC->>M: 摘要保留：STATE 位置、等回答的問題、任務單與下一步、正在換線做到第幾步
    SS->>M: 優先 1、3、6（舊對話換線中、壓縮次數門檻、上週期沒寫檔）
    M->>M: 依建議繼續／寫檔／fly-switch
```

PreCompact 時模型已沒有回合可寫檔，所以「先寫檔」要在 prompt hook（壓縮前）或 SessionStart（壓縮後第一件事）說，不在 PreCompact 說。

## 3. 情境表

| # | 情境 | 預期行為 | 負責機制 |
| --- | --- | --- | --- |
| C1 | 一般長對話，用量 60%，這週期已寫過任務單 | `continue`，不輸出任何換線或寫檔提醒 | prompt hook（不輸出） |
| C2 | 第 3 次壓縮，`k`=0（預設） | `continue`；只照 resume 從檔案接手，不提醒換線 | SessionStart `switch_reminder()` |
| C3 | 第 3 次壓縮，`k`=3 | `switch`：第一行現行提醒，做完手上這步走 fly-switch | SessionStart |
| C4 | 壓縮後找不回脈絡：上一週期 STATE 與任務單都沒改過 | `save`：先 resume 核對，把摘要裡的進度寫回檔案，再繼續；不換線 | SessionStart（優先 6）；prompt hook 在壓縮前已提醒過一次（優先 5） |
| C5 | 專案規則寫 token 門檻：本 repo 抄成 `t`=150000，`w`=200000，用量到 155000 | `switch`：prompt hook 輸出用量門檻提醒 | prompt hook（優先 4）＋switch skill |
| C6 | 跨 repo：雲端 session 工作目錄是 flywheel，同時載入 bdinfo CLAUDE.md 的 600k | 照 flywheel 的設定（`k`=0、`t`=0）→ `continue`；模型不因 bdinfo 那句換線 | 不變式 5；AGENTS.md 索引改字（第 4 節） |
| C7 | bdinfo 自己的 main，`t`=600000、`w`=200000 | 永遠到不了 → `continue`，`fly doctor` 警告一行；等 adam 決定 A1 | doctor |
| C8 | 使用者說「換線」 | `switch`：做完手上這步走 fly-switch，不問 | switch skill（R7 例 3） |
| C9 | 容器被回收或主對話斷掉（中斷 C） | 舊對話無從判斷；adam 開新對話或看門狗（每 3 小時，OQ-018）開「<repo> main」→ resume 從檔案接手，lead 身分照 H-014 R4 例 1、2；本演算法對新對話輸出 `continue` | resume skill、H-014 R4（L1，規則待 L2） |
| C10 | 換線中途又被壓縮：已寫「換線待接」（舊對話 ID＝自己） | `switch`（優先 1）：舊對話看到「你是舊對話」提醒，只做完第 5～7 步；**不可**照現行輸出把自己當新對話、把換線待接改回（無） | SessionStart（優先 1，新） |
| C11 | 換線中途又被壓縮：還在 fly-switch 第 1～2 步，換線待接尚未寫 | 摘要保留「正在換線、做到第幾步」；壓縮後接著做完 fly-switch | PreCompact 文字（多一項） |
| C12 | 用量 88%，這週期還沒寫檔 | `save` 一次；寫完後同週期不再說 | prompt hook（優先 5，`run/advice.json` 記已說過） |

## 模型與不變式

1. 建議只有 `continue`、`save`、`switch` 三種，同一時刻只輸出一種，依決策表優先序。（H-001 R7；T-045 要做的事 2）
2. 預設設定（`k`=0、`t`=0）下，任何壓縮次數、任何用量都不會輸出 `switch`。（H-001 R5、R7 例 1）
3. 使用者說換線，不論設定都換。（H-001 R7 例 3、R2）
4. 換線一律「做完手上這一步」再換，`save` 也不打斷改到一半的檔案。（H-001 R2 例 1）
5. 門檻只讀本 repo 的 `project.json`；其他 repo 的文字規則不影響本段對話。（AGENTS.md「既有規則為準」限於本 repo；H-001 R1「<repo> main」以 repo 為單位）
6. `t` ≥ `w` 時 `t` 視為不生效，並由 doctor 警告。（H-001 R7 例 4 的精神：不合法或不會發生的值當 0）
7. 「換線待接」的舊對話 ID 等於本段 ID 時，本段不接手、不清除換線待接。（H-001 R8 例 2、例 4）
8. `save` 每壓縮週期最多一次，且 Stop hook 仍不因用量擋下。（H-001 R5）
9. 讀不到紀錄檔、`usage.json` 或檔案時間時，一律當 `continue`，不擋。（H-001 不變式 2 的做法）

## 介面契約

| 介面 | 輸入 | 輸出 |
| --- | --- | --- |
| `context_advice(inp, event)`（新，flywheel.py 內部） | hook JSON、事件名（`prompt`／`session-start`） | `(建議, 一行文字)`；`continue` 時文字為空 |
| `budget.switch_at_tokens`（新鍵，`project.json`） | 整數，預設 0 | 0 或不合法＝不用；≥`context_tokens` 時 doctor 警告 |
| `run/advice.json`（新，執行期） | — | `{session, compacts, said}`：記本週期是否已說過 `save` |
| `fly hook prompt` | 既有 | 在既有提醒後多 0～1 行（優先 4、5） |
| `fly hook session-start` | 既有 | 優先 1 取代「換線待接」區塊的「先處理這一節」說法；優先 3 不變；優先 6 放在換線提醒之後 |
| `fly hook pre-compact` | 既有 | 摘要指示多一項「(4) 若正在做 fly-switch，做到第幾步」 |
| `fly doctor` | 既有 | `t`≥`w` 時多一行警告 |

## 驗收情境

情境檔尚未建立；實作任務先依第 3 節 C1～C12 寫成 `specs/features/compact-switch.feature`，每列一個 Scenario。

## 非功能需求

- 每個 hook 加上 `context_advice()` 後，增加的執行時間 ≤ 50 ms（只讀 `usage.json`、檔案時間與紀錄檔尾端；`compact_count()` 只在 session-start 讀全檔，同現況）。
- hook 任何例外記 `hook-errors.log`、exit 0，不擋使用者（H-008 R6）。
- kit 規則總行數不增加（`fly status` 的「kit 規則 N 行」實作前後比較）。

## 假設中的 OQ

- OQ-draft-1（A 級，交 lead 做決策卡）：見第 4 節 A1。預設：bdinfo 的 600k 規則保留，只在 bdinfo 的 main 生效；壓縮窗 200K 下等於不觸發。
- OQ-draft-2（技術，已自行決定為 B-1）：`save` 的門檻 85%。

## 不做的事

- 不讓 hook 解析各 repo CLAUDE.md 的文字門檻（易誤判；改由 lead 抄成設定）。
- 不新增「依用量自動換線」的預設（R4 已刪，維持 R7 預設壓縮）。
- 不在 PreCompact 要求模型寫檔（那時模型沒有回合）。
- 不處理容器回收／主對話斷掉的偵測與看門狗（屬 H-014 R4、OQ-018，另案）。
- Stop hook 仍不擋下。

## 4. 實作清單（給 implementer）

### 要改的檔案

| 檔案 | 改什麼 | 規則行數 |
| --- | --- | --- |
| `.flywheel/bin/flywheel.py` | 新增 `context_advice()`、`cycle_saved()`；`hook_prompt` 加優先 4、5；session-start 加優先 1、6；pre-compact 文字加第 (4) 項；doctor 加 `t`≥`w` 警告 | 程式，不算規則 |
| `.flywheel/kit/templates/project.json` | `budget` 加 `"switch_at_tokens": 0` | 0 |
| `.flywheel/kit/agents-block`（AGENTS.md 範本）與本 repo `AGENTS.md` | 索引「對話快滿要換線」改為「要換線（你說或 hook 提醒）」 | ±0 |
| `.flywheel/kit/skills/handoff/SKILL.md` | description 刪「對話已經很長」；「何時執行」第 3 點改成「hook 提醒先寫檔（save）時；換線時由 switch 呼叫」 | ±0 |
| `.flywheel/kit/skills/switch/SKILL.md` | description 與「原則」加「或用量到 `budget.switch_at_tokens`」；「不要做」加一句「壓縮後看到『你是舊對話』只做完第 5～7 步」，同時把「規則來源」兩行合併抵銷 | ±0 |
| `specs/H-001-switch.md` | 不變式 3、介面契約表加註〔依 compact-switch〕 | 規格，不算 |
| `specs/features/compact-switch.feature` | 新建，C1～C12 | — |

### 測試清單

1. 預設設定：`n`=0..5、`used`=0..99% 皆無 `switch`（不變式 2）。
2. `k`=3：`n`=2 無、`n`=3 有現行提醒（回歸）。
3. `t`=150000、`w`=200000：`used`=149999 無、150000 有用量門檻行；`t`=600000、`w`=200000：永不輸出，doctor 有警告。
4. `t` 為負數、字串：當 0。
5. 換線待接的舊對話 ID＝本段 ID、`source=compact`：輸出「你是舊對話」，不輸出「先處理這一節」；ID 不同：維持現行接手輸出。
6. `used`≥85%、這週期沒改 STATE／任務單：prompt hook 說一次 `save`；第二則訊息不再說；改過 STATE 後不說。
7. `source=compact` 且上一週期沒寫檔：session-start 有優先 6 那一行；有寫檔：沒有。
8. pre-compact 輸出含「做到第幾步」。
9. `usage.json`、紀錄檔讀不到或格式壞：全部 `continue`，exit 0。
10. kit 規則行數前後相同（`fly status`）。

### A 級（要 adam 決定，交 lead 用決策卡提出）

- **A1：bdinfo 的「約 60 萬 token 就換線」要怎麼辦**（影響使用者看得到的行為：bdinfo 的對話多久換一次新對話）
    - 選項 1（建議，不用等人）：bdinfo CLAUDE.md 那句改成「依 fly 的壓縮／換線設定」，bdinfo 也走壓縮路線；結果：兩邊行為一致，不再有矛盾提醒，換線次數最少。需授權 lead 改 bdinfo 的 CLAUDE.md 一行。
    - 選項 2：保留 600k 換線，並把 bdinfo 的壓縮窗調到 60 萬以上（例 70 萬）；結果：bdinfo 對話約每 60 萬換一次，壓縮少發生，但單段對話更長、每輪成本較高。
    - 選項 3：保留文字不動（預設）；結果：壓縮窗 20 萬時那句永遠不觸發，只剩 doctor 警告，模型偶爾仍可能被那句誤導。

其他都是 B／C，已在任務單結果區列出。
