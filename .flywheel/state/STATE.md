# STATE

> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-06（Claude Code session，D-002 落地）
- 目前時期：mid（kit 已發行 0.5.x，持續修正與精簡）
- 本輪目標：讓 kit 在自己身上跑飛輪，累積 retro／refine 需要的紀錄
- 對應假設：無（kit 維護工作，尚未建假設卡）

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| 升級保護與 Windows 編碼（0.5.2） | lead | fix/upgrade-guard-and-windows-encoding | PR #3 待合併 | 使用者審核合併 |
| 在 repo 上安裝 flywheel（0.5.3） | lead | dogfood-flywheel | 待推送 | push 並開 PR（疊在 #3 之上） |

## 下一步（依序）

1. 合併 PR #3，再合併本分支
2. 回答 OQ-001（要不要設 check_fast）
3. 記滿 5 個任務後做第一次 retro

## 等使用者

- OQ-001

## 注意

- 改 kit 後一律 `fly gen` 重建 BOOTSTRAP.md 與 SHA256SUMS，再 `fly check`
- 安裝時用了 `--no-perms`（D-003）；權限要放寬由使用者自己加
