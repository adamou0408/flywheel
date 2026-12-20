# T-xxx：<任務名稱>

- 狀態：待辦｜進行中｜待驗收｜完成｜擱置
- 執行角色：analyst｜architect｜implementer
- 擁有者：<session 或人>
- 分支：<branch>
- 等：<!-- 排隊原因：相依 T-xxx／路徑重疊 T-xxx／等使用者 OQ-xxx／並行上限；沒有就留空 -->
- 追溯：<H-xxx／規則 Rx／features 檔案／spec 檔案>
- 原話：<使用者原話；正文用領域術語>（H-009 R1）

## 目標

<一到三句話，說明做完之後什麼會成立>

## 輸入（只讀這些）

- <檔案路徑>

## 允許修改的路徑

- <路徑；實作任務不可包含 project.json 的 paths.protected>
- <測試：新增自己的段檔，如 `tools/test.d/T-xxx.sh`（新增）；不改共用的 `tools/test.sh`>（src: T-124）
- <改到 kit 時：加上 `fly gen`、`fly sync` 產生或更新的檔案>（src: F-013）
- <改到 kit 時：`.flywheel/kit/VERSION` 升版、`fly sync` 更新的 `.claude/skills/` 與 `.flywheel/manifest.json`；執行者會寫的狀態檔（KNOWHOW、本任務單）>（src: T-013、T-014）

## 完成條件

- [ ] <可驗證的條件，例如規則 R1 的驗收情境全部通過>
- [ ] `fly check` 通過

## 建議的模型層級

- strong｜standard｜light（見 `.flywheel/kit/docs/models.md`）

## 不做的事

- <明確排除>

## 開場訊息（另開執行者 session 時，lead 存下給它的開場訊息；可空）

<!-- lead 填單時照抄下面範本、換掉 <repo>／T-xxx／<分支>，再刪掉這段說明；不另開 session 就寫（無）。
- 命名：執行者 session「<repo> T-xxx <8 字內短題>」；lead 是「<repo> main」。<repo> 取法同 switch 第 4 步。
- 派工順序：寫好本任務單並推送 → create_session（帶名稱與下面的開場訊息）→ 在 STATE.md「並行 session」填 ID、提交 STATE。
- 退化：沒有 create_session → 開場訊息交給使用者，一句話請他開新 session、命名、貼上；ID 寫「無」。別的帳號：開場訊息交給使用者，請他到 <帳號> 開 session 並貼上，ID 由他回報或寫「無」。沒有 get_session → 看分支與任務單狀態。沒有 archive／改名工具 → 一句話請使用者做，只提一次。
-->

你是 <repo> 的執行者 session，不是 lead。只做 .flywheel/state/tasks/T-xxx.md，在分支 <分支> 工作。不向使用者提問：缺資訊寫在任務單附預設，照預設繼續。不改 STATE.md，不命名、封存或開新 session，不做 switch。做完把結果與交接寫回任務單，狀態寫『待收』，推送分支，最後一行寫『T-xxx 待收』。

---

## 結果（執行者填寫）

- 改動的檔案：
- 證據（指令與輸出摘要）：
- 自行做的決定（B 級，需記入 DECISIONS）：
- 留下的資產（測試、腳本、檢查、KNOWHOW 條目）：
- 新 OQ（缺什麼資訊、建議的預設假設）：
- 未完成與原因：

## 驗收（lead 依 verifier 回報填寫）

- 結論：通過｜退回
- 退回原因：

## 交接（handoff 時填寫，接手者從這裡開始）

- 做到哪裡：
- 下一個動作（一句可以直接執行的指令或步驟）：
- 還沒提交的東西：
- 踩過的坑：
