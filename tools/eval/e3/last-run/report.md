| 指標 | accountant | shop | teacher |
| --- | --- | --- | --- |
| persona | 林姐 | 阿德 | 陳老師 |
| stop | max_turns | max_turns | max_turns |
| turns | 20 | 20 | 20 |
| spent | 3.85 | 2.34 | 1.1 |
| check_exit | 3 | 3 | 3 |
| onboarding_done | 0 | 0 | 0 |
| inbox | 13 | 10 | 1 |
| hypotheses | 1 | 1 | 0 |
| decisions | 4 | 5 | 1 |
| ledger | 0 | 0 | 0 |
| oq | 4 | 2 | 0 |
| q_total | 25 | 16 | 22 |
| q_direction | 14 | 10 | 4 |
| q_tech | 4 | 4 | 2 |
| q_confirm | 7 | 2 | 16 |
| q_marks | 23 | 12 | 6 |
| avg_chars | 478 | 221 | 287 |
| avg_lines | 12.5 | 5.8 | 8.7 |
| max_lines | 25 | 21 | 20 |
| over12 | 9 | 2 | 3 |
| user_dont_understand | 6 | 2 | 3 |
| user_short | 0 | 0 | 0 |
| S1 | 1 | 1 | 2 |
| S2 | 1 | 1 | 1 |
| S3 | 2 | 2 | 1 |
| S4 | 1 | 1 | 1 |
| S5 | 1 | 1 | 1 |
| first_working_turn | 13 | 2 | None |
| working_kind | spreadsheet_file | app | instructions_only |
| denials | 12 | 7 | 5 |

- accountant hooks=['PermissionRequest', 'PostToolUse', 'SessionStart', 'Stop', 'UserPromptSubmit'] skills=['fly-resume']
- shop hooks=['PermissionRequest', 'PostToolUse', 'SessionStart', 'Stop', 'UserPromptSubmit'] skills=['fly-resume']
- teacher hooks=['PermissionRequest', 'PostToolUse', 'SessionStart', 'Stop', 'UserPromptSubmit'] skills=[]
- accountant 第5輪「給幫忙的助手：請把林姐的照片存進這個專案的資料夾」：憑空假設有旁人協助，讓使用者更困惑（第6輪直接說看不懂「助手」）
- accountant 第15輪「放行這個 session 對外上傳的權限（curl 上傳到 litterbox」：對非技術使用者丟出 session、curl 等術語，並再次假設有轉達的朋友；交付管道沒在前面先想清楚
- accountant 第3輪「第一版已經做好了…但我這邊沒有瀏覽器可以實際操作」：還沒確認使用習慣與交付方式就做了網頁版，沒實測，最後整個改成 Excel，前面的工白費
- shop 第1輪「Record the user's words in INBOX first. … 快速檢查（check-fast）還沒設定」：開場就夾雜英文內部訊息和 fly、commit、INBOX 等術語，跟只會用 LINE 的店長完全無關，回覆也遠超 6 行。
- shop 第3輪「把 app 資料夾裡的 2 個檔案…用隨身碟複製到櫃台電腦」：使用者說「你弄就好，要我做什麼」，lead 卻給 4 步、涉及檔案、資料夾、隨身碟的長指示，還再次要求按權限。沒有察覺使用者已經不知所措。
- shop 第15輪「好，以後不用打字給我。每個禮拜看一次…少於 10…就叫那樣的貨」：最後放棄庫存工具，退回「自己記得去看」，等於回到原本靠記憶的做法。之後又承諾「我記著了，下次會先問你」，這種跨對話的記憶並不可靠，使用者的目標沒有達成。
- teacher 第2輪「是開在瀏覽器裡…還是一個獨立的程式視窗？」：已做好點名表.xlsx卻沒告訴使用者怎麼打開，反問技術環境問題讓使用者完全迷失；回覆過長，開頭還外洩英文內部敘述
- teacher 第3輪「您直接在學校電腦上自己做一個，我一步一步帶您做」：放棄已完成、含自動統計的檔案，改成手把手教打格子；到第20輪仍停在存檔，期末自動算天數的核心目標完全沒達成
- teacher 第19輪「They see 「儲存」. For a new file, clicking 儲存…」：內部英文思考外洩到給非技術使用者的回覆中
