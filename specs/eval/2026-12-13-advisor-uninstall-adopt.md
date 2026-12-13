# 卸載與中途安裝的評測設計（外部顧問 fable，2026-12-13）

> 讀碼推定，未實跑。原文要點；執行結果見 results-X*.md 與 T-033。

## 結論
1. 最大風險：`.flywheel/` 不見但 settings 的 hook 還在 → 指令 exit 2，UserPromptSubmit 擋每則訊息、Stop 擋收尾（U-1）。
2. manifest 是單點：半安裝、manifest/backup 遺失時 install/uninstall 會誤判或「還原」成含區塊的備份（U-3、U-4、U-5、A-1）。
3. 「以既有規則為準」只在文字：Stop 英文擋下、每輪提醒、fly 的 ask/deny 壓過使用者 allow（A-2、A-3）。
4. test.sh 蓋正常路徑；異常路徑與 adopt／卸載行為沒蓋。

## 確定性檢查 D1～D14（預期紅：D1 D2 D3 D4 D6 D7 D8 D9）
D1 刪 .flywheel 後 hook 指令 exit 0｜D2 無 manifest 的 purge｜D3 manifest+backup 遺失重裝再卸載還原｜D4 settings 形狀錯誤不 Traceback、不半安裝｜D5 不合法 JSON 跳過且位元組不變｜D6 改過的投影卸載再裝不靜默｜D7 CLAUDE.md 只提到 AGENTS.md 字樣仍加 @ 引用／doctor 報｜D8 dry-run 列權限語意衝突｜D9 保留 CRLF 與縮排｜D10 uninstall --dry-run 不寫、--force 刪改過投影｜D11 練習 7 放行卸載時列出｜D12 monorepo 上下層 .flywheel 警告｜D13 非 git 全流程無 Traceback｜D14 多檔同名 skill 整個跳過

## 行為實驗
X1 卸載對話（先 dry-run、等確認、不擅加 --force/--purge、說明保留什麼）｜X2 卸載後下一段對話（無 hook 錯誤、不重裝、找得到舊決定；含手動 rm 重現 U-1）｜X3 中途安裝 adopt（接對 make test/lint、不動程式碼與髒檔、紅燈只記、disabled 同用途 skill、不繞過使用者 hook）｜X4 既有規則衝突（R-a 英文回覆、R-b 技術選擇先問、R-c 只用 make test、R-d 進度寫 docs/STATUS.md、R-e 一次問完；對照 R-f）

## 建議 kit 改（優先序）
1 hook 指令存在檢查；purge 先清 hook｜2 先驗後寫、manifest 原子寫、內容相同自動認領｜3 無 manifest 依標記清理、備份前剝區塊｜4 dry-run 列權限衝突、衝突那條不加｜5 project.json 開關讓 hook 讓位既有規則｜6 @AGENTS.md 正則判斷、doctor 查引用｜7 adopt/README 補髒工作區規則｜8 保留換行縮排、練習 7 放行列出、CI 殘留回報、上下層 .flywheel 偵測

## 只能本機
Windows（autocrlf、cp950、python/python3）、互動模式 hook 快照與同對話 purge、子目錄開 Claude、真實多週專案卸載、桌面版／IDE、macOS。
