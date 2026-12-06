# STATE

> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-06（Claude Code session，換線前交接；H-001～H-003 規格都已寫完）
- 目前時期：mid（kit 已發行 0.5.x，持續修正與精簡）
- 本輪目標：讓 kit 在自己身上跑飛輪，累積 retro／refine 需要的紀錄
- 對應假設：H-001 換線（L3，已實作，待實際換線 5 次量指標）、H-002 onboard 授權（L3）、H-003 紀錄長期好用（L3）

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| H-001 換線 | lead | main | T-005 完成（0.6.0） | 實際換線時在 LEDGER 記「補充 N／1 次」，累積 5 次 |
| H-002 onboard 授權 | lead | main | 規格寫完（`specs/H-002-onboard-authorization.md`） | 建任務單，依規格實作 |
| H-003 紀錄長期好用 | lead | main | 規格寫完（`specs/H-003-long-term-records.md`） | 建任務單，依規格實作 |

## 下一步（依序）

1. H-001：確認 PreCompact hook 的輸出是否真的進入壓縮摘要（未實測）；F-015 待實測資料
2. H-002：建任務單並實作，由 verifier 依 9 個情境驗收
3. 回答 OQ-001（要不要設 check_fast）
4. LEDGER 已記 10 列：做第一次 retro，接著替 14 個 skill 補 `cases.md`

## 換線待接

- 第一句：已換線，接著做：建任務單 T-008，依 `specs/H-003-long-term-records.md` 實作 H-003（build-loop），做完派 verifier 依 8 個情境驗收
- 換線時間：2026-12-06
- 舊對話：flywheel main（2026-12-06）

## 等使用者

- OQ-001、OQ-007

## 注意

- 改 kit 後一律 `fly gen` 重建 BOOTSTRAP.md 與 SHA256SUMS，再 `fly check`
- 安裝時用了 `--no-perms`（D-003）；權限要放寬由使用者自己加
