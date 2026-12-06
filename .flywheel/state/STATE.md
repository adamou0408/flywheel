# STATE

> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-06（T-012 fly evidence，0.9.0）
- 目前時期：mid（kit 已發行 0.5.x，持續修正與精簡）
- 本輪目標：讓 kit 在自己身上跑飛輪，累積 retro／refine 需要的紀錄
- 對應假設：H-001 換線（L3，已實作，換線 1／5 次）、H-002 onboard 授權（L3，已實作）、H-003 紀錄長期好用（L3，已實作）

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| H-001 換線 | lead | main | T-005 完成（0.6.0） | 實際換線時在 LEDGER 記「補充 N／1 次」，累積 5 次 |
| H-002 onboard 授權 | lead | main | T-009 完成（0.8.0，驗收通過） | 上線前實測 hook 與確認框；量一週確認次數當基準 |
| H-003 紀錄長期好用 | lead | main | T-008 完成（0.7.0，驗收通過） | retro 時用 `fly rules`、`fly status` 量指標；kit 規則 1077 行 |
| H-004 retro 證據 | lead | main | T-012 完成（0.9.0，驗收通過） | 下一輪 retro 先跑 `fly evidence`，量「事後才發現」比例（基準 4／4） |

## 下一步（依序）

1. H-001：確認 PreCompact hook 的輸出是否真的進入壓縮摘要（未實測）；F-015 待實測資料
2. H-002 上線前：在真實 Claude Code 確認 PermissionRequest hook 不擋確認、改 `.claude/settings.json` 會跳確認；之後補 T-009 驗收提醒的小修正（選項表加編號、retro／build-loop 讀 `autonomy`）
3. 再討論：換線後舊對話要不要由 switch 直接封存（INBOX 2026-12-06；這次已手動封存）
4. superpowers 借鏡：skill 大小測試（T-011）、H-004 `fly evidence`（T-012）已完成；第 3 項（先證明規則有用再加）等下一輪 retro 後再決定
5. T-010（0.8.2）修好 `fly next` 三個誤判；`fly next` 現在提示 H-001～H-003 任務都完成、可改 L4，待使用者確認交付
6. retro 第 1 輪完成，4 項修改已套用（0.8.1）；本對話開在 repo 上層、hook 沒載入（F-019），下次在 repo 資料夾（D:/flywheel/repo）開對話，確認次數從那時起算

## 換線待接

（無）

## 等使用者

- OQ-007

## 注意

- 改 kit 後一律 `fly gen` 重建 BOOTSTRAP.md 與 SHA256SUMS，再 `fly check`
- 安裝時用了 `--no-perms`（D-003）；權限要放寬由使用者自己加
