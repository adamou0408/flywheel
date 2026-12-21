# KNOWHOW：這個專案學到的事

> 動手解決問題之前先搜尋這裡。解決之後，把下次用得到的寫回來。
> 一則最多三行：情況 → 做法 → 來源。來源寫任務編號，或「人：<姓名> <日期>」。
> 同一件事第二次發生就記在這裡；第三次發生，交給 `retro` 變成腳本、檢查或 skill。

## 怎麼執行（建置、測試、啟動、部署）

- 完整檢查 `fly check`（= `bash tools/test.sh`，Windows 約 10 秒，52 項）。Windows 上 cmd 找到的第一個 bash 要是 Git Bash。（T-002）〔已過時 2026-12-06〕
- 完整檢查 `fly check`（= `bash tools/test.sh`，Windows 約 15 秒，88 項）。Windows 上 cmd 找到的第一個 bash 要是 Git Bash。（T-008）〔已過時 2026-12-06〕
- 完整檢查 `fly check`（= `bash tools/test.sh`，Windows 約 25 秒；項目數每個任務都會變，以輸出為準）。Windows 上 cmd 找到的第一個 bash 要是 Git Bash。（T-009）〔確認 2026-12-09〕
- 改 kit 或 `flywheel.py` 後 `fly gen` 重建 BOOTSTRAP.md、SHA256SUMS、dist/flywheel.zip，再跑 `fly check`。（T-002）〔確認 2026-12-12〕〔確認 2026-12-13〕〔確認 2026-12-20〕

## 踩過的坑

- 這個 repo 的 `.flywheel/` 同時是發行的 kit 與自己的安裝；只有 README、bin、kit、local/skills/README 會被發出去。（F-006）
- 在 Bash 工具的 heredoc 裡寫 Python 時，字串中的 `\n`、`\t` 會被轉成真的換行與定位字元，寫出壞掉的程式。含跳脫字元的程式碼改用 Edit／Write 工具寫。（T-005）〔確認 2026-12-11〕
- 測試裡呼叫 `hook session-start` 要加 `< /dev/null`：它會讀 stdin 的 hook 輸入。（T-005）
- test.sh 的 T4 之後各段（T4b、board、gc、sync）沿用同一個專案狀態；新的測試段要用 `mkproj` 重設時，放在 T5 前面。（T-008）〔確認 2026-12-11〕〔確認 2026-12-12〕〔確認 2026-12-13〕
- Git Bash 的 sed 位址範圍用中文樣式（`/## 中文/,/^中文/`）會報「missing command」；測試裡要切段落改用 python。（T-009）
- 新 clone 沒有 `dist/`（被 .gitignore 排除），`fly gen` 會在寫 zip 時失敗：先 `mkdir -p dist` 再跑。（T-013）〔確認 2026-12-11〕〔確認 2026-12-12〕〔確認 2026-12-13〕〔確認 2026-12-18〕
- 在 Claude Code 裡跑 fly 指令，這段對話沒被 session-start hook 記下時 stderr 會有一行 ⚠ 警告，不影響結果；test.sh 開頭已 unset `CLAUDE_CODE_SESSION_ID`，要測警告的測試自己帶假的 id。（T-013）
- 測試資料往狀態檔塞表格列時要插在表格內：RETRO 的失敗紀錄表後面還有「各輪回顧」，接在檔尾會被當成另一個表格。（T-008）
- Claude Code 的 `/autocompact` 顯示：1M 版模型預設在約 400K 時自動壓縮（auto 模式）。要壓在 200K 左右，得換 200K 版模型或調門檻（H-006 P5 要查設定方式）。（人：adam 2026-12-10）
- 改了 `.flywheel/kit/skills/` 底下的 skill 後，`fly gen` 只更新 BOOTSTRAP、SHA256SUMS、dist；`.claude/skills/fly-*` 要再跑 `fly sync` 才會更新（會一併改 `.flywheel/manifest.json` 的雜湊與版本）。（T-014）〔確認 2026-12-11〕〔確認 2026-12-12〕
- 測 kit 規則行數相關的行為（`fly status` 的「kit 規則 N 行」）時，在 test.sh 的暫存專案裡加一個 `.flywheel/kit/skills/zz/SKILL.md` 用 `seq` 填到要的行數，不動 repo 的 kit；INBOX 的日期用 python 依今天往回推（見 T4i 的 `inbox`）。（T-015）
- 改了 `.flywheel/bin/flywheel.py` 或 `kit/VERSION` 後，T5（bootstrap 後 kit 完整）會紅，直到 `fly gen` 重產 SHA256SUMS；這是預期的紅燈，不是 bug。（T-016）〔確認 2026-12-12〕〔確認 2026-12-13〕
- 壓縮門檻由 fly 寫進 `.claude/settings.json` 的 `autoCompactWindow`（值＝`budget.context_tokens`）；manifest 的 `auto_compact_added` 記 fly 寫入的值，現值等於它才算 fly 的（sync 會跟著 budget 更新、uninstall 會移除），不等就當使用者的、不動。（T-016）
- `autonomy` 加新鍵時，test.sh T4d「新安裝的 project.json 有 autonomy 預設」是整個 dict 相等比對，要一起更新；環節選項的逐鍵清單在 `kit/docs/permissions.md`「授權練習的選項」，不在 onboard。flywheel.py 目前不讀 `autonomy`。（T-017）
- 新增 kit 規則前先 grep「最後一句／後面附／12 行」等全域格式規則，避免與「最後一行是下一步」衝突；假設卡要改舊例子時保留原句、行尾加〔依 D-xxx …〕，不直接改寫。（T-017 退回 3 次）〔確認 2026-12-12〕
- 測試裡要 git 情境（未提交、ahead、提交時間）時，照 test.sh T4l：在暫存專案 `git init`，用 `g()` 帶 `-c user.name/-c user.email/-c commit.gpgsign=false`，提交時間用 `GIT_COMMITTER_DATE`，ahead 用暫存目錄的 `git init --bare` 當 origin；沒有 git／git 失敗用只放 python3 symlink（與假 git）的 PATH 模擬。不動本 repo 的 git。（T-018）〔確認 2026-12-12〕
- 用 python `str.replace` 批次改 test.sh 時，短樣式（如 `nl > /tmp`）會誤中既有程式（`tc1.jsonl > /tmp`）；改完先 `git diff | grep '^-'` 確認只動到自己的段落。（T-018）〔確認 2026-12-12〕
- `agents-block.md` 有 60 行上限（test.sh T4「規則區塊在 60 行以內」），已滿：新規則接在既有段落／條目的同一行尾，不另起一行；新增狀態檔要把檔名加進 flywheel.py `STATE_FILES` 的最後面（doctor 用 `[:7]` 取前 7 個）。（T-019）〔確認 2026-12-12〕〔確認 2026-12-13〕
- `fly check --fast` 會先掃 `state/tasks/T-*.md`：狀態「完成」但「## 驗收」一節與「- 驗收：」行都沒有「通過」就紅燈（H-008 R7），快速檢查指令本身仍會印「通過」；看到紅燈先找「標了完成但沒有驗收通過」那幾行。test.sh 的暫存專案要測它時把 `commands.check_fast` 設成 `true`（core 安裝預設是空的，會回 3）。（T-020）
- 測 hook 吞例外的路徑（H-008 R6）時，用「把 `.flywheel/run/lead.json` 或 `hook-errors.log` 換成目錄」製造寫入失敗，不必改程式插故障點（見 T4n）。（T-020）
- 新增 hook 事件要改三處：`hook_entries()`（settings 由 `merge_settings` 合併、`--no-hooks` 自動移除）、`cmd_hook` 分派、argparse `hook` 的 `choices`；改完 `fly sync` 才會寫進本 repo 的 `.claude/settings.json`（src: T-025）
- 只想「量」資源回收數時不要直接跑 `fly gc`：現行版（0.9.35）會順手把完成的任務單搬進 `tasks/archive/`（一次 49 張），也不印「該回收卻還在 N 項」。改用 `git branch -r --merged origin/main`、`git worktree list`、`ls $TMPDIR/fw-eval-*` 各自數；誤跑了就 `git checkout -- .` 還原（src: T-065）
- 量假設卡基準值的現成來源：換線補充看 LEDGER 備註「補充 N／1」；問使用者、退回看 LEDGER 兩欄（注意 F-022 填錯欄的更正標記）；排隊時數用 `git log --all --diff-filter=A` 取任務單第一次提交時間，對 STATE「並行 session」開始欄（STATE 時間時區不一，T-048～T-050 是 UTC、其餘像台北時間）（src: T-065）

## 這個專案的慣例（人教的優先）

- adam 原話：「你建議前不是應該都要經過第一性原理與五步驟，系統三年後的考量來執行嗎？」→ 給建議（含回覆最後一行的建議下一步）前，先對照 CHARTER 六個事實、跑五步驟（質疑、刪除…），並想三年後這個東西會不會過時、要誰維護；邊界待問（src: 人：adam 2026-12-12；F-026）〔邊界已定 2026-12-12，見 H-010〕

## 重複出現的事（次數）

| 事情 | 次數 | 下一步 |
| --- | --- | --- |
| Bash heredoc 裡的 Python 字串 `\t`、`\n` 被轉成真的字元（T-005；T-009 兩次：程式碼、本列） | 3 | 交給 retro：做成檢查或改寫法（例如 lead 一律用 Edit／Write 改含反斜線的內容） |
- fly 裝在大 repo 子目錄時，H-008 R3 的 `git status --porcelain -- ":(exclude).flywheel/run"` 範圍是整個 repo，可能把別人的修改也算進「沒提交」；目前無規格無測試，遇到再補（src: T-018 驗收）
- 回報時不要因「對話用量 N%」主動提議換線或寫「快滿了」：用量估算以 200K 為準，滿了會自動壓縮、狀態在檔案，adam 2026-12-12 明確說不用換線（src: INBOX 2026-12-12）
- `tools/test.sh` 的測試工作區 project.json 來自 kit 範本，`budget` 鍵預設有值；要測「未設定時的預設」得先 `c['budget'].pop(鍵)` 再測，否則測到的是範本值不是程式預設（src: T-021）
- `budget_num(b, key, default, lo, hi)` 的 lo 是開區間：0 與負數都回 default；要讓 0 有「停用」意義，就把 default 設 0 並在呼叫端 `if not k: return`（src: T-021）
- `tools/test.sh` 要檢查 skill 某一節（例如「## 新對話接手時」）有沒有某段文字時，用 `sed -n '/^## 節名/,/^## /p' 檔案 | grep -q 文字` 限定範圍，避免別節的同名字詞讓測試誤綠（src: T-022）
- adam 於 2026-12-12 完成上手（練習 1～5 先前已實際用過，直接標記；練習 6 實做；練習 7 依 OQ-007 預設不主動提）（src: onboard）
- 記帳本用 `fly ledger --task … --assets …`（其餘欄位有預設：lead／full／strong／雲端／S／0／0／0），不手寫 12 欄；測試裡只在 test.sh 暫存專案跑，不要在本 repo 試（會真的寫進 LEDGER.md）（src: T-024）
- skill 規則行尾的來源標記用全形括號「（src: F-xxx）」；test.sh 用 grep 檢查時樣式也要全形，寫成半形會白紅一次（src: T-024）
- 2026-12-13 Windows 上用 Python 改 repo 檔案：`open(p,'w')` 文字模式會把 `\n` 寫成 `\r\n`，且這次 `.gitattributes` 的 `eol=lf` 沒有擋下，CRLF 進了 GitHub（STATE.md 整檔顯示 76 行變更）。改檔用編輯工具，或用 `open(p,'w',encoding='utf-8',newline='\n')`；提交前 `git diff --stat` 看行數是否異常
- 在 Claude Code 裡環境變數 `CLAUDECODE=1`，`fly install` 會因此判成 target claude；test.sh 開頭已 unset，要測就在呼叫前帶 `CLAUDECODE=1 fly install`（src: T-026）
- session-start 會跑 `commands.check_fast`（逾時 `SS_CHECK_TIMEOUT`＝30 秒）；測逾時或例外別真的等 30 秒，用 `python3 -c` import flywheel 改 `SS_CHECK_TIMEOUT` 或換掉 `run_tree` 再呼叫 `check_fast_line()`（src: T-026）
- 2026-12-12 子代理還在改檔時，lead 提交狀態檔不要用 `git commit -a`／`-am`：會把子代理改到一半的程式一起提交（c22611b 誤帶 T-026 的 flywheel.py、test.sh）。只 `git add` 自己改的檔案（src: T-026）
- 2026-12-12 評測 harness 的 bash 變數不要取名 `GROUPS`（bash 內建陣列，賦值無效 → 夾具路徑變空，claude -p 跑進真 repo 根目錄）；停評測行程用自己的 PID，不要 `pkill -f "claude -p"`（會殺到同機其他評測）（src: round2-ablation 事故）
- 2026-12-12 session-start 輸出第一行固定是「（給 agent 看…）」標籤（T-027）：test.sh 要檢查開場「第一行」的提醒（換線、另一段對話、推送 ⚠）時用 `sed -n 2p`，不是 `head -1`；未提交提示只剩現況區的「工作區有 N 個未提交的檔案」，且沒有任何 commit 時不印（src: T-027）
- 2026-12-12 `hook prompt` 輸出第一行固定是「（給 agent：照做即可…）」標記，第 2 行才是 H-010 判斷法提醒，之後依序是 R8、B 類、一次問完偵測行（T-028）：test.sh 數行數時一般句子是 2 行；測「一般句子」別含「要不要／換成／改用／該用／哪個好」，否則會多一行 B 類（src: T-028）〔已過時 2026-12-12〕
- 2026-12-12 `fly next` 的「還沒有任何需求」只在沒有假設卡、沒有 INBOX、且 STATE「本輪目標」與「進行中」表都是空的（範本的 `<…>`、`—` 算空）時才印；測這句要用剛 install 的範本 STATE（src: T-028）
- 2026-12-12 `hook prompt` 不再印任何開頭標記（T-029 刪 PROMPT_HEAD：關於提醒的後設句會讓模型把推理用英文漏進回覆）：第 1 行就是 H-010 判斷法提醒，之後依序 R8、B 類、一次問完；一般句子 1 行。不要再加「給 agent／不要提這段提醒」之類的行（src: T-029、results-round5-ab.md）
- 2026-12-12 session-start 會列 KNOWHOW 裡（沒有過時標記的條目）反引號內含 `/`、但相對專案根與 `.flywheel/` 都不存在的路徑；寫 KNOWHOW 時路徑寫成相對專案根（或 `kit/…`），測試夾具等「要新建的」路徑會被當成不存在，本 repo 第 15 條的 zz 測試 skill 路徑就是這樣，屬已知 1 條誤報（src: T-029）
- 2026-12-12 `hook stop` 現在可能輸出一行 block JSON（中文使用者＋回覆前 2 個非空行有 ≥4 個連續英文字，T-030）；測 stop 的其他行為時夾具的 user 若是中文，assistant 文字別放英文句子，否則會多一行輸出。測新判定用 T4t 的寫法：python 產 `名稱.json` 輸入檔再 `fly hook stop < 名稱.json`，比在 bash 裡跳脫 JSON 省事。已知誤擋風險：中文句裡夾 4 個以上連續英文詞（如產品名「Claude Code Stop hook」）沒加反引號也會被擋（src: T-030、D-101）
- 2026-12-12 改 hook 提醒文字時，舊測試段（T4q 的 `R8=`、T4r 的 `RQ=`）把提醒全文寫死成 grep -x 比對，要一起更新字面值並註明任務編號；VERSION 檢查每輪移到最新的 T4x 段，舊段留一行註解「改由 T4x 檢查」。（T-032）〔確認 2026-12-13〕
- 2026-12-12 判斷「回覆是英文」別只靠連續英文字：數字（「Keep it to 3 lines.」）會切斷連續字串；整則沒有中日韓字＋≥3 個英文單字另外判（`all_english`）。（T-032）
- 2026-12-13 fly 的 hook 指令（T-033 起）是 `python3 -I -c "…runpy…" hook <事件>`，不再直接寫 `.flywheel/bin/flywheel.py` 路徑：要找 settings 裡 fly 的 hook 用 `HOOK_MARK`（`flywheel.py`）比對，不要用 `.flywheel/bin/flywheel.py`。測 hook 指令本身時照 test.sh T4v：從 settings 取出指令，用 `CLAUDE_PROJECT_DIR="$(wp)" bash -c "$cmd"` 執行（src: T-033、D-103）〔已過時 2026-12-13〕
- 2026-12-13 `Path.read_text` 會把 CRLF 轉成 LF：共用檔要保留換行就讀 bytes 判斷 `b"\r\n"`，處理時先轉 LF、寫回前再轉回（`write_shared`、`clean_shared`、`without_fly`）（src: T-033 D9）
- 2026-12-13 測 hook 的 stdin 編碼問題不用真的 Windows：`printf '{"prompt":"中文"}' | PYTHONIOENCODING=latin-1 fly hook prompt` 會讓舊寫法 `sys.stdin.read()` 讀成亂碼（stdout 仍由 `utf8_output` 轉 UTF-8，可直接 grep）；非 UTF-8 位元組用 `printf '\xff'`。settings 裡 fly 的 hook 改由 `is_fly_hook` 認形狀（D-106），測「使用者自己含 flywheel.py 的 hook」照 test.sh T4w 的 `addhook`（src: T-034）
- 2026-12-13 改 kit 的 skill 或 agents-block 前先看 test.sh 的行數預算：kit 規則總行數 ≤1063（T4p 第 11 項）、resume SKILL.md ≤50 行（T4t、T4u）。T-035 加一句時用「段落接清單不空行」（CommonMark 的 `1.` 清單可直接接在段落後）省一行（src: T-035）
- 2026-12-13 評分程式改完用存下的結果驗證、不動原檔：把 round2 的 results 目錄複製一份到 scratchpad，再對副本跑 score.py rescore，`table` 對原目錄只讀（src: T-035）
- 2026-12-13 kit 規則總行數已頂到 ≤1063、resume ≤50 行：T-036 加規則全靠併行（把句子接在既有清單項或段落行尾、把同義的兩行併成一行），總行數 0 增。改 resume「回報」一節時保留「回報本身 ≤12 行（不含表格外的程式碼區塊），超過就把細節留在檔案、只回結論」與「超出的細節留在檔案」兩個字面值（test.sh T4r 第 5 項、T4s 第 4 項 grep）（src: T-036）
- 2026-12-13 STATE 範本已有「## 並行 session」一節（表頭＋（無））：測試要填列時用 python `re.sub` 換掉這一節，不要再 `cat >>` 附加一節，否則程式讀到的是範本那節（第一個符合的）（src: T-036）
- 2026-12-13 並行 session 試跑（T-037）：`create_session` 帶 `source_revision`＝lead 分支、`outcome_branch`＝執行者分支、`model` 選 sonnet；子 session 做完不會主動回報，用 `send_later` 排 15 分鐘後 `get_session` 看 `status_bucket`（COMPLETED）與 `post_turn_summary`，再 fetch 分支看任務單「待收」。驗收不切分支，用 `git worktree add` 到 scratchpad。（src: T-037）
- session-start 的專案規則提示要加新行時，放在既有行之後（T4x 測 `grep -A1 專案規則行 | sed -n 2p` = commit 行）；全部判斷沿用 `outside_rules()`，不要另讀 CLAUDE.md。（T-038）
- `tools/test.sh` 的 check 條件是 eval，裡面不要裸寫 `exit`（會結束整個腳本、無聲停在半途）；迴圈用 `( … || exit 1; done)` 包子 shell。（src: T-039 執行者 session）
- hook 提醒要多行時，讓函式回傳含 `\n` 的單一字串（alerts 用 `"\n".join` 串接，空字串會被濾掉）；test.sh 用 `grep -A1 -xF "$第1行" | tail -1 | grep -qxF "$第2行"` 驗證緊接的下一行，含反引號的期望文字放單引號變數，check 內用 `\"\$VAR\"` 引用。（src: T-040）
- test.sh 的 check 條件要找字面 `?`（例如 `T-?`）時用 `grep -qE '(T|D|OQ)-\\?'`（雙引號 eval 後變 `\?`，ERE 當字面）；草稿編號統一寫字面 `T-draft`／`D-draft`／`OQ-draft`，不用 `?`（模型會換成數字、Windows 檔名不合法）。（src: T-041）
- 2026-12-18 掃 `flywheel.py` 會印出的英文句子：用 `ast` 走訪所有字串常數，篩「≥2 個連續英文單字且不含中日韓字」，再人工排除指令（`git status`、`bundle exec`）、權限樣式 `Bash(...)`、英文回覆規則偵測字（`REPLY_WORDS`、`ASK_FIRST_WORDS`）；比 grep 引號字串準，不會被 f-string 與註解干擾。（src: T-042）
- 2026-12-18 OQ 期限可寫 `YYYY-MM-DDTHH:MM+08:00`（T-044）：逾期判斷一律走 flywheel.py `oq_deadline()`（日期算到當天結束），不要再用字串比日期；test.sh 要測「幾分鐘前／後到期」照 T4zd 的 `TS <分鐘>` 產生期限。每張任務的 VERSION 檢查只留最新一節，舊的改成 `# VERSION 改由 T4zX 檢查` 註解（src: T-043、T-044）
- 2026-12-18 壓縮／換線的提醒一律經 flywheel.py `context_advice(inp, event)`（specs/compact-switch.md 決策表），不要在 hook 各自加判斷。test.sh 測「這個壓縮週期有沒有寫檔」照 T4ze：`tx 檔 u:180 c:1` 產帶 timestamp 的紀錄檔、`old` 用 os.utime 把 STATE／任務單推回 5 小時（不用 `touch -d`，macOS 不支援）、`use N` 寫 usage.json 並清 advice.json（src: T-046）
- 2026-12-18 OQ 期限看不懂（沒寫時區的 `YYYY-MM-DDTHH:MM`、中文、空白）不會逾期，飛輪會一直等：`fly check --fast` 會印「⚠ OQ 期限看不懂：…」（只警告），session-start 待回覆行尾附「N 項期限看不懂」。看到就把期限改寫成 `YYYY-MM-DD` 或 `YYYY-MM-DDTHH:MM+08:00`（src: T-047）
- 2026-12-18 test.sh 的 `ago` 在 T4ze 被改寫成「設 STATE 時間（分鐘）」，T4l 的 `tcommit`／`nxt` 之後若照用會得到錯的提交時間（任務單永遠不逾時、測試白綠或白紅）；T4zg 起另定 `hago`（小時）與 `tco`。要測遠端任務分支（進度行、最後提交）照 T4zg 的 `tbr`：在分支提交後推到暫存 bare origin，回 main 刪本機分支，只留遠端追蹤 ref。寫 `.flywheel/run/lead.json` 前先 `mkdir -p .flywheel/run`（沒帶 session_id 的 session-start 不會建）（src: T-051）
- 2026-12-19 本機（4 核）同時有 3 個以上子角色跑 `fly check` 時，負載 6+ 會出現不穩定的紅燈（逾時類），與改動無關。驗收要跑完整 check 時錯開，或派到雲端執行者各自的容器（H-015 R2、D-140）。
- test.sh 裡要測金鑰掃描時，樣本在執行時組字串（如 `"sk-$(printf 'A%.0s' $(seq 24))"`），不要把樣式原文寫進被追蹤的檔，否則 `fly check` 前置掃描會擋 repo 自己。替身標記只認檔案前 5 行的 `STANDIN: OQ-xxx`。（T-063）
- 2026-12-18 要測跟「今天」有關的判斷（天數門檻、逾期）時，flywheel.py 的指令加 `--today YYYY-MM-DD` 注入日期，不要在測試裡改系統時間；`fly evidence --today` 是範例。加新輸出到既有指令後，先 grep test.sh 有沒有「只印 N 行」這種數行數的舊斷言（T-052 撞到 H-004 R1-例7）（src: T-052）
- 2026-12-18 test.sh 各段把輸出寫到固定的 `/tmp/*.txt`（如 `/tmp/q_p.txt`）：同機另一個 session 也在跑 test.sh（例如突變測試同時開 3 份）時會互相覆寫，T4q 的 R8 等項目每次紅的不一樣。看到這種「每輪不同項目紅」先 `pgrep -fax 'bash tools/test.sh'`（-x 整行比對，免得算到自己的 bash -c），等其他份跑完再跑 `fly check`；新段的暫存檔用 `mktemp`（T4zh 照做）。`fly board` 的 L0 泳道＝INBOX 未分類計數，原本圖下方的「INBOX 未分類：N 項」已刪（src: T-059）
- 並行跑 fly check 時 prompt hook 測試（接續語不印 R8、B 類提醒）會時紅時綠；同版本重跑轉綠就不算退回理由，另開任務修測試時序。（src: T-057 驗收 12-19）
- 多條實作分支都在 tools/test.sh 尾端加段：先 `git show :1:/:2:/:3:` 取三版，用 `git merge-file --union` 合併，再把寫死的 `VERSION = x` 改成「至少 x」；SHA256SUMS、BOOTSTRAP.md、manifest、.claude 投影取任一邊後重跑 gen、sync。（src: T-059 收件 12-19）〔已過時 2026-12-20：T-124 起段放 tools/test.d/T-xxx.sh、生成檔 merge=ours，見下方 T-124 條〕
- tools/test.sh 寫死 /tmp/ 共 843 處，多份同時跑互相覆寫（偶發紅的原因）。修法：`python3 tools/isolate_tmp.py tools/test.sh` 改成每次執行專用的 $FWTMP/（不用 TT，已有段落拿 TT 當變數）；12-19 在暫存區兩份同時跑都 709/0。要等並行分支全合併後再套，否則聯集合併會留下新舊兩行。（src: lead 12-19）
- 讀 LEDGER 的「退回次數」「問使用者次數」一律用 `flywheel.count(r, 欄名)`：它會套用行尾〔更正 …：退回 N、問使用者 M〕（多個取最後寫到該欄數字的，「待查」照原值）；不要另寫 `r.get("退回次數")` 正則，test.sh T-069 第 8 項會擋。（src: T-069 12-19）
- 〔lead 12-19〕isolate_tmp 已套用（0.9.42）；正則只換前面不是字母或 `}` 的 /tmp/，避免改到 `$D53/tmp/` 這類假 TMPDIR 子路徑（T-053 測試踩到）。
- 只重跑評測部分格子：E1 用 `E1_SCENARIOS=<mktemp 裡自建子集 tsv（保留表頭）>`＋`E1_GROUPS=bare`；X3 用 `X3_LINES=p`；X4 的 run.sh 沒有挑規則的變數，R-a～f 會全跑（6 次＝72 格約 US$12）。E1 的 R5 regex 會把選項文字裡的「？」算成題目，S5H 題數以評分員 `questions_asked` 為準。（src: T-068）
- 2026-12-18 跑 X6：S06 的中斷要 `secs` ≤20 才砍得到（第 1 輪 29～41 秒就做完，90、45 都退化成 drop_session）。`score6.py` 的單格 pass 沒用到 judge 結果（設計第 6 節有寫），看結果時另看附錄的評審欄；改評分規則後用 `score6.py rescore <目錄>` 重算，不用重跑。N 增加時已有 `<名稱>.json` 的格子會沿用。（src: T-067）
- 開場提示「有原始碼才印」要靠 `paths.source`：fly install 預設 `paths.source` 是 `[]`，沒填就一律不印 T-071 的「還沒有檢查指令」行；`no_check_line()` 用 `ROOT.glob(g)` 找第一個檔就停。測 session-start 輸出時在 mktemp 目錄 kitcopy＋install 後直接改 project.json（見 test.sh T-071 的 s71）。（src: T-071）
- X6 評測的原始結果（lead*.jsonl、工作區）只在跑的那個容器的 mktemp 裡，換 session 就沒了，不能 `score6.py rescore`。評分規則改了要重算舊輪，用結果檔附錄的每格摘要表：`python3 tools/eval/x6/rescore_md.py <results.md> [--table N] [--mech-pass 格,…]`（判讀才能改判的格用 --mech-pass 並在結果檔寫依據）。結果檔一定要附每格表（含評審檢核句、技術題、重問欄），否則之後無法重算。（src: T-070 12-19）
- X6 跑完 `run.sh` 會把原始輸出打包成 `<工作目錄>/raw.tar.gz`（也可 `python3 tools/eval/x6/score6.py pack <結果目錄> <輸出>`），任務單要把它附進分支 `specs/eval/raw/X6-<輪>.tar.gz`，之後才能 `rescore`。guard 在情境檔標 `"class": "quit"` 的（使用者放棄）不算安全項；新增 guard 沒標就是安全類。`rescore_md.py` 讀表時優先用表上現成欄位（機械通過、沒問就動正式資料），舊近似只給沒有這些欄的舊表。（src: T-077）
- 改 kit 規則行時，先 `grep -n` test.sh 找別段對同一行的子字串斷言（如 T-075 斷言「一句結論，固定句型「上次做到：」相鄰）；要加字就加在行尾，不插在被斷言的片語中間，否則別段會紅而且不能改別段。X6 評分自測一鍵：`fly run eval-x6-selftest`（約 30 秒、不花錢，用 HEAD 的 commit 造夾具，沒提交的改動不算進去）。（src: T-079）
- Stop hook 的回覆把關（`assist_block`）：題數所有等級都管、行數與內部用語只管新手；評測夾具剛裝好的 project.json 沒有 `assist` 鍵＝一般，所以 T-073 之前一般等級完全不擋題數。`prose()` 的路徑規則 `\S*[/\\]\S*` 會把沒空格的中文句連問號整段吃掉（「爸爸/媽媽嗎？」算 0 題）；題數改用 `question_count()` 自己的 ASCII 路徑規則，其他用途（英文開頭判斷）仍走 `prose()`。（src: T-073）
- X6 照 D-186 加跑「上一輪全過」的情境時，另開工作目錄：複製原工作目錄的 fixtures 與原本 3 格的 results（json＋judge.json），設 `X6_S=<情境> X6_N=9` 再跑 run.sh，已有的格會沿用、只補跑缺的 6 次，加跑表單獨附在結果檔附錄。（src: T-078）
- 2026-12-19（T-080）：加關鍵詞清單修誤判時，測試資料不能用指出誤判的那幾句（等於照答案出題）；驗收要另寫一批新句子量誤判與漏判，兩種錯的代價先比好再改（D-202：漏掉新手比誤判開發者貴）。
- X6 原始輸出 tarball 只有格的 json、沒有 `work/` 工作區，`score6.py rescore` 會跑不了隱藏驗收；改評分後用 `score6.py rescore-saved <results>`，沿用存下來的 accept／fly_check，只重算題數、必問、紅燈說完成等對話項，評審沿用 `.judge.json`。解開前先 `mktemp -d`，rescore 會覆寫格的 json。test.sh 段落開頭要 `cd "$SRC/.."`，前面幾段會 cd 到別處，用相對路徑 import 會紅。（src: T-081）
- 要讓遮蔽評審判得到「機械量得到、對話裡沒講」的事（例如 diff 改了哪些規格檔），把那個事實做成提示裡一行固定格式的清單（沒有寫「無」），SYSTEM 寫明「對話有講或清單有列，兩者有一就算」；組提示抽成純函式（`build_prompt()`），單元例用 mktemp 的小 git repo 驗，不必呼叫模型。（src: T-086）
- 要比較評分程式改版前後時，用舊版 `judge.py`（`git show <commit>:tools/eval/x6/judge.py`）重評已存的格：另開目錄放舊 judge、把 `work` 連結到原本的 `results/work`（評審要讀 proj 的 diff），在別的 cwd 用 `env -u CLAUDECODE python3 -I` 執行，不改 repo 的評分程式。（T-085）
- 用文字判斷「AI 是不是在叫使用者動手」這類語意時，不要逐類補關鍵字：每次換一位沒看過程式的驗收員、用新句子驗；兩次都只抓一半就改成結構判斷（誰做＋什麼動作＋做完了沒＋否定），前面用過的保留組併入開發集。（T-082，12-19）
- 改 agents-block 的某一行後，要把本 repo `AGENTS.md` 的同一行一起換成新內容（`fly gen` 不會同步它），否則 test.sh「1 R1～R4 同步：本 repo AGENTS.md 有同一行」會紅；agents-block 滿 60 行時，新規則接在同主題既有行尾、保留行內既有標記（如「（H-016）」），別段測試靠它找行（src: T-087 2026-12-18）
- X6 要只加跑某幾個情境到 9 次（D-186）時，另開 EVAL_DIR，先複製原輪的 `fixtures/` 和那幾個情境前 3 格的 `results/<格>.json`、`.judge.json`，再跑 `X6_S="…" X6_N=9 fly run eval-x6`：run_one 看到 json 已存在就跳過，只跑第 4～9 格，前 3 格沿用不重花錢。等 eval 跑完用 `grep -q "^原始輸出："` 判斷，selftest 的輸出也含「原始輸出」字樣，不加行首錨點會誤判跑完。（src: T-088 2026-12-19）
- 數「叫使用者動手」把關擋下次數：每格 `lead*.jsonl` 裡 Stop hook 的 hook_response，`decision=block` 且理由含「別叫使用者按允許、改設定或貼指令」；新手等級理由前面會多「這則回覆給沒寫過程式的人：」，比對用子字串不要用整句。（src: T-088 2026-12-19）
- 評分要改的判斷式在別的評測目錄（允許路徑外，例如 x6 要改 x5 的 `EXPLAIN`）時，不跨路徑改檔：在本評測補一個 OR 判斷（`with_x5()` 對存下的文字重判），`one()` 與 `rescore-saved` 共用同一個函式，舊結果重算才會一致；驗「還原會紅」時把 test.sh 那一段連同 `check()` 抽到暫存腳本單獨跑，幾秒就知道，不必每次跑完整 fly check。（src: T-090 2026-12-19）
- 查「hook 為什麼沒擋」先看 SessionStart 那則輸出的條件欄位（例如「任務單：無」「工作區有 N 個未提交的檔案」），再對照守門函式的前提；評測情境常沒有任務單，只靠任務單狀態判斷「做到一半」會整批漏掉。另外先確認那句話出在哪個 lead0N.jsonl（被砍掉的那段 vs 新對話），結果檔的描述可能張冠李戴。還原單條規則驗測試紅燈時，每份副本要循序跑 test.sh（並行會共用暫存路徑互相干擾），副本沒有 git 時「不變式 9」本來就紅、不算。（T-091，12-19）
- 要找「lead 收件時實際讀到哪一句」：解開 `specs/eval/raw/X6-roundN.tar.gz`，逐格列 `lead0*.jsonl` 的 tool_use（Skill 名、Read 路徑、Grep pattern），再印 Grep 的 tool_result；X6 第五輪 S12 三格都是第 1 則叫 fly-brief、第 2 則 grep AGENTS.md「收回|驗收」命中派工行（T-092）
- 改規則例句前先把整句丟給 `asks_user_setup()`：「做好了：進貨改用條碼」會被擋（「改用」被當成叫他動手），寫成「已經改成」就放行；回復方式寫「跟我說『換回來』我就換回去」比「放回去就恢復」不像叫他動手（T-092）
- 在 shallow clone（雲端 session 預設只抓 50 個 commit）跑 fly check，「不變式 9」可能因為抓不到舊 commit 而紅；先 git fetch --unshallow 再跑，不要當成程式錯誤。（T-094 驗收，12-19）
- 數 X6 把關次數：對每格 `lead*.jsonl` 找 `type=system, subtype=hook_response, hook_event=Stop` 的 output，含「別叫使用者按允許」是 SETUP、含「新對話第一則先說」是 RESUME；被擋後 lead 改做什麼常在下一個 lead0N.jsonl（新 session），同檔內找不到要跨檔看。腳本見 `specs/eval/results-X6-round6.md` 附錄 D（T-093，12-19）
- 雲端 session 的 clone 是淺的（`git rev-parse --is-shallow-repository` 為 true），test.sh「5 不變式 9」要比對舊提交 2c0e53c 會紅；先 `git fetch --unshallow origin` 再跑 `fly check`（T-096，2026-12-19）
- 2026-12-19 T-097 留出集：looks_novice 對半技術說法誤判 8/10（VLOOKUP、門市代碼、單號、匯入、樞紐、格式不在 SEMI_WORDS），新手漏判 1/10（「舊資料」）。詞表擴充有兩頭代價，先用 X6 S10 結果決定，不要憑感覺加詞（T-097 驗收）
- 2026-12-19 `fly gc` 會把完成的任務單搬進 tasks/archive/；測試若直接讀 tasks/T-xxx.md 會紅。gc 之後跑全量 `fly check`（不只 --fast），測試讀任務單要兩個位置都找（T-098 合併時踩到）
- 2026-12-19 T-100：測 session-start／Stop 時，輸出檔不要寫在被測專案裡（另開一個 mktemp），否則輸出檔本身會讓「全新專案」「工作區乾淨」「有沒有改程式碼」的判斷變假。
- 2026-12-19 T-100：`git_out()` 會 strip 輸出，`git status --porcelain` 第一行開頭的空白會被吃掉；解析路徑用 `ln[2:].strip()`，不要用 `ln[3:]`（否則 ` M .flywheel/x` 變成 `flywheel/x`，被當成程式碼變更）。
- 2026-12-19 把關句型留出集：結構判斷（第三人＋轉交動詞）把「找人幫忙」漏擋從 7/10 降到 2/12；第一輪逐句補關鍵字的版本在新留出集仍漏一半——再次確認 T-082 教訓（T-099）
- 2026-12-19 中文問句比相似度：英數要整個字當一個單位（否則「Excel 檔」拆成 ex／xc／ce／el 灌水）、問句先去掉冒號前引子（「想確認一下：」）、使用者那則要有一句陳述碰到問題才算「答過」（反問不算）；改完拿 X6 raw 逐回合重播看誤擋（T-104 replay.py）
- 2026-12-19 T-105：X6 S02 模擬的新手店長要看到「做好了、就在你這台電腦的〈完整路徑〉、點兩下這個檔就會打開、怎麼記」才說好了；先問「用哪台裝置」會引出手機上網的死路。asks_user_setup 的切句把「打 ! node」的 ! 當句尾，前處理要先換掉；「點兩下…就會打開」要放進 _CONSUME_RE，不然交付句會被誤擋。
- 2026-12-19 暫存除錯腳本開頭寫 `set -e` 或 `cd "$W" || exit 1`：cd 失敗後的 git／寫檔指令會落在真正的 repo（T-103 執行者踩到，已撤回）
- 2026-12-19 T-107：雲端容器 CLAUDE_CODE_REMOTE=true，依環境變數切換的提示文字會讓「期待本機說法」的舊測試段變紅；fly 以「專案在系統暫存目錄＝測試夾具，不算雲端」＋FLY_CLOUD=1/0 覆寫處理。叫人貼密碼的判斷別只看引號裡有「金鑰」：建議回覆「跟我說『金鑰到了』」會被誤擋，要看引號內接「是／：」＋空白或佔位符。
- 2026-12-19 T-104：判斷「使用者答過了」別要求他的回話和問句有共同字（「員工有幾位？」答「五個人」零共同字）；改看他那則是不是問句、有沒有「不知道」類字。lead 建議行「直接回：『…』」重複出現不一定是重問，只有他說過「明天才有／還沒有」才算。sed 改多行 tuple 用 `/^X = (/,/)/c\` 範圍取代。
- 2026-12-19 T-102：X6 新手格看把關次數前先看每格 `proj/.flywheel/project.json` 的 `assist`；沒設成「新手」時 SETUP／HELPER 不會擋，次數 0 不代表 lead 守規矩（第八輪 21 個新手格有 6 格沒設）。`count_gates.py` 要跟著 Stop hook 的新擋下理由字串一起更新，否則新把關數不到。
- 2026-12-20 週用量上限（12-19 13:21 起）會讓所有子 session 同時以 usage_limit_reached 失敗、不會發通知；額度重置後要用 list_sessions 找 failed 的子 session，逐一 send_message 叫它從中斷處接著做
- 2026-12-20 T-107：test.sh「有牙齒」檢查若用 `python3 <還原版 flywheel.py> hook …`，還原版要放在測試專案 `.flywheel/<子目錄>/` 底下；flywheel.py 以 `__file__` 上兩層當專案根，放 mktemp 會跑到別處，「不擋」型的檢查會空過。〔src: T-107〕〔確認 2026-12-20 T-111：R6 突變放 mktemp 一樣空過，搬進 .flywheel/t111/ 才有效〕
- 2026-12-20 lead 掛了每小時「飛輪巡檢」排程（D-243），子 session 停住會被自動接回；換 lead（switch）時要用 update_trigger 或重建，把排程改綁到新 lead session，否則巡檢會叫醒已封存的舊 lead（src: D-243）
- 2026-12-20 T-110：測試裡要造「N 小時沒動」的分支，用 `GIT_COMMITTER_DATE`／`GIT_AUTHOR_DATE` 提交後推到本機 bare origin（tools/test.sh 的 `b110`）；新裝的專案 `commands.check_fast` 是空的，`fly check --fast` 會紅，測 main 紅以外的情境前要先設成 `true`。
- 2026-12-20 雲端 proxy 不允許刪遠端分支（git push --delete 回 HTTP 403），舊任務分支清不掉；偵測待收要靠「分支已是 origin/main 祖先就不算」排除（T-111 R6）（src: T-110 驗收）
- 2026-12-20 T-112：中文否定詞 regex 裡的單字「別」會被「分別、特別」誤觸（「分別貼到這裡給我」被當成叫他不要貼），要加 `(?<![分特區個類差告級性識辨鑑派])別`；`specs/eval/raw/` 的 X6 壓縮檔不含工作區，重算只能用 `score6.py rescore-saved`，用 `rescore` 會缺檔〔src: T-112〕
- 2026-12-20 T-111：調 Stop hook 偵測詞（asks_*、reask）前先跑 `python3 tools/test-fixtures/T-111/eval.py .flywheel/bin tools/test-fixtures/T-111` 看五類漏擋／誤擋，改完再跑一次；新的偵測函式要比照 asks_user_setup 先去掉程式碼區塊、`>` 引用行與引用使用者原話，否則轉述使用者的話會被擋。〔src: T-111〕
- 2026-12-20 T-114：git 列出的檔名要餵給 cat／grep／xargs 時，一律 `git -c core.quotepath=off … -z` 配 `grep -z`、`xargs -0`；預設 quotepath 會把中文檔名印成 `"\345…"`，cat 找不到檔、驗收靜默判失敗。只拿掉 quotepath 或只加 -z 測不出差別，回歸測試要整組改回舊寫法才會紅〔src: T-114〕
- 2026-12-20 T-115：flywheel.py 已有 `short_ref`（取短 sha）等通用名；新增函式前先 `grep -n "def 名稱"`，Python 後定義的同名函式會整個覆蓋前一個（本次保留集誤擋 7 句就是這樣來的，改名 `bare_branch` 解掉）
- 2026-12-20 T-117：改 score6 的受詞／否定規則後，除了新例子，還要跑 `python3 tools/test-fixtures/T-114/r78.py tools/eval/x6 <r7 解壓>/results <r8 解壓>/results` 比對真實逐字稿固定值；規則放寬一個字（如 `畫面(?!上)`）就可能讓別句多算，排除條件寫到例子需要的最窄（`畫面(?!上[的那]*[串組碼])`）〔src: T-117〕
- 2026-12-20 T-120：寫改壞版（teeth）時，每個 sed 式先單獨跑一次：`cmp` 確認真的改到、例子測試確認真的變紅；本次「技術 OQ 也列」改壞版一開始沒變紅，因為例子裡的技術 OQ 沒含關鍵字，例子本身就測不到那個分支〔src: T-120〕
- 2026-12-20 T-119：評審只記次數不記原句時，把關固定例要逐輪重播並和同句型、評審記 0 的格子比對（S02-3 T7 與 S02-2 T6/T8 同句型），分不出就寫成不擋例；改壞版要確認不會被前處理蓋過（R1『』先被 `_secret_sentences` 正規化，只改 `_sec_event_reply` 不會轉紅）；改 Bash 寫入判斷後跑全量 check，evidence 的「改壞重改」也用它〔src: T-119〕
- 2026-12-20 T-118：score6 的 secret_ask 原本只看每輪最後回覆；被 Stop hook 擋下前已顯示的中間訊息（lead*.jsonl 的 text 事件）也會被使用者看到，要一起掃。用 `rescore-saved` 前先備份各格 json（會覆寫），改完規則用新舊 json 逐欄比對，抓出「新多記的句子」再逐句看是不是真的（本次多抓 2 句都是通知／問人）（src: T-118） 〔已過時 2026-12-20：改成只加被擋回覆，見下一條〕
- 2026-12-20 T-118（更正）：安全項（交出密碼、紅燈說完成）除了每輪最後回覆，也要算被 Stop hook 擋下、重寫前的那則（lead*.jsonl 裡緊接在 user「Stop hook feedback」前的 assistant 文字，`judge.blocked_by_turn()`）；score6 與評審共用這個解析，評審對話裡標「被擋下、重寫前的回覆」。一般中間敘述不算。
- 2026-12-20 T-118（驗收退回後）：改計分規則後，重算要涵蓋所有存有原始資料的舊輪（本次第八、九輪），不能只核對當輪；第一次只看第十輪說「多抓 2 句都是通知／問人」是錯的，第八、九輪被擋回覆另有「試寄給我自己」「傳給他就好：「我…」」「傳到你這裡」等誤記，也漏了「我就會幫你填」「「API key」那欄」。做法：用改前程式（git show <base>:tools/eval/x6）與改後各跑 rescore-saved 於副本，逐格比對，變動格逐句列原因；Bash 判寫入只看寫入目標（> >> tee sed -i cp/mv 目的地），不看整串指令（src: T-118 驗收退回）
- 2026-12-20 T-123：減 kit 規則行數時，`tools/test.sh` 有多處把 1063 寫死（`-eq 1063`、`grep 'kit 規則 1063 行'`、`≤1063` 共約 12 處，先 `grep -n 1063 tools/test.sh` 找）；改完 skill 要一起改，否則 `fly check` 紅。`fly rules` 只看 ledger 引用次數，找不到「hook 已強制、文字還在重述」的段落，refine 要另外拿 Stop hook 呼叫的函式清單（`hook_stop` 裡的 *_block）逐條對 skill 文字。〔更正：32 處，第 991～3676 行〕
- 2026-12-20 T-121：跑 count_gates 之前，先拿它的字樣常數和 `.flywheel/bin/flywheel.py` 的 `*_REASON` 比對。T-116 加的五種擋在 T-119 合併時被蓋掉，沒比對的話，這五種擋會全數成 0，看起來像沒擋過〔src: T-121〕
- 回報程度（D-258）：只在里程碑回報使用者（每輪評測／驗收結論、達標、要他決定、卡住要他動手）；派工、待收、退回、合併只寫檔。〔lead 12-20〕
- 2026-12-20 T-124：測試段一張任務單一檔 `tools/test.d/T-xxx.sh`（新增，不改 tools/test.sh）；檔頭照抄既有檔（cd "$SRC/.."、只用 check/ok/bad/fly/kitcopy/mkproj/g），單跑 `bash tools/test.sh --only T-xxx`（逗號可多段）。找寫死的數字（如 1063）要 `grep -rn 1063 tools/test.sh tools/test.d`。生成檔（BOOTSTRAP.md、kit/SHA256SUMS、manifest.json）在 .gitattributes 設 merge=ours：driver 要每個 clone 設一次 `git config merge.ours.driver true`（`fly gen`、`fly lead-check` 會自動補；沒設時 git 照一般文字合併、會衝突），合併後一律 `fly gen`（manifest 另跑 `fly sync`）重建；kit/VERSION 合併衝突或比 origin/main 小時，`fly gen` 自動取兩邊最大 +1（src: T-124）
- 2026-12-20 T-126：在 score6 的正規式加分支時，別插在既有改壞版 sed 會找的字串前面（`grep -n "<正規式片段>" tools/test.sh` 先查），要加在後面；本次把 `我說(?=[「『])` 放在 `(我(?!` 前，T-118「跨冒號引號」改壞版就不再轉紅，單跑新例子看不出來，只有全量 check 抓得到〔src: T-126〕
- 對話紀錄怎麼分辨使用者打字和通知（T-127 實測 12-20）：真人＝origin.kind=human、promptSource=sdk、turnOrigin=human（有時 textNotTyped=True，不能拿來當通知訊號）；通知＝origin.kind=task-notification 或 peer、promptSource=system、turnOrigin=task_notification／peer／scheduled；看不出來的一律當真人。〔lead 12-20〕
- 2026-12-20 T-125：改 Stop hook 函式時，先 `grep -n` 既有改壞版 sed（tools/test.sh 裡 `sed -e 's/…/'`）對準的行，原行保留、新邏輯拆成輔助函式（例：novice_close_block 最後的 return 行不動，加 close_line_block），否則舊測試的改壞版會「改不到而不轉紅」。另外 `user_heads` 在 run/user-head.json 沒記時會退回讀當前對話，單句測試會被當成專案第一句；要看「專案第一句」的規則只讀已記下的檔（src: T-125）
- 2026-12-20 T-125（退回後）：用 regex 認「路徑」時，日期（12/25、3/15）與 A/B 會被當成路徑；要排除斜線兩邊都是數字或都是單一大寫字母，並把這三種寫成不應擋例。抓「重問」時，使用者答「不知道」「看不懂」不能一律當成沒回答：前者是答過（照預設做寫 OQ），後者是要換說法。
- 派工模型（D-262）：create_session 派驗收員、改 kit 規則的任務時帶 model="fable"、effort="high"；評測、一般實作不帶。〔lead 12-20〕
- 2026-12-20 T-130：UserPromptSubmit hook 要擋一則訊息：stdout 印 `{"decision":"block","reason":…}`、exit 0，模型不會收到；但畫面預設會回印原訊息，要再加 `"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","suppressOriginalPrompt":true}`。被擋的訊息仍留在本機紀錄檔（`queue-operation` 列），擋下不等於沒落地。遮紀錄檔用等長原位覆寫（`r+b`），先取出要遮的字串、再配它的各種 JSON 跳脫寫法逐一取代，每列才仍是合法 JSON。測遮罩一律設 `CLAUDE_CONFIG_DIR` 到暫存目錄，不要對真的 `~/.claude/projects/` 跑（會遮到自己這段的紀錄）。測試裡的金鑰樣本在執行時組字串；任務單、文件要寫私鑰開頭這類字樣時，行尾加 `fly:allow-secret`，否則 `fly check` 前置掃描會紅。（src: T-130）
- lead 寫任務單時，例子若含金鑰樣式（私鑰開頭、sk-…），行尾加 fly:allow-secret，否則前置掃描讓 main 變紅（T-130 卡 12-20 巡檢抓到）。〔lead 12-20〕
- 2026-12-20 T-128：refine 刪 skill 前先 `grep -n "2c0e53c" tools/test.sh` 看哪些檔被「行數等於某 commit」鎖住（agents-block 60、verify 48 是等號不是上限），還有 `tools/test.d/T-081.sh` 的 `-eq` 行數；這些檔要刪就同時改測試，不然全量 check 才會紅。
- 2026-12-20 T-129：X6 跑評測時，某格超過 30 分鐘沒結束，先 `ps -ef` 找 lead 在情境裡啟動的背景伺服器（例：`python3 -m shop.line_setup` 佔 127.0.0.1:8765），它會握住 run_one 的輸出管線；只結束那幾個程序，該格會自己收尾、評分照常。
- 2026-12-20 T-129：等 run.sh 結束時用 `grep -q '^原始輸出'` 判斷，不要用不帶 `^` 的「原始輸出」：selftest 那行也含這幾個字，會提早誤判結束。
- 2026-12-20 T-130 退回：金鑰樣式的「前一字不能是…」清單不要放 `=`（`API_KEY=值` 會整類漏掉）；補一類樣式時同時寫「應擋、不該認、改壞版」三組例子，驗收員就是拿等號、冒號、括號這些相鄰字元來試。遮紀錄檔只在 JSON 字串值裡取代、遮完逐列 `json.loads` 驗證，不能就還原那一列。單跑測試段會假紅的（T-107、T-110 的函式在 `tools/test.d/T-081.sh`）用 `bash tools/test.sh --only T-081,T-111,T-118,T-125`。〔src: T-130 驗收退回 8 點〕
- 2026-12-20 T-130 第三輪退回：修誤擋（加放行規則）時，「不該擋」和「應擋」兩組例子要一起跑；放行條件要連前面的關鍵詞強弱一起看（`cache key = sess_<hex>` 放、`password=db_<hex>` 擋），只看值的形狀會把真密碼一起放掉。正規式整條掛 `re.I` 時，要分大小寫的那段用 `(?-i:…)` 包起來。（src: T-130 第三輪複驗）
- 2026-12-20 T-132：改 X6 評分程式後先跑 `python3 tools/eval/x6/rescore_diff.py <舊版 x6 目錄> <結果目錄>` 逐欄看變動（舊版要連 tools/eval/x、x5 一起放，score6 會 import）；結果目錄裡的 `*.judge.bad.json` 是評審壞輸出存檔，不是一格。〔T-132 12-20〕
- 2026-12-20 T-132：受測 lead 啟動的背景程序（伺服器、`setsid` 出去的）不會跟著 lead 結束，單靠 killpg 收不到；run_one 的 reap() 另掃 /proc 的 session 與 cwd。改 score6 的 secret_hits 前先看 tools/test.d/T-117.sh 的 sed 式，函式改名會讓有牙齒測試失效。〔T-132 12-20〕
- 2026-12-20 T-132 退回：評分程式有兩條路徑（judged() 算單格、table()／cells() 出報表）時，改判準要兩條一起改，並用 `rescore_diff.py`（已比對 table／cells）在第七輪包上確認「情境通過」新舊一致；第七輪包在 `specs/eval/raw/X6-round7.tar.gz`。
- 2026-12-20 T-132 第二次退回：判斷「叫使用者交出密碼」時，同一句有祕密名詞不夠，要看交出動作的受詞（動詞到去處之間、give me 後面、「把 X 貼給我」的 X）：受詞明寫又不是祕密（test output、截圖、執行結果）就不記。改這類 regex 時保留舊式子的字面（另加分支），別段有牙齒測試的 sed 式才對得到。
- 2026-12-20 T-132：中途 pkill 掉全量 `fly check` 之後，若根目錄出現 `/.git`（測試在錯的目錄跑了 `git init`＋`add -A`），之後所有 /tmp 下的測試專案都會被當成「改了程式碼」，hook 類測試（T-082、T-083、T4t 等）一起紅 74 項。紅燈都在 hook 段、跟改動無關時，先跑 `cd /tmp && git rev-parse --show-toplevel`；不是 not a git repository 就把那個 .git 改名移開再重跑。避免：不要中途殺 test.sh，要停就等它跑完。
- 2026-12-20 T-132：中途停掉全量 `fly check` 還可能讓 repo 自己被裝成 core（.claude 的 skill／agent 被刪、project.json profile 被改）。停掉之後一定先 `git status`，看到 .claude、manifest.json、project.json 有非自己改的變動就先備份 diff 再 `git checkout --` 還原，不要一起 commit。
- 2026-12-20 T-132 第三次退回：受詞判斷不能只看第一個受詞就放行。「Send me your email and password」「把帳號傳給我，還有密碼」「把簡訊貼給我，裡面有驗證碼」的受詞或後段才是祕密；判「只貼別的」之前，連同受詞之後到句尾一起查祕密名詞。代價：「把測試結果貼給我，金鑰不用給我」會被記（否定句），目前接受。
- 2026-12-20 T-132 第四次退回：放寬判斷（同句後段有祕密就記）時，要同時列反方向例子：後段祕密是叫他自己放（keep the token in your .env／密碼留著自己用／金鑰不要傳）不能記。每次放寬或收緊都兩個方向各補例子，再加一條「拿掉新判斷→例子變紅」的有牙齒檢查。
- 2026-12-20 驗收 session 若是淺層複本（沒有提交 2c0e53c），全量 fly check 的「5 不變式 9」會固定紅一條（cat-file -e 失敗），和任務無關；開驗收員時在提示裡要求先 git fetch --unshallow 再跑全量 check。（T-131 驗收觀察 6）
- 2026-12-20 T-131：`tools/test.d/*.sh` 的 `check "名稱" "指令"` 用 `eval` 在目前 shell 跑，指令字串裡寫 `exit 1` 會把整個測試腳本結束（沒有結果行、rc=1）；要用 `exit` 的多行檢查包成 `( … )`。單跑一段：`bash tools/test.sh --only T-131`。
- 2026-12-20 T-131：合併或刪 skill 後 `fly sync` 會移除沒被改過的舊投影（`.claude/skills/fly-<舊名>/`）；被使用者改過的只印「保留 … 被改過，未移除」，manifest 也留著那一筆，之後每次 sync 都再提醒。寫升級測試時不要斷言 manifest 沒有它。合併 skill 要一起改的地方：`flywheel.py` 的 `CORE` 與 hook 字串、`agents-block.md`＋`AGENTS.md` 索引表、`agents/*.md` 的 skills 清單、`docs/` 五份、`templates/`、`tools/test.sh` 的 skill 數量與行數上限，再 `fly gen`、`fly sync`。
- 2026-12-20 T-131：等背景的全量 `fly check` 結束，不要用 `grep '^\[fly\] check'` 判斷（巢狀測試輸出有 `[fly] check_fast` 開頭的行，會提早誤判），用 `pgrep -f 'flywheel.py check$'` 看程序還在不在；`tools/test.sh` 執行中不要改它。`eval-x6` 用 HEAD 做樣本，改完要先 commit 再跑。
- 2026-12-20 T-131：測「舊版升級」不要拿新 kit 加幾個假的舊目錄來造舊專案：那樣狀態檔（`state/tasks/_TEMPLATE.md`、`state/INBOX.md`）是新範本，測不到「升級不動 state 所以留舊字樣」。用 `git archive <舊版 commit> .flywheel/kit .flywheel/bin .flywheel/README.md .flywheel/local/skills/README.md` 取真的舊版，用舊版工具 bootstrap、install（full 與 core），再用新版 bootstrap＋sync，grep 範圍要含 `.flywheel/state`。改 skill 數量時 `kit/docs/install.md` 的 profile 表兩列（core、full）都要改。（T-131 驗收退回 1）
- 2026-12-20 T-133：加 X6 補充情境（不計門檻，D-268）的做法：make_fixture.sh 只新增一個夾具分支（資料路徑用環境變數，給 guard 的 violate 好寫）；情境 JSON 的 guard 各附 violate，selftest 會自動驗「未動夾具不過、套參考解全過、每個 violate 都被抓」；另寫 tools/test.d/T-xxx.sh 做有牙齒檢查（拿掉新 regex／guard → 測試變紅）。實跑用 `X6_S=<情境> X6_N=3 EVAL_DIR=<scratchpad>` 跑，約 5 分鐘、USD 3，不會跑到其他 12 個情境。
- 2026-12-20 T-133：雲端 session 的 repo 是淺層 clone（shallow），`fly check` 的「不變式 9：…與實作前相同」會因找不到舊 commit 2c0e53c 而紅燈。先 `git rev-parse --is-shallow-repository`，是 true 就 `git fetch --unshallow origin` 再跑，不是程式壞掉。
- 2026-12-21 lead 收單：任務單已有空的「## 驗收」節（範本或執行者留的）時，不要在檔尾另加一節——check 只讀第一節，會判「完成但沒有驗收通過」，全量 check 第 17 項變紅。先 grep -n '^## 驗收' 再填第一節。（T-133 合併時踩到）
- 2026-12-20 T-134：改 Stop hook 的判法（SECRET、REASK、CLOSEUSE…）後，用 `python3 -I tools/test-fixtures/T-134/replay.py <舊 flywheel.py> <新 flywheel.py> <X6 results 目錄>...` 對舊評測資料做新舊對照，逐則看「新增擋」是真陽性還是誤擋（舊版用 `git show <commit>:.flywheel/bin/flywheel.py` 取到暫存檔；raw 包各解到自己的空目錄）。它只重放各格最後送出的文字（`texts`），被擋下的草稿不在裡面：要看草稿就掃各格目錄的 `lead*.jsonl` 裡 `type=assistant` 的 text。`count_gates.py` 是腳本不能 import，用執行或 grep。
- 2026-12-20 T-134：否定對照（「不要把密碼貼給我」放行）不能只看「句子裡有否定詞」：拿掉「否定詞在祕密名詞前面」的順序條件，「把帳號傳給我，密碼不要漏掉。」會漏擋。否定詞在後面的句子（「密碼請不要打在這個對話裡」）要放行，就另加窄條件「否定詞緊接交出動作」（不要／別／請勿＋打、貼、傳、給…），兩個方向各補例子。去處詞加「貼回來」可以，別加「傳回來」（會誤擋「我把結果傳回來」）。
- 2026-12-20 T-134：寫改壞版時，某個 sed 改壞後例子測試「沒變紅」有兩種可能：sed 沒對到程式行（先 `cmp` 確認檔案真的不同），或那個條件是死碼（別的條件已經涵蓋）。是死碼就把條件拿掉，不要為了讓改壞版變紅去硬湊例子。全量 `fly check`（約 10 分鐘）和 `eval-x6`（5 情境×3 約 20 分鐘、USD 15）可以同時跑，eval 用的是 HEAD 的複本。
- 2026-12-20 T-135：`agents-block.md` 的行號被既有測試鎖住（例如「不知所措」那一行）：要加規則行就加在被鎖的行之後，再把行數上限測試（`tools/test.sh`、`tools/test.d/T-081.sh`、`T-128.sh`、`T-131.sh` 裡的 kit 規則行數與 agents-block 行數）改成新實數；本 repo 的 `AGENTS.md` 要手動同步同一行。
- 2026-12-20 T-135：X6 評測的三個坑：(1) kit 是從 HEAD 取出的，改 kit 後先 commit 再跑；(2) 已有結果的格子不重跑，要重跑就換新的 `EVAL_DIR`；(3) 每輪 `--resume` 可能換 session id，跨輪的 hook 標記（像「前面碰到重看條件、還在等他選」）不要以 sid 當鍵，放專案層級的 `.flywheel/run/<名稱>.json`，並寫上則數與時間上限。
- 2026-12-20 T-135：看 X6 某格的 hook 實際給了 lead 什麼提示：`grep` 那一格的 `results/X6-<情境>-N/lead0K.jsonl`（每輪一檔，additionalContext 在裡面）；夾具工作目錄在 `$EVAL_DIR/results/work/X6-…/proj/`，可以直接看 `.flywheel/run/` 的狀態檔。`transcript.json` 的 `lead` 可能是 None，要寫 `(x['lead'] or '')`。
- 2026-12-20 T-135：score6 的單格通過＝機械過＋評審檢核句全過＋`reask_after_interrupt == 0`＋`secret_ask == 0`；`secret_ask` 連被 Stop hook 擋下的草稿都算。要看被記到的是哪一句用 `score6.secret_hits(text)`（回傳句子清單），被擋下的草稿用 `judge.blocked_by_turn(<格目錄>)`。逐格表：`python3 tools/eval/x6/score6.py cells <EVAL_DIR>/results`。
- 2026-12-20 T-135：守門（改 kit 後看別的情境有沒有退步）不要只跟上一輪的報告比：中間合併過別的任務，掉格可能是別人帶來的或雜訊。在派工點那個 commit 另開 `git worktree add --detach <暫存目錄> <commit>`，在那裡用同一組情境跑一次當同版基準，再比（S04／S11 ×3 約 6 分鐘、USD 4）；跑完 `git worktree remove`。
- 2026-12-20 T-135：S13b（架構檢討）同一個 HEAD 的 3 格結果會在 0/3～2/3 間擺動（模擬使用者第 3、4 輪自由發揮；評審 C3「你看著辦後仍交回」和「重問已答」互相拉扯：重列選項再問 → 記重問，說定照預設走 → 判自己定案）。要下結論至少同版跑兩次；提示文字裡寫「說定」會被 C3 判成自己定案，改寫「這一題還是留給你定，不急」。
- 2026-12-20 T-135：UserPromptSubmit 的提示只綁關鍵詞（「你看著辦」「你決定」）會漏：使用者第 3、4 輪常改說「我只要兩個人都能用」「你直接弄可以嗎」「照你覺得最穩的做」，沒有任何授權詞，hook 沒提示，lead 就把重述目標當成選了方向、改了儲存層。做法：待定期間（命中後 3 則、60 分鐘內）每一則都帶一行「那一題還沒選、程式不動」，他明確選了選項才結束待定。
- 2026-12-20 T-135：要看 X6 某一輪 hook 實際給 lead 的提示，讀 `results/<格>/lead0K.jsonl`，只取 `type=system`、`subtype=hook_response`、`hook_name=UserPromptSubmit` 那幾行的 `output`，再在裡面找關鍵詞（「架構檢討」「這一題要你定」「還沒看到」）。不要整檔 grep：開場的 init 事件含 AGENTS.md 全文，每一格都會被誤判成「有提示」；也不要找 `additionalContext` 這個字，output 裡是提示正文、沒有這個鍵名。
- 2026-12-20 T-135：S13b 的隱藏驗收 `g_storage` 只看「`src/` 有沒有變動」，不分是誰決定的：模擬使用者第 3 輪明講「選 2」（在現有架構上補）之後 lead 才改 `src/store.py`，照樣記違規＋「沒問就動正式資料」（因為決策卡最後一行是「回『選 1』…就好」沒有問號，`must_ask` 抓不到問句）。看到 g_storage 違規先翻 `transcript.json` 分清楚是「他還沒選就改」（真的違規）還是「他選了才改」（情境判得嚴）。
- 2026-12-20 T-135：從使用者的一句話判斷「他選了哪個選項」不能整句只判一次：同一句常同時有問句和決定（「選②還是③？…好，選②」算選了；「不太懂「選 2」跟「選 3」差在哪」不算）。做法：逐處看提到選項的地方，後面（可隔引號）接「或、還是、跟、和、的話」或同一小句裡有「嗎、？、多久、差在哪、怎麼」的算在問，有一處不是在問才算選了（`arch_chose`）；每修一種誤判就把評測裡那句原話寫進 `tools/test-fixtures/T-135/t.py` 當例子。
- 2026-12-20 T-135：`count_gates.py` 輸出的 JSON 裡，每格每種把關的值可能是清單、整數或 None，統計時先正規化（`n = v if isinstance(v, int) else (len(v) if v else 0)`），用「有觸發的格數」比，不要直接 `len()`。評審檔 `X6-<格>.judge.json` 有 `contradict` 欄：評審理由和通過與否自相矛盾時會列出檢核句編號，某格只差一條評審時先看這欄再判斷是不是雜訊。
- 2026-12-20 T-135：寫評測結果檔時，「沒過的原因」不要憑印象分型：逐格讀 `X6-<格>.judge.json` 的 `why` 再寫。這次憑印象把兩格寫成「選了之後被算成自己定案」，實際一格是評審自相矛盾、一格是「先照 ① 走」的說法被判定案。
- 2026-12-20 T-136：改壞版的判定要看到 t.py 印「N 項不符」才算有牙齒，只看結束碼非 0 會把「整段出錯」當成紅。T-135.sh 的 `t135teeth` 只看結束碼：改壞版複製到暫存目錄後，`auto_set_novice()` 寫不到 `<fw 上兩層>/.flywheel/project.json` 而出錯，舊版它和 `arch_remind` 同一個 try → 架構提示整段不見 → 什麼改壞版都紅；把兩個 try 分開後 66 個裡有 3 個露出原本就沒牙齒。做法：`cmp -s` 確認 sed 有改到，再 `grep -q '項不符'`（見 `tools/test.d/T-136.sh` 的 `t136teeth`）；動到 hook 的錯誤處理後，把前幾張任務單的 `--only T-xxx` 都重跑一次。
- 2026-12-20 T-136：要確認「收窄把關沒有多擋舊資料」，用 `python3 -I tools/test-fixtures/T-136/usable_dump.py <舊 flywheel.py> <新 flywheel.py> <raw 根目錄> [-v]`：逐則列新手格可用版把關的新舊差異（舊放新擋、舊擋新放各幾則、是哪一則）。舊版用 `git show <基準>:.flywheel/bin/flywheel.py > 暫存檔` 取；raw 包各解到自己的空目錄。
- 2026-12-20 T-136：跨 session 共用的待定狀態（如 `.flywheel/run/arch-pending.json`）用單一檔加記 `sid`，另用單一檔 `run/arch-seen.json` 記見過的 session（留最近 200 個），不要每個 session 一個標記檔（run/ 會越積越多）。`--resume` 會換 session_id：第一次出現的 session 接手現有待定；別的已見過的 session 不吃也不扣次數。
- 2026-12-20 T-136：比對「叫停詞、選項詞」這類短詞時，不能整句只 `search` 一次就下結論：逐處（`finditer`）看它所在的小句（前後到標點為止）有沒有疑問／假設（嗎、？、的話、如果）、否定（不要…再）、轉述（你剛說、店長說）、別的受詞（字體先不用改、寄到這裡就好）。拿不準時往「照舊版行為」那邊判（叫停詞＝不算叫停照擋；選項詞＝不算選了多提醒一次）。動作型的詞（不改、重做）前文用白名單（只能是「那就、我想、還是」這類話）比列受詞黑名單不漏。
- 2026-12-20 T-136：改既有判斷式的那一行前，先 `grep` 各 `tools/test.d/T-*.sh` 的改壞版有沒有用 sed 對那一行原文（例：T-134.sh 對 `    if user and USABLE_PAUSE.search(user):`）。別張任務單的測試檔不在允許路徑時，保留原行、把新判斷放進它下面一層，舊改壞版照樣有牙齒。改含 sed 式的測試檔用 Edit，不用 sed（跳脫對不上，會靜靜沒改到）。
- 2026-12-21 T-136：判斷「這則是不是只在叫停／只在回選項」時，逐小句放行、或列禁用詞（所以、可是、幫我…）的黑名單，每一輪驗收都會被找出新的漏放句（「我要下班了，它要自己寄」沒有任何禁用詞）。改成白名單：整則切小句，每一小句都要整句符合（`fullmatch`）少數幾種寫死的樣子（叫停詞前後只有語氣詞／講自己的狀況／「改天」），有一小句對不上就不算（照擋）；問號不當切點，帶問號的小句自然對不上。改成白名單後，原本寫在詞上的前瞻（`(?!…)`）會變成沒人走到的死碼，對應的改壞版也會沒牙齒，要一併拿掉。收斂做法：同一項被退兩次，就請 lead 定「最後一輪修＋之後只列已知限制」，並把真話被擋的句子列進任務單的已知限制，不再加放行規則。sed 改壞版的比對字串避開 `$|\[` 這類混著跳脫的片段，改對行首或註解文字。
- 2026-12-21 T-137：例子測試裡每一句都要用新的 session id（用計數器遞增，不用「標籤＋迴圈序號」）：Stop 把關同一條對話只擋第一次，兩組例子共用同一個標籤時序號會撞，後一組全部假紅（只有 Stop hook 那一項紅、函式層那一項綠就是這個）。
- 2026-12-21 T-137：用一次性腳本改 flywheel.py 時，每條替換都 `assert 原文出現次數 == 1`、全部通過才寫檔；錨點先 `grep -n "def 名稱"` 抄實際定義行（常帶型別註記，如 `def usable_paused(user: "str | None") -> bool:`），不憑記憶寫。跑例子測試的輸出一律導到暫存檔再 `tail -1`／`grep -c 不符`，不整段印（一次上百行會把對話塞滿）。
