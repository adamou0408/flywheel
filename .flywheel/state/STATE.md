# STATE

> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：flywheel（開發飛輪 kit 本身）
- 最後更新：2026-12-06（Claude Code session，整理進行中：PR #2～#5 的內容都已在 main）
- 目前時期：mid（kit 已發行 0.5.x，持續修正與精簡）
- 本輪目標：讓 kit 在自己身上跑飛輪，累積 retro／refine 需要的紀錄
- 對應假設：無（kit 維護工作，尚未建假設卡）

## 進行中

無。0.5.2～0.5.4（PR #3～#5）與跳脫檢查試行（PR #2，D-008）都已在 main。

## 下一步（依序）

1. 回答 OQ-001（要不要設 check_fast）與 OQ-004（授權只對自己或全團隊）
2. 記滿 5 個任務後做第一次 retro，接著替 14 個 skill 補 `cases.md`（refine 的前提）
3. 觀察：Windows 的 `python3` 若是 Store 空殼，hook 會失敗（本機未重現）

## 等使用者

- OQ-001
- OQ-004

## 注意

- 改 kit 後一律 `fly gen` 重建 BOOTSTRAP.md 與 SHA256SUMS，再 `fly check`
- 安裝時用了 `--no-perms`（D-003）；權限要放寬由使用者自己加
