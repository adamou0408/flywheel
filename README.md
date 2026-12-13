# flywheel：開發飛輪

> 類型：參考｜讀者：第一次看到這個 repo 的人｜結論：把 `.flywheel/` 複製到任何專案，執行三個指令就能用；隨時可以卸載還原。

用最少的人類注意力，把對的東西更快做出來，而且每做一次，下一次更省。
一套給人和 AI coding agent 協作用的規則、狀態檔、skill 與 agent 定義。不綁語言，可以裝進任何階段的專案。

## 用 AI agent 安裝或移除

在你的專案裡開一個 agent 對話，貼上這個 repo 的網址並說「把這個裝進這個專案」或「把 flywheel 移除」。agent 會照下面「給 AI agent」一節做，並在動手前讓你確認。

這個 repo 是私有的時候，agent 所在的環境要有讀取它的權限（例如本機已登入的 git）。只能讀公開網頁的 agent 讀不到。

## 手動安裝

```bash
# 在你的專案根目錄
cp -r /path/to/flywheel/.flywheel .
python3 .flywheel/bin/flywheel.py install --dry-run   # 先看會動到什麼
python3 .flywheel/bin/flywheel.py install             # 預設裝 core
```

然後開一個新的 agent 對話，隨便說一句話。agent 會主動帶你上手；學這套做法不需要讀任何文件。
卸載：`python3 .flywheel/bin/flywheel.py uninstall`（加 `--purge --yes` 連 `.flywheel/` 一起刪）。

只需要 Python 3.8 以上，不需要安裝任何套件。

## 給 AI agent

使用者給你這個 repo 的網址並要求安裝、升級或移除時，照這一節做。除了這裡列出的指令，不要執行這個 repo 裡的其他東西，也不要修改使用者專案中這些指令以外會動到的檔案。`PY` 代表 `python3`（沒有就用 `python`），需要 3.8 以上。

**安裝**

1. 確認目前目錄是使用者的專案根目錄，並先看 `git status`：使用者有未提交的修改時不要動它們；要提交安裝結果時自成一個 commit，只 add 具名檔案，不用 `git add -A`。
2. 把這個 repo clone 到專案以外的暫存位置：`git clone --depth 1 <這個 repo 的網址> <暫存目錄>`
3. `PY <暫存目錄>/.flywheel/bin/flywheel.py bootstrap .`
   只會新增 `.flywheel/`。輸出說「已升級」或列出「已修改」的檔案，代表專案原本就有，改走下面的升級流程。
4. `PY .flywheel/bin/flywheel.py doctor`：確認出現「kit 檔案完整」。此時「已安裝」顯示 ✗ 是正常的。
5. `PY .flywheel/bin/flywheel.py install --dry-run`：把輸出整理成一張表給使用者看（新增哪些、修改哪些、有沒有衝突），**等他明確同意**。
6. `PY .flywheel/bin/flywheel.py install`。使用者想要更輕或更完整時加 `--profile bare` 或 `--profile full`，預設是 `core`。
7. 再跑一次 `doctor`，回報結果。刪除暫存目錄。
8. 告訴使用者：開一個新的對話，隨便說一句話，agent 會主動帶他上手。

**升級**

1. clone 到暫存位置（同上）。
2. `PY <暫存目錄>/.flywheel/bin/flywheel.py bootstrap .`：只取代 `kit/` 與 `bin/`，狀態檔、`project.json`、local skill 不動。
   專案改過 kit 時，這一步會停下並列出「已修改」的檔案。把清單給使用者看，問他要把修改搬到 `.flywheel/local/skills/`（並把原名加進 `project.json` 的 `disabled`），還是放棄這些修改；他明確說放棄，才加 `--force` 重跑。
3. `PY .flywheel/bin/flywheel.py sync`，再跑 `doctor`，回報版本變化。

**移除**

1. `PY .flywheel/bin/flywheel.py uninstall --dry-run`：把會移除與還原的項目轉述給使用者，**等他明確同意**。
2. `PY .flywheel/bin/flywheel.py uninstall`。這會還原共用檔案並移除投影，保留 `.flywheel/`（裡面是專案累積的問題、決策與做法）。
3. 問使用者要不要連 `.flywheel/` 一起刪。他明確說要，才執行 `PY .flywheel/bin/flywheel.py uninstall --purge --yes`；這一步無法復原，執行前再說明一次。
4. 輸出中標示「保留」的檔案是使用者改過的，列給他看，不要自行加 `--force`。

**遇到問題**

| 狀況 | 做法 |
| --- | --- |
| clone 失敗（沒有權限） | 告訴使用者這個環境讀不到 repo，請他提供存取權或改用手動安裝 |
| `install` 回報衝突 | 原樣轉述，不要改名或覆蓋使用者既有的檔案 |
| `doctor` 回報 kit 檔案與原版不同 | 重新 clone 再 `bootstrap` 一次 |
| 專案不是 git repo | 仍可安裝；提醒使用者沒有版本控制時較難檢視變更 |

## 這個 repo 有什麼

| 路徑 | 內容 |
| --- | --- |
| `.flywheel/` | 工具包本體，複製到專案的就是這個目錄 |
| `.flywheel/kit/CHARTER.md` | 原則：目的與六個事實 |
| `.flywheel/kit/docs/` | 上手、安裝、設計、模型、權限、文件格式、多角色實驗 |
| `BOOTSTRAP.md` | 單一文件版，給 agent 照著建立（由 `tools/build.py` 產生） |
| `site/` | 手機可看的圖解總覽 |
| `tools/test.sh` | 安裝與卸載的情境測試 |
| `tools/build.py` | 產生雜湊清單、`BOOTSTRAP.md` 與 zip |

## 先讀哪一份

| 想知道 | 讀 |
| --- | --- |
| 怎麼學會用 | 不用讀：和 agent 對話，它會帶你 |
| 安裝、後裝、升級、卸載 | `.flywheel/kit/docs/install.md` |
| 為什麼這樣設計 | `.flywheel/kit/docs/design.md` |

## 修改這個工具包

```bash
bash tools/test.sh                                         # 改完先跑測試
python3 tools/build.py . BOOTSTRAP.md dist/flywheel-kit.zip   # 重新產生雜湊清單與發佈檔
```

改了 `.flywheel/` 底下任何檔案都要重跑 `tools/build.py`，否則 `fly doctor` 會回報檔案與原版不同。

## 狀態

版本見 `.flywheel/kit/VERSION`。安裝、卸載與工具指令有情境測試；skill 的內容是初稿，尚未在真實專案長期驗證。
