# STATE

> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-06（Claude Code session，H-001 規格寫完）
- 目前時期：mid（kit 已發行 0.5.x，持續修正與精簡）
- 本輪目標：讓 kit 在自己身上跑飛輪，累積 retro／refine 需要的紀錄
- 對應假設：H-001 換線（L3）、H-002 onboard 授權（L1）

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| H-001 換線 | lead | main | 規格寫完（`specs/H-001-switch.md`） | 建任務單，依規格實作（build-loop） |
| H-002 onboard 授權 | lead | main | L1，缺 OQ-004 與成功指標 | 用例子問清楚 |

## 下一步（依序）

1. H-001：建任務單並實作，由 verifier 依 8 個情境驗收
2. H-002：例子對齊（OQ-004、成功指標、不做的事）
3. 回答 OQ-001（要不要設 check_fast）
4. LEDGER 已記 6 列：做第一次 retro，接著替 14 個 skill 補 `cases.md`

## 換線待接

（無）

## 等使用者

- OQ-001、OQ-004

## 注意

- 改 kit 後一律 `fly gen` 重建 BOOTSTRAP.md 與 SHA256SUMS，再 `fly check`
- 安裝時用了 `--no-perms`（D-003）；權限要放寬由使用者自己加
