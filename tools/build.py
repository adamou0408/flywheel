"""Build SHA256SUMS, the single-file BOOTSTRAP document and the zip for the fly kit."""
import datetime as dt
import hashlib
import sys
import zipfile
from pathlib import Path

root = Path(sys.argv[1])          # directory that contains .flywheel/
out_md = Path(sys.argv[2])
out_zip = Path(sys.argv[3])
fly = root / ".flywheel"

# Only these ship. The repo dogfoods flywheel, so .flywheel/ also holds its own state,
# project.json, manifest.json and backup/: those must never reach users.
SHIP = ("README.md", "bin/", "kit/", "local/skills/README.md")


def shipped(p: Path) -> bool:
    rel = p.relative_to(fly).as_posix()
    return p.is_file() and "__pycache__" not in p.parts and any(
        rel == s or (s.endswith("/") and rel.startswith(s)) for s in SHIP)


sums = fly / "kit" / "SHA256SUMS"
if sums.exists():
    sums.unlink()
payload = sorted(p for p in fly.rglob("*") if shipped(p))
lines = [f"{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.relative_to(fly).as_posix()}"
         for p in payload if p.name != "flywheel.py"]
sums.write_bytes(("\n".join(lines) + "\n").encode("utf-8"))  # LF on every OS

ORDER = ["README.md", "bin/", "kit/VERSION", "kit/CHARTER.md", "kit/agents-block.md", "kit/docs/",
         "kit/templates/", "kit/agents/", "kit/skills/", "kit/SHA256SUMS", "local/"]


def rank(rel: str):
    for i, p in enumerate(ORDER):
        if rel == p or rel.startswith(p):
            return (i, rel)
    return (len(ORDER), rel)


files = sorted((p.relative_to(fly).as_posix() for p in fly.rglob("*") if shipped(p)), key=rank)
ver = (fly / "kit/VERSION").read_text().strip()
fwpy = hashlib.sha256((fly / "bin/flywheel.py").read_bytes()).hexdigest()
nskills = len(list((fly / "kit/skills").glob("*/SKILL.md")))
LANG = {".md": "markdown", ".json": "json", ".py": "python"}

header = f"""---
title: flywheel 開發飛輪安裝文件（BOOTSTRAP）
version: {ver}
updated: {dt.date.today().isoformat()}
files: {len(files)}
requires: Python 3.8 以上（不需要任何套件）
---

# flywheel 開發飛輪：安裝文件

> 類型：程序｜讀者：要把 flywheel 裝進專案的人或 agent｜結論：把 `.flywheel/` 放進專案，執行三個指令；不論專案在哪個階段、用什麼語言都一樣，隨時可以卸載還原。

這份文件包含 flywheel {ver} 的全部 {len(files)} 個檔案（{nskills} 個 skill、4 個 agent、1 支工具、文件與範本）。內容與一起提供的 zip 相同。

## 三步安裝

```mermaid
flowchart LR
    A[1 放入 .flywheel/] --> B[2 預演<br/>fly install --dry-run]
    B --> C[3 安裝<br/>fly install]
    C --> D[開新的對話<br/>agent 主動帶上手]
    D --> E[確認 project.json]
    C -. 不想要了 .-> U[fly uninstall]
```

`fly <指令>` 代表 `python3 .flywheel/bin/flywheel.py <指令>`（Windows 上可能是 `python`）。

| 步驟 | 做什麼 | 會影響既有檔案嗎 |
| --- | --- | --- |
| 1 | 把 `.flywheel/` 放進專案根目錄：解壓 zip，或請 agent 依本文件建立 | 不會 |
| 2 | `fly install --dry-run`：列出將要新增與修改的項目 | 不會 |
| 3 | `fly install`（預設 profile 為 core） | 只在 `AGENTS.md`、`CLAUDE.md` 加標記區塊，在 `.claude/` 加入帶 `fly-` 前綴的檔案與設定；原檔先備份 |
| 4 | 開一個新的對話，隨便說一句話：agent 會盤點專案、請你確認設定、帶你做七個上手練習 | 只寫 `.flywheel/` |

完整說明見 `.flywheel/kit/docs/install.md`（後裝、profile、升級、卸載）。學這套做法的唯一入口是和 agent 對話，不需要讀教學文件。設計理由見 `.flywheel/kit/docs/design.md`。

## 給執行安裝的 agent

1. 對「檔案內容」一節的每個檔案：在專案根目錄的 `.flywheel/` 底下，依標題中的路徑建立檔案，內容為其下方程式碼區塊的完整內容，一字不改。區塊以四個反引號包住；內容中的三個反引號是內容的一部分。
2. `.flywheel/` 已經存在時：停下來，請使用者決定是升級還是取消。
3. 建立完成後執行 `python3 .flywheel/bin/flywheel.py doctor`。出現「kit 檔案與原版不同或缺少」代表有檔案抄錯，依列出的路徑重新建立。此時「已安裝」顯示 ✗ 是正常的。
4. 核對工具本身：`.flywheel/bin/flywheel.py` 的 SHA-256 應為 `{fwpy}`。
5. 執行 `python3 .flywheel/bin/flywheel.py install --dry-run`，把輸出原樣回報給使用者，等他確認後才執行 `install`。
6. 不要修改 `.flywheel/` 以外的任何檔案；那是 `fly install` 的工作。

## 卸載

| 指令 | 結果 |
| --- | --- |
| `fly uninstall --dry-run` | 只列出，不執行 |
| `fly uninstall` | 還原共用檔案、移除投影與設定；保留 `.flywheel/` 裡的專案知識 |
| `fly uninstall --purge --yes` | 連 `.flywheel/` 一起刪除 |

## 檔案清單

"""

toc = "\n".join(f"- `.flywheel/{f}`" for f in files)
parts = [header, toc, "\n\n---\n\n# 檔案內容\n"]
for f in files:
    p = fly / f
    body = p.read_text(encoding="utf-8").rstrip("\n")
    assert "````" not in body, f
    lang = LANG.get(p.suffix, "text")
    parts.append(f"\n## `.flywheel/{f}`\n\n````{lang}\n{body}\n````\n")
out_md.write_bytes("".join(parts).encode("utf-8"))

out_zip.parent.mkdir(parents=True, exist_ok=True)  # 新 clone 沒有 dist/（.gitignore）
with zipfile.ZipFile(out_zip, "w", zipfile.ZIP_DEFLATED) as z:
    for f in files:
        info = zipfile.ZipInfo(f".flywheel/{f}")
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = (0o755 if f.endswith(".py") else 0o644) << 16
        z.writestr(info, (fly / f).read_bytes())

print(len(files), "files;", nskills, "skills;", out_md.stat().st_size, "bytes md;", out_zip.stat().st_size, "bytes zip")
