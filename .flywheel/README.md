# .flywheel：開發飛輪（flywheel）

> 類型：參考｜讀者：第一次看到這個目錄的人｜結論：這是一套讓人和 AI agent 協作開發的規則與狀態檔，可以隨時用 `fly uninstall` 移除。

名稱：flywheel 是飛輪，`fly` 是它的指令簡稱。`fly <指令>` 代表 `python3 .flywheel/bin/flywheel.py <指令>`。

## 目錄

| 路徑 | 內容 | 可以改嗎 |
| --- | --- | --- |
| `state/` | 專案的現況、問題、決策、知識、任務 | 可以，這是專案的資料 |
| `project.json` | 這個專案的檢查指令、路徑、模式 | 可以，改完 `fly sync` |
| `local/skills/` | 這個專案自己的 skill（多半是人教的） | 可以，改完 `fly sync` |
| `kit/` | fly 本體：原則、規則區塊、skill、agent、文件 | 透過 `retro`／`refine` 改；升級時會被取代 |
| `bin/flywheel.py` | 工具 | 不建議 |
| `manifest.json`、`backup/` | 安裝紀錄與原檔備份 | 不要 |

## 先讀哪一份

| 想知道 | 讀 |
| --- | --- |
| 這是為了什麼 | `kit/CHARTER.md` |
| 現在專案怎樣 | `fly status`，或 `fly board` 後看 `state/BOARD.md` |
| 第一次用，要做什麼 | `kit/docs/onboarding.md`，或直接對 agent 說「執行 onboard」 |
| 怎麼安裝、卸載 | `kit/docs/install.md` |
| 為什麼這樣設計 | `kit/docs/design.md` |
| 模型怎麼選 | `kit/docs/models.md` |
| 多角色的實驗怎麼做 | `kit/docs/experiment.md` |
| 權限怎麼設 | `kit/docs/permissions.md` |
| 文件怎麼寫 | `kit/docs/docstyle.md` |
| 開發方法的細節 | `kit/docs/process-guide.md` |

## 常用指令

```text
fly next                下一步該做什麼、該說什麼
fly status              一頁現況
fly board               圖表版現況
fly check [--fast]      執行專案的檢查
fly doctor              檢查安裝
fly sync                重新投影
fly uninstall           移除（保留 .flywheel/）
```
