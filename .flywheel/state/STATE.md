# STATE

> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-06（新的 flywheel main；T-008 H-003 實作完成）
- 目前時期：mid（kit 已發行 0.5.x，持續修正與精簡）
- 本輪目標：讓 kit 在自己身上跑飛輪，累積 retro／refine 需要的紀錄
- 對應假設：H-001 換線（L3，已實作，換線 1／5 次）、H-002 onboard 授權（L3）、H-003 紀錄長期好用（L3，已實作）

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| H-001 換線 | lead | main | T-005 完成（0.6.0） | 實際換線時在 LEDGER 記「補充 N／1 次」，累積 5 次 |
| H-002 onboard 授權 | lead | main | 規格寫完（`specs/H-002-onboard-authorization.md`） | 建任務單，依規格實作 |
| H-003 紀錄長期好用 | lead | main | T-008 完成（0.7.0，驗收通過） | retro 時用 `fly rules`、`fly status` 量指標；kit 規則 1077 行 |

## 下一步（依序）

1. H-001：確認 PreCompact hook 的輸出是否真的進入壓縮摘要（未實測）；F-015 待實測資料
2. H-002：建任務單並實作，由 verifier 依 9 個情境驗收
3. 回答 OQ-001（要不要設 check_fast）
4. 再討論：換線後舊對話要不要由 switch 直接封存（INBOX 2026-12-06；這次已手動封存）
5. LEDGER 已記 10 列：做第一次 retro，接著替 14 個 skill 補 `cases.md`

## 換線待接

（無）

## 等使用者

- OQ-001、OQ-007

## 注意

- 改 kit 後一律 `fly gen` 重建 BOOTSTRAP.md 與 SHA256SUMS，再 `fly check`
- 安裝時用了 `--no-perms`（D-003）；權限要放寬由使用者自己加
