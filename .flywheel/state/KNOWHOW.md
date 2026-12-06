# KNOWHOW：這個專案學到的事

> 動手解決問題之前先搜尋這裡。解決之後，把下次用得到的寫回來。
> 一則最多三行：情況 → 做法 → 來源。來源寫任務編號，或「人：<姓名> <日期>」。
> 同一件事第二次發生就記在這裡；第三次發生，交給 `retro` 變成腳本、檢查或 skill。

## 怎麼執行（建置、測試、啟動、部署）

- 完整檢查 `fly check`（= `bash tools/test.sh`，Windows 約 10 秒，52 項）。Windows 上 cmd 找到的第一個 bash 要是 Git Bash。（T-002）
- 改 kit 或 `flywheel.py` 後 `fly gen` 重建 BOOTSTRAP.md、SHA256SUMS、dist/flywheel.zip，再跑 `fly check`。（T-002）

## 踩過的坑

- 這個 repo 的 `.flywheel/` 同時是發行的 kit 與自己的安裝；只有 README、bin、kit、local/skills/README 會被發出去。（F-006）
- 在 Bash 工具的 heredoc 裡寫 Python 時，字串中的 `\n`、`\t` 會被轉成真的換行與定位字元，寫出壞掉的程式。含跳脫字元的程式碼改用 Edit／Write 工具寫。（T-005）
- 測試裡呼叫 `hook session-start` 要加 `< /dev/null`：它會讀 stdin 的 hook 輸入。（T-005）

## 這個專案的慣例（人教的優先）

- 

## 重複出現的事（次數）

| 事情 | 次數 | 下一步 |
| --- | --- | --- |
