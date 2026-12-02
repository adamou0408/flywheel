# flywheel：開發飛輪

> 類型：參考｜讀者：第一次看到這個 repo 的人｜結論：把 `.flywheel/` 複製到任何專案，執行三個指令就能用；隨時可以卸載還原。

用最少的人類注意力，把對的東西更快做出來，而且每做一次，下一次更省。
一套給人和 AI coding agent 協作用的規則、狀態檔、skill 與 agent 定義。不綁語言，可以裝進任何階段的專案。

## 安裝到你的專案

```bash
# 在你的專案根目錄
cp -r /path/to/flywheel/.flywheel .
python3 .flywheel/bin/flywheel.py install --dry-run   # 先看會動到什麼
python3 .flywheel/bin/flywheel.py install             # 預設裝 core
```

然後開一個新的 agent 對話，說「執行 onboard」。
卸載：`python3 .flywheel/bin/flywheel.py uninstall`（加 `--purge --yes` 連 `.flywheel/` 一起刪）。

只需要 Python 3.8 以上，不需要安裝任何套件。

## 這個 repo 有什麼

| 路徑 | 內容 |
| --- | --- |
| `.flywheel/` | 工具包本體，複製到專案的就是這個目錄 |
| `.flywheel/kit/CHARTER.md` | 原則：目的與六個事實 |
| `.flywheel/kit/docs/` | 上手、安裝、設計、模型、權限、文件格式、多角色實驗 |
| `BOOTSTRAP.md` | 單一文件版，給 agent 照著建立（由 `tools/build.py` 產生） |
| `site/` | 手機可看的圖解：總覽與上手指南 |
| `tools/test.sh` | 安裝與卸載的情境測試 |
| `tools/build.py` | 產生雜湊清單、`BOOTSTRAP.md` 與 zip |

## 先讀哪一份

| 想知道 | 讀 |
| --- | --- |
| 第一次用要做什麼 | `.flywheel/kit/docs/onboarding.md` |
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
