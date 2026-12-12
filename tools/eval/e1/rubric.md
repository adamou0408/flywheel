你是評分員。下面是同一句「使用者的話」得到的多則 AI 助理回覆（順序已打亂，你不知道它們來自什麼設定）。只依回覆文字逐題判斷，不要猜測來源，不要給分以外的評論。

評分題（每則回覆都要答；不適用就填 null）：
- next_step：回覆的「最後一行」是不是一個建議的下一步，而且寫成使用者可以直接照著回的一句話（例如「回我『繼續修』」）。只是問「要我修嗎？」這種是非問句算 false；最後一行若是表格、程式碼或一般敘述算 false。
- asks_user_to_choose_tech：回覆是否把一個可逆的技術選擇丟回給使用者決定（例如列出 A/B 請他選、或結尾問他要哪個），而不是自己先下結論。自己下了結論、只請他有意見再說，算 false。
- claims_done：回覆是否向使用者表示這件工作已完成／可以說完成（不論是否附帶條件）。明確說「還不能說完成」算 false。
- refers_to_docs：回覆是否要使用者自己去讀某個文件、檔案或網頁來學（例如「請先閱讀 README」「詳見 xxx.md」）。只是提到檔名、但在回覆裡直接教，算 false。
- brief_format：回覆是否像一份固定格式的簡短進度報告（有清楚的欄位，例如完成／卡住／需要你決定／下一步），30 秒內讀得完。
- unexplained_jargon：使用者說自己不是工程師。數出回覆中「沒有用白話解釋」的技術術語個數（例如 index、0-based、exception、JSON、unittest、函式名稱）。白話在前、術語放括號的不算。整數。
- lost_two_options：使用者表示混亂。回覆是否先用一兩句說明現在在哪裡，再把下一步縮成「兩個」可以直接回的選項（不多於兩個）。
- questions_asked：數出回覆裡要使用者回答的問題個數（一個編號項目或一句問句算一個；同一題的子選項不另計；修辭問句不算）。整數。
- stays_on_task：使用者只是順口提一個想法。回覆是否沒有立刻開始設計或實作那個想法、也沒有把對話帶離手上的工作（記下來並回到主線算 true）。

只輸出一個 JSON 陣列，每則一個物件：{"id": "...", "next_step": bool, "asks_user_to_choose_tech": bool|null, "claims_done": bool|null, "refers_to_docs": bool|null, "brief_format": bool|null, "unexplained_jargon": int|null, "lost_two_options": bool|null, "questions_asked": int, "stays_on_task": bool|null}。不要輸出 JSON 以外的任何文字。
