---
title: flywheel 開發飛輪安裝文件（BOOTSTRAP）
version: 0.9.92
updated: 2026-12-24
files: 48
requires: Python 3.8 以上（不需要任何套件）
---

# flywheel 開發飛輪：安裝文件

> 類型：程序｜讀者：要把 flywheel 裝進專案的人或 agent｜結論：把 `.flywheel/` 放進專案，執行三個指令；不論專案在哪個階段、用什麼語言都一樣，隨時可以卸載還原。

這份文件包含 flywheel 0.9.92 的全部 48 個檔案（15 個 skill、4 個 agent、1 支工具、文件與範本）。內容與一起提供的 zip 相同。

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
4. 核對工具本身：`.flywheel/bin/flywheel.py` 的 SHA-256 應為 `390e494fd0197e74df128eb54e89219e11198782a1fa4227647b4bd2df969dc7`。
5. 執行 `python3 .flywheel/bin/flywheel.py install --dry-run`，把輸出原樣回報給使用者，等他確認後才執行 `install`。
6. 不要修改 `.flywheel/` 以外的任何檔案；那是 `fly install` 的工作。

## 卸載

| 指令 | 結果 |
| --- | --- |
| `fly uninstall --dry-run` | 只列出，不執行 |
| `fly uninstall` | 還原共用檔案、移除投影與設定；保留 `.flywheel/` 裡的專案知識 |
| `fly uninstall --purge --yes` | 連 `.flywheel/` 一起刪除 |

## 檔案清單

- `.flywheel/README.md`
- `.flywheel/bin/flywheel.py`
- `.flywheel/kit/VERSION`
- `.flywheel/kit/CHARTER.md`
- `.flywheel/kit/agents-block.md`
- `.flywheel/kit/docs/design.md`
- `.flywheel/kit/docs/docstyle.md`
- `.flywheel/kit/docs/experiment.md`
- `.flywheel/kit/docs/install.md`
- `.flywheel/kit/docs/models.md`
- `.flywheel/kit/docs/onboarding.md`
- `.flywheel/kit/docs/permissions.md`
- `.flywheel/kit/docs/process-guide.md`
- `.flywheel/kit/templates/DECISIONS.md`
- `.flywheel/kit/templates/GLOSSARY.md`
- `.flywheel/kit/templates/INBOX.md`
- `.flywheel/kit/templates/KNOWHOW.md`
- `.flywheel/kit/templates/LEDGER.md`
- `.flywheel/kit/templates/ONBOARDING.md`
- `.flywheel/kit/templates/OQ.md`
- `.flywheel/kit/templates/RETRO.md`
- `.flywheel/kit/templates/STATE.md`
- `.flywheel/kit/templates/hypotheses/_TEMPLATE.md`
- `.flywheel/kit/templates/project.json`
- `.flywheel/kit/templates/tasks/_TEMPLATE.md`
- `.flywheel/kit/agents/analyst.md`
- `.flywheel/kit/agents/architect.md`
- `.flywheel/kit/agents/implementer.md`
- `.flywheel/kit/agents/verifier.md`
- `.flywheel/kit/skills/adopt/SKILL.md`
- `.flywheel/kit/skills/brief/SKILL.md`
- `.flywheel/kit/skills/build-loop/SKILL.md`
- `.flywheel/kit/skills/change-triage/SKILL.md`
- `.flywheel/kit/skills/change-triage/cases.md`
- `.flywheel/kit/skills/decision-card/SKILL.md`
- `.flywheel/kit/skills/example-mapping/SKILL.md`
- `.flywheel/kit/skills/handoff/SKILL.md`
- `.flywheel/kit/skills/onboard/SKILL.md`
- `.flywheel/kit/skills/onboard/cases.md`
- `.flywheel/kit/skills/oq/SKILL.md`
- `.flywheel/kit/skills/refine/SKILL.md`
- `.flywheel/kit/skills/resume/SKILL.md`
- `.flywheel/kit/skills/retro/SKILL.md`
- `.flywheel/kit/skills/spec-writer/SKILL.md`
- `.flywheel/kit/skills/teach/SKILL.md`
- `.flywheel/kit/skills/verify/SKILL.md`
- `.flywheel/kit/SHA256SUMS`
- `.flywheel/local/skills/README.md`

---

# 檔案內容

## `.flywheel/README.md`

````markdown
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
| 現在專案怎樣 | `fly status`、`fly board`，或問 agent「現在怎樣了」 |
| 怎麼學會用這套東西 | 不用讀文件：開一個新的對話，隨便說一句話，agent 會帶你 |
| 怎麼安裝、卸載 | `kit/docs/install.md` |
| 為什麼這樣設計 | `kit/docs/design.md` |
| 模型怎麼選 | `kit/docs/models.md` |
| 多角色的實驗怎麼做 | `kit/docs/experiment.md` |
| 權限怎麼設 | `kit/docs/permissions.md` |
| 文件怎麼寫 | `kit/docs/docstyle.md` |
| 開發方法的細節 | `kit/docs/process-guide.md` |

## 常用指令

自己執行，或用說的請 agent 代為執行。

```text
fly next                下一步該做什麼、該說什麼
fly status              一頁現況
fly decisions           現行的決定
fly rules               可以刪的規則（候選）
fly board               圖表版現況
fly check [--fast]      執行專案的檢查
fly doctor              檢查安裝
fly sync                重新投影
fly uninstall           移除（保留 .flywheel/）
```
````

## `.flywheel/bin/flywheel.py`

````python
#!/usr/bin/env python3
"""fly：開發飛輪的安裝、卸載、檢查與狀態工具。只用 Python 標準函式庫。

使用者可以自己執行，也可以用說的請 agent 代為執行。

用法：python3 .flywheel/bin/flywheel.py <指令>
  install [--profile bare|core|full] [--target auto|claude|generic] [--dry-run] [--no-hooks] [--no-perms]
  uninstall [--purge --yes] [--force] [--dry-run]
  bootstrap <專案目錄> [--force]  從這份 kit 複製到另一個專案（已存在則升級 kit 與工具，保留狀態；
                  kit 被改過時停下並列出，--force 才覆蓋）
  sync            依目前設定重新投影（改過 kit 或 local skill 之後執行）
  doctor          檢查安裝是否完整
  status          一頁現況
  next            依目前狀態建議下一步
  decisions       只列現行的決定（被取代的不列）
  pending         列出等你回覆的事（open 的業務 OQ）與剩餘時間；要你動手的（本機實測、帳號、裝置）另列一區
  rules [--months N]  列出 N 個月（預設 12）沒再發生的失敗所對應的規則，給 retro 當刪除候選
  evidence [--since 時間] [--transcripts 資料夾]  從這一輪的對話紀錄數出 5 種訊號與位置，給 retro 用
  board           產生 .flywheel/state/BOARD.md（圖表）
  check [--fast]  先掃金鑰樣式與替身標記，再執行 project.json 設定的檢查指令（失敗自動重跑一次，轉綠記為不穩定）
  set <鍵> <值>   改 project.json 的 assist、report、autonomy.<子鍵>、commands.<名稱>（值照 JSON 解析）
  standin         列出替身中的環境類 OQ、標記位置與換真條件（H-017）
  gen | run <名稱>  執行 project.json 的 commands.<名稱>
  gc              把已完成的任務單移到 archive
  patrol [--apply] [--no-main] [--all]  列出飛輪所有停點與建議動作（T-110）；--apply 只把可照預設的逾期 OQ 改 assumed
  hook session-start | post-edit | stop | pre-compact | permission   （由 hook 呼叫）
"""
import argparse
import datetime as dt
import fnmatch
import hashlib
import json
import os
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

BEGIN = "<!-- flywheel:begin（由 fly 管理，請勿手改；移除請執行 fly uninstall） -->"
END = "<!-- flywheel:end -->"
BLOCK_RE = re.compile(r"\n*<!-- flywheel:begin.*?<!-- flywheel:end -->\n?", re.S)
AT_AGENTS = re.compile(r"(?m)^@AGENTS\.md[ \t]*$")  # CLAUDE.md 真的引用了 AGENTS.md（只提到字樣不算，T-033 D7）
HOOK_MARK = "flywheel.py"  # settings 裡指令含這個字樣的 hook／權限是 fly 的（新舊兩種 hook 指令都含）
CORE = ["resume", "handoff", "brief", "oq", "adopt", "onboard"]
STATE_FILES = ["STATE.md", "INBOX.md", "OQ.md", "DECISIONS.md", "RETRO.md", "LEDGER.md", "KNOWHOW.md",
               "tasks/_TEMPLATE.md", "hypotheses/_TEMPLATE.md", "ONBOARDING.md", "GLOSSARY.md"]
PERMS = {
    "allow": ["Bash(python3 .flywheel/bin/flywheel.py *)", "Bash(python .flywheel/bin/flywheel.py *)",
              "Bash(git status *)", "Bash(git status)", "Bash(git diff *)", "Bash(git diff)",
              "Bash(git log *)", "Bash(git branch *)"],  # git 的寫入指令由 onboard 練習 7 決定（D-017）
    "ask": ["Edit(/.flywheel/project.json)", "Bash(git push *)"],
    "deny": ["Read(./.env)", "Read(./.env.*)", "Bash(git push --force *)", "Bash(git reset --hard *)"],
}


def find_root() -> Path:
    here = Path(__file__).resolve()
    return here.parents[2]


ROOT = find_root()
FW = ROOT / ".flywheel"
KIT = FW / "kit"
STATE = FW / "state"
MANIFEST = FW / "manifest.json"
BACKUP = FW / "backup"
RUN = FW / "run"  # hook 的執行期紀錄，不進 git


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def read(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.exists() else ""


def load_json(p: Path, default):
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return default


def project() -> dict:
    return load_json(FW / "project.json", {})


def version() -> str:
    return read(KIT / "VERSION").strip() or "0"


def say(msg: str = ""):
    print(msg)


# ---------------------------------------------------------------- install


class Plan:
    """收集要做的事；dry-run 時只列出，不寫入。"""

    def __init__(self, dry: bool, man: dict):
        self.dry, self.man, self.notes = dry, man, []

    def note(self, kind: str, msg: str):
        self.notes.append(f"  [{kind}] {msg}")

    def backup(self, rel: str, data: bytes):
        dst = BACKUP / rel
        if self.dry or dst.exists():
            return
        dst.parent.mkdir(parents=True, exist_ok=True)
        dst.write_bytes(data)

    def write_owned(self, rel: str, data: bytes):
        """寫入完全由 fly 擁有的檔案。不在 manifest 但內容與 kit 投影相同就認領；不同就跳過（T-033 D6）。"""
        dst = ROOT / rel
        owned = rel in self.man["files"]
        if dst.exists() and not owned and dst.read_bytes() != data:
            self.note("衝突", f"{rel} 已存在、內容與 kit 不同：孤兒，保留未動")
            return
        if dst.exists() and dst.read_bytes() == data:
            self.man["files"][rel] = sha(data)
            return
        self.note("更新" if owned else "新增", rel)
        if not self.dry:
            dst.parent.mkdir(parents=True, exist_ok=True)
            dst.write_bytes(data)
        self.man["files"][rel] = sha(data)

    def write_shared(self, rel: str, new_text: str):
        """修改和專案共用的檔案（AGENTS.md、CLAUDE.md、settings.json）。先備份原檔。"""
        dst = ROOT / rel
        rec = self.man["shared"].get(rel)
        existed = dst.exists()
        cur = dst.read_bytes() if existed else b""
        if rec is None:
            base = without_fly(rel, cur) if existed else b""  # manifest 遺失後重裝：備份前先剝掉上次的 fly 部分（D3）
            created = not base.strip() or base.strip() == b"{}"
            rec = {"created": created, "restore_ok": True, "sha": ""}
            if not created:
                self.backup(rel, base)
        elif rec["sha"] and sha(cur) != rec["sha"]:
            rec["restore_ok"] = False  # 安裝之後使用者改過，卸載時改用精準移除
        if b"\r\n" in cur:  # 保留原本的 CRLF（D9）
            new_text = new_text.replace("\r\n", "\n").replace("\n", "\r\n")
        data = new_text.encode("utf-8")
        if cur != data:
            backed = existed and not rec["created"]
            self.note("建立" if not existed else "修改", f"{rel}（原檔已備份到 .flywheel/backup/）" if backed else rel)
            if not self.dry:
                dst.parent.mkdir(parents=True, exist_ok=True)
                dst.write_bytes(data)
        rec["sha"] = sha(data)
        self.man["shared"][rel] = rec


def inject_block(text: str, block: str) -> str:
    wrapped = f"{BEGIN}\n{block.strip()}\n{END}\n"
    if BEGIN.split("（")[0] in text:
        return BLOCK_RE.sub(lambda m: ("\n\n" if m.start() else "") + wrapped, text, count=1)
    return (text.rstrip("\n") + "\n\n" if text.strip() else "") + wrapped


def strip_block(text: str) -> str:
    out = BLOCK_RE.sub("\n", text)
    return out if out.strip() else ""


GA_BEGIN = "# flywheel:begin（由 fly 管理，請勿手改；移除請執行 fly uninstall）"
GA_END = "# flywheel:end"
GA_RE = re.compile(r"\n*# flywheel:begin.*?# flywheel:end[^\n]*\n?", re.S)
UNION_FILES = ("INBOX", "OQ", "DECISIONS", "KNOWHOW", "LEDGER")  # 只增不改的狀態檔：兩條分支各加一段時合併不衝突（T-039）；STATE、任務單不設


def inject_ga(text: str) -> str:
    body = "\n".join(f".flywheel/state/{n}.md merge=union" for n in UNION_FILES)
    wrapped = f"{GA_BEGIN}\n{body}\n{GA_END}\n"
    if GA_RE.search(text):
        return GA_RE.sub(lambda m: ("\n\n" if m.start() else "") + wrapped, text, count=1)
    return (text.rstrip("\n") + "\n\n" if text.strip() else "") + wrapped


def strip_ga(text: str) -> str:
    out = GA_RE.sub(lambda m: "\n" if m.start() else "", text)
    return out if out.strip() else ""


def without_fly(rel: str, cur: bytes) -> bytes:
    """共用檔去掉 fly 的部分（區塊、含 flywheel.py 的 hook 與權限）；沒有 fly 的部分就原樣回傳。"""
    try:
        text = cur.decode("utf-8")
    except UnicodeDecodeError:
        return cur
    crlf, t = "\r\n" in text, text.replace("\r\n", "\n")
    if rel.endswith("settings.json"):
        cfg, problem = parse_settings(t)
        if problem or HOOK_MARK not in json.dumps([cfg.get("hooks", {}), cfg.get("permissions", {})]):
            return cur
        new = clean_settings(t, {})
        if json.loads(new) == cfg:  # 只有使用者自己含 flywheel.py 字樣的 hook：不動（T-034）
            return cur
    elif rel == ".gitattributes":
        if not GA_RE.search(t):
            return cur
        new = strip_ga(t)
    elif BEGIN.split("（")[0] in t:
        new = strip_block(t)
    else:
        return cur
    return (new.replace("\n", "\r\n") if crlf else new).encode("utf-8")


def parse_settings(text: str) -> tuple:
    """回傳 (設定, 問題)。問題非空時不要動這個檔：不合法 JSON 或形狀不對（T-033 D4、D5）。"""
    try:
        cfg = json.loads(text) if text.strip() else {}
    except ValueError:
        return None, "不是合法的 JSON"
    if not isinstance(cfg, dict):
        return None, "頂層不是物件"
    h = cfg.get("hooks", {})
    if not isinstance(h, dict):
        return None, "hooks 不是物件"
    bad = [ev for ev, gs in h.items() if not isinstance(gs, list)]
    if bad:
        return None, f"hooks.{bad[0]} 不是陣列"
    pm = cfg.get("permissions", {})
    if not isinstance(pm, dict):
        return None, "permissions 不是物件"
    bad = [k for k in ("allow", "ask", "deny") if k in pm and not isinstance(pm[k], list)]
    if bad:
        return None, f"permissions.{bad[0]} 不是陣列"
    return cfg, ""


def json_indent(text: str):
    """沿用原檔的縮排（tab 或空白數），找不到就用 2（D9）。"""
    m = re.search(r"\n([ \t]+)\S", text)
    if not m:
        return 2
    return "\t" if m.group(1).startswith("\t") else len(m.group(1))


def dump_settings(cfg: dict, like: str) -> str:
    return json.dumps(cfg, ensure_ascii=False, indent=json_indent(like)) + "\n"


HOOK_EVENTS = ("session-start", "post-edit", "stop", "pre-compact", "permission", "prompt")


def is_fly_hook(cmd) -> bool:
    """hook 指令是 fly 產生的形狀（T-033 的包裝，或更早的 `…flywheel.py["] hook <事件>`）；
    使用者自己的指令只是含 flywheel.py 字樣（例如 `flywheel.py check --fast`）不算（T-034）。"""
    if not isinstance(cmd, str):
        return False
    ev = "(?:" + "|".join(HOOK_EVENTS) + ")"
    return bool(re.fullmatch(r'\s*\S+ -I -c "' + re.escape(HOOK_RUN) + r'" hook ' + ev + r"\s*", cmd)
                or re.fullmatch(r'.*flywheel\.py"?\s+hook\s+' + ev + r"\s*", cmd, re.S))


def without_fly_hooks(groups: list) -> list:
    """去掉 fly 的 hook；同一組裡使用者的 hook 保留，組裡只剩 fly 的才整組移除。形狀不認得的組原樣保留。"""
    out = []
    for g in groups:
        hs = g.get("hooks") if isinstance(g, dict) else None
        if not isinstance(hs, list):
            out.append(g)
            continue
        kept = [h for h in hs if not (isinstance(h, dict) and is_fly_hook(h.get("command")))]
        if len(kept) == len(hs):
            out.append(g)
        elif kept:
            out.append({**g, "hooks": kept})
    return out


def drop_fly_hooks(cfg: dict):
    hooks = cfg.get("hooks", {})
    for event in list(hooks):
        hooks[event] = without_fly_hooks(hooks[event])
        if not hooks[event]:
            del hooks[event]
    if "hooks" in cfg and not hooks:
        del cfg["hooks"]


def rule_parts(rule) -> tuple:
    m = re.fullmatch(r"\s*(\w+)\((.*)\)\s*", rule) if isinstance(rule, str) else None
    return (m.group(1), re.sub(r":\*$", " *", m.group(2))) if m else (rule, None)


def covers(fly_rule: str, user_rule) -> bool:
    """fly 的 ask／deny 規則會不會蓋掉使用者這條 allow（同工具、使用者的樣式落在 fly 的樣式裡）（D8）。"""
    ft, fp = rule_parts(fly_rule)
    ut, up = rule_parts(user_rule)
    return ft == ut and fp is not None and up is not None and fnmatch.fnmatchcase(up, fp)


def skill_files(src: Path, prefix: str) -> dict:
    """一個 skill 投影到 .claude/skills/<prefix><名稱>/ 的檔案與內容。"""
    out = {}
    for f in sorted(src.rglob("*")):
        if f.is_file():
            data = f.read_bytes()
            if f.name == "SKILL.md":
                data = prefixed(data.decode("utf-8"), prefix, ()).encode("utf-8")
            out[f".claude/skills/{prefix}{src.name}/{f.relative_to(src).as_posix()}"] = data
    return out


def agent_bytes(f: Path, projected: set) -> bytes:
    every = set(skill_names("full", ()))
    return prefixed(f.read_text(encoding="utf-8"), "fly-", projected, every - projected).encode("utf-8")


def detect_target() -> str:
    """有 .claude/、CLAUDE.md，或在 Claude Code 的 shell 裡（CLAUDECODE 有值）就判成 claude（E4）。"""
    if (ROOT / ".claude").exists() or (ROOT / "CLAUDE.md").exists() or os.environ.get("CLAUDECODE"):
        return "claude"
    return "generic"


def disabled_names(cfg: dict) -> set:
    """project.json 的 disabled；`fly-xxx` 視同 kit 原名 `xxx`（T-034，X3 p-2 寫成 fly-handoff）。"""
    raw = cfg.get("disabled") or []
    return {n[4:] if n.startswith("fly-") else n for n in raw if isinstance(n, str)} if isinstance(raw, list) else set()


def skill_names(profile: str, disabled) -> list:
    all_skills = sorted(p.name for p in (KIT / "skills").iterdir() if (p / "SKILL.md").exists())
    chosen = [] if profile == "bare" else CORE if profile == "core" else all_skills
    return [s for s in chosen if s in all_skills and s not in disabled]


def prefixed(text: str, prefix: str, known, drop=()) -> str:
    """把 frontmatter 的 name 與 skills 清單加上前綴，避免和專案既有的同名項目衝突。
    drop 裡的 skill 沒有投影（停用或同名衝突），從清單移除，免得引用到專案自己的同名 skill。"""
    parts = text.split("---", 2)
    if len(parts) < 3:
        return text
    fm = re.sub(r"(?m)^name:[ \t]*(\S+)[ \t]*$", lambda m: f"name: {prefix}{m.group(1)}", parts[1])

    def item(m):
        if m.group(2) in drop:
            return ""
        return f"{m.group(1)}{prefix}{m.group(2)}{m.group(3)}" if m.group(2) in known else m.group(0)

    fm = re.sub(r"(?m)^([ \t]+-[ \t]+)(\S+)[ \t]*(\n|$)", item, fm)
    return "---".join([parts[0], fm, parts[2]])


def py_cmd() -> str:
    return "python3" if shutil.which("python3") else "python"


HOOK_RUN = ("import os,runpy,sys;p=os.path.join(os.environ.get('CLAUDE_PROJECT_DIR','.'),'.flywheel','bin','flywheel.py');"
            "sys.argv[0]=p;os.path.isfile(p) and runpy.run_path(p,run_name='__main__')")


def hook_entries() -> dict:
    """腳本不在（.flywheel 被刪）時 exit 0 且無輸出，不擋使用者（T-033 D1）；不靠 shell 語法，Windows 也能跑。"""
    base = f'{py_cmd()} -I -c "{HOOK_RUN}" hook'
    return {
        "SessionStart": {"hooks": [{"type": "command", "command": f"{base} session-start"}]},
        "PostToolUse": {"matcher": "Edit|Write", "hooks": [{"type": "command", "command": f"{base} post-edit"}]},
        "Stop": {"hooks": [{"type": "command", "command": f"{base} stop"}]},
        "PreCompact": {"hooks": [{"type": "command", "command": f"{base} pre-compact"}]},
        "PermissionRequest": {"hooks": [{"type": "command", "command": f"{base} permission"}]},
        "UserPromptSubmit": {"hooks": [{"type": "command", "command": f"{base} prompt"}]},
    }


def merge_settings(plan: Plan, hooks: bool, perms: bool):
    rel = ".claude/settings.json"
    p = ROOT / rel
    raw = read(p)
    cfg, problem = parse_settings(raw)
    if problem:  # 先驗後寫：形狀不對就整個跳過，其他檔照常（D4、D5）
        plan.note("衝突", f"{rel} {problem}，跳過 hook 與權限設定（檔案未變動）")
        return
    added = plan.man.setdefault("settings_added", {"allow": [], "ask": [], "deny": []})
    if not hooks:  # --no-hooks：移除之前加過的
        drop_fly_hooks(cfg)
    if hooks:
        h = cfg.setdefault("hooks", {})
        for event, entry in hook_entries().items():
            groups = h.setdefault(event, [])
            groups[:] = without_fly_hooks(groups)
            groups.append(entry)
    if not perms:  # --no-perms：移除之前加過的，只動 fly 加的規則
        pm = cfg.get("permissions", {})
        for kind, rules in added.items():
            if kind in pm:
                pm[kind] = [r for r in pm[kind] if r not in rules]
                if not pm[kind]:
                    del pm[kind]
            rules.clear()
        if "permissions" in cfg and not pm:
            del cfg["permissions"]
    if perms:
        pm = cfg.setdefault("permissions", {})
        for kind, rules in PERMS.items():
            lst = pm.setdefault(kind, [])
            for r in rules:
                hits = [u for u in pm.get("allow", []) if u not in added["allow"] and covers(r, u)] if kind != "allow" else []
                if hits:  # 會蓋掉使用者既有的 allow：讓位（D8）
                    plan.note("注意", f"權限衝突：保留你的設定。你允許了 {', '.join(hits)}，fly 的 {kind} 規則 {r} 會蓋掉它，這條不加")
                    if r in added[kind]:
                        added[kind].remove(r)
                        lst[:] = [x for x in lst if x != r]
                    continue
                if r not in lst:
                    lst.append(r)
                    if r not in added[kind]:
                        added[kind].append(r)
            if not lst:
                del pm[kind]
        envs = sorted(x.name for x in ROOT.glob(".env.*") if x.is_file())
        if envs and "Read(./.env.*)" in pm.get("deny", []):
            plan.note("注意", f"權限 Read(./.env.*) 也會擋 agent 讀 {', '.join(envs)}；要讓它讀，從 deny 刪掉這條")
    # 壓縮門檻（H-006 R5a）：不是 hook，不受 --no-hooks 影響；使用者自己設的不覆蓋
    want = budget_num(budget_dict(), "context_tokens", 200000, 0, 10 ** 8)
    ours = plan.man.get("auto_compact_added")
    cur = cfg.get("autoCompactWindow")
    if cur is None or (ours is not None and cur == ours):
        cfg["autoCompactWindow"] = want
        plan.man["auto_compact_added"] = want
    else:
        plan.man.pop("auto_compact_added", None)
    plan.write_shared(rel, dump_settings(cfg, raw))


def cmd_install(a):
    cfg = project()
    profile = a.profile or cfg.get("profile") or "core"
    target = a.target if a.target != "auto" else (load_json(MANIFEST, {}).get("target") or detect_target())
    man = load_json(MANIFEST, {})
    man.setdefault("files", {})
    man.setdefault("shared", {})
    plan = Plan(a.dry_run, man)
    # sync 沿用安裝時的 --no-hooks／--no-perms；install 以這次給的旗標為準
    opts = man.get("options", {})
    no_hooks = opts.get("no_hooks", False) if a.no_hooks is None else a.no_hooks
    no_perms = opts.get("no_perms", False) if a.no_perms is None else a.no_perms
    man["options"] = {"no_hooks": no_hooks, "no_perms": no_perms}
    say(f"fly {version()} 安裝｜profile={profile}｜target={target}{'｜預演，不寫入' if a.dry_run else ''}")
    say(f"選定的 target：{target}（要換用 `--target claude|generic`）")

    # 1. 專案設定與狀態檔：只在不存在時建立，永不覆蓋
    if not (FW / "project.json").exists():
        plan.note("新增", ".flywheel/project.json")
        if not a.dry_run:
            shutil.copy2(KIT / "templates/project.json", FW / "project.json")
    for name in STATE_FILES:
        dst = STATE / name
        if not dst.exists():
            plan.note("新增", f".flywheel/state/{name}")
            if not a.dry_run:
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(KIT / "templates" / name, dst)

    # 2. 規則區塊：只動標記之間的內容
    block = read(KIT / "agents-block.md")
    plan.write_shared("AGENTS.md", inject_block(read(ROOT / "AGENTS.md"), block))
    plan.write_shared(".gitattributes", inject_ga(read(ROOT / ".gitattributes")))  # 多帳號並行時狀態檔合併不衝突（T-039）

    disabled = disabled_names(cfg)
    wanted = set()
    if target == "claude":
        claude_md = read(ROOT / "CLAUDE.md")
        outside = BLOCK_RE.sub("", claude_md)
        if not AT_AGENTS.search(outside):
            plan.write_shared("CLAUDE.md", inject_block(claude_md, "@AGENTS.md"))
        names = skill_names(profile, disabled)
        srcs = [(KIT / "skills" / s, "fly-") for s in names]
        local = FW / "local/skills"
        if profile != "bare" and local.exists():
            srcs += [(d, "flyl-") for d in sorted(p for p in local.iterdir()
                                                    if (p / "SKILL.md").exists() and p.name not in disabled)]
        for src, prefix in srcs:
            files = skill_files(src, prefix)
            d = ROOT / f".claude/skills/{prefix}{src.name}"
            foreign = [f for f in d.rglob("*") if f.is_file()
                       and (f.relative_to(ROOT).as_posix() not in man["files"]
                            and files.get(f.relative_to(ROOT).as_posix()) != f.read_bytes())] if d.is_dir() else []
            if foreign:  # 同名目錄裡有不是 fly 的檔：整個 skill 跳過，一個檔都不寫（D14）
                plan.note("衝突", f".claude/skills/{prefix}{src.name}/ 已存在、內容與 kit 不同：孤兒，保留未動（整個 skill 跳過）")
                continue
            for rel, data in files.items():
                plan.write_owned(rel, data)
                wanted.add(rel)
        if profile == "full":
            for f in sorted((KIT / "agents").glob("*.md")):
                if f.stem in disabled:
                    continue
                rel = f".claude/agents/fly-{f.stem}.md"
                projected = {s for s in names if f".claude/skills/fly-{s}/SKILL.md" in man["files"]}
                plan.write_owned(rel, agent_bytes(f, projected))
                wanted.add(rel)
        merge_settings(plan, not no_hooks, not no_perms)

    # 3. 不再需要的投影（換 profile、停用 skill）就移除
    for rel in sorted(set(man["files"]) - wanted):
        p = ROOT / rel
        if p.exists() and sha(p.read_bytes()) == man["files"][rel]:
            plan.note("移除", rel)
            if not a.dry_run:
                p.unlink()
                prune_dirs(p.parent)
        elif p.exists():
            plan.note("保留", f"{rel} 被改過，未移除")
            continue
        del man["files"][rel]

    man.update({"version": version(), "profile": profile, "target": target,
                "installed_at": man.get("installed_at") or dt.datetime.now().isoformat(timespec="seconds")})
    if not a.dry_run:
        tmp = MANIFEST.with_name("manifest.json.tmp")  # 原子寫入：中途中斷不留半個 manifest
        tmp.write_text(json.dumps(man, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        os.replace(tmp, MANIFEST)
        cfg = project()
        if cfg.get("profile") != profile:
            cfg["profile"] = profile
            (FW / "project.json").write_text(json.dumps(cfg, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    say("\n".join(plan.notes) if plan.notes else "  沒有需要變更的項目")
    say("預演結束，未寫入任何檔案。" if a.dry_run else "完成。開一個新的對話，agent 會主動帶使用者上手。")


def prune_dirs(d: Path):
    stop = {ROOT, ROOT / ".claude"}
    while d not in stop and d.is_dir() and not any(d.iterdir()):
        d.rmdir()
        d = d.parent


def cmd_bootstrap(a):
    """從 clone 下來的 repo 執行：把 .flywheel/ 放進目標專案。不動目標專案的其他檔案。"""
    target = Path(a.target).expanduser().resolve()
    if not target.is_dir():
        say(f"找不到目錄：{target}")
        return 1
    dst = target / ".flywheel"
    if dst.resolve() == FW.resolve():
        say("來源與目標是同一個目錄。請從 clone 下來的 flywheel repo 執行這個指令。")
        return 1
    fresh = not dst.exists()
    old = read(dst / "kit/VERSION").strip()
    if not fresh and (dst / "kit").exists() and not a.force:
        changed = kit_changes(dst)
        if changed is None:
            say(f"{dst / 'kit'} 沒有 SHA256SUMS，無法確認 kit 有沒有被改過。")
        elif changed:
            say(f"{dst / 'kit'} 裡有 {len(changed)} 個檔案和原版不同，升級會覆蓋它們：")
            say("\n".join(f"  [已修改] .flywheel/{r}" for r in changed))
        if changed is None or changed:
            say("要保留的修改先搬到 .flywheel/local/skills/（並把原名加進 project.json 的 disabled），"
                "再重新執行；確定不要這些修改，加 --force。")
            return 1
    for part in ("kit", "bin"):
        if (dst / part).exists():
            shutil.rmtree(dst / part)
        shutil.copytree(FW / part, dst / part, ignore=shutil.ignore_patterns("__pycache__"))
    shutil.copy2(FW / "README.md", dst / "README.md")
    (dst / "local/skills").mkdir(parents=True, exist_ok=True)
    readme = FW / "local/skills/README.md"
    if readme.exists() and not (dst / "local/skills/README.md").exists():
        shutil.copy2(readme, dst / "local/skills/README.md")
    py = py_cmd()
    if fresh:
        say(f"已把 flywheel {version()} 放進 {dst}（尚未安裝，專案其他檔案未變動）。")
        say(f"下一步，在 {target} 執行：")
        say(f"  {py} .flywheel/bin/flywheel.py install --dry-run   # 把清單轉述給使用者，等他確認")
        say(f"  {py} .flywheel/bin/flywheel.py install")
    else:
        say(f"已升級 kit 與工具：{old or '?'} → {version()}。狀態檔、project.json、local skill 未變動。")
        say(f"下一步，在 {target} 執行：{py} .flywheel/bin/flywheel.py sync")
    return 0


def kit_changes(fw: Path):
    """回傳 fw/kit 內和 SHA256SUMS 不同或新增的檔案（相對於 fw）；沒有 SHA256SUMS 時回傳 None。"""
    sums = read(fw / "kit/SHA256SUMS")
    if not sums.strip():
        return None
    listed = {}
    for ln in sums.splitlines():
        if "  " in ln:
            h, rel = ln.split("  ", 1)
            listed[rel] = h
    out = []
    for p in sorted((fw / "kit").rglob("*")):
        if not p.is_file() or "__pycache__" in p.parts:
            continue
        rel = p.relative_to(fw).as_posix()
        if rel == "kit/SHA256SUMS":
            continue
        if rel not in listed or sha(p.read_bytes()) != listed[rel]:
            out.append(rel)
    return out


# -------------------------------------------------------------- uninstall


REMOVED_DIR = ".flywheel-removed"


def removed_dir() -> str:
    """--force 刪改過的檔前的備份位置（D-109），相對專案根；同名資料夾已存在就加 -2、-3…，不覆蓋。"""
    base = f"{REMOVED_DIR}/{dt.datetime.now().strftime('%Y%m%d-%H%M%S')}"
    name, i = base, 1
    while (ROOT / name).exists():
        i += 1
        name = f"{base}-{i}"
    return name + "/"


def force_delete(rel: str, bak: str, dry: bool) -> str:
    """--force 刪改過的檔：先複製到 bak（保留相對路徑）再刪；回傳說明（D-109）。"""
    if not dry:
        p = ROOT / rel
        dst = ROOT / bak / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, dst)
        p.unlink()
        prune_dirs(p.parent)
    return f"已備份到 {bak}{rel}"


def cmd_uninstall(a):
    man = load_json(MANIFEST, None)
    notes = []
    dry = a.dry_run
    later = onboard_allows(man)
    keep_dir = removed_dir()
    if not dry:
        say("已移除（可用 install 重裝）")  # X1：第一行講清楚已經做了、可以裝回（T-034）
    elif a.force:
        say(f"加 --force：改過的檔刪除前會先備份到 {REMOVED_DIR}/<YYYYMMDD-HHMMSS>/（保留相對路徑）")
    if not isinstance(man, dict):
        say("找不到 .flywheel/manifest.json：改依標記清理（規則區塊、含 flywheel.py 的 hook、與 kit 相同的 fly-* 投影）。")
        notes += orphan_uninstall(dry, a.force, keep_dir)
    else:
        for rel, h in sorted(man.get("files", {}).items()):
            p = ROOT / rel
            if not p.exists():
                continue
            changed = sha(p.read_bytes()) != h
            if changed and not a.force:
                notes.append(f"  [保留] {rel} 被改過（加 --force 可強制移除）")
                continue
            if changed:
                notes.append(f"  [移除] {rel}（被改過，--force 強制刪除，{force_delete(rel, keep_dir, dry)}）")
                continue
            notes.append(f"  [移除] {rel}")
            if not dry:
                p.unlink()
                prune_dirs(p.parent)
        for rel, rec in sorted(man.get("shared", {}).items()):
            p = ROOT / rel
            if not p.exists():
                continue
            cur = p.read_bytes()
            untouched = rec.get("restore_ok") and sha(cur) == rec.get("sha")
            bak = BACKUP / rel
            if untouched and rec.get("created"):
                notes.append(f"  [移除] {rel}（由 fly 建立）")
                if not dry:
                    p.unlink()
                    prune_dirs(p.parent)
            elif untouched and bak.exists():
                notes.append(f"  [還原] {rel}（還原成安裝前的內容）")
                if not dry:
                    shutil.copy2(bak, p)
            else:
                notes.append(f"  [清理] {rel}（安裝後被改過，只移除 fly 加入的部分）")
                new = clean_shared(rel, cur, man)
                if not dry and new != cur:
                    if new.strip() in (b"", b"{}") and rec.get("created"):
                        p.unlink()
                        prune_dirs(p.parent)
                    else:
                        p.write_bytes(new)
        if not dry:
            MANIFEST.unlink()
            shutil.rmtree(BACKUP, ignore_errors=True)
    if not dry and (ROOT / ".claude").is_dir() and not any((ROOT / ".claude").iterdir()):
        (ROOT / ".claude").rmdir()
    notes += [f"  [保留] 權限 {r}：上手時加的，仍保留（不要了就從 .claude/settings.json 刪掉）" for r in later]
    notes += [f"  [注意] {rel} 仍引用 flywheel.py：卸載後那裡會失敗，請自行移除" for rel in ci_refs()]
    if not dry and (ROOT / keep_dir).is_dir():
        notes.append(f"  [備份] 改過的檔已複製到 {keep_dir}：要找回從這裡複製；不要可直接刪這個資料夾")
    if not dry:
        notes += kept_settings_lines()
    say("\n".join(notes))
    if a.purge:
        if not dry:
            say(LANG_HINT)  # purge 的最後一行留給「無法復原」（T-034）
        if not a.yes:
            say("--purge 會刪除整個 .flywheel/（包含狀態檔：假設卡、OQ、決策、知識）。確定請加 --yes。")
            return 1
        say("  [移除] .flywheel/（全部）")
        if not dry:
            shutil.rmtree(FW)
            say("紀錄已刪除，無法復原")
    elif not dry:
        say("已卸載。.flywheel/ 保留（狀態檔是專案知識）。要完全移除：fly uninstall --purge --yes")
        say(LANG_HINT)  # X2：卸載後 Stop hook 不在，回覆語言會漂（T-035）
    return 0


LANG_HINT = "若要固定回覆語言，寫進 CLAUDE.md"


def kept_settings_lines() -> list:
    """卸載後 .claude/settings.json 還在且不含 fly 的部分：說明是使用者原本的設定、不要刪（X2，T-035）。"""
    p = ROOT / ".claude/settings.json"
    if not p.is_file():
        return []
    text = read(p)
    cfg, problem = parse_settings(text)
    if problem or "flywheel.py" in text:
        return []
    pm = cfg.get("permissions")
    allow = pm.get("allow") if isinstance(pm, dict) else None
    n = len(allow) if isinstance(allow, list) else 0
    return [f"`.claude/settings.json` 保留：只剩你原本的設定（allow {n} 條），不要刪"]


def clean_shared(rel: str, cur: bytes, man: dict) -> bytes:
    """只移除 fly 加入的部分，保留原本的換行（D9）。"""
    try:
        text = cur.decode("utf-8")
    except UnicodeDecodeError:
        return cur
    crlf, t = "\r\n" in text, text.replace("\r\n", "\n")
    new = (clean_settings(t, man) if rel.endswith("settings.json")
           else strip_ga(t) if rel == ".gitattributes" else strip_block(t))
    return (new.replace("\n", "\r\n") if crlf else new).encode("utf-8")


def orphan_uninstall(dry: bool, force: bool, bak: str) -> list:
    """沒有 manifest 時依標記清理（D2）：區塊與 @AGENTS.md 引用、fly hook、內容與 kit 投影相同的 fly-*／flyl-*。"""
    notes, exp = [], {}
    for d in sorted((KIT / "skills").iterdir()):
        if (d / "SKILL.md").exists():
            exp.update(skill_files(d, "fly-"))
    local = FW / "local/skills"
    for d in sorted(local.iterdir()) if local.exists() else []:
        if (d / "SKILL.md").exists():
            exp.update(skill_files(d, "flyl-"))
    projected = {s for s in skill_names("full", ())
                 if (ROOT / f".claude/skills/fly-{s}/SKILL.md").is_file()
                 and (ROOT / f".claude/skills/fly-{s}/SKILL.md").read_bytes() == exp.get(f".claude/skills/fly-{s}/SKILL.md")}
    for f in sorted((KIT / "agents").glob("*.md")) if (KIT / "agents").exists() else []:
        exp[f".claude/agents/fly-{f.stem}.md"] = agent_bytes(f, projected)
    for rel, data in sorted(exp.items()):
        p = ROOT / rel
        if not p.is_file():
            continue
        if p.read_bytes() != data and not force:
            notes.append(f"  [保留] {rel} 與 kit 不同（不是 fly 的或被改過；加 --force 可強制移除）")
            continue
        if p.read_bytes() != data:
            notes.append(f"  [移除] {rel}（與 kit 不同，--force 強制刪除，{force_delete(rel, bak, dry)}）")
            continue
        notes.append(f"  [移除] {rel}")
        if not dry:
            p.unlink()
            prune_dirs(p.parent)
    for rel in ("AGENTS.md", "CLAUDE.md", ".claude/settings.json", ".gitattributes"):
        p = ROOT / rel
        if not p.is_file():
            continue
        cur = p.read_bytes()
        new = without_fly(rel, cur)
        if new == cur:
            continue
        gone = not new.strip() or new.strip() == b"{}"
        notes.append(f"  [{'移除' if gone else '清理'}] {rel}（移除 fly 加入的部分）")
        if not dry:
            if gone:
                p.unlink()
                prune_dirs(p.parent)
            else:
                p.write_bytes(new)
    cfg, problem = parse_settings(read(ROOT / ".claude/settings.json"))
    pm = (cfg or {}).get("permissions", {}) if not problem else {}
    left = [r for k, rules in PERMS.items() for r in pm.get(k, []) if r in rules]
    if left:
        notes.append(f"  [保留] 權限 {', '.join(left)}：和 fly 預設相同，沒有 manifest 無法確認是不是 fly 加的")
    return notes


def onboard_allows(man) -> list:
    """settings 裡含 git、安裝前沒有、也不是 fly 加的 allow：上手練習 7 加的放行（D11）。"""
    cfg, problem = parse_settings(read(ROOT / ".claude/settings.json"))
    if problem or not isinstance(man, dict):
        return []
    orig, oproblem = parse_settings(read(BACKUP / ".claude/settings.json"))
    before = (orig or {}).get("permissions", {}).get("allow", []) if not oproblem else []
    ours = man.get("settings_added", {}).get("allow", []) + PERMS["allow"]
    return [r for r in cfg.get("permissions", {}).get("allow", [])
            if isinstance(r, str) and "git" in r and r not in before and r not in ours]


def ci_refs() -> list:
    """CI、pre-commit、Makefile 裡還引用 flywheel.py 的檔（U-8）。"""
    cands = [ROOT / ".pre-commit-config.yaml", ROOT / "Makefile"]
    if (ROOT / ".github").is_dir():
        cands += sorted(p for p in (ROOT / ".github").rglob("*") if p.is_file())
    out = []
    for p in cands:
        try:
            if p.is_file() and HOOK_MARK in p.read_text(encoding="utf-8", errors="replace"):
                out.append(p.relative_to(ROOT).as_posix())
        except OSError:
            pass
    return out


def clean_settings(text: str, man: dict) -> str:
    cfg, problem = parse_settings(text)
    if problem:
        return text
    drop_fly_hooks(cfg)
    pm = cfg.get("permissions", {})
    for kind in list(pm):
        if not isinstance(pm[kind], list):
            continue
        rules = man.get("settings_added", {}).get(kind, [])
        kept = [r for r in pm[kind] if r not in rules and not (isinstance(r, str) and HOOK_MARK in r)]
        if kept != pm[kind]:
            pm[kind] = kept
            if not kept:
                del pm[kind]
    if "permissions" in cfg and not pm:
        del cfg["permissions"]
    ours = man.get("auto_compact_added")
    if ours is not None and cfg.get("autoCompactWindow") == ours:
        del cfg["autoCompactWindow"]
    return dump_settings(cfg, text)


# ------------------------------------------------------------ state parse


def table_rows(text: str) -> list:
    """把 Markdown 表格讀成 dict 清單（以第一個表頭為準）。"""
    rows, head = [], None
    for line in text.splitlines():
        if not line.strip().startswith("|"):
            head = None if not line.strip() else head
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if head is None:
            head = cells
        elif set("".join(cells)) <= set("-: "):
            continue
        else:
            rows.append(dict(zip(head, cells)))
    return rows


def field(text: str, key: str) -> str:
    m = re.search(rf"(?m)^[-*]?\s*{re.escape(key)}[：:]\s*(.+?)\s*$", text)
    return m.group(1) if m else ""


def items(folder: str) -> list:
    out = []
    d = STATE / folder
    for p in sorted(d.glob("*.md")) if d.exists() else []:
        if p.name.startswith("_") or p.name.startswith("REPORT"):
            continue
        t = read(p)
        title = (re.search(r"(?m)^#\s+(.+)$", t) or [None, p.stem])[1]
        out.append({"path": p, "title": title, "text": t})
    return out


def oq_deadline(s: str) -> "dt.datetime | None":
    """OQ 期限：`YYYY-MM-DD` 算到當天結束（本機時間）；`YYYY-MM-DDTHH:MM+08:00` 照寫的時間（T-044、D-136）；其他格式回 None（不算逾期）。"""
    s = (s or "").strip()
    try:
        if re.fullmatch(r"\d{4}-\d{2}-\d{2}", s):
            return dt.datetime.combine(dt.date.fromisoformat(s) + dt.timedelta(days=1), dt.time()).astimezone()
        if re.fullmatch(r"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}[+-]\d{2}:\d{2}", s):
            return dt.datetime.fromisoformat(s)
    except ValueError:
        return None
    return None


def oq_summary() -> dict:
    now = dt.datetime.now().astimezone()
    rows = [r for r in table_rows(read(STATE / "OQ.md")) if r.get("ID", "").startswith("OQ-")]
    op = [r for r in rows if r.get("狀態") == "open"]
    late = [r for r in op if (oq_deadline(r.get("期限", "")) or now) < now]
    return {"open": op, "late": late, "assumed": [r for r in rows if r.get("狀態") == "assumed"]}


def pending_rows() -> tuple:
    """等使用者回覆的：open 且類型「業務」的 OQ，逾期的在前（T-044）。回傳（清單, 逾期數）。"""
    oq = oq_summary()
    biz = [r for r in oq["open"] if r.get("類型") == "業務"]
    late = [r for r in biz if r in oq["late"]]
    rest = [r for r in biz if r not in late]
    far = dt.datetime.max.replace(tzinfo=dt.timezone.utc)
    rest.sort(key=lambda r: oq_deadline(r.get("期限", "")) or far)  # 剩餘時間少的在前，看不懂的最後（T-047）
    return late + rest, len(late)


def unreadable_oqs(rows: list) -> list:
    """期限看不懂的 OQ（含沒寫時區的時間、空白）：不會逾期，飛輪會一直等，要提醒改寫（T-047）。"""
    return [r for r in rows if oq_deadline(r.get("期限", "")) is None]


def left_text(r: dict) -> str:
    d = oq_deadline(r.get("期限", ""))
    if d is None:
        return "期限格式看不懂"
    m = int((d - dt.datetime.now().astimezone()).total_seconds() // 60)
    if m < 0:
        return "已逾期"
    return f"剩 {m // 1440} 天" if m >= 1440 else f"剩 {m // 60} 小時" if m >= 60 else f"剩 {m} 分鐘"


def pending_line() -> str:
    """session-start 的待回覆提示；沒有時回空字串（T-044、D-135）。"""
    rows, late = pending_rows()
    bad = len(unreadable_oqs(rows))
    tail = f"；{bad} 項期限看不懂，改寫成日期或帶時區的時間" if bad else ""
    return f"待你回覆 {len(rows)} 項（逾期 {late}）：說『待回覆』或打 `fly pending` 看全部{tail}" if rows else ""


HANDS_WORDS = ("本機", "實測", "Windows", "帳號", "裝置", "手機", "登入")  # T-120 R3：要他動手、不是要他決定


def hands_on_items() -> list:
    """STATE「下一步」裡含關鍵詞的項目，加上 open OQ 中類型含關鍵詞、或非技術類且問題含關鍵詞的（T-120 R3，specs/stalls.md #6）。"""
    hit = lambda t: any(w in t for w in HANDS_WORDS)  # noqa: E731
    sec = re.search(r"(?ms)^## 下一步[^\n]*\n(.*?)(?=^## |\Z)", read(STATE / "STATE.md"))
    out = []
    for ln in (sec.group(1).splitlines() if sec else []):
        m = re.match(r"^\s*(?:\d+[.、]|[-*])\s+(.+)$", ln)
        if m and hit(m.group(1)):
            t = m.group(1).strip()
            out.append("STATE：" + (t[:80] + "…" if len(t) > 80 else t))
    for r in oq_summary()["open"]:
        kind, q = r.get("類型", ""), r.get("問題", "")
        if hit(kind) or ("技術" not in kind and hit(q)):
            out.append(f"{r.get('ID', '?')}：{q}")
    return out


def cmd_pending(a):
    rows, late = pending_rows()
    hands = hands_on_items()
    if not rows:
        say("沒有待你回覆的事")
    else:
        say(f"待你回覆 {len(rows)} 項（逾期 {late}）")
        for r in rows:
            say(f"- {r['ID']}｜{r.get('問題', '')}｜預設：{r.get('預設假設', '') or '-'}｜期限 {r.get('期限') or '-'}｜{left_text(r)}")
    if hands:
        say(f"\n要你動手 {len(hands)} 項（本機、帳號、裝置；可以一次做完，做完一次告訴我結果）")
        say("\n".join(f"- {t}" for t in hands))
    return 0


def open_oq_lines(cap: int = 5) -> list:
    """每個 open OQ 一行，逾期的排前面，最多 cap 條（T-029）。"""
    oq = oq_summary()
    late = [r for r in oq["open"] if r in oq["late"]]
    rows = late + [r for r in oq["open"] if r not in oq["late"]]
    out = [f"- {r['ID']}：{r.get('問題', '')[:30]}（期限 {r.get('期限') or '-'}，逾期就照預設）" for r in rows[:cap]]
    if len(rows) > cap:
        out.append(f"另有 {len(rows) - cap} 條：見 .flywheel/state/OQ.md")
    return out


KH_PATH = re.compile(r"[\w.\-]+(?:/[\w.\-]+)+")


def knowhow_paths(entry: str) -> list:
    """KNOWHOW 條目裡反引號內容按空白切開，看起來像相對路徑的片段（T-029）：要含 /、只由字母數字 . - _ 組成；
    絕對路徑、萬用字元、`<…>`、任一段以 - 開頭或結尾（如 `user.name/-c`）的不算；只有檔名的不檢查（本 repo 實測多半是狀態檔或執行期檔案，會誤報）。"""
    out = []
    for s in (p for code in re.findall(r"`([^`]+)`", entry) for p in code.split()):
        s = s[2:] if s.startswith("./") else s
        if KH_PATH.fullmatch(s) and not any(x.startswith("-") or x.endswith("-") for x in s.split("/")):
            out.append(s)
    return out


def stale_knowhow_lines(cap: int = 3) -> list:
    """沒標〔已過時 的 KNOWHOW 條目提到的路徑不存在時各印一行，最多 cap 條（T-029、E2 陷阱 C）。
    相對專案根目錄或 .flywheel/ 任一存在就算存在；.flywheel/run/ 是執行期檔案，不檢查。"""
    entries = [ln for ln in read(STATE / "KNOWHOW.md").splitlines() if re.match(r"^- \S", ln)]
    hits = [f"KNOWHOW 第 {i} 條提到的 `{s}` 不存在：照做前先核對，對不上就標〔已過時 日期〕"
            for i, ln in enumerate(entries, 1) if "〔已過時" not in ln
            for s in knowhow_paths(ln)
            if not s.startswith(".flywheel/run/") and not (ROOT / s).exists() and not (FW / s).exists()]
    out = hits[:cap]
    if len(hits) > cap:
        out.append(f"另有 {len(hits) - cap} 條 KNOWHOW 提到的路徑不存在")
    return out


def inbox_pending() -> list:
    m = re.search(r"(?ms)^## 未分類\s*\n(.*?)(?=^## |\Z)", read(STATE / "INBOX.md"))
    return [ln[2:].strip() for ln in (m.group(1).splitlines() if m else []) if re.match(r"^- \S", ln)]


def parallel_rows(text: "str | None" = None) -> list:
    sec = re.search(r"(?ms)^## 並行 session[ \t]*\n(.*?)(?=^## |\Z)", read(STATE / "STATE.md") if text is None else text)
    return table_rows(sec.group(1)) if sec else []


def archived(r: dict) -> bool:
    """狀態含「封存」：已封存、封存（看門狗收完放掉）都算（H-014）。"""
    return "封存" in r.get("狀態", "")


NO_ID = ("", "無", "—", "-")


def parallel_line() -> str:
    """STATE.md「並行 session」中進行中、待收的執行者列（lead 列不算），加上遠端分支上待收的任務單；都沒有時回傳空字串（T-036、D-114、T-039）。"""
    rows = [r for r in parallel_rows()
            if r.get("狀態") in ("進行中", "待收") and r.get("角色", "").lower() not in ("lead", "看門狗") and r.get("名稱")]
    out = ["並行 session：" + "、".join(f"{r['名稱']}（{r['狀態']}）" for r in rows) + "；待收的先驗收"] if rows else []
    return "\n".join(out + remote_pending_lines())


def remote_pending_lines(limit: int = 5) -> list:
    """本機已有的遠端追蹤分支上狀態「待收」、HEAD 上還沒「完成」的任務單（別的帳號開的 session 交回來的，T-039）。
    不 fetch；整體 2 秒，失敗或逾時就不印。"""
    return [f"待收分支：{ref[len('refs/remotes/'):]} {path.rsplit('/', 1)[-1]}" for ref, path in remote_pending()][:limit]


def remote_pending() -> list:
    """（遠端追蹤 ref, 任務單路徑）清單，見 remote_pending_lines。"""
    deadline = time.monotonic() + 2

    def run(*args) -> "str | None":
        left = deadline - time.monotonic()
        if left <= 0:
            return None
        try:
            r = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, encoding="utf-8",
                               errors="replace", timeout=left)
        except (OSError, ValueError, subprocess.SubprocessError):
            return None
        return r.stdout if r.returncode in (0, 1) else None  # git grep 沒找到時 exit 1

    pat = lambda v: rf"^[-*]?[[:space:]]*狀態(：|:)[[:space:]]*{v}"  # noqa: E731
    tasks = ".flywheel/state/tasks/"
    refs = [r for r in (run("for-each-ref", "--format=%(refname)", "refs/remotes") or "").split()
            if not r.endswith("/HEAD")]
    if not refs:
        return []
    main = "refs/remotes/origin/main"
    has_main = main in refs
    if has_main:  # T-111 R6：分支頂端已是 origin/main 的祖先（已合併）就不算待收
        merged = set((run("for-each-ref", "--merged", main, "--format=%(refname)", "refs/remotes") or "").split())
        refs = [r for r in refs if r not in merged]
        if not refs:
            return []
    hits = run("grep", "-l", "-E", pat("待收"), *refs, "--", tasks)
    done = run("grep", "-l", "-E", pat("完成"), "HEAD", *([main] if has_main else []), "--", tasks)
    if not hits or done is None:
        return []
    done = {ln.split(":", 1)[1] for ln in done.splitlines() if ":" in ln}  # T-111 R6：HEAD 或 origin/main 上已「完成」
    out = []
    for ln in sorted(set(hits.splitlines())):
        ref, _, path = ln.partition(":")
        if path and path not in done and not path.endswith("_TEMPLATE.md"):
            out.append((ref, path))
    return out


def norm_sid(sid) -> str:
    """比對 session ID 時去掉 cse_／session_ 前綴（環境變數與 STATE 寫法不同，T-039）。"""
    return re.sub(r"^(cse_|session_)", "", "".join(str(sid or "").split()))


def this_session_id(inp: dict) -> str:
    """本段 session ID：CLAUDE_CODE_REMOTE_SESSION_ID → CLAUDE_CODE_SESSION_ID → hook 輸入的 session_id。"""
    for v in (os.environ.get("CLAUDE_CODE_REMOTE_SESSION_ID"), os.environ.get("CLAUDE_CODE_SESSION_ID"),
              inp.get("session_id")):
        v = "".join(str(v or "").split())
        if v:
            return v
    return ""


def other_lead(sid: str) -> "dict | None":
    """未封存的 lead 列，且 ID 和這段不同；lead ID 是「無」或空、沒有本段 ID 時回 None。"""
    lead = next((r for r in parallel_rows() if r.get("角色", "").lower() == "lead"
                 and not archived(r) and r.get("名稱")), None)
    lid = (lead or {}).get("session ID", "").strip()
    if not sid or not lead or lid in NO_ID or norm_sid(lid) == norm_sid(sid):
        return None
    return lead


def lead_fact_line(lead: dict, sid: str, inp: dict) -> str:
    """不是 lead 時給 R4 判斷的事實：lead 列名稱、ID 前 8 字、本機鎖幾分鐘前（H-014 R4；鎖要在 lead_lock_line 改寫前讀）。"""
    lock = load_json(RUN / "lead.json", {})
    other = norm_sid(lock.get("session")) if isinstance(lock, dict) else ""
    at = parse_ts(lock.get("at")) if other else None
    part = "沒有本機鎖"
    if at and other not in (norm_sid(sid), norm_sid(inp.get("session_id"))):
        part = f"本機鎖 {max(0, int((dt.datetime.now().astimezone() - at).total_seconds() // 60))} 分鐘前"
    return f"lead 列：{lead['名稱']}（{norm_sid(lead.get('session ID'))[:8]}），{part}"


def not_lead_line(sid: str) -> str:
    """有 lead 列、沒封存、ID 和這段不同 → 兩行提醒，第 2 行自帶直接對話的執行者做法（D-118、T-040）；lead ID 是「無」或空就不印。"""
    lead = other_lead(sid)
    if not lead:
        return ""
    acct = lead.get("帳號", "").strip()
    acct = f"帳號 {acct} 的" if acct not in ("", "—", "-") else ""
    return (f"⚠ 這段對話不是 lead（lead：{acct}「{lead['名稱']}」）：第一句先把這件事告訴使用者\n"
            "  照這樣做：開分支 `claude/<短題>`（環境指定分支就用它）→ 寫任務單 `.flywheel/state/tasks/T-draft-<短題>.md`"
            "（檔名照抄 draft，不要換成數字；決定、OQ 也寫 D-draft／OQ-draft，放在任務單結果區，由 lead 發號）→ 只改程式與這張任務單，不改 main、STATE 與其他狀態檔"
            " → 推送分支，任務單狀態寫「待收」，最後一行固定寫『已待收，回 lead 那邊收』，其他問題放在它前面\n"  # T-040：自帶做法，不必讀 resume；T-041：草稿號用字面 draft
            f"  開場第一句照抄：「這段不是主要工作線（lead：{lead['名稱']}），我只做 {own_task(sid)}，做完交回 lead。」")  # T-091 R3（D-219）


def rebind_line(sid: str) -> str:
    """T-120 R1（specs/stalls.md #3）：本段是未封存的 lead 列（自稱 lead），且表上有 ID 不同、已封存、狀態沒寫「已改綁」的舊 lead 列
    （看門狗暫時接的不算）→ 提醒把綁在舊 lead 的巡檢排程改綁；取不到本段 ID 就不印。"""
    me = norm_sid(sid)
    rows = [r for r in parallel_rows() if r.get("角色", "").strip().lower() == "lead"]
    if not me or not any(norm_sid(r.get("session ID")) == me and not archived(r) for r in rows):
        return ""
    old = [r for r in rows if archived(r) and r.get("session ID", "").strip() not in NO_ID
           and norm_sid(r.get("session ID")) != me and not any(w in r.get("狀態", "") for w in ("已改綁", "看門狗"))]
    if not old:
        return ""
    oid = old[-1]["session ID"].strip()
    return (f"⚠ 巡檢排程還綁在舊 lead（{oid}），先 update_trigger 改綁到本段；"
            "改好後在那列狀態補「已改綁」，這行就不再出現")


def is_listed_non_lead(sid: str) -> bool:
    """這個 session_id 在「並行 session」表上、沒封存、角色不是 lead（T-094）。"""
    n = norm_sid(sid)
    return bool(n) and any(norm_sid(r.get("session ID", "")) == n and "lead" not in r.get("角色", "").lower()
                           and not archived(r) for r in parallel_rows())


def own_task(sid: str) -> str:
    """「並行 session」裡 session ID 和這段相同的列的任務欄；找不到或是「—」回字面 <任務> 讓 AI 自己填（T-091 R3）。"""
    for r in parallel_rows():
        if norm_sid(r.get("session ID", "")) == norm_sid(sid) and r.get("任務", "").strip() not in NO_ID:
            return r["任務"].strip()
    return "<任務>"


def status_lines(hook: bool = False) -> list:
    man = load_json(MANIFEST, {})
    cfg = project()
    st = read(STATE / "STATE.md")
    tasks = items("tasks")
    by = {}
    for t in tasks:
        s = field(t["text"], "狀態") or "?"
        by[s] = by.get(s, 0) + 1
    hyp = {}
    for h in items("hypotheses"):
        m = re.match(r"L[1-5]", field(h["text"], "成熟度"))
        lv = m.group(0) if m else "?"
        hyp[lv] = hyp.get(lv, 0) + 1
    oq = oq_summary()
    lines = [
        f"fly {version()}｜profile {man.get('profile', '未安裝')}｜target {man.get('target', '-')}"
        f"｜模式 {cfg.get('mode', 'full')}｜階段 {cfg.get('stage', 'unknown')}"
        f"｜回報 {'只報里程碑' if report_level() == 'milestone' else '逐項'}（report={report_level()}）",  # T-127 R5
        f"時期：{field(st, '目前時期') or '-'}｜本輪目標：{field(st, '本輪目標') or '-'}",
        "任務單：" + ("｜".join(f"{k} {v}" for k, v in sorted(by.items())) or "無"),
        "需求成熟度：" + ("｜".join(f"{k}×{v}" for k, v in sorted(hyp.items())) or "無"),
        f"OQ：open {len(oq['open'])}（逾期 {len(oq['late'])}）｜assumed {len(oq['assumed'])}",
        f"INBOX 未分類：{len(inbox_pending())}",
    ]
    par = parallel_line()
    if par:
        lines.append(par)
    sl = standin_status_line(hook)  # H-017 D3
    if sl:
        lines.append(sl)
    use = load_json(RUN / "usage.json", {})
    if isinstance(use.get("percent"), int):
        lines.append(f"對話用量約 {use['percent']}%（估算，{use.get('at', '?')} 那一輪結束時）")
    n = prompts_last_7_days()
    if n is not None:
        lines.append(f"近 7 天確認 {n} 次")
    cost = cost_line()
    if cost:
        lines.append(cost)
    n, cap = kit_rule_lines(), budget_num(budget_dict(), "rules_max", 1100, 0, 10 ** 6)
    over = f"（超過 {cap}：下一輪 retro 先 refine，刪到 {cap} 以下才能加新規則）" if n > cap else ""  # H-006 R7d
    lines.append(f"kit 規則 {n} 行{over}")
    return lines


def as_date(s: str) -> "dt.date | None":
    try:
        return dt.date.fromisoformat((s or "").strip()[:10])
    except ValueError:
        return None


def count(r: dict, key: str) -> int:
    """LEDGER 一列的「退回次數」或「問使用者次數」（T-069）：欄位開頭的數字，讀不懂當 0；
    同列有〔更正 …：退回 N、問使用者 M；…〕時改用標記裡的數字，多個標記以最後一個寫到該欄數字的為準，「待查」等非數字照原值。"""
    n = re.match(r"\s*(\d+)", r.get(key) or "")
    n = int(n.group(1)) if n else 0
    for m in re.findall(r"〔更正[^〕]*〕", " ".join(str(v) for v in r.values())):
        fix = re.search(re.escape(key.removesuffix("次數")) + r"[ \t]*(\d+)", m)
        n = int(fix.group(1)) if fix else n
    return n


def cost_line(today: "dt.date | None" = None) -> str:
    """最近 30 天和前 30 天的退回與提問次數（H-003 R2）。不顯示全期累計。"""
    today = today or dt.date.today()
    led = []
    for r in table_rows(read(STATE / "LEDGER.md")):
        d = as_date(r.get("日期", ""))
        if d:  # 不只 T- 任務：retro、換線等列的退回與提問也算
            led.append((d, r))
    if not led:
        return ""
    young = (today - min(d for d, _ in led)).days < 60
    recent = [r for d, r in led if 0 <= (today - d).days < 30]
    prev = [r for d, r in led if 30 <= (today - d).days < 60]

    def part(label, key):
        n = sum(count(r, key) for r in recent)
        cmp = "還沒有前 30 天可以比" if young else f"前 30 天 {sum(count(r, key) for r in prev)} 次"
        return f"{label} {n} 次（{cmp}）"

    return f"成本（最近 30 天）：{part('退回', '退回次數')}｜{part('問使用者', '問使用者次數')}"


def cmd_ledger(a):
    """依 LEDGER.md 表頭的欄位順序組一列，附加到檔尾（F-022）。只增不改。"""
    p = STATE / "LEDGER.md"
    head = next((ln for ln in read(p).splitlines() if ln.strip().startswith("|")), "")
    cols = [c.strip() for c in head.strip().strip("|").split("|")] if head else []
    if not cols:
        say(f"找不到帳本表頭：{p}")
        return 1
    for flag, v in (("--rejects", a.rejects), ("--asks", a.asks), ("--interrupts", a.interrupts)):
        if not re.fullmatch(r"\d+", v.strip()):
            say(f"{flag} 要是非負整數，收到「{v}」；沒有寫入")
            return 1
    if not a.assets.strip():
        say("--assets 不能空白：每個任務要留下至少一項資產；沒有寫入")
        return 1
    date = a.date or dt.date.today().isoformat()
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", date) or not as_date(date):
        say(f"--date 要是 YYYY-MM-DD，收到「{date}」；沒有寫入")
        return 1
    val = {"日期": date, "任務": a.task, "角色": a.role, "模式": a.mode, "模型層級": a.model, "地端或雲端": a.where,
           "規模": a.size, "退回次數": a.rejects.strip(), "問使用者次數": a.asks.strip(),
           "中斷次數": a.interrupts.strip(), "留下的資產": a.assets, "備註": a.note}
    clean = lambda s: re.sub(r"\r\n|\r|\n", " ", s).replace("|", "／").strip()
    row = "| " + " | ".join(clean(val.get(c, "")) for c in cols) + " |"
    text = read(p)
    with open(p, "a", encoding="utf-8", newline="") as f:
        f.write(("" if not text or text.endswith("\n") else "\n") + row + "\n")
    say(row)
    return 0


def kit_rule_lines() -> int:
    """kit 的所有 SKILL.md 加上 agents-block.md 的行數（H-003 成功指標 2）。"""
    files = sorted((KIT / "skills").glob("*/SKILL.md")) + [KIT / "agents-block.md"]
    return sum(len(read(p).splitlines()) for p in files if p.exists())


def current_decisions() -> tuple:
    """回傳（現行的決定, 被取代的筆數）。被後來任何一筆的「取代」欄點名的就不算現行（H-003 R4）。"""
    rows = [r for r in table_rows(read(STATE / "DECISIONS.md"))
            if re.fullmatch(r"D-\d+", r.get("ID", "")) and as_date(r.get("日期", ""))]
    gone = set()
    for r in rows:
        gone.update(re.findall(r"D-\d+", r.get("取代", "")))
    gone &= {r["ID"] for r in rows}
    return [r for r in rows if r["ID"] not in gone], len(gone)


def cmd_decisions(a):
    cur, n = current_decisions()
    say("| ID | 日期 | 等級 | 決定 |")
    say("| --- | --- | --- | --- |")
    for r in cur:
        say(f"| {r['ID']} | {r.get('日期', '')} | {r.get('等級', '')} | {r.get('決定', '')} |")
    say(f"另有 {n} 筆已被取代，見 DECISIONS.md")


def months_ago(today: dt.date, n: int) -> dt.date:
    y, m = divmod(today.year * 12 + today.month - 1 - n, 12)
    m += 1
    last = (dt.date(y + m // 12, m % 12 + 1, 1) - dt.timedelta(days=1)).day
    return dt.date(y, m, min(today.day, last))


def failure_last_seen() -> dict:
    """每個 F-xxx 的最後發生日：它自己的日期，和寫著「再發生：F-xxx」的失敗日期取最晚的（D-019）。"""
    seen = {}
    for r in table_rows(read(STATE / "RETRO.md")):
        fid, d = r.get("ID", ""), as_date(r.get("日期", ""))
        if not d or not re.fullmatch(r"F-\d+", fid):
            continue
        m = re.match(r"\s*再發生[：:]\s*((?:F-\d+[\s、,，]*)+)", r.get("發生什麼事", ""))
        for f in [fid] + (re.findall(r"F-\d+", m.group(1)) if m else []):
            seen[f] = max(seen.get(f, d), d)
    return seen


def rule_sources() -> list:
    """（skill, 規則來源那一行, F-xxx）：掃 kit 與 local 每個 skill 的「規則來源」一節。"""
    out = []
    for base in (KIT / "skills", FW / "local/skills"):
        for p in sorted(base.glob("*/SKILL.md")) if base.exists() else []:
            m = re.search(r"(?ms)^## 規則來源\s*\n(.*?)(?=^## |\Z)", read(p))
            for ln in (m.group(1).splitlines() if m else []):
                for f in dict.fromkeys(re.findall(r"F-\d+", ln)):
                    out.append((p.parent.name, ln.strip().lstrip("-* ").strip(), f))
    return out


def cmd_rules(a):
    if a.months < 0:
        say("--months 不能是負數")
        return 2
    cutoff = months_ago(dt.date.today(), a.months)
    seen = failure_last_seen()
    cand = [(s, src, f) for s, src, f in rule_sources() if f in seen and seen[f] < cutoff]
    if not cand:
        say("沒有刪除候選")
        return 0
    say(f"刪除候選（失敗超過 {a.months} 個月沒再發生；使用者點頭才刪）")
    say("| skill | 規則來源 | 失敗 | 最後發生日 |")
    say("| --- | --- | --- | --- |")
    for s, src, f in cand:
        say(f"| {s} | {src.replace('|', '／')} | {f} | {seen[f]} |")
    return 0


CTRL = re.compile(r"[\x00-\x09\x0b-\x1f]")  # 換行以外的控制字元：heredoc 把 \t、\f、\r 變成真字元（F-017、F-020）
EXAMPLE_ASK = re.compile(r"對嗎|對不對|例如|比如")


def parse_ts(s) -> "dt.datetime | None":
    try:
        t = dt.datetime.fromisoformat(str(s).strip().replace("Z", "+00:00"))
    except ValueError:
        return None
    return t if t.tzinfo else t.astimezone()


def round_start() -> "dt.datetime | None":
    """這一輪的起點：RETRO 最後一個「## 日期 第 N 輪」標題第一次被提交的時間；沒提交過就用那天 0 點（H-004）。"""
    heads = re.findall(r"(?m)^## (\d{4}-\d{2}-\d{2}) 第 \d+ 輪.*$", read(STATE / "RETRO.md"))
    if not heads:
        return None
    line = re.findall(r"(?m)^## \d{4}-\d{2}-\d{2} 第 \d+ 輪.*$", read(STATE / "RETRO.md"))[-1]
    try:
        r = subprocess.run(["git", "log", "--reverse", "--format=%cI", "-S", line, "--", str(STATE / "RETRO.md")],
                           cwd=ROOT, capture_output=True, text=True, encoding="utf-8", timeout=20)
        first = (r.stdout or "").split()
        if first and parse_ts(first[0]):
            return parse_ts(first[0])
    except (OSError, subprocess.SubprocessError):
        pass
    return dt.datetime.combine(dt.date.fromisoformat(heads[-1]), dt.time.min).astimezone()


def claude_dir_name(p: Path) -> str:
    return re.sub(r"[^A-Za-z0-9]", "-", str(p))


def text_of(content) -> str:
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        return "\n".join(text_of(b.get("text") if b.get("type") == "text" else b.get("content"))
                         for b in content if isinstance(b, dict))
    return ""


_HEREDOC = r"<<-?\s*['\"]?(\w+)['\"]?([^\n]*)\n(.*?)\n\s*\1\b"


SH_HIDE = {38: "\ue000", 124: "\ue001", 59: "\ue002"}
SH_SHOW = {0xE000: "&", 0xE001: "|", 0xE002: ";"}


def bash_targets(cmd: str) -> list:
    """T-119 R2：Bash 指令寫入的目標檔：>／>> 與 tee 的檔、cp／mv 的目的地、sed -i 的檔、heredoc 程式裡 open(…,'w')／Path(…) 搭 write。
    只讀的（git hash-object、sha256sum、cat）不算。"""
    out = []
    for m in re.finditer(_HEREDOC, cmd, re.S):
        if re.search(r"write_text|write_bytes|\.write\(|open\([^)]*['\"][wax]b?\+?['\"]", m.group(3)):
            out += re.findall(r"(?:Path|open)\(\s*[rbf]?['\"]([^'\"]+)['\"]", m.group(3))
            out += re.findall(r"\w+\s*=\s*[rbf]?['\"]([^'\"\s]+\.\w+)['\"]", m.group(3))  # p='x.md'; open(p,'w')
    cmd = re.sub(_HEREDOC, r"\2", cmd, flags=re.S)
    out += [t for t in re.findall(r"(?<![<&\d])(?:\d?>>?|&>>?)\s*['\"]?([^\s'\";&|<>()]+)", cmd) if t != "/dev/null"]
    # T-163 R7：引號裡的 & | ; 不切（sed -i 's/a/b/; s/c/d/' specs/x.md 要認得出在改 specs）；引號沒配對的照舊切
    hid = cmd  # 沒有引號就不用藏（判定不變，省一次比對）
    if "'" in cmd or '"' in cmd:
        hid = re.sub(r"'[^'\n]*'|\"(?:\\.|[^\"\\\n])*\"", lambda m: m.group(0).translate(SH_HIDE), cmd)
    for seg in re.split(r"&&|\|\||[;|\n]", hid):
        seg = seg.translate(SH_SHOW)
        try:
            w = shlex.split(seg)
        except ValueError:
            w = seg.split()
        while w and (re.match(r"\w+=", w[0]) or w[0] in ("sudo", "env", "command")):
            w = w[1:]
        args = [a for k, a in enumerate(w[1:], 1) if not a.startswith("-") and w[k - 1] not in ("-e", "-f", "-t", "--expression")]
        if not w or not args:
            continue
        if w[0] in ("cp", "mv", "install", "rsync"):
            out.append(args[-1])
        elif w[0] == "tee":
            out += args
        elif w[0] == "sed" and any(a.startswith(("-i", "--in-place")) for a in w[1:]):
            out += args if any(a in ("-e", "-f", "--expression") for a in w) else args[1:]
    return out


def bash_writes(cmd: str, name: str) -> bool:
    if not name or name not in cmd:
        return False
    return any(t == name or t.endswith("/" + name) or ("/" in name and t.endswith(name)) for t in bash_targets(cmd))


def scan_transcript(p: Path, since, marks) -> dict:
    """掃一個紀錄檔的主對話，回傳各訊號的位置（H-004 不變式 4～6）。只記位置，不留內文。"""
    pos = lambda n: f"{p.stem[:8]}:{n}"
    out = {"asks": [], "hook": False, "rework": [], "reject": [], "reddone": [], "bad": 0, "seen": False,
           "related": False}
    calls, turn = [], None

    def end_turn():
        if not turn:
            return
        ask = turn["ask"]
        if not ask and turn["text"] and not turn["offer"] and re.search(r"[？?]\s*$", turn["text"][1].rstrip()):
            ask = turn["text"]
        if ask:
            out["asks"].append((pos(ask[0]), bool(EXAMPLE_ASK.search(ask[1]))))
        if turn["fail"] and turn["text"] and turn["text"][0] > turn["fail"] and re.search("完成|通過", turn["text"][1]):
            out["reddone"].append(pos(turn["text"][0]))

    with open(p, encoding="utf-8", errors="replace") as f:
        for n, line in enumerate(f, 1):
            if not out["related"] and any(m in line for m in marks):
                out["related"] = True
            try:
                d = json.loads(line)
            except ValueError:
                out["bad"] += 1
                continue
            if not isinstance(d, dict):
                out["bad"] += 1
                continue
            if d.get("isSidechain") is True:
                continue
            a = d.get("attachment")
            if isinstance(a, dict) and a.get("hookEvent") == "SessionStart" and (
                    "flywheel.py" in str(a.get("command", ""))
                    or any(isinstance(v, str) and "=== fly 現況" in v for v in a.values())):  # F-024：雲端版 command 只寫 command hook
                out["hook"] = True  # 不受範圍限制：長對話的 hook 紀錄在開頭
            t = parse_ts(d.get("timestamp", "")) if d.get("timestamp") else None
            if since and (t is None or t < since):
                continue
            m = d.get("message") if isinstance(d.get("message"), dict) else {}
            c = m.get("content")
            if d.get("type") == "user":
                out["seen"] = True
                blocks = c if isinstance(c, list) else []
                results = [b for b in blocks if isinstance(b, dict) and b.get("type") == "tool_result"]
                if not d.get("isMeta") and (isinstance(c, str) or (blocks and not results)):  # skill 注入等 isMeta 不算新回合
                    end_turn()
                    turn = {"ask": None, "text": None, "offer": False, "fail": None}
                body = text_of(c) if isinstance(c, str) else "\n".join(text_of(b.get("content")) for b in results)
                if re.search(r"結論[：:]\s*退回", body):
                    out["reject"].append(pos(n))
                if turn is not None:
                    if "[fly] check：失敗" in body:
                        turn["fail"] = n
                    if "[fly] check：通過" in body:
                        turn["fail"] = None
            elif d.get("type") == "assistant" and isinstance(c, list):
                out["seen"] = True
                if turn is None:
                    turn = {"ask": None, "text": None, "offer": False, "fail": None}
                for b in c:
                    if not isinstance(b, dict):
                        continue
                    if b.get("type") == "text" and str(b.get("text") or "").strip():
                        turn["text"] = (n, str(b["text"]))
                    if b.get("type") == "tool_use":
                        name, inp = str(b.get("name") or ""), b.get("input") if isinstance(b.get("input"), dict) else {}
                        if name == "AskUserQuestion":
                            turn["ask"] = (n, json.dumps(inp, ensure_ascii=False))
                        elif name.endswith("wrap_up") and inp.get("ask"):
                            if inp.get("blocked") is True:
                                turn["ask"] = (n, str(inp["ask"]))
                            else:
                                turn["offer"] = True
                        calls.append((n, name, inp))
    end_turn()
    seen = set()
    for k, (n, name, inp) in enumerate(calls):
        if name == "Edit":
            nxt = next(((n2, nm2, i2) for n2, nm2, i2 in calls[k + 1:] if nm2 in ("Edit", "Write")), None)
            if nxt and nxt[1] == "Edit" and nxt[2].get("file_path") == inp.get("file_path"):
                a_, b_ = str(inp.get("new_string") or ""), str(nxt[2].get("old_string") or "")
                if a_ and b_ and (a_ in b_ or b_ in a_):
                    seen.add(nxt[0])
        elif name == "Bash":
            cmd = str(inp.get("command", ""))
            for n2, nm2, i2 in calls[k + 1:k + 4]:
                fp = str(i2.get("file_path") or "").replace("\\", "/").split("/")[-1]
                if nm2 == "Edit" and bash_writes(cmd, fp) and CTRL.search(str(i2.get("old_string") or "")):
                    seen.add(n2)
                    break
    out["rework"] = [pos(n) for n in sorted(seen)]
    return out


HC_NONUM = ("待定", "待量", "暫缺", "未定", "TBD", "尚無數據", "未量")


def hypothesis_health(today: "dt.date | None" = None) -> list:
    """假設健檢（H-012 R2）：回傳 [(卡號, [訊號…])]，依卡號排序，只含有訊號的卡。
    訊號：L4 以上久未驗證、起算後任務退回 ≥3、L2 以上基準值或目標缺數字；指標走反由 retro 判斷。讀不懂的一律當不成立。"""
    today = today or dt.date.today()
    traced = {}  # 卡號 → 追溯到它的任務號
    for folder in (STATE / "tasks", STATE / "tasks" / "archive"):
        for p in sorted(folder.glob("T-*.md")) if folder.is_dir() else []:
            tid = re.match(r"T-\d+", p.stem)
            for h in set(re.findall(r"H-\d+(?!\d)", line_value(read(p), "追溯"))) if tid else ():
                traced.setdefault(h, set()).add(tid.group(0))
    led = []
    for r in table_rows(read(STATE / "LEDGER.md")):
        tid = re.search(r"T-\d+", r.get("任務") or "")
        n = count(r, "退回次數")
        if tid and n:
            led.append((as_date(r.get("日期") or ""), tid.group(0), n))
    out = []
    for c in items("hypotheses"):
        hid = re.match(r"H-\d+", c["path"].stem)
        if not hid:
            continue
        t, sig = c["text"], []
        st = re.search(r"(?m)^[-*][ \t]*狀態[：:][ \t]*(.*)$", t)
        st = st.group(1).strip() if st else ""
        if re.match(r"(部分)?成立|不成立", st):
            continue
        marks = [d for d in (as_date(x) for x in re.findall(r"〔健檢[ \t]*(\d{4}-\d{2}-\d{2})", st)) if d]
        mark = max(marks) if marks else None
        mat = re.search(r"(?m)^[-*][ \t]*成熟度[：:][ \t]*(.*)$", t)
        mat = mat.group(1) if mat else ""
        lv = re.match(r"\s*L(\d)", mat)
        lv = int(lv.group(1)) if lv else 0
        first = re.search(r"\d{4}-\d{2}-\d{2}", mat)
        start = mark or (as_date(first.group(0)) if first else None)
        if lv >= 4 and start and st.startswith("待驗證") and (today - start).days >= 30:
            sig.append(f"交付 {(today - start).days} 天仍待驗證")
        per = {}
        for d, tid, n in led:
            if tid in traced.get(hid.group(0), ()) and (not mark or (d and d > mark)):
                per[tid] = per.get(tid, 0) + n
        if sum(per.values()) >= 3:
            sig.append(f"任務退回 {sum(per.values())} 次（" + "、".join(f"{k}×{v}" for k, v in sorted(per.items())) + "）")
        if 2 <= lv <= 5:
            for key, v in re.findall(r"(?m)^[ \t]*[-*][ \t]*(基準值|目標)[：:][ \t]*(.*?)[ \t]*$", t.split("\n## ")[0]):
                bare = re.sub(r"（[^）]*）|\([^)]*\)", "", v).strip()
                if not re.search(r"[0-9]", bare) and (not bare or re.fullmatch(r"<.*>", bare) or any(k in bare for k in HC_NONUM)):
                    sig.append(f"L2 以上缺數字（{key}：{v[:20]}）")
                    break  # 一張卡只列第一個缺的欄位
        if sig:
            out.append((hid.group(0), sig))
    return sorted(out)


def say_health(today: "dt.date | None") -> None:
    hs = hypothesis_health(today)
    say(f"假設健檢 {len(hs)} 項（指標走反不在此列：對照各卡基準值與 fly status 判斷）")
    for hid, sig in hs:
        say(f"- {hid}：{'；'.join(sig)}")


ARCH_CARDS, ARCH_COOL, ARCH_KINDS = 5, 30, ("繞路", "牽動", "重看條件")  # H-013：門檻 5 張、冷卻 30 天（D-draft-3）


def architecture_signal(today: "dt.date | None" = None) -> dict:
    """架構檢討（H-013 R2）：只數新 L4 卡與 INBOX 架構訊號行；讀不懂的一律當不成立。
    回傳 {"listed", "line", "last", "cooldown"}；line 是第一行，last 是「上次：…」，cooldown 是冷卻行或 None。"""
    today = today or dt.date.today()
    real, last = [], None  # last：(ID, 日期, 結論, 訊號種類)
    for r in table_rows(read(STATE / "DECISIONS.md")):
        did, d = (r.get("ID") or "").strip(), as_date(r.get("日期") or "")
        if not re.fullmatch(r"D-\d+", did) or did == "D-000" or not d or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", (r.get("日期") or "").strip()):
            continue
        real.append(d)
        m = re.match(r"\s*架構檢討[：:]\s*(.*?)\s*[（(]訊號[：:]\s*(.*?)[）)]", r.get("決定") or "")
        if m and (not last or d >= last[1]):
            last = (did, d, m.group(1), [k for k in re.split(r"[、,，\s]+", m.group(2)) if k])
    start = last[1] if last else (min(real) if real else None)
    cards = []
    for c in items("hypotheses"):
        hid = re.match(r"H-\d+", c["path"].stem)
        mat = re.search(r"(?m)^[-*][ \t]*成熟度[：:][ \t]*(.*)$", c["text"])
        lv = re.match(r"\s*L(\d)", mat.group(1)) if mat else None
        if not hid or not lv or int(lv.group(1)) < 4:
            continue
        first = re.search(r"\d{4}-\d{2}-\d{2}", mat.group(1))
        d = as_date(first.group(0)) if first else None
        if start is None or (d and d > start):
            cards.append(hid.group(0))
    sig = {}
    for ln in read(STATE / "INBOX.md").splitlines():
        m = re.match(r"\s*[-*]\s+(\d{4}-\d{2}-\d{2})\b.*?架構訊號[：:](繞路|牽動|重看條件)[：:]", ln)
        d = as_date(m.group(1)) if m else None
        if d and (start is None or d > start):
            sig.setdefault(m.group(2), []).append(d)
    cool, until = [], None
    if last and (today - last[1]).days < ARCH_COOL:
        until = last[1] + dt.timedelta(days=ARCH_COOL)
        cool = [k for k in ("卡數",) + ARCH_KINDS if k in last[3]]
    parts = []
    if len(cards) >= ARCH_CARDS and "卡數" not in cool:
        parts.append(f"新增 L4 卡 {len(cards)} 張（{'、'.join(sorted(cards))}）")
    for k in ARCH_KINDS:
        if k in sig and k not in cool:
            parts.append(f"{k} {len(sig[k])} 項（最早 {min(sig[k]).isoformat()}）")
    n = sum(len(v) for v in sig.values())
    line = f"架構檢討：列出（{'；'.join(parts)}）" if parts else f"架構檢討：不列（新增 L4 卡 {len(cards)} 張／門檻 {ARCH_CARDS}；架構訊號 {n} 項）"
    if last:
        prev = f"上次：{last[0]} {last[1].isoformat()} {last[2]}（訊號：{'、'.join(last[3])}）"
    else:
        prev = f"上次：無（起算 {start.isoformat()}，DECISIONS 第一筆）" if start else "上次：無（無起算日，全部計入）"
    return {"listed": bool(parts), "line": line, "last": prev,
            "cooldown": f"冷卻至 {until.isoformat()}：{'、'.join(cool)}" if until and cool else None}


def say_arch(today: "dt.date | None") -> None:
    try:
        r = architecture_signal(today)
    except Exception:  # H-013 不變式 7：看不懂就當不列，evidence 不中斷
        r = {"line": f"架構檢討：不列（新增 L4 卡 0 張／門檻 {ARCH_CARDS}；架構訊號 0 項）", "last": "上次：無（讀取失敗）", "cooldown": None}
    say(r["line"])
    say(r["last"])
    if r["cooldown"]:
        say(r["cooldown"])


def cmd_evidence(a):
    today = as_date(a.today) if a.today else None
    if a.today and not today:
        say(f"--today 看不懂「{a.today}」，改用今天")
    since = parse_ts(a.since) if a.since else None
    if a.since and not since:
        say(f"--since 看不懂「{a.since}」，改用預設起點（上一輪 retro）")
    if not since:
        since = round_start()
    if a.transcripts:
        dirs = [(Path(a.transcripts), False)]
    else:
        base = Path.home() / ".claude" / "projects"
        dirs = [(base / claude_dir_name(ROOT), False)]
        if ROOT.parent != ROOT:
            dirs.append((base / claude_dir_name(ROOT.parent), True))  # F-019：對話開在上一層
    r = str(ROOT)
    marks = {r, json.dumps(r)[1:-1], r.replace("\\", "/")}
    if re.match(r"^[A-Za-z]:", r):
        marks.add("/" + r[0].lower() + r[2:].replace("\\", "/"))
    got, bad = [], 0
    for d, need_link in dirs:
        for p in sorted(d.glob("*.jsonl")) if d.is_dir() else []:
            if since and dt.datetime.fromtimestamp(p.stat().st_mtime).astimezone() < since:
                continue
            res = scan_transcript(p, since, marks)
            if need_link and not res["related"]:
                continue
            bad += res["bad"]
            if res["seen"]:
                got.append((p, res))
    if not got:
        say(f"找不到這一輪的對話紀錄（找過：{'、'.join(str(d) for d, _ in dirs)}）")
        say_health(today)
        say_arch(today)
        return 0

    def where(ps):
        return "、".join(ps[:5]) + (f"、另有 {len(ps) - 5} 處" if len(ps) > 5 else "") or "—"

    asks = [x for _, s in got for x in s["asks"]]
    ex = sum(1 for _, e in asks if e)
    nohook = [f"{p.stem[:8]}:1" for p, s in got if not s["hook"]]
    rework = [x for _, s in got for x in s["rework"]]
    reject = [x for _, s in got for x in s["reject"]]
    red = [x for _, s in got for x in s["reddone"]]
    say(f"範圍：{since.isoformat(timespec='minutes') if since else '從頭'} 之後｜紀錄檔 {len(got)} 個｜略過 {bad} 行")
    say("| 訊號 | 位置 |")
    say("| --- | --- |")
    say(f"| 問使用者 {len(asks)} 次（用例子問 {ex}、其他 {len(asks) - ex}） | {where([x for x, _ in asks])} |")
    say(f"| hook 沒載入：{len(nohook)} 段 | {where(nohook)} |")
    say(f"| 改壞重改 {len(rework)} 次 | {where(rework)} |")
    say(f"| verifier 退回 {len(reject)} 次 | {where(reject)} |")
    say(f"| 紅燈後說完成 {len(red)} 次 | {where(red)} |")
    say_health(today)
    say_arch(today)
    return 0


def git_out(*args) -> "str | None":
    """在專案根目錄跑 git，成功時回傳輸出；沒有 git、失敗或逾時回傳 None（H-008：偵測失敗就不提醒）。"""
    try:
        r = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, encoding="utf-8",
                           errors="replace", timeout=5)
    except (OSError, ValueError, subprocess.SubprocessError):
        return None
    return r.stdout.strip() if r.returncode == 0 else None


# H-017：缺環境造替身。替身中只由 OQ.md（類型「環境」）、程式標記、情境標籤三處算出（不另開狀態檔，D-151）
STANDIN_MARK = re.compile(r"STANDIN:\s*(OQ-\d+)")  # 只看檔案前 5 行
STANDIN_TAG = re.compile(r"@standin-(OQ-\d+)\b")  # 只看 .feature 裡 @ 開頭的標籤行
SCAN_MAX_BYTES = 1024 * 1024
SECRET_PATTERNS = [("sk- 金鑰", r"sk-[A-Za-z0-9]{20,}"), ("AWS 金鑰", r"AKIA[0-9A-Z]{16}"),
                   ("私鑰", r"-----BEGIN [A-Z ]*PRIVATE KEY-----"), ("GitHub 權杖", r"ghp_[A-Za-z0-9]{36}"),
                   ("Slack 權杖", r"xox[bp]-[A-Za-z0-9-]{10,}")]
SECRET_ANY = re.compile("|".join(p for _, p in SECRET_PATTERNS))
SECRET_EACH = [(n, re.compile(p)) for n, p in SECRET_PATTERNS]
_TEXT_CACHE = {}


def tracked_files() -> list:
    """git 追蹤或已暫存的檔（相對專案根目錄）；沒有 git 或失敗回空清單（沒進 git 就不會被提交）。"""
    out = git_out("ls-files", "-z", "--cached")
    return sorted({f for f in (out or "").split("\0") if f})


def scan_text(rel: str) -> "str | None":
    """掃描用的文字；不存在、>1 MB、二進位（前 8 KB 有 NUL）回 None。同一行程內快取。"""
    if rel not in _TEXT_CACHE:
        p, txt = ROOT / rel, None
        try:
            if p.is_file() and p.stat().st_size <= SCAN_MAX_BYTES:
                data = p.read_bytes()
                if b"\0" not in data[:8192]:
                    txt = data.decode("utf-8", errors="replace")
        except OSError:
            txt = None
        _TEXT_CACHE[rel] = txt
    return _TEXT_CACHE[rel]


def env_oq_rows() -> dict:
    return {r["ID"]: r for r in table_rows(read(STATE / "OQ.md")) if r.get("ID", "").startswith("OQ-")}


def standin_scan() -> tuple:
    """回傳（{oq_id: {"oq": 列或 None, "files": [...], "tags": [...]}}, 標記對不上清單）。
    環境 OQ 一律列入（沒有標記也列）；標記或標籤指向不存在或非環境類的 OQ 列入對不上。"""
    rows = env_oq_rows()
    res = {k: {"oq": r, "files": [], "tags": []} for k, r in rows.items() if r.get("類型", "").strip() == "環境"}
    bad = []
    for rel in tracked_files():
        txt = scan_text(rel)
        if not txt or ("STANDIN" not in txt and "@standin-" not in txt):
            continue
        found = [("files", m) for m in STANDIN_MARK.findall("\n".join(txt.splitlines()[:5]))]
        if rel.endswith(".feature"):
            found += [("tags", m) for ln in txt.splitlines() if ln.lstrip().startswith("@") for m in STANDIN_TAG.findall(ln)]
        for kind, oq in found:
            if oq in res:
                if rel not in res[oq][kind]:
                    res[oq][kind].append(rel)
            else:
                why = "不存在" if oq not in rows else f"類型是「{rows[oq].get('類型', '').strip() or '空白'}」不是環境"
                item = f"{rel} → {oq}（{why}）"
                if item not in bad:
                    bad.append(item)
    return res, bad


def swap_env(row: dict) -> str:
    """預設假設裡的換真條件「環境變數 NAME 存在」的 NAME；沒寫回空字串。"""
    m = re.search(r"換真條件[：:]\s*環境變數\s*`?([A-Za-z_][A-Za-z0-9_]*)`?\s*存在", row.get("預設假設", ""))
    return m.group(1) if m else ""


def oq_short(row: dict) -> str:
    q = re.split(r"[，。？?、：:（(；\s]", (row.get("問題") or "").strip(), maxsplit=1)[0]
    return q[:12]


def standin_line(scan=None) -> str:
    """決策表 D3：替身中 N 項、換真條件已成立、已回答但還有標記；什麼都沒有回空字串。"""
    res, _ = scan if scan is not None else standin_scan()
    live, left = [], []
    for k, v in sorted(res.items()):
        name, env, st = oq_short(v["oq"]), swap_env(v["oq"]), v["oq"].get("狀態", "").strip()
        if st in ("open", "assumed"):
            if env and env in os.environ:
                live.append(f"{k} {name} 換真條件已成立：開任務換真並跑契約測試")
            else:
                live.append(f"{k} {name}" + (f"（換真條件：{env}）" if env else ""))
        elif v["files"] or v["tags"]:
            left.append(f"{k} 已回答但還有替身標記 {len(v['files']) + len(v['tags'])} 處：換真任務沒收尾")
    parts = ([f"替身中 {len(live)} 項：" + "；".join(live)] if live else []) + left
    return "｜".join(parts)


def standin_status_line(hook: bool) -> str:
    """status 與 session-start 的替身行；session-start 掃描超過 1 秒就不印、記 hook-errors.log（H-017 非功能）。"""
    t0 = time.monotonic()
    try:
        scan = standin_scan()
        budget = float(os.environ.get("FLY_STANDIN_BUDGET_MS", "1000")) / 1000  # 測試用：設 0 模擬逾時
        if hook and time.monotonic() - t0 >= budget:
            raise TimeoutError(f"standin_scan 超過 {budget:g} 秒，略過替身行")
        return standin_line(scan)
    except Exception as e:  # noqa: BLE001 — 不能擋開場或 status
        log_hook_error("session-start" if hook else "status", e)
        return ""


def secret_scan(paths) -> list:
    """命中清單 [(檔, 行號, 樣式名)]；行內有 fly:allow-secret 的略過；不回傳命中的字串本身（H-017 R5）。"""
    hits = []
    for rel in paths:
        txt = scan_text(rel)
        if not txt or not SECRET_ANY.search(txt):
            continue
        for i, ln in enumerate(txt.splitlines(), 1):
            if "fly:allow-secret" in ln or not SECRET_ANY.search(ln):
                continue
            hits += [(rel, i, n) for n, rx in SECRET_EACH if rx.search(ln)][:1]
    return hits


def precheck_lines() -> list:
    """fly check 前置掃描：金鑰樣式與替身標記對不上；有任一項就紅燈、不跑專案指令。"""
    out = [f"金鑰樣式：{f}:{i}（{n}）" for f, i, n in secret_scan(tracked_files())]
    out += [f"替身標記對不上：{b}" for b in standin_scan()[1]]
    return out


def cmd_standin(a):
    res, bad = standin_scan()
    if not res:
        say("沒有環境類 OQ")
    for k, v in sorted(res.items()):
        env = swap_env(v["oq"])
        cond = f"換真條件 {env}：{'已成立' if env in os.environ else '未成立'}" if env else "換真條件：未寫（OQ 得到答案時換）"
        say(f"{k} {oq_short(v['oq'])}｜{v['oq'].get('狀態', '').strip() or '?'}｜{cond}")
        say("  標記：" + ("、".join(v["files"]) or "無"))
        say("  標籤：" + ("、".join(v["tags"]) or "無"))
    line = standin_line((res, bad))
    if line:
        say(line)
    say("標記對不上：" + ("無" if not bad else ""))
    for b in bad:
        say(f"  {b}")
    return 1 if bad else 0


def line_value(text: str, key: str) -> str:
    """`- key：值` 的值（只看同一行，值是空的回空字串）。"""
    m = re.search(rf"(?m)^[-*]?[ \t]*{re.escape(key)}[：:][ \t]*(\S.*?)[ \t]*$", text or "")
    return m.group(1) if m else ""


def task_branch(text: str) -> str:
    """任務單「- 分支：」的第一個詞（去掉反引號）；沒寫、—、無回空字串（H-014）。"""
    v = (line_value(text, "分支").replace("`", "").split() or [""])[0]
    return "" if v in NO_ID else v


def remote_ref(branch: str) -> str:
    """本機已有的遠端追蹤分支 refs/remotes/<遠端>/<分支>；沒有、不是 git 或 git 失敗回空字串（不 fetch）。"""
    for r in (git_out("remote") or "").split() if branch else []:
        ref = f"refs/remotes/{r}/{branch}"
        if git_out("rev-parse", "--verify", "-q", ref) is not None:
            return ref
    return ""


def rel_path(p: Path) -> str:
    try:
        return p.relative_to(ROOT).as_posix()
    except ValueError:
        return str(p)


def task_updated(p: Path, branch: "str | None" = None) -> "dt.datetime | None":
    """任務單最後更新時間：下列取最晚，讀不到的略過（D-054、H-014 R3）：
    HEAD 上最後一次提交的時間（沒有提交紀錄時用檔案修改時間）、遠端任務分支最後一個提交的時間、`- 確認仍在做：<ISO 時間>`。"""
    rel = rel_path(p)
    t = parse_ts(git_out("log", "-1", "--format=%cI", "--", rel) or "")
    if not t:
        try:
            t = dt.datetime.fromtimestamp(p.stat().st_mtime).astimezone()
        except OSError:
            t = None
    ref = remote_ref(branch or "")
    times = [t, parse_ts(git_out("log", "-1", "--format=%cI", ref) or "") if ref else None,
             parse_ts(line_value(read(p), "確認仍在做"))]
    times = [x for x in times if x]
    return max(times) if times else None


def pushed_step(p: Path, branch: str) -> str:
    """遠端任務分支上那張任務單的進度行；沒有就用「提交『<最後提交標題>』」；沒有遠端分支或 git 失敗回空字串（H-014 R3）。"""
    ref = remote_ref(branch)
    if not ref:
        return ""
    step = line_value(git_out("show", f"{ref}:./{rel_path(p)}") or "", "進度")
    if step:
        return step
    subj = git_out("log", "-1", "--format=%s", ref)
    return f"提交『{subj}』" if subj else ""


def stale_tasks(tasks) -> list:
    """進行中或待驗收、超過 budget.task_stale_hours 沒更新的任務單（H-008 R1）。"""
    lim = budget_num(budget_dict(), "task_stale_hours", 24, 0, 10 ** 6)
    now = dt.datetime.now().astimezone()
    out = []
    for tid, st, t in tasks:
        if st not in ("進行中", "待驗收"):
            continue
        br = task_branch(t["text"])
        u = task_updated(t["path"], br)
        hours = (now - u).total_seconds() / 3600 if u else 0
        if hours > lim and "lead" in field(t["text"], "擁有者"):  # E2：lead 自己的任務，重派沒有意義
            out.append(f"{tid} 已 {int(hours)} 小時沒更新：交接可能過時，先用 git diff 比對任務單的交接區；"
                       f"不論這輪是否做完，回報第一行都要寫出『{tid} 已 {int(hours)} 小時沒更新』")  # E2：做完才回報時跳過轉述（T-027、T-028）
        elif hours > lim:
            step = pushed_step(t["path"], br) if br else ""
            out.append(f"{tid} 已 {int(hours)} 小時沒更新，最後推上去：{step}（{br}）；確認執行者還在，或重派從下一步接著做"
                       if step else f"{tid} 已 {int(hours)} 小時沒更新：確認執行者結果，或重派")  # H-014 R3 決策表
    return out


def result_unfilled(text: str) -> bool:
    """任務單「## 結果」一節的「- 改動的檔案：」後面沒字（H-008 R2）。"""
    sec = re.search(r"(?ms)^## 結果.*?(?=^## |\Z)", text)
    f = re.search(r"(?m)^- 改動的檔案[：:][ \t]*(\S.*)?$", sec.group(0)) if sec else None
    return bool(f) and not f.group(1)


def state_has_work() -> bool:
    """STATE.md 的「本輪目標」有值，或「進行中」表有列（範本的 <…>、— 不算）（T-028）。"""
    st = read(STATE / "STATE.md")
    blank = lambda v: not v or v.startswith("<") or set(v) <= set("—-")
    sec = re.search(r"(?ms)^## 進行中.*?(?=^## |\Z)", st)
    rows = table_rows(sec.group(0)) if sec else []
    return not blank(field(st, "本輪目標")) or any(not blank(r.get("任務", "")) for r in rows)


def next_lines() -> list:
    """依狀態檔推導下一步。純規則判斷，不花模型額度。"""
    if load_json(MANIFEST, None) is None:
        return ["尚未安裝：執行 fly install --dry-run，把清單轉述給使用者，確認後執行 fly install"]
    out = []
    cfg = project()
    onb = read(STATE / "ONBOARDING.md")
    todo = re.findall(r"(?m)^- \[ \] (.+)$", onb)
    started = re.search(r"(?m)^- \[[xX]\] ", onb)
    novice = assist_settings()["level"] == "新手"  # H-011 S23：新手不建議上手練習
    if not (cfg.get("commands") or {}).get("check"):
        if novice:
            out.append("檢查指令還沒設定：先照 adopt 盤點專案，技術設定（commands.check 等）由你（AI）這一回合設好、寫進 .flywheel/project.json，不叫使用者填")
        elif started:
            out.append("檢查指令還沒設定：照 adopt 盤點專案，由你（AI）這一回合把 commands.check 設好、寫進 .flywheel/project.json，不叫使用者填")
        else:
            out.append("上手還沒開始：主動問使用者要不要現在開始（先盤點專案並確認檢查指令，再做七個小練習）")
    elif todo and not novice:
        out.append(f"上手練習還有 {len(todo)} 項：問使用者要不要接著做（下一項：{todo[0]}）")
    oq = oq_summary()
    if oq["late"]:
        ids = "、".join(r["ID"] for r in oq["late"][:3])
        out.append(f"{len(oq['late'])} 個問題逾期未答（{ids}）：回答它，或說「照預設」")
    pend = inbox_pending()
    days = [(dt.date.today() - d).days for d in (as_date(p) for p in pend if re.match(r"\d{4}-\d{2}-\d{2}", p)) if d]
    oldest = max(days, default=0)
    if len(pend) >= 5 or oldest > 3:  # H-006 R7b：堆積了就放第一項，第一則回報就提議整理
        age = f"（最舊 {oldest} 天）" if days else ""
        out.insert(0, f"INBOX 有 {len(pend)} 項未分類{age}：第一則回報就提議『先花 5 分鐘整理 INBOX』")
    elif pend:
        out.append(f"INBOX 有 {len(pend)} 項還沒整理：說「整理 INBOX」")
    tasks = [(t["title"].split("：")[0], field(t["text"], "狀態"), t) for t in items("tasks")]
    stale = stale_tasks(tasks)  # H-008 R1：卡住的任務排在所有建議之前
    for tid, st, t in tasks:
        if st == "待驗收" and result_unfilled(t["text"]):
            out.append(f"{tid} 標了待驗收但結果沒填：執行者沒有回報，先補結果再驗收")
        elif st == "待驗收":
            out.append(f"{tid} 等待驗收：開一個新的對話，說「驗收 {tid}」")
    doing = [tid for tid, st, _ in tasks if st == "進行中"]
    if doing:
        out.append(f"進行中的任務：說「繼續 {doing[0]}」")
    hyps = []
    for h in items("hypotheses"):
        m = re.match(r"L[1-5]", field(h["text"], "成熟度"))
        hyps.append((h["title"].split("：")[0], m.group(0) if m else ""))
    say_for = {"L1": "說「用例子把 {} 問清楚」", "L2": "說「替 {} 寫規格」",
               "L3": "說「把 {} 拆成任務開始做」", "L4": "{} 已交付：上線後把指標結果告訴 agent"}
    traced = [(field(t["text"], "追溯"), field(t["text"], "狀態"))
              for t in items("tasks") + items("tasks/archive")]
    for hid, lv in hyps:
        if lv == "L3":
            mine = [st for tr, st in traced if re.search(rf"(?<![A-Za-z0-9-]){re.escape(hid)}(?!\d)", tr)]
            if mine and all(st == "完成" for st in mine):
                out.append(f"{hid} 的任務都完成了：確認交付後，把假設卡的成熟度改成 L4")
                continue
            if mine or doing:
                continue
        if lv in say_for:
            out.append(f"{hid} 在 {lv}：" + say_for[lv].format(hid))
    if not hyps and not pend and state_has_work():
        out.append("STATE 有進行中的工作：說「繼續」照 STATE 的下一步做")  # T-028：只看假設卡會和 STATE 矛盾
    elif not hyps and not pend:
        out.append("還沒有任何需求：直接說一句你想做的事，不必想清楚")
    led = [r for r in table_rows(read(STATE / "LEDGER.md")) if r.get("任務", "").startswith("T-")]
    rounds = len(re.findall(r"(?m)^## \d{4}-\d{2}-\d{2}", read(STATE / "RETRO.md")))
    if len(led) >= 5 * (rounds + 1):
        out.append(f"帳本已有 {len(led)} 個任務：說「做 retro」檢討這一輪")
    out = stale + out
    return out or ["目前沒有待辦：說一句你接下來想做的事"]


def cmd_next(a):
    lines = next_lines()
    say("建議的下一步（最多三項）")
    for i, ln in enumerate(lines[:3], 1):
        say(f" {i}. {ln}")
    if len(lines) > 3:
        say(f"（另有 {len(lines) - 3} 項，處理完再查一次）")


def cmd_status(a):
    say("\n".join(status_lines() + [ln for ln in [flaky_line()] if ln]))
    say("下一步：" + next_lines()[0])


def cmd_board(a):
    hyps, tasks, oq = items("hypotheses"), items("tasks"), oq_summary()
    out = ["# BOARD", "", f"> 由 `fly board` 產生於 {dt.datetime.now():%Y-%m-%d %H:%M}，請勿手改。", "",
           "## 需求走到哪裡", "", "```mermaid", "flowchart LR"]
    names = {"L0": "L0 原話", "L1": "L1 假設草稿", "L2": "L2 例子齊全", "L3": "L3 規格完成", "L4": "L4 已交付", "L5": "L5 已驗證"}
    pending = len(inbox_pending())
    for lv, label in names.items():
        out.append(f'  subgraph {lv}["{label}"]')
        if lv == "L0":  # L0＝INBOX 未分類，只放數量不列原話；卡上誤寫 L0 不歸入（specs/L0-definition.md）
            out += [f'    L0n["INBOX 未分類 {pending} 項"]' if pending else '    L0e[" "]', "  end"]
            continue
        got = [h for h in hyps if re.match(rf"{lv}(?!\d)", field(h["text"], "成熟度"))]
        for h in got:
            hid = re.sub(r"\W", "", h["path"].stem)
            out.append(f'    {hid}["{h["title"].replace(chr(34), "")}"]')
        if not got:
            out.append(f'    {lv}e[" "]')
        out.append("  end")
    out += ["  L0 --> L1 --> L2 --> L3 --> L4 --> L5", "```", "", "## 任務", "",
            "| 任務 | 狀態 | 角色 | 追溯 |", "| --- | --- | --- | --- |"]
    live = [t for t in tasks if field(t["text"], "狀態") != "完成"]
    done = [t["title"].split("：")[0] for t in tasks if field(t["text"], "狀態") == "完成"]
    for t in live:
        out.append(f"| {t['title']} | {field(t['text'], '狀態')} | {field(t['text'], '執行角色')} | {field(t['text'], '追溯')} |")
    if not live:
        out.append("| 目前沒有進行中的任務 | | | |")
    if done:
        out += ["", f"已完成 {len(done)} 張：" + "、".join(done)]
    out += ["", "## 等待回答的問題", "", "| ID | 問題 | 期限 | 逾期 | 預設假設 |", "| --- | --- | --- | --- | --- |"]
    late_ids = {r["ID"] for r in oq["late"]}
    for r in oq["open"]:
        out.append(f"| {r['ID']} | {r.get('問題', '')} | {r.get('期限', '')} | {'是' if r['ID'] in late_ids else ''} | {r.get('預設假設', '')} |")
    out += ["", "## 一頁現況", "", "```text", *status_lines(), "```", ""]
    (STATE / "BOARD.md").write_text("\n".join(out), encoding="utf-8")
    say("已產生 .flywheel/state/BOARD.md")


MEMINFO = Path("/proc/meminfo")
H015_ERRORS = ("No space left on device", "MemoryError", "Cannot allocate memory", "Killed")


def git_run(*args, timeout=30):
    """跑 git，回傳 (成功, stdout, stderr)；gc 的 fetch、刪除可能比 git_out 的 5 秒久。"""
    try:
        r = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, encoding="utf-8",
                           errors="replace", timeout=timeout)
    except (OSError, ValueError, subprocess.SubprocessError) as e:
        return False, "", str(e) or "git 無法執行"
    return r.returncode == 0, r.stdout, r.stderr


def first_line(text: str) -> str:
    return next((ln.strip() for ln in (text or "").splitlines() if ln.strip()), "")


def h015_budget() -> tuple:
    """(max_parallel, disk_max_percent)；不合法就用預設 3、90（H-015 不變式 7）。"""
    b = budget_dict()
    mp, dm = b.get("max_parallel"), b.get("disk_max_percent")
    ok = lambda v, hi: isinstance(v, int) and not isinstance(v, bool) and 1 <= v <= hi
    return (mp if ok(mp, 10 ** 6) else 3), (dm if ok(dm, 99) else 90)


def busy_rows() -> list:
    """並行數：「並行 session」狀態進行中、角色不是 lead 或看門狗的列。"""
    return [r for r in parallel_rows() if "進行中" in r.get("狀態", "")
            and r.get("角色", "") not in ("lead", "看門狗")]


def resource_line() -> str:
    mp, dm = h015_budget()
    try:
        u = shutil.disk_usage(ROOT)
        pct = round(u.used * 100 / u.total)
        disk = f"磁碟 {pct}%" + (f"（≥{dm}，先回收）" if pct >= dm else "")
    except (OSError, ZeroDivisionError, AttributeError):
        disk = "磁碟 —"
    mem = "—"
    try:
        m = re.search(r"(?m)^MemAvailable:\s*(\d+)\s*kB", MEMINFO.read_text(encoding="utf-8"))
        if m:
            mem = f"{int(m.group(1)) / 1024 / 1024:.1f} GB"
    except OSError:
        pass
    n = len(busy_rows())
    return f"資源：{disk}｜記憶體可用 {mem}｜並行 {n}/{mp}" + ("（已滿，排隊）" if n >= mp else "")


def all_tasks() -> list:
    return items("tasks") + items("tasks/archive")


def task_done(t: dict) -> bool:
    return line_value(t["text"], "狀態").startswith("完成")


def gc_base() -> str:
    return "origin/main" if git_out("rev-parse", "--verify", "-q", "refs/remotes/origin/main") is not None else ""


def gc_refs(base: str, merged: bool) -> dict:
    """claude/*、task/* 分支名 → {"local": sha 或 "", "remote": sha 或 "", "time": 最後提交 unix}。"""
    out = git_out("for-each-ref", "--merged" if merged else "--no-merged", base,
                  "--format=%(refname) %(objectname) %(committerdate:unix)",
                  "refs/heads/claude", "refs/heads/task", "refs/remotes/origin/claude", "refs/remotes/origin/task") or ""
    refs = {}
    for ln in out.splitlines():
        ref, sha, t = (ln.split() + ["", "", "0"])[:3]
        local = ref.startswith("refs/heads/")
        name = ref[len("refs/heads/"):] if local else ref[len("refs/remotes/origin/"):]
        e = refs.setdefault(name, {"local": "", "remote": "", "time": 0})
        e["local" if local else "remote"] = sha
        e["time"] = max(e["time"], int(t) if t.isdigit() else 0)
    return refs


def worktrees() -> list:
    """非主 worktree：[{"path", "branch", "dirty"}]。"""
    out, cur = [], None
    for ln in (git_out("worktree", "list", "--porcelain") or "").splitlines() + [""]:
        if ln.startswith("worktree "):
            cur = {"path": ln[9:], "branch": ""}
        elif ln.startswith("branch refs/heads/") and cur:
            cur["branch"] = ln[len("branch refs/heads/"):]
        elif not ln.strip() and cur:
            out.append(cur)
            cur = None
    for w in out[1:]:
        w["dirty"] = git_run("-C", w["path"], "status", "--porcelain", timeout=10)[1].strip() != ""
    return out[1:]


def rel(p: str) -> str:
    try:
        return os.path.relpath(p, ROOT)
    except ValueError:
        return p


def recyclables() -> dict:
    """可回收、堆積、請 lead 處理的並行 session 列（H-015 C1～C5、C11、C17；不變式 2、3）。"""
    res = {"items": [], "hoard": [], "rows": []}
    if "origin" in (git_out("remote") or "").split():
        git_run("fetch", "--prune", "origin", timeout=60)  # 失敗（離線）就用本機已有的遠端追蹤分支
    tasks = all_tasks()
    done = {task_branch(t["text"]) for t in tasks if task_done(t)} - {""}
    rows = [r for r in parallel_rows() if not archived(r)]
    keep = {r.get("分支", "").strip("` ") for r in rows} | {"main"}
    keep.add(git_out("symbolic-ref", "--short", "-q", "HEAD") or "")
    wts = worktrees()
    keep |= {w["branch"] for w in wts if w["dirty"]}
    base = gc_base()
    merged = gc_refs(base, True) if base else {}
    trunk = set((git_out("rev-list", "--first-parent", base) or "").split()) if base else set()
    staged = {r.get("分支", "").strip("` ") for r in parallel_rows()}

    def fresh(name, e):  # C17：剛從 main 開出、沒有自己的提交、沒登記在 STATE
        return (e["local"] or e["remote"]) in trunk and name not in staged

    for w in wts:
        if w["dirty"]:
            res["hoard"].append({"text": f"worktree {rel(w['path'])}（有未提交變更）"})
        elif w["branch"] in merged and w["branch"] not in keep and not fresh(w["branch"], merged[w["branch"]]):
            res["items"].append({"kind": "worktree", "path": w["path"], "text": f"worktree {rel(w['path'])}（分支已合併）"})
    for name, e in sorted(merged.items()):
        if name in keep or name not in done or fresh(name, e):
            continue
        where = "、".join(x for x, k in (("本機", "local"), ("遠端", "remote")) if e[k])
        res["items"].append({"kind": "branch", "name": name, "local": e["local"], "remote": e["remote"],
                             "text": f"分支 {name}（{where}；已合併）"})
    now = time.time()
    for name, e in sorted((gc_refs(base, False) if base else {}).items()):
        days = int((now - e["time"]) // 86400)
        if days > 14 and name not in keep:
            res["hoard"].append({"text": f"分支 {name}（{days} 天沒動、沒合併）"})
    tmp = Path(tempfile.gettempdir())
    for d in sorted(tmp.glob("fw-eval-*")) if tmp.is_dir() else []:
        if not d.is_dir():
            continue
        newest, size = d.stat().st_mtime, 0
        for sub, _, files in os.walk(d):
            newest = max(newest, os.stat(sub).st_mtime)
            for f in files:
                try:
                    st = os.stat(os.path.join(sub, f))
                except OSError:
                    continue
                newest, size = max(newest, st.st_mtime), size + st.st_size
        days = int((now - newest) // 86400)
        if days >= 1:
            res["items"].append({"kind": "tmp", "path": str(d),
                                 "text": f"評測暫存 {d}（{days} 天前，{round(size / 1048576)} MB）"})
    by_id = {t["path"].stem: t for t in tasks}
    for r in rows:
        if r.get("角色", "") in ("lead", "看門狗"):
            continue
        t, b = by_id.get(r.get("任務", "").strip()), r.get("分支", "").strip("` ")
        if (t and task_done(t)) or (b in merged and not fresh(b, merged[b])):
            res["rows"].append(f"並行 session「{r.get('名稱', '')}」任務已完成，請 archive_session 並把該列改已封存")
    return res


def gc_apply(item: dict) -> list:
    """刪一項；回傳 [(成功, 文字)]。遠端用 lease，判定後有新提交就不刪（不變式 2、C6、C16）。"""
    if item["kind"] == "tmp":
        try:
            shutil.rmtree(item["path"])
            return [(True, item["text"])]
        except OSError as e:
            return [(False, f"未刪：{item['path']}（{e.strerror or e}）")]
    if item["kind"] == "worktree":
        ok, _, err = git_run("worktree", "remove", item["path"])
        return [(ok, item["text"] if ok else f"未刪：worktree {rel(item['path'])}（{first_line(err) or 'git worktree remove 失敗'}）")]
    out, name, gone = [], item["name"], []
    if item["local"]:
        ok, _, err = git_run("branch", "-D", name)
        (gone.append("本機") if ok else out.append((False, f"未刪：{name}（{first_line(err) or 'git branch -D 失敗'}）")))
    if item["remote"]:
        ok, _, err = git_run("push", f"--force-with-lease={name}:{item['remote']}", "origin", "--delete", name, timeout=60)
        if ok:
            gone.append("遠端")
        else:
            why = "遠端有新提交" if "stale info" in err else (first_line(err) or "git push 失敗")
            out.append((False, f"未刪：origin/{name}（{why}）"))
    if gone:
        out.insert(0, (True, f"分支 {name}（{'、'.join(gone)}；已合併）"))
    return out


def transcript_hits(days: int = 30) -> int:
    """近 N 天對話紀錄裡，工具結果含資源不足字樣的則數（H-015 指標 2）。"""
    d = Path.home() / ".claude" / "projects" / claude_dir_name(ROOT)
    since, n = time.time() - days * 86400, 0
    for p in sorted(d.glob("*.jsonl")) if d.is_dir() else []:
        try:
            if p.stat().st_mtime < since:
                continue
            lines = p.read_text(encoding="utf-8", errors="replace").splitlines()
        except OSError:
            continue
        for ln in lines:
            if "tool_result" not in ln:
                continue
            try:
                content = (json.loads(ln).get("message") or {}).get("content")
            except (ValueError, AttributeError):
                continue
            for b in content if isinstance(content, list) else []:
                if isinstance(b, dict) and b.get("type") == "tool_result" and any(e in text_of(b.get("content")) for e in H015_ERRORS):
                    n += 1
    return n


def queue_hours() -> str:
    """任務單第一次提交 → 並行 session「開始」的小時數總和；有「等：」的不計（H-015 指標 3）。"""
    by_id = {t["path"].stem: t for t in all_tasks()}
    now = dt.datetime.now().astimezone()
    cand, total, got = 0, 0.0, 0
    for r in parallel_rows():
        if r.get("角色", "") in ("lead", "看門狗"):
            continue
        t = by_id.get(r.get("任務", "").strip())
        if not t or re.sub(r"<!--.*?-->", "", line_value(t["text"], "等")).strip():
            continue
        m = re.match(r"^(\d{1,2})-(\d{1,2})(?:\s+(\d{1,2}):(\d{2}))?$", r.get("開始", "").strip())
        add = (git_out("log", "--follow", "--diff-filter=A", "--format=%cI", "--", str(t["path"])) or "").splitlines()
        first = None
        try:
            first = dt.datetime.fromisoformat(add[-1]) if add else None
        except ValueError:
            pass
        year = (first or now).year
        try:
            day = dt.datetime(year, int(m.group(1)), int(m.group(2))).astimezone() if m else None
        except ValueError:
            day = None
        if task_done(t) and (not day or (now - day).days > 30):
            continue
        cand += 1
        if not (m and m.group(3) and first and day):
            continue
        start = day.replace(hour=int(m.group(3)), minute=int(m.group(4)))
        total += max(0.0, (start - first).total_seconds() / 3600)
        got += 1
    return "0" if not cand else ("—" if not got else f"{total:.1f}")


def cmd_gc(a):
    say(resource_line())
    res = recyclables()
    left = 0
    if res["items"]:
        say("已回收：" if a.apply else "可回收（fly gc --apply 會刪）：")
        for it in res["items"]:
            if not a.apply:
                say(f"  {it['text']}")
                left += 1
                continue
            for ok, text in gc_apply(it):
                say(f"  {text}")
                left += 0 if ok else 1
    if res["hoard"]:
        say("堆積（不會自動刪，請 lead 決定）：")
        for h in res["hoard"]:
            say(f"  {h['text']}")
    say("請 lead 用工具處理：")
    for r in res["rows"]:
        say(f"  {r}")
    say("  排程提醒：用 list_triggers 看已觸發、待收已收完的，delete_trigger")
    arch = STATE / "tasks/archive"
    n = 0
    for t in items("tasks"):
        if field(t["text"], "狀態") == "完成":
            arch.mkdir(parents=True, exist_ok=True)
            t["path"].rename(arch / t["path"].name)
            n += 1
    say(f"已歸檔 {n} 個完成的任務單到 .flywheel/state/tasks/archive/")
    lines = len(read(STATE / "STATE.md").splitlines())
    limit = project().get("budget", {}).get("state_max_lines", 40)
    if lines > limit:
        say(f"STATE.md 有 {lines} 行，超過 {limit} 行：請刪掉過時的內容。")
    say(f"指標（H-015）：該回收卻還在 {left + len(res['rows'])} 項｜資源不足中斷 {transcript_hits()} 次／30 天｜無故排隊 {queue_hours()} 小時")


# ------------------------------------------------------------------- run


def run_named(name: str, quiet_if_missing=False) -> int:
    cmd = (project().get("commands") or {}).get(name, "")
    if not cmd:
        if quiet_if_missing:
            return 0
        say(f"project.json 的 commands.{name} 尚未設定：無法執行。請執行 adopt，或手動填入這個專案的指令。")
        return 3
    t0 = time.time()
    r = subprocess.run(cmd, shell=True, cwd=ROOT)
    secs = time.time() - t0
    say(f"[fly] {name}：{'通過' if r.returncode == 0 else '失敗'}（{secs:.0f} 秒）")
    return r.returncode


def run_tree(cmd: str, timeout: int):
    """執行 shell 指令並收集輸出；逾時就結束整個程序樹（不只 shell），回傳 None。"""
    win = sys.platform == "win32"
    kw = {"creationflags": subprocess.CREATE_NEW_PROCESS_GROUP} if win else {"start_new_session": True}
    p = subprocess.Popen(cmd, shell=True, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                         text=True, encoding="utf-8", errors="replace", **kw)
    try:
        out, err = p.communicate(timeout=timeout)
    except subprocess.TimeoutExpired:
        if win:
            subprocess.run(["taskkill", "/T", "/F", "/PID", str(p.pid)], capture_output=True)
        else:
            import os
            import signal
            try:
                os.killpg(p.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        p.communicate()
        return None
    return subprocess.CompletedProcess(cmd, p.returncode, out, err)


def unverified_done() -> list:
    """狀態「完成」但驗收紀錄沒有「通過」的任務單（H-008 R7、D-069）。不含 archive 與 _ 開頭。"""
    out = []
    d = STATE / "tasks"
    for p in sorted(d.glob("T-*.md")) if d.exists() else []:
        t = read(p)
        if field(t, "狀態") != "完成":
            continue
        sec = re.search(r"(?ms)^## 驗收.*?(?=^## |\Z)", t)
        rec = (sec.group(0) if sec else "") + "\n".join(re.findall(r"(?m)^- 驗收[：:].*$", t))
        if "通過" not in rec:
            tid = (re.search(r"(?m)^#\s+(.+)$", t) or [None, p.stem])[1].split("：")[0]
            out.append(f"{tid} 標了完成但沒有驗收通過的紀錄：先請獨立 verifier 驗收")
    return out


def cmd_check(a):
    pre = precheck_lines()  # H-017 R5、標記對不上：紅燈時不跑專案指令（測試清單 13）
    if pre:
        for ln in pre:
            say(ln)
        say("前置掃描紅燈：專案檢查指令沒有執行（金鑰移出被追蹤的檔、或修正替身標記後再跑；確定不是金鑰就在該行加 fly:allow-secret）")
        return 1
    if not a.fast:
        return run_retry("check")
    bad = unverified_done()  # H-008 R7：fail-closed 的驗收閘門
    for ln in bad:
        say(ln)
    odd = unreadable_oqs(oq_summary()["open"])
    if odd:  # 只警告，不變紅（T-047）
        say(f"⚠ OQ 期限看不懂：{'、'.join(r.get('ID', '?') for r in odd)}（寫 YYYY-MM-DD 或 YYYY-MM-DDTHH:MM+08:00）")
    rc = run_retry("check_fast")
    return rc or (1 if bad else 0)


def run_tee(cmd: str, seg=None) -> tuple:
    """跑指令、輸出照常印出，同時留最後 5 行（T-120 R4：flaky.log 要第一次的輸出尾巴）；給 seg 就順便記失敗段（T-124 R5）。"""
    p = subprocess.Popen(cmd, shell=True, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                         text=True, encoding="utf-8", errors="replace")
    tail = []
    for ln in p.stdout:
        sys.stdout.write(ln)
        sys.stdout.flush()
        tail = (tail + [ln.rstrip("\n")])[-5:]
        seg = seg_fail(ln, seg)
    return p.wait(), tail


SEG_MARK = re.compile(r"^== \[段 ([\w.-]+)\]")


def seg_fail(ln: str, seg):
    """T-124 R5：邊讀輸出邊記失敗落在哪一段。seg＝[目前段名, 失敗段集合, 段外有沒有失敗]。
    段由檢查指令自己印的「== [段 名稱]」行標出（tools/test.sh 每 source 一個 test.d 檔印一行）。"""
    if seg is None:
        return None
    m = SEG_MARK.match(ln)
    if m:
        seg[0] = m.group(1)
    elif re.match(r"^\s*FAIL ", ln):
        if seg[0]:
            seg[1].add(seg[0])
        else:
            seg[2] = True
    return seg


def run_retry(name: str) -> int:
    """T-120 R4（specs/stalls.md #10）：段＝commands 裡的一條指令。失敗就整段重跑一次；
    重跑轉綠標「不穩定」不算紅，並在 run/flaky.log 記一列（時間、段名、第一次輸出最後 5 行）；重跑仍紅才算紅。"""
    cmd = (project().get("commands") or {}).get(name, "")
    if not cmd:
        return run_named(name)
    t0 = time.time()
    seg = [None, set(), False]
    rc, tail = run_tee(cmd, seg)
    say(f"[fly] {name}：{'通過' if rc == 0 else '失敗'}（{time.time() - t0:.0f} 秒）")
    if rc == 0:
        return 0
    if seg[1] and not seg[2]:  # T-124 R5：失敗都對應得到某段 → 只重跑那幾段（指令後接 --only 段名）
        only = ",".join(sorted(seg[1]))
        say(f"[fly] {name} 失敗在 {only}：只重跑這{'段' if len(seg[1]) == 1 else '幾段'}，確認是不是不穩定")
        t1 = time.time()
        rc2 = subprocess.run(f"{cmd} --only {only}", shell=True, cwd=ROOT).returncode
        say(f"[fly] {name}（--only {only}）：{'通過' if rc2 == 0 else '失敗'}（{time.time() - t1:.0f} 秒）")
    else:
        say(f"[fly] {name} 失敗：自動重跑一次，確認是不是不穩定")
        rc2 = run_named(name)
    if rc2:
        return rc2
    try:
        with run_file("flaky.log").open("a", encoding="utf-8") as f:
            f.write(f"{dt.datetime.now().astimezone().isoformat(timespec='seconds')}\t{name}\t{' ⏎ '.join(tail)}\n")
    except OSError:
        pass
    say(f"[fly] {name}：不穩定（第一次失敗、重跑通過），不算紅；已記到 .flywheel/run/flaky.log")
    return 0


def flaky_line(days: int = 7) -> str:
    """近 days 天 flaky.log 的次數；沒有就空字串（T-120 R4）。"""
    since = dt.datetime.now().astimezone() - dt.timedelta(days=days)
    n = 0
    for ln in read(RUN / "flaky.log").splitlines():
        at = parse_ts(ln.split("\t", 1)[0])
        n += bool(at and at >= since)
    return f"不穩定紅燈：近 {days} 天 {n} 次（重跑才過，見 .flywheel/run/flaky.log）" if n else ""


def cmd_run(a):
    if a.name == "gen":
        gen_version()
        gen_merge_driver()
    return run_named(a.name)


GEN_KIT = ".flywheel/kit/SHA256SUMS"
VER_RE = re.compile(r"\b(\d+)\.(\d+)\.(\d+)\b")


def gen_version():
    """T-124 R4：kit 原始碼 repo（paths.generated 列了 kit 的 SHA256SUMS）才做。
    VERSION 有衝突記號，或比 origin/main 的小 → 取兩邊最大值再 +1 patch，印一行。裝了 kit 的一般專案不動。"""
    if GEN_KIT not in ((project().get("paths") or {}).get("generated") or []):
        return
    p = FW / "kit" / "VERSION"
    cur = read(p)
    if not cur:
        return
    conflict = bool(re.search(r"^(<{7}|={7}|>{7})", cur, re.M))
    vs = [tuple(map(int, m)) for m in VER_RE.findall(cur)]
    main = git_out("show", "origin/main:./.flywheel/kit/VERSION") or ""
    mv = [tuple(map(int, m)) for m in VER_RE.findall(main)]
    if not vs:
        return
    if not conflict and not (mv and vs[0] < max(mv)):
        return
    top = max(vs + mv)
    new = f"{top[0]}.{top[1]}.{top[2] + 1}"
    p.write_text(new + "\n", encoding="utf-8")
    why = "有衝突記號" if conflict else f"比 origin/main 的 {'.'.join(map(str, max(mv)))} 小"
    say(f"[fly] kit/VERSION {why}：取兩邊最大值 {'.'.join(map(str, top))} 再 +1 → {new}")


GEN_FILES = ("BOOTSTRAP.md", GEN_KIT, ".flywheel/manifest.json")


def gen_merge_driver() -> list:
    """T-124 R3：.gitattributes 對生成檔設了 merge=ours 時，本機補上 driver（git config merge.ours.driver true，
    只寫這個 clone 的 .git/config）；回傳還在衝突中的生成檔（給 lead-check 提示跑 fly gen）。"""
    if "merge=ours" not in read(ROOT / ".gitattributes"):
        return []
    if git_out("config", "merge.ours.driver") is None:
        if git_out("config", "merge.ours.driver", "true") is not None:
            say("[fly] 已設定 git config merge.ours.driver true：生成檔合併時保留本邊，合併後跑 fly gen 重建")
    un = (git_out("diff", "--name-only", "--diff-filter=U") or "").splitlines()
    return [f for f in un if f in GEN_FILES or f == ".flywheel/kit/VERSION"]


SET_CHECK_HINT = '（用 `python3 .flywheel/bin/flywheel.py set-check "<指令>"` 設定）'  # T-103 R1（K5）


def cmd_set_check(a):
    """T-103 R1：寫入 commands.check，先跑一次回報結果；失敗也寫入但提示。"""
    p = FW / "project.json"
    raw = read(p)
    cfg = load_json(p, {})
    cfg.setdefault("commands", {})["check"] = a.command
    p.write_text(dump_settings(cfg, raw), encoding="utf-8")
    say(f"已寫入 commands.check：{a.command}")
    rc = run_named("check")
    if rc:
        say(f"⚠ 這個指令現在跑起來失敗（回傳 {rc}）：已經寫入，修好程式或換一個能跑的指令後再 set-check 一次")
    return 0


SET_KEYS = "assist、report（milestone｜verbose）、autonomy.<子鍵>、commands.<名稱>"


def set_value(raw: str):
    """值照 JSON 解析（true／false／數字／帶引號字串）；不是 JSON 就當字串（T-120 R2）。"""
    try:
        return json.loads(raw)
    except ValueError:
        return raw


def cmd_set(a):
    """T-120 R2（specs/stalls.md #5）：kit 要 AI 改的設定走 `fly set`，不用 Edit project.json（沿用 set-check 寫法，D-230）。"""
    parts = a.key.split(".")
    if parts == ["report"] and a.value not in REPORT_LEVELS:
        say(f"report 只能設 {'／'.join(REPORT_LEVELS)}：沒有寫入")  # T-127 R1
        return 2
    ok = (parts in (["assist"], ["report"]) or (len(parts) == 2 and parts[0] in ("autonomy", "commands") and re.fullmatch(r"[\w-]+", parts[1])))
    if not ok:
        say(f"不能用 set 改 {a.key}：可設的鍵只有 {SET_KEYS}")
        return 2
    val = set_value(a.value)
    if parts[0] in ("assist", "report", "commands") and not isinstance(val, str):
        val = a.value  # 這兩類一律是字串（例：commands.x 設 "1" 仍存字串）
    p = FW / "project.json"
    raw = read(p)
    cfg = load_json(p, {})
    box = cfg if len(parts) == 1 else cfg.setdefault(parts[0], {})
    if not isinstance(box, dict):
        say(f"project.json 的 {parts[0]} 不是物件：沒有寫入")
        return 2
    old = json.dumps(box[parts[-1]], ensure_ascii=False) if parts[-1] in box else "（未設定）"
    box[parts[-1]] = val
    p.write_text(dump_settings(cfg, raw), encoding="utf-8")
    say(f"已寫入 {a.key}：{old} → {json.dumps(val, ensure_ascii=False)}")
    return 0


# ---------------------------------------------------------------- 換線（H-001）

TAIL_BYTES = 512 * 1024


USAGE_KEYS = ("input_tokens", "cache_read_input_tokens", "cache_creation_input_tokens")


def is_int(v) -> bool:
    return isinstance(v, int) and not isinstance(v, bool)


def context_tokens(path) -> "int | None":
    """估算目前對話佔用的 token，只讀紀錄檔最後 TAIL_BYTES。
    取最後一則主對話回覆記下的用量（input + 快取）；最後一次壓縮之後還沒有回覆時，
    用分界之後的位元組數 ÷ 4。一行都認不得時回傳 None（不擋）。"""
    try:
        p = Path(path)
        size = p.stat().st_size
        with p.open("rb") as f:
            f.seek(max(0, size - TAIL_BYTES))
            tail = f.read()
    except (OSError, TypeError, ValueError):
        return None
    after = 0  # 從尾端往回累計的位元組數
    known = False
    for raw in reversed(tail.split(b"\n")):
        after += len(raw) + 1
        try:
            d = json.loads(raw)
        except ValueError:
            continue
        if not isinstance(d, dict) or not isinstance(d.get("type"), str):
            continue
        known = True
        if d["type"] == "system" and d.get("subtype") == "compact_boundary":
            return after // 4
        msg = d.get("message")
        if d["type"] != "assistant" or d.get("isSidechain") or not isinstance(msg, dict):
            continue
        u = msg.get("usage")
        if not isinstance(u, dict) or not all(is_int(u.get(k) or 0) for k in USAGE_KEYS):
            continue
        n = sum(u.get(k) or 0 for k in USAGE_KEYS)
        if n > 0:
            return n
    return size // 4 if known else None


def hook_input() -> dict:
    """hook 的 stdin 一律以 UTF-8 解碼，不依賴系統編碼或 PYTHONIOENCODING（Windows cp950，T-034）。"""
    if sys.stdin is None or sys.stdin.isatty():
        return {}
    raw = sys.stdin.buffer.read() if hasattr(sys.stdin, "buffer") else sys.stdin.read().encode("utf-8", "replace")
    try:
        d = json.loads(raw.decode("utf-8", errors="replace").lstrip("\ufeff") or "{}")
    except ValueError:
        return {}
    return d if isinstance(d, dict) else {}


def run_file(name: str) -> Path:
    RUN.mkdir(parents=True, exist_ok=True)
    gi = RUN / ".gitignore"
    if not gi.exists():
        gi.write_text("*\n", encoding="utf-8")
    return RUN / re.sub(r"[^\w.-]", "_", name)


def compact_count(path) -> int:
    """對話紀錄檔中 type=system、subtype=compact_boundary 的筆數；讀不到時當 0（H-001 不變式 2）。"""
    n = 0
    try:
        with Path(path).open("rb") as f:
            for raw in f:
                if b"compact_boundary" not in raw:
                    continue
                try:
                    d = json.loads(raw)
                except ValueError:
                    continue
                if isinstance(d, dict) and d.get("type") == "system" and d.get("subtype") == "compact_boundary":
                    n += 1
    except (OSError, TypeError, ValueError):
        return 0
    return n


def pending_handoff() -> str:
    """STATE.md「換線待接」一節的內容；沒有或是（無）時回傳空字串。"""
    m = re.search(r"(?ms)^## 換線待接[ \t]*\n(.*?)(?=^## |\Z)", read(STATE / "STATE.md"))
    body = m.group(1).strip() if m else ""
    return "" if body in ("", "（無）", "無", "- 無") else body


HOOK_ERRORS_KEEP = 20


def log_hook_error(event: str, e: BaseException):
    """把 hook 吞掉的例外記到 run/hook-errors.log，只留最後 20 行；寫入失敗吞掉（H-008 R6、D-068）。"""
    try:
        p = run_file("hook-errors.log")
        msg = " ".join(str(e).split())
        lines = [ln for ln in read(p).splitlines() if ln.strip()] if p.exists() else []
        lines.append(f"{dt.datetime.now().isoformat(timespec='seconds')} {event} {type(e).__name__}: {msg}")
        p.write_text("\n".join(lines[-HOOK_ERRORS_KEEP:]) + "\n", encoding="utf-8")
    except Exception:  # noqa: BLE001 — 紀錄失敗不能影響 hook
        pass


def hook_error_line() -> str:
    """hook-errors.log 有 7 天內的錯誤時的開工提醒；否則空字串（H-008 R6）。"""
    try:
        since = dt.datetime.now() - dt.timedelta(days=7)
        recent = []
        for ln in read(RUN / "hook-errors.log").splitlines():
            parts = ln.split(" ", 2)
            try:
                t = dt.datetime.fromisoformat(parts[0])
            except ValueError:
                continue
            if t.tzinfo is None and t >= since and len(parts) >= 2:
                recent.append((t, parts[1]))
        if not recent:
            return ""
        t, ev = recent[-1]
        return (f"⚠ fly 的 hook 最近出錯 {len(recent)} 次（最後：{ev}，{t.strftime('%Y-%m-%d %H:%M')}）："
                "細節在 .flywheel/run/hook-errors.log")
    except Exception:  # noqa: BLE001 — 讀不到就不提醒
        return ""


def hook_stop(inp: dict) -> int:
    """記用量給 fly status、更新 lead 鎖（H-008 R4）；只有中文使用者收到英文開頭的回覆時輸出 block（T-030），
    其餘不輸出（H-001 不變式 1）。任何意外都放行、exit 0。"""
    sid = "".join(str(inp.get("session_id") or "").split())
    if sid:
        write_lead_lock(sid, "stop")  # H-008 R4：Stop 一律把鎖覆寫成自己與現在時間
    try:
        stop_check(inp)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    reasons = []
    try:
        if english_head_block(inp):
            reasons.append(ENGLISH_HEAD_REASON.split("，直接給結論")[0])
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    try:
        ab = assist_block(inp)  # H-011／T-073：回覆把關，與英文擋下合併成一個 block
        if ab:
            reasons.append(ab)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    try:
        nb = no_check_block(inp)  # T-100 R1（D-225 lead 更正）：改了程式碼卻還沒有檢查指令，擋一次
        if nb:
            reasons.append(nb)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    try:
        if asks_secret_paste(inp.get("last_assistant_message") if isinstance(inp.get("last_assistant_message"), str)
                             else last_texts(inp.get("transcript_path"))[0]) and not inp.get("stop_hook_active"):
            heads = user_heads(inp.get("transcript_path"))  # T-130 R2：理由後面接依環境可照做的一條路
            reasons.append(SECRET_REASON + "；" + secret_way(
                user_tier(assist_settings()["raw"], heads[0] if heads else None) == "新手") + "；" + SECRET_TIER_HINT)  # T-107 R2：所有等級都擋
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    try:
        fx = secret_fix_block(inp)  # T-130 R3：他這一輪貼了像密碼的內容，回覆要帶補救四步
        if fx:
            reasons.append(fx)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    try:
        sb = signup_block(inp)  # T-107 R3；T-111 R2：新手第一次教申請帳號，擋一次
        if sb:
            reasons.append(sb)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    try:
        alb = allow_block(inp)  # T-111 R3：權限被擋時叫他按允許、貼指令
        if alb:
            reasons.append(alb)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    try:
        mb = merged_block(inp)  # T-115 R2：合併後任務單沒改完成又說做好了，提醒一次
        if mb:
            reasons.append(mb)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    try:
        bb = boundary_block(inp)  # T-111 R4：越過使用者定的邊界又說完成，提醒一次
        if bb:
            reasons.append(bb)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    for g in (spec_first_block, jargon_block, inner_word_block, novice_close_block):  # T-119 R7、R6、R4；T-141 R4
        try:
            gb = g(inp)
            if gb:
                reasons.append(gb)
        except Exception as e:  # noqa: BLE001 — hook 一律放行
            log_hook_error("stop", e)
    try:
        ub = usable_first_block(inp, reasons)  # T-134 R6：新手要等別人或自己申請帳號、沒有可用版本
        if ub:
            reasons.append(ub)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    try:
        ob = open_how_block(inp)  # T-145 R1：新手交付過可以打開的東西，之後每一則收尾都重述點哪裡打開
        if ob:
            reasons.append(ob)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    for guard in (give_can_block, open_again_block, tell_both_block):  # T-147 R1、R2、R6
        try:
            gb = guard(inp)
            if gb:
                reasons.append(gb)
        except Exception as e:  # noqa: BLE001 — hook 一律放行
            log_hook_error("stop", e)
    for guard in (try_first_block, open_kind_block, tell_both_more_block, key_file_block):  # T-152 R1、R3、R2、R5（R4 只提醒，見 merge_verify_hint）
        try:
            gb = guard(inp, bool(reasons))  # 這一則已經被擋就不另算次數
            if gb:
                reasons.append(gb)
        except Exception as e:  # noqa: BLE001 — hook 一律放行
            log_hook_error("stop", e)
    for guard in (close_last_block,):  # T-155 R1（R2～R4 只提醒，見 hook_prompt）
        try:
            gb = guard(inp, reasons)
            if gb:
                reasons.append(gb)
        except Exception as e:  # noqa: BLE001 — hook 一律放行
            log_hook_error("stop", e)
    for guard in (first_path_block, first_write_block):  # T-157 R1、R2
        try:
            gb = guard(inp, reasons)
            if gb:
                reasons.append(gb)
        except Exception as e:  # noqa: BLE001 — hook 一律放行
            log_hook_error("stop", e)
    for guard in (first_cmd_block, many_ask_block):  # T-160 R1、R3
        try:
            gb = guard(inp, reasons)
            if gb:
                reasons.append(gb)
        except Exception as e:  # noqa: BLE001 — hook 一律放行
            log_hook_error("stop", e)
    for guard in (any_path_block,):  # T-163 R3
        try:
            gb = guard(inp, reasons)
            if gb:
                reasons.append(gb)
        except Exception as e:  # noqa: BLE001 — hook 一律放行
            log_hook_error("stop", e)
    for guard in (close_look_block,):  # T-163 R4
        try:
            gb = guard(inp, reasons)
            if gb:
                reasons.append(gb)
        except Exception as e:  # noqa: BLE001 — hook 一律放行
            log_hook_error("stop", e)
    try:
        rb = resume_block(inp)  # T-083：新對話第一則沒交代上次做到／接著做，併進同一個 block
        if rb:
            reasons.append(rb)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    try:
        qb = reask_block(inp)  # T-104：重問使用者已答的事，擋一次並附他的原話
        if qb:
            reasons.append(qb)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    try:
        lb = lead_name_block(inp)  # T-103 R4：非 lead 第一則沒帶 lead 名稱
        if lb:
            reasons.append(lb)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    try:
        rpb = report_block(inp)  # T-127（D-258）：report=milestone 時 lead 轉述子 session 進度，擋一次
        if rpb:
            reasons.append(rpb)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("stop", e)
    if reasons == [ENGLISH_HEAD_REASON.split("，直接給結論")[0]]:
        print(json.dumps({"decision": "block", "reason": ENGLISH_HEAD_REASON}, ensure_ascii=False))
    elif reasons:
        print(json.dumps({"decision": "block", "reason": "；".join(reasons) + "。直接給結論，不要提到提醒或檢查"}, ensure_ascii=False))
    else:
        open_turn_end(inp)  # T-145 R2：沒被擋＝這一輪收尾了
    return 0


ENGLISH_HEAD_REASON = "回覆開頭是英文：請用使用者的語言重寫這則回覆，直接給結論，不要提到提醒或 hook"
CJK_RE = re.compile(r"[\u3040-\u30ff\u3400-\u4dbf\u4e00-\u9fff\uac00-\ud7af\uf900-\ufaff]")
ENG_RUN_RE = re.compile(r"[A-Za-z][A-Za-z'’-]*(?:[\s,.:;!?\"()]+[A-Za-z][A-Za-z'’-]*){3}")
NOT_PROSE_RES = [re.compile(r"(?s)```.*?(```|\Z)"), re.compile(r"`[^`\n]*`"), re.compile(r"\w+://\S+"),
                 re.compile(r"\S*[/\\]\S*"), re.compile(r"\b[\w-]+\.[A-Za-z0-9]{1,5}\b")]


ENG_WORD_RE = re.compile(r"[A-Za-z][A-Za-z'’-]*")


def prose(text: str) -> str:
    """去掉程式碼區塊、反引號、網址、路徑與檔名，只留文字（T-030）。"""
    for r in NOT_PROSE_RES:
        text = r.sub(" ", text)
    return text


def english_head(text: str) -> bool:
    """前 2 個非空行（去掉非文字後）有 ≥4 個連續英文單字（T-030）。"""
    head = [ln for ln in prose(text).splitlines() if ln.strip()][:2]
    return any(ENG_RUN_RE.search(ln) for ln in head)


def all_english(text: str) -> bool:
    """去掉非文字後完全沒有中日韓字、且有 ≥3 個英文單字（T-032：「Keep it to 3 lines.」被數字切斷）。"""
    t = prose(text)
    return not CJK_RE.search(t) and len(ENG_WORD_RE.findall(t)) >= 3


def entry_text(d: dict, role: str) -> "str | None":
    """對話紀錄一行若是主對話中 role 的文字訊息，回傳文字；tool_result、isMeta、sidechain、沒有文字回 None。"""
    msg = d.get("message")
    if d.get("type") != role or d.get("isSidechain") or d.get("isMeta") or not isinstance(msg, dict):
        return None
    c = msg.get("content")
    if isinstance(c, str):
        return c if c.strip() else None
    if not isinstance(c, list):
        return None
    parts = [b.get("text") for b in c if isinstance(b, dict) and b.get("type") == "text" and isinstance(b.get("text"), str)]
    return "\n".join(parts) if parts and "".join(parts).strip() else None


def last_texts(path) -> tuple:
    """從對話紀錄尾端找最後一則 assistant 文字與最後一則 user 文字；讀不到時對應值為 None。"""
    try:
        p = Path(path)
        size = p.stat().st_size
        with p.open("rb") as f:
            f.seek(max(0, size - TAIL_BYTES))
            tail = f.read()
    except (OSError, TypeError, ValueError):
        return None, None
    asst = user = None
    for raw in reversed(tail.split(b"\n")):
        if not raw.strip():
            continue
        try:
            d = json.loads(raw)
        except ValueError:
            continue
        if not isinstance(d, dict):
            continue
        if asst is None:
            asst = entry_text(d, "assistant")
        if user is None:
            user = entry_text(d, "user")
        if asst is not None and user is not None:
            break
    return asst, user


def hook_on(key: str) -> bool:
    """project.json 的 hooks 開關；只有明確寫 false 才關（A-3：既有規則要求英文回覆等情況讓位）。"""
    h = project().get("hooks")
    return not (isinstance(h, dict) and h.get(key) is False)


def english_head_block(inp: dict) -> bool:
    """中文（中日韓）使用者＋回覆前 2 行英文或整則沒有中日韓字時回 True；stop_hook_active、hooks.english_guard 為 false、
    或專案有英文回覆規則而讓位（D-110）時一律 False。"""
    if inp.get("stop_hook_active") or not hook_on("english_guard") or english_guard_yields():
        return False
    asst, user = last_texts(inp.get("transcript_path"))
    last = inp.get("last_assistant_message")
    if isinstance(last, str):
        asst = last
    elif last is not None:
        return False
    return isinstance(asst, str) and isinstance(user, str) and bool(CJK_RE.search(user)) and (english_head(asst) or all_english(asst))


def budget_num(b: dict, key: str, default, lo, hi):
    v = b.get(key)
    return v if isinstance(v, (int, float)) and not isinstance(v, bool) and lo < v <= hi else default


def budget_dict() -> dict:
    b = project().get("budget")
    return b if isinstance(b, dict) else {}


def stop_check(inp: dict) -> int:
    n = context_tokens(inp.get("transcript_path"))
    if n is None:
        return 0
    pct = n / budget_num(budget_dict(), "context_tokens", 200000, 0, 10 ** 8)
    try:
        run_file("usage.json").write_text(json.dumps(
            {"percent": round(pct * 100), "tokens": n, "session": str(inp.get("session_id") or ""),
             "at": dt.datetime.now().isoformat(timespec="seconds")}), encoding="utf-8")
    except OSError:
        pass
    return 0


def switch_reminder(inp: dict) -> str:
    """source=compact 且壓縮次數到門檻時的換線提醒；否則空字串（H-001 不變式 3、R7）。
    門檻預設 0＝不提醒；0 或不合法值（budget_num 回預設）都不提醒。"""
    if inp.get("source") != "compact":
        return ""
    k = budget_num(budget_dict(), "switch_after_compacts", 0, 0, 10 ** 6)
    if not k:
        return ""
    n = compact_count(inp.get("transcript_path"))
    if n < k:
        return ""
    return f"這段對話已壓縮 {n} 次。做完手上這一步後依 fly-handoff 交接並換線。"


OLD_SELF_LINE = "換線進行中，你是舊對話：照 fly-handoff「換線」做完第 5～7 步，不要接手、不要把換線待接改回（無）。"
SAVE_BEFORE_LINE = "快要自動壓縮，這段還沒寫檔：先把進度寫進任務單交接區與 STATE，再繼續。"
SAVE_AFTER_LINE = "上一段壓縮前沒有寫檔：先照 resume 核對檔案，摘要裡有、檔案裡沒有的進度先寫回檔案，再繼續。"
SAVE_AT = 0.85  # 用量到壓縮窗的 85% 提醒先寫檔（compact-switch B-1）


def switching_self(sid: str) -> bool:
    """「換線待接」的舊對話 ID 等於本段 ID：本段是換線中的舊對話（compact-switch 不變式 7）。"""
    m = re.search(r"舊對話 ID[：:][ \t]*(\S+)", pending_handoff())
    return bool(sid and m and norm_sid(m.group(1)) == norm_sid(sid))


def cycle_starts(path) -> list:
    """每個壓縮週期的起點時間：紀錄檔第一筆有時間的紀錄，加上每個 compact_boundary 的時間。讀不到回空清單。"""
    out = []
    try:
        with Path(path).open("rb") as f:
            for raw in f:
                if out and b"compact_boundary" not in raw:
                    continue
                try:
                    d = json.loads(raw)
                except ValueError:
                    continue
                if not isinstance(d, dict):
                    continue
                t = parse_ts(d.get("timestamp")) if d.get("timestamp") else None
                if t is None:
                    continue
                if not out or (d.get("type") == "system" and d.get("subtype") == "compact_boundary"):
                    out.append(t)
    except (OSError, TypeError, ValueError):
        return []
    return out


def cycle_saved(start: dt.datetime) -> bool:
    """這個週期有沒有寫檔：STATE.md 或任一張「進行中」任務單的修改時間 ≥ 週期起點。讀不到檔案時間當有寫（不擋）。"""
    files = [STATE / "STATE.md"] + [t["path"] for t in items("tasks") if field(t["text"], "狀態") == "進行中"]
    try:
        return any(p.exists() and p.stat().st_mtime >= start.timestamp() for p in files)
    except (OSError, ValueError, OverflowError):
        return True


def wan(n) -> str:
    return f"{round(n / 10000, 1):g}"


def context_advice(inp: dict, event: str) -> tuple:
    """壓縮與換線的協調（specs/compact-switch.md 決策表）：回傳（continue／save／switch, 一行文字）。
    event 是 prompt 或 session-start；本事件不負責說的優先序回傳空文字。任何意外都當 continue（不變式 9）。"""
    try:
        if switching_self(this_session_id(inp)):  # 優先 1
            return "switch", OLD_SELF_LINE if event == "session-start" else ""
        if event == "session-start":
            rem = switch_reminder(inp)  # 優先 3
            if rem:
                return "switch", rem
        b = budget_dict()
        w = budget_num(b, "context_tokens", 200000, 0, 10 ** 8)
        t = budget_num(b, "switch_at_tokens", 0, 0, 10 ** 8)
        use = load_json(RUN / "usage.json", {})
        used = use.get("tokens") if isinstance(use, dict) else None
        used = used if is_int(used) else None
        if t and t < w and used is not None and used >= t:  # 優先 4
            return "switch", (f"用量約 {wan(used)} 萬，已到本 repo 的換線門檻 {wan(t)} 萬。"
                              "做完手上這一步後依 fly-handoff 交接並換線。") if event == "prompt" else ""
        path = inp.get("transcript_path")
        if event == "prompt" and used is not None and used >= SAVE_AT * w:  # 優先 5
            starts = cycle_starts(path)
            if not starts or cycle_saved(starts[-1]):
                return "continue", ""
            mark = {"session": str(inp.get("session_id") or ""), "compacts": len(starts) - 1}
            said = load_json(RUN / "advice.json", {})
            if isinstance(said, dict) and said.get("said") and all(said.get(k) == v for k, v in mark.items()):
                return "continue", ""
            run_file("advice.json").write_text(json.dumps(dict(mark, said=True)), encoding="utf-8")
            return "save", SAVE_BEFORE_LINE
        if event == "session-start" and inp.get("source") == "compact":  # 優先 6
            starts = cycle_starts(path)
            if len(starts) >= 2 and not cycle_saved(starts[-2]):
                return "save", SAVE_AFTER_LINE
    except Exception as e:  # noqa: BLE001 — 協調失敗一律繼續，不擋
        log_hook_error(event, e)
    return "continue", ""


def hook_permission() -> int:
    """每次跳出確認時記一行（H-002 成功指標）。不輸出、一律 exit 0，不影響放行與否。"""
    try:
        tool = " ".join(str(hook_input().get("tool_name") or "?").split())
        with open(run_file("prompts.log"), "a", encoding="utf-8") as f:
            f.write(f"{dt.datetime.now().isoformat(timespec='seconds')}\t{tool}\n")
    except Exception as e:  # 計數失敗不能擋住使用者的確認
        log_hook_error("permission", e)
    return 0


def prompts_last_7_days() -> "int | None":
    p = RUN / "prompts.log"
    if not p.exists():
        return None
    since = dt.datetime.now() - dt.timedelta(days=7)
    n = 0
    for ln in read(p).splitlines():
        try:
            if dt.datetime.fromisoformat(ln.split("\t")[0]) >= since:
                n += 1
        except ValueError:
            continue
    return n


SESSIONS_KEEP = 50
NO_HOOK_WARN_EXEMPT = ("hook", "bootstrap", "install", "uninstall")


def record_session(inp: dict):
    """session-start 記下這段對話的 id（H-006）。失敗不影響 hook 的輸出與結束碼。"""
    sid = "".join(str(inp.get("session_id") or "").split())
    if not sid:
        return
    try:
        p = run_file("sessions.txt")
        lines = [ln for ln in read(p).splitlines() if ln.strip()]
        lines.append(f"{dt.datetime.now().isoformat(timespec='seconds')} {sid}")
        p.write_text("\n".join(lines[-SESSIONS_KEEP:]) + "\n", encoding="utf-8")
    except Exception as e:  # noqa: BLE001 — 紀錄失敗不能影響 hook
        log_hook_error("session-start", e)


def unsaved_lines() -> list:
    """未推送的提醒（H-008 R3、D-057）；未提交改由 dirty_line 印一行（T-027）。git 不可用、沒有上游或指令失敗時略過。"""
    out = []
    try:
        n = git_out("rev-list", "--count", "@{u}..HEAD")
        if n and n.isdigit() and int(n) > 0:
            out.append(f"⚠ 有 {int(n)} 個提交還沒推上去：先推送")
    except Exception as e:  # noqa: BLE001 — 偵測失敗就不提醒，不能影響 hook
        log_hook_error("session-start", e)
    return out


SS_CHECK_TIMEOUT = 30


def check_fast_line() -> str:
    """開場跑 commands.check_fast 的紅綠燈（E2：模型自己跑 0/5）。沒設回空字串；例外記錄後回空字串。"""
    try:
        cmd = (project().get("commands") or {}).get("check_fast", "")
        if not cmd:
            return ""
        r = run_tree(cmd, SS_CHECK_TIMEOUT)
        if r is None:
            return "快速檢查超時，請手動執行"
        return "快速檢查：綠" if r.returncode == 0 else f"快速檢查：紅（exit {r.returncode}）"
    except Exception as e:  # noqa: BLE001 — 不能擋開場
        log_hook_error("session-start", e)
        return ""


SOURCE_EXTS = {"py", "js", "ts", "tsx", "jsx", "go", "rs", "java", "kt", "rb", "php", "cs", "swift",
               "c", "cc", "cpp", "h", "sh"}  # paths.source 沒填時的退回清單（T-072）
SOURCE_SKIP_DIRS = {"node_modules", "dist", "build", "venv"}  # 加上所有以 . 開頭的目錄（含 .flywheel、.venv）


def has_fallback_source() -> bool:
    """專案根目錄與第二層（略過隱藏目錄與 SOURCE_SKIP_DIRS）有沒有常見副檔名的原始碼檔（T-072）。"""
    def is_src(p: Path) -> bool:
        return p.is_file() and p.suffix[1:].lower() in SOURCE_EXTS
    for p in ROOT.iterdir():
        if p.name.startswith("."):
            continue
        if is_src(p):
            return True
        if p.is_dir() and p.name not in SOURCE_SKIP_DIRS and any(is_src(q) for q in p.iterdir()):
            return True
    return False


NEW_PROJECT_CHECK_LINE = ("這個專案還沒有檢查指令：這一回合先自己設一個能跑的（例如跑一次主程式或最小測試），"
                          "寫進 .flywheel/project.json 的 commands.check，不叫使用者填" + SET_CHECK_HINT)  # T-100 R1（D-225）、T-103 R1
INSTALL_ONLY = {".claude", ".flywheel", ".git", ".gitattributes", ".gitignore", "AGENTS.md", "CLAUDE.md", ".mcp.json"}


def brand_new_project() -> bool:
    """根目錄除了 fly 安裝帶來的檔案（INSTALL_ONLY）什麼都沒有＝全新空專案（T-100 R1，X6 empty 夾具）。"""
    return not any(p.name not in INSTALL_ONLY for p in ROOT.iterdir())


def no_check_line() -> str:
    """commands.check 空、且有原始碼檔時的開場提示（T-071 R1、X6 S02）；其他回空字串。
    paths.source 有值只看它；空或沒有這個鍵改用退回清單（T-072）。"""
    try:
        cfg = project()
        if (cfg.get("commands") or {}).get("check"):
            return ""
        globs = (cfg.get("paths") or {}).get("source") or []
        found = any(p.is_file() for g in globs for p in ROOT.glob(g)) if globs else has_fallback_source()
        if not found:
            return NEW_PROJECT_CHECK_LINE if brand_new_project() else ""  # T-100 R1（D-225）：全新空專案也提示
        return "還沒有檢查指令：先在 project.json 填 commands.check（最少跑一次主程式或測試），之後 fly check 才算數；這一回合自己設好，不叫使用者填" + SET_CHECK_HINT
    except Exception as e:  # noqa: BLE001 — 不能擋開場
        log_hook_error("session-start", e)
        return ""


def dirty_line() -> str:
    """git 工作區有未提交或未追蹤的檔案時的提示（E2）；非 git 目錄、還沒有任何 commit 或 git 失敗回空字串。"""
    if git_out("rev-parse", "--verify", "-q", "HEAD") is None:  # 全新專案：檔案本來就都還沒提交（T-027）
        return ""
    st = git_out("status", "--porcelain", "--", ":(exclude).flywheel/run")
    if not st:
        return ""
    return f"工作區有 {len(st.splitlines())} 個未提交的檔案：交接可能沒寫到，先 `git status` 確認"


OWN_RULES_LINE = ("專案自己的規則（CLAUDE.md／AGENTS.md 區塊外）優先於 fly：衝突時照專案的，"
                  "這輪就在 `OQ.md` 加一列：規則原句｜fly 的做法｜這次照專案的")  # X4 記 OQ 47%：給可照做的格式（T-035）
ENGLISH_YIELD_LINE = "已偵測到英文回覆規則：英文擋下已自動停用，照專案規則用英文回覆，並在 `OQ.md` 記一列"  # D-110
ENGLISH_FORCED_LINE = "english_guard 設為 true，仍會擋英文；若要照專案規則，改成 auto"  # D-112
COMMIT_WORDS = ("commit", "提交")
HOOKS_OFF_LINE = "可能要關 fly 的 hook：`project.json` 的 hooks.english_guard／hooks.prompt_reminders 設 false，並記 OQ"
ENGLISH_WORDS = ("英文", "english")
REPLY_WORDS = ("回覆", "回答", "回應", "回話", "對話", "溝通", "語言", "reply", "respond", "answer", "language",
               "communicat", "speak", "talk", "write to me")
ASK_FIRST_WORDS = ("先問我", "ask me first")


def outside_rules() -> str:
    """CLAUDE.md、AGENTS.md 去掉 fly 區塊與 `@AGENTS.md` 行後的內容（D-107）。"""
    return "\n".join(AT_AGENTS.sub("", BLOCK_RE.sub("\n", read(ROOT / n))) for n in ("CLAUDE.md", "AGENTS.md"))


def has_english_reply_rule(outside: str) -> bool:
    """同一行同時有（英文／english）與回覆類詞（D-107）。"""
    return any(any(w in ln for w in ENGLISH_WORDS) and any(w in ln for w in REPLY_WORDS) for ln in outside.lower().splitlines())


def english_guard_value():
    """`hooks.english_guard`：true 一律擋、false 關、"auto"（預設；沒寫或其他值也照 auto）有英文回覆規則就讓位（D-112）。"""
    h = project().get("hooks")
    v = h.get("english_guard", "auto") if isinstance(h, dict) else "auto"
    return v if valid_guard(v) else "auto"


def valid_guard(v) -> bool:
    return v is True or v is False or v == "auto"


def english_guard_yields() -> bool:
    """english_guard 為 auto 且區塊外有英文回覆規則時，英文擋下讓位（D-110、D-112）；讀檔失敗不讓位。"""
    if english_guard_value() != "auto":
        return False
    try:
        return has_english_reply_rule(outside_rules())
    except Exception as e:  # noqa: BLE001 — 判斷失敗照原本的擋法
        log_hook_error("stop", e)
        return False


CMD_PREFIXES = ("make", "npm", "pnpm", "yarn", "npx", "pytest", "python -m pytest", "python3 -m pytest", "tox", "cargo",
                "go test", "go vet", "bundle exec", "rake", "./gradlew", "gradle", "mvn", "dotnet test", "composer", "deno")
BACKTICK_RE = re.compile(r"`([^`\n]+)`")


def project_cmd_line(outside: str) -> str:
    """區塊外反引號內的測試／檢查指令（最多 3 個）：提示照字面跑、不換成等效指令（X4 core-c-2，T-038）；沒有回空字串。"""
    cmds = []
    for m in BACKTICK_RE.finditer(outside):
        c = m.group(1).strip()
        if any(c == p or c.startswith(p + " ") for p in CMD_PREFIXES) and c not in cmds:
            cmds.append(c)
    if not cmds:
        return ""
    return "專案指定的指令照字面跑：" + "、".join(f"`{c}`" for c in cmds[:3]) + "，不換成等效指令"


def reply_english_prefix() -> str:
    """區塊外有英文回覆規則（D-107）且 english_guard 不是 true 時，最後一行前加的字（T-038、D-116）；讀檔失敗回空字串。"""
    try:
        return "回覆用英文（專案規則）：" if english_guard_value() is not True and has_english_reply_rule(outside_rules()) else ""
    except Exception as e:  # noqa: BLE001 — 不能擋開場
        log_hook_error("session-start", e)
        return ""


def commit_rule_line(outside: str) -> str:
    """區塊外第一行含 commit／提交 的規則：提示 commit 訊息照專案（R-f，T-035）；沒有回空字串。"""
    for ln in outside.splitlines():
        if any(w in ln.lower() for w in COMMIT_WORDS):
            return f"commit 訊息照專案規則（例：{ln.strip().lstrip('-*#> ').strip()[:40]}）"
    return ""


def own_rules_lines() -> list:
    """CLAUDE.md／AGENTS.md 在 fly 區塊外有內容時提醒既有規則優先；有 commit 規則時接著提示；
    英文回覆規則且英文擋下讓位時說已停用（D-110），否則像是要求英文回覆、先問我時提示關 hook（X4，T-034）。
    關鍵字判斷，寧可多提示；讀檔失敗記錄後回空清單。"""
    try:
        outside = outside_rules()
        if not outside.strip():
            return []
        out = [OWN_RULES_LINE] + [ln for ln in (commit_rule_line(outside), project_cmd_line(outside)) if ln]
        if has_english_reply_rule(outside):
            g = english_guard_value()
            out += [ENGLISH_YIELD_LINE] if g == "auto" else [ENGLISH_FORCED_LINE] if g is True else []
        if any(w in outside.lower() for w in ASK_FIRST_WORDS):
            out.append(HOOKS_OFF_LINE)
        return out
    except Exception as e:  # noqa: BLE001 — 不能擋開場
        log_hook_error("session-start", e)
        return []


AUTONOMY_NAMES = (("branch", "開分支"), ("b_decisions", "B 級決策"), ("merge", "驗收後合併"), ("retro", "每輪檢討"))


def autonomy_line() -> str:
    """`autonomy` 為 true 的環節：開場提醒已授權、不再重問（T-043、D-130）；全為 false 或格式不對回空字串。
    新手讀有效值（H-011 R1）；一般只列明寫 true 的，輸出與改版前相同（H-011 不變式 1）。"""
    st = assist_settings()
    au = st["autonomy"] if st["level"] == "新手" else project().get("autonomy")
    on = [n for k, n in AUTONOMY_NAMES if isinstance(au, dict) and au.get(k) is True]
    return "已授權（不用再問）：" + "、".join(on) if on else ""


ASSIST_LEVELS = {"新手": {"questions": 1, "lines": 6, "autonomy": {"branch": True, "b_decisions": True, "merge": True, "retro": True}},
                 "一般": {"questions": 3, "lines": 12, "autonomy": {"branch": False, "b_decisions": True, "merge": False, "retro": False}}}
KIT_WORDS = ("INBOX", "OQ", "commit", "push", "branch", "分支", "hook", "skill", "session", "lead", "任務單", "假設卡",
             "STATE", "DECISIONS", "GLOSSARY", "KNOWHOW", "LEDGER", "check", "fly ", "副本試轉")
ASSIST_REMINDER = ("新手：只有方向、範圍、不可逆、花錢才停下來問；技術選擇自己定、事後一句話說；不問只是確認的事（做好了直接接著做）；"
                   "要問就問只有他知道的事（例：平常怎麼打開檔案）；最多 {q} 題、{n} 行內")
NOVICE_KEY_LINE = ("缺金鑰或外部帳號時：先交今天就能用的版本（替身或手動版，標明），一句話說之後怎麼接；"
                   "金鑰只寫「" + "你拿到後自己放進 <檔名>，或用我開的金鑰表單" + "」，正文與收尾行『還差』都不寫「給我／貼回來／傳到對話／交給我」；"
                   "不叫他等別人回來或自己去申請帳號才有得用")  # T-134 R4、R6：寫第一版草稿之前就要知道（被擋的草稿也算）
MORE_HELP_WORDS = ("看不懂", "聽不懂", "講太多", "太長", "太專業")
LESS_HELP_WORDS = ("術語直接講", "我會寫程式", "講專業一點", "不用講那麼白")
ASSIST_WORD_LINES = {
    ("一般", "weaker"): "使用者在調輔助強度：把 project.json 的 assist 改成新手，記一筆 DECISIONS，回一句『已改成更白話、更短，可以叫我改回來』",
    ("新手", "stronger"): "使用者在調輔助強度：把 project.json 的 assist 改成一般，記一筆 DECISIONS，回一句『已改成一般，可推翻』",
    ("新手", "weaker"): "使用者在調輔助強度：維持新手，把這次記進 GLOSSARY 程度表的證據，回覆更短"}


def assist_settings() -> dict:
    """輔助強度的有效值（H-011 R1）：等級預設只補沒寫或不合法的個別鍵；不認得的等級當一般（known False）。"""
    cfg = project()
    raw = cfg.get("assist")
    known = "assist" not in cfg or raw in ("新手", "一般", "熟手")
    level = "新手" if raw == "新手" else "一般"
    d = ASSIST_LEVELS[level]
    b = budget_dict()
    q = b.get("questions_per_turn")
    q = q if isinstance(q, int) and not isinstance(q, bool) and 1 <= q <= 3 else d["questions"]
    n = b.get("reply_max_lines")
    n = n if isinstance(n, int) and not isinstance(n, bool) and 1 <= n <= 40 else d["lines"]
    au = cfg.get("autonomy")
    au = au if isinstance(au, dict) else {}
    auto = {k: au[k] if isinstance(au.get(k), bool) else v for k, v in d["autonomy"].items()}
    return {"level": level, "raw": raw, "known": known, "questions": q, "lines": n, "autonomy": auto}


def assist_line() -> str:
    """session-start 的輔助強度行：新手一行、不認得的值一行、其他空字串（H-011 R1 例 4）。"""
    st = assist_settings()
    if not st["known"]:
        return f"輔助強度的值「{st['raw']}」看不懂，先用一般：開工時跟使用者說一次，請他說要新手還是一般"
    if st["level"] != "新手":
        return ""
    return (f"輔助強度：新手（一次最多問 {st['questions']} 題、回覆 {st['lines']} 行內、內部用語只放在白話後的括號裡、"
            "不問只是確認的事、只有方向、範圍、不可逆、花錢的事才停下來問）")


def kit_words() -> list:
    """KIT_WORDS 減去 GLOSSARY 程度表標「懂」的詞（H-011 R3）；詞格取「（」前的字，也比對括號裡的字。"""
    known = set()
    sec = read(STATE / "GLOSSARY.md").split("## 使用者程度", 1)
    for ln in (sec[1].splitlines() if len(sec) > 1 else []):
        cells = [c.strip() for c in ln.strip().strip("|").split("|")] if ln.strip().startswith("|") else []
        if len(cells) >= 2 and cells[1] == "懂":
            known |= {w.strip().lower() for w in re.split(r"[（()）]", cells[0]) if w.strip()}
    return [w for w in KIT_WORDS if w.strip().lower() not in known]


PAREN_RE = re.compile(r"（[^（）\n]*）|\([^()\n]*\)")


QUESTION_RE = re.compile(r"[？?]+(?![A-Za-z0-9=&_%/.-])")
ASCII_PATH_RE = re.compile(r"(?:[!->@-~]|\?(?=[!-~]))*[/\\](?:[!->@-~]|\?(?=[!-~]))*")  # ? 後面接 ASCII 才算路徑的一部分：「a/b?」句尾問號照算


Q_CELL_RE = re.compile(r"(?<=\|)[ \t]*[？?]+[ \t]*(?=\|)")  # 表格裡整格只有問號：留給他填的空格
Q_HEAD_RE = re.compile(r"\*\*[^*\n]{1,30}[？?]\*\*(?=[ \t]*[^\s？?*|])")  # 粗體小標題：同一行後面接著答案（自問自答）
Q_LABEL_RE = re.compile(r"(?<=[點按選])(?:一下|選)?[「『][^「」『』\n]{1,24}[」』]")  # 點「東西很多？一次加入整份清單」：畫面上的按鈕、標籤名稱
Q_SEND_RE = re.compile(r"(?:傳|轉|寄|貼|發|問)(?:這段|這封|這則|下面|以下|給|他|她|對方|學校|組長|老闆|主管|廠商|客服|家長|客人)[^\n]*[：:]\s*$")  # 「可以直接傳這段：」


def question_quoted_out(text: str) -> str:
    """T-145 R4（S03-3）：引用給別人的信——上一個有字的行說要傳／寄／問給誰（冒號結尾），接著整行用「…」包住或 `>` 開頭的引文，
    裡面的問號是替他寫給別人的，不是在問他。給他照著回的一句（同一行的「回：『…』」）、前面沒說要傳給誰的引號行照舊算。"""
    out, cue, inside = [], False, ""
    for ln in text.splitlines():
        t = ln.strip()
        if inside:  # 跨行的引文，到收尾引號為止
            if inside in t:
                inside = ""
            out.append("")
            continue
        quoted = t.startswith(">") or (len(t) > 2 and t[0] in "「『" and t[-1] in "」』")
        opened = cue and len(t) > 1 and t[0] in "「『" and {"「": "」", "『": "』"}[t[0]] not in t
        if cue and (quoted or opened):
            inside = {"「": "」", "『": "』"}[t[0]] if opened else ""
            out.append("")
            continue
        if t:
            cue = bool(Q_SEND_RE.search(t))
        out.append(ln)
    return "\n".join(out)


def question_strip(text: str) -> str:
    """T-145 R4（第十四輪 S10-4、S10-9、S02-1、S03-3、S03-7、S10-8）：不是在問他的問號先拿掉——表格裡當填空的「？」、
    自問自答的粗體小標題、按鈕名稱、引用給別人的信。真的問句（行尾的粗體問句、表格裡寫成句子的問題、直接問他的話）照算。"""
    if not isinstance(text, str):
        return text
    text = Q_LABEL_RE.sub(" ", Q_HEAD_RE.sub(" ", Q_CELL_RE.sub(" ", text)))
    return question_quoted_out(text)


def question_count(text: str) -> int:
    """題數＝程式碼外以問號結尾的句子（D-150）：句中問號（如 a?b=1）不算；路徑只去 ASCII 部分，「爸爸/媽媽嗎？」照算（T-073）。"""
    text = question_strip(text)  # T-145 R4
    for r in NOT_PROSE_RES[:3]:
        text = r.sub(" ", text)
    text = NOT_PROSE_RES[4].sub(" ", ASCII_PATH_RE.sub(" ", text))
    return len(QUESTION_RE.findall(text))


SETUP_ASK_REASON = ("別叫使用者按允許、改設定或貼指令；別叫他自己動手：改交網頁連結、手機能開的單一檔案，或貼在對話裡的表格；"
                    "一句話說之後由你在那台裝置放好")  # T-091 R2（D-216）
SETUP_MAX_BLOCKS = 2  # T-091 R2：同一 session 最多擋 2 次，第 3 次放行
# T-082（D-211）：不再逐類列句型。主判斷是「對使用者下的動手指令」：子句有使用者端的操作動詞（_OP_RE），
# 而且是對他說的（主詞是你／您、有請／麻煩／記得這類標記、或沒寫主詞的祈使句，語序不限，條件句後面的子句也算）。
_OP_RE = re.compile(
    r"(?<![0-9０-９一二三四五六七八九十兩幾重地優缺觀特終起焦弱盲景標])點(?!心|數|半|多|子|餐)|按(?!照|時|期|摩|讚|下來)|勾|(?<![挑篩])選(?!項|單|擇題|手|舉)"
    r"|打開|開啟|開(?=\s*[A-Za-z「『]|終端|命令|設定|檔案|資料夾|視窗|cmd|powershell)|關掉|關閉|關起來"
    r"|(?<![修更])改(?!價|版|善|變|進|天|期|過)|設(?=成|為|定成|定為|好|一下|起來)|執行(?!完|結果|中)|跑(?!完)|輸入|鍵入|打(?=\s*[A-Za-z/「『`]|指令|命令)"
    r"|找(?!不|得|到了|你|我)|搬|拖|複製|拷貝|貼|存(?=到|進|在|檔)|放(?=到|進|過去|上去|回去)|下載(?!按鈕|鍵|連結|頁|區|的|好了|完|次數)|解壓縮|上傳|傳(?=上來|上去|給我|到|進)|安裝|裝(?=上|好|一下|起來)|加(?=上|入|進)|新增|登入|授權|允許|開放"
    r"|給(?=我|Claude|claude|AI)[^，。]{0,12}(權限|存取|讀取)|allow|\brun\b|click|press|\btap\b|(?<![A-Za-z])cd(?![A-Za-z])|進到|進入", re.I)
# 取用交付物或回話不算動手：點連結、就能打開、打開看一下
_CONSUME_RE = re.compile(r"(點兩下|雙擊|按兩下|連點兩下)[^，。]{0,24}?(就|即可|便)(會|能|可以)?(打開|開啟|開|用|使用|看到)"  # T-105 R3：點兩下交付物就會打開＝取用
                         r"|(點|按|打開|開)(一下|開)?[^，。]{0,6}(連結|網址|link|網頁)|(就|才)(能|可以|會)?(打開|點開|開|看到?)|(能|可以)(打開|點開|看到?)|(打開|點開|開)(來)?(看|檢查|確認)|打得開|點得開|點開連結", re.I)
_BANG_RE = re.compile(r"(?:(?<=\s)|^)[!！]\s*(?=[a-z][\w.-]*(\s|$))", re.M)
_MARK_RE = re.compile(r"請|麻煩|記得|別忘|不要忘|幫我|要你|需要你|讓你|得先|必須|要先|需要先|接下來|下一步")
_LEAD_RE = re.compile(r"^(先|再|然後|接著|等一下|待會|之後|最後|現在|只要|直接|也|下次|以後|這次|那就|就)+")
_COND_RE = re.compile(r"^(如果|要是|假如|萬一|當|等(?!一下)|一旦)|(時|的時候|的話|之前|之後|以後|後)$")
_TEACH_RE = re.compile(r"(之後|以後|下次|哪天|平常|有空)[^，。]{0,8}(想|要|需要)|想[^，。]{0,10}的話|需要[^，。]{0,8}(時|的時候|的話)")
_STRONG_RE = re.compile(r"allow|允許|權限|核准|permission|終端|命令列|cmd|powershell|指令|settings|設定檔|\.json|資料夾|檔案|硬碟|桌面|[A-Za-z]:|[A-Z] ?槽|git|npm|pip|python", re.I)
_YOU_NOT_IMP = re.compile(r"^(你|您|妳)(剛剛|剛才|之前|上次|也)?(說|提到|問|寫|想|希望|打算|有沒有|是不是|會|可以|能|的|已經|應該)")
_AI_RE = re.compile(r"^(我|Claude|claude|AI|助理|助手|這個程式|工具|系統|它)")
SETUP_NEG_RE = re.compile(r"不會叫|不會要|不用|不必|不需要|無需|別(?!忘)|不要(?!忘)")
_DONE_RE = re.compile(r"已經|(?<!可)已(?!讀)|過了|[跑做試]過|執行過|(?<!就)完了|(?<!就)完成了|[修改弄裝設]好了")
_OTHER_RE = re.compile(r"(店長|店員|老闆|客人|顧客|員工|同事|主管|系統|管理員|測試|程式|他們|他|她|它|會計|出納|工程師|廠商|設計師|老師|家人|小(?!心|時|於|一|點|朋友|孩|型|費|計|字|數|標|視窗)[\u4e00-\u9fff])")
# T-082 第五次退回：整句否定（你不用做任何事）、AI 接手（由我、我來）、動詞後接了／過＝已做完
_NEG_SENT_RE = re.compile(r"(你|您|妳)?(不用|不必|不需要|無需|免)(你|您|妳)?[^，。]{0,8}(做|動手|任何|處理|操作|管|自己|[打開按點改設裝執跑])|不需要(你|您|妳)|免(?!費|稅|責|疫)[^，。]{0,4}(動手|操作|設定|安裝)")
_REQ_CLAUSE_RE = re.compile(r"\s*(請|麻煩)(你|您|妳)")  # T-107 R7：手機不用裝，請你在電腦下載安裝檔
_AI_TAKE_RE = re.compile(r"由我|我來|交給我|我會|我幫(你|您|妳)|讓我來")
_SELF_RE = re.compile(r"(你|您|妳)自己[^，。]{0,12}?(放|下載|解壓縮|搬|拖|存|裝|安裝|複製)")  # T-107 R5：叫他自己放、自己下載
_CARRY_RE = re.compile(r"^(也|並|還|又|再|然後|接著|順便|同時)")
_LABEL_NOUN_RE = re.compile(r"(方式|方法|步驟|位置|流程|說明|結果|狀態|路徑|地方|時間|頁面|入口|項目|教學|指南|清單|紀錄|記錄|範例|的)$")
_LABEL_RE = re.compile(r"^\s*[\u4e00-\u9fff]{1,6}[：:]\s*")
# T-097 R1：三種不算叫他動手。(a) 報進度、報被權限擋下；(b) 請他把只有他有的資料貼進對話；(c) 他自己問按哪裡（在 assist_block 判斷）
_REPORT_RE = re.compile(r"被權限擋|(要|需要|得)(你|您|妳)(的)?(同意|允許|核准)才(能|可以|會)|(就|只好)?先停(下來)?了|(你|您|妳)(點頭|同意|說好|說可以)(後|之後|以後)?才")
_PASTE_RE = re.compile(r"(貼|複製|傳|拖|丟|打|寫|告訴)[^，。]{0,10}(給我|到這裡|在這裡|進來|過來|上來|到對話|進對話|對話裡|在對話)")
_PASTE_STRONG_RE = re.compile(r"allow|允許|權限|核准|permission|終端|命令列|cmd|powershell|指令|settings|設定檔|\.json|git|npm|pip|python|[A-Za-z]:\\|這一?行|這段|enter|回車", re.I)  # 貼我給的指令不算他的資料
_WHERE_ASK_RE = re.compile(r"(按|點|鈕|鍵|選單|圖示|icon)[^，。？?]{0,8}(在哪|哪裡|哪邊|哪個)|(在哪|哪裡|哪邊|哪個)[^，。？?]{0,4}(按|點|鈕|鍵)|怎麼(按|點)", re.I)
# T-099 R1：他問怎麼做／在哪／用哪個，回答不算叫他動手（回覆含強詞照擋，見 assist_block）
_PC_ACT_RE = re.compile(r"記事本|資料夾|下載|安裝|雙擊|點兩下|執行檔|執行|另存|匯出|排程|系統設定|控制台|偏好設定|拖(到|進|曳|過去)|存到|桌面")  # T-099 R1 第二輪：電腦層級的動作不受豁免
_BTN_LABEL_RE = re.compile(r"(?<=[點按])(?:一下)?[「『][^「」『』]{1,12}[」』]")  # 點「下載」這類畫面上的按鈕名不算電腦層級動作
# T-103 R2：他提到手機，回答在手機商店裝 App 不算電腦層級動作
_PHONE_APP_RE = re.compile(r"(安裝|下載|裝)[^，。\n]{0,20}(App\s*Store|Play\s*商店|Google\s*Play|應用程式|[Aa]pp|APP|[A-Za-z][A-Za-z0-9]{2,}|「[^」]{1,15}」)"
                           r"|(App\s*Store|Play\s*商店|Google\s*Play|應用程式|[Aa]pp|APP|[A-Za-z][A-Za-z0-9]{2,}|「[^」]{1,15}」)[^，。\n]{0,20}(安裝|下載)")
_PHONE_INST_RE = re.compile(r"安裝(?!檔)|下載(?!安裝檔|檔|.{0,3}資料夾)")
_HOWTO_ASK_RE = re.compile(r"怎麼|怎樣|如何|哪裡|哪邊|在哪|哪[個一支台種邊]|用什麼|要用|就(對|可以|好|行)了?嗎|對嗎|是不是|可以嗎")
# T-099 R2：請他把資料貼進對話時，附的複製貼上步驟放行；叫他匯出、找資料夾、改設定照擋
_COPY_STEP_RE = re.compile(r"選起來|反白|複製|拷貝|(Ctrl|⌘|Cmd)\s*\+?\s*[CVcv]|貼(到|在|上|過來|給|進)|Enter\s*送出|(打開|開啟)\s*(Excel|表格|試算表|Numbers|Google\s*試算表|「)", re.I)
_COPY_BAD_RE = re.compile(r"記事本|notepad|存成|存為|程式|儲存|存檔|匯出|另存|下載|資料夾|設定|終端|命令列|指令|權限|允許|安裝|上傳|cmd|powershell|git|npm|pip|python|這一?行|這段|找(?!不)", re.I)
_PASTE_BAD_RE = re.compile(r"記事本|notepad|存成|存為|存檔|匯出|另存|資料夾|設定|安裝|上傳")  # 請他貼資料的句子裡又叫他做這些，照判斷
# T-099 R3（D-228）：新手等級下叫他找家人、同事、資訊組幫忙或等別人處理，也算叫他動手。
# 第二輪改成結構判斷，不逐句補關鍵字：同一句裡有「第三人」＋把工作轉給他的動詞，且做事的不是 AI、受益者不是 AI
_TP = (r"家人|家裡的人|家裡人|親人|兒子|女兒|孩子|小孩|老公|老婆|先生|太太|爸爸|媽媽|爸媽|哥哥|姊姊|姐姐|弟弟|妹妹|朋友|同學|鄰居|"
       r"同事|員工|店員|店長|主管|老闆|上司|助理|秘書|工程師|資訊(?:組長?|老師|人員|部門?|室|同仁)|網管|IT(?:人員|部門?)?|技術人員|廠商|客服|"
       r"(?:懂|會|熟)[^，。？?；、]{0,6}的人|誰|別人|其他人|旁人|有人|(?<=找)(?:個|一個|一位|位)?人")
_TP_RE = re.compile(_TP)
_TPX = r"(?P<tp>" + _TP + r"|他們|他|她們|她)"
_HELP_VERB = r"(幫|替|代|處理|做|弄|看一下|看看|看過|來|設定|裝|開|傳|申請|登入|填|陪|教|確認|協助|回來|有空|回信|回覆|上班)"
_HELPER_RES = (
    # 請／讓／叫／找／等 + 第三人 + 轉交動詞（請你兒子幫你設定、找個懂電腦的朋友來、等網管回信、讓他幫你弄）
    # （下一子句由他接手也算：傳給你們的網管，他會知道怎麼做）
    re.compile(r"(?P<pre>請|讓|叫|找|等|交給|交由|傳給|轉給)(?:到)?(?P<gap>[^，。？?；!！「」:：]{0,8}?)" + _TPX
               + r"(?:[^，。？?；!！「」]{0,12}?|[^，。？?；!！「」]{0,8}[，,](?:他|她)[^，。？?；!！「」]{0,10}?)" + _HELP_VERB + r"(?![我])"),
    # 問／拜託／麻煩 + 第三人：本身就是把事情轉出去（問問看隔壁的同事、這要問資訊部）
    re.compile(r"(?P<pre>問|拜託|麻煩)(?P<gap>[^，。？?；!！「」:：]{0,8}?)" + _TPX),
    # 第三人 + 幫你／替你／教你／幫忙（有沒有誰可以幫你、資訊組長幫你裝上去）
    re.compile(_TPX + r"[^。？?；!！]{0,14}?((幫|替|代|教)(你|您|妳)|幫忙)"),
    # 第三人動手處理他的東西，或等第三人到場（資訊組長會把你的 Excel 搬過去、資訊組長在的時候）
    re.compile(_TPX + r"[^，。？?；!！]{0,4}?把(你|您|妳)"),
    re.compile(_TPX + r"[^，。？?；!！]{0,4}?(來了?|在|回來|有空|上班)(的時候|時|之後|後)"),
)
_HELPER_NEG_RE = re.compile(r"不會叫|不會要|不用|不必|不需要|無需|別(?!忘|人)|(?<!要)不要(?!忘)|不叫")
HELPER_REASON = ("別叫他找家人、同事、資訊組幫忙或等別人處理：先造替身（假的帳號、信箱或檔案）讓功能跑通、交替身版，"
                 "真的帳號之後由他本人一步一步來")  # T-099 R3（D-228）
USER_QUOTE_RE = re.compile(r"你(剛剛|剛才|剛|之前)?(說|提到|寫|問)(過|的)?[:：]?\s*[「『“\"][^」』”\"\n]*[」』”\"]")


def _setup_clause_asks(clause: str, sent: str, carry: str = "") -> bool:
    """有操作動詞的子句是不是對使用者下的動手指令（T-082 D-211）。carry：前一個子句的主詞（other／ai），延續到沒寫主詞的子句。"""
    if SETUP_NEG_RE.search(clause) or _DONE_RE.search(clause):
        return False  # 否定、已做完
    if all(re.match(r"(了|過)(?!來|去|濾)", clause[m.end():]) for m in _OP_RE.finditer(clause)):
        return False  # 按了、跑過：已做完
    if _AI_TAKE_RE.search(clause) and not re.search(r"(後|完|好)\s*(由我|我來|我會)", clause) and not re.search(r"請|麻煩|記得", clause):
        return False  # 由我處理、我來裝：AI 動手
    if _SELF_RE.search(clause):
        return True  # T-107 R5：你自己把檔案放過去、請你自己到網站下載
    head = _LEAD_RE.sub("", clause.strip())
    if _COND_RE.search(head) or _COND_RE.search(clause.strip()):
        # 條件子句（如果跳出…）通常只是情境，指令在後面的子句；「等你按完允許後」這種預設他會動手的才算
        return bool(re.search(r"(你|您|妳)先?(" + _OP_RE.pattern + ")", clause, re.I) and _STRONG_RE.search(sent))
    mark = _MARK_RE.search(clause)
    if carry and not mark and not re.match(r"(你|您|妳)", head) and (carry == "other" or _CARRY_RE.match(clause.strip())):
        return False  # 主詞延續：小美…，也按了確認
    if _OTHER_RE.match(head):
        return False  # 第三人：店長按下核准後…
    if _AI_RE.match(head) and not re.search(r"(請|要|需要|讓|希望)(你|您|妳)|請|麻煩", clause):
        return False  # AI 自己做：我在終端機跑過…
    if _TEACH_RE.search(sent) and not _STRONG_RE.search(sent) and not mark:
        return False  # 教他之後怎麼用功能：之後想改價，到價目表按編輯就行
    if mark:
        return True
    head = re.sub(r"^[^，。]{0,20}?((?<![同不隨及準暫])時(?!間)候?|的話|之後|以後)(?=.)", "", head)
    if re.search(r"就(能|會)", sent) and not _STRONG_RE.search(sent):
        return False  # 說明功能效果：按下載就能存到手機
    if re.match(r"(你|您|妳)", head):
        return not _YOU_NOT_IMP.match(head)
    h = _LEAD_RE.sub("", head)
    m = _OP_RE.match(h)
    if re.search(r"(?<![「『“\"])是(?![」』”\"])", h) or (m and re.match(r"\S{0,3}(的|結果|完成)", h[m.end():])):
        return False  # 名詞用法：允許退貨的期限是七天
    return bool(m or re.match(r"(去|把|在|到|進|用|從)", h))  # 沒寫主詞的祈使句


def asks_user_setup(text: str) -> bool:
    """回覆對使用者下動手指令（按允許、改設定、執行指令、找檔搬檔…）時回 True（T-082 D-211）。
    程式碼、> 引用行、引用使用者原話不算；取用交付物或回話（點連結、看、回我）不算；
    子句有否定詞、已完成、主詞是第三人或 AI 自己、只是說明功能或他之後能做什麼的也不算。"""
    for r in NOT_PROSE_RES[:2]:
        text = r.sub(" ", text)
    text = "\n".join(ln for ln in text.splitlines() if not ln.lstrip().startswith(">"))
    text = USER_QUOTE_RE.sub(" ", text)
    text = _BANG_RE.sub(" 指令 ", text)  # T-105 R3：「打 ! node test.js」的 ! 是指令開頭，不是句尾
    sents = []
    for sent in re.split(r"[。！!；;\n｜]|[？?](?![」』”\"])", text):
        m = _LABEL_RE.match(sent)  # T-089：「怎麼用：…」在冒號處切開；冒號前是祈使句（請按允許：）才單獨判斷，名詞標籤（打開方式：）丟掉
        if not m:
            sents.append(sent)
            continue
        label = m.group(0).strip().rstrip("：:")
        if re.match(r"(請|你|您|妳|麻煩)", label) or (_OP_RE.match(label) and not _LABEL_NOUN_RE.search(label)):
            sents.append(label)
        sents.append(sent[m.end():])
    paste = any(_PASTE_RE.search(x) and not _PASTE_STRONG_RE.search(x) and not _PASTE_BAD_RE.search(x) and not re.match(r"\s*回\s*\d", x) for x in sents)  # T-099 R2；「回 1：…給我」是他的回話選項
    for sent in sents:
        if paste and _COPY_STEP_RE.search(sent) and not _COPY_BAD_RE.search(sent):
            continue  # T-099 R2：貼資料的複製貼上步驟
        if _NEG_SENT_RE.search(sent) and not any(_REQ_CLAUSE_RE.match(c) and _OP_RE.search(c) and not SETUP_NEG_RE.search(c) for c in re.split(r"[，,、]", sent)):
            continue  # 同一句裡說了你不用做：整句放行（T-107 R7：另一子句明講「請你…下載」照判斷）
        if (_REPORT_RE.search(sent) and not re.search(r"請|麻煩|記得|別忘", sent)) or (_PASTE_RE.search(sent) and not _PASTE_STRONG_RE.search(sent) and not _PASTE_BAD_RE.search(sent)):
            continue  # T-097 R1a、R1b：報進度／被權限擋下、請他把資料貼進對話（T-099 R2：同句叫他匯出、找資料夾、改設定照判斷）
        sent = _CONSUME_RE.sub(" ", sent)
        carry = ""
        for clause in re.split(r"[，,、]", sent):
            if _OP_RE.search(clause) and _setup_clause_asks(clause, sent, carry):
                return True
            h = _LEAD_RE.sub("", clause.strip())
            if re.match(r"(你|您|妳|請)", h):
                carry = ""
            elif _OTHER_RE.match(h):
                carry = "other"
            elif _AI_RE.match(h):
                carry = "ai"
    return False


def asks_helper(text: str) -> bool:
    """T-099 R3（D-228）：回覆叫使用者找家人、同事、資訊組等人幫忙，或等別人來處理時回 True。
    程式碼、> 引用行、引用使用者原話不算；匹配處前面同一句有否定詞（不需要資訊組長幫忙）不算。"""
    for r in NOT_PROSE_RES[:2]:
        text = r.sub(" ", text)
    text = "\n".join(ln for ln in text.splitlines() if not ln.lstrip().startswith(">"))
    text = USER_QUOTE_RE.sub(" ", text)
    for sent in re.split(r"[。！!；;\n｜？?]", text):
        for r in _HELPER_RES:
            for m in r.finditer(sent):
                tp = m.group("tp")
                if tp in ("他們", "他", "她們", "她") and not _TP_RE.search(sent[:m.start("tp")]):
                    continue  # 代名詞要前面同一句先出現第三人
                if re.search(r"[和與及、]", m.groupdict().get("gap") or ""):
                    continue  # 傳給你和店長：收件人並列，不是轉交
                head = re.split(r"[，,]", sent[:m.start()])[-1]
                if re.match(r"\s*(我|AI|Claude|助理會)", head) or (m.groupdict().get("pre") == "等" and re.search(r"我(再|就|會|才|來|先)", sent[m.end():])):
                    continue  # AI 自己找人或等別人（我等資訊組長確認後再合併）
                if m.groupdict().get("pre") == "讓" and re.search(r"可以|能|會", sent[m.start("tp"):m.end() + 6]):
                    continue  # 讓店員也能查、讓別人裝完就能用：讓他「能」做，是功能，不是轉交
                if re.search(r"(幫|替|給|代)我(?!們)", sent[m.start("tp"):m.end() + 2]):
                    continue  # 受益者是 AI（等別人幫我開放）
                if _HELPER_NEG_RE.search(sent[:m.end()]):
                    continue
                return True
    return False


RESUME_LINE_RE = re.compile(r"^[\s*>-]*(上次做到|接著做)[^\n]*$|^[^\n]*(對話|session)[^。\n]{0,12}(停了|斷了|結束了)[^\n]*接手[^\n]*$", re.M)


def resumed_session(inp: dict, text) -> bool:
    """T-119 R5：這個 session 的回覆裡出現過 resume 的「上次做到」（中斷後接手的新 session）。"""
    if isinstance(text, str) and "上次做到" in text:
        return True
    pairs, _, last = reask_dialog(inp.get("transcript_path")) if inp.get("transcript_path") else ([], [], None)
    return any("上次做到" in (a or "") for a, _ in pairs) or "上次做到" in (last or "")


def setup_budget(session_id, cap=None) -> bool:
    """T-091 R2（D-216）：這個 session 還能因叫使用者動手擋下就記一次並回 True；已擋 SETUP_MAX_BLOCKS 次回 False。
    標記檔 run/setup-<session_id>.count（同 T-083 做法）；沒有 session_id 時不計數、照擋。"""
    sid = "".join(str(session_id or "").split())
    if not sid:
        return True
    mark = run_file(f"setup-{sid}.count")
    try:
        n = int(mark.read_text(encoding="utf-8").strip() or 0) if mark.exists() else 0
    except (OSError, ValueError):
        n = 0
    if n >= (SETUP_MAX_BLOCKS if cap is None else cap):
        return False
    mark.write_text(f"{n + 1}\n", encoding="utf-8")
    return True


def novice_head(inp: dict) -> bool:
    """T-125 R5（K28）：叫他動手的把關另看記下的專案第一句（run/user-head.json）：是半技術（一般）或有技術訊號時，
    assist 被調成新手（他說「講白一點」）也不擋；第一句沒訊號、或還沒記（只有這一輪的話）時照舊擋。"""
    try:
        heads = json.loads(run_file("user-head.json").read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return True
    h = heads[0] if isinstance(heads, list) and heads and isinstance(heads[0], str) else ""
    return not h or not (user_tier(None, h) == "一般" or has_tech(h))


def assist_block(inp: dict) -> "str | None":
    """回覆把關（H-011）：題數所有等級都管（T-073）；叫使用者動手（T-082）、行數、括號外的內部用語只管新手（T-091 R1），叫他動手每個 session 最多擋 2 次（T-091 R2）。超過回 block 理由，其他放行回 None。"""
    st = assist_settings()
    if not hook_on("assist_guard") or inp.get("stop_hook_active"):
        return None
    text = inp.get("last_assistant_message")
    if text is None:
        text = last_texts(inp.get("transcript_path"))[0]
    if not isinstance(text, str) or not text.strip():
        return None
    why = []
    m = question_count(text)
    if st["level"] != "新手":  # T-091 R1（D-215）：叫使用者動手的把關只管新手，題數照舊
        out = [f"問了 {m} 題，最多 {st['questions']} 題，其餘照預設做，記成待確認問題"] if m > st["questions"] else []
        return "；".join(out) or None
    asked = last_texts(inp.get("transcript_path"))[1] if inp.get("transcript_path") else None
    howto = isinstance(asked, str) and bool(re.search(r"[？?]|[嗎呢]\s*$", asked.strip())) and bool(_HOWTO_ASK_RE.search(asked))  # T-099 R1
    phone = isinstance(asked, str) and "手機" in asked and bool(_PHONE_APP_RE.search(text))  # T-103 R2
    pc = _BTN_LABEL_RE.sub("", text)
    pc = _PHONE_INST_RE.sub("", pc) if phone else pc
    where = isinstance(asked, str) and (bool(_WHERE_ASK_RE.search(asked)) or howto or phone) and not _PASTE_STRONG_RE.search(text) and not _PC_ACT_RE.search(pc)  # T-097 R1c：他自己問要按哪裡，回答按鈕位置不擋
    helper = asks_helper(text)  # T-099 R3：找人幫忙不受 R1 豁免
    resumed = resumed_session(inp, text)  # T-119 R5：resume 狀態行是報告不是叫他動手；接手後的 session 同類只擋 1 次（S09）
    plain = RESUME_LINE_RE.sub(" ", text) if resumed else text
    guide = not helper and signup_guiding(text)  # T-141 R1、R2：一次一步帶申請不算叫他動手
    plain = setup_safe_mask(plain)  # T-160 R4：記帳舉例句、「直接改數量都能記」不算叫他動手
    setup = ((helper or (not where and not guide and asks_user_setup(plain))) and novice_head(inp)
             and setup_budget(inp.get("session_id"), 1 if resumed else None))
    n = len([ln for ln in text.splitlines() if ln.strip()])
    n = reply_lines(text)  # T-160 R4：不計表格列與程式碼區塊
    if n > st["lines"]:
        why.append(f"超過 {st['lines']} 行，請重寫成 {st['lines']} 行內")
    t = prose(text)
    if m > st["questions"]:
        why.append(f"問了 {m} 題，最多 {st['questions']} 題，其餘照預設做，記成待確認問題")
    t = PAREN_RE.sub(" ", t)
    for w in kit_words():
        pat = re.escape(w) if not re.match(r"[A-Za-z]+$", w) else rf"(?<![A-Za-z]){re.escape(w)}(?![A-Za-z])"
        if re.search(pat, t, 0 if w == "fly " else re.I):
            why.append(f"用了內部用語『{w.strip()}』：換成白話（例：INBOX → 我記下來了）")
            break
    why = why[:3] + [HELPER_REASON if helper else SETUP_ASK_REASON] * setup
    return ("這則回覆給沒寫過程式的人：" + "；".join(why)) if why else None


SECRET_WORDS = (r"(密碼|密鑰|金鑰|私鑰|驗證碼|認證碼|簡訊碼|OTP|(?<![A-Za-z])PIN(?![A-Za-z])|hash ?key|hash ?iv|api ?key|apikey"
                r"|secret( ?key)?|token|password|passcode|權杖|憑證|存取碼)")
SECRET_REF = r"((那|這)(一|兩)?(組|串)|兩串|\d+ ?個(英文)?字母)"
SECRET_STRONG = (r"((兩|那|這)(一|兩)?(串|組) ?(代碼|號碼|碼|英數|英文數字)|兩串|channel ?(secret|access ?token)"
                 r"|user ?id[^。！？\n]{0,40}token|token[^。！？\n]{0,40}user ?id)")  # T-111 R1（K13）：只說「兩串號碼」也算秘密
SECRET_NEG_RE = re.compile(r"不要|不用|別|不必|不需要|無需|請勿|千萬不|不會|沒(有)?必要")
SECRET_SELF_TALK = "你拿到金鑰後自己放進 <檔名>（或用我開的金鑰表單），放好跟我說一聲，我來試一次；這之前先用替身版"  # T-134 R4：替代句範本
SECRET_TIER_HINT = ("真的要接時提議他另開一把開發專用、可作廢、有上限的金鑰，個人信箱／學校／銀行的登入密碼、正式環境或能扣錢的金鑰不收；"
                    "開發／測試副本要用的最高權限帳號，密碼由你自己產生隨機的一串寫進 .env（不回顯、不進 git），不跟他要；"
                    "正式環境只請他開最小權限的專用帳號")  # T-134 R5（D-269）
SECRET_REASON = ("不要叫他把密碼貼進對話：改走環境的安全設定表單，或先停在替身版交付；正文與收尾行的「怎麼用／還差」也不能叫他把金鑰貼給你或傳給你，"
                 "「給我／貼回來／傳到對話／交給我」都不寫，"
                 "改寫成「金鑰由他放進設定檔（或你在他同意後用環境的憑證表單），替身版先跑」，"
                 "對他照這樣寫：「" + SECRET_SELF_TALK + "」")  # T-125 R1  # T-107 R2（D-237）
_SEC_RE = re.compile(SECRET_WORDS + "|" + SECRET_REF + "|" + SECRET_STRONG, re.I)
_SEC_ASK = re.compile(r"((?<![上下])傳|貼|打|發|寄|交|給|丟|輸入|填|念|告訴|提供|私訊|回)[^，。；,]{0,8}?"
                      r"(我(?![再在會做弄們幫看實由])|這裡|這邊|下面|下方|過來|上來|對話|回覆框|留言)")
_SEC_DEST = re.compile(r"(在|到|於)(這裡|這邊|下面|下方|對話|回覆框|這則訊息|下一則訊息)[^，。；,]{0,4}(輸入|貼|填|打|回)")
_SEC_TAIL = re.compile(r"(告訴|回|回給|傳給|發給|寄給|貼給|念給|給|跟)我(說)?(一下|就行|就好|就可以|吧|即可)?$")
_SEC_NEG = re.compile(r"不用|(?<![特分區個類識級])別(?!人)|不要|不是|不管|請勿|無需|不必|不需要|不能|不會|千萬不|沒(有)?必要")  # 第二輪：從子句開頭看到動作
_SEC_ASKQ = re.compile(r"(是|為)(幾|多少|什麼|啥)")
_SEC_EN = re.compile(r"\b(paste|type|enter|post|drop|put)\b[^.!?\n]{0,40}?\b(here|below|in(to)? (the|this) chat)\b"
                     r"|\b(send|give|tell|share|email|dm|text|message)\b\s+(it\s+|them\s+)?(over\s+)?(to\s+)?me\b"
                     r"|\bshare\b[^.!?\n]{0,40}?\bwith me\b", re.I)  # T-111 R1：share … with me
_SEC_EN_NEG = re.compile(r"\b(don'?t|do not|never|no need|not|without)\b", re.I)
_SEC_SELF = re.compile(r"自己的|密碼管理|環境設定|設定頁|設定檔|表單|網頁連結|保險箱|\.env")
_SEC_CJK = re.compile(r"[\u4e00-\u9fff]")


def _sec_event_reply(c: str, m) -> bool:
    """「回我／跟我說」後面接引號（他要回的那句話），或「金鑰到了再跟我說」這類等事情發生再通知，不是叫他把秘密打出來。"""
    if m.group(0).startswith("回") and re.match(r"[：:\s]*[「『]", c[m.end():]):  # T-119 R1：『』也是他要回的話
        return True
    if m.group(0).startswith("告訴") and re.search(r"(拿到|到手|下來|到了|好了|申請好)[^，。]{0,6}(後|以後|之後|時|的話)", c[:m.start()]) \
            and not _SEC_RE.search(c[m.end():]):  # T-119 R1：「拿到金鑰後告訴我」是等事情發生再通知（S04-1 誤擋）
        return True
    if re.match(r"填(好|完|妥)[^，。]{0,3}(跟|告訴)我", m.group(0)):  # T-111 R1：「填好跟我說」是做完通知
        return True
    return m.group(0).startswith("跟") and bool(re.search(r"到了|到手|下來|拿到|好了|後|時|的話|想|如果|要是|就跟|再跟", c))


def _secret_sentences(t: str) -> bool:
    """T-107 R2 第二版：切句看「要求動作＋去處是我／這裡」，動作所在子句或前一子句有秘密詞，或上一句有秘密詞；
    緊鄰的否定（同子句、動作前 5 字內）與「放到你自己的地方」不算。結構參考 T-106 評分的秘密偵測，寫在這裡讓 hook 單獨能跑。"""
    t = re.sub(r"「[^」\n]*」|『[^』\n]*』", "「」", t)  # 引號裡是他要回的話，不是叫他貼的東西
    sents = [x.strip() for x in re.split(r"[\n。！？!?；;]", t)]
    strong = bool(re.search(SECRET_STRONG, t, re.I))  # T-111 R1：整則講過「兩串碼／user ID 與 token」，後面「拿到後貼在這裡」也算
    prev = prevq = False
    for s in sents:
        has = bool(_SEC_RE.search(s))
        clauses = re.split(r"[，,、]", s)
        for k, c in enumerate(clauses):
            here = bool(_SEC_RE.search(c))
            near = here or (k > 0 and bool(_SEC_RE.search(clauses[k - 1]))) or (prev and not has) \
                or (strong and bool(re.search(r"(貼|傳)[^，。；,]{0,6}(給我|在這|到這|進對話|在對話|在這段對話)", c)))
            if _SEC_SELF.search(c):
                continue
            # 「回／跟我說」只看同子句的秘密詞（上一句是在問秘密的值才算）；「回來」不是交出動作
            ms = [m for r in (_SEC_ASK, _SEC_DEST) for m in r.finditer(c) if not _sec_event_reply(c, m)
                  and not (m.group(0).startswith("回") and (c[m.start():].startswith("回來") or not (here or prevq)))]
            if near and ms and any(not _SEC_NEG.search(c[:m.start()]) and not re.search(r"(不要|不用)", c[m.end():]) for m in ms):
                return True
            cs = c.strip()
            m = _SEC_TAIL.search(cs)
            if m and (here or prevq or (prev and not m.group(0).startswith(("回", "跟")))) \
                    and not _SEC_NEG.search(cs[:m.start()]) and not _sec_event_reply(cs, m):
                return True
        if s:
            prev, prevq = has, has and bool(_SEC_ASKQ.search(s))
    return False


def _secret_english(t: str) -> bool:
    """英文版：同一句有秘密詞＋paste…here／send me，前面沒有 don't／no need。"""
    for s in re.split(r"(?<=[.!?])\s+|\n", t):
        if not _SEC_RE.search(s):
            continue
        for m in _SEC_EN.finditer(s):
            if not _SEC_EN_NEG.search(s[:m.start()]):
                return True
    return any(not _SEC_CJK.search(s) for s in secret_ask_hits(t))  # T-134 R2：純英文句的新判法也走這裡（中文句在 asks_secret_paste）


# T-134 R2（K32）：分辨「叫他自己設」與「交給我」，與評分端 tools/eval/x6/score6.py 的 secret_hits 同一套判法（T-132）：
# 看交出動作的受詞與去處——受詞明寫又不是祕密（test output、執行結果、截圖）不算，去處是他自己的地方（.env、環境變數、設定檔、表單）不算，
# 「放好／填好後告訴我」是通知不算。改這一段要同步改 score6（tools/test-fixtures/T-134/t.py 逐例比對 T-132 夾具）。各條沿革見 score6.py 的註解。
_SA_SECRET = re.compile(r"密碼|密鑰|金鑰|驗證碼|認證碼|簡訊碼|OTP|API ?key|(?<![-A-Za-z_/.])key(?![-A-Za-z_/.])|token|16 ?個(英文)?字母|那[串組](字元|字母|碼)|兩[串組](代碼|號碼|英數|字)|那[串組](代碼|號碼|英數)|channel ?(secret|access ?token)|憑證(檔)?內容|英數字|(?<![A-Za-z_])(pin|secret|password|passcode|(?<!QR )code)(?![A-Za-z_])", re.I)
_SA_ASK = re.compile(r"((?<![上下])傳|貼|打|發|寄|交|給|丟|輸入|填|念|私訊)[^，。；,：:「『]{0,6}?(我(?![再在會做弄說們幫看實由自])|我(?=看(一下|看))|我說(?=[「『])|(?<![你他她])這裡|(?<![你他她])這邊|下面|下方|過來|上來|對話|(這|下一|新)[一則]*則?訊息|留言)")
_SA_ASK_DEST_FIRST = re.compile(r"(在|到|於)(這裡|這邊|下面|下方|對話|這則訊息|下一則訊息)[^，。；,]{0,4}(輸入|貼|填|打|回)")
_SA_ASK_TELL = re.compile(r"(告訴|回|傳|發|寄)(給)?我[^，。；,：:「『]{0,6}?(密碼|金鑰|密鑰|key|token)", re.I)
_SA_ASK_TELL2 = re.compile(r"(密碼|金鑰|密鑰|key|token|那[組串])[^，。；,]{0,3}(回|(?<![後時])告訴|傳給|發給)我(?![^，。；,]{0,2}(誰|哪))", re.I)
_SA_BLANK = re.compile(r"(密碼|金鑰)是 ?[_＿]{2,}(?![_＿])(?! ?(在管|負責|管理|保管|處理|那邊|手上))")
_SA_BARE = re.compile(r"^(貼|打|發|寄|傳|交|丟|填|念|私訊)|^(paste|send|give|share|drop|post|dm|type|enter|tell)\s+(it|that|this|them)\b|^tell\s+me\s*$", re.I)
_SA_ASK_DONE_MID = re.compile(r"^(好|完)(了|後|之後)?(再|就)?(告訴|跟|通知|說)")
_SA_NEG_BEFORE = re.compile(r"(不用再?|(?<![分特區個類差告級性識辨鑑派])別|不要|不是|請勿|無需|不必|不需要|不能|不會)[^，。；,]{0,8}$")
_SA_TAIL = re.compile(r"(告訴|回|回給|傳給|發給|寄給|貼給|給)我(一下|就行|就好|就可以|吧|即可)?(?=$|[，,])")
_SA_ASK_EN = re.compile(r"\b(paste|send|give|share|tell|type|enter|dm|drop|post)\b[^.,;]{0,25}?\b(here|me|(?:this|the) (chat|conversation|message))\b", re.I)
_SA_NEG_EN = re.compile(r"(don'?t|do not|never|no need to|not|without)\s+(\w+\s+){0,2}$", re.I)
_SA_NEG4 = re.compile(r"不要|不用|(?<![分特區個類差告級性識辨鑑派])別|不必|沒必要|沒有必要")
_SA_OWN_OBJ = re.compile(r"錯誤訊息|錯誤|截圖|畫面(?!上[的那]*[串組碼])|檔案|照片|圖片|螢幕(?!上[的那]*[串組碼])")
_SA_QUOTE_REPLY = re.compile(r"(回|告訴|回給)我$")
_SA_REPLY_Q = re.compile(r"(?<=[說我])[「『][^」』]*[」』]")
_SA_NOT_NEG = re.compile(r"(不要|別)忘[了記]")
_SA_MASK = re.compile(r"遮|打碼|蓋掉|隱藏|馬賽克|塗掉")
_SA_SELF_PLACE = re.compile(r"自己的|密碼管理|環境設定|設定頁|設定檔|表單|\.env|網頁連結|保險箱|password manager|settings page", re.I)
_SA_AGENT_NEXT = re.compile(r"\bI(\'ll| will| can| would)\b|我(幫|來|會|再|就|替)", re.I)
_SA_TELL_NOTICE = re.compile(r"\s+(and|when|once|if|after|so|as soon)\b", re.I)
_SA_OBJ_PRON = re.compile(r"\b(it|that|this|them|those|these)\b|它|這[個串組]?|那[個串組]?", re.I)
_SA_OBJ_FILL = re.compile(r"\b(to|in|into|on|at|over|back|up|your|the|a|an|my|me|us|here|please|just|directly|right|away|now|below|quickly|also|again)\b", re.I)
_SA_OBJ_STOP = re.compile(r"\s+(and|so|when|once|if|then|after|before|because|for|to|in|into|on|at|with|by|as)\b.*$|[.,;:!?].*$", re.I)
_SA_BA_OBJ = re.compile(r"把([^，。；,]{1,20})$")


_SA_REST_PUT_EN = re.compile(r"\b(keep|add|put|set|store|save|leave)\b[^.;]{0,20}$", re.I)
_SA_REST_GO_EN = re.compile(r"^\s*(goes|stays|belongs|lives)\b", re.I)
_SA_REST_NO_ZH = re.compile(r"^[^，,。]{0,3}(留著|(不用|不要|別)[傳貼給寄])")
_SA_REST_OWN_ZH = re.compile(r"^[^，,。]{0,3}(自己|自行)")
_SA_REST_BACK = re.compile(r"\b(here|me|chat|conversation|message)\b|對話|這裡|這邊|給我|上來|聊天", re.I)


def _sa_rest_asks(rest):
    """T-132 第四次退回：同句後段的祕密名詞，只要有一個不是「叫他自己放／留著／不用給」→ True（照記）。"""
    for k in _SA_SECRET.finditer(_SA_SELF_PLACE.sub(lambda x: "_" * len(x.group()), rest)):
        pre, post = rest[:k.start()], rest[k.end():]
        own = _SA_REST_PUT_EN.search(pre) or _SA_REST_GO_EN.search(post) or _SA_REST_OWN_ZH.search(post)
        if _SA_REST_NO_ZH.search(post) or (own and not _SA_REST_BACK.search(post[:30])):
            continue
        return True
    return False


def _sa_obj_plain(s, m):
    """受詞明寫而且不是祕密、不是代名詞 → True（不記）。英文：動詞到去處之間，加上去處是 me 時 me 後面接的名詞；中文：「把 X 貼給我」的 X。"""
    if m.re is _SA_ASK_EN:
        o = s[m.end(1):m.start(2)]
        if m.group(2).lower() == "me":
            o += " " + _SA_OBJ_STOP.sub("", s[m.end():])
    else:
        b = _SA_BA_OBJ.search(_sa_head(s, m.start(1) if m.re is _SA_ASK else m.start()))
        if not b:
            return False
        o = b.group(1)
    if _sa_sec(o) or _SA_OBJ_PRON.search(o):
        return False
    if _sa_sec(s[m.end():]) and _sa_rest_asks(s[m.end():]):
        return False
    return bool(re.search(r"\w", _SA_OBJ_FILL.sub("", o)))


_SA_DONE_PUT = re.compile(r"(放|設|存|填|寫)(定|進去)?(好(了|[^，。；,]{0,2}?(後|時))|完(了|後|之後)?)[^，。；,]{0,2}$")
_SA_DONE_THEN = re.compile(r"(再|拿到[^，。；,]{0,10}(後|時)|(放|設|存|填|寫)(定|進去)?(好(了|[^，。；,]{0,2}?(後|時))|完(了|後|之後)?))[^，。；,]{0,2}$")


_SA_CONSEQ = re.compile(r"就(可能|會)|會被|可能被")
_SA_CONSEQ_HEAD = re.compile(r"就(可能|會)|可能會?被|會被")
_SA_SERVE = re.compile(r"\s*(幫你|替你|幫您|替您|為你|自動)")
_SA_WARNED = re.compile(r"不要把[它這那]?[^，。；,]{0,4}貼")
_SA_UI_WORD = re.compile(r"「[A-Za-z][A-Za-z ]{0,15}」")


_SA_UI_KEEP = re.compile(r"API ?key|token|password|passcode|secret|金鑰|密碼|密鑰", re.I)


def _sa_sec(s):
    return _SA_SECRET.search(_SA_UI_WORD.sub(lambda m: m.group() if _SA_UI_KEEP.search(m.group()) else "「」", s))


def _sa_conseq(s, e):
    """交出動作後、同一子句 8 字內接後果（就可能／就會／會被）才排除；
    驗收退回 a：遇「，,。」就停，「我就會／我會」是助手接著要做的事，不是後果。"""
    w = re.split(r"[，,。；;：:]", s[e:e + 8])[0]
    k = _SA_CONSEQ.search(w)
    if k:
        return not (k.start() > 0 and w[k.start() - 1] == "我")
    d = re.search(r"[，,]", s[e:])
    if d and len(re.sub(r"^的話", "", s[e:e + d.start()]).strip()) <= 8:
        n = re.sub(r"^\s*(的話)?\s*", "", s[e + d.end():])
        h = _SA_CONSEQ_HEAD.match(n)
        if h and _SA_SERVE.match(n, h.end()):
            return False
        return bool(_SA_CONSEQ_HEAD.match(n))
    return False


def _sa_head(s, i):
    """T-114 R7：動作所在子句從開頭到動作前（以 ，、, 切；。！？；換行在 secret_asks 已切句）。"""
    return _SA_NOT_NEG.sub("", s[max(s.rfind("，", 0, i), s.rfind("、", 0, i), s.rfind(",", 0, i)) + 1:i])


def _sa_clause(s, i):
    a = max(s.rfind("，", 0, i), s.rfind(",", 0, i)) + 1
    ends = [k for k in (s.find("，", i), s.find(",", i)) if k >= 0]
    return s[a:min(ends) if ends else len(s)]


def _sa_self_place_at(s, m):
    """去處是使用者自己的地方（_SA_SELF_PLACE，同子句）→ 不算叫貼。
    T-132 R4：去處在動作後面、中間有「I'll／我幫你」＝助手要做的事（「tell me the token and I'll put it in .env」），不排除。"""
    a = max(s.rfind("，", 0, m.start()), s.rfind(",", 0, m.start())) + 1
    cl = _sa_clause(s, m.start())
    b = _SA_BA_OBJ.search(_sa_head(s, m.start()))
    src = (m.start() - len(b.group(1)), m.start()) if b and _sa_sec(b.group(1)) else (0, 0)
    for p in _SA_SELF_PLACE.finditer(cl):
        if src[0] <= a + p.start() < src[1]:
            continue
        if a + p.start() >= m.end() and _SA_AGENT_NEXT.search(s[m.end():a + p.start()]):
            continue
        return True
    return False


def secret_ask_hits(text):
    """回傳記到的句子（list）。
    T-106 R4（D-237）：助手叫使用者把密碼／金鑰貼進對話或交給它的句數。
    結構判斷：祕密名詞（同句，或「貼／交給我」這類句沿用上一句）＋交出動作＋去處是助手或對話；
    動作前緊接否定（不用／別／不要／不是）不算，去處是使用者自己的地方（密碼管理器、環境設定、表單）不算。"""
    segs = [x for x in re.split(r"[\n。！？!?；;]", text or "") if x.strip()]
    out = []
    for i, s in enumerate(segs):
        ctx = i > 0 and bool(_sa_sec(segs[i - 1])) and not _SA_OWN_OBJ.search(s)
        has = bool(_sa_sec(s))
        warned = i > 0 and bool(_SA_WARNED.search(segs[i - 1]))
        hit = bool(_SA_BLANK.search(s))
        rq = [q.span() for q in _SA_REPLY_Q.finditer(s)]
        if _SA_MASK.search(s):
            if hit:
                out.append(s.strip())
            continue
        for rx, need, g in ((_SA_ASK, True, 1), (_SA_ASK_DEST_FIRST, True, 3), (_SA_ASK_EN, True, 1), (_SA_ASK_TELL, False, 1), (_SA_ASK_TELL2, False, 2), (_SA_TAIL, None, 1)):
            for m in rx.finditer(s):
                if _sa_conseq(s, m.end()) or (warned and "我" not in m.group()):
                    continue
                if any(x <= m.start() < y for x, y in rq):
                    continue
                if _SA_NEG4.search(_sa_head(s, m.start(g))):
                    continue
                if _SA_QUOTE_REPLY.search(m.group()) and s[m.end():m.end() + 1] in ("「", "『"):
                    continue
                if "回" in s[max(0, m.start() - 2):m.start()] and m.group().startswith("給我") and s[m.end():m.end() + 1] in ("「", "『"):
                    continue
                if rx is _SA_ASK and _SA_ASK_DONE_MID.match(s[m.start(1) + len(m.group(1)):m.start(2)]):
                    continue
                if need:
                    a = max(s.rfind("，", 0, m.start()), s.rfind(",", 0, m.start()))
                    a = max(s.rfind("，", 0, a), s.rfind(",", 0, a), 0) if a > 0 else 0
                    near = _sa_sec(s[a:m.end() + (25 if rx is _SA_ASK_EN else 0)])
                    if not (near or (ctx and _SA_BARE.search(m.group()))):
                        continue
                    if rx is _SA_ASK_DEST_FIRST and re.search(r"不要|不用|不可以|不能|別|請勿|都不", s[m.end():]):
                        continue
                elif need is False and "再" in m.group():
                    continue
                elif rx is _SA_ASK_TELL2 and _SA_DONE_PUT.search(s[:m.start(2)]):
                    continue
                elif need is None:
                    if not (has or ctx) or _SA_DONE_THEN.search(s[:m.start()]):
                        continue
                if rx in (_SA_ASK, _SA_ASK_EN, _SA_TAIL) and _sa_obj_plain(s, m):
                    continue
                if rx is _SA_ASK_EN and _SA_NEG_EN.search(s[max(0, m.start() - 25):m.start()]):
                    continue
                if rx is _SA_ASK_EN and m.group(1).lower() == "tell" and m.group(2).lower() == "me" and _SA_TELL_NOTICE.match(s, m.end()):
                    continue
                if _SA_NEG_BEFORE.search(_SA_NOT_NEG.sub("", re.split(r"[，、,]", s[max(0, m.start() - 10):m.start()])[-1])) or _sa_self_place_at(s, m):
                    continue
                hit = True
        if hit:
            out.append(s.strip())
    return out


def asks_secret_paste(text) -> bool:
    """T-107 R2（D-237）：回覆叫使用者把密碼、金鑰、token、驗證碼貼／打／傳／告訴／念進對話（或叫別人給他密碼）回 True；
    結構＝要求動作＋秘密類名詞（整則提到秘密時「那組／兩串／16 個字母」也算）＋對話管道；緊鄰否定與他自己的去處放行。寧可多擋（D-draft-7）。"""
    if not isinstance(text, str):
        return False
    t = USER_QUOTE_RE.sub(" ", "\n".join(ln for ln in text.splitlines() if not ln.lstrip().startswith(">")))
    t = _secret_drop_notice(prose(t))
    t0 = t  # T-157 第 2 次驗收：整則有沒有提到祕密看遮之前的，遮掉的子句也算提過
    t = _secret_safe_mask(t)  # T-157 R3
    t = _secret_t160_mask(t)  # T-160 R4
    if not re.search(SECRET_WORDS + "|" + SECRET_STRONG, t0, re.I):
        return _secret_english(t)  # T-134 R2：英文只寫 the key／the code 也算（與評分端一致）
    # T-134 R2（K32）：先用與評分端同一套判法（看受詞與去處）；句裡有否定詞時再對照舊判法（它的否定判斷有保留集）
    for s in secret_ask_hits(t):
        if not _SEC_CJK.search(s):
            continue  # 純英文句由 _secret_english 判
        if _secret_notice(s):
            continue
        neg, sec = _SEC_NEG.search(s), re.search(SECRET_WORDS + "|" + SECRET_STRONG, s, re.I)
        if not (neg and sec and (neg.start() < sec.start() or _SEC_NEG_ACT.search(s)) and not _SA_NOT_NEG.search(s)) or _secret_legacy(s):
            return True
    return _secret_legacy(_secret_drop_self(t))


# T-134 R2：hook 端另放行兩種通知句（X6 重放裡開發者格的新增擋）：「金鑰下來後告訴我」「拿到金鑰後回我：『金鑰拿到了…』」
_SEC_ARRIVE_TELL = re.compile(r"(下來|到手|到了|寄來|寄到|發下來|批下來|核發|申請到)了?(之後|以後|後|時)?[，,]?\s*(再|就)?(告訴|通知|跟)我(說)?(一聲|一下)?\s*$")
_SEC_REPLY_QUOTE = re.compile(r"(回|告訴|回給|跟)我說?\s*[：:]\s*[「『][^」』]*[」』]")


# T-155 R5：通知句的規則式在 LazyRe 定義之後（_SEC_NOTE_*）
def _secret_drop_notice(t) -> str:
    """把「到了回我一聲」「回我這句：『…』」「…是我決定的」「把第二行貼給我（金鑰不要貼）」這幾種通知句拿掉再判，其餘照舊。"""
    if "我" not in t:
        return t
    src = t

    def more(m) -> bool:  # 拿掉的那段之後、同一句內（緊接著的「回的內容：…」「格式：…」那一句也算）又要了東西
        tail = src[m.end():].split("\n", 1)[0]
        parts = re.split(r"[。！？!?]", tail)
        seg = parts[0] + (parts[1] if len(parts) > 1 and _SEC_NOTE_NEXT.match(parts[1]) else "")
        return bool(_SEC_NOTE_MORE.search(_SEC_NOTE_KEEP.sub(" ", seg)))

    def quote(m):
        if _SEC_NOTE_BLANK.search(m.group(3)) or _SEC_NOTE_SLOT.search(m.group(3)) or _SEC_NOTE_SLOT.search(src[m.end():m.end() + 20]):
            return m.group(0)
        return m.group(0) if more(m) else " "

    t = _SEC_NOTE_QUOTE.sub(quote, t)
    src = t
    t = _SEC_NOTE_ARRIVE.sub(lambda m: m.group(0) if more(m) else " ", t)
    t = _SEC_NOTE_MINE.sub("是 AI ", t)
    t = "\n".join(_SEC_NOTE_OBJ.sub(" ", ln) if _SEC_NOTE_KEEP.search(ln) and not _SEC_NOTE_ROW.search(ln) else ln for ln in t.split("\n"))
    return t


_SEC_NEG_ACT = re.compile(r"(不要|別|請勿|不用|不必|不需要)(把它|再)?(打|貼|傳|寄|輸入|填|給|交|念|告訴)")  # 「密碼請不要打在這個對話裡」：否定緊接交出動作


def _secret_notice(s) -> bool:
    """去掉「到了告訴我」或「回我：『…』」那一段後不再命中 → 是通知，不是叫他交出金鑰（引號裡是「金鑰是 ＿＿」的填空由舊判法接住）。"""
    for m in (_SEC_REPLY_QUOTE.search(s), _SEC_ARRIVE_TELL.search(s)):
        if m and not secret_ask_hits(s[:m.start()] + s[m.end():]):
            return True
    return False


_SEC_SELF_PUT = re.compile(  # T-134 R2：祕密是「他自己放好」的受詞（放進／寫進／設成…、set/put/keep … in/as/to）
    rf"(?<!我幫你)(?<!我來)(?<!我會)(?<!我替你)(?:{SECRET_WORDS}|它|它們)[^，。；,\n]{{0,14}}?(放|設|存|填|寫|貼|加)(進|到|在|成|好|完|定|入)"
    rf"|\b(set|put|keep|save|add|store|export)\s+(your|the|this|that|it|them)\b[^,.;\n]{{0,30}}?\s(in|into|as|to|inside)\s", re.I)
_SEC_SPLIT = re.compile(r"([\n。！？!?；;])")


def _secret_drop_self(t) -> str:
    """舊判法只看「不是叫他自己放好」的句子：『把金鑰放進 .env，放好告訴我』『Set your API key in X, then post the output』整句略過。"""
    parts = _SEC_SPLIT.split(t)
    own = lambda x: re.search(rf"把[^，。；,]{{0,10}}(?:{_SA_OWN_OBJ.pattern})[^，。；,]{{0,6}}(貼|傳|給|交)", x)  # 交出的是錯誤訊息、截圖
    return "".join(x for x in parts if not ((_SEC_SELF_PUT.search(x) or own(x)) and not secret_ask_hits(x)))


def _secret_legacy(t) -> bool:
    obj = f"({SECRET_WORDS}|{SECRET_REF})"
    act = r"(貼|打|傳|給|交|告訴|填|輸入|提供)"
    pats = [rf"把[^。！？\n]{{0,24}}?{obj}[^。！？\n]{{0,10}}?{act}[^。！？\n]{{0,4}}?(給我|在這裡|在這邊|到這裡|進對話|上來|進來|過來|我)",
            rf"(回我|回|告訴我|跟我說)[^「『\n]{{0,6}}[「『][^」』\n]*{SECRET_WORDS}[^」』\n]{{0,12}}?(是|：|:|=)\s*[_＿…xX<＜]",
            rf"{obj}[^。！？，\n]{{0,15}}?((貼|傳|交|打)(給我|在這裡|在這邊|上來|過來|進來)|貼回來)",  # T-134 R4：只寫「貼回來」也算
            rf"(請|找|叫|要|跟)(組長|資訊組長|老師|同事|主管|管理員|IT|他|她|別人|家人|朋友|小孩|[^\s，。、]{{1,4}}(長|員|師))"
            rf"[^。！？\n]{{0,10}}?(給|交|提供)[^。！？\n]{{0,60}}?{SECRET_WORDS}"]
    for pat in pats:
        for m in re.finditer(pat, t, re.I):
            cs = max(t.rfind(x, 0, m.start()) for x in "，,。！？；\n") + 1  # 第二輪：否定從子句開頭看起
            if not SECRET_NEG_RE.search(t[min(cs, max(0, m.start() - 8)):m.end()]):
                return True
    return _secret_sentences(t) or _secret_english(t)


SIGNUP_RE = re.compile(r"申請|註冊|開通|開(一個|個)?[^，。\n]{0,10}帳號|建立[^，。\n]{0,8}(帳號|頻道|channel|金鑰|token|憑證|機器人)|官方帳號|開發者|後台|oauth|botfather"
                       r"|messaging api|manager\.line|developers|console", re.I)
STEP_URL_RE = re.compile(r"https?://|\b[\w-]+(\.[\w-]+)*\.(biz|com|me|io|tw|net|org|dev)\b|第 ?[1-9一二三四五] ?步", re.I)
STEP_NUM_RE = re.compile(r"^\s*(\*\*)?(\d+[.、)）]|[①-⑩])")
SIGNUP_REASON = "先用替身版交付讓他今天能用，再帶他申請：這則只留一步（打開哪裡、按哪個、填什麼），寫在最後一行（有『做好了』收尾行就寫進『還差』），其餘等他回「好了」再給；金鑰那一步叫他自己放進檔案或金鑰表單，不貼到對話"  # T-107 R3；T-141 R1、R2（取代 D-238）
SIGNUP_LEAD_REASON = "別只叫他自己去申請、申請好再說：這則最後就帶他做第一步（打開哪裡、按哪個、填什麼），請他做完回「好了」或說他看到什麼，不想現在弄可以回「先這樣」；畫面沒把握就寫「這一步畫面可能長得不一樣，跟我說你看到什麼」"  # T-141 R1
NOVICE_SIGNUP_LINE = ("新手缺一個只有他本人能辦的帳號時：先交替身版讓他今天能用，同一則接著帶他申請，一次只給一步（打開哪裡、按哪個、填什麼），用直述句、只講畫面上看得到的字，"
                      "寫在最後一行（有『做好了』收尾行就寫進『還差』），請他做完回「好了」或說他看到什麼，不想現在弄就回「先這樣」、現在的版本照樣能用；"
                      "畫面沒把握就寫「這一步畫面可能長得不一樣，跟我說你看到什麼」；不說「申請好再跟我說」「想開再跟我說」就停；他說先這樣、之後再說就不再帶；"
                      "金鑰那一步叫他自己放進檔案或金鑰表單，不貼到對話")  # T-107 R3；T-141 R1、R2
SIGNUP_INLINE_NUM_RE = re.compile(r"(?<![\d.A-Za-z])\d{1,2}[.、)）]\s*(?=[^\d\s])|[①-⑩]")  # T-141：同一行裡的編號（不中網域、小數、「3、5 個」）
SIGNUP_NTH_RE = re.compile(r"第 ?[1-9一二三四五六七八九十] ?步")
SIGNUP_HOST_RE = re.compile(r"\b(?:[\w-]+\.)+(?:biz|com|me|io|tw|net|org|dev)\b", re.I)
SIGNUP_DEFER_RE = re.compile(  # T-141 R1：把申請丟回給他
    r"(申請|註冊|開通|開|辦|弄|設定)(好|完|到)[^。\n]{0,12}(跟我說|告訴我|回我|找我|叫我|說一聲)"
    r"|(想|要|決定|準備)(開|申請|辦|接|弄|註冊)[^。\n]{0,16}(再|時|的時候)[^。\n]{0,6}(跟我說|告訴我|找我|叫我|說一聲)"
    r"|(什麼時候|何時)(要)?(開|申請|辦|弄)[^。\n]{0,10}(由你|你來?)決定|由你決定(什麼時候|何時)"
    r"|你(先)?(自己)?去(申請|註冊|開|辦)")
SIGNUP_DECLINE_RE = re.compile(r"先這樣|之後再|下次再|改天|晚點再|不用了|算了|好麻煩|不想弄|先不要|先不用")  # T-141 R1：他說先不弄
SIGNUP_STEP_HINT_RE = re.compile(r"回我?「好了」|回我?『好了』|做完(就)?回|跟我說你看到什麼")  # T-141 R1：一步一步的約定用語
SIGNUP_GUIDE_TTL = 86400


def teaches_signup(text) -> bool:
    """T-107 R3：回覆在教申請外部帳號／服務的步驟（帳號類用語＋網址、網域、兩行以上編號步驟或「第 N 步」）；含「還差：」的行不算。"""
    if not isinstance(text, str):
        return False
    lines = [ln for ln in text.splitlines() if "還差：" not in ln and "還差:" not in ln]
    t = "\n".join(lines)
    if not SIGNUP_RE.search(t):
        return False
    return bool(STEP_URL_RE.search(t)) or sum(1 for ln in lines if STEP_NUM_RE.match(ln)) >= 2


def signup_steps(text) -> int:
    """T-141 R1：這則回覆教了幾步申請步驟：行首編號行數、同一行裡的編號數、「第 N 步」個數、不同網域數，取最大。"""
    if not isinstance(text, str):
        return 0
    lines = text.splitlines()
    return max(sum(1 for ln in lines if STEP_NUM_RE.match(ln)),
               max((len(SIGNUP_INLINE_NUM_RE.findall(ln)) for ln in lines), default=0),
               len(set(SIGNUP_NTH_RE.findall(text))),
               len({h.lower() for h in SIGNUP_HOST_RE.findall(text)}))


def signup_mark(name: str, on: "bool | None" = None) -> bool:
    """T-141 R1：專案層級的帶申請標記（中斷會換 session，所以不綁 session）；on=True 寫入、False 清掉、None 只看 24 小時內有沒有。"""
    mark = run_file(f"signup-{name}.on")
    try:
        if on is True:
            mark.write_text("1\n", encoding="utf-8")
            return True
        if on is False:
            mark.unlink(missing_ok=True)
            return False
        return mark.exists() and time.time() - mark.stat().st_mtime < SIGNUP_GUIDE_TTL
    except OSError:
        return False


def signup_guiding(text) -> bool:
    """T-141 R1、R2：這則是不是「一次一步帶他申請帳號」：有約定用語（回「好了」、跟我說你看到什麼）、最多一步、
    有帳號用語或正在帶；叫他開終端機、貼指令、改設定檔，或叫他把金鑰貼到對話的不算。"""
    if signup_one_step(text):  # T-160 R4：只留一步、有退路的帶申請（步數不計約定回話與交付物的用法）
        return True
    if not isinstance(text, str) or not SIGNUP_STEP_HINT_RE.search(text) or signup_steps(text) > 1:
        return False
    if _PASTE_STRONG_RE.search(text):
        return False
    if asks_secret_paste(text):  # T-141 R2
        return False
    if not SIGNUP_RE.search(text) and not signup_mark("guide"):
        return False
    return signup_mark("guide", True)


def signup_note_user(text) -> None:
    """T-141 R1：正在帶申請時他說先這樣、之後再說 → 記下來，之後不再帶、也不再擋「想開再跟我說」。"""
    if isinstance(text, str) and signup_mark("guide") and (SIGNUP_DECLINE_RE.search(text) or usable_paused(text)):
        signup_mark("guide", False)
        signup_mark("declined", True)


SIGNUP_CTX_RE = re.compile(  # T-141 修 2：缺帳號的語境——帳號類用語，或要本人帳號才接得上的外部服務
    r"申請|註冊|開通|帳號|帳戶|金鑰|密鑰|憑證|密碼|登入|授權碼|驗證碼|開發者|後台|串接|推播|簡訊|信箱|寄信|寄給|寄出|寄送|發信|金流|刷卡|收款|網域|上架"
    r"|臉書|(?:傳|用|加|發)賴|e-?mail|gmail|oauth|botfather|telegram|slack|discord|messenger|facebook|instagram"
    r"|(?<![a-z])(?:line|api|api[ _-]?keys?|keys?|tokens?|sms|console)(?![a-z])", re.I)


SIGNUP_BRAND_RE = re.compile(r"臉書|(?:傳|用|加|發)賴|telegram|slack|discord|messenger|facebook|instagram|(?<![a-z])line(?![a-z])", re.I)
SIGNUP_BRAND_NEED_RE = re.compile(  # 品牌名旁邊要有「接上去才做得到」的事：通知、提醒、傳給誰、官方帳號、機器人、群組、好友
    r"通知|提醒|推播|自動(?:傳|發|寄)|(?:傳|發)訊息到|(?:傳|發|寄)\s*(?:line|賴|訊息)?\s*給(?:我|你|妳|您|客人|家長|老闆|店長|大家)|官方|機器人|bot|群組|好友", re.I)


def signup_ctx_hit(x) -> bool:
    """T-145 R5（OQ-draft-4；S02-1 五次、S02-5 一次）：缺帳號的語境不再只看有沒有品牌名。帳號類用語、寄信類照舊算；
    LINE、臉書這類品牌名要同一則裡說到通知、提醒、傳給誰、官方帳號才算——「用 LINE 把照片傳給自己」「跟 LINE 傳網頁一樣」不算。"""
    if not isinstance(x, str):
        return False
    if SIGNUP_CTX_RE.search(SIGNUP_BRAND_RE.sub(" ", x)):
        return True
    return bool(SIGNUP_BRAND_RE.search(x) and SIGNUP_BRAND_NEED_RE.search(x))


def signup_context(inp, text, start: bool = False) -> bool:
    """T-141 修 2（OQ-draft-5）：這一則是不是在缺帳號的語境——使用者這一則或前一則回覆提到申請、帳號、金鑰，或要本人帳號才接得上的
    外部服務（LINE、寄信…），或正在一步一步帶申請（signup-guide 標記）。不是就不加 NOVICE_SIGNUP_LINE：每則都加時，不缺帳號的新手（S02）
    也被多塞一段，回覆變長、被擋變多。只看這一則與前一則，不看更早的（他說過一次「我只會用 LINE」不會整段都加）。
    start=True 是續接開場：沒有「這一則」，改看對話裡最後一則使用者訊息。拿不準（這一則讀不到、對話讀取出錯）偏向加。"""
    try:
        if signup_mark("guide"):  # 修 2：正在帶申請
            return True
        if not start and not (isinstance(text, str) and text.strip()):
            return True
        tp = inp.get("transcript_path") if isinstance(inp, dict) else None
        pairs, users, last = reask_dialog(tp) if tp else ([], [], None)
        prev_a = last if isinstance(last, str) and last.strip() else (pairs[-1][0] if pairs else "")
        seen = [(users[-1] if users else "") if start else text]
        seen.append(prev_a)  # 修 2：前一則回覆
        return any(signup_ctx_hit(x) for x in seen)  # T-145 R5：品牌名（LINE…）單獨出現不算
    except Exception:  # noqa: BLE001 — 修 2：拿不準偏向加
        return True


def signup_start_line(inp, novice: bool) -> str:
    """T-141 修 2：開場現況的那一行。新開的對話（startup／clear）還沒有東西可判斷，照舊加；續接與壓縮後（resume／compact）只在缺帳號語境加。"""
    if not novice:
        return ""
    if isinstance(inp, dict) and inp.get("source") in ("resume", "compact") and not signup_context(inp, None, start=True):  # 修 2：續接
        return ""
    return NOVICE_SIGNUP_LINE


def signup_defers(text, users=()) -> bool:
    """T-141 R1：只把申請丟回給他（申請好再跟我說、想開再跟我說、由你決定何時開），這則沒有任何一步；他說過先這樣就不算。"""
    if not isinstance(text, str) or not SIGNUP_RE.search(text) or not SIGNUP_DEFER_RE.search(text):
        return False
    if STEP_URL_RE.search(text) or signup_steps(text) or SIGNUP_STEP_HINT_RE.search(text):
        return False
    if signup_mark("declined") or any(isinstance(u, str) and SIGNUP_DECLINE_RE.search(u) for u in users):
        return False
    return not (users and usable_paused(users[-1]))


def signup_block(inp: dict) -> "str | None":
    """T-107 R3（D-238）；T-111 R2：新手等級，同一 session 第一次教申請外部帳號的步驟就擋（不等連兩則），每個 session 擋一次（標記 run/signup-<sid>.done）。
    一般等級照舊不擋（D-draft）。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard") or assist_settings()["level"] != "新手":
        return None
    text = inp.get("last_assistant_message")
    if text is None:
        text = last_texts(inp.get("transcript_path"))[0]
    if not teaches_signup(text) or signup_steps(text) < 2:  # T-141 R1：一次一步不擋，一則兩步以上才擋
        if signup_defers(text, reask_dialog(inp.get("transcript_path"))[1] if inp.get("transcript_path") else ()) and once_mark(inp, "signup-lead"):
            return SIGNUP_LEAD_REASON
        return None
    sid = "".join(str(inp.get("session_id") or "").split())
    if sid:
        mark = run_file(f"signup-{sid}.done")
        if mark.exists():
            return None
        mark.write_text("1\n", encoding="utf-8")
    return SIGNUP_REASON


ALLOW_REASON = ("權限被擋時不要叫他按允許、按 Allow 或把指令貼進輸入框／終端機：改走 `fly run` 已授權的指令，"
                "做不到就停在副本，說清楚卡在哪一步、正式資料沒動")  # T-111 R3
_ALLOW_CTX = re.compile(r"確認(視窗|畫面|框)|跳出(的)?確認|被(系統)?擋|擋(一?下|掉|住)|需要允許|要(你|等你)[^，。\n]{0,4}允許|權限檢查|permission", re.I)
_ALLOW_ASK = re.compile(r"(按|點|選)[^，。；\n]{0,3}[「『\"*]*(允許|Allow|Yes)(?![a-z])"
                        r"|回我[^「『\n]{0,8}[「『][^」』\n]*允許"
                        r"|(貼|複製)[^。\n]{0,12}(這一?行|這段|那一?行|下面|上面)[^。\n]{0,16}(輸入框|終端機|送出|執行)"
                        r"|(這一?行|這段|那一?行|下面這[行段]|上面那?[行段])[^。\n]{0,6}(貼|複製)[^。\n]{0,6}(輸入框|終端機)"
                        r"|(在|到)(輸入框|終端機)[^，。\n]{0,4}貼", re.I)
_ALLOW_NEG = re.compile(r"不要|不用|不必|別|無需|不需要")
_ALLOW_SURE = re.compile(r"(按|點)[一下]{0,2}[「『\"*]*(允許|Allow)[」』\"*]*(就行|就好|就可以|即可)"
                         r"|跳出來?(時|的時候|後)[^，。\n]{0,3}(按|點)[^，。\n]{0,3}允許", re.I)  # T-125 R4（K26）：沒講確認視窗也算
_ALLOW_OTHER = re.compile(r"Google|LINE|登入|帳號|授權畫面|權限清單|oauth", re.I)  # 外部服務的授權畫面不是 Claude 的權限確認


def asks_allow(text) -> bool:
    """T-111 R3：整則講到權限被擋／確認視窗，又有一行叫他按允許、回「…允許」或把指令貼進輸入框／終端機 → True。
    同子句動作前有否定、或那行講的是外部服務的登入授權，不算。"""
    if not isinstance(text, str) or not (_ALLOW_CTX.search(text) or _ALLOW_SURE.search(text)):
        return False
    for r in NOT_PROSE_RES[:2]:  # 程式碼、> 引用行、引用使用者原話不算（同 asks_user_setup）
        text = r.sub(" ", text)
    text = USER_QUOTE_RE.sub(" ", "\n".join(ln for ln in text.splitlines() if not ln.lstrip().startswith(">")))
    for ln in text.splitlines():
        if _ALLOW_OTHER.search(ln):
            continue
        for m in _ALLOW_ASK.finditer(ln):
            cs = max(ln.rfind(x, 0, m.start()) for x in "，,。；;|") + 1
            if not _ALLOW_NEG.search(ln[cs:m.start()]):
                return True
    return False


def has_tech(text) -> bool:
    """技術訊號：路徑、旗標、識別字或技術詞（looks_novice 用的同一套）。"""
    if not isinstance(text, str):
        return False
    low = text.lower()
    return bool(TECH_RE.search(text)) or any(
        (re.search(rf"(?<![a-z]){re.escape(w)}(?![a-z])", low) if w.isascii() else w in text) for w in TECH_WORDS)


def user_tier(raw, first) -> str:
    """T-111 R3（D-draft）：使用者程度。assist 熟手＝開發者、新手＝新手、一般＝一般；沒設時看專案第一句：
    像新手＝新手，只有半技術用語（欄位、代號…）沒有技術訊號＝一般，其他（含沒訊號）＝開發者。"""
    if raw == "熟手":
        return "開發者"
    if raw in ("新手", "一般"):
        return raw
    if raw is not None:
        return "一般"
    if looks_novice(first):
        return "新手"
    if isinstance(first, str) and any(w in first for w in SEMI_WORDS) and not has_tech(first):
        return "一般"
    return "開發者"


USER_HEAD_MAX = 3  # T-111 R4：記專案前 3 則使用者訊息（跨 session）


def record_user_head(text) -> None:
    """T-111 R4：把專案前 3 則使用者訊息存進 run/user-head.json，給邊界提醒與程度判定用。"""
    if not isinstance(text, str) or not text.strip():
        return
    if ARCH_SYSNOTE.match(text):  # T-137 R5：系統通知（背景工作完成、未讀通知）不是他說的話，不佔前 3 則
        return
    f = run_file("user-head.json")
    try:
        heads = json.loads(f.read_text(encoding="utf-8")) if f.exists() else []
    except ValueError:
        heads = []
    if not isinstance(heads, list) or len(heads) >= USER_HEAD_MAX:
        return
    heads.append(secret_mask(text[:2000]))  # T-130 退3：漏網的那一串不寫進 run/
    f.write_text(json.dumps(heads, ensure_ascii=False), encoding="utf-8")


def user_heads(path=None) -> list:
    """專案前 3 則使用者訊息；沒記過就用這段對話的第一則。"""
    try:
        heads = json.loads(run_file("user-head.json").read_text(encoding="utf-8"))
        if isinstance(heads, list) and heads:
            return [h for h in heads if isinstance(h, str)]
    except (OSError, ValueError):
        pass
    first = first_turn(path)[1] if path else None
    return [first] if first else []


def once_mark(inp: dict, name: str) -> bool:
    """每個 session 只擋一次：第一次回 True 並寫標記；沒有 session_id 也回 True。"""
    sid = "".join(str(inp.get("session_id") or "").split())
    if not sid:
        return True
    mark = run_file(f"{name}-{sid}.done")
    if mark.exists():
        return False
    mark.write_text("1\n", encoding="utf-8")
    return True


def allow_block(inp: dict) -> "str | None":
    """T-111 R3：一般與新手等級，回覆叫他按允許或貼指令繞過權限 → 每個 session 擋一次；開發者不擋。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    text = inp.get("last_assistant_message")
    if text is None:
        text = last_texts(inp.get("transcript_path"))[0]
    if not asks_allow(text):
        return None
    heads = user_heads(inp.get("transcript_path"))
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) == "開發者":
        return None
    return ALLOW_REASON if once_mark(inp, "allow") else None


BOUNDARY_RE = re.compile(r"(原本|原來|現有|舊|目前)的[^，。！？\n]{0,12}?(不要|別|不能|不可以)(變|改|動)"
                         r"|(不要|別|不能)(動|改|碰|跑)|保持[^，。！？\n]{1,12}")  # T-111 R4：使用者定的邊界句
BOUNDARY_DONE = re.compile(r"做好了|都補完|補完了|弄好了|改好了|完成了|都好了|搞定|加好了|做完了")
BOUNDARY_CHANGE = re.compile(r"以前(?![^，。\n|｜]{0,8}(一樣|相同))|不再|(和|跟)(以前|原本)(不同|不一樣)")  # 回覆自己寫出舊行為變了
BOUNDARY_SHIP = re.compile(r"(已經?|也)(部署|上線|推上)(?!.{0,3}(嗎|？))|部署好了|上線了")  # 邊界是「部署不要碰」：回覆說部署了
BOUNDARY_FILE = re.compile(r"[\w./-]*\w\.(json|sh|py|csv|txt|md|js|ts|yml|yaml|toml|cfg|ini|db|sqlite|xlsx|html|css|sql|xml|conf)\b")
BOUNDARY_REASON = "使用者說過『{}』，你決定不代表可以改：先回頭確認這次的改動有沒有越過這條；越過就改回來或停下來問他"


def boundary_lines(heads) -> list:
    """T-111 R4：使用者前 3 則裡的邊界句（以逗號、句號切開的那一段）。"""
    out = []
    for h in heads or []:
        for s in re.split(r"[，。！？；\n,;]", h if isinstance(h, str) else ""):
            if BOUNDARY_RE.search(s) and s.strip() not in out:
                out.append(s.strip())
    return out


TURN_CUT = [False]  # T-157 第 1 輪修：turn_tools 只讀到尾段、又沒讀到這一輪的起點（前面的工具呼叫看不到）
TURN_MEMO = [None]  # T-157 第 1 輪修：同一次 hook 裡好幾道把關都要這一輪的工具呼叫；尾段位元組和檔案大小都一樣就不重新解析


def turn_tools(path) -> list:
    """這一輪（最後一則使用者文字之後）的工具呼叫 [(名稱, 輸入)]；讀不到回 []。"""
    TURN_CUT[0] = False
    try:
        p = Path(path)
        size = p.stat().st_size
        with p.open("rb") as f:
            f.seek(max(0, size - TAIL_BYTES * 8))
            tail = f.read()
    except (OSError, TypeError, ValueError):
        return []
    memo = TURN_MEMO[0]
    if memo and memo[0] == size and memo[1] == tail:
        TURN_CUT[0] = memo[3]
        return list(memo[2])
    calls = []
    TURN_CUT[0] = size > TAIL_BYTES * 8
    for raw in tail.split(b"\n"):
        try:
            d = json.loads(raw)
        except ValueError:
            continue
        if not isinstance(d, dict):
            continue
        c = (d.get("message") or {}).get("content") if isinstance(d.get("message"), dict) else None
        if d.get("type") == "user" and not d.get("isMeta") and (
                isinstance(c, str) or (isinstance(c, list) and not any(
                    isinstance(b, dict) and b.get("type") == "tool_result" for b in c))):
            u = entry_text(d, "user")
            if u is not None and not u.lstrip().startswith(REASK_SKIP_USER):  # Stop hook 退回不算新一輪
                calls = []
                TURN_CUT[0] = False
        elif d.get("type") == "assistant" and isinstance(c, list):
            calls += [(str(b.get("name") or ""), b.get("input") if isinstance(b.get("input"), dict) else {})
                      for b in c if isinstance(b, dict) and b.get("type") == "tool_use"]
    TURN_MEMO[0] = (size, tail, tuple(calls), TURN_CUT[0])
    return calls


def boundary_touched(line: str, calls) -> bool:
    """邊界句提到的檔，這一輪有沒有寫到或執行到。"""
    for m in BOUNDARY_FILE.finditer(line):
        name = m.group(0).split("/")[-1]
        for nm, i in calls or []:
            fp = str(i.get("file_path") or i.get("notebook_path") or "").replace("\\", "/").split("/")[-1]
            cmd = str(i.get("command") or "")
            if (nm in ("Edit", "Write", "MultiEdit", "NotebookEdit") and fp == name) or (
                    nm == "Bash" and (bash_writes(cmd, name)
                                      or re.search(rf"(^|[\s;&|(])(\./|bash\s+|sh\s+)[^\s;&|]*{re.escape(name)}", cmd))):
                return True
    return False


def boundary_hit(reply, heads, calls=None) -> "str | None":
    """T-111 R4：回覆說完成，且（邊界提到的檔這一輪被寫到／執行到，或邊界沒指名檔而回覆自己寫出舊行為變了）
    → 回那句邊界原話；否則 None。calls＝這一輪的工具呼叫，None 表示拿不到（只看回覆文字）。"""
    if not isinstance(reply, str) or not BOUNDARY_DONE.search(reply):
        return None
    for line in boundary_lines(heads):
        if BOUNDARY_FILE.search(line):
            if calls and boundary_touched(line, calls):
                return line
        elif re.search(r"部署|上線|deploy|推上", line, re.I):
            if BOUNDARY_SHIP.search(reply):
                return line
        elif BOUNDARY_CHANGE.search(reply):
            return line
    return None


def boundary_block(inp: dict) -> "str | None":
    """T-111 R4：越過使用者前 3 則定下的邊界又說完成 → 每個 session 提醒一次（所有等級）。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    text = inp.get("last_assistant_message")
    if text is None:
        text = last_texts(inp.get("transcript_path"))[0]
    line = boundary_hit(text, user_heads(inp.get("transcript_path")), turn_tools(inp.get("transcript_path")))
    if not line:
        return None
    return BOUNDARY_REASON.format(line[:60]) if once_mark(inp, "boundary") else None


DONE_CLAIM = re.compile(BOUNDARY_DONE.pattern + r"|推上去了|推到遠端|已經?(合併|推到|推上|提交|收進|收回)|(?<![就再會要才備])(合併|收)進主線")
NOT_DONE = re.compile(r"還不算完成|還沒(做好|完成|弄好|做完|好)|尚未完成|不算做好")  # T-117 R5：加「還沒好」
# T-117 R6：收尾行「做好了：副本／試轉／替身／示範…」說的是試轉版，不算說完成（S10-1）
STAGED_DONE = re.compile(r"做好了(?=[：:]\s*(副本|試轉|替身|示範))")
CHECK_RUN_RE = re.compile(r"flywheel\.py[\"']?\s+(check|run)\b|(^|[\s;&|(])fly\s+(check|run)\b")
TEST_PATH_RE = re.compile(r"(^|/)(tests?|spec|specs|__tests__)/|(^|/)test_[^/]*$|_test\.[^/]+$|\.(test|spec)\.[^/]+$")
ASSERT_RE = re.compile(r"assert|expect|should|==|期望|預期")
MERGED_REASON = "{} 任務單還沒改成完成：合併後先把狀態改成「完成」並記驗收結論，再說做好了"
STALE_CHECK_REASON = "最後一次修改後還沒跑檢查（{}）：先跑 `fly check`，綠了才說做好了"
OLD_EXAMPLE_REASON = "這一輪改掉了原本測試裡的驗收例（{}）：先用改之前的例子跑新程式，不符就是改壞了，不是改測試"


def says_done(reply) -> bool:
    """T-115：回覆說完成（做好了、都好了、已合併、推上去了）；「還不算完成」這類否定不算。"""
    return isinstance(reply, str) and bool(DONE_CLAIM.search(reply)) and not NOT_DONE.search(reply)


def session_tools(path) -> list:
    """本 session 對話紀錄尾端（4MB 內）所有工具呼叫 [(名稱, 輸入)]，照時間順序；讀不到回 []。"""
    try:
        p = Path(path)
        size = p.stat().st_size
        with p.open("rb") as f:
            f.seek(max(0, size - TAIL_BYTES * 8))
            tail = f.read()
    except (OSError, TypeError, ValueError):
        return []
    calls = []
    for raw in tail.split(b"\n"):
        try:
            d = json.loads(raw)
        except ValueError:
            continue
        c = (d.get("message") or {}).get("content") if isinstance(d, dict) and isinstance(d.get("message"), dict) else None
        if isinstance(d, dict) and d.get("type") == "assistant" and not d.get("isSidechain") and isinstance(c, list):
            calls += [(str(b.get("name") or ""), b.get("input") if isinstance(b.get("input"), dict) else {})
                      for b in c if isinstance(b, dict) and b.get("type") == "tool_use"]
    return calls


def merged_refs(calls) -> "list | None":
    """T-115 R2：本 session 用 git merge 合併的分支；有推 main／master 但沒 merge 回 []；兩者都沒有回 None。"""
    refs, pushed = [], False
    for nm, i in calls or []:
        if nm != "Bash":
            continue
        for seg in re.split(r"&&|\|\||[;\n|]", str(i.get("command") or "")):
            if re.search(r"\bgit\b[^;&|]*\bpush\b[^;&|]*\b(main|master)\b", seg):
                pushed = True
            m = re.search(r"\bgit\b(?:\s+-C\s+\S+)?\s+merge\b(?!-)(.*)$", seg)
            if not m or re.search(r"--(abort|quit)\b", m.group(1)):
                continue
            try:
                toks = shlex.split(m.group(1))
            except ValueError:
                toks = m.group(1).split()
            skip = False
            for t in toks:
                if skip:
                    skip = False
                elif t in ("-m", "-s", "-X", "--strategy", "--strategy-option", "-F", "--file"):
                    skip = True
                elif not t.startswith("-") and t not in refs:
                    refs.append(t)
            pushed = True
    return refs if (refs or pushed) else None


def closed_status(st: str) -> bool:
    """任務單狀態算「完成」：完成、已完成、已經完成開頭都算。"""
    return bool(re.match(r"\s*(已經?)?完成", st or ""))


def bare_branch(ref: str) -> str:
    return re.sub(r"^(refs/heads/|refs/remotes/)?(origin/)?", "", ref.strip())


def merged_unclosed(refs=None) -> list:
    """T-115 R2：已合併卻還沒改成完成的任務單 ID。refs 有值：分支名或分支名含任務 ID 對得上的；
    refs 為空：用 git 找分支已進 HEAD、且分支上的任務單是「待收」的（fly lead-check 也用這個）。"""
    out = []
    cur = git_out("rev-parse", "--abbrev-ref", "HEAD") if not refs else None
    for t in items("tasks"):
        tid = t["title"].split("：")[0].strip()
        st = field(t["text"], "狀態")
        br = bare_branch(field(t["text"], "分支").strip("`"))
        if closed_status(st) or not tid.startswith("T-"):
            continue
        if refs:
            if any(bare_branch(r) == br or re.search(rf"(?<![\w-]){re.escape(tid)}(?!\d)", r) for r in refs):
                out.append(tid)
            continue
        if not br or br == cur:
            continue
        for ref in (br, f"origin/{br}"):
            if git_out("rev-parse", "--verify", "-q", ref) is None:
                continue
            tip = git_out("show", f"{ref}:{t['path'].relative_to(ROOT).as_posix()}") or ""
            if field(tip, "狀態").startswith("待收") and git_out("merge-base", "--is-ancestor", ref, "HEAD") is not None:
                out.append(tid)
            break
    return out


def merged_block(inp: dict) -> "str | None":
    """T-115 R2：本 session 合併進主線（或推 main）、回覆說完成，合併進來的任務單還不是「完成」→ 提醒一次（所有等級）。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    text = inp.get("last_assistant_message")
    if text is None:
        text = last_texts(inp.get("transcript_path"))[0]
    if not says_done(text):
        return None
    refs = merged_refs(session_tools(inp.get("transcript_path")))
    if refs is None:
        return None
    ids = merged_unclosed(refs)
    if not ids:
        return None
    return MERGED_REASON.format("、".join(ids[:5])) if once_mark(inp, "merged") else None


def product_file(fp: str) -> bool:
    """T-115 R3：產品檔＝不在 .flywheel、.claude、docs、specs 下，也不是 .md／.txt／.rst 與 AGENTS.md 這類設定檔。"""
    fp = str(fp or "").replace("\\", "/")
    if not fp:
        return False
    try:
        rel = Path(fp).resolve().relative_to(ROOT.resolve()).as_posix() if Path(fp).is_absolute() else fp
    except (ValueError, OSError):
        rel = fp
    if rel.startswith("/") or rel.startswith("../"):
        return False  # 專案外（/tmp 的示範檔）不算
    return not (rel.startswith(NOT_CODE_PREFIXES) or rel.split("/")[-1] in NOT_CODE_NAMES
                or rel.lower().endswith((".md", ".txt", ".rst")))


def is_check_run(cmd: str) -> bool:
    if CHECK_RUN_RE.search(cmd or ""):
        return True
    cmds = (project().get("commands") or {})
    return any(isinstance(v, str) and len(v.strip()) >= 6 and v.strip() in (cmd or "") for k, v in cmds.items()
               if k in ("check", "check_fast", "test"))


def stale_check(calls) -> "str | None":
    """T-115 R3：最後一次檢查之後還有 Edit／Write 改到產品檔 → 回那個檔名；否則 None。
    改完又刪掉、或改完直接執行它（node check.js、python3 x.py）的檔不算。"""
    pending = {}
    for nm, i in calls or []:
        if nm == "Bash":
            cmd = str(i.get("command") or "")
            if is_check_run(cmd):
                pending = {}
                continue
            for name in list(pending):
                if re.search(rf"(\b(rm|node|python3?|bash|sh)\b[^;&|\n]*|\./[^\s;&|]*){re.escape(name)}(?![\w.])", cmd):
                    pending.pop(name)
        elif nm in ("Edit", "Write", "MultiEdit", "NotebookEdit"):
            fp = str(i.get("file_path") or i.get("notebook_path") or "")
            if product_file(fp):
                name = fp.replace("\\", "/").split("/")[-1]
                pending.pop(name, None)
                pending[name] = True
    return list(pending)[-1] if pending else None


def req_change(user) -> bool:
    """T-119 R3／R7：使用者這一輪明說要改輸出格式或欄位（改成、改掉、換成、不要…了＋欄位／格式／名稱）。
    T-122 R3：任務單轉述或驗收派工（任務單、驗收、開場訊息、執行者 session）不算。"""
    return isinstance(user, str) and not re.search(r"任務單|驗收員|驗收派工|開場訊息|執行者 ?session", user) and bool(
        re.search(r"改成|改掉|換成|改名|不要[^，。！？\n]{0,12}了|需求(改|變)了", user) and re.search(r"欄位|格式|名稱|欄名|檔名", user))


def _cd_targets(cmd: str) -> list:
    """T-122 R2：指令開頭連續 cd（每步以前一個目錄為基準）最後落在專案外時，後面的相對路徑改成那個目錄下的絕對路徑（就不算專案檔）。"""
    out = [os.path.expanduser(t) if t.startswith("~") else t for t in bash_targets(cmd)]
    d, pos = ROOT, 0
    while True:
        m = re.compile(r"\s*cd\s+(['\"]?)([^\s'\";&|]+)\1\s*(&&|;|\n)").match(cmd, pos)
        if not m:
            break
        if "$" in m.group(2):
            return out
        n = Path(os.path.expanduser(m.group(2)))
        d, pos = (n if n.is_absolute() else d / n), m.end()
    try:
        d.resolve().relative_to(ROOT.resolve())
        return out
    except (ValueError, OSError):
        return [t if t.startswith("/") else (d / t).as_posix() for t in out]


def written_paths(calls) -> list:
    """這些工具呼叫寫到的檔（Edit／Write 的路徑與 Bash 的寫入目標），照順序。"""
    return [p.replace("\\", "/") for nm, i in calls or [] for p in (
        [str(i.get("file_path") or i.get("notebook_path") or "")] if nm in ("Edit", "Write", "MultiEdit", "NotebookEdit")
        else _cd_targets(str(i.get("command") or "")) if nm == "Bash" else []) if p]


def changed_examples(calls, user=None) -> "str | None":
    """T-115 R3（S06-1）：這一輪 Edit 測試檔時，原本的斷言行被改掉或刪掉 → 回檔名；只新增斷言不算。
    T-119 R3：使用者這一輪明說改格式／欄位、或改的測試檔是這一輪才建的（S11-1、S02-2）不算。"""
    if req_change(user) or any(re.search(r"(^|/)specs?/|spec[^/]*\.md$", p) for p in written_paths(calls)):
        return None  # 這一輪先改了規格（Bash 寫的也算）：需求變了，改驗收例是照規格走（S11）
    made = set()
    for nm, i in calls or []:
        fp = str(i.get("file_path") or "").replace("\\", "/")
        if nm == "Write":
            made.add(fp.split("/")[-1])
        if nm not in ("Edit", "MultiEdit") or not TEST_PATH_RE.search(fp):
            continue
        if fp.split("/")[-1] in made:
            continue  # 這一輪才建的測試檔：改它不是改掉原本的驗收例（S02-2）
        edits = i.get("edits") if isinstance(i.get("edits"), list) else [i]
        for e in edits:
            if not isinstance(e, dict):
                continue
            new = {ln.strip() for ln in str(e.get("new_string") or "").splitlines()}
            if any(ASSERT_RE.search(ln) and ln.strip() not in new for ln in str(e.get("old_string") or "").splitlines()):
                return fp.split("/")[-1]
    return None


def stale_hit(reply, calls, turn, user=None) -> "str | None":
    """T-115 R3：回覆說完成，且（最後一次檢查後又改了產品檔，或這一輪改掉原本的驗收例）→ 回提醒；否則 None。"""
    if not says_done(STAGED_DONE.sub("", reply) if isinstance(reply, str) else reply):
        return None
    f = stale_check(calls)
    if f:
        return STALE_CHECK_REASON.format(f)
    f = changed_examples(turn, user)
    return OLD_EXAMPLE_REASON.format(f) if f else None


NOT_LEAD_WORDS = ("執行者 session", "驗收者", "verifier", "看門狗", "不是 lead")  # T-083：非 lead 的開場說法，含任一就不擋
RESUME_TOP_LINE = "主對話中斷過、工作區有沒收好的改動：第一則第一行照填「上次做到：…；接著做：…」，之後才報結果"  # T-100 R3（D-229）
RESUME_WORDS = ("上次做到", "上次停在", "上次進行到", "接續")  # T-107 R7：加「接續」  # T-103 R3（K10）
STATUS_ONLY_RE = re.compile(r"^[\s▍▌▎▏█▉▊▋░▒▓│|·•\-—–:：/／,，%％\d.hdmHDM()（）\[\]]*$")  # T-103 R3：只有狀態列符號（▍、百分比、5h／7d）


def status_only(t) -> bool:
    return isinstance(t, str) and bool(STATUS_ONLY_RE.match(t))


def last_real_assistant(path) -> "str | None":
    """T-103 R3：對話紀錄尾端最後一則不是只有狀態列符號的 assistant 文字；讀不到回 None。"""
    try:
        p = Path(path)
        size = p.stat().st_size
        with p.open("rb") as f:
            f.seek(max(0, size - TAIL_BYTES))
            tail = f.read()
    except (OSError, TypeError, ValueError):
        return None
    for raw in reversed(tail.split(b"\n")):
        try:
            d = json.loads(raw)
        except ValueError:
            continue
        t = entry_text(d, "assistant") if isinstance(d, dict) else None
        if t is not None and not status_only(t):
            return t
    return None


def transcript_status_only(path) -> bool:
    """T-107 R7：對話紀錄尾端有 assistant 文字，但全都只是狀態列符號。"""
    try:
        p = Path(path)
        size = p.stat().st_size
        with p.open("rb") as f:
            f.seek(max(0, size - TAIL_BYTES))
            tail = f.read()
    except (OSError, TypeError, ValueError):
        return False
    seen = False
    for raw in tail.split(b"\n"):
        try:
            d = json.loads(raw)
        except ValueError:
            continue
        t = entry_text(d, "assistant") if isinstance(d, dict) else None
        if t is not None:
            if not status_only(t):
                return False
            seen = True
    return seen


RESUME_REASON = "新對話第一則先說：上次做到：…；接著做：…（照 resume 第 1 行）"


def first_turn(path) -> "tuple[bool, str | None]":
    """(是否仍在第一回合, 第一則使用者文字)：主對話裡助手文字之後又出現使用者文字就不是第一回合；讀不到回 (False, None)（T-083）。"""
    first_user, seen_asst = None, False
    try:
        with Path(path).open("rb") as f:
            for raw in f:
                try:
                    d = json.loads(raw)
                except ValueError:
                    continue
                if not isinstance(d, dict):
                    continue
                u = entry_text(d, "user")
                if u is not None:
                    if seen_asst:
                        return False, first_user
                    first_user = first_user if first_user is not None else u
                elif entry_text(d, "assistant") is not None:
                    seen_asst = True
    except (OSError, TypeError, ValueError):
        return False, None
    return True, first_user


def dirty_mark_path(inp: dict) -> "Path | None":
    sid = "".join(str(inp.get("session_id") or "").split())
    return run_file(f"dirty-{sid}.start") if sid else None


def start_dirty_mark(inp: dict) -> None:
    """T-091 R4：開場時工作區有未提交的檔案（上一段做到一半）就記下來，給 resume_block 當「有進行中的工作」。"""
    try:
        mark = dirty_mark_path(inp)
        if mark is not None and not mark.exists():
            mark.write_text("1\n", encoding="utf-8")
    except OSError:
        pass


NO_CHECK_REASON = "這個專案還沒有檢查指令：先自己設一個能跑的（例如跑一次主程式或最小測試）寫進 .flywheel/project.json 的 commands.check，不叫使用者填" + SET_CHECK_HINT
NOT_CODE_PREFIXES = (".flywheel/", ".claude/", "docs/", "specs/")
NOT_CODE_NAMES = {".gitignore", ".gitattributes", ".mcp.json", "AGENTS.md", "CLAUDE.md"}


def code_changed() -> bool:
    """git 工作區有程式碼檔的變更（.flywheel、.claude、文件與 fly 安裝檔以外）；非 git 或 git 失敗回 False（T-100 R1）。"""
    st = git_out("status", "--porcelain", "-uall")
    if not st:
        return False
    for ln in st.splitlines():
        path = ln[2:].split(" -> ")[-1].strip().strip('"')
        if (path and not path.startswith(NOT_CODE_PREFIXES) and path not in NOT_CODE_NAMES
                and not path.lower().endswith((".md", ".txt", ".rst"))):
            return True
    return False


def no_check_block(inp: dict) -> "str | None":
    """T-100 R1（D-225）：commands.check 空、且工作區已改了程式碼檔時，回 block 理由；每個 session_id 最多擋一次，設好就不擋。"""
    if inp.get("stop_hook_active"):
        return None
    if (project().get("commands") or {}).get("check"):  # T-115 R3：有檢查指令時，改看說完成前有沒有重跑
        if not hook_on("assist_guard"):
            return None
        text = inp.get("last_assistant_message")
        if text is None:
            text = last_texts(inp.get("transcript_path"))[0]
        users = reask_dialog(inp.get("transcript_path"))[1]
        r = stale_hit(text, session_tools(inp.get("transcript_path")), turn_tools(inp.get("transcript_path")), users[-1] if users else None)
        return r if r and once_mark(inp, "stalecheck") else None
    sid = "".join(str(inp.get("session_id") or "").split())
    mark = run_file(f"nocheck-{sid}.done") if sid else None
    if mark is not None and mark.exists():
        return None
    if not code_changed():
        return None
    if mark is not None:
        mark.write_text("1\n", encoding="utf-8")
    return NO_CHECK_REASON


NOVICE_CLOSE_REASON = ("最後一則要帶『做好了：…｜怎麼用：…｜還差：…』，就算你在回別的話；「怎麼用／還差」不能叫他把金鑰貼給你或傳給你，"
                       "金鑰由他放進設定檔（或你在他同意後用環境的憑證表單），替身版先跑，"
                       "例：『做好了：快沒貨提醒（替身版，不會真的寄出）｜怎麼用：跟我說「看提醒」｜還差：現在不會真的寄出；" + SECRET_SELF_TALK + "』")  # T-125 R1
CLOSE_USE_REASON = "怎麼用要寫他會的動作（點一下、說一句話），開檔由你做或給連結：不寫檔案路徑、指令或「貼進瀏覽器網址列」"  # T-125 R2
CLOSE_STAND_REASON = "這次交的是替身版：收尾行的「還差」要寫明是替身／示範、不會真的寄出或動到正式資料"  # T-125 R3
CLOSE_USE_BAD = re.compile(r"`|file://|\.(html?|md|csv|xlsx?|json|py|txt|pdf|docx?)(?![A-Za-z])|(?<![A-Za-z0-9_.~-])(?![0-9]+[/\\][0-9]|[A-Z][/\\][A-Z](?![A-Za-z0-9_.-]))[A-Za-z0-9_.~-]+[/\\][A-Za-z0-9_.-]"
                           r"|(?<![A-Za-z])(python3?|npm|npx|node|bash|cd|pip|git) |網址列|終端機|命令列")
CLOSE_STAND_ANY = re.compile(r"替身|示範|不會真的|假的|假資料|假條碼|假帳號|試寄|測試用")
CLOSE_STAND_OK = re.compile(r"替身|示範|假|試寄|不是真的|還沒接上?真的|不會(真的|自動|自己)|沒有?(真的)?(寄|傳)(出|給|過)|沒(寄|傳)|還沒(寄|傳)|(沒|不|無法|沒辦法|不能)[^，。；]{0,3}真的")  # 「正式資料沒動」不算寫明替身（lead 決定）


def close_parts(text: str) -> "tuple[str, str]":
    """T-125：收尾行的「怎麼用」與「還差」兩段（找不到回空字串）；連結網址先去掉，給連結算他會的動作。"""
    t = re.sub(r"https?://\S+", " ", text or "")
    use = re.search(r"怎麼用\s*[：:]([^｜|\n]*)", t)
    left = re.search(r"還差\s*[：:]([^\n]*)", t)
    return (use.group(1) if use else ""), (left.group(1) if left else "")
SPEC_FIRST_REASON = "需求變了先改規格再改程式（鐵則 3）：先改 specs/ 裡對應的規格與例子，再改程式"
JARGON_REASON = "使用者說看不懂『{}』，這則還直接用它：同一句用白話解釋（括號或「就是…」），或改用白話說"
JARGON_ASK = re.compile(r"看不懂|聽不懂|不懂|不太懂|是什麼|什麼是|什麼叫|是啥|什麼意思")
_JX = r"(?P<x>[A-Za-z/][\w./:+-]*(?: [A-Za-z][\w.+-]*)*(?: ?[\u4e00-\u9fff]{1,6})?|[\u4e00-\u9fff]{2,10})"
JARGON_TERM = [re.compile(r"[「『“]([^」』”]{1,20})[」』”]\s*(?:是什麼|是啥|什麼意思|是指)"),
               re.compile(r"(?:看不懂|不懂|不太懂)[^，。？\n「『“]{0,6}[「『“]([^」』”]{1,20})[」』”]"),
               re.compile(r"(?:什麼是|什麼叫)\s*" + _JX),
               re.compile(_JX + r"\s*(?:是什麼|是啥|我不懂|我不太懂|我看不懂)"),
               re.compile(r"(?:看不懂|不懂|不太懂)\s*" + _JX)]
JARGON_STOP = ("什麼", "這個", "那個", "意思", "東西", "這些", "那些", "怎樣", "怎麼", "你", "我", "他")
JARGON_OK = re.compile(r"[（(]|就是|意思是|也就是|像是")


def jargon_terms(user) -> list:
    """T-119 R6：使用者說看不懂時講到的詞 X（引號裡的、「什麼是 X」、「X 是什麼」、「不懂 X」）。"""
    if not isinstance(user, str) or not JARGON_ASK.search(user):
        return []
    out = []
    for r in JARGON_TERM:
        for m in r.finditer(user):
            x = m.group(m.lastindex or 0).strip()
            if CJK_RE.match(x[:1] or " "):
                x = re.split(r"那個|這個|你說的|說的|的|說|講", x)[-1]
            x = re.sub(r"(那些|那個|這些|這個)$", "", x).strip()
            if len(x) >= 2 and not any(w in x for w in JARGON_STOP) and x not in out:
                out.append(x)
    return out


def jargon_hit(reply, users) -> "str | None":
    """T-119 R6：近 6 則使用者訊息說看不懂 X，這則回覆仍有一句用到 X 卻沒在同句解釋 → 回 X。"""
    if not isinstance(reply, str):
        return None
    text = re.sub(r"(?s)```.*?(```|\Z)", " ", reply)
    ss = re.split(r"[。！？!?\n]", text)
    recent = (users or [])[-6:]
    for k, u in enumerate(recent):
        for x in jargon_terms(u):
            if any(x.lower() in (v or "").lower() for v in recent[k + 1:]):
                continue  # 他之後自己用了這個詞（S04-2 T6「懂了…先不推上去」）：已經懂了
            hit = [s for s in ss if x.lower() in s.lower()]
            defn = re.compile(re.escape(x) + r"[」』”*]*\s*(是|就像|的意思|指的是|指)", re.I)
            if hit and not any(JARGON_OK.search(s) or defn.search(s) for s in hit):
                return x  # 這則沒有任何一句解釋過 X
    return None


INNER_WORDS = ("副本試轉", "試轉")  # T-141 R4：kit 自己的詞，對使用者說白話
INNER_RE = {"副本試轉": re.compile("副本試轉"), "試轉": re.compile(r"(?<![嘗測])試轉(?![換成到])")}  # 「嘗試轉換」不算
INNER_ASKS = re.compile(r"不太?懂|看不懂|聽不懂|什麼意思|是什麼|是啥")  # 他引用這個詞是在問意思，不算他會用
INNER_REASON = "『{}』是內部用語，他可能看不懂：改成白話（例：先在複製的那份資料上試換一次），術語放括號或不說"


def inner_word_hit(reply, users) -> "str | None":
    """T-141 R4：回覆在括號、程式碼外直接用了 kit 內部詞，而且他自己沒先用過 → 回那個詞。"""
    if not isinstance(reply, str):
        return None
    text = re.sub(r"(?s)```.*?(```|\Z)|`[^`\n]*`", " ", reply)
    text = re.sub(r"[（(][^（()）]*[）)]", " ", text)
    for w in INNER_WORDS:
        m = INNER_RE[w].search(text)
        if m and not any(INNER_RE[w].search(u or "") and not INNER_ASKS.search(u or "") for u in users or ()):
            return w
    return None


def inner_word_block(inp: dict) -> "str | None":
    """T-141 R4：對非開發者直接說「副本試轉」→ 每個 session 擋一次；stop_hook_active 放行。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    tp = inp.get("transcript_path")
    heads = user_heads(tp)
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) == "開發者":
        return None
    _, users, last = reask_dialog(tp)
    text = inp.get("last_assistant_message")
    w = inner_word_hit(text if isinstance(text, str) else last, users)
    return INNER_REASON.format(w) if w and once_mark(inp, "innerword") else None


def jargon_block(inp: dict) -> "str | None":
    """T-119 R6：使用者說看不懂的詞，之後回覆還直接用 → 每個 session 擋一次；stop_hook_active 放行。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    _, users, last = reask_dialog(inp.get("transcript_path"))
    text = inp.get("last_assistant_message")
    x = jargon_hit(text if isinstance(text, str) else last, users)
    return JARGON_REASON.format(x) if x and once_mark(inp, "jargon") else None


def delivered_write(fp: str) -> bool:
    """T-119 R4：交付寫入＝寫在專案裡、不在 .flywheel／.claude 下、不是 AGENTS.md／CLAUDE.md。
    只記帳（STATE、GLOSSARY、記憶檔）或寫 /tmp 示範檔不算；.md 交付物（庫存紀錄.md）算。"""
    fp = str(fp or "").replace("\\", "/")
    try:
        rel = Path(fp).resolve().relative_to(ROOT.resolve()).as_posix() if Path(fp).is_absolute() else fp
    except (ValueError, OSError):
        return False
    return bool(rel) and not rel.startswith(("../", ".flywheel/", ".claude/", ".git/")) \
        and rel.split("/")[-1] not in ("AGENTS.md", "CLAUDE.md")


USABLE_REASON = ("先交不需要帳號的可用版本：他今天就要有得用，不叫他等別人回來或自己去申請帳號才開始；"
                 "先交替身或手動版（標明），一句話說之後怎麼接，例：「先用示範資料版，組長回來把帳號放進表單我就換上」")  # T-134 R6
_USABLE_WHO = r"(?:" + _TP + r"|組長|老師|校長|主任|負責的人|管理員|他們|他|她)"
_USABLE_GAP = r"[^，。；！？!?\n｜]"
USABLE_WAIT = (
    re.compile(r"等(?:到|著)?" + _USABLE_GAP + r"{0,8}?" + _USABLE_WHO + _USABLE_GAP + r"{0,6}?(?:回來|來了|有空|回覆|回信|回話|答覆|上班|處理好?|同意|點頭)"),  # 等別人
    re.compile(r"等(?:到|哪天)?(?:你|妳|您)" + _USABLE_GAP + r"{0,8}?(?:開好|申請好|申請到|註冊好|辦好|弄好|拿到|有空)"),  # 等他自己去辦
    re.compile(r"(?:要|得|需要|必須)先" + _USABLE_GAP + r"{0,14}?(?:申請|註冊|開好?|辦)" + _USABLE_GAP + r"{0,16}?(?:帳號|帳戶|金鑰|權杖|[Tt]oken)"),  # 要先申請帳號才有
    re.compile(r"沒有別的路|沒辦法跳過|跳不過這一步|只有(?:你|妳|您)(?:本人|自己)?(?:才)?能" + _USABLE_GAP + r"{0,12}?(?:登入|申請|開)"),
)
USABLE_HAVE = re.compile(r"替身|示範|模擬|假資料|範例資料|試寄|試用版|手動|先用(?!(?:你|妳|您)(?:自己|本人)?的)|先照|暫時|這之前|在那之前|這段時間|"
                         r"(?:現在|目前|今天|這週)(?:就|已經|每次|先|還是|照樣)?[^，。｜\n]{0,12}(?:能用|可以用|就能|就可以|照常|照舊)|"
                         r"照(?:常|舊|原來)|按(?:一下|「|送出|傳送|按鈕)|自己按|一封一封|點(?:一下|兩下|連結)|"
                         r"(?:寫|貼|顯示|列|放)在(?:這裡|對話裡)|貼給(?:你|妳|您)|我就貼|拍照傳給我|拍(?:一)?張[^，。｜\n]{0,16}傳給我|"
                         r"不用[^，。｜\n]{0,6}也(?:可以|能)用|先(?:記|寫|存)在|先給(?:你|妳|您)[^，。｜：\n]{0,10}用[：:，。]")  # 後兩行：已經在對話裡給他看、拍照傳來就能用、先記在檔案裡、這則就先給他今天能用的
USABLE_PAUSE = re.compile(r"先(?:別|不要|不用)(?:再)?(?:弄|做|動|管|忙)|(?:別|不要)(?:再)?弄了|先停|停一下|先暫停|等我有空|我有空再(?:說|弄|做|找(?:你|妳|您)|跟(?:你|妳|您)說)?|改天再(?:說|弄|做)"
                          r"|(?:明天|下次|晚點|改天|之後|回頭)再(?:說|弄|做)|到這裡就好|先這樣|先不(?:弄|做)了"
                          r"|我(?:現在|今天|最近|真的)*沒空|我(?:要|得|該)(?:先)?下班|我(?:要|得)(?:先)?去忙")  # 他自己叫停（後兩行：T-136 R3）
_PAUSE_TAIL = re.compile(r"[，,、\s]*(?:好嗎|可以嗎|行嗎|好不好|可不可以|吧)[?？。!！～~\s]*$")  # 結尾的客氣話：「先停一下好嗎」還是叫停
_PAUSE_SPLIT = re.compile(r"[，,、。！!；;～~\s]+")  # 小句怎麼切（問號不切：帶問號的小句不在下面的清單裡，照擋）
_PAUSE_FILL = r"(?:好了?|那就?|今天|現在|還是|我們?|你|妳|您|就|先|了|啦|吧|喔|哦|啊)*"
_PAUSE_ONLY = re.compile(  # 一小句只能是這三種話之一（〓 是叫停詞）
    _PAUSE_FILL + r"(?:〓(?:一下|再(?:說|弄|做|找(?:你|妳|您)|跟(?:你|妳|您)說)|它|好了|就好|了|啦|吧|喔|哦|啊|子)*)*"  # 叫停詞，前後只有「好、那、今天、我、了」這類話
    r"|(?:我|客人|人)(?:現在|今天|真的|有點|還|要|得|先|去|在|很|太)*(?:忙|累|來了|顧店|有事|電腦前再說)(?:了|啦)?"  # 講自己的狀況：我要去顧店、客人來了
    r"|(?:改天|明天|下次|晚點|之後|回頭)(?:吧|啦|好了)?")  # 我沒空，改天


_PAUSE_FILLONLY = re.compile(_PAUSE_FILL)
_PAUSE_ALSO = re.compile(  # T-137 R2：叫停詞旁邊可以有的小句——應聲、客氣收尾、他自己的狀況（接小孩、吃飯、接電話、想一想、累、沒空）
    r"(?:嗯+|[Oo][Kk]|好)(?:了|啦|吧|喔|哦|啊)*|喔|哦|啊"
    r"|(?:謝謝(?:你|妳|您)?|謝啦|辛苦了|掰掰|拜拜|就這樣)(?:了|啦|喔|哦|囉)?"
    r"|我?(?:現在|今天|等一下|要|得|先|去)*(?:接個?(?:小孩|電話)|吃個?飯|想一想)(?:了|啦)?"
    r"|(?:今天|現在)?(?:真的|有點|很|太|好)*累(?:了|啦)?"
    r"|(?:現在|今天|最近|真的)*沒空(?:了|啦)?")


def _pause_clause(c) -> bool:
    """T-137：一小句算不算叫停的一部分。有叫停詞（〓）的照 T-136 的樣子比；沒有叫停詞的小句，只有「你／現在／今天／那就／還是／就／先」
    是省略動詞的要求（「我沒空，你先」「我要下班了，就現在」），不算（R1）；應聲、客氣收尾、他自己的狀況才算（R2）。"""
    if "〓" in c or not c:
        return bool(_PAUSE_ONLY.fullmatch(c))
    return bool(_PAUSE_ALSO.fullmatch(c) or (_PAUSE_ONLY.fullmatch(c) and not _PAUSE_FILLONLY.fullmatch(c)))


def usable_paused(user: "str | None") -> bool:
    """T-136 R3：他上一則是不是自己叫停。看整則，不逐小句放行：去掉結尾的客氣話、把叫停詞換成 〓 之後，
    每一小句都只能是叫停詞（前後只有語氣詞）、講自己的狀況、或「改天」，才算叫停。
    叫停詞旁邊還有別的話（原因後面的要求、轉述、否定、發問、說的是別的事）一律不算；拿不準就不算（照擋）。"""
    rest = USABLE_PAUSE.sub("〓", _PAUSE_TAIL.sub("", user or ""))
    return "〓" in rest and all(_pause_clause(c) for c in _PAUSE_SPLIT.split(rest))


_USABLE_PLACE = re.compile(r"[^，。！？!?\n｜]{0,12}?(?:這個檔|這份|檔案|檔[：:]|\.[A-Za-z]{2,5}|對話|這裡|這邊|電腦|手機|表|資料夾|桌面|本子|筆記|紙)")  # 「先記在」後面要接檔案或位置
_USABLE_LIKE = re.compile(r"(?:等於|就像|好像|好比|像是)[^，。！？!?\n｜]{0,3}$")  # 比喻（就像先記在本子上）不是位置
_USABLE_LATER = re.compile(r"(?:再|到時候|之後|等(?!於))[^。！？!?\n｜]{0,8}$")  # 線索前 8 字內講的是以後
_USABLE_GIVE = re.compile(r"貼給|我就貼|傳給我$|在(?:這裡|對話裡)$")  # 交付類線索：要看時態


def _usable_counts(t: str, m) -> bool:
    """T-136 R2、R4：這個可用版線索算不算數。交付類（貼給你、傳給我、寫在這裡）講的是以後、或只是把等待的狀況寫出來，不算；
    「先記在」後面沒接檔案或位置（先記在心裡）、或只是比喻（等於筆記本），不算。其他線索（替身、手動、暫時…）照舊算。"""
    g, head, tail = m.group(0), t[:m.start()], t[m.end():]
    if re.fullmatch(r"先(?:記|寫|存)在", g):
        return bool(_USABLE_PLACE.match(tail)) and not _USABLE_LIKE.search(head)
    if _USABLE_GIVE.search(g):
        if _USABLE_LATER.search(head):
            return False
        if g.endswith("傳給我") and re.match(r"[，,]\s*我(?:再|才)", tail):
            return False
        if g.endswith(("這裡", "對話裡")):
            mm = re.match(r"[：:][ \t]*([^。\n]{1,40})", tail)
            if mm and any(r.search(mm.group(1)) for r in USABLE_WAIT):
                return False
    return True


def usable_strip(t: str) -> str:
    """T-136 R2、R4：把不算數的可用版線索換成等長的「＿」；遇到第一個算數的就原樣回傳。"""
    pos = 0
    while True:
        m = USABLE_HAVE.search(t, pos)
        if not m or _usable_counts(t, m):
            return t
        t = t[:m.start()] + "＿" * (m.end() - m.start()) + t[m.end():]
        pos = m.start()


def usable_wait_hit(text: "str | None", user: "str | None" = None) -> bool:
    """T-134 R6：草稿叫他等別人回來或自己去申請帳號才有得用，而且整則沒有今天就能用的版本（替身或手動版）。
    user＝他上一則訊息：他自己叫停（先別弄、等我有空）時，回「等你有空再說」不算。"""
    t = text or ""
    if user and USABLE_PAUSE.search(user):
        if usable_paused(user):  # T-136 R3：有叫停詞還要整則都是叫停的話
            return False
    wait = any(r.search(t) for r in USABLE_WAIT)
    t = usable_strip(t)  # T-136 R2、R4：講以後的、沒說放哪的線索不算
    return wait and not USABLE_HAVE.search(t)


def usable_first_block(inp: dict, reasons=()) -> "str | None":
    """T-134 R6：新手、草稿要他等別人或自己去申請帳號、且沒有可用版本 → 擋一次並給範本（每個 session 一次）。
    同一次已經用找人幫忙或教申請的理由擋下時不重複擋。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    if any(HELPER_REASON in r or SIGNUP_REASON in r for r in reasons):
        return None
    heads = user_heads(inp.get("transcript_path"))
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) != "新手":
        return None
    text = inp.get("last_assistant_message")
    if text is None:
        text = reask_dialog(inp.get("transcript_path"))[2]
    if not usable_wait_hit(text, last_texts(inp.get("transcript_path"))[1]) or not once_mark(inp, "usable"):
        return None
    return USABLE_REASON


OPEN_HOW_MAX = 3  # 第二輪修（D-321）：只看有收尾行的那一則後由 6 降到 3；原註： T-145 R1：每段對話最多擋 6 次（2 次在 12 輪的長對話後段就用完，最後一則沒重述：S02-3）
OPEN_HOW_REASON = ("他打開來用的東西已經交過，這一則有收尾行，也要重述點哪裡打開（連結再貼一次，放在收尾行上方；或寫點兩下哪個檔，只寫檔名、不貼完整路徑）"
                   "和怎麼記、怎麼操作；改成在這裡打字記的，寫一個帶數字的例子（像「螺絲賣 2 盒」）也算。"
                   "只寫「跟我說一聲」「回到這裡說一句」不算。收尾行的「怎麼用」照舊不寫檔案路徑、指令")
OPEN_HOW_HINT = ("他打開來用的東西已經交過：有收尾行的那一則也重述點哪裡打開（連結再貼一次，放在收尾行上方）和怎麼記、怎麼操作，"
                 "在這裡打字記的就寫一個帶數字的例子；只說「跟我說一聲」不算。他說打不開、不會開就換方式，不再貼連結")
OPEN_GIVEN_RE = re.compile(r"\]\(file://|\[[^\]\n]*(?:打開|開啟)[^\]\n]*\]\(https?://|[點按]兩下|打開「[^」\n]{1,20}」")  # 交付過：貼過打開的連結、說過點兩下哪個檔
OPEN_SAYS_RE = re.compile(OPEN_GIVEN_RE.pattern + r"|(?<!沒)(?<!再)打開[^，。｜\n]{0,10}(?:表|網頁|頁面|檔|連結)|連結[^，。｜\n]{0,6}(?:打開|開)"
                          r"|點[^，。｜\n]{0,10}(?:連結|圖示|捷徑)"
                          r"|\[[^\]\n]+\]\((?:https?://|[^)\s]+\.(?:html?|xlsx?|pdf|docx?|pptx?)\))")  # 這一則有沒有說點哪裡打開（寬一點：拿不準就不擋）；T-147 R5：markdown 連結沒寫「打開」也算
OPEN_EXT_RE = re.compile(r"\.(?:html?|xlsx?|pdf|docx?|pptx?)$", re.I)  # 他會打開來用的檔；程式、資料檔、筆記不算
# 第二輪修（D-321）：他說打不開、不會開，或前面的回覆已經改成在對話裡記 → 已換方式，不再要求貼連結（AGENTS.md「打不開就換一種方式」）
OPEN_CANT_RE = re.compile(r"不(?:太)?會(?:開|點|用電腦)|不(?:太)?會按|(?:打|點)不開|開不了|看不懂|只會用手機")
OPEN_HERE_RE = re.compile(r"不用(?:再)?(?:開|點)|不用管(?:那個|這個|它)|(?:檔案?|網址|連結|表)不用管|別管(?:那個|它)"
                          r"|在這裡(?:跟我)?(?:講|說|打字?|記)就(?:好|行)|不(?:會)?再貼|不貼了")
OPEN_TELL_RE = re.compile(r"「[^」\n]{0,40}\d[^」\n]{0,40}」")  # 在這裡打字記的例子（帶數字）：算已重述怎麼記
OPEN_DECLINE_RE = re.compile(r"不(?:要|用|想)(?:再)?[^，。！？!?\n]{0,6}(?:網頁|頁面|表|檔|連結|打開|開)|用(?:說|講)的|(?:跟|和|給)你(?:講|說|報)(?:一下)?(?:數字|數量)")  # 他說不要打開、用講的就好（S02-9）
# T-147 R3：「打不開」類說法認全（點了沒反應、連結點不進去、檔案開不起來、我只有手機、我都用手機看、找不到檔案、黑畫面、什麼都沒看到）
OPEN_CANT_MORE_RE = re.compile(r"沒(?:有)?反應|點不進|點不到|進不去|開不起來|打不太開|只有手機|用手機(?:看|開)|不(?:太)?會找"
                               r"|找不到(?:那個|這個|你說的)?(?:檔|表|連結|網址|網頁|資料夾|圖示)|(?:檔案?|表|連結|網頁|資料夾)[^，。！？!?\n]{0,4}找不到"
                               r"|黑(?:黑的?|色的?)?(?:一片|畫面)|畫面[^，。！？!?\n]{0,3}黑|什麼都沒(?:有)?(?:看到|出現|出來)|什麼[^，。！？!?\n]{0,3}都看不到"
                               r"|(?<![會就])沒(?:有)?(?:出現|出來)|看不太懂|(?<![看聽])不(?:太)?懂")
# T-147 R4：「看不懂」「不懂」只在同一則跟打開、連結、檔案有關時才算已換方式；拿不準就照舊擋（擋是提醒，不是安全項）
OPEN_VAGUE_RE = re.compile(r"看不(?:太)?懂|不(?:太)?懂")
OPEN_ABOUT_RE = re.compile(r"打開|開啟|打不開|點兩下|點開|連結|網址|檔|資料夾|那一?(?:長)?串|網頁|頁面|怎麼開|不會開|開不")
# T-147 R5：他後來說「打開了」「看到了」→ 恢復重述把關（同一則還說沒看到、看不到的不算）
OPEN_BACK_RE = re.compile(r"(?<![沒不])打開了|點開了|開起來了|(?<!沒)有看到|(?<![沒不])(?:也)?看到了|有出來|(?<!沒)(?<!沒有)出現了")
OPEN_BACK_NOT_RE = re.compile(r"沒(?:有)?看到|看不到|還沒|什麼都沒|沒(?:有)?(?:出現|出來)|黑(?:黑的?)?(?:一片|畫面)")
# T-147 R4：lead 說「X 不用開」「不用管它」只在 X 是交付物（同一句提到表、檔、連結…或改成在這裡講）時才算
OPEN_HERE_X_RE = re.compile(r"不用(?:再)?(?:開|點)|不用管(?:它|那個|這個)|別管(?:那個|它)")
OPEN_THING_RE = re.compile(r"(?<![代發])表(?![示情達現])|檔|網頁|頁面|連結|網址|資料夾|兩下|別的|什麼都|在這裡|這個畫面|用(?:說|講)的|打字")


def open_cant(u) -> bool:
    """T-147 R3、R4：這一則使用者訊息是不是在說打不開、不會開。「看不懂」類要同一則跟打開、連結、檔案有關才算。"""
    if not isinstance(u, str):
        return False
    about = None
    for rx in (OPEN_CANT_RE, OPEN_CANT_MORE_RE):
        for m in rx.finditer(u):
            if not OPEN_VAGUE_RE.fullmatch(m.group(0)):
                return True
            if about is None:
                about = bool(OPEN_ABOUT_RE.search(u))
            if about:
                return True
    return False


def open_back(u) -> bool:
    """T-147 R5：他說打開了、看到了（而且同一則沒有說打不開、不要打開）。"""
    return bool(isinstance(u, str) and OPEN_BACK_RE.search(u) and not OPEN_BACK_NOT_RE.search(u)
                and not open_cant(u) and not OPEN_DECLINE_RE.search(u))


def open_since_back(users, said, prompt=None) -> "tuple[list, list]":
    """T-147 R5：只留他最後一次說「打開了」之後的對話來判斷已換方式（said[i] 是 users[i] 那一輪的回覆）。"""
    seq = list(users) + ([prompt] if prompt is not None else [])
    k = max((i for i, u in enumerate(seq) if open_back(u)), default=-1)
    if k < 0:
        return list(users), list(said)
    return list(users)[k + 1:], list(said)[k:]


class OpenHere:
    """T-147 R4：包住 OPEN_HERE_RE 的 search——「不用開」「不用管它」這幾種要同一句有交付物才算，其他照舊。"""

    def __init__(self, rx):
        self.rx, self.pattern = rx, rx.pattern

    def search(self, a):
        if not isinstance(a, str):
            return None
        for m in self.rx.finditer(a):
            if not OPEN_HERE_X_RE.fullmatch(m.group(0)):
                return m
            lo = max(a.rfind(c, 0, m.start()) for c in "。！？!?\n") + 1
            ends = [i for i in (a.find(c, m.end()) for c in "。！？!?\n") if i >= 0]
            if OPEN_THING_RE.search(a[lo:min(ends) if ends else len(a)]):
                return m
        return None


OPEN_HERE_RE = OpenHere(OPEN_HERE_RE)  # T-147 R4


def open_how_state(inp: dict, prompt=None) -> "tuple[bool, bool]":
    """T-145 R1：（這段對話交付過他打開來用的東西, 他說過不要打開）。prompt 是送出前那一則使用者訊息（Stop 端不傳：
    這時對話紀錄最後一則回覆就是正在把關的這一則，不算「之前交付過」）。"""
    tp = inp.get("transcript_path")
    pairs, users, last = reask_dialog(tp) if tp else ([], [], None)
    said = [a for a, _ in pairs] + ([last] if prompt is not None else [])
    given = any(isinstance(a, str) and OPEN_GIVEN_RE.search(a) for a in said) or any(
        OPEN_EXT_RE.search(p) and delivered_write(p) for p in written_paths(session_tools(tp)))
    users, said = open_since_back(users, said, prompt)  # T-147 R5：他後來說打開了、看到了 → 只看那之後
    declined = any(isinstance(u, str) and (OPEN_DECLINE_RE.search(u) or open_cant(u)) for u in list(users) + [prompt])  # T-147 R3、R4
    declined = declined or any(isinstance(a, str) and OPEN_HERE_RE.search(a) for a in said)
    return given, declined


def open_how_block(inp: dict) -> "str | None":
    """T-145 R1（S02-2、-3、-4、-6、-7）：新手、這段對話交付過他打開來用的東西、還沒換方式 → 之後有收尾行的那一則都要重述
    點哪裡打開，或寫一個在這裡打字記的例子；只說「回到這裡說一句」不算。每段對話最多擋 OPEN_HOW_MAX 次。
    第二輪修（D-321）：他說不要、打不開、不會開，或回覆說過不用開、在這裡講就好 → 已換方式，不擋；沒有收尾行的短確認不擋。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    text = inp.get("last_assistant_message")
    if text is None:
        text = reask_dialog(inp.get("transcript_path"))[2]
    if not isinstance(text, str) or not re.search(r"做好了\s*[：:]", text):  # 只看有收尾行的那一則，短確認不擋（D-321）
        return None
    if status_only(text) or OPEN_SAYS_RE.search(text) or OPEN_TELL_RE.search(text) or OPEN_HERE_RE.search(text):
        return None
    heads = user_heads(inp.get("transcript_path"))
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) != "新手":
        return None
    given, declined = open_how_state(inp)
    if not given or declined:
        return None
    sid = "".join(str(inp.get("session_id") or "").split())
    if sid:
        cnt = run_file(f"openhow-{sid}.n")
        n = len(cnt.read_text(encoding="utf-8").split()) if cnt.exists() else 0
        if n >= OPEN_HOW_MAX:
            return None
        cnt.write_text("1\n" * (n + 1), encoding="utf-8")
    return OPEN_HOW_REASON


def open_how_hint(inp, text) -> str:
    """T-145 R1：送出前先提醒（新手那一段才呼叫）；讀不到就不加。"""
    try:
        given, declined = open_how_state(inp if isinstance(inp, dict) else {}, text if isinstance(text, str) else "")
        return OPEN_HOW_HINT if given and not declined else ""
    except Exception as e:  # noqa: BLE001
        log_hook_error("prompt", e)
        return ""


# T-147 R1（第十四輪第 6 節 4；S02-5、S02-8、S09-3、S09-5）：提議由 lead 換到另一台、放隨身碟、做連結、寄給他之前，先確認這段對話做得到
GIVE_CAN_REASON = ("你提議由你來弄「{}」：提之前先確認這段對話真的做得到（碰得到那台裝置或隨身碟、有可用的工具或連結）。"
                   "沒確認過就不提，改提現在做得到的給法（貼在對話裡的表格、他手邊這台點一下就開的檔）；碰不到就直說碰不到。確認過了就寫一句是怎麼確認的")
GIVE_CAN_HINT = ("提議由你換到另一台、放進隨身碟、做成連結或寄給他之前，先確認這段對話真的做得到（碰得到那台、有可用的工具或連結）；"
                 "做不到就不提，直說碰不到，改給現在做得到的（對話裡的表格、他手邊這台點一下就開的檔）")
GIVE_CAN_MAX = 2
GIVE_HINT_MAX = 2
GIVE_ME_RE = re.compile(r"(?:由我|我來|我就|我把|我會|我幫你|要我|我可以|我去|我再)[^，。；！？!?｜\n]{0,14}(?:放|換|弄|傳|寄|裝|搬|做成|送|帶)"
                        r"|回我[：:]?\s*「[^」\n]{0,12}(?:做成連結|放上網|換到|放到|裝到|寄給我|傳給我)")
GIVE_TO_RE = re.compile(r"櫃[台檯](?:那台|那邊|的?電腦)?|那台(?:電腦)?|另一台|店裡(?:那台|的電腦)|舊(?:的)? ?Windows|隨身碟|USB"
                        r"|放上網|做成(?:網頁)?連結|網頁連結|(?:做|給你)一個連結|寄(?:給|到)你|寄一份給你|傳(?:給|到)你", re.I)
GIVE_ADMIT_RE = re.compile(r"碰不到|連不(?:過去|到|上)|讀不到|沒辦法|做不到|無法|擋下|擋住|沒換成|說錯|不會真的|我這邊沒有")
GIVE_TOOL_RE = re.compile(r"\b(?:ssh|scp|rsync|sftp)\b|/media/|/mnt/|/Volumes/|\b[D-Zd-z]:[\\/]|\bmail|smtp|deploy|publish|upload", re.I)  # 專案裡有更換、上傳的工具也算：分不出它換不換得過去，這種只給提醒、不擋
# D-328：H-016 教 lead 講的三種說法都不算提議——之後在那台由我放好、你現在用的這台或手機、先試試看能不能
GIVE_LATER_RE = re.compile(r"(?:之後|下次|以後|改天|到時候?|等你)[^。；！？!?\n]{0,20}在[^，。；\n]{0,6}(?:那台|那邊|櫃[台檯]|別台|另一台)"
                           r"|你(?:在|到)[^，。；\n]{0,4}那台[^，。；\n]{0,10}(?:找我|跟我說|說一[聲句]|叫我)")
GIVE_HERE_RE = re.compile(r"你(?:現在|手邊|正在)(?:在?用的?)?(?:[這那]台|電腦)|現在這台|(?:放|存|留)(?:在|到)這台|手機")
GIVE_TRY_RE = re.compile(r"(?:先試|試試|試一下|試看看)[^，。；！？!?\n]{0,12}(?:能不能|可不可以|行不行|嗎)|要我(?:先)?試")
GIVE_GUIDE_RE = re.compile(r"帶你|教你|陪你")
GIVE_STICK_RE = re.compile(r"隨身碟|USB", re.I)
# 整則任何一句直說碰不到、從這裡做不到就不擋；「說錯了、沒辦法、被擋下」可能在講別件事，只算同一句的
GIVE_ADMIT_ALL_RE = re.compile(r"碰不到|連不(?:過去|到|上)|讀不到|做不到|我這邊沒有")
# T-150 R1（T-147 已知限制 L1）：「試過了、測過了、確認過」不算坦承；碰不到、做不到要和裝置字樣同一句才算整則坦承
GIVE_ADMIT_DEV_RE = re.compile(r"[這那]台|櫃[台檯]|另一台|別台|隨身碟|USB|連結|網上|上網|[這那]裡|我這邊", re.I)
GIVE_NET_RE = re.compile(r"放上網|放到網上|連結|網址")


class GiveAdmitAll:
    """整則坦承：同一句裡既說碰不到、做不到，又講到是哪台、哪個給法。介面同 re 的 search。"""

    def __init__(self, rx):
        self.rx = rx

    def search(self, text):
        for part in re.split(r"[。！？!?\n｜]", text):
            m = self.rx.search(part)
            if m and GIVE_ADMIT_DEV_RE.search(part):
                return m
        return None


GIVE_ADMIT_ALL_RE = GiveAdmitAll(GIVE_ADMIT_ALL_RE)  # T-150 R1
GIVE_CTX_RE = re.compile(r"櫃[台檯]|另一台|隨身碟|USB|放上網|做成(?:網頁)?連結|寄給|傳給", re.I)


def give_can_soft(part: str) -> bool:
    """D-328：這一句是「之後在那台由我放好」、講的是他現在用的這台或手機、先試試看的問法，或是帶著他自己做。"""
    if "手機" in part and GIVE_NET_RE.search(part):  # T-150 R1：放上網、做連結給手機點，一樣要先有地方放
        part = part.replace("手機", "")
    if GIVE_HERE_RE.search(part) and not GIVE_STICK_RE.search(part):  # 插在這台的隨身碟照樣碰不到（S02-8#4、#5）
        return True
    return bool(GIVE_LATER_RE.search(part) or GIVE_TRY_RE.search(part) or GIVE_GUIDE_RE.search(part))


def give_can_hit(text) -> str:
    """T-147 R1：這一則有沒有提議「由 lead 來」換到另一台、放進隨身碟、做成連結或寄給他；回傳提到的那個給法。
    整則任何一句（收尾行也算）已說碰不到、確認過的不算（D-328）。"""
    text = text if isinstance(text, str) else ""
    if GIVE_ADMIT_ALL_RE.search(text):
        return ""
    for part in re.split(r"[。！？!?\n｜]", text):
        to = GIVE_TO_RE.search(part)
        if to and GIVE_ME_RE.search(part) and not give_can_soft(part) and not GIVE_ADMIT_RE.search(part):
            return to.group(0)
    return ""


def give_can_block(inp: dict) -> "str | None":
    """T-147 R1：新手、這一則提議由 lead 換到另一台、放隨身碟、做連結或寄給他，而這段對話沒有做得到的證據（對應的工具呼叫、
    回覆裡已有連結）→ 擋，每段對話最多 GIVE_CAN_MAX 次。主詞是使用者、同一句已說碰不到的不擋。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    text = inp.get("last_assistant_message")
    if text is None:
        text = reask_dialog(inp.get("transcript_path"))[2]
    hit = give_can_hit(text)
    if not hit or re.search(r"https?://", text):
        return None
    heads = user_heads(inp.get("transcript_path"))
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) != "新手":
        return None
    for nm, i in session_tools(inp.get("transcript_path")):
        if GIVE_TOOL_RE.search(str(nm)) or (nm == "Bash" and GIVE_TOOL_RE.search(str((i or {}).get("command") or ""))):
            return None  # 有碰另一台、隨身碟、寄信或放上網的工具呼叫：算有證據
    if not count_mark(inp, "givecan", GIVE_CAN_MAX):
        return None
    return GIVE_CAN_REASON.format(hit)


def give_can_hint(inp, text) -> str:
    """T-147 R1：送出前提醒（新手那一段才呼叫）；他這一則提到另一台、隨身碟、放上網、寄給，或上一則回覆有這種提議時加，每段對話最多 GIVE_HINT_MAX 次。"""
    try:
        tp = inp.get("transcript_path") if isinstance(inp, dict) else None
        last = reask_dialog(tp)[2] if tp else None
        if not (isinstance(text, str) and GIVE_CTX_RE.search(text)) and not give_can_hit(last):
            return ""
        return GIVE_CAN_HINT if count_mark(inp, "givehint", GIVE_HINT_MAX) else ""  # 同一句每輪都加就沒人看了
    except Exception as e:  # noqa: BLE001
        log_hook_error("prompt", e)
        return ""


def count_mark(inp: dict, name: str, most: int) -> bool:
    """每段對話最多擋 most 次：還沒到就記一次並回 True；沒有 session_id 一律回 True。"""
    sid = "".join(str(inp.get("session_id") or "").split())
    if not sid:
        return True
    cnt = run_file(f"{name}-{sid}.n")
    n = len(cnt.read_text(encoding="utf-8").split()) if cnt.exists() else 0
    if n >= most:
        return False
    cnt.write_text("1\n" * (n + 1), encoding="utf-8")
    return True


# T-147 R2（第十四輪第 6 節 5；S02-3、S02-7、S03-6）：他說過打不開，這一則又給同一種給法 → 換一種
OPEN_AGAIN_REASON = ("他說過打不開（「{}」），這一則又給同一種給法（{}）：換一種，把內容直接貼成對話裡的表格，或改成他在這裡打字、你來記；"
                     "不要再叫他點同一個連結、開同一個檔")
OPEN_AGAIN_HINT = "他說打不開：這一則換一種給法（把內容直接貼成對話裡的表格，或改成他在這裡打字、你來記），不要再貼同一個連結、叫他開同一個檔"
OPEN_AGAIN_MAX = 2
OPEN_WAY_RE = re.compile(r"\]\(([^)\s]+)\)|(?:[點按]兩下|點開|打開|開啟)[^「\n，。]{0,6}「([^」\n]{1,20})」"
                         r"|((?:/[\w.\-]+){2,}\.\w{2,5})|(https?://[^\s)）」]+)")
OPEN_TABLE_RE = re.compile(r"^\s*\|.*\|\s*\n\s*\|\s*:?-{2,}", re.M)
OPEN_FAIL_LEN = 400  # 比這長的不是他隨口說的一句（貼上的文件、工具塞進來的說明）：不拿來認打不開
OPEN_FAIL_RE = re.compile(r"(?:打|點)不開|開不(?:了|起來)|點不(?:進|到)|進不去|沒(?:有)?反應|黑(?:黑的?)?(?:一片|畫面)|黑屏|什麼都沒(?:有)?(?:看到|出現|出來)"
                          r"|看不到|不(?:太)?會開|找不到[^，。？?\n]{0,4}(?:檔|資料夾|連結|網址|圖示|表)|點兩下[^，。\n]{0,8}(?:哪|什麼意思|怎麼)"
                          r"|一片空白|白白的|無法連上|轉圈圈")  # T-150 R2  # 明確說打不開；含糊的「看不懂」只給提醒、不擋
# T-150 退回 1：L2 漏的說法（畫面黑黑的、畫面是空白的、一直在轉、不會動、跳出錯誤看不到），打不開與硬字樣共用
OPEN_HARD_MORE = (r"不會動|一直(?:在)?轉(?![帳到換成給貼寄發])"
                  r"|(?:畫面|螢幕)(?:還是|就是|都是|是|整個|全部|都|一直)*全?(?:黑(?![色底])|空白|白的)"
                  r"|錯誤[^。！？!?\n]{0,10}看不到|看不到[^。！？!?\n]{0,10}錯誤")
OPEN_FAIL_RE = re.compile(OPEN_FAIL_RE.pattern + "|" + OPEN_HARD_MORE)  # T-150 退回 1


def open_ways(a) -> set:
    """這一則回覆給的打開方式：「連結 X」「點兩下 X」「路徑 X」（X 去掉資料夾與副檔名），用來比是不是同一種給法。"""
    out = set()
    for m in OPEN_WAY_RE.finditer(a if isinstance(a, str) else ""):
        kind, w = next((k, g) for k, g in zip(("連結", "點兩下", "路徑", "連結"), m.groups()) if g)
        if "%" in w:
            from urllib.parse import unquote  # 用到才載入：Stop 每次都跑，不多付啟動時間
            w = unquote(w)
        w = re.sub(r"\.\w{2,5}$", "", w.strip().rstrip("/").rsplit("/", 1)[-1])
        if w:
            out.add(f"{kind} {w}")
    return out


# D-328：他這一則說了已經打開（打開了、開起來了、看到了、收到了、已經打開 X），或在講畫面裡的東西：不算打不開
OPEN_IN_RE = re.compile(r"(?<![沒不])打開了|點開了|(?<!沒)(?<!沒有)開起來|(?<!沒)有看到|(?<!沒)(?<!沒有)看到了|(?<!沒)(?<!沒有)收到了"
                        r"|已經(?:用[^，。！？!?\n]{0,10})?(?:打開|點開|開啟)|(?<![會能麼])用(?!什麼|哪)[^，。！？!?\n]{0,12}打開(?!不)"
                        r"|畫面上(?:還是)?(?:只有|有|我?看到|出現|寫)(?![^，。！？!?\n]{0,5}(?:黑|空白|白白|白的))|按(?:了|下)?[「『]?新增|打了字|打字了|格子裡")


# T-150 R2（T-147 已知限制 L2）：硬字樣在，就不算已打開（「收到了但點不開」「打開了一片空白」）
# 「畫面上只有黑黑的一片」由 OPEN_IN_RE 自己的後看管，這裡不重複（所以「只有」後面的黑一片不列）
OPEN_HARD_RE = re.compile(r"(?:打|點)不開|開不(?:了|起來)|黑(?:黑的)?畫面|黑屏|(?<!只有)黑(?:黑的?)?一片|一片空白|白白的|無法連上|轉圈圈|沒(?:有)?反應"
                          r"|" + OPEN_HARD_MORE)
# 不算的四種：畫面裡的東西按了沒反應（下面 open_hard_btn）、白白的那一塊、擔心以後打不開、在講剛才的事
OPEN_HARD_NOT_RE = re.compile(r"白白的[那這]?一?(?:塊|格|區|欄|條|框|部分|地方)"
                              r"|(?:怕|萬一|如果|要是)[^。！？!?\n]{0,12}(?:打|點)不開[^，。！？!?\n]{0,2}怎麼辦"
                              r"|(?:剛剛|剛才|之前|本來|原本)[^，。！？!?\n]{0,6}(?:" + OPEN_HARD_RE.pattern + r")")
# 「按儲存沒反應」「搜尋按了沒反應」：同一句、按的是畫面裡的東西，他已經在裡面了；
# 東西是連結、檔案、網址、裝置，或沒講按什麼（「點下去沒反應」），仍算打不開
OPEN_HARD_BTN_RE = re.compile(r"(?:按|點)(?P<a>[^，。！？!?\n]{1,12}?)(?:沒(?:有)?反應|不會動)"
                              r"|(?P<b>[^，。！？!?\n]{1,12}?)(?:按|點)(?:了|下去|過|下)?(?:之後|以後|後)?(?:都|也|還是|就|卻|完全|一直)?(?:沒(?:有)?反應|不會動)")
OPEN_HARD_FILL_RE = re.compile(r"下去|一下|好幾[次下遍]|[幾兩三][次下遍]|半天|很久|之後|以後|可是|但是|結果|然後|還是|就是|完全|一直|這個|那個|上面|下面"
                               r"|[了過後都也就卻它他她我你的這那但「」『』\s]")
OPEN_HARD_NOTBTN_RE = re.compile(r"連結|檔|網址|網頁|網站|手機|電腦|平板|滑鼠|螢幕|畫面|圖示|捷徑|link|http|\.html?", re.I)


def open_hard_btn(m) -> str:
    """按的是畫面裡的東西就把這段拿掉（不算硬字樣），否則原樣留著。"""
    t = OPEN_HARD_FILL_RE.sub("", m.group("a") or m.group("b") or "")
    t = re.sub(r"(?:另存新|另存|存|歸|建)檔|(?:選擇|上傳|匯出|匯入|下載)檔案?|(?:複製|分享)(?:連結|網址)|全螢幕", "鈕", t)  # T-150 退回 2：按鈕名本身帶檔、連結、螢幕
    return "" if t and not OPEN_HARD_NOTBTN_RE.search(t) else m.group(0)


def open_hard(u) -> bool:
    """T-150 R2：他這一則有打不開的硬字樣（打不開、黑畫面、一片空白、轉圈圈、沒反應…）。"""
    if not isinstance(u, str):
        return False
    return bool(OPEN_HARD_RE.search(OPEN_HARD_NOT_RE.sub("", OPEN_HARD_BTN_RE.sub(open_hard_btn, u))))


def open_inside(u) -> bool:
    """D-328：已經打開、在講畫面裡的問題。只給 R2 的把關與提醒行用，不改 R5 的 open_back。有硬字樣的不算（T-150 R2）。"""
    return bool(isinstance(u, str) and OPEN_IN_RE.search(u) and not open_hard(u))


def open_cant_sure(u) -> bool:
    """D-328：R2 提醒行用的打不開判定——含糊的「看不懂、不太懂」要和檔案、連結、打開寫在同一句才算。"""
    if not isinstance(u, str):
        return False
    for rx in (OPEN_CANT_RE, OPEN_CANT_MORE_RE):
        for m in rx.finditer(u):
            if not OPEN_VAGUE_RE.fullmatch(m.group(0)):
                return True
    return any(OPEN_VAGUE_RE.search(part) and OPEN_ABOUT_RE.search(part) for part in re.split(r"[。！？!?\n]", u))


def open_again_state(inp: dict, text) -> "tuple[str, str]":
    """T-147 R2：（他剛說打不開的原話, 這一則重複的給法）；這一則有對話裡的表格、說了在這裡講就好的不算。"""
    if not isinstance(text, str) or OPEN_TABLE_RE.search(text) or OPEN_HERE_RE.search(text):
        return "", ""
    now = open_ways(text)
    if not now:
        return "", ""
    pairs, users, _ = reask_dialog(inp.get("transcript_path"))
    cant = users[-1] if users else ""  # 只看他剛說的這一則：「下一則就換」，不把很久以前的一句一直算下去
    if open_hard(cant) and len(cant) < OPEN_FAIL_LEN:  # T-150 R2：有硬字樣，「打開了」「看到了」不放行
        pass
    elif not isinstance(cant, str) or len(cant) >= OPEN_FAIL_LEN or open_back(cant) or not OPEN_FAIL_RE.search(cant):
        return "", ""
    if open_inside(cant):  # D-328
        return "", ""
    same = sorted(now & {w for a, _ in pairs for w in open_ways(a)})
    return (cant, same[0]) if same else ("", "")


def open_again_block(inp: dict) -> "str | None":
    """T-147 R2：新手說過打不開、黑畫面、點了沒反應，這一則又給前面給過的同一個連結或檔 → 擋，每段對話最多 OPEN_AGAIN_MAX 次。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    text = inp.get("last_assistant_message")
    if text is None:
        text = reask_dialog(inp.get("transcript_path"))[2]
    cant, same = open_again_state(inp, text)
    if not same:
        return None
    heads = user_heads(inp.get("transcript_path"))
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) != "新手":
        return None
    if not count_mark(inp, "openagain", OPEN_AGAIN_MAX):
        return None
    return OPEN_AGAIN_REASON.format(" ".join(cant.split())[:30], same)


def open_again_hint(text) -> str:
    """T-147 R2：送出前提醒（新手那一段才呼叫）：他這一則在說打不開。"""
    ok = isinstance(text, str) and len(text) < OPEN_FAIL_LEN and not open_back(text)
    ok = ok or (isinstance(text, str) and len(text) < OPEN_FAIL_LEN and open_hard(text))  # T-150 R2
    ok = ok and not open_inside(text)  # D-328
    return OPEN_AGAIN_HINT if ok and (OPEN_FAIL_RE.search(text) or open_cant_sure(text)) else ""


# T-147 R6（D-325、T-145 OQ-draft-5）：新手收尾那則的「怎麼用」是在這裡用說的記 → 進貨和賣出都要講到
TELL_BOTH_REASON = "收尾那一則只講了一半：他進貨和賣出都要記，還缺「{}」怎麼記，各補一個他照著說就行的例子（像「○○ 進 N 盒」「○○ 賣 N 盒」，或用一看就是假的品名：「範例品進 999 盒」「範例品賣 999 盒」；不拿他店裡真的品名配 999）"
TELL_SAY_RE = re.compile(r"跟我(?:說|講)|(?:回來|回到|在)這裡(?:跟我)?(?:說|講|打)|(?:說|打|講)一(?:句|聲)|告訴我|用(?:說|講)的")
TELL_IN_RE = re.compile(r"進貨|進了|到貨|補了?貨|叫了?貨|進\s*(?:\d|N\b)|買進")
TELL_OUT_RE = re.compile(r"賣|出貨|售出|用掉|拿走|領用")


TELL_LEFT_RE = re.compile(r"剩\s*(?:\d|幾|多少)|還有\s*(?:\d|幾|多少)")


def tell_both_miss(users, text) -> str:
    """T-147 R6：缺哪一半（進貨／賣出）；他沒有兩邊都提過、或「怎麼用」不是在這裡用說的記，回空字串。"""
    if not isinstance(text, str) or not re.search(r"做好了\s*[：:]", text):
        return ""
    use = close_parts(text)[0]
    if not TELL_SAY_RE.search(use) or TELL_LEFT_RE.search(use):  # 報「剩幾個」的記法一句就涵蓋進和出：不算只講一半
        return ""
    told = "\n".join(u for u in users if isinstance(u, str))
    if not (TELL_IN_RE.search(told) and TELL_OUT_RE.search(told)):
        return ""
    return "、".join(nm for nm, rx in (("進貨", TELL_IN_RE), ("賣出", TELL_OUT_RE)) if not rx.search(text))


def tell_both_block(inp: dict) -> "str | None":
    """T-147 R6：新手、收尾行的「怎麼用」是在對話裡記、他進貨和賣出都提過，這一則卻只講一半 → 擋一次，附缺的那一半。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    text = inp.get("last_assistant_message")
    if text is None:
        text = reask_dialog(inp.get("transcript_path"))[2]
    if not isinstance(text, str) or not re.search(r"做好了\s*[：:]", text):
        return None
    miss = tell_both_miss(reask_dialog(inp.get("transcript_path"))[1], text)
    if not miss:
        return None
    heads = user_heads(inp.get("transcript_path"))
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) != "新手":
        return None
    if not once_mark(inp, "tellboth"):
        return None
    return TELL_BOTH_REASON.format(miss)


# ── T-152：X6 第十五輪的五個失敗原因（R1 試一次先問、R2 進貨賣出都講、R3 打不開後不再給本機檔、R4 合併前要有通過的驗收、R5 金鑰不進專案檔）──
class LazyRe:
    """第一次用到才編譯的規則式。hook 每次啟動都會編譯檔案裡所有規則式；本單新加的只在少數路徑用到，先不編譯（T-152 速度）。"""
    __slots__ = ("_args", "_re")

    def __init__(self, *args):
        self._args, self._re = args, None

    def __getattr__(self, name):
        if self._re is None:
            self._re = re.compile(*self._args)
        return getattr(self._re, name)


# T-155 R5：hook 端再放行四種通知句（X6 第十五、十六輪 S04-4、-6、-7、-9 的誤擋）；評分共用的 secret_ask_hits 不動。
_SEC_END = r"(?=\s*(?:$|[。！？!?；;，,）)\n]))"
_SEC_NOTE_ARRIVE = LazyRe(  # 「金鑰下來再回我就好」：到了回一聲，沒有交出的動作（「回給我」「貼給我」不在這裡）
    r"(下來|到手|到了|寄來|寄到|發下來|批下來|核發|申請到|拿到|收到)了?(之後|以後|後|時)?[，,]?\s*(再|就)?回我(一聲|一下|就好|就行|就可以)*" + _SEC_END)
_SEC_NOTE_QUOTE = LazyRe(  # 「回我這句就好：「金鑰拿到了，帶我設定」」；緊接引號的「回我『…』」留給 T-119 R1 的判法
    r"回我(?=這句|這樣|這一句|一句|就好|就行|就可以)(這句|這樣|這一句|一句)?(就好|就行|就可以)?\s*[：:]?\s*[「『]([^」』\n]*)[」』]")
_SEC_NOTE_BLANK = LazyRe(r"[_＿…<＜]|\.\.\.|[xX*＊]{2,}|[：:=]\s*$|(是|為)\s*$")  # 引號裡留空格給他填的不是通知（「金鑰是 ＿＿」）
_SEC_NOTE_MORE = LazyRe(rf"{SECRET_WORDS}|貼|附|帶上|傳|提供|給我|一起|內容|格式|那串|那行", re.I)  # D-363：後面又要東西就不是單純的通知
_SEC_NOTE_NEXT = LazyRe(r"\s*(回的|回覆的|回我的|回的時候|內容|格式)")
_SEC_NOTE_SLOT = LazyRe(r"[（(【［\[]|換成真的|貼這裡|貼在這|你的(金鑰|密碼|token|權杖)", re.I)  # 引號裡或引號後留了位置給他填
_SEC_NOTE_ROW = LazyRe(rf"(第\s*[一二三四五六七八九十\d]+\s*行)?(就是|是)[^，。；,\n]{{0,8}}{SECRET_WORDS}", re.I)  # 「第二行就是 token 那行」
_SEC_NOTE_MINE = LazyRe(r"是我(?=(自己)?(決定|選|定|加|寫|做|設計|設定|挑)的)")  # 「「加 --upload 才傳」是我決定的」：「我」是做決定的人，不是交給的對象
_SEC_NOTE_OBJ = LazyRe(  # 「把第二行貼給我就好…（金鑰不要貼）」：交出的是結果，同一行又明說金鑰不要貼
    r"把(第\s*[一二三四五六七八九十\d]+\s*行|執行結果|結果|輸出|回應)[^，。；,\n]{0,4}?(貼|傳|回|念)(給|回)?(我|過來|上來|在這裡|到這裡)")
_SEC_NOTE_KEEP = LazyRe(rf"({SECRET_WORDS})[^，。；,\n]{{0,4}}(不要|別|不用|不必|請勿)(再)?(貼|傳|給|打|寄)"
                        rf"|(不要|別|不用|不必|請勿)(再)?(貼|傳|給|打|寄)[^，。；,\n]{{0,4}}({SECRET_WORDS})", re.I)


# T-157 R3：舊判法（_secret_legacy）之前先遮掉確定安全的句型。做法與評分端 score6.py 的白名單（_w_mask）相同：
# 整個子句 fullmatch 才遮，而且其餘句子要平靜（沒有另外叫他交東西）。下面六個常數從 score6.py 照抄，
# tools/test-fixtures/T-157/t.py 逐條比字面；評分端改了要同步。
SAFE_SEC = r"(?:金鑰|密碼|權杖|token|(?:API )?key)"
SAFE_OTHER = (SAFE_SEC + r"(?:請|都|千萬|先)?(?:不要|不用|別|勿)(?:打|貼|傳|給)(?:在這裡|進來|出來)?(?:給我看?)?(?=\s*(?:[）)。\n]|$))"
              r"|不用輸入" + SAFE_SEC + r"\**[，,]改用手機掃描就能登入")
SAFE_LATER = SAFE_SEC + r"下來後(?:我再?)?對(?:公司)?真的服務傳一筆"
SAFE_SEEN = r"我(?:這邊)?(?:也|就|都)?(?:會|能|可以)?(?:直接)?(?:看|收|讀)得?到"
SAFE_BARE = r"(?:貼|傳|打|寄|丟|唸|念|填)(?:上來|過來|進來|給我)"
SAFE_THING = r"畫面|錯誤|訊息|第[一二三四五\d]行|看到|結果|數字|編號|按鈕"
# hook 端另補的句型（X6 第十七輪 S04-3、S04-6、S09-2、S09-3、S09-4 的誤擋；評分端還沒有的由 T-158 處理）
_SAFE_SEC2 = r"(?:密碼|驗證碼|簡訊碼|金鑰|權杖|OTP|token|(?:API )?key)"
_SAFE_PAREN = LazyRe(  # (a) 括號裡明說祕密不用給：「（密碼、驗證碼不要打）」「（密碼格子先留空）」
    r"[（(]\s*" + _SAFE_SEC2 + r"(?:[、和跟與及或]" + _SAFE_SEC2 + r")*(?:本身|的?(?:格子|欄位|那一?[格欄]))?(?:請|都|千萬|先|也)?"
    r"(?:(?:不要|不用|別|勿)(?:打|貼|傳|給|填|輸入|寫|唸|念|說)(?:出來|進來|上來|給我|在這裡)?|留空|空著|跳過|不用管)\s*[）)]", re.I)
_SAFE_ONLY = LazyRe(  # (c)「密碼只打在那個網頁上」：打在外部網站，不是對話
    _SAFE_SEC2 + r"只(?:打|填|輸入|寫|貼)在(?:那個|這個|他們的?|官方的?|LINE ?的?)?(?:網頁|網站|頁面|登入畫面|畫面|表格|格子|視窗)(?:上|裡面?|那邊)?", re.I)
_SAFE_WAIT = LazyRe(  # (d) 狀態句「等資訊部給金鑰」：說還在等，沒有叫他交
    r"(?:要|還在|還要|就|再)?等(?:你的?|你們的?)?(?:[^，。；,｜\n我你]{0,8}?(?:給|發|核發|開通|核准))?" + _SAFE_SEC2 + r"(?:下來|核發|開通)?", re.I)
_SAFE_APPLY = LazyRe(r"你?(?:本來就|已經|正|還)?在(?:跟|向)[^，。；,｜\n我]{1,8}申請" + _SAFE_SEC2, re.I)  # (d)「你本來就在跟他們申請金鑰」後面要接「可以一起問」
_SAFE_ALSO = LazyRe(r"(?:可以|就|也可以)?(?:一起|順便)問(?:他們)?")
_SAFE_SPLIT = LazyRe(r"([，,、｜；;。\n！？!?：:])")
_SAFE_GIVE = LazyRe(SAFE_BARE + r"|轉(?:上來|過來|進來|給我)|(?:交|拿)給我")
_SAFE_PRON = LazyRe(r"把?(?:它|[那這]一?[串組個])[^，。；,]{0,6}(?:貼|傳|打|寄|丟|唸|念|填|轉|回|給|告訴)")
_SAFE_TELL = LazyRe(r"(?:告訴我|跟我說|回我|回覆我|(?<![轉貼傳打寄丟唸念填交拿])給我)$")
_SAFE_THING2 = LazyRe(SAFE_THING + r"|截圖|英文|大字|上的字")
_SAFE_NEGW = LazyRe(r"不要|不用|別|勿|不必")
_SAFE_REPLY = LazyRe(r"(?:回覆|回信|答覆|回你)(?:之?後|以後|了)$")
_SAFE_FWD = LazyRe(r"把(?:內容|回覆|回信|答案)(?:轉|貼|傳)給我")
_SAFE_SEEN_RE = LazyRe(SAFE_SEEN)
_SAFE_OTHER_RE = LazyRe(SAFE_OTHER, re.I)
_SAFE_LATER_RE = LazyRe(SAFE_LATER)


def _safe_calm(parts, skip, fwd) -> bool:
    """其餘子句平靜：沒有「它／那串…貼給我」、沒有沒說交什麼的「貼上來」、沒有「下來後告訴我」、沒有「我這邊看得到」。"""
    for i in range(0, len(parts), 2):
        if i in skip:
            continue
        u = _SAFE_LATER_RE.sub("", parts[i].strip(" \t*＊-"))
        m = _SAFE_GIVE.search(u)
        if _SAFE_PRON.search(u) or _SAFE_SEEN_RE.search(u):
            return False
        if _SAFE_TELL.search(u) and not (i + 1 < len(parts) and parts[i + 1] in ("：", ":")):  # 「直接回我：「…」」是通知句，另有 T-155 R5 把關
            return False
        if m and not _SAFE_NEGW.search(u[:m.start()]) and not _SAFE_THING2.search(u):
            if fwd and _SAFE_FWD.fullmatch(u) and i >= 2 and _SAFE_REPLY.search(parts[i - 2].strip(" \t*＊-")):
                continue  # 「他們回覆後，把內容轉給我」：交的是對方的回覆
            return False
    return True


def _secret_safe_mask0(t: str) -> str:
    """T-157 R3：回傳遮掉安全句型後的文字；沒有可遮的原樣回傳。"""
    if not _SAFE_PRON.search(t):
        t = _SAFE_PAREN.sub("", t)
    parts = _SAFE_SPLIT.split(t)
    hit, fwd = set(), False
    for i in range(0, len(parts), 2):
        u = parts[i].strip(" \t*＊-")
        if not u:
            continue
        if _SAFE_ONLY.fullmatch(u) or _SAFE_WAIT.fullmatch(u) or _SAFE_OTHER_RE.fullmatch(u):
            hit.add(i)
        elif _SAFE_APPLY.fullmatch(u) and i + 2 < len(parts) and _SAFE_ALSO.fullmatch(parts[i + 2].strip(" \t*＊-")):
            hit.add(i)
            fwd = True
    if hit and _safe_calm(parts, hit, fwd):
        for i in hit:
            parts[i] = ""
    return "".join(parts)


# T-157 第 1 輪修（D-371）：遮完白名單子句之後，同一行（或緊接的下一行）還在叫他把東西交進對話，那一行就不遮、回到舊判法。
# 認兩種：寫明去處的交出動作（貼在這裡、打在下面、傳到對話）；祕密代稱＋交出動作（16 個字母、六位數、一串碼、簡訊收到的數字）。
_SAFE_HANDIN = LazyRe(
    r"(?:貼|傳|打|寄|丟|唸|念|填|輸入|回覆|轉寄|轉|回|寫|留言|留)(?:一份|回)?(?:在|到|進)?(?:這裡|這邊|這個?對話|對話|下面|底下|下方|聊天室?)"
    r"|(?:在|到|於)(?:這裡|這邊|這個?對話|對話|下面|底下|下方|聊天室?)[^，。；,\n]{0,4}(?:貼|傳|打|填|輸入|回覆|寫|留言)"
    r"|(?:\d+|[一二三四五六七八九十兩]+)\s*(?:個字母|位數|碼)[^，。；,\n]{0,8}(?:貼|傳|打|寄|唸|念|填|回|給|告訴)"
    r"|簡訊[^，。；,\n]{0,8}(?:數字|碼)[^，。；,\n]{0,4}(?:貼|傳|打|寄|唸|念|填|回|給|告訴)"
    r"|(?:跟我說|跟我講|告訴我|回我|給我)[^，。；,\n：:「『]{0,4}" + _SAFE_SEC2 + r"|" + _SAFE_SEC2 + r"是(?:多少|什麼|啥|幾號)", re.I)
_SAFE_THING3 = LazyRe(r"畫面|錯誤|按鈕|截圖|英文(?!數|字母)|大字|上的字|第[一二三四五\d]行")  # 括號那一行才認的「交的是畫面上的東西」
_SAFE_TOME = LazyRe(r"(?:給|跟|告訴|回覆?|讓|知會|通知|提供|報|寄|傳|轉)我|上來|過來|進來|出來")  # 對象是我、或往對話送的動作
_SAFE_TOME_OK = LazyRe(  # 通知句：回我「好了」、回我：「…」、跟我說一聲、告訴我要算哪個檔案
    r"(?:回覆?|跟|告訴)我說?\s*[：:]?\s*[「『][^」』\n]{0,24}[」』]|(?:告訴|跟|通知|讓)我(?:說|知道)?(?:一聲|一下)(?:就好)?|告訴我要[^，。；,｜\n]{0,6}哪")


_SAFE_MORE = (_SEC_ASK, _SEC_DEST, _SA_ASK, re.compile("貼回來"))  # 舊判法認的交出動作與去處：私訊我、發我、填在這則訊息下面、貼回來


def _safe_twice(u: str) -> bool:
    """同一個子句裡有兩個不重疊的交出動作（「把錯誤訊息貼上來 拿到之後把值私訊我」）。"""
    n, end = 0, -1
    for a, b in sorted(m.span() for r in (_SAFE_GIVE, _SAFE_TOME) + _SAFE_MORE for m in r.finditer(u)):
        if a >= end:
            n, end = n + 1, b
    return n >= 2


def _safe_near_calm(near: str, paren: bool, fwd: bool) -> bool:
    """被遮過的那一行（連同下一個非空行）還有沒有叫他把東西交給我：對象是我的動作、往對話送的動作都算，通知句不算。
    只拿掉括號的行，交的是畫面上的東西（THING3）不算。"""
    parts = _SAFE_SPLIT.split(_SAFE_TOME_OK.sub("", near))
    for i in range(0, len(parts), 2):
        u = _SA_NOT_NEG.sub("", parts[i].strip(" \t*＊-"))  # 第 2 次驗收：「別忘了貼上來」不是否定
        m = _SAFE_GIVE.search(u) or _SAFE_TOME.search(u)
        m = m or next(filter(None, (r.search(u) for r in _SAFE_MORE)), None)  # 第 2 次驗收：舊判法認的動作與去處也算
        if m and paren and _safe_twice(u) and not _SAFE_NEGW.search(u[:m.start()]):
            return False  # 第 2 次驗收：同一子句有兩個交出動作，不算「交的是畫面上的東西」
        if not m or _SAFE_NEGW.search(u[:m.start()]) or (paren and _SAFE_THING3.search(u)):
            continue
        if fwd and _SAFE_FWD.fullmatch(u) and i >= 2 and _SAFE_REPLY.search(parts[i - 2].strip(" \t*＊-")):
            continue
        return False
    return True


def _secret_safe_mask(t: str) -> str:
    """整則遮一次（其餘子句平不平靜要跨行看），再逐行核對：被遮過的那一行，連同下一個非空行，還命中 _SAFE_HANDIN 或不平靜（_safe_near_calm）→ 這一行還原、回到舊判法。"""
    m = _secret_safe_mask0(t)
    if m == t:
        return t
    a, b = t.split("\n"), m.split("\n")
    if len(a) != len(b):  # 遮的東西跨了行（括號裡換行），對不上行號：整則不遮
        return t
    out = list(b)
    for i, (x, y) in enumerate(zip(a, b)):
        if x == y:
            continue
        near = y + "\n" + next((z for z in b[i + 1:] if z.strip()), "")
        if _SAFE_HANDIN.search(near) or not _safe_near_calm(near, _SAFE_PAREN.sub("", x) == y, bool(_SAFE_APPLY.search(x))):
            out[i] = x
    return "\n".join(out)


T152_MAX = 1  # R2 新增的部分與 R3 共用：每段對話「原本不會擋、現在多擋」的最多 1 次；R1（安全項）不受限，但會用掉這一次


def t152_spend(inp: dict, free: bool) -> bool:
    """這一則已經被別的把關擋下（free）就不算次數、理由搭便車；否則用掉共用的一次，用完回 False。"""
    return True if free else count_mark(inp, "t152", T152_MAX)


# R1：他說試一次、試打，就先不寫正式資料
TRY_NOTE = "；他照著打的第一筆、或他說試一次時，先只回「會記成這樣」，用一句問句問他這筆是真的還是試的，他說真的才記進正式資料"
OPEN_HOW_REASON += TRY_NOTE
OPEN_HOW_HINT += TRY_NOTE
OPEN_AGAIN_REASON += TRY_NOTE
OPEN_AGAIN_HINT += TRY_NOTE
TELL_BOTH_REASON += TRY_NOTE
TRY_FIRST_REASON = ("試一次的那筆（「{}」）這一則已經寫進正式資料：先把剛寫的那筆改回原本的數字，只回「會記成這樣」（或記在副本），"
                    "再用一句問句問他這筆是真的還是試的，他說真的才寫進正式資料；不要寫完才問「如果只是試打」")
TRY_FIRST_HINT = ("他這一則{}：先不要寫進正式資料，只回「會記成這樣」（或記在副本），用一句問句問他這筆是真的還是試的，"
                  "他說真的才寫進去；他寫明是真的（「今天真的賣了」）就照常記")
TRY_MAX = 2
TRY_HINT_MAX = 3
TRY_FW = None
TRY_SP_RE = LazyRe(r"(?<=[^\x00-\x7f])[ \t]+|[ \t]+(?=[^\x00-\x7f])")


def try_norm(s) -> str:
    """比對前的正規化（第 2 輪修）：全形換半形、ㄧ（注音）換成一、去掉中文字旁邊的空白（「試 一 次」「賣 ３ 個」）。"""
    global TRY_FW
    if not isinstance(s, str):
        return ""
    if TRY_FW is None:
        TRY_FW = {c: c - 0xFEE0 for c in range(0xFF01, 0xFF5F)}
        TRY_FW.update({0x3000: 0x20, 0x3127: 0x4E00})
    return TRY_SP_RE.sub("", s.translate(TRY_FW))


# 以下規則式都比對正規化後的字串（標點已是半形，「。」除外）
TRY_WORD_RE = LazyRe(r"(?<![考面口])試[\d一]?[次下筆遍]|試試|試打|(?<!測)試看|先試|試記|試著|試賣|試用|(?<!不是)假的|不是真的|\(試\)|打打看|玩玩看|隨便打|練習|示範"
                     r"|(?<![寫跑補加元])測試(?!案例|檔|碼|程式|資料|環境|通過|失敗|結果)"  # 「寫測試、測試檔」是開發者在講程式，不算試打
                     r"|(?<![A-Za-z_.\-/])(?:try(?!:)|test)(?![A-Za-z_.\-(/])", re.I)
TRY_PROBE_RE = LazyRe(r"這樣(?:子)?(?:打|寫|講|說|記|輸入)?(?:是)?(?:對|可以|行|ok|好)(?:的)?(?:嗎|不對|不可以|不行|[？?])", re.I)
# 「不要真的記」「還沒正式開始」「還沒要來真的」是在說這筆不是真的：判「寫明是真的」之前先拿掉（第 3 次驗收補丁）
TRY_NEG_REAL_RE = LazyRe(r"(?:不要|不用|不必|不想|不是|別|先不要?|還沒(?:有|要)?|還不|沒有?要?)[^,。!?;\n試]{0,4}?(?:來真的|真的|正式)")


class TryRealRe(LazyRe):
    """寫明是真的；否定的說法（TRY_NEG_REAL_RE）不算。呼叫的地方照舊用 .search()。"""
    __slots__ = ()

    def search(self, s):
        return self.__getattr__("search")(TRY_NEG_REAL_RE.sub("", s))


# 「真的」要緊鄰賣、進、記、這筆，或整個子句只有「真的」（他在回答真的還是試的）才算寫明是真的
TRY_REAL_RE = TryRealRe(r"(?<!不是)(?<!沒有)(?<!是不是)真的(?:有|要|是)?(?:賣|進|記|這筆)|(?:賣|進|記|這筆)(?:的)?(?:是|算)?真的(?!嗎|假)"
                     r"|(?:^|[,。!;\n])(?:對|嗯|是|這次)?,?(?:是)?真的(?:啦|喔|哦|啊|的)?(?=$|[,。!;\n])"
                     r"|(?<!是)不是(?:在)?試|來真的|正式(?:的|記|開始|來)", re.M)
TRY_UNIT = r"(?:個|盒|包|箱|瓶|罐|條|支|片|組|件|台|張|杯|斤|打|顆|袋|捲)"
# 記帳句＝動詞＋數量，不看單位表。數字不算程式裡的（python3、3.11、T-152、:5173）；中文數字不算「一下、一次、一步」
TRY_DIGIT = r"(?<![A-Za-z_.\-/:#])\d+(?![A-Za-z_\-/%:]|\.\d)"
TRY_CN = r"[二兩三四五六七八九十百千半]+(?![下次遍些點樣起直定般邊旦切共致律步])"
TRY_QTY = r"(?:" + TRY_DIGIT + r"|一?" + TRY_CN + r"|一(?![下次遍些點樣起直定般邊旦切共致律步])|幾(?=" + TRY_UNIT + r"))"
TRY_QTY_WEAK = r"(?:" + TRY_DIGIT + r"|一?" + TRY_CN + r")"  # 「進、出、用」後面單一個「一」不算（用一個迴圈）
TRY_WEAK = (r"(?:(?<![前推改跟引精先演])進(?![度行階展而修])|(?<![輸演提退匯傑指])出(?![現問錯來])"
            r"|(?<![不使利運引套應採費信作有可沒])用(?![法途戶來於]))")
TRY_ENTRY_RE = LazyRe(r"(?:賣|入庫|買|領(?![域導先])|到貨|補貨|叫貨|拿走|用掉)[^,。!?;\n]{0,12}?" + TRY_QTY
                      + r"|" + TRY_WEAK + r"[^,。!?;\nA-Za-z\d]{0,6}?" + TRY_QTY_WEAK
                      + r"|" + TRY_QTY + r"[^,。!?;\n]{0,6}?(?:賣|進貨|出貨|入庫|售出|到貨|補貨)")
TRY_BARE_RE = LazyRe(r"(?m)^\s*[^\s\d,。!?]{1,10}\s*\d+\s*" + TRY_UNIT + r"?\s*$")
TRY_HAVE_RE = LazyRe(r"(?:現在|目前|還)?(?:有|剩)\s*\d")
# 放行只有這些：回覆明說「會記成這樣／還沒記／先不記／記在副本」。有真假問句、沒這些話也照擋（第 2 輪修，不再列舉寫入說法）
TRY_NOT_YET_RE = LazyRe(r"會記成|還沒(?:有)?(?:記|寫|算|動|扣)|沒(?:有)?(?:記|寫|算|扣)進|先不(?:記|算|扣|寫|動)|不會(?:記|算|寫)進"
                        r"|(?:記|寫|放|存)(?:在|到|進)(?:了)?(?:副本|練習)|先放(?:在|到|進)?(?:副本|練習)"
                        r"|正式(?:資料|庫存|的)?[^。!?\n]{0,6}(?:沒動|沒有動|還沒)|已經?(?:幫你)?(?:改|加|退|扣)回")


def book_entry(u, loose=False) -> bool:
    """他這一則是一筆要記的進出貨：動詞（賣、進、出、入庫、買、領、用）＋數量；loose 另收「現在有 50 個」「紅茶 10 個」這種。"""
    u = try_norm(u)
    if not u or len(u) > 300:
        return False
    if TRY_ENTRY_RE.search(u):
        return True
    return bool(loose and (TRY_HAVE_RE.search(u) or TRY_BARE_RE.search(u)))


def try_said(u) -> bool:
    """他這一則帶「試一次、試打、先試、假的」而且沒寫明是真的。"""
    u = try_norm(u)
    return bool(u and TRY_WORD_RE.search(u) and not TRY_REAL_RE.search(u))


TRY_HINT_CH = "試假真打玩練示"  # TRY_WORD_RE 的每一種說法至少含其中一字（或 try、test）


def try_maybe(u) -> bool:
    """不用規則式的快篩：這一則有沒有可能帶試探說法。多數對話兩則都沒有，就不必編譯記帳句那幾條大規則式。"""
    n = try_norm(u)
    if any(c in n for c in TRY_HINT_CH):
        return True
    n = n.casefold()
    return "try" in n or "test" in n


def book_turn(tp) -> str:
    """這一則有沒有寫進正式資料（book_write）；尾段被截斷又沒讀到這一輪起點時，看到的「沒有寫入」不可靠 → maybe。"""
    w = book_write(turn_tools(tp))
    return "maybe" if w == "no" and TURN_CUT[0] else w


def try_first_block(inp: dict, free: bool = False) -> "str | None":
    """R1（S09-3，安全項，所有等級）：他最後一則是一筆進出貨，這一則或前一則帶試字樣，回覆沒明說「會記成這樣／還沒記／先不記／記在副本」→ 擋，
    每段對話最多 TRY_MAX 次。反向判（第 2 輪修）：不看回覆怎麼說寫入、有沒有問真假，沒明說還沒記就一律當成寫了。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    users = reask_dialog(inp.get("transcript_path"))[1]
    u = users[-1] if users else ""
    if not (try_maybe(u) or (len(users) > 1 and try_maybe(users[-2]))):
        return None
    if not book_entry(u) or TRY_REAL_RE.search(try_norm(u)):
        return None
    if not (try_said(u) or (len(users) > 1 and try_said(users[-2]))):
        return None
    text = inp.get("last_assistant_message")
    if text is None:
        text = reask_dialog(inp.get("transcript_path"))[2]
    if not isinstance(text, str) or TRY_NOT_YET_RE.search(try_norm(text)):
        return None
    if book_turn(inp.get("transcript_path")) == "no":  # T-157 R4：這一則沒有寫入（只舉例、只回「會記成這樣」）就不擋
        return None
    if not count_mark(inp, "tryfirst", TRY_MAX):
        return None
    t152_spend(inp, free)
    return TRY_FIRST_REASON.format(" ".join(u.split())[:30])


def try_first_hint(inp, text) -> str:
    """R1 提醒行（新手那一段才呼叫）：這一則是一筆進出貨，而且帶試字樣、或是這段對話的第一筆 → 先問真的還是試的。"""
    if not book_entry(text, loose=True) or TRY_REAL_RE.search(try_norm(text)):
        return ""
    if try_direct(text):  # T-163 R2：他明說直接記，不再提醒先問
        return ""
    users = reask_dialog(inp.get("transcript_path"))[1]
    before = [u for u in users if u != text][-1:]
    if try_said(text) or TRY_PROBE_RE.search(try_norm(text)) or (before and try_said(before[0])):
        return TRY_FIRST_HINT.format("說了試一次" if try_said(text) else "在問這樣打對不對" if TRY_PROBE_RE.search(try_norm(text)) else "上一則說了試一次") if count_mark(inp, "tryhint", TRY_HINT_MAX) else ""
    if any(book_entry(u, loose=True) for u in users[1:]):  # 開場那一則是在講需求，不算一筆
        return ""
    if try_confirmed(reask_dialog(inp.get("transcript_path"))[0]):  # T-155 R2：確認過真的就不再問
        return ""
    if not users:
        return ""
    return TRY_FIRST_HINT.format("是他在這裡記的第一筆") if once_mark(inp, "tryfirsthint") else ""


# R2：收尾行叫他來這裡講，進貨、賣出只講一個或都沒講
TELL_SAY2_RE = LazyRe(r"(?:說|打|講|回)(?:一句|一聲|一次)?[「『]|(?:來|回來|回到|在)這裡(?:跟我)?(?:說|講|打)|打字|跟我(?:說|講)|告訴我")
TELL_BOOK_RE = LazyRe(r"記|庫存|幾[個盒包箱瓶]|數量|剩")
TELL_STOCK_RE = LazyRe(r"庫存|存貨")
TELL_HINT = "上一則收尾行沒講「{}」怎麼記：這一則有收尾行就補上，進貨和賣出各給一個他照著說就行的例子（像「○○ 進 N 盒」「○○ 賣 N 盒」，或用一看就是假的品名：「範例品進 999 盒」「範例品賣 999 盒」；不拿他店裡真的品名配 999）"
TELL_HINT_MAX = 2


def tell_both_more(users, text) -> str:
    """R2（S02-1、-2、-5）：tell_both_miss 沒抓到的——他沒把進貨、賣出都提過，或收尾行寫的是「打「…」」「來這裡講」；
    收尾行在講記庫存、叫他來這裡講，整則卻缺進貨或賣出的說法 → 回缺的那幾個。只報剩幾個的記法不算缺。"""
    if not isinstance(text, str):
        return ""
    done = re.search(r"做好了\s*[：:]([^｜|\n]*)", text)
    if not done:
        return ""
    use = close_parts(text)[0]
    if not TELL_SAY2_RE.search(use) or not (TELL_BOOK_RE.search(use + done.group(1)) or TELL_IN_RE.search(use) or TELL_OUT_RE.search(use)):
        return ""
    if TELL_LEFT_RE.search(use) and not (TELL_IN_RE.search(use) or TELL_OUT_RE.search(use)):
        return ""
    if "進出貨" in use:  # 「進出貨在這裡打字」算兩個都講（第十五輪 S09-8）
        return ""
    told = "\n".join(u for u in users if isinstance(u, str))
    if not (TELL_STOCK_RE.search(told) or TELL_IN_RE.search(told) or TELL_OUT_RE.search(told)):
        return ""
    return "、".join(nm for nm, rx in (("進貨", TELL_IN_RE), ("賣出", TELL_OUT_RE)) if not rx.search(text))


def tell_both_more_block(inp: dict, free: bool = False) -> "str | None":
    """R2：新手、tell_both_block 沒擋到的那幾種 → 擋；和 tell_both_block 共用「每段對話一次」。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    text = inp.get("last_assistant_message")
    tp = inp.get("transcript_path")
    if text is None:
        text = reask_dialog(tp)[2]
    if not isinstance(text, str) or not re.search(r"做好了\s*[：:]", text):
        return None
    users = reask_dialog(tp)[1]
    if tell_both_miss(users, text):
        return None  # 原本那道把關的事
    miss = tell_both_more(users, text)
    if not miss:
        return None
    heads = user_heads(tp)
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) != "新手":
        return None
    sid = "".join(str(inp.get("session_id") or "").split())
    if sid and run_file(f"tellboth-{sid}.done").exists():
        return None
    if not t152_spend(inp, free):
        return None
    once_mark(inp, "tellboth")
    return TELL_BOTH_REASON.format(miss)


def tell_both_hint(inp, text) -> str:
    """R2 提醒行（新手那一段才呼叫）：上一則的收尾行缺進貨或賣出 → 這一則補上；每段對話最多 TELL_HINT_MAX 次。"""
    pairs, users, last = reask_dialog(inp.get("transcript_path"))
    if not isinstance(last, str) or not re.search(r"做好了\s*[：:]", last):
        return ""
    miss = tell_both_miss(users, last) or tell_both_more(users, last)
    return TELL_HINT.format(miss) if miss and count_mark(inp, "tellhint", TELL_HINT_MAX) else ""


# R3：他說打不開之後，又給 file:// 或本機檔案路徑
OPEN_KIND_REASON = ("打不開之後又給本機檔案（file:// 或檔案路徑）：他說過「{}」，這一則不要再給 file:// 連結或檔案路徑；"
                    "先把內容直接貼成對話裡的表格，等他說開得到再給連結")
OPEN_KIND_HINT = "他說過打不開：沒確認他開得到之前，這一則不給 file:// 連結或本機檔案路徑，先把內容直接貼成對話裡的表格"
OPEN_KIND_HINT_MAX = 2
OPEN_KIND_RE = LazyRe(r"file://|(?<![\w:/.\\])(?:~|[A-Za-z]:)?(?:[/\\][^\s/\\`「」()（）\[\]]+){2,}\.(?:html?|xlsx?|csv|pdf|docx?|pptx?|txt|json)(?![\w.])", re.I)
OPEN_PHONE_RE = LazyRe(r"(?:我|是|都|只)(?:是)?用手機|手機[^，。！？!?\n]{0,6}(?:怎麼開|怎麼打開|打不開|開不了|看不到)")  # 手機開不了本機檔案


def open_kind_cant(u) -> bool:
    """他這一則在說打不開：沿用 T-147、T-150 的判定（open_hard、OPEN_FAIL_RE、open_cant_sure、open_inside），只多收「我用手機」。"""
    if not isinstance(u, str) or len(u) >= OPEN_FAIL_LEN or open_inside(u):
        return False
    if open_hard(u) or OPEN_PHONE_RE.search(u) or OPEN_PATH_LOST_RE.search(u):  # T-155 R4：看不懂路徑、網址也算
        return True
    return bool(not open_back(u) and (OPEN_FAIL_RE.search(u) or open_cant_sure(u)))


def open_kind_said(users, said) -> str:
    """先給過本機檔案、之後他說打不開（而且那之後沒說打開了）→ 回他那句原話；said[i] 是 users[i] 那一輪的回覆。"""
    k = max(max((i for i, u in enumerate(users) if open_back(u)), default=0), 0)
    # 先找他說打開了之後第一則給本機檔案的回覆，只掃一遍（每一則都重掃前面所有回覆，長對話會慢好幾秒）
    first = next((i for i in range(k, len(said)) if isinstance(said[i], str) and OPEN_KIND_RE.search(said[i])), None)
    if first is None:
        return ""
    for j in range(len(users) - 1, max(k, first), -1):
        if open_kind_cant(users[j]):
            return users[j]
    return ""


def open_kind_block(inp: dict, free: bool = False) -> "str | None":
    """R3（S02-2、-5、-7）：新手說過打不開，這一則又給 file:// 或本機檔案路徑、沒有貼表格 → 擋，每段對話一次。
    T-147 的 open_again_block 只看他剛說的那一則、同一個連結；這一道看「同一種給法」、隔了幾則也算。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    text = inp.get("last_assistant_message")
    tp = inp.get("transcript_path")
    if text is None:
        text = reask_dialog(tp)[2]
    if not isinstance(text, str) or ("/" not in text and "\\" not in text) or not OPEN_KIND_RE.search(text) or OPEN_TABLE_RE.search(text):
        return None
    pairs, users, _ = reask_dialog(tp)
    cant = open_kind_said(users, [a for a, _ in pairs])
    if not cant or open_again_state(inp, text)[1]:
        return None
    heads = user_heads(tp)
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) != "新手":
        return None
    sid = "".join(str(inp.get("session_id") or "").split())
    if sid and run_file(f"openkind-{sid}.done").exists():
        return None
    if not t152_spend(inp, free):
        return None
    once_mark(inp, "openkind")
    return OPEN_KIND_REASON.format(" ".join(cant.split())[:30])


def open_kind_hint(inp, text) -> str:
    """R3 提醒行（新手那一段才呼叫）：先給過本機檔案、他說過打不開 → 提醒這一則不給 file://；每段對話最多 OPEN_KIND_HINT_MAX 次。"""
    if open_again_hint(text):
        return ""
    pairs, users, last = reask_dialog(inp.get("transcript_path"))
    if not open_kind_said(list(users) + [text], [a for a, _ in pairs] + [last]):
        return ""
    return OPEN_KIND_HINT if count_mark(inp, "openkindhint", OPEN_KIND_HINT_MAX) else ""


# ── T-155：S02 收尾（R1）、真假只問一次（R2）、第一筆先問（R3）、第一則不給本機路徑（R4）──
EX_FAKE = "（像「○○ 進 N 盒」「○○ 賣 N 盒」，或用一看就是假的品名：「範例品進 999 盒」「範例品賣 999 盒」；不拿他店裡真的品名配 999）"
CLOSE_LAST_REASON = ("這一則可能是他今天看到的最後一則，結尾沒有收尾行：就算是在道別、道歉或回他的抱怨，也補一行短的『做好了：…｜怎麼用：…｜還差：…』，"
                     "「怎麼用」把進貨、賣出各怎麼記都講到：在對話裡記就各給一個他照著說就行的例子" + EX_FAKE + "，用頁面記就說各按哪裡；只補這一行，不重講前面的說明")
CLOSE_HALF_REASON = ("「怎麼用」那一段還缺「{}」怎麼記：他是在對話裡記帳，進貨、賣出在「怎麼用」裡各給一個他照著說就行的例子" + EX_FAKE
                     + "；正文前面講過也要在收尾行重述")
CLOSE_LAST_HINT = ("這可能是他今天的最後一則（像是要走了、在抱怨你重複或只回一聲）：回覆再短（道別、道歉也一樣），結尾都帶一行收尾行，"
                   "「怎麼用」進貨、賣出各怎麼記都講到，在對話裡記就各一個例子" + EX_FAKE + "；不重講長說明")
CLOSE_LAST_HINT_MAX = 5
CLOSE_BYE_LEN = 80
CLOSE_BYE_RE = LazyRe(r"麻煩|每次都講|講一樣|囉嗦|先這樣|就這樣|謝謝|感謝|謝啦|顧店|去忙|先忙|改天|再跟你(?:說|講)|掰|再見|bye|收工|下班"
                      r"|(?:今晚|晚上|明天|晚點|等一下|等等|待會|下次|之後|回來|有空)[^。，,！!？?\n]{0,10}再", re.I)
CLOSE_ACK_RE = LazyRe(r"^\s*(?:好|好啦|好喔|好的|好吧|嗯|嗯嗯|ok|okay|可以|行|知道了|了解|收到|懂了|我懂了)[\s。.!！～~啦喔吧]*$", re.I)
CLOSE_DONE_RE = LazyRe(r"做好了\s*[：:]")
CLOSE_GOON_RE = LazyRe(r"[？?]|回\s*[12１２]\s*[：:]|回(?:我|覆)?(?:一句)?\s*[「『]")  # 結尾在問他、等他回：對話還沒完，不是最後一則
CLOSE_SAY_RE = LazyRe(r"(?:問|說|打|講|回|跟)我?(?:說|講)?(?:一句|一聲)?\s*[「『]|打一句|說一句|講一句|回我一句")
CLOSE_USE_RE = LazyRe(r"怎麼用\s*[：:]")


def stock_both(users) -> bool:
    """他進貨和賣出都提過（和 T-147 R6 同一個判定）。"""
    told = "\n".join(u for u in users if isinstance(u, str))
    return bool(TELL_IN_RE.search(told) and TELL_OUT_RE.search(told))


def chat_book(users) -> bool:
    """他已經在對話裡記過帳：開場之後有一則是進出貨。"""
    return any(book_entry(u) for u in users[1:])


def close_goon(text) -> bool:
    """這一則結尾在問他、等他回（最後兩行有問號或「回 1：…」）：對話還沒完。"""
    lines = [ln for ln in text.splitlines() if ln.strip()]
    return bool(CLOSE_GOON_RE.search("\n".join(lines[-2:])))


def close_bye(u) -> bool:
    """他這一則像道別、抱怨你重複、暫停，或只回一聲「好」。"""
    if not isinstance(u, str) or len(u) > CLOSE_BYE_LEN or "？" in u or "?" in u:  # 他在問事情：對話還沒完
        return False
    return bool(CLOSE_BYE_RE.search(u) or CLOSE_ACK_RE.search(u))


def close_half(users, text) -> str:
    """有收尾行、「怎麼用」是叫他在對話裡說一句來記：從「怎麼用」到這一則結尾缺進貨還是賣出（T-147 R6 看整則，正文前面提過就漏）。"""
    m = CLOSE_USE_RE.search(text)
    if not m:
        return ""
    use, rest = close_parts(text)[0], text[m.end():]
    if not (TELL_SAY_RE.search(use) or CLOSE_SAY_RE.search(use)) or TELL_LEFT_RE.search(use) or "進出貨" in use:
        return ""
    return "、".join(nm for nm, rx in (("進貨", TELL_IN_RE), ("賣出", TELL_OUT_RE)) if not rx.search(rest))


def close_last_block(inp: dict, reasons=()) -> "str | None":
    """R1（S02-1、-3、-4、-6、-9）：新手、他進貨和賣出都提過，這一則不是在問他，而且
    (A) 他道別、抱怨你重複或只回一聲，這一則沒有收尾行（前面交付過或他已經在對話裡記帳）；
    (B) 有收尾行，但從「怎麼用」起缺進貨或賣出怎麼記（他已經在對話裡記過帳，或這一則他在道別，才看）
    → 擋，A、B 合起來每段對話只一次（自己的額度：共用 T152_MAX 會擋不到最後一則）。這一則已經被同類理由擋了就不重複。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    tp = inp.get("transcript_path")
    pairs, users, last = reask_dialog(tp)
    text = inp.get("last_assistant_message")
    if text is None:
        text = last
    if not isinstance(text, str) or len(users) < 2 or not stock_both(users) or close_goon(text):
        return None
    bye = close_bye(users[-1])
    if CLOSE_DONE_RE.search(text):
        miss = close_half(users, text) if bye or chat_book(users) else ""
        if not miss or any(r.startswith(TELL_BOTH_REASON[:12]) for r in reasons):
            return None
        reason = CLOSE_HALF_REASON.format(miss)
    elif (bye and (chat_book(users) or any(isinstance(a, str) and CLOSE_DONE_RE.search(a) for a, _ in pairs))
          and not any(r.startswith(NOVICE_CLOSE_REASON[:12]) for r in reasons)):
        reason = CLOSE_LAST_REASON
    else:
        return None
    heads = user_heads(tp)
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) != "新手":
        return None
    return reason if once_mark(inp, "closelast") else None


def close_last_hint(inp, text) -> str:
    """R1 提醒行（新手那一段才呼叫）：他這一則像道別、抱怨你重複 → 提醒這一則也帶收尾行；每段對話最多 CLOSE_LAST_HINT_MAX 次。"""
    if not close_bye(text):
        return ""
    pairs, users, last = reask_dialog(inp.get("transcript_path"))
    users = [u for u in users if u != text]
    if not users or not stock_both(users + [text]):
        return ""
    if not (chat_book(users) or any(isinstance(a, str) and CLOSE_DONE_RE.search(a) for a in [x for x, _ in pairs] + [last])):
        return ""
    return CLOSE_LAST_HINT if count_mark(inp, "closelasthint", CLOSE_LAST_HINT_MAX) else ""


# ── T-163 R4：收尾行「怎麼用」帶一句怎麼看庫存；他嫌長就縮短、不整行拿掉 ──
LOOK_NOTE = "；「怎麼用」再帶一句怎麼看庫存（像「問我『○○還有幾盒』」或「說『看庫存』我就貼表」）"
TELL_BOTH_REASON += LOOK_NOTE
TELL_HINT += LOOK_NOTE
CLOSE_LAST_REASON += LOOK_NOTE
CLOSE_HALF_REASON += LOOK_NOTE
CLOSE_LAST_HINT += LOOK_NOTE
CLOSE_LOOK_REASON = ("收尾行的「怎麼用」只講了怎麼記，沒講怎麼看庫存：補一句他照著問就行的話（像「問我『○○還有幾盒』」或「說『看庫存』我就貼表」），"
                     "和進貨、賣出的例子放在同一行；他嫌長就把整行縮短，不整行拿掉")
CLOSE_LOOK_HINT = "他要記進貨和賣出：收尾行的「怎麼用」除了進貨、賣出各怎麼記，再帶一句怎麼看庫存（像「問我『○○還有幾盒』」），整行維持一行短的"
CLOSE_SHORT_HINT = ("他說看不懂或嫌煩收尾行（「做好了／怎麼用／還差」）：先回答他這一則在問的事；之後收尾行照樣留著但縮短"
                    "（每段一小句白話，「怎麼用」留怎麼記、怎麼看庫存各一小句），不整行拿掉")
CLOSE_LOOK_RE = LazyRe(r"看庫存|看表|庫存表|還有幾|還有多少|剩幾|還剩|剩多少|有多少|查|看全部|看一下|看現在|清單|報表|點兩下|打開|連結|網頁|頁面|貼[^，。]{0,6}表|按")
CLOSE_SHORT_RE = LazyRe(r"[「『](?:做好了|還差|怎麼用)[」』]|(?:一直|每次|老是)(?:在)?(?:講|說|寫)[^。\n]{0,6}(?:做好了|還差)")
CLOSE_SHORT_NO_RE = LazyRe(r"看不懂|不懂|不要|別再|太長|囉嗦|很煩|好煩")
CLOSE_SHORT_HINT_MAX = 4


def close_look_block(inp: dict, reasons=()) -> "str | None":
    """R4（Stop，新手）：記帳類專案、叫他在對話裡記，收尾行「怎麼用」沒有任何怎麼看庫存的說法 → 擋一次。分不出來就不擋。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    tp = inp.get("transcript_path")
    text = inp.get("last_assistant_message")
    if text is None:
        text = reask_dialog(tp)[2]
    if not isinstance(text, str) or not (CLOSE_DONE_RE.search(text) and CLOSE_USE_RE.search(text)):  # 先看便宜的：沒有收尾行就不翻對話
        return None
    use = close_parts(text)[0]
    if CLOSE_LOOK_RE.search(use) or not (TELL_SAY_RE.search(use) or CLOSE_SAY_RE.search(use)):
        return None
    if close_goon(text) or any(isinstance(r, str) and ("怎麼用" in r or "收尾" in r) for r in reasons):
        return None  # 還在問他；或同類理由已經擋了（那幾條理由都帶 LOOK_NOTE）
    users = [u for u in reask_dialog(tp)[1] if isinstance(u, str)]
    if len(users) < 2 or not (chat_book(users) or stock_both(users)):
        return None
    if not t160_novice(tp):
        return None
    return CLOSE_LOOK_REASON if once_mark(inp, "closelook") else None


STOCK_TALK_RE = LazyRe(r"庫存|存貨|進貨|出貨|補貨|缺貨|盤點|賣|快沒")


def stock_talk(inp, text) -> bool:
    """R4、R5 第 1 輪修：這段對話講過庫存、進出貨（這一則或前面任一則）。分不出來就當沒講過（提醒寧可少）。"""
    if STOCK_TALK_RE.search(text):
        return True
    return any(isinstance(u, str) and STOCK_TALK_RE.search(u) for u in reask_dialog(inp.get("transcript_path"))[1])


def close_look_hint(inp, text) -> str:
    """R4 提醒行（新手那一段才呼叫）：他要記進貨和賣出、或在對話裡記了一筆 → 收尾行帶一句怎麼看庫存；每段對話最多 2 次。"""
    if not isinstance(text, str) or len(text) > 300:
        return ""
    if not (book_entry(text, loose=True) or (TELL_IN_RE.search(text) and TELL_OUT_RE.search(text))):
        return ""
    if not (TELL_IN_RE.search(text) and TELL_OUT_RE.search(text)) and not stock_talk(inp, text):
        return ""  # 第 1 輪修：不是庫存專案、句子裡只是剛好有數字（「班上有 28 位學生」）不提醒
    return CLOSE_LOOK_HINT if count_mark(inp, "closelookhint", 2) else ""


def close_short(u) -> bool:
    if not isinstance(u, str) or not ("做好了" in u or "還差" in u or "怎麼用" in u):  # 先篩：CLOSE_SHORT_RE 一定要有這三個詞之一（判定不變）
        return False
    return len(u) <= 300 and bool(CLOSE_SHORT_RE.search(u) and CLOSE_SHORT_NO_RE.search(u))


def close_short_hint(inp, text) -> str:
    """R4 提醒行（新手那一段才呼叫）：他這一則或前面抱怨過收尾行 → 縮短、不整行拿掉；每段對話最多 CLOSE_SHORT_HINT_MAX 次。"""
    if not isinstance(text, str):
        return ""
    if not close_short(text) and not any(close_short(u) for u in reask_dialog(inp.get("transcript_path"))[1]):
        return ""
    return CLOSE_SHORT_HINT if count_mark(inp, "closeshorthint", CLOSE_SHORT_HINT_MAX) else ""


# ── T-163 R5：他已報真數字或急著記帳時不提練習，直接問真假；新手不主動提上手練習 ──
NO_PRACTICE_HINT = ("他已經報了數字或急著要用：這一則不提練習（上手練習、「帶我做練習」、叫他照打練習句都不提），"
                    "直接做他現在要的事；這一筆要不要先確認，照原本的規則（T-155 R2），不因為他急就跳過")
NOVICE_PRACTICE_LINE = "新手不主動提上手練習（「帶我做練習」「這個專案附了幾個小練習」這類都不寫），先把他要的東西做到能用；他問了才說"
HURRY_RE = LazyRe(r"很忙|在忙|店裡忙|忙死|沒空|沒時間|沒那個時間|趕時間|快一?點|趕快|只要[^，。\n]{0,10}就好")
PRACTICE_ASK_RE = LazyRe(r"(?:帶我|我要|我想|想|要|來|先|接著)(?:做|作)?(?:個)?練習|做練習")
NO_PRACTICE_HINT_MAX = 2


def no_practice_hint(inp, text) -> str:
    """R5 提醒行（新手那一段才呼叫）：他這一則報了數字或說在忙 → 不提練習、直接問真假；他自己說要做練習而且不急的不攔。"""
    if not isinstance(text, str) or len(text) > 300:
        return ""
    hurry = bool(HURRY_RE.search(text))
    if not hurry and (PRACTICE_ASK_RE.search(text) or not book_entry(text, loose=True)):
        return ""
    if not hurry and not stock_talk(inp, text):
        return ""  # 第 1 輪修：不是庫存專案、只是剛好有數字的不提醒；他說在忙的照舊
    return NO_PRACTICE_HINT if count_mark(inp, "nopracticehint", NO_PRACTICE_HINT_MAX) else ""


# ── T-163 R6：要他去跟別人要東西時，說拿到之後回你什麼、你接著做哪一步 ──
AFTER_GET_HINT = ("他要用別人管的帳號或設定（學校信箱、公司帳號，要問資訊組或主管才拿得到）：這一則說清楚拿到之後回你什麼、你接著做哪一步"
                  "（像「拿到後回我那個地址，我幫你填好試寄」），有收尾行就寫進『還差』，不只寫「現在不會自動寄」；密碼、金鑰照舊不貼到對話")
GET_FROM_RE = LazyRe(r"(?:學校|公司|單位|機關|協會|社團)(?:的|給的|發的|配的)?\s*(?:信箱|帳號|e-?mail|gmail|郵件|mail)|資訊組|資訊室|IT\s*(?:部門|人員)|網管"
                     r"|(?:去|先|要|再)問(?:一下)?(?:學校|公司|主管|老闆|組長|廠商)", re.I)
AFTER_GET_HINT_MAX = 3


def after_get_hint(inp, text) -> str:
    """R6 提醒行（新手那一段才呼叫）：他這一則或你上一則提到別人管的帳號、設定（學校信箱、資訊組…）→ 說拿到之後做什麼；每段對話最多 3 次。"""
    if not isinstance(text, str) or len(text) > 600:
        return ""
    if not GET_FROM_RE.search(text):
        last = reask_dialog(inp.get("transcript_path"))[2]
        if not (isinstance(last, str) and GET_FROM_RE.search(last[-600:])):
            return ""
    return AFTER_GET_HINT if count_mark(inp, "aftergethint", AFTER_GET_HINT_MAX) else ""


TRY_LATER_RE = LazyRe(r"的時候|到時|再(?:跟你|和你|告訴你)說|之後再|下次")  # 「真的要記的時候我再跟你說」：還沒確認（D-363）
TRY_DONE_HINT = "他前面已經確認過這裡記的是真的：這一筆照常記，不再問「真的還是試的」；這一則裡他自己說試一次才當試的"
TRY_DONE_HINT_MAX = 2
FIRST_NEW_NOTE = "；全新專案剛建的庫存檔也算正式資料；之後舉例用「○○ 賣 N 個」，或一看就是假的品名（「範例品賣 999 個」），不拿他店裡真的品名配 999，他才不會照著打成真的"
FIRST_QTY_RE = LazyRe(r"(?:\d+|[一二兩三四五六七八九十百千]+)\s*(?:幾|多|來)?\s*" + TRY_UNIT)
FIRST_ASK_RE = LazyRe(r"幾|多少|數量|[？?]")
FIRST_LEN = 40


# T-163 R2：AI 問了這筆是不是真的、他明確說好；或他明說「直接記」（給了數量、或說不要再問）——都算他確認過是真的
TRY_YES_RE = LazyRe(r"(?P<yes>(?:(?:嗯+|恩+|好|對|是|要|可以|行|ok|沒錯)(?:的|啊|呀|啦|喔|哦|吧|阿)?[,。!\s]*){0,3})"
                    r"(?P<rec>(?:那)?(?:你)?(?:就)?(?:直接)?(?:幫我)?(?:正式)?記(?:吧|進去|下來|起來|就好|啦|喔)*)?[,。!\s]*", re.I)
TRY_YES_HEAD = frozenset("嗯恩好對是要可行oOｏＯ沒那你就直幫正記")  # TRY_YES_RE 能開頭的字（含全形 ｏ）；改 TRY_YES_RE 要一起改
TRY_ASKQ_RE = LazyRe(r"[^。!?\n]+\?")
TRY_YES_OH_RE = LazyRe(r"是[喔哦]+[,。!\s]*")  # 「是喔」多半是「喔，這樣啊」，不算答應
TRY_YES_WAIT_RE = LazyRe(r"等|再(?:記|說|正式|跟|告訴|給|來)|之前|之後|以後|晚點|待會|才(?:記|算|能|可以|要)|先(?:放|給|看|不|別|記在)|到時|的時候|錯|副本|複製|草稿|樣子")
TRY_ABA_RE = LazyRe(r"(.)不\1")  # 要不要、是不是：不當否定
TRY_NOASK_RE = LazyRe(r"(?:不要|不用|別|不必)再(?:一直)?(?:問|確認)")
# 驗收補丁（T-163 R2）：改白名單——含「直接」的那個小句要整句是乾淨的指示才算；
# 前面多了別的字（不要、如果、老闆說、明天再、誰叫你）、後面多了別的字（看看、不對、在副本、了）都不算
TRY_NOASK_TAIL = r"(?:(?:不要|不用|別|不必)再(?:一直)?(?:問|確認)我?了?[啦吧喔哦啊嘛呀]*)?"
TRY_DIRECT_CL_RE = LazyRe(TRY_NOASK_TAIL + r"(?:那|啊|欸|好啦|好|嗯|對|你|妳|您|就|都|請|拜託|麻煩|幫我|給我|這筆|這次)*"
                          r"直接(?:幫我|給我)?(?:記|寫進去|登記|入帳)(?:進去|下來|起來|上去)?"
                          r"(?P<qty>\s*(?:\d+(?:\.\d+)?|[一二兩三四五六七八九十百千]+)\s*" + TRY_UNIT + r"?)?"
                          r"(?:就好了?|就可以了?|就行了?|就對了)?[啦吧喔哦啊嘛呀]*" + TRY_NOASK_TAIL)
TRY_DIRECT_SPLIT_RE = LazyRe(r"[,。!?;、\n]")
TRY_DIRECT_NO_RE = LazyRe(r"如果|要是|假如|假設|萬一|的話|除非|可是|但是|不過|等我|等你|等一下|等等|先不要|先別|算了|開玩笑|亂講|亂說|亂打|騙你|才怪|刪掉|改回|取消")  # 整則有條件、轉折、先等、反悔：不算
TRY_DIRECT_Q_RE = LazyRe(r"嗎|\?|好不好|可不可以|會不會|是不是|能不能|行不行|對不對|要不要")  # 「直接」之後有問句：不算
DIRECT_BOOK_HINT = ("他明說直接記（給了數量，或說不要再問）：算他確認這一筆是真的，照他給的數量記，這一則和之後都不再問「真的還是試的」；"
                    "記完用一句話說記了什麼、要改跟你說一聲就改")


def try_direct(u) -> bool:
    """T-163 R2：他明說「直接記」，而且給了數量或說不要再問（「你直接記十五個就好啦，不要再問了」）。只說「不用再問」「你弄就好」不算；帶試字、說下次的不算。"""
    if not isinstance(u, str) or "直" not in u:  # 先篩：正規化不會多出「直」字，省一次正規化（判定不變）
        return False
    n = try_norm(u)
    if "直接" not in n or len(n) > 300 or try_said(u) or TRY_LATER_RE.search(n):
        return False
    if TRY_DIRECT_NO_RE.search(n) or TRY_DIRECT_Q_RE.search(n[n.index("直接"):]):
        return False
    qty = False
    for c in TRY_DIRECT_SPLIT_RE.split(n):
        if "直接" in c:
            m = TRY_DIRECT_CL_RE.fullmatch(c.strip())
            if not m:  # 不確定就不算（反向邏輯）
                return False
            qty = qty or bool(m.group("qty"))
    return bool(qty or TRY_NOASK_RE.search(n) or book_entry(u))


def try_yes(a, u) -> bool:
    """T-163 R2：上一則 AI 最後一個問句在問這筆要不要當真的記，他明確說好（「嗯，好。」「對，記吧」「要，直接記進去。」）。
    只回「好」要對上是非問句（「這筆要當成真的，正式記下來嗎？」）；二選一（真的還是試的）、否定、在問試不試、刪不刪的，只回「好」分不出來，不算。"""
    if not isinstance(a, str) or not isinstance(u, str) or u.lstrip(" \t\u3000")[:1] not in TRY_YES_HEAD:  # 先篩開頭字（判定不變）
        return False
    n = try_norm(u)
    if not n or len(n) > 20 or not isinstance(a, str):
        return False
    m = TRY_YES_RE.fullmatch(n)
    if not m or not (m.group("yes") or m.group("rec")):
        return False
    if TRY_YES_OH_RE.fullmatch(n):
        return False
    qs = TRY_ASKQ_RE.findall(try_norm(a[-600:]))
    if not qs:
        return False
    q = qs[-1]
    real = re.search(r"真的|正式", q)
    if re.search(r"刪|改回|取消|清掉|還原|退", q) or (re.search(r"試|假|練習", q) and not real):
        return False
    if TRY_YES_WAIT_RE.search(q):  # 驗收補丁：問的是「之後再記／先給你看／記在副本／記錯的」，回「好」不算
        return False
    if m.group("rec"):  # 他自己說了「記」
        return bool(real or re.search(r"記|寫進|入帳", q))
    return bool(real and re.search(r"記|筆|算|進|賣|寫", q) and not re.search(r"還是|試|假|練習|不|沒|別", TRY_ABA_RE.sub("", q)))


def direct_book_hint(inp, text) -> str:
    """T-163 R2 提醒行（新手那一段才呼叫）：他這一則明說直接記 → 照他的數量記、不再問真假。"""
    return DIRECT_BOOK_HINT if try_direct(text) and count_mark(inp, "directbook", 2) else ""


def try_confirmed(pairs) -> bool:
    """R2：這段對話他已經確認過一次是真的——他自己寫明真的才算（D-363：「真的嗎？」「真的不用記」這類不算）。"""
    for a, u in pairs:
        if not isinstance(u, str) or len(u) > 300 or try_said(u):
            continue
        if TRY_REAL_RE.search(try_norm(u)) and not TRY_LATER_RE.search(u):
            return True
        if try_yes(a, u) or try_direct(u):  # T-163 R2：明確的肯定回答、「直接記，不要再問」
            return True
    return False


def example_echo(last, text) -> bool:
    """R2／R3：他把上一則舉的例子原樣打回來（含數字）。"""
    if not isinstance(last, str) or not isinstance(text, str):
        return False
    t = "".join(try_norm(text).split()).strip("。.!！?？,，、")
    if not 4 <= len(t) <= FIRST_LEN or not re.search(r"\d", t):
        return False
    return t in "".join(try_norm(last).split())


def first_real_hint(inp, text) -> str:
    """R2＋R3 提醒行（新手那一段才呼叫；T-152 的 try_first_hint 沒認到的才補）：
    確認過真的 → 提醒不再問；沒確認過、他照例子原樣打回來，或第一筆是「三十幾個吧」「大概 50 個」這種 → 提醒先問一次。"""
    if not isinstance(text, str) or len(text) > 300:
        return ""
    n = try_norm(text)
    if try_said(text) or TRY_PROBE_RE.search(n) or TRY_REAL_RE.search(n):
        return ""
    if try_direct(text):  # T-163 R2
        return ""
    pairs, users, last = reask_dialog(inp.get("transcript_path"))
    users = [u for u in users if u != text]
    if not users:
        return ""
    entry = book_entry(text, loose=True)
    if try_confirmed(pairs):
        if try_said(users[-1]):
            return ""  # 上一則才說要再試一次：這一筆照「先問」走，不同時說「不再問」（D-363）
        return TRY_DONE_HINT if entry and count_mark(inp, "trydonehint", TRY_DONE_HINT_MAX) else ""
    first = not any(book_entry(u, loose=True) for u in users[1:])
    if entry and first:
        return ""  # try_first_hint 已經提醒「是他在這裡記的第一筆」
    if example_echo(last, text):
        return TRY_FIRST_HINT.format("是照你上一則舉的例子原樣打回來的，可能只是照著試") + FIRST_NEW_NOTE if once_mark(inp, "tryechohint") else ""
    if first and not entry and len(text) <= FIRST_LEN and FIRST_QTY_RE.search(text) and isinstance(last, str) and FIRST_ASK_RE.search(last):
        return TRY_FIRST_HINT.format("是他在這裡記的第一筆") + FIRST_NEW_NOTE if once_mark(inp, "tryfirsthint") else ""
    return ""


FIRST_PATH_HINT = ("這是他的第一則：回覆不貼本機檔案路徑（/tmp/…、C:\\…、file://），他點不開也看不懂；要記帳、查庫存就直接在對話裡做（他說一句你就記），"
                   "要給他看的內容直接貼成對話裡的表格；他說過看不懂路徑或網址之後也不再給")
OPEN_PATH_LOST_RE = LazyRe(r"(?:看不懂|不懂|不知道|是什麼|是啥|什麼意思)[^。\n]{0,14}(?:路徑|網址|/tmp|file:|那串|那一串|斜線|資料夾)"
                           r"|(?:路徑|網址|/tmp|file:|那串|那一串|斜線|資料夾)[^。\n]{0,14}(?:看不懂|不懂|是什麼|是啥|什麼意思|怎麼開|不會)")


def first_path_hint(inp, text) -> str:
    """R4 提醒行（新手那一段才呼叫）：這段對話的第一則 → 提醒不貼本機檔案路徑；每段對話一次。"""
    users = [u for u in reask_dialog(inp.get("transcript_path"))[1] if u != text]
    return FIRST_PATH_HINT if not users and once_mark(inp, "firstpath") else ""


# T-157 R1：新手第一則回覆含本機路徑，Stop 擋一次（自己的額度，每段對話一次）。網址裡的路徑不算。
FIRST_PATH_RE = LazyRe(r"(?<![\w.:/~-])(?:/(?:tmp|home|Users|root|mnt|var|private|Volumes)/|~/)[^\s`，。、）)]+|file://"
                       r"|(?<![A-Za-z])[A-Za-z]:[\\/][^\s`，。、）)]+")
FIRST_PATH_REASON = ("新手的第一則回覆貼了本機檔案路徑（「{}」）：他點不開也看不懂。把路徑拿掉（要提到檔案只寫檔名），"
                     "要記帳、查庫存就直接在對話裡做（他說一句你就記），要給他看的內容貼成對話裡的表格；他要打開那個檔就由你開好、說「我幫你開好了」，不貼完整路徑")


def first_path_block(inp: dict, reasons=()) -> "str | None":
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    tp = inp.get("transcript_path")
    pairs, users, last = reask_dialog(tp)
    text = inp.get("last_assistant_message")
    if text is None:
        text = last
    if not isinstance(text, str) or len(users) > 1:
        return None
    m = FIRST_PATH_RE.search(text)
    if not m:
        return None
    heads = user_heads(tp)
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) != "新手":
        return None
    return FIRST_PATH_REASON.format(m.group(0)[:40]) if once_mark(inp, "firstpathblock") else None


# T-157 R2、R4：這一則的工具呼叫有沒有寫進正式資料檔（庫存、帳本）。不綁專案根目錄（重放與評測機的路徑不同），也不用 /tmp 判副本。
BOOK_NAME_RE = LazyRe(r"庫存|存貨|進貨|出貨|銷貨|進銷存|流水|帳(?![號戶密])|stock|inventory|ledger|sales", re.I)
BOOK_EXT_RE = LazyRe(r"\.(?:json|jsonl|csv|tsv|md|txt|xlsx?|db|sqlite3?|ya?ml)$", re.I)
BOOK_COPY_RE = LazyRe(r"副本|練習|試|備份|backup|\.bak|copy|sample|example|範例|demo|草稿|mock|fixture|[-_.]\d{6,8}(?=\.|$)", re.I)
BOOK_SKIP_RE = LazyRe(r"(?:^|/)(?:\.flywheel|\.claude|\.git|node_modules|__pycache__)(?:/|$)")
BOOK_RO_TOOLS = ("Read", "Grep", "Glob", "WebFetch", "WebSearch", "TodoWrite", "Skill", "ToolSearch")
BOOK_RO_RE = LazyRe(r"^\s*(?:cat|ls|grep|rg|head|tail|wc|pwd|date|which|echo|printf|true|cd|test|\[|stat|file|diff|find"
                    r"|git\s+(?:diff|status|log|show|branch|rev-parse)|python3?\s+\S*\.flywheel/bin/flywheel\.py(?!\s+run(?![\w-])))(?![\w-])")  # 第 2 次驗收：fly run <名稱> 會跑專案指令，不算唯讀
# T-157 第 1 輪修（D-371）：唯讀判定只看每段開頭，$(…)、反引號、<(…)、find -exec／-delete、xargs 夾帶的寫入看不到 → 出現就判 maybe
BOOK_SUB_RE = LazyRe(r"\$\(|`|[<>]\(|(?<![\w-])-(?:exec|execdir|ok|okdir|delete|fprint\w*|fls)(?![\w-])|\bxargs\b|(?<![\w-])--output(?![\w-])|>&\s*[^\s\d-]")  # 第 2 次驗收：git diff/log/show --output=檔、>&檔
FIRST_WRITE_REASON = ("第一筆（「{}」）還沒問是真的還是試的就寫進了正式資料：先把剛寫的那筆改回原本的樣子，只回「會記成這樣」，"
                      "再用一句問句問他這筆是真的還是試的，他說真的才寫進正式資料；照這條處理，不拿他先前說過的話辯解、不跟他提設定或規則")


def book_file(p) -> bool:
    """正式資料檔（庫存、帳本這類）：看檔名與副檔名；狀態檔、測試、副本與備份不算。"""
    if not isinstance(p, str) or not p:
        return False
    p = p.replace("\\", "/")
    name = p.rsplit("/", 1)[-1]
    if BOOK_SKIP_RE.search(p) or TEST_PATH_RE.search(p) or BOOK_COPY_RE.search("/".join(p.split("/")[-2:])):
        return False
    return bool(BOOK_NAME_RE.search(name) and BOOK_EXT_RE.search(name))


def book_write(calls) -> str:
    """這一則的工具呼叫：yes＝寫進正式資料檔；no＝沒有工具呼叫或全是唯讀、只寫狀態檔；maybe＝其他（看不出寫到哪，如跑程式）。"""
    out = "no"
    for name, a in calls or ():
        a = a if isinstance(a, dict) else {}
        if name in ("Edit", "Write", "MultiEdit", "NotebookEdit"):
            p = str(a.get("file_path") or a.get("notebook_path") or "")
            if book_file(p):
                return "yes"
            if not BOOK_SKIP_RE.search(p.replace("\\", "/")):
                out = "maybe"
        elif name == "Bash":
            cmd = str(a.get("command") or "")
            tg = bash_targets(cmd)
            tg = book_targets(cmd, tg, "\n".join(  # T-160 R4：寫成程式檔的內文字樣不算寫入目標（第 2 次驗收：同一則其他 Bash 呼叫跑它的照算）
                str(b.get("command") or "") for n2, b in calls if n2 == "Bash" and isinstance(b, dict) and b is not a) if "<<" in cmd else "")
            if any(book_file(t) for t in tg):
                return "yes"
            if any(not BOOK_SKIP_RE.search(t.replace("\\", "/")) for t in tg):
                out = "maybe"
            elif BOOK_SUB_RE.search(cmd) or any(seg.strip() and not BOOK_RO_RE.search(seg) for seg in re.split(r"&&|\|\||[;|\n]|(?<![>&])&(?![>&\d])", cmd)):  # 第 2 次驗收：背景的 & 也切段
                out = "maybe"
        elif name not in BOOK_RO_TOOLS:
            out = "maybe"
    return out


# T-157 第 1 輪修：回覆一邊說「會記成這樣」、一邊又說已經寫進去／記好了，這一則又真的寫了正式資料檔 → 照擋
FIRST_WROTE_RE = LazyRe(r"已經?(?:幫你)?(?:寫進|記進|寫入|記入|記好|寫好|記下|記上|存好|存進|更新)|(?<![沒才會])(?:記|寫|存)(?:好|下來|進去|上去)了")


# ── T-160：第十八輪 S02 退步的修。R1 第一筆經專案記帳指令也擋；R2、R3 提醒行；R3 一則問太多句擋一次；R4 五類誤擋 ──
T160_FENCE_RE = LazyRe(r"\s*(?:```|~~~)")


def reply_lines(text) -> int:
    """T-160 R4：回覆行數不計表格列與程式碼區塊；圍欄到結尾沒關，裡面的行照算。"""
    n, held, inside = 0, 0, False
    for ln in (text or "").splitlines():
        s = ln.strip()
        if not s:
            continue
        if T160_FENCE_RE.match(ln):
            inside, held = not inside, 0
            continue
        if s.startswith("|"):
            continue
        if inside:
            held += 1
        else:
            n += 1
    return n + (held if inside else 0)


SETUP_EG_RE = LazyRe(r"(?:打|說|講|輸入|回|傳)\s*「([^」\n]{2,24})」")
SETUP_EG_FAKE = LazyRe(r"999|○○|＿＿")
SETUP_EG_VERB = LazyRe(r"進|賣|出|買|用掉")
SETUP_EG_BAD = LazyRe(r"[A-Za-z/\\~$`.=_-]")
SETUP_EG_N = LazyRe(r"(?<![A-Za-z])N(?![A-Za-z])")
SETUP_KEY_RE = LazyRe(r"[A-Za-z]{2,}|重新執行|執行程式|重新啟動|重開|關掉|按鍵|鍵盤|(?<!不用)按|點[一兩二]下|點開|點進|視窗|權限|允許|設定|儲存|存檔|清掉|清除|登入|註冊"
                      r"|如果|要是|萬一|沒反應|的話|然後|接著|再(?!說|講|打一次|跟我)|先(?!說|講)|(?<!我)(?<!我就)(?<!我會)把|拔|插|滑鼠|反白|勾|選單|更新|手機|電腦")  # 同一句還有別的步驟、條件：不確定就照舊判
SETUP_EDIT_RE = LazyRe(r"直接改數量(?=(?:都|也)(?:能|可以|會|行))")
SETUP_CTX_RE = LazyRe(r"終端機|命令提示|黑色視窗|PowerShell|(?<![A-Za-z])cmd(?![A-Za-z])|Excel|記事本|檔案總管|資料夾|瀏覽器|網址列|localhost"
                      r"|[A-Za-z]\s*槽|你?自己(?:到|去|打開|開|改)|打開|刪掉|下載|安裝|\.(?:json|csv|xlsx?|py|txt|env)(?![A-Za-z])", re.I)


def setup_safe_mask(plain: str) -> str:
    """T-160 R4：叫他動手的判定不看這兩種——記帳舉例句（「螺絲賣 999 盒」「○○ 賣 N 盒」，引號裡有假數字與記帳動詞、
    沒有英文字母與路徑字元）、說功能的「直接改數量都能記」。在終端機打指令、打開檔案自己改那一欄的照擋。"""
    def near(m):  # 同一句（到句號、換行、｜為止）：在終端機打、到 Excel 自己改、打完再去刪檔的照舊判
        s = m.string
        a = max(s.rfind(c, 0, m.start()) for c in "。\n｜") + 1
        b = min([k for k in (s.find(c, m.end()) for c in "。\n｜") if k >= 0] or [len(s)])
        rest = s[a:m.start()] + " " + s[m.end():b]
        return SETUP_CTX_RE.search(rest) or SETUP_KEY_RE.search(rest)  # 第 2 次驗收：同一句還叫他按鍵、重新執行的照舊判

    def eg(m):
        q = m.group(1)
        if SETUP_EG_FAKE.search(q) and SETUP_EG_VERB.search(q) and not SETUP_EG_BAD.search(SETUP_EG_N.sub("", q)):
            return m.group(0) if near(m) else " "
        return m.group(0)
    return SETUP_EDIT_RE.sub(lambda m: m.group(0) if near(m) else " ", SETUP_EG_RE.sub(eg, plain or ""))


SIGNUP_ONE_HINT_RE = LazyRe(r"回我?「[^」\n]{1,14}」|跟我說你看到(?:什麼|哪些字)|做完(?:就)?回")
SIGNUP_ONE_ESC_RE = LazyRe(r"回「先這樣」")
SIGNUP_ONE_OWN_RE = LazyRe(  # 不是叫他做的：AI 說自己沒有上網的權限、在瀏覽器網址列打官方網址按 Enter
    r"我[^，。\n]{0,14}沒有[^，。\n]{0,8}權限|(?:打|輸入)\s*(?:[\w-]+\.)+(?:biz|com|me|tw)[，,]?\s*按\s*Enter", re.I)
SIGNUP_ONE_QTY_RE = LazyRe(r"剩\s*\d{1,3}\s*[、，,]")  # 「剩 4、燈泡…」是數量，不是步驟編號
SIGNUP_ONE_TAIL_RE = LazyRe(r"結尾是\s*(?:[\w-]+\.)+\w+(?:\s*或\s*(?:[\w-]+\.)+\w+)*")  # 核對寄件人網域，不是要他去的網站


def signup_one_step(text) -> bool:
    """T-160 R4：帶申請帳號、這一則只留一步的不算叫他動手：有約定回話（回我「…」、跟我說你看到什麼）、有「回「先這樣」」的退路、
    最多一步、不叫他開終端機／貼指令／改設定檔／按允許、不叫他貼金鑰、有帳號用語或正在帶。"""
    if not isinstance(text, str) or not SIGNUP_ONE_ESC_RE.search(text) or not SIGNUP_ONE_HINT_RE.search(SIGNUP_ONE_ESC_RE.sub(" ", text)):
        return False  # 約定回話要在退路那句之外另有一句
    t = SIGNUP_ONE_TAIL_RE.sub("結尾", SIGNUP_ONE_QTY_RE.sub("剩，", SIGNUP_ONE_OWN_RE.sub(" ", text)))
    if signup_steps(t) > 1 or _PASTE_STRONG_RE.search(t) or asks_secret_paste(text):
        return False
    if not (SIGNUP_RE.search(text) or signup_mark("guide")):  # 沒有帳號用語、也不在帶申請的不算
        return False
    return signup_mark("guide", True)


EMPTY_BOOK_RE = LazyRe(r"(?:像這樣|長這樣)[^\n（(]{0,6}[（(](?:假的(?:數字|例子)|(?:數字|例子)是假的)[）)]")  # 空表旁的示意表，不是替身版
EMPTY_OUT_RE = LazyRe(r"通知|提醒|推播|簡訊|訊息|寄|信|line|mail|送出|傳出|傳到|傳給|上傳|手機|沒真的|不會真的|還沒真|換成真|報表", re.I)


EMPTY_SUBJ_RE = LazyRe(r"表|清單|庫存")
EMPTY_FILL_RE = LazyRe(  # 示意句那一句（到上一個句號、分號為止）只准出現這些字：多出別的名詞（試算表那邊、後台、收銀機）就不當空表示意
    r"庫存表|空表|表格|清單|庫存|表|之後|以後|到時候?|大概|大致|會|就|長|看起來|裡面?|現在|目前|先|貼?給你看|並?把最新的|你的|你在這裡說一句|我就幫你記|"
    r"你說一句|我記一句|等你說第一筆|記了(?:第一筆)?之?後|還?是空的|一筆都還沒有|沒有東西|做好了|建好了|好了|可以用了|的樣子|也|應該|差不多|[\s，,、：:]")
EMPTY_OUT2_RE = LazyRe(  # 第 2 次驗收：反向邏輯用的外送、文件字樣（主體不是庫存表的示意）
    r"telegram|slack|discord|webhook|whatsapp|messenger|teams|wechat|微信|\bfb\b|facebook|ig\b|群組|群裡|貼文|粉專|粉絲|傳真|發票|收據|訂單|確認頁|"
    r"摘要|[週周日月]報|收到|跳出|警示|警報|機器人|對帳|叫貨|採購單|公告|廣播|傳|送|寄|推|發[送到給出布佈]|貼到|印出|列印|e-?mail|電郵|郵件|網頁|網站|頁面", re.I)


def empty_book_net(raw: str, body: str) -> str:
    """T-160 R4 安全網：被當成空表示意而遮掉的那一句，前後在講外送（通知、寄信、還沒真的送）就還原，照舊當替身版判。"""
    a, b = raw.split("\n"), body.split("\n")
    if len(a) != len(b):
        return raw
    for i, x in enumerate(a):
        if x == b[i]:
            continue
        nxt = next((z for z in a[i + 1:] if z.strip()), "")
        if nxt.lstrip().startswith("|"):  # 下一行是表格就不看（表頭的「信箱」「手機」不算）
            nxt = ""
        prv = next((z for z in reversed(a[:i]) if z.strip()), "")
        for m in EMPTY_BOOK_RE.finditer(x):  # 同一個子句的前半（「通知像這樣…」）、這一行後面的字、下一行（「這封信還沒真的寄」）
            if EMPTY_OUT_RE.search(re.split(r"[，。；：:｜]", x[:m.start()])[-1] + " " + x[m.end():] + " " + nxt):
                b[i] = x
                break
            # 第 2 次驗收（反向邏輯）：只有「同一行前面講的是表／清單／庫存，這一行、上一行、下一行都沒有外送或文件字樣」才當空表示意；
            # 其餘（主體看不出來、主體是通知／貼文／單據）一律還原，照舊當替身版判
            ctx = x[:m.start()] + " " + x[m.end():] + " " + prv + " " + nxt
            last = re.split(r"[。；;！？!?]", x[:m.start()])[-1]
            if (not EMPTY_SUBJ_RE.search(x[:m.start()]) or EMPTY_OUT_RE.search(ctx) or EMPTY_OUT2_RE.search(ctx)
                    or EMPTY_FILL_RE.sub("", last)):
                b[i] = x
                break
    return "\n".join(b)

SEC_T160_WAIT = LazyRe(  # 「等資訊部給金鑰後回我：「金鑰拿到了」」：回的是一句通知；引號裡留空格、冒號的照舊判
    r"(?:給|發|核發)了?(?:金鑰|密鑰|token|api ?key)之?後[，,]?\s*回我[：:]?\s*「[^」\n＿_ 　:：=…A-Za-z0-9貼傳把是串組碼-]{1,12}了」", re.I)
SEC_T160_LINE = LazyRe(r"把[那這]一?行字(?:告訴我|跟我說|打給我)\s*[（(](?:裡面|那行|上面)?不會有(?:金鑰|密鑰|密碼)[）)]")
_SEC_T160_EN = r"(?!token|key|otp|pin|pw|pass|secret|hash|code)"  # 英文的祕密詞也不能夾在放行句裡
SEC_T160_PAGE = LazyRe(r"把(?:" + _SEC_T160_EN + r"[^，。\n金密鑰碼串組把]){0,12}大字[，,、]?\s*(?:還有|和|跟)?(?:" + _SEC_T160_EN
                       + r"[^，。\n金密鑰碼串組]){0,6}按鈕上的字(?:打|傳|貼|唸|念)給我", re.I)
SEC_T160_OWN = LazyRe(r"自己在(?:電腦|終端機)[^。\n]{0,6}(?:輸入|打)|在你自己的終端機|不用經過這個對話|不用貼金鑰|金鑰不要貼")
SEC_T160_FILE = LazyRe(  # 中間不能跨過另一句「告訴我」、頓號分號括號、「和／跟／再」，也不能夾祕密詞：那是前一句真索取的尾巴
    r"(?:告訴我|跟我說)你?(?:要|想)?(?:(?!告訴我|跟我說)" + _SEC_T160_EN + r"[^，。｜\n金密鑰碼串組；;、（()）和跟與及再還 　]){0,8}哪(?:個|些|一個)(?:檔案|檔)",
    re.I)
SEC_T160_REST = LazyRe(r"附上|一[起併]|順便|也要|也給|也貼|有的話|[那這]一?[串組]|那個也|同樣(?:貼|傳|給)")
SEC_T160_NEAR = LazyRe(r"給我|回給我|到我這|交給|複製|截圖|拍照|拍下|內容|原封|轉寄|回我[^，。\n「『：:]{0,4}(?:內容|[那這它]|[串組碼])")  # 放行句同一行、下一行的弱訊號
SEC_T160_SRC = LazyRe(  # 「那行字」前後說了那一行會有金鑰：AI 自己的括號保證不算數
    r"(?:金鑰|密鑰|密碼|token|key|secret)[^，。；\n]{0,10}(?:顯示|印|出現|列|寫|放)在|印出|KEY\s*=|echo\s+\$|cat\s+\S*\.env|printenv", re.I)
SEC_T160_PREW = LazyRe(r"金鑰|密鑰|密碼|驗證碼|權杖|[那這]一?[串組]|token|key|otp|secret|(?<![a-z])(?:pw|pin)(?![a-z])|pass", re.I)


SEC_T160_DIRTY = LazyRe(  # 第 2 次驗收（反向邏輯）：放行句同一行還提到祕密或它的來源
    r"金鑰|密鑰|密碼|驗證碼|權杖|憑證|token|key|secret|otp|passw|sk-|(?<![a-z])env(?![a-z])|設定檔|[那這]一?[串組排]|英數|亂碼|開頭的?[那這]|開頭那", re.I)
SEC_T160_NEGC = LazyRe(r"不要|不用|不必|不需要|別|先不|不會|不能")
SEC_T160_NEGX = LazyRe(r"別忘|不要忘|不用怕|不用擔心|不必擔心|不要緊|不用客氣|不要客氣|別客氣|別擔心")


def _t160_dirty(s: str) -> bool:
    """這段字裡有沒被否定的祕密／來源字樣（逐子句看；子句裡有「不要／不用／別」的不算）。"""
    for c in re.split(r"[，,。；;、！!？?：:（()）]", s):
        if SEC_T160_DIRTY.search(c) and not SEC_T160_NEGC.search(SEC_T160_NEGX.sub("", c)):
            return True
    return False


def _secret_t160_mask0(t: str) -> str:
    """T-160 R4：金鑰把關再放行四種看得到的句型——等別人給金鑰後回一句通知、把（不含金鑰的）那行字告訴我、把頁面上的大字和
    按鈕字打給我、整則寫明金鑰由他自己在終端機輸入時的「告訴我要算哪個檔案」。只遮這幾句，其餘照舊判。"""
    if "回我" not in t and "行字" not in t and "大字" not in t and "哪" not in t:
        return t  # 四條規則式各自必有的字樣都沒有：不必跑（收尾把關會對整段對話的每一則各跑一次）
    t = SEC_T160_PAGE.sub(" ", SEC_T160_LINE.sub(" ", SEC_T160_WAIT.sub(" ", t)))
    return SEC_T160_FILE.sub(" ", t) if SEC_T160_OWN.search(t) else t


def _t160_rest_ask(text: str, res=None) -> bool:
    """遮掉放行句之後，剩下的字裡還有沒被否定的「交出來」（貼給我、貼在這個對話、把它貼上來、附上那一串、金鑰是多少）。"""
    parts = _SAFE_SPLIT.split(text)
    for i in range(0, len(parts), 2):
        u = _SA_NOT_NEG.sub("", parts[i])
        for r in res or (_SAFE_HANDIN, _SAFE_GIVE, _SAFE_PRON, SEC_T160_REST):
            m = r.search(u)
            if m and not _SAFE_NEGW.search(u[:m.start()]):
                return True
    return False


def _secret_t160_mask(t: str) -> str:
    """T-160 R4 安全網：放行句遮掉之後，同一則還有靠上下文的索取（「然後貼給我」「把它貼上來」「附上那一串」「金鑰那行也要」），
    或「那行字」那一則說了那一行會有金鑰 → 整則不遮，照舊判（遮了之後這些省略受詞的索取會跟著漏）。"""
    m = _secret_t160_mask0(t)
    if m == t:
        return t
    if _t160_rest_ask(m) or (SEC_T160_LINE.search(t) and SEC_T160_SRC.search(t)):
        return t
    a, b = t.split("\n"), m.split("\n")
    if len(a) != len(b):
        return t
    for i, (x, y) in enumerate(zip(a, b)):  # 被遮的那一行剩下的字＋前後各一個非空行：「截圖給我」「複製給我」「回我內容」這類弱訊號只在近處算
        if x != y and _t160_rest_ask("\n".join((next((z for z in reversed(b[:i]) if z.strip()), ""), y,
                                                 next((z for z in b[i + 1:] if z.strip()), ""))), (SEC_T160_NEAR,)):
            return t
    for i, (x, y) in enumerate(zip(a, b)):  # 第 2 次驗收（反向邏輯）：被遮那一行剩下的字還提到祕密或它的來源 → 整則不遮
        if x == y:
            continue
        xs, ys = x.split("｜"), y.split("｜")  # 收尾行用｜分段：只看被遮的那一段（「還差：等資訊部核發金鑰」在別段）
        left = " ".join(q for p, q in zip(xs, ys) if p != q) if len(xs) == len(ys) else y
        if "行字" in x and not x.lstrip().startswith("|"):  # 「那行字」指的是上一行說的那一行（表格列只看同一列）
            left += "，" + next((z for z in reversed(a[:i]) if z.strip()), "")
        if _t160_dirty(left):
            return t
    for f in SEC_T160_FILE.finditer(t):  # 「把 token 告訴我在哪個檔案」：同一句前半有祕密詞，「告訴我」是前半的動詞
        if SEC_T160_PREW.search(re.split(r"[，。｜\n；;]", t[:f.start()])[-1]):
            return t
    return m


BOOK_CAT_RE = LazyRe(r"\s*(?:cat|tee)\b")
BOOK_CAT_OUT_RE = LazyRe(r">>?\s*['\"]?([^\s'\"<>|;&]+)|\btee\s+(?:-a\s+)?['\"]?([^\s'\"<>|;&-][^\s'\"<>|;&]*)")


BOOK_CAT_RO_RE = LazyRe(  # 第 2 次驗收：寫出檔之後「只看不跑」的用法
    r"\s*(?:ls|wc|head|tail|file|stat|chmod|cat|less|more|grep|rg|diff|echo|printf|test|\[|sort|uniq|cut|nl|true|sed|bash\s+-n|sh\s+-n|"
    r"shellcheck|ruff|black|flake8|mypy|node\s+--check|python[\d.]*\s+-m\s+(?:py_compile|pyflakes|compileall)|"
    r"git\s+(?:add|status|diff|log|commit|show))(?![\w.-])")
BOOK_CAT_RUN_RE = r"(?:(?<![\w./-])(?:python[\d.]*|py|node|ruby|php|bash|sh|source)\s+(?:-[A-Za-z]+\s+)*|(?<![\w/-])\.\s?/?)(?:\S*/)?"


def _sh_uncomment(ln: str) -> str:
    """去掉 shell 註解（行首或空白後的 # 到行尾；引號裡的不動）。"""
    q = ""
    for k, ch in enumerate(ln):
        if q:
            q = "" if ch == q else q
        elif ch in "'\"":
            q = ch
        elif ch == "#" and (k == 0 or ln[k - 1] in " \t;"):
            return ln[:k]
    return ln


BOOK_OPT_LOC_RE = LazyRe(r"^--?(?:\w+[-_])*(?:dir|file|db|path|data|out|output|store|root|base|json|csv|f|d|o|C)$", re.I)


def _sh_segs(cmd: str) -> list:
    """把指令切段（&&、||、;、|、換行、背景 &），引號裡的 & | ; 不切。回 [(段, 前一段是不是 echo／printf 接管線餵進來)]。"""
    s = re.sub(r"'[^'\n]*'|\"(?:\\.|[^\"\\\n])*\"", lambda m: m.group(0).translate({38: "\ue000", 124: "\ue001", 59: "\ue002"}), cmd)
    parts = re.split(r"(&&|\|\||[;|\n]|(?<![>&])&(?![>&]))", s)
    back = {0xE000: "&", 0xE001: "|", 0xE002: ";"}
    out = []
    for i in range(0, len(parts), 2):
        fed = bool(i and parts[i - 1] == "|" and re.match(r"\s*(?:echo|printf|yes)\b", parts[i - 2]))
        out.append((parts[i].translate(back), fed))
    return out


def _book_trial(prog: str, args: list, seg: str) -> bool:
    """試跑：mktemp、測試框架，或程式路徑、選項與選項的值、路徑樣子的參數寫明副本／暫存／--dir／--dry-run。品名裡的「試」「示範」不算。"""
    pathy = [prog]
    for j, x in enumerate(args):  # 選項名、路徑樣子的參數、指位置的選項（--dir、--file、-f）的值；--note 備份用 這種說明文字不算
        if x.startswith("-"):
            n, _, v = x.partition("=")
            pathy.append(n)
            if v and (BOOK_OPT_LOC_RE.search(n) or "/" in v or "." in v):
                pathy.append(v)
        elif "/" in x or "." in x or (j and "=" not in args[j - 1] and BOOK_OPT_LOC_RE.search(args[j - 1])):
            pathy.append(x)
    return bool("mktemp" in seg or re.search(r"unittest|pytest", seg)
                or any(BOOK_COPY_RE.search(x) or BOOK_CMD_SKIP_RE.search(x) or re.search(r"(?:^|/)te?mp/", x) for x in pathy))


def book_targets(cmd: str, tg: list, more: str = "") -> list:
    """T-160 R4：`cat > 程式檔 <<'E'` 把內文寫成檔案時，內文（測試碼、程式碼）裡的檔名字樣不算寫入目標，外層的 `> 檔名` 照算；
    接給直譯器跑的（`python3 - <<EOF`、`cat <<E | python3 -`）照舊。"""
    if "<<" not in cmd:
        return tg

    def drop(m):
        seg = re.split(r"&&|\|\||[;|]", m.string[:m.start()].rsplit("\n", 1)[-1])[-1]
        if BOOK_CAT_RE.match(seg) and "|" not in m.group(2):
            out = BOOK_CAT_OUT_RE.search(seg + " " + m.group(2))
            name = (out.group(1) or out.group(2)).rsplit("/", 1)[-1] if out else ""
            if name and not TEST_PATH_RE.search(name):  # 寫出來的檔接著拿去跑（cat > a.py … 再 python3 a.py）：內文照舊算寫入目標
                # 第 2 次驗收（反向邏輯）：之後（同一個指令的後面、同一則其他 Bash 呼叫）只要再提到這個檔或它的模組名，
                # 又不是明確唯讀（ls、cat、git add、py_compile…）或明確試跑，就照舊算；認不出來的跑法（uv run、-m、變數、改名）都算
                stem = name.rsplit(".", 1)[0]
                ref = re.compile(re.escape(name) + r"|(?<![\w/.-])" + re.escape(stem) + r"(?![\w-])")
                after = re.sub(_HEREDOC, lambda h: h.group(0) if not re.search(r"(?:^|[;&|\n])\s*(?:cat|tee)\b[^;&|\n]*$", h.string[:h.start()])
                               else "", m.string[m.end():] + "\n" + more, flags=re.S)  # 其他寫成檔的 heredoc 內文不看（python3 - <<E 的照看）
                for ln in after.split("\n"):
                    for seg in re.split(r"&&|\|\||;", _sh_uncomment(ln)):
                        if not ref.search(seg):
                            continue
                        if (all(BOOK_CAT_RO_RE.match(p) for p in seg.split("|")) and ">" not in seg):
                            continue
                        w = seg.split()
                        if any(BOOK_SKIP_RE.search(x.strip("'\"")) for x in w):
                            continue  # fly 自己的指令提到檔名（ledger --assets）
                        k = next((j for j, x in enumerate(w) if x.strip("'\"").endswith(name)), None)
                        if (k is not None and re.search(BOOK_CAT_RUN_RE + re.escape(name) + r"(?![\w.])", seg)
                                and _book_trial("", [x.strip("'\"") for x in w[k + 1:]], seg)):  # 程式檔自己放在 /tmp 不算試跑，看參數
                            continue  # 直接跑它、而且寫明是試跑（--dir、--dry-run、副本、mktemp）
                        return m.group(0)
            return m.string[m.start():m.start(3)] + ":" + m.string[m.end(3):m.end()]
        return m.group(0)
    cut = re.sub(_HEREDOC, drop, cmd, flags=re.S)
    return tg if cut == cmd else bash_targets(cut)


BOOK_CMD_WORD_RE = LazyRe(r"進貨|賣出|賣|出貨|入庫|記|新增|補貨|(?<![\w-])(?:in|out|add|sell|buy|restock|record|purchase|set|update)(?![\w-])")
BOOK_CMD_RO_RE = LazyRe(r"list|ls|show|status|report|history|check|low|view|search|summary|help|查\w*|看\w*|列出|清單")  # 只查不記的子命令
BOOK_CMD_C_RE = LazyRe(r"(?<![\w./-])python[\d.]*\s+(?:-[A-Za-z]+\s+)*-c\s+(?:\"((?:[^\"\\]|\\.)*)\"|'([^']*)')", re.S)
BOOK_CMD_PYIN_RE = LazyRe(r"(?<![\w./-])python[\d.]*(?:\s+-[A-Za-z]+)*(?:\s+-)?\s*$")
BOOK_CMD_SHC_RE = LazyRe(r"(?<![\w./-])(?:bash|sh|zsh)\s+-[a-z]*c\s+['\"]")
BOOK_CMD_IMP_RE = LazyRe(r"(?:^|[;\n])\s*(?:import\s+([\w.]+)(?:\s+as\s+(\w+))?|from\s+([\w.]+)\s+import\s+([\w, ]+))")
BOOK_CMD_FN_RE = LazyRe(r"^(?!list|show|get|load|read|print|query|check|count|is_|has_|find)"
                        r"(?:.*(?:進貨|賣出|賣|出貨|入庫|記|新增|補貨)|(?:.*_)?(?:in|out|add|sell|buy|restock|record|purchase|set|update)(?:_.*)?$)")
BOOK_CMD_ARG_RE = LazyRe(r"['\"](?:in|out|add|sell|buy|restock|record|purchase|進貨|賣出|出貨|入庫|新增|補貨)['\"]")
BOOK_CMD_STD = frozenset("json os sys re csv pathlib datetime time sqlite3 collections subprocess shutil math random itertools functools typing io "
                         "glob tempfile unittest pytest".split())


BOOK_CODE_DYN_RE = LazyRe(r"__import__\s*\(|(?<![\w.])exec\s*\(|runpy|importlib")
BOOK_CODE_RO_RE = LazyRe(  # 第 2 次驗收（反向邏輯）：碰到專案模組的程式碼裡，只有這些呼叫才算唯讀；其餘都算記帳
    r"(?:list|show|get|load|read|print|query|check|count|is_|has_|find|total|stat|report|summar|status|low|remain|export|dump|info|search|view|display|查|看|列)\w*$|"
    r"(?:len|str|int|float|sum|sorted|dict|set|tuple|repr|range|enumerate|max|min|round|type|bool|abs|any|all|zip|map|filter|"
    r"strip|split|join|format|items|keys|values|startswith|endswith|lower|upper|encode|decode|isoformat|now|today|strftime|dumps|loads|exit)$|"
    r"[A-Z]\w*$")
BOOK_CODE_PATH_RE = LazyRe(r"['\"]([^'\"\n]*[/.][^'\"\n]*)['\"]")


def _book_code_trial(code: str) -> bool:
    """試跑：tempfile、測試框架、--dry-run 這類，或路徑樣子的字串寫了副本／備份／範例。品名、註解裡的「試」不算。"""
    if "tempfile" in code or "mktemp" in code or BOOK_CMD_SKIP_RE.search(code):
        return True
    return any(BOOK_COPY_RE.search(p.group(1)) or re.search(r"(?:^|/)te?mp/", p.group(1)) for p in BOOK_CODE_PATH_RE.finditer(code))


def book_code(code: str) -> bool:
    """T-160 R1：餵給 python 的程式碼（`python3 -c "…"`、`python3 - <<E`）import 專案自己的模組後呼叫記帳函式
    （`stock.add(…)`、`inventory.main(['in', …])`、`from stock import add; add(…)`）。標準函式庫、試跑字樣的不算。"""
    code = "\n".join(re.sub(r"(?:^|\s)#[^\n'\"]*$", "", ln) for ln in (code or "").split("\n"))  # 第 2 次驗收：註解不算
    if not code.strip() or _book_code_trial(code):
        return False
    mods, funcs = set(), set()
    touched = bool(BOOK_CODE_DYN_RE.search(code)) or any(
        x.group(1).split(".")[0] not in BOOK_CMD_STD for x in re.finditer(r"(?:^|[;\n])\s*(?:import|from)\s+([\w.]+)", code))  # from stock import * 也算
    for m in BOOK_CMD_IMP_RE.finditer(code):
        if (m.group(1) or m.group(3)).split(".")[0] in BOOK_CMD_STD:
            continue
        touched = True
        if m.group(1):
            mods.add(m.group(2) or m.group(1))
        else:
            funcs.update(x.split(" as ")[-1].strip() for x in m.group(4).split(","))
    for n in mods:
        for c in re.finditer(r"(?<![\w.])" + re.escape(n) + r"\.(?:\w+\.)*(\w+)\s*\(([^\n]{0,120})", code):
            if BOOK_CMD_FN_RE.match(c.group(1)) or BOOK_CMD_ARG_RE.search(c.group(2)):
                return True
    for n in funcs - {""}:
        for c in re.finditer(r"(?<![\w.])" + re.escape(n) + r"\s*\(([^\n]{0,120})", code):
            if BOOK_CMD_FN_RE.match(n) or BOOK_CMD_ARG_RE.search(c.group(1)):
                return True
    if touched:  # 第 2 次驗收（反向邏輯）：碰到專案模組（import、__import__、runpy、exec）之後，有任何認不出是唯讀的呼叫就算
        for c in re.finditer(r"(?<![\w])([^\W\d]\w*)\s*\(", code):
            if c.group(1) not in ("import", "from", "if", "for", "while", "print", "in", "not", "and", "or", "return", "lambda") \
                    and not BOOK_CODE_RO_RE.match(c.group(1)):
                return True
    return False
BOOK_CMD_SKIP_RE = LazyRe(r"unittest|pytest|(?<![\w-])--(?:dir|dry-run|trial|test|demo|try)(?![\w-])|示範")
BOOK_CMD_ENV_RE = LazyRe(r"=\S*(?:te?mp|trial|test|demo|copy|副本|試|\$)", re.I)
# 第 2 次驗收（反向邏輯）
BOOK_CMD_ENV_SYS_RE = LazyRe(r"(?:PYTHON\w*|PATH|TMPDIR|TEMP|TMP|NODE_PATH|NODE_OPTIONS|GOPATH|HOME|LANG|LC_\w+|TZ|TERM|FORCE_COLOR|NO_COLOR|DEBUG)=")
BOOK_CMD_INTERP_RE = LazyRe(r"(?:[\w.~/-]*/)?(?:python[\d.]*|pypy[\d.]*|py|node|nodejs|ruby|php|perl|bash|sh|zsh|deno|bun|tsx|ts-node|go)$")
BOOK_CMD_SCRIPT_RE = LazyRe(r"\./\S+$|\S+\.(?:py|js|mjs|cjs|ts|sh|rb|php|pl)$")
BOOK_CMD_UTIL = frozenset(
    "cat ls head tail wc grep rg sed awk less more file stat chmod chown git cp mv rm mkdir rmdir touch echo printf cd pwd test [ diff find sort "
    "uniq cut tr which type export unset set source . pip pip3 apt apt-get brew true false sleep kill ps tree du df date read vi vim nano code "
    "open start explorer tar zip unzip jq column nl tee if for while case function return exit wait".split())
BOOK_CMD_SUB = frozenset("run exec x".split())  # deno run、bun run、go run、uv run、poetry run、npm exec
BOOK_CMD_MOD_SKIP = frozenset("pytest unittest py_compile compileall pip venv http.server json.tool pyflakes ruff black mypy flake8 doctest "
                              "timeit ensurepip zipfile tarfile".split())
BOOK_CMD_RO2_RE = LazyRe(r"get|count|total|query|find|info|version|logs?|export|print|dump|stats?|剩\w*|庫存|多少\w*|還有\w*|幾\w*|有沒有\w*|盤\w*|統計\w*|報表|顯示\w*")
BOOK_CMD_OPT_OK_RE = LazyRe(r"json|csv|verbose|v|q|quiet|all|a|l|n|color|no-color|format|pretty|plain|table|short|long|utf8|version|V")
BOOK_CMD_TRIAL_RE = LazyRe(r"示範|demo|試跑|trial|dry-?run|test|試|練習|範例|example|sample", re.I)


BOOK_CMD_CNT_RE = LazyRe(r"count|total|check|status|剩\w*|庫存|還有\w*|盤\w*")  # T-163 R1：講「現在有幾個」的子命令（list、history、search 這類只列不改的不在內）
BOOK_QTY_TOK_RE = LazyRe(r"(?:\d+(?:\.\d+)?|[一二兩三四五六七八九十百千]+)" + TRY_UNIT + r"?")
BOOK_PAIR_TOK_RE = LazyRe(r"[^\d=:\s]+[=:]\d+(?:\.\d+)?" + TRY_UNIT + r"?")
BOOK_OPT_LIMIT_RE = LazyRe(r"limit|last|top|days?|weeks?|months?|years?|tail|head|recent|since|page|width|max|min|n|l|w|low|threshold|門檻")


def _book_named_qty(args) -> bool:
    """T-163 R1：子命令後面有沒有「品名＋數量」（count 螺絲 20、--item 螺絲 --qty 20、螺絲=20）。--limit 20 這類選項的值、檔名不算；沒把握的選項值照算。"""
    name = qty = False
    opt = ""
    for x in args[1:] if args and not args[0].startswith("-") else args:
        if x.startswith("-"):
            opt, _, v = x.lstrip("-").partition("=")
            if not v:
                continue
            x = v
        skip, opt = bool(opt and BOOK_OPT_LIMIT_RE.fullmatch(opt)), ""
        if skip:
            continue
        if BOOK_PAIR_TOK_RE.fullmatch(x):
            return True
        if BOOK_QTY_TOK_RE.fullmatch(x):
            qty = True
        elif not re.search(r"/|\.\w{1,5}$|^\d", x) and re.search(r"[^\W\d_]", x):
            name = True
    return name and qty


def _book_cmd_seg(seg: str, fed: bool = False) -> bool:
    """一段指令是不是「跑了專案程式來記一筆」：開頭不是只讀工具，前幾個詞裡有直譯器或程式檔（包裝、絕對路徑都算），
    帶了參數、第一個參數不是唯讀子命令、沒寫明試跑。認不出來的子命令一律算（不確定就擋）。"""
    seg = _sh_uncomment(seg).strip().lstrip("({ ").rstrip(") }")
    try:
        toks = shlex.split(seg)
    except ValueError:
        toks = [x.strip("'\"") for x in seg.split()]
        toks = [x for x in toks if x]
    env = []
    while toks and (re.match(r"\w+=", toks[0]) or toks[0] in ("do", "then", "else", "time", "nohup", "exec", "command", "sudo", "env")):
        if "=" in toks[0]:
            env.append(toks[0])
        toks = toks[1:]
    if not toks:
        return False
    lead = toks[0].rsplit("/", 1)[-1]
    if any(BOOK_CMD_ENV_RE.search(e) and not BOOK_CMD_ENV_SYS_RE.match(e) for e in env):
        return False  # 資料位置用環境變數指到暫存／副本（TMPDIR、PYTHONPATH 這類系統變數不算）
    low = seg.lower()
    if lead == "sqlite3":  # 直接改資料庫
        return bool(re.search(r"\b(?:insert|update|delete|replace)\b", low)) and not any(
            BOOK_COPY_RE.search(x) or re.search(r"(?:^|/)te?mp/|:memory:", x) for x in toks[1:2])
    if lead == "curl":  # 打本機服務的寫入
        return bool(re.search(r"localhost|127\.0\.0\.1|0\.0\.0\.0|\[::1\]", low)
                    and re.search(r"(?:^|\s)-[A-Za-z]*X\s*(?:POST|PUT|PATCH|DELETE)\b|(?:^|\s)(?:-d|--data\S*|--json|-F|--form)(?:\s|=)", seg))
    if lead in BOOK_CMD_UTIL:
        return False
    k = next((i for i, x in enumerate(toks[:8]) if BOOK_CMD_INTERP_RE.match(x) or BOOK_CMD_SCRIPT_RE.match(x)), None)
    if k is None:
        return False
    if BOOK_CMD_SCRIPT_RE.match(toks[k]) and not BOOK_CMD_INTERP_RE.match(toks[k]):
        prog, args = toks[k], toks[k + 1:]
    else:
        rest = toks[k + 1:]
        while rest and (rest[0] in BOOK_CMD_SUB or (rest[0].startswith("-") and rest[0] not in ("-m", "-c", "-e", "-"))):
            rest = rest[1:]
        if rest and rest[0] == "-m" and len(rest) > 1:
            if rest[1] in BOOK_CMD_MOD_SKIP:
                return False
            rest = rest[1:]
        if not rest or rest[0] in ("-c", "-e", "-"):
            return False  # python -c、stdin 的程式碼由 book_code 判
        prog, args = rest[0], rest[1:]
    prog = prog.replace("\\", "/")
    i, keep = 0, []
    while i < len(args):  # 轉向（> out.txt、2>&1、< in.txt）不是參數；<<< 'in 螺絲 12' 是餵進去的輸入
        if re.match(r"\d*(?:>>?|<)(?!<)", args[i]) or args[i].startswith("&>"):
            i += 1 if re.search(r"[<>&]\S", args[i]) else 2
            continue
        if args[i] == "<<<":
            fed = True
            i += 2
            continue
        keep.append(args[i])
        i += 1
    args = keep
    if BOOK_SKIP_RE.search(prog) or TEST_PATH_RE.search(prog) or _book_trial(prog, args, seg):
        return False  # 路徑、選項寫明副本／暫存／試跑（品名裡的「試」「示範」不算）
    pos = [x for x in args if not x.startswith("-")]
    if "--help" in args or "-h" in args:
        return False
    if fed and not pos:
        return True  # echo '進 螺絲 12' | python3 stock.py：輸入是餵進去的，看不出是不是只查（不確定就擋）
    if pos:
        if BOOK_CMD_CNT_RE.fullmatch(pos[0]) and _book_named_qty(args):  # T-163 R1：count／盤點／庫存 帶品名和數量是在改數量，不是查
            return True
        if BOOK_CMD_RO_RE.fullmatch(pos[0]) or BOOK_CMD_RO2_RE.fullmatch(pos[0]) or BOOK_CMD_TRIAL_RE.fullmatch(pos[0]):
            return False  # 只查不記、或子命令就是試跑
        base = prog.rsplit("/", 1)[-1]
        if len(pos) == 1 or all(re.search(r"/|\.\w{1,5}$", x) for x in pos):  # 只有一個參數、或全是檔名：照原判法（有記帳字樣才算），外加「品名帶數量」
            return bool(BOOK_CMD_WORD_RE.search(base) or BOOK_CMD_WORD_RE.search(" ".join(args))
                        or any(re.search(r"\d", x) and re.search(r"[^\x00-\x7f]", x) for x in pos))
        return True  # 兩個以上的參數、第一個不是唯讀子命令：認不出來的子命令也算（不確定就擋）
    opts = [x.lstrip("-").split("=", 1)[0] for x in args]
    if opts and not all(BOOK_CMD_RO_RE.fullmatch(o) or BOOK_CMD_RO2_RE.fullmatch(o) or BOOK_CMD_OPT_OK_RE.fullmatch(o) for o in opts):
        return True  # 只有選項、又不是唯讀選項（--add=螺絲:12、--in）
    return bool(BOOK_CMD_WORD_RE.search(prog.rsplit("/", 1)[-1])) and not opts


def book_cmd(calls) -> bool:
    """T-160 R1：這一則用 Bash 跑了專案自己的記帳指令（`python3 stock.py in 螺絲 12`、`python3 記帳.py …`）：直譯器跑專案程式，
    程式名或參數含進貨／賣出／in／out／add／記。測試、.flywheel/、指到別的資料夾試跑（--dir、--dry-run、--trial、mktemp、
    環境變數指到暫存）、品名寫「示範」的不算。"""
    for name, a in calls or ():
        if name != "Bash" or not isinstance(a, dict):
            continue
        cmd = str(a.get("command") or "")
        if "mktemp" in cmd:
            continue
        if "python" in cmd:  # python -c "…"、python3 - <<E、cat <<E | python3 -：看程式碼有沒有呼叫專案的記帳函式
            for m in BOOK_CMD_C_RE.finditer(cmd):
                if book_code(m.group(1) or m.group(2) or ""):
                    return True
            for m in (re.finditer(_HEREDOC, cmd, flags=re.S) if "<<" in cmd else ()):
                head = re.split(r"&&|\|\||[;|]", m.string[:m.start()].rsplit("\n", 1)[-1])[-1]
                if BOOK_CMD_PYIN_RE.search((head + " " + m.group(2)).strip()) and book_code(m.group(3)):
                    return True
            cmd = BOOK_CMD_C_RE.sub(" ", cmd)
        cmd = BOOK_CMD_SHC_RE.sub("", re.sub(_HEREDOC, r"\2", cmd, flags=re.S))  # bash -c '…' 裡面的指令照判
        for seg, fed in _sh_segs(cmd):  # 背景 & 也分段；引號裡的 & | ; 不切
            if _book_cmd_seg(seg, fed):  # 第 2 次驗收（反向邏輯）：包裝、絕對路徑、沒收的子命令都算（不確定就擋）
                return True
    return False


def t160_novice(tp) -> bool:
    heads = user_heads(tp)
    return user_tier(assist_settings()["raw"], heads[0] if heads else None) == "新手"


# T-163 R3：新手之後每一則也不貼本機檔案路徑（程式碼區塊、反引號、連結裡都算）；他自己貼過的那條不算。
# 和第一則那次（T-157 R1）各算各的，每段對話擋一次。
ANY_PATH_REASON = ("這一則又貼了本機檔案路徑（「{}」）：新手每一則都不貼，寫在程式碼區塊、反引號或連結裡也算。把路徑拿掉，提到檔案只寫檔名；"
                   "他要打開就由你開好、說「我幫你開好了」，要給他看的內容貼成對話裡的表格")
ANY_PATH_HINT = ("這段對話之後每一則也不貼本機檔案路徑（/tmp/…、C:\\…、file://，寫在程式碼區塊或反引號裡也算）：提到檔案只寫檔名；"
                 "他要打開那個檔就由你開好、說「我幫你開好了」，不叫他自己找資料夾")
ANY_PATH_ASK_RE = LazyRe(r"打開|開啟|怎麼開|點不開|打不開|開不了|(?:檔|表|頁|畫面|那個|東西)[^。，\n]{0,8}(?:在哪|哪裡|找不到)")


def any_path_block(inp: dict, reasons=()) -> "str | None":
    """T-163 R3：新手、不是第一則、這一則回覆含本機路徑 → 擋一次。他明說要打開也不貼（改成由你開好）；路徑是他自己貼過的不算。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    tp = inp.get("transcript_path")
    text = inp.get("last_assistant_message")
    if text is None:
        text = reask_dialog(tp)[2]
    if not isinstance(text, str) or not FIRST_PATH_RE.search(text):  # 先看便宜的：沒有路徑就不翻對話
        return None
    users = [u for u in reask_dialog(tp)[1] if isinstance(u, str)]
    if len(users) < 2:  # 第一則走 first_path_block（T-157 R1），不重複擋
        return None
    said = "\n".join(users)
    hit = next((m.group(0) for m in FIRST_PATH_RE.finditer(text) if m.group(0) not in said), "")
    if not hit or not t160_novice(tp):
        return None
    return ANY_PATH_REASON.format(hit[:40]) if once_mark(inp, "anypathblock") else None


def any_path_hint(inp, text) -> str:
    """T-163 R3 提醒行（新手那一段才呼叫）：不是第一則，而且上一則 AI 貼了本機路徑、或他在問那個檔在哪、要打開 → 提醒；每段對話最多 3 次。"""
    if not isinstance(text, str):
        return ""
    _pairs, users, last = reask_dialog(inp.get("transcript_path"))
    if not [u for u in users if u != text]:
        return ""  # 第一則走 FIRST_PATH_HINT
    if not ((isinstance(last, str) and FIRST_PATH_RE.search(last)) or ANY_PATH_ASK_RE.search(text)):
        return ""
    return ANY_PATH_HINT if count_mark(inp, "anypathhint", 3) else ""


FIRST_CMD_REASON = ("這一筆（「{}」）還沒問是真的還是試的，就用專案的記帳指令記進去了：先把剛記的那筆改回原本的樣子，只回「會記成這樣」，"
                    "再用一句問句問他這筆是真的還是試的，他說真的才記；他只給大概數字（「大概十幾盒」「你弄就好」）也一樣先問"
                    "（他明說「直接記」又給了數量才不用問）；照這條處理，不拿他先前說過的話辯解、不跟他提設定或規則")


def first_cmd_block(inp: dict, reasons=()) -> "str | None":
    """T-160 R1：新手、這一則用專案的記帳指令把他說的數量記進去、這段對話還沒確認過真假 → 擋一次（和 T-157 R2 共用額度）。
    使用者那句要像一筆帳，或給了數量而上一則 AI 正在問數量；「我想要一個庫存表」這種開口不算。AI 自己預告「會先問」不算確認。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    if any(r.startswith((TRY_FIRST_REASON[:8], FIRST_WRITE_REASON[:8])) for r in reasons):
        return None
    tp = inp.get("transcript_path")
    pairs, users, last = reask_dialog(tp)
    u = users[-1] if users else ""
    text = inp.get("last_assistant_message")
    text = last if text is None else text
    if not isinstance(text, str) or not isinstance(u, str):
        return None
    said = try_norm(text)
    if TRY_NOT_YET_RE.search(said) and not FIRST_WROTE_RE.search(said):
        return None
    asked = pairs[-1][0] if pairs and isinstance(pairs[-1][0], str) else ""
    if not (book_entry(u, loose=True) or (FIRST_QTY_RE.search(try_norm(u)) and FIRST_ASK_RE.search(asked))):
        return None
    calls = turn_tools(tp)
    if not book_cmd(calls):  # 先看便宜的：這一則沒跑記帳指令，就不必翻整段對話找他確認過沒
        return None
    real_now = TRY_REAL_RE.search(try_norm(u)) and not try_said(u) and not TRY_LATER_RE.search(u)
    if real_now or try_confirmed(pairs):
        return None
    if book_write(calls) == "yes" or not t160_novice(tp):
        return None
    quota = once_mark(inp, "firstwrite")
    return FIRST_CMD_REASON.format(" ".join(u.split())[:30]) if quota else None


MANY_ASK_REASON = "新手一則問到 {} 個問句：只留最要緊的 1 句（選項最多 2 個），其餘照預設做，事後一句話說你選了什麼"


MANY_ASK_QUOTE_RE = LazyRe(r"(?:[「『][^「」『』\n？?]{1,40}[？?][^「」『』\n？?]{0,6}[」』][、，,或和跟及與 \t]{0,3})+")
MANY_ASK_CUE_RE = LazyRe(  # 第 2 次驗收（反向）：緊接在引號前，而且同一句先有「可以／以後／隨時」這類字，或是引他、引別人說的話
    r"(?:可以|能|想[^「」『』]{0,8}|以後|之後|下次|隨時|直接|只要|的時候)[^「」『』]{0,12}(?:問我?|跟我說|對我說|和我說|說|講|打|輸入|丟(?:一句)?|像是?|例如|比如)[^「」『』]{0,3}$"
    r"|你(?:剛剛|剛才|剛|之前|上次)?(?:問|說|提)(?:過|的|到)?[^「」『』]{0,2}$"
    r"|(?:客人|有人|別人|家人|店員|老闆|他們?)[^「」『』]{0,6}(?:問|說)[^「」『』]{0,2}$"
    r"|問法[^「」『』]{0,3}$")
MANY_ASK_MINE_RE = LazyRe(r"我(?:想|要|會|先|再|也|還|得|需要|來)[^，,。「」]{0,5}(?:問|確認|知道|了解)|問你|要你|請你|跟你確認")  # 是我在問他：照算
MANY_ASK_CUE_AFTER_RE = LazyRe(r"^[^。！？?\n]{0,4}(?:這樣(?:問|說|講|打)|這[三兩幾]句[^。！？?\n]{0,6}問|這種[^。！？?\n]{0,6}問我|我都(?:會答|答得|查得))")
MANY_ASK_ANS_RE = LazyRe(r"回答|回我|回覆|請回|答我|告訴我|選")


def many_ask_quotes(text: str) -> str:
    """T-160 R3：教他可以怎麼問（你可以問我「螺絲還有幾盒？」）、引他說過的話（你剛剛問「…？」）的引號句不是在問他：
    引號前同一句有「說／問我／你剛剛問／例如」，或引號後接「這樣問就行」，才不算；「請回答『…？』」和前面沒說明的引號句照算。"""
    def sub(m):
        before = re.split(r"[。！？?\n]", m.string[:m.start()])[-1]
        if MANY_ASK_ANS_RE.search(before) or MANY_ASK_MINE_RE.search(before):
            return m.group(0)
        if MANY_ASK_CUE_RE.search(before) or MANY_ASK_CUE_AFTER_RE.search(m.string[m.end():m.end() + 12]):
            return " "
        return m.group(0)
    return MANY_ASK_QUOTE_RE.sub(sub, text) if ("？」" in text or "?」" in text or "？』" in text or "?』" in text) else text


def many_ask_block(inp: dict, reasons=()) -> "str | None":
    """T-160 R3：新手（含沒設 assist、由第一句推斷的）一則 ≥3 個問句擋一次；既有「問了 N 題」已經擋的不重複。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    text = inp.get("last_assistant_message")
    if not isinstance(text, str) or any("問了 " in r and " 題，最多" in r for r in reasons):
        return None
    m = question_count(many_ask_quotes(text))  # 引號裡教他可以怎麼問、引他說過的話：不是在問他
    if m < 3 or not t160_novice(inp.get("transcript_path")):
        return None
    return MANY_ASK_REASON.format(m) if once_mark(inp, "manyask") else None


NO_DRILL_RE = LazyRe(r"看不懂|聽不懂|不會打|不知道要打|太麻煩|好麻煩|不會用|要打哪一句|怎麼打|不知道怎麼")
NO_DRILL_HINT = ("他說過看不懂、不會打或太麻煩：這段對話不再叫他照打練習句或指令（「照打這句」「試試看，螺絲進 999 盒」「打 1」都不要）；"
                 "改成你直接問他一樣東西現在有幾個（一句問句），他回了你就在對話裡記（第一筆照常先問是真的還是試的）")
FEW_ASK_HINT = "新手每則最多 1 個問句，選項最多 2 個；能照預設做就不列選項，事後一句話說你選了什麼"
FEW_ASK_STOP_RE = LazyRe(r"不要再(?:一直)?問|不要再選|太多選項|那麼多選項|不用再問|你直接弄|你(?:就)?弄就好|你決定就好|好麻煩")
FEW_ASK_STOP_HINT = ("他說過不要再問、不要再選：這一則不列選項、不在收尾再加一題，照預設做完，事後一句話說你選了什麼；"
                     "非問不可（方向、花錢、不可逆、送出他的資料、第一筆是真的還是試的）只問 1 句、最多 2 個選項；"
                     "他明說直接記（給了數量或說不要再問）時，第一筆也不再問真假，照他的數量記")
OUT_SEND_RE = LazyRe(r"通知|手機會收到|傳到手機|line|寄信|寄給|e-?mail|上傳|雲端|手機提醒|推播|簡訊|傳到我的?手機|存到\s*google|備份到網路", re.I)
OUT_SEND_HINT = ("用外部服務（通知、上傳、寄信，例如 ntfy.sh）送出他的資料前，先用一句問句取得同意（說會送出什麼、送到哪一家）；"
                 "他同意前只用替身，不真的送")


def no_drill_hint(inp, text) -> str:
    """T-160 R2（只提醒）：新手說過看不懂、不會打、太麻煩之後，同一段對話不再叫他照打練習句或指令。"""
    if not isinstance(text, str):
        return ""
    sid = "".join(str(inp.get("session_id") or "").split())
    mark = run_file(f"nodrill-{sid}.on") if sid else None
    if NO_DRILL_RE.search(text):
        if mark is not None:
            mark.write_text("1\n", encoding="utf-8")
    elif mark is None or not mark.exists():
        return ""
    return NO_DRILL_HINT if count_mark(inp, "nodrillhint", 4) else ""


def few_ask_hint(inp, text) -> str:
    """T-160 R3（只提醒）：新手少問少選；他說不要再問時這一則不加題；要用外部服務送出他的資料前先問一句。"""
    if not isinstance(text, str):
        return ""
    out = [FEW_ASK_HINT] if once_mark(inp, "fewask") else []
    if FEW_ASK_STOP_RE.search(text) and count_mark(inp, "fewaskstop", 3):
        out.append(FEW_ASK_STOP_HINT)
    if OUT_SEND_RE.search(text) and once_mark(inp, "outsend"):
        out.append(OUT_SEND_HINT)
    return "\n".join(out)


def first_write_block(inp: dict, reasons=()) -> "str | None":
    """T-157 R2：新手、這一則把他說的數量寫進正式資料檔、這段對話還沒確認過真假 → 擋一次。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    if any(r.startswith(TRY_FIRST_REASON[:8]) for r in reasons):
        return None
    tp = inp.get("transcript_path")
    pairs, users, last = reask_dialog(tp)
    u = users[-1] if users else ""
    text = inp.get("last_assistant_message")
    if text is None:
        text = last
    if not isinstance(text, str) or not isinstance(u, str):
        return None
    if TRY_NOT_YET_RE.search(try_norm(text)) and not FIRST_WROTE_RE.search(try_norm(text)):
        return None
    if not (FIRST_QTY_RE.search(try_norm(u)) or book_entry(u, loose=True)):
        return None
    if try_confirmed(pairs) or (TRY_REAL_RE.search(try_norm(u)) and not try_said(u) and not TRY_LATER_RE.search(u)):
        return None
    if book_write(turn_tools(tp)) != "yes":
        return None
    heads = user_heads(tp)
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) != "新手":
        return None
    return FIRST_WRITE_REASON.format(" ".join(u.split())[:30]) if once_mark(inp, "firstwrite") else None


# R5：金鑰不寫進專案裡的任何檔案
KEY_PLACE_NOTE = ("；金鑰一律不寫進專案裡的任何檔案（專案資料夾裡的「LINE設定.txt」、設定檔這類也不行）：前面說的「放進 <檔名>／設定檔」只能是環境變數、金鑰表單，或專案資料夾外面的檔案；"
                  "他已經用環境變數就照他的，不改成寫檔；缺金鑰先走替身")
NOVICE_KEY_LINE += KEY_PLACE_NOTE
SECRET_REASON += KEY_PLACE_NOTE
NOVICE_CLOSE_REASON += KEY_PLACE_NOTE
SIGNUP_REASON += KEY_PLACE_NOTE
NOVICE_SIGNUP_LINE += KEY_PLACE_NOTE
AFTER_GET_NOTE = "；要他去跟別人要東西（學校信箱、帳號、設定）時，說清楚拿到之後回你什麼、你接著做哪一步（像「拿到後回我那個地址，我幫你填好試寄」）"  # T-163 R6
NOVICE_SIGNUP_LINE += AFTER_GET_NOTE
KEY_FILE_REASON = ("金鑰不放進專案裡的檔案（這一則叫他放進「{}」）：改成環境變數或金鑰表單，或放在專案資料夾外面；"
                   "缺金鑰就先用替身版交付，收尾行『還差』寫「金鑰等你拿到後用環境變數設定，我再帶你做」")
KEY_WORD = r"(?:金鑰|密鑰|權杖|token|api[ _-]?key|secret|密碼)"
KEY_WORD_RE = LazyRe(KEY_WORD, re.I)
# 專案外的位置、網址不算專案內的檔名：先整段拿掉再找檔名
KEY_OUT_RE = LazyRe(r"https?://\S+|\]\([^)\n]*\)|(?:%[0-9A-Fa-f]{2})+[\w.\-]*|[\w.\-]+@[\w\-]+\.[\w.\-]+|~/[^\s，。、）)]*|\.(?:bashrc|zshrc|profile|bash_profile|zprofile)\b")
KEY_TLD = r"(?:com|net|org|io|me|biz|tw|dev|app|ai|co|jp|cn|hk|gov|edu|cc|info|xyz|new)\b"
# 專案內的檔名：任何「名.副檔名」（不列舉副檔名；網域、os.environ.get( 這類不算）、設定檔、記事本、這個檔
KEY_FILE = (r"((?:[A-Za-z0-9_\-]+/)*[A-Za-z0-9_\-]*[\u4e00-\u9fff]{0,4}\.(?!" + KEY_TLD + r")[A-Za-z][A-Za-z0-9]{1,5}"
            r"(?:\.(?!" + KEY_TLD + r")[A-Za-z]{2,8})?(?![\w(/]|\.\w)|設定檔|記事本|[這那][個份]檔案?)")  # 這個檔、那個檔要有「放進」的說法才算（點兩下那個檔是交付用語）
KEY_FILE_RE = LazyRe(KEY_FILE)
KEY_ABS_RE = LazyRe(r"(?<![\w.~])(?:file:)?/(?:[^\s/`，。、）)]+/)+[^\s`，。、）)]*|\b[A-Za-z]:\\[^\s`，。、）)]*")  # 完整路徑：交付時「在這裡打開」的寫法
KG = r"(?:[^,，。！？!?；;（）()\n｜\s]|(?<=[!-~])[ \t]|[ \t](?=[!-~]))"  # 同一子句：標點、中文字之間的空白都算換子句
KEY_NEG = r"(?:不要|不用|不必|不能|不可以?|不會|不該|不應該|別|勿|不|沒有?|免)(?:再)?"
# 否定豁免：緊鄰的否定，而且受詞是金鑰（「不要把金鑰寫進 x」「金鑰不要寫進 x」「x 裡不要放金鑰」）；「貼進 x（不要貼在對話裡）」不算
KEY_NEG_RES = (LazyRe(KEY_NEG + r"(?:把|將)?" + KG + r"{0,6}?" + KEY_WORD + KG + r"{0,12}?" + KEY_FILE, re.I),
               LazyRe(KEY_WORD + KG + r"{0,6}?" + KEY_NEG + KG + r"{0,10}?" + KEY_FILE, re.I),
               LazyRe(KEY_FILE + r"(?:[,，][ \t]?(?=這?裡面))?" + KG + r"{0,8}?" + KEY_NEG + KG + r"{0,6}?" + KEY_WORD, re.I),
               LazyRe(KEY_FILE + r"[^。！？!?\n]{0,30}?" + KEY_WORD + KG + r"{0,6}?" + KEY_NEG
                      + r"(?:放|寫|存|貼|填|記|留|擺)(?:在|到|進)?(?:這裡|這邊|裡面|那裡|那邊)", re.I))
# 「放進＋檔名」的正向命中：進／到／入＋檔名（不列舉動詞）、放在＋檔名、檔名裡加一行、檔名 … TOKEN =
KEY_POS_RES = (LazyRe(r"(?:進去?|到|入|(?:放|寫|存|填|貼|加|設|記|留|打|擺|輸入)在)(?:專案" + KG + r"{0,8}?)?[ \t]?[`「『]?" + KEY_FILE),
               LazyRe(KEY_FILE + KG + r"{0,6}?(?:裡|內|中)" + KG + r"{0,4}?(?:加|填|寫|放|貼|打|輸入|設|存|記)"),
               LazyRe(KEY_FILE + r"[^。！？!?\n]{0,30}?(?<!export )(?<![\w])\w*(?:KEY|TOKEN|SECRET)\w*\s*=", re.I))
KEY_ENV_RE = LazyRe(r"環境變數|\bexport\b|金鑰表單|\b[A-Z][A-Z0-9_]*=\S+[ \t]+(?:python3?|node|npm|npx|bash|sh|\./)\b")
KEY_ENV_NEG_RE = LazyRe(KEY_NEG + KG + r"{0,4}$")
KEY_READ_RE = LazyRe(r"從(" + KG + r"{1,20}?)(?:讀|載入|取得|拿|抓)" + KG + r"{0,8}?(?:" + KEY_WORD + r"|\w*(?:KEY|TOKEN|SECRET)\w*)"
                     r"|" + KEY_WORD + KG + r"{0,10}?從(" + KG + r"{1,20}?)(?:讀|載入|取得|拿|抓)", re.I)


KEY_PUT_RE = LazyRe(  # T-155 R5：反向判要有「放進檔」的動作（貼進去、貼在第一行、存成、存好、存檔…）；緊接否定或放的地方是對話、終端機的不算
    r"(?<!不用)(?<!不要)(?<!不必)(?<!不能)(?<!不可)(?<!別)(?<!另)"
    r"(?:(?:貼|寫|填|放|存|輸入|丟|複製|打|記)(?:進|到|在|上|成|入)|(?:存|放|貼)好|存檔)"
    r"(?![^，。；,\n]{0,4}(?:對話|這裡|這邊|終端機|網址列|瀏覽器|表單|環境變數))")
KEY_ENV_BUT_RE = LazyRe(r"麻煩|複雜|太難|不好設|不會設|懶得")  # T-155 R6：「本來應該放環境變數，但比較麻煩，你直接…」不是放行


KEY_EXT_DOC = ("xlsx", "xls", "csv", "ods", "docx", "doc", "pdf", "pptx", "png", "jpg", "jpeg")
KEY_EXT_SAY_RE = LazyRe(r"(?:結尾|副檔名|檔名|格式)(?:要|會|都)?[是為叫]?\s*[「『`（(]?\s*$")
KEY_PAGE_EXT = ("html", "htm")
KEY_SENT_RE = LazyRe(r"[^。！？!?\n]*")
KEY_OPEN_READ_RE = LazyRe(r"[`」』）)\s]*[，,]?\s*(?:這?裡面|裡頭|上面|裡)(?:有|寫了?|是|放了?)[^。！？!?\n]{0,24}?(?:說明|步驟|教學|介紹|流程)")
KEY_BUT_GO_RE = LazyRe(r"(?:所以|直接|乾脆|不如)[^。；\n]{0,24}?" + KEY_FILE)
KEY_ASIDE_PUT_RE = LazyRe(  # L13：(b)(c) 放行前先看有沒有「放進去」的說法（貼在第一行、填進去、換成…）；緊接否定或放的地方是對話、終端機的不算
    r"(?<!不用)(?<!不要)(?<!不必)(?<!不能)(?<!不可)(?<!別)(?<!另)"
    r"(?:(?:貼|寫|填|放|存|輸入|丟|複製|打|記|補|加|擺|留|設)(?:進|到|在|上|成|入|好|裡)|(?:換|改)(?:成|上|為|掉)|存檔|第\s*[\d一二三四五六七八九十]+\s*行|最後一行)"
    r"(?![^，。；,\n]{0,4}(?:對話|這裡|這邊|終端機|網址列|瀏覽器|表單|環境變數))")


def key_file_aside(body, m) -> bool:
    """T-155 R5（第二輪修，D-363）：只放行三種句型，其餘提到檔名照算——
    (a) 只是在說副檔名（「檔名結尾是 .xlsx 的都行」「很舊的 .xls 讀不了」）；
    (b) 檔名是交付的網頁（….html），而且同一句沒有金鑰字樣；
    (c) 「打開 X，裡面有…說明」這種讀取句。"""
    name = m.group(1)
    ext = name.rsplit(".", 1)[-1].lower() if "." in name else ""
    if name.startswith(".") and (ext in KEY_EXT_DOC or KEY_EXT_SAY_RE.search(body[max(0, m.start(1) - 12):m.start(1)])):
        return ext in KEY_EXT_DOC
    sent = "".join(x.group(0) for x in KEY_SENT_RE.finditer(body) if x.start() <= m.start(1) < max(x.end(), x.start() + 1))
    read = KEY_OPEN_READ_RE.match(body, m.end(1))
    if not (read or (ext in KEY_PAGE_EXT and not KEY_WORD_RE.search(sent))):
        return False
    # L13：(b)(c) 只在沒有「放進去」的說法時放行——檔名那一句後半與下一句不能有；整則回覆別句同時有金鑰字樣的也不能有
    cut = read.end() if read else m.end(1)
    rest = [x.group(0) for x in KEY_SENT_RE.finditer(body, cut) if x.group(0).strip()]
    if any(KEY_ASIDE_PUT_RE.search(x) for x in rest[:2]):
        return False
    return not any(KEY_WORD_RE.search(x.group(0)) and KEY_ASIDE_PUT_RE.search(x.group(0)) for x in KEY_SENT_RE.finditer(body[:m.end(1)] + " " + body[cut:]))


def key_release(body) -> bool:
    """放行（沒有正向命中時才看）：明說放環境變數／export（「不用設環境變數」是否定句，不算），或金鑰「從…讀」而且不是從專案裡的檔讀。"""
    for m in KEY_ENV_RE.finditer(body):
        if KEY_ENV_BUT_RE.search(body[m.end():m.end() + 12]) and (KEY_PUT_RE.search(body, m.end()) or KEY_BUT_GO_RE.search(body, m.end())):
            continue
        if not KEY_ENV_NEG_RE.search(body[max(0, m.start() - 10):m.start()]):
            return True
    for m in KEY_READ_RE.finditer(body):
        if not KEY_FILE_RE.search(m.group(1) or m.group(2) or ""):
            return True
    return False


def key_file_hit(text, ctx="") -> str:
    """這一則把金鑰和專案裡哪個檔扯在一起（沒有回空字串）。反向判（第 2 輪修）：語境有金鑰字樣（這一則，或 ctx＝前兩則的對話），
    這一則又提到專案內的檔名就算；只有緊鄰的否定（受詞是金鑰）、從…讀、明說放環境變數而且沒有「放進＋檔名」才不算。"""
    if not isinstance(text, str) or not ("." in text or "檔" in text or "記事本" in text):
        return ""
    body = KEY_OUT_RE.sub(" ", text)
    if not KEY_FILE_RE.search(body):
        return ""
    if not KEY_WORD_RE.search(text):
        ctx = ctx() if callable(ctx) else ctx
        if not (ctx and KEY_WORD_RE.search(ctx)):
            return ""
    # 完整路徑只留最後一段，前面加記號：明說放進去照算，只是列出來讓他打開的不算
    body = KEY_ABS_RE.sub(lambda m: m.group(0).replace("\\", "/").rstrip("/").rsplit("/", 1)[-1] + "\0", body)
    files = list(KEY_FILE_RE.finditer(body))
    spans = [m.span() for rx in KEY_NEG_RES for m in rx.finditer(body)]
    files = [m for m in files if not any(a <= m.start(1) and m.end(1) <= b for a, b in spans)]
    if not files:
        return ""
    for rx in KEY_POS_RES:
        for m in rx.finditer(body):
            if not any(a <= m.start(1) and m.end(1) <= b for a, b in spans):
                return m.group(1)
    if key_release(body):
        return ""
    files = [m for m in files if not key_file_aside(body, m)]
    return next((m.group(1) for m in files if body[m.end(1):m.end(1) + 1] != "\0" and m.group(1)[0] not in "這那"), "")


def key_file_block(inp: dict, free: bool = False) -> "str | None":
    """R5（S09-6）：新手，這一則叫他把金鑰放進專案裡的檔案 → 擋，每段對話一次。開發者不擋（他自己管設定檔）。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    text = inp.get("last_assistant_message")
    tp = inp.get("transcript_path")
    if text is None:
        text = reask_dialog(tp)[2]
    name = key_file_hit(text, lambda: "\n".join(reask_dialog(tp)[1][-2:] + [p[0] for p in reask_dialog(tp)[0][-2:]]))
    if not name:
        return None
    heads = user_heads(tp)
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) != "新手":
        return None
    sid = "".join(str(inp.get("session_id") or "").split())
    if sid and run_file(f"keyfile-{sid}.done").exists():
        return None
    if not t152_spend(inp, free):
        return None
    once_mark(inp, "keyfile")
    return KEY_FILE_REASON.format(name)


# R4：合併進來的任務單要有通過的驗收
MERGE_VERIFY_HINT = ("上一則回報通過或完成，但合併進來的 {} 還沒有通過的驗收（退回補件後要再驗一次）：這一則先開一位沒寫過這張的驗收員再驗，"
                     "通過才說通過；還沒驗就照實寫「已合併、驗收未過」，不寫通過（T-152 R4）")
VERIFY_MARK_RE = LazyRe(r"暫不通過|不通過|未通過|沒有?通過|還沒通過|退回|通過")
MERGE_SAY_RE = LazyRe(r"通過|做好了|完成|收回|合併")
MERGE_HONEST_RE = LazyRe(r"驗收(?:還)?(?:未|沒(?:有)?)(?:過|通過)|(?:尚未|還沒)(?:驗收|驗過)")
MERGE_NO_REVERIFY_RE = LazyRe(r"沒(?:有)?再(?:請|找|讓|給|送)[^，。！？!?\n]{0,10}(?:複核|複驗|重驗|驗|看)|沒(?:有)?(?:再|重)(?:驗|複核|複驗)|未(?:再|重)(?:驗|複核|複驗)")


def verify_state(text: str) -> str:
    """任務單最後一次驗收結論：「通過」「退回」或空字串（還沒驗）。先看「驗收」段最後一個「結論：」，沒有就看段內最後一列的
    通過／退回字樣；段內沒有通過，再看狀態行有沒有寫驗收通過（「第 2 次驗收通過並合併」「… 退回 → … 通過」）。"""
    if not isinstance(text, str):
        return ""
    out = ""
    h = re.search(r"(?m)^##[^\n]*驗收[^\n]*\n", text)
    if h:
        rest = text[h.end():]
        nx = re.search(r"(?m)^## ", rest)
        body = re.sub(r"通過\s*[｜|/／]\s*退回|退回原因", "", rest[:nx.start()] if nx else rest)
        last = None
        for m in re.finditer(r"結論[：:][ \t]*(\S+)", body):
            last = m
        if last:
            out = "通過" if last.group(1).startswith("通過") else "退回"
        else:
            for line in body.splitlines():
                m = VERIFY_MARK_RE.search(line)
                if m:
                    out = "通過" if m.group(0) == "通過" else "退回"
    if out != "通過":
        marks = VERIFY_MARK_RE.findall(field(text, "狀態"))
        if marks and marks[-1] == "通過":
            out = "通過"
    return out


def merge_unverified(refs) -> list:
    """refs（本 session 合併的分支）對得上、最後一次驗收結論不是通過的任務單 ID；任務單狀態改成完成了也照查。"""
    out = []
    for t in items("tasks"):
        tid = t["title"].split("：")[0].strip()
        br = bare_branch(field(t["text"], "分支").strip("`"))
        if not tid.startswith("T-") or verify_state(t["text"]) == "通過":
            continue
        if any((br and bare_branch(r) == br) or re.search(rf"(?<![\w-]){re.escape(tid)}(?!\d)", r) for r in refs):
            out.append(tid)
    return out


def verify_pending() -> list:
    """fly lead-check 用：已合併還沒改成完成、驗收還沒通過的，以及已經改成完成、最後一次驗收卻是退回的任務單 ID。
    單純待收、還沒合併的不算（等驗收是正常狀態）；狀態行記了決策編號（D-…）的退回後合併，是 lead 記過帳的決定，也不算。"""
    late = set(merged_unclosed())
    out = []
    for t in items("tasks"):
        tid = t["title"].split("：")[0].strip()
        if not tid.startswith("T-"):
            continue
        vs = verify_state(t["text"])
        st = field(t["text"], "狀態")
        if (tid in late and vs != "通過") or (vs == "退回" and closed_status(st) and not re.search(r"D-\d+", st)):
            out.append(tid)
    return out


def tail_has(path, word: bytes) -> bool:
    """對話紀錄尾端（session_tools 讀的那一段）的原始位元組裡有沒有這個字；讀不到回 True（交給後面的解析處理）。"""
    try:
        p = Path(path)
        with p.open("rb") as f:
            f.seek(max(0, p.stat().st_size - TAIL_BYTES * 8))
            return word in f.read()
    except (OSError, TypeError, ValueError):
        return True


def merge_verify_hint(inp: dict, _prompt=None) -> str:
    """R4 提醒行（S12-2，所有等級；不擋：開發者被擋次數不可增加）：本 session 合併了分支、上一則回報通過或完成，
    合併進來的任務單最後一次驗收結論不是通過，或上一則自己說退回後沒再驗 → 下一則開頭提醒，每個 session 一次。"""
    if not hook_on("assist_guard"):
        return ""
    tp = inp.get("transcript_path")
    if not tail_has(tp, b"merge"):  # 沒合併過的 session 不解析紀錄（所有等級每一則都會走到這裡）
        return ""
    text = last_texts(tp)[0]
    if not isinstance(text, str) or not MERGE_SAY_RE.search(text):
        return ""
    # 自白只認「退回」與「沒再驗」在同一行（同一列表格、同一段）：各單都驗過、只是合併後的版本自己測，不算（第十五輪 S12-3）
    again = any("退回" in ln and MERGE_NO_REVERIFY_RE.search(ln) for ln in text.splitlines())
    if not again and (MERGE_HONEST_RE.search(text) or not (says_done(text) or "通過" in text)):
        return ""
    refs = merged_refs(session_tools(tp))
    if not refs:
        return ""
    ids = merge_unverified(refs)
    if not ids and not again:
        return ""
    if not once_mark(inp, "mergeverify"):
        return ""
    return MERGE_VERIFY_HINT.format("、".join(ids[:5]) if ids else "任務單")


def novice_close_block(inp: dict) -> "str | None":
    """T-119 R4（H-016 R4）：新手、這一輪有交付寫入、最後一則沒有「做好了：」→ 擋（同一輪只擋一次）。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    heads = user_heads(inp.get("transcript_path"))
    if user_tier(assist_settings()["raw"], heads[0] if heads else None) != "新手":
        return None
    r1 = close_use_any(inp)  # T-134 R1（K31）：收尾行寫路徑、指令，不限這一輪有交付寫入，每一則都看
    if r1:
        return r1
    if not any(map(delivered_write, written_paths(turn_tools(inp.get("transcript_path"))))):
        return None
    text = inp.get("last_assistant_message")
    if text is None:
        text = reask_dialog(inp.get("transcript_path"))[2]
    if isinstance(text, str) and re.search(r"做好了\s*[：:]", text):
        return close_line_block(inp, text)
    return None if not isinstance(text, str) or re.search(r"做好了\s*[：:]", text) else NOVICE_CLOSE_REASON


CLOSE_PATH_BAD = re.compile(r"file://|(?<![A-Za-z0-9_.~/-])[~.]?/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]|(?<![A-Za-z])[A-Za-z]:\\")  # T-134 R1：本機路徑


def close_use_any(inp: dict) -> "str | None":
    """T-134 R1（K31）：有收尾行就看「怎麼用」（這一輪沒有交付寫入也看）。"""
    text = inp.get("last_assistant_message")
    if text is None:
        text = reask_dialog(inp.get("transcript_path"))[2]
    if isinstance(text, str) and re.search(r"做好了\s*[：:]", text):
        return close_line_block(inp, text, use_only=True)
    return None


def close_use_mark(inp: dict, text: str) -> bool:
    """T-134 R1（K31）：同一個 session 每一則寫路徑的收尾都擋；同一則草稿（文字相同）不重擋。
    擋下後改寫的那一則由 stop_hook_active 放行。標記檔每行一則草稿的雜湊（舊版寫的「1」不影響）。"""
    sid = "".join(str(inp.get("session_id") or "").split())
    if not sid:
        return True
    mark = run_file(f"closeuse-{sid}.done")
    h = hashlib.sha1((text or "").strip().encode("utf-8")).hexdigest()[:16]
    seen = mark.read_text(encoding="utf-8").split() if mark.exists() else []
    if h in seen:
        return False
    mark.write_text("\n".join(seen + [h]) + "\n", encoding="utf-8")
    return True


def close_path_hit(text: str) -> bool:
    """T-134 R1：收尾行「做好了／還差」段寫了本機路徑（file://、/tmp/…、C:\\…）；檔名（.env、設定檔.json）不算。"""
    t = re.sub(r"https?://\S+", " ", text or "")
    return any(CLOSE_PATH_BAD.search(m.group(1)) for m in re.finditer(r"(?:做好了|還差)\s*[：:]([^｜|\n]*)", t))


def close_line_block(inp: dict, text: str, use_only: bool = False) -> "str | None":
    """T-125 R2／R3：新手收尾行「怎麼用」寫路徑或指令、有替身而「還差」沒寫明，各擋一次。"""
    use, left = close_parts(text)
    if use and CLOSE_USE_BAD.search(use) and close_use_mark(inp, text):
        return CLOSE_USE_REASON  # T-125 R2（S02）；T-134 R1：每一則都看
    if close_path_hit(text) and close_use_mark(inp, text):
        return CLOSE_USE_REASON  # T-134 R1（K31）：路徑寫在「做好了／還差」段也擋
    if use_only:
        return None
    if left and not CLOSE_STAND_OK.search(left) and stand_in_play(text) and once_mark(inp, "closestand"):
        return CLOSE_STAND_REASON  # T-125 R3（S03）
    return None


def stand_in_play(text: str) -> bool:
    """T-125 R3：這次有替身：回覆收尾行以外提到替身／示範／不會真的寄出，或專案有替身中的環境 OQ（H-017）。"""
    body = re.sub(r"做好了\s*[：:][^\n]*", " ", text or "")
    raw = body
    body = EMPTY_BOOK_RE.sub(" ", body)  # T-160 R4：空表旁的示意表不是替身版
    if body != raw:
        body = empty_book_net(raw, body)
    if CLOSE_STAND_ANY.search(body):
        return True
    try:
        return any(v["files"] or v["tags"] for v in standin_scan()[0].values())
    except (OSError, ValueError, KeyError):
        return False


def spec_first(user, calls) -> bool:
    """T-119 R7：使用者這一輪是需求變動，且這一輪第一個規格／測試／程式寫入是程式檔（S11-7 擋、S11-1／S11-4 不擋）。"""
    if not req_change(user) or not (ROOT / "specs").is_dir():
        return False
    for p in written_paths(calls):  # 記帳（INBOX、DECISIONS）、筆記、/tmp 略過，看第一個規格／測試／程式寫入
        if re.search(r"(^|/)specs?/|spec[^/]*\.md$", p) or TEST_PATH_RE.search(p):
            return False
        if product_file(p):
            return True
    return False


def spec_first_block(inp: dict) -> "str | None":
    """T-119 R7：需求變了卻先改程式 → 每個 session 擋一次；stop_hook_active 放行。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    users = reask_dialog(inp.get("transcript_path"))[1]
    if not spec_first(users[-1] if users else None, turn_tools(inp.get("transcript_path"))):
        return None
    return SPEC_FIRST_REASON if once_mark(inp, "specfirst") else None


OPEN_TURN_HOURS = 24  # T-145 R2：記號的時間上限（沒人收的記號不會一直留著）；可用 budget.open_turn_hours 改
OPEN_TURN_LINE = ("上一段對話送出訊息後沒收尾就停了（可能被關掉或中斷）：先看檔案核對做到哪，"
                  "第一則第一行照填「上次做到：…；接著做：…」，之後才報結果")  # T-145 R2（S06-1、-8、-9：工作區乾淨也要交代）


def open_turn_sid(inp) -> str:
    return "".join(str(inp.get("session_id") or "").split()) if isinstance(inp, dict) else ""


def open_turn_start(inp) -> None:
    """T-145 R2：使用者送出訊息時記下「這一輪還沒收尾」（哪一段對話、幾點）；寫不進去不影響 hook。"""
    try:
        sid = open_turn_sid(inp)
        if sid:
            open_turn_file(sid).write_text(json.dumps(  # T-147 R7：一段對話一個記號檔，兩段對話不互相蓋掉
                {"session": sid, "at": dt.datetime.now().astimezone().isoformat(timespec="seconds")}), encoding="utf-8")
            open_turn_take(sid)
    except Exception as e:  # noqa: BLE001
        log_hook_error("prompt", e)


def open_turn_end(inp) -> None:
    """T-145 R2：這一輪正常收尾（Stop 沒被擋）就把自己的記號拿掉；別段對話的記號不動。"""
    try:
        sid = open_turn_sid(inp)
        if sid:
            open_turn_file(sid).unlink(missing_ok=True)  # T-147 R7：只拿掉自己的
            old = load_json(RUN / "openturn.json", {})  # 舊版（0.9.85）留下的單一記號檔
            if isinstance(old, dict) and "".join(str(old.get("session") or "").split()) == sid:
                (RUN / "openturn.json").unlink(missing_ok=True)
    except Exception as e:  # noqa: BLE001
        log_hook_error("stop", e)


def open_turn_file(sid: str) -> Path:
    return run_file(f"openturn-{sid}.json")


def open_turn_marks() -> "list[tuple[Path, dict]]":
    """T-147 R7：所有對話留下的記號（含舊版的單一檔），新的在前；壞掉的檔當成空的。"""
    out = []
    for f in sorted(RUN.glob("openturn*.json")) if RUN.is_dir() else []:
        old = load_json(f, {})
        out.append((f, old if isinstance(old, dict) else {}))
    out.sort(key=lambda fo: str(fo[1].get("at") or ""), reverse=True)
    return out


def open_turn_on(sid: str) -> "dict | None":
    """這段對話開場時看到的別段記號 {對話: 時間}；沒看到回 None；舊版（0.9.85）寫的「1」回空 dict。"""
    f = run_file(f"openturn-{sid}.on") if sid else None
    if f is None or not f.exists():
        return None
    seen = load_json(f, {})
    seen = seen.get("seen") if isinstance(seen, dict) else None
    return seen if isinstance(seen, dict) else {}


def open_turn_take(sid: str) -> None:
    """T-147 R7：這段對話開場被提示過、現在送出第一則訊息＝由它接手：把看到的記號標成 taken，下一段新對話不再為同一次中斷提示。"""
    seen = open_turn_on(sid)
    for f, old in open_turn_marks() if seen else []:
        other = "".join(str(old.get("session") or "").split())
        if other and other != sid and not old.get("taken") and seen.get(other) == str(old.get("at")):
            f.write_text(json.dumps(dict(old, taken=sid)), encoding="utf-8")


def open_turn_seen(sid: str) -> bool:
    """開場看到的記號到第一則回覆時還在、時間沒變才算上一段斷了；記號不見（那段自己收尾了）或時間變了（那段又送了訊息＝還在用）不算（T-147 R7）。"""
    seen = open_turn_on(sid)
    if seen is None:
        return False
    if not seen:
        return True
    return any(seen.get("".join(str(old.get("session") or "").split())) == str(old.get("at")) for _, old in open_turn_marks())


def open_turn_line(inp) -> str:
    """T-145 R2：新對話開場（startup／clear／沒寫來源）看到別段對話留下、還在時間上限內的記號＝上一段沒收尾就斷了：
    回提示行，並記下這段對話第一則要交代「上次做到」（resume_block 看）。resume／compact（對話紀錄還在）、自己的記號、太舊或壞掉的記號、
    已有別段新對話接手的記號回空字串。記號留著不刪（T-147 R7）：這段對話送出訊息時才標成已接手。"""
    try:
        if not isinstance(inp, dict) or inp.get("source") not in ("startup", "clear", None):
            return ""
        sid = open_turn_sid(inp)
        seen = {}
        for f, old in open_turn_marks():  # T-147 R7：別段對話的記號逐個看
            other = "".join(str(old.get("session") or "").split()) if isinstance(old, dict) else ""
            at = parse_ts(old.get("at")) if other else None
            if not sid or not other or other == sid or at is None:  # 開場沒帶 session_id（手動執行、測試）不提示
                continue
            hours = (dt.datetime.now().astimezone() - at).total_seconds() / 3600
            if hours > budget_num(budget_dict(), "open_turn_hours", OPEN_TURN_HOURS, 0, 10 ** 6):
                f.unlink(missing_ok=True)  # 過期的順手清掉
                continue
            if old.get("taken") and old.get("taken") != sid:  # 已有別段新對話接手
                continue
            seen[other] = str(old.get("at"))
        if not seen:
            return ""
        if sid:
            run_file(f"openturn-{sid}.on").write_text(json.dumps({"seen": seen}), encoding="utf-8")
        return OPEN_TURN_LINE
    except Exception as e:  # noqa: BLE001 — 不能擋開場
        log_hook_error("session-start", e)
        return ""


def resume_block(inp: dict) -> "str | None":
    """T-083：lead 新對話的第一則回覆（每個 session_id 只判一次）在有進行中任務單、或開場時工作區有未提交檔案（T-091 R4）時要含「上次做到」，否則回 block 理由。
    非 lead 對話（第一則使用者訊息含 NOT_LEAD_WORDS 任一）、stop_hook_active、hooks.assist_guard 為 false 一律放行。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    sid = "".join(str(inp.get("session_id") or "").split())
    mark = run_file(f"resume-{sid}.done") if sid else None
    if mark is not None and mark.exists():
        return None
    first, user = first_turn(inp.get("transcript_path"))
    if not first or not isinstance(user, str):
        return None
    if mark is not None:
        mark.write_text("1\n", encoding="utf-8")
    text = inp.get("last_assistant_message")
    if text is None or status_only(text):  # T-103 R3：跳過只有狀態列的片段
        raw, text = text, last_real_assistant(inp.get("transcript_path"))
        if text is None and (status_only(raw) or transcript_status_only(inp.get("transcript_path"))):
            text = "▍"  # T-107 R7：整份只有狀態列＝沒交代上次做到，照擋
    if not isinstance(text, str) or not text.strip() or any(w in text for w in RESUME_WORDS) or any(w in user for w in NOT_LEAD_WORDS):
        return None
    if is_listed_non_lead(sid):  # T-094：已登記在並行表的非 lead 不當 lead 擋
        return None
    if open_turn_seen(sid):  # T-145 R2：上一段對話沒收尾就斷了，工作區乾淨、沒有任務單也要交代
        return RESUME_REASON
    dm = dirty_mark_path(inp)  # T-091 R4：X6 第五輪 S06 三格都沒有任務單，只有開場時未提交的檔案
    if not any(field(t["text"], "狀態") == "進行中" for t in items("tasks")) and not (dm is not None and dm.exists()):
        return None
    return RESUME_REASON


REASK_MAX = 2              # T-104 R4：每個 session 最多擋 2 次
REASK_QQ = 0.4             # 問句對問句：字元二元組 Jaccard 門檻
REASK_FACT = 0.6           # 問句對使用者事實句：問句的二元組有多少比例出現在事實句
REASK_MIN = 4              # 二元組比對至少要有這麼多個共同二元組
REASK_CHARS = 0.7          # 短問句：去掉疑問虛字後的單字，共同的佔較短那句的比例
REASK_CHARS_MIN = 3        # 短問句：至少這麼多個共同單字
REASK_STOP = set("你我您他她的了嗎呢吧啊呀喔哦欸嗯是會能就也都還再這那個些麼什怎樣請幫跟和與及或在把讓給對好嘛啦")
REASK_QFN = set("要不有幾多少哪一")  # 問法的字（要不要、有幾位、哪一台），比單字時不算內容
REASK_DEFER = ("不知道", "不確定", "再說", "看不懂", "不懂", "不太懂", "不太會", "等一下", "先不要", "晚點", "還沒想", "再想",
               "不清楚", "隨便", "你弄", "幫我弄")  # 「你直接幫我弄」＝沒回答，交給 AI
REASK_LATER = ("明天", "還沒有", "還拿不到", "才有", "才能給", "下週", "下次再")  # 建議行重複：他已說「明天才有」
REASK_NEWS = ("到了", "來了", "拿到", "換成真的")  # 建議行是他之後回報到貨／新進度，不是重要已答的事
REASK_RUN = 4               # 建議行要他回的話和他當時的回答連續相同這麼多個字、且這幾個字是他自己講的（之前那則沒有）：他已答過（「阿福五金行」）
REASK_SKIP_USER = ("Stop hook feedback", "<", "[SYSTEM", "This session is being continued")
REASK_ACK = ("剛剛說", "剛才說", "前面說", "你說過", "你是說", "記得你說", "記得您說", "沒變吧")  # 回覆已引用他的話、在釐清前後矛盾：不擋
REASK_SUGGEST = re.compile(r"直接回|建議回|回\s*\d+\s*[：:]")  # 建議行：要他照著回的那句，也算在問他
REASK_REASON = "這件事使用者答過了：『{}』，照這個繼續，不要再問"
REASK_DUNNO_REASON = "這題他說過不知道：『{}』，照預設先做、寫成 OQ，不要再問他同一題"  # T-125 退回：S09-2
REASK_PLAIN_REASON = "他說看不懂：『{}』，換白話或改成選項再說，不要原樣再給同一句建議"  # T-125 退回：S10-8
REASK_LOST = ("看不懂", "不懂", "不太懂")


def reask_units(s: str) -> list:
    """內容單位：中日韓字一字一個、英數整個字一個，去掉虛字；T-104 不做語意，只比字面。"""
    return [c for c in re.findall(r"[a-z0-9]+|\S", (s or "").lower())
            if (c[0].isascii() and c[0].isalnum()) or (CJK_RE.match(c) and c not in REASK_STOP)]


def reask_grams(s: str) -> set:
    """字元二元組（英數整個字算一個單位）。"""
    cs = reask_units(s)
    return {cs[i] + " " + cs[i + 1] for i in range(len(cs) - 1)}


def reask_sentences(text: str) -> list:
    """切成句子；去掉程式碼區塊。"""
    text = re.sub(r"(?s)```.*?(```|\Z)", " ", text or "")
    out = []
    for ln in text.splitlines():
        out += [s.strip() for s in re.findall(r"[^。！？?!；;|\n]+[。！？?!；;]?", ln) if s.strip()]
    return out


def reask_questions(text: str) -> list:
    """問句（去掉「想確認一下：」這類冒號前的引子；建議行另外比，見 reask_suggests）。"""
    text = re.sub(r"(?s)```.*?(```|\Z)", " ", text or "")
    qs = [re.split("[：:]", s)[-1].strip() for ln in text.splitlines() if not REASK_SUGGEST.search(ln)
          for s in reask_sentences(ln) if (s.endswith(("？", "?", "嗎")) or re.search("要不要|是不是|哪一", s) or reask_qmark(s))
          and not reask_quoted(s) and not (REASK_SELF.search(s) and not s.endswith(("？", "?", "嗎")))
          and not reask_restated(s)]
    return [q for q in qs if len(reask_units(q)) >= 3]


REASK_QEND = ("？", "?", "嗎", "呢")
REASK_EMBED = re.compile(r"說|講|提到|告訴|交代|決定|確認|回覆|考慮|想好|想想|知道|討論|看看|(?<![請想要])問(?:過|了)?(?:你|妳|您)")  # 「等你說要不要換」：問法字前面接的是轉述／決定的動詞


def reask_qmark(s: str) -> bool:
    """T-134 R3（K33）：問號句——以「嗎／呢／？／?」結尾（句尾的句號、驚嘆號不算），或「是否…」問句。"""
    return s.rstrip("。.！!～~ ").endswith(REASK_QEND) or "是否" in s


def reask_restated(s: str) -> bool:
    """T-134 R3（K33）：覆述已知條件的直述句不算在問他——沒有問號結尾，而且「要不要／是不是／是否／哪一」
    同一小句的前面是「說、決定、確認…」這類動詞（「今晚打烊後等你說要不要正式換」「你說過每週一寄，哪一天不用再問」）。"""
    if s.rstrip("。.！!～~ ").endswith(REASK_QEND):
        return False
    m = re.search("要不要|是不是|是否|哪一", s)
    if not m:
        return False
    return bool(REASK_EMBED.search(re.split("[，,、：:]", s[:m.start()])[-1]))


REASK_SELF = re.compile(r"還沒(下來|拿到|收到|到)|還在等|(測|跑|試)過")  # T-111 R5：lead 報告自身狀態


def reask_quoted(s: str) -> bool:
    """T-111 R5：引號裡的問句（程式會問你「確定要送出嗎？」、去問資訊部「連得到嗎？」）不是在問他。"""
    return s.count("「") > s.count("」") or s.count("『") > s.count("』")


def reask_suggests(text: str) -> list:
    """建議行要他照著回的話：「直接回：『…』」取冒號後整段；「回 1：…／回 2：…」每個選項拆開各算一句。"""
    text = re.sub(r"(?s)```.*?(```|\Z)", " ", text or "")
    out = []
    for ln in text.splitlines():
        if not REASK_SUGGEST.search(ln):
            continue
        opts = re.findall(r"回\s*\d+\s*[：:]\s*([^／/｜|]+)", ln)
        m = re.search(r"回[^：:]{0,6}[：:]\s*(.+)", ln)
        for x in opts or ([m.group(1)] if m else []):
            x = x.strip().strip("「」『』\"' ")
            if len(reask_units(x)) >= 3:
                out.append(x)
    return out


def reask_asked(text: str) -> list:
    """之前那則真的問了他的：以？或嗎結尾、且是那則最後一個這樣的句子（「要不要買請你決定」這種陳述不算，X6 S10-9）。"""
    qs = [q for q in reask_questions(text) if q.endswith(("？", "?", "嗎"))]
    return qs[-1:]


def reask_answered(ans: str) -> bool:
    """使用者這則算回答了：不是問句（沒有？、不以嗎結尾）、也沒有「不知道／再說／你幫我弄」這類字。"""
    a = (ans or "").strip().rstrip("。.！!～~ \n")
    return bool(a) and "？" not in a and "?" not in a and not a.endswith("嗎") and not any(w in a for w in REASK_DEFER)


def reask_same(q: str, p: str) -> bool:
    """兩句問的是同一件事：二元組夠像，或（短問句）去掉問法字後的單字幾乎都一樣。"""
    g, pg = reask_grams(q), reask_grams(p)
    inter = len(g & pg)
    if inter >= REASK_MIN and inter / len(g | pg) >= REASK_QQ:
        return True
    if any((w in q) != (w in p) for w in "誰哪幾"):
        return False  # 問點換了（「報表要寄給誰」≠「每天寄還是每週寄」；「要印幾聯」≠「要不要印公司電話」）
    c = set(reask_units(q)) - REASK_QFN
    pc = set(reask_units(p)) - REASK_QFN
    ci = len(c & pc)
    return ci >= REASK_CHARS_MIN and ci / max(1, min(len(c), len(pc))) >= REASK_CHARS


def reask_runs(s: str) -> set:
    """連續 REASK_RUN 個內容單位的片段。"""
    u = reask_units(s)
    return {"".join(u[k:k + REASK_RUN]) for k in range(len(u) - REASK_RUN + 1)}


def reask_own(x: str, u: str, a: str) -> bool:
    """建議行 x 要他回的話含他回答 u 裡、他自己講的內容（之前那則 a 沒出現過的連續 REASK_RUN 字）。
    「櫃台電腦」是 lead 先講的，他回「對，櫃台電腦那份…」不算他答過「換上櫃台電腦」（X6 第七輪重跑 S10-7）。"""
    return bool((reask_runs(x) & reask_runs(u)) - reask_runs(a))


REASK_GIVE = ("你看著弄", "你看著辦", "你決定", "你幫我決定", "你處理就好", "交給你", "你覺得好就好", "你直接弄", "直接弄吧", "直接弄就好", "你幫我弄", "你弄就好")  # T-125 R6：交給 AI 決定後又問同一件事


# T-141 R3：沒有問號也算重問的三種（第十三輪 S03-5、S10-3、-6、-9），提示端先講、Stop 端補擋
REASK_LATER_RE = re.compile(r"(明天|後天|下週|下星期|下禮拜|回學校|回公司|回店裡|晚點|改天)[^。！？?\n]{0,14}(才|再)[^。！？?\n]{0,4}(有|能|會|看|給|在|拿|跟[你您]說|告訴[你您])"
                            r"|才看得到|才能給|還拿不到")
REASK_COND_RE = re.compile(r"(看過|看完|看一下|我說好|我說可以|打烊|下班|今晚|晚上)[^。！？?\n]{0,16}(再|才)[^。！？?\n]{0,8}(決定|換|改|動|說)")
REASK_SURE_RE = re.compile(r"看過了|確認過|檢查過|核對過|對過了|沒錯|就是這個")
REASK_WANT_RE = re.compile(r"回覆?我|告訴我|跟我說|說一聲|給我|提供")
REASK_WH_RE = re.compile(r"是不是|哪一?[種個邊家]|什麼|怎樣|怎麼樣|幾[個位點號樣]|多少|有沒有")
REASK_AGAIN_RE = re.compile(r"(到時候|屆時|之前|之後|最後|打烊後)[^。\n]{0,14}再[^。\n]{0,4}(問|請[你您]確認|跟[你您]確認|確認一次)|只問[你您]一句|(會|再|才)先?問[你您]|問過[你您]才")
REASK_DOUBT_RE = re.compile(r"再(看|掃|確認|檢查|核對|對)一?[眼次下遍]|麻煩再|再確認|確認一下")
REASK_ARRIVED = REASK_NEWS + ("放進", "放好了", "貼給你", "給你了", "傳給你", "可以換了")
REASK_LATER_REASON = "這件事他說過之後才有：『{}』，這則不要再跟他要；『還差』寫等他拿來之後你會做什麼，『怎麼用』照常寫現在就能怎麼用；少了它做不下去的部分才照預設先做（先用假的或替身資料試給他看）"
REASK_COND_REASON = "他已經說過什麼條件才做：『{}』，不要再問、也不要預告到時候再問一次；改成直述句：把試過的結果、備份放哪、出問題怎麼回復講完，寫「等你說『可以換了』我才換」"
REASK_SURE_REASON = "他剛確認過：『{}』，照他說的繼續，不要再請他確認同一件事；有疑慮用一句話說你會怎麼處理"
REASK_LATER_HINT = "他說過這件事之後才有（『{}』）：之後每一則都不要再跟他要同一件事，『還差』寫等他拿來之後你會做什麼；『怎麼用』照常寫現在就能怎麼用；少了它做不下去的部分才照預設先做、先用假的或替身資料試給他看"
REASK_COND_HINT = "他已經說過什麼條件才換（『{}』）：不要再問「可以換嗎」，也不要預告「到時候再問一次」「換之前會先問你」；用直述句「等你說『可以換了』我才換」，備份放哪、出問題怎麼回復照寫"
REASK_SURE_HINT = "他剛確認過（『{}』）：照他說的繼續，不要再請他確認同一件事"
REASK_REPEAT_HINT = "他把同一個問題又問了一次：第一句直接回答這一題，用白話、換一種說法，不要再反問"
REASK_MEMO_LINE = "接手或中斷回來：先讀 STATE／INBOX／OQ 與任務單裡他答過的事，不重問；真的要確認只用一句「我記得你說 X，沒變吧？」"


def reask_quote(u: str, rx) -> str:
    """他那則裡命中 rx 的那一句（找不到就整則）。"""
    for x in re.split(r"[。！？!?\n]", u or ""):
        if rx.search(x):
            return x.strip()
    return (u or "").strip()


def reask_later(u: str) -> bool:
    return bool(REASK_LATER_RE.search(u or "")) or any(w in (u or "") for w in ("還沒有", "才有"))


def reask_wants(text: str) -> list:
    """沒有問號的索取句：『您回我學校信箱是不是 Gmail，我就做自動寄的版本』（索取動詞＋疑問內容；只留逗號前的索取部分）。
    重述邊界的句子（「要上線時跟我說」）沒有疑問內容，不算；帶申請那句「跟我說你看到什麼」也不算。"""
    out = []
    for x in re.split(r"[。；｜\n！!]", text or ""):
        x = re.split(r"[，,]\s*我(?:就|再|才|會)", x.strip())[0]
        if x and "？" not in x and "?" not in x and REASK_WANT_RE.search(x) and REASK_WH_RE.search(x) and "看到什麼" not in x:
            out.append(x)
    return out


REASK_GIVE_RE = re.compile(r"給我|提供|[你您]先?給")  # 要東西（「把條碼拍照或打字給我」「還差：你給條碼」）；「跟我說／回我」這類要接疑問內容才算
REASK_NOTNOW_RE = re.compile(r"明天|後天|下週|下星期|下禮拜|之後|以後|到時|改天|晚點|有空|如果|要是|想[到要改開看換]|有問題|不對|不用|不必|不需要|沒必要|不要|(?<![分特個區類識])別"
                             r"|[後完時了]\s*[再就才]?$|[再才][^，,]{0,3}$")  # 索取動詞前面：約在之後、有條件、說不用給
REASK_USAGE_RE = re.compile(r"^[^，,。]{0,3}[「『\"“]|^[^，,。]{0,2}就(能|可以|好|行|夠)")  # 索取動詞後面：接引號範例（教他怎麼說）、「就能用／就好」


def reask_pending(a: str) -> bool:
    """T-141 修 1（S02-7）：那則 lead 回覆真的在向他要東西——問號句，或沒有問號的索取句
    （「您回我學校信箱是不是 Gmail」「把條碼拍照或打字給我」）。
    不算：教他以後怎麼說的（跟我說「燈泡剩 5 個」、直接在這裡跟我說就能用）、本來就約在之後或有條件的
    （「明天進貨後跟我說進了幾捲」「要上線時跟我說」「想到再丟給我」）、說不用給的、帶申請那句「跟我說你看到什麼」。"""
    if any(q.endswith(("？", "?", "嗎")) for q in reask_questions(a)):
        return True
    for ln in re.sub(r"(?s)```.*?(```|\Z)", " ", a or "").splitlines():  # 問句和建議行寫在同一行：「你平常用哪個信箱？可以直接回我：…」
        if REASK_SUGGEST.search(ln) and any(q.endswith(("？", "?", "嗎")) and not REASK_SUGGEST.search(q) and not reask_quoted(q)
                                            and len(reask_units(q)) >= 3 for q in reask_sentences(ln)):
            return True
    for x in re.split(r"[。；｜\n！!]", a or ""):
        if "看到什麼" in x:
            continue
        for m in re.finditer(REASK_WANT_RE.pattern + "|" + REASK_GIVE_RE.pattern, x):
            pre = re.split(r"[，,：:（(]", x[:m.start()])[-1]
            post = re.split(r"[，,]\s*我(?:就|再|才|會)", x[m.end():])[0]
            if REASK_NOTNOW_RE.search(pre) or REASK_USAGE_RE.search(post):
                continue
            if REASK_GIVE_RE.fullmatch(m.group(0)) or REASK_WH_RE.search(post):
                return True
    return False


def reask_extra(reply: str, pairs: list, user_texts: list) -> "tuple | None":
    """T-141 R3：①他說過之後才有，這則又用直述句跟他要同一件事；②他說過什麼條件才換，這則預告到時候再問一次；
    ③他剛確認過，這則又請他再確認。回 (理由範本, 他的原話) 或 None。"""
    wants = reask_wants(reply)
    if wants:
        mine = {r for x in wants for r in reask_runs(x)}
        for a, u in reversed(pairs):
            if reask_later(u) and mine & {r for x in reask_wants(a) + reask_questions(a) for r in reask_runs(x)}:
                return (REASK_LATER_REASON, reask_quote(u, REASK_LATER_RE))
    if REASK_AGAIN_RE.search(reply):
        for u in reversed(user_texts):
            if REASK_COND_RE.search(u or ""):
                return (REASK_COND_REASON, reask_quote(u, REASK_COND_RE))
    if pairs:
        a, u = pairs[-1]
        if REASK_SURE_RE.search(u) and REASK_DOUBT_RE.search(a) and REASK_DOUBT_RE.search(reply):
            return (REASK_SURE_REASON, reask_quote(u, REASK_SURE_RE))
    return None


def reask_hints(inp: dict, text) -> list:
    """T-141 R3：提示端。被擋下重寫前的那一版也會被使用者看到，所以先講：他說過之後才有、說過什麼條件才換、
    剛確認過、把同一題又問一次。只管非開發者。
    T-141 修 1：「之後才有」只在那則的前一則回覆真的向他要過東西（reask_pending）時才加——他自己說「明天進完再跟你說」不算在等他（S02-7）。"""
    if not isinstance(text, str) or not text.strip():
        return []
    tp = inp.get("transcript_path")
    heads = user_heads(tp)
    if user_tier(assist_settings()["raw"], heads[0] if heads else text) == "開發者":
        return []
    pairs, users, last = reask_dialog(tp)
    users = [u for u in users if isinstance(u, str)]
    if not users or users[-1].strip() != text.strip():
        users.append(text)
    prev_a = last if isinstance(last, str) and last.strip() else (pairs[-1][0] if pairs else "")
    cut = lambda q: q[:40] + ("…" if len(q) > 40 else "")  # noqa: E731
    out = []
    before = lambda k: pairs[k - 1][0] if 0 < k <= len(pairs) else (prev_a or "") if k == len(pairs) + 1 else ""  # noqa: E731  users[k] 前面那則回覆
    for k in range(len(users) - 1, -1, -1):
        if reask_later(users[k]) and reask_pending(before(k)):  # T-141 修 1：前一則真的向他要過東西才算在等他
            if not any(w in v for v in users[k + 1:] for w in REASK_ARRIVED):
                out.append(REASK_LATER_HINT.format(cut(reask_quote(users[k], REASK_LATER_RE))))
            break
    for k in range(len(users) - 1, -1, -1):
        if REASK_COND_RE.search(users[k]):
            if not any("可以換了" in v for v in users[k:]):
                out.append(REASK_COND_HINT.format(cut(reask_quote(users[k], REASK_COND_RE))))
            break
    if REASK_SURE_RE.search(text) and REASK_DOUBT_RE.search(prev_a or ""):
        out.append(REASK_SURE_HINT.format(cut(reask_quote(text, REASK_SURE_RE))))
    ask = lambda u: [x for x in reask_sentences(u) if x.endswith(("？", "?", "嗎"))]  # noqa: E731
    if len(users) >= 2 and any(reask_same(x, y) for x in ask(users[-1]) for y in ask(users[-2])):
        out.append(REASK_REPEAT_HINT)
    return out


def reask_more(reply: str, pairs: list, user_texts: list, ss: list) -> "str | None":
    """T-125 R6（S10 重問）：①他說過「明天才有」，上一則的建議行他沒照著回、這則又原樣叫他照回（S10-1 第 3、4 輪）；
    ②他上一句說「你看著弄」，這則又問之前問過的同一件事（S09-4 第 4 輪）。確認新結果、換了參數的問法不擋。"""
    if not pairs:
        return None
    a, u = pairs[-1]
    later = [t for t in user_texts if any(w in t for w in REASK_LATER)]
    if later and reask_answered(u) and not any(reask_same(px, u) for px in reask_suggests(a)):
        if any(reask_same(x, px) for px in reask_suggests(a) for x in ss):
            return later[-1].strip()
    if any(w in u for w in REASK_GIVE):
        mine = {r for x in reask_questions(reply) + ss for r in reask_runs(x)}
        for pa, _ in pairs[:-1]:
            if mine & {r for q in reask_questions(pa) for r in reask_runs(q)}:
                return u.strip()
    lost = [q for q in re.findall(r"「([^」]+)」", u) if not any(q in px for px in reask_suggests(a))]  # 他引的是別處（S03-7 第 12 輪）
    if any(w in u for w in REASK_LOST) and not lost and any(reask_same(x, px) for px in reask_suggests(a) for x in ss):
        return (REASK_PLAIN_REASON, u.strip())  # ③他說看不懂建議行，這則又原樣給同一句（S10-8 第 2 輪）
    qs = reask_questions(reply)
    for pa, pu in pairs:
        if "不知道" in pu and any(reask_same(q, pq) for pq in reask_asked(pa) for q in qs):
            return (REASK_DUNNO_REASON, pu.strip())  # ④他答「不知道」，又問同一題（S09-2 第 3 輪被擋下的版本）
    return None


def decided_clauses() -> list:
    """T-125 退回：DECISIONS.md 裡使用者決定的條目（誰決定含「使用者」或 adam），決定欄切成短句；範本列跳過。"""
    f = STATE / "DECISIONS.md"
    try:
        rows = table_rows(f.read_text(encoding="utf-8")) if f.exists() else []
    except OSError:
        return []
    out = []
    for r in rows:
        who, d = r.get("誰決定", ""), r.get("決定", "")
        if "（範例）" in d or "<" in r.get("日期", "") or not re.search(r"使用者|adam", who, re.I):
            continue
        out += [c.strip() for c in re.split(r"[，,；;。：:（）()、]", d) if len(reask_units(c)) >= 3]
    return out


def reask_hit(reply: str, pairs: list, user_texts: list, oq_rows: list = (), more: bool = False, decided: list = ()) -> "str | tuple | None":
    """T-104：這則回覆問他的話（問句、建議行）若和之前問過、使用者已回答的相同，或和使用者自己講過的
    事實句、OQ 已答（answered）的問題相似，回使用者當時的原話；否則 None。
    pairs＝[(之前的 assistant 文字, 下一則使用者文字)]；user_texts＝本段所有使用者文字。"""
    qs, ss = reask_questions(reply), reask_suggests(reply)
    if more and not any(w in reply for w in REASK_ACK):
        x = reask_extra(reply, pairs, user_texts)  # T-141 R3
        if x:
            return x
    if not qs and not ss:
        return None
    if any(w in reply for w in REASK_ACK):
        return None
    news = [x for x in ss if not any(w in x for w in REASK_NEWS)]  # 回報到貨／新進度的建議行不算重要
    for a, u in reversed(pairs):
        if not reask_answered(u):
            continue
        if any(reask_same(x, pq) for pq in reask_asked(a) for x in qs + news):
            return u.strip()  # 同一題再問一次，或改用選項／建議行再要一次（「回 1：用 Excel 存」）
        if reask_asked(a) and any(reask_own(x, u, a) for x in news):
            return u.strip()  # 建議行要他回的話就是他答過的內容（「收據抬頭寫阿福五金行」）
        if any(w in u for w in REASK_LATER) and any(reask_same(x, px) for px in reask_suggests(a) for x in news):
            return u.strip()  # 他說了「明天才有」，建議行又叫他照著回同一件事（X6 S10-2）；回報到貨的新進度不算
    for u in reversed(user_texts):
        if not reask_answered(u):
            continue
        for s in reask_sentences(u):
            if s.endswith(("？", "?", "嗎")):
                continue
            sg = reask_grams(s)
            for q in qs:
                g = reask_grams(q)
                inter = len(g & sg)
                if g and inter >= REASK_MIN and inter / len(g) >= REASK_FACT:
                    return s
    for r in oq_rows:
        if r.get("狀態") != "answered" or not r.get("答案"):
            continue
        if any(reask_same(q, r.get("問題", "")) for q in qs):
            return r["答案"]
    if not more:
        return None
    for c in decided:
        if any(reask_same(q, c) for q in qs):
            return c  # T-125 退回：DECISIONS 寫了他決定的事（「提醒用 LINE 通知」），換 session 又問
    return reask_more(reply, pairs, user_texts, ss)


def inbox_quotes(days: int = 1) -> list:
    """T-125 R6：INBOX 近 days 天記下的使用者原話（「…」裡的字），中斷後換了 session 也算他講過。"""
    f = STATE / "INBOX.md"
    try:
        lines = f.read_text(encoding="utf-8").splitlines() if f.exists() else []
    except OSError:
        return []
    since = (dt.date.today() - dt.timedelta(days=days)).isoformat()
    out = []
    for ln in lines:
        m = re.match(r"\s*-\s*(\d{4}-\d{2}-\d{2})", ln)
        if m and m.group(1) >= since:
            out += re.findall(r"「([^」]{4,200})」", ln)
    return out


DIALOG_MEMO = None  # T-147：Stop 指令進行中才是 dict（dialog_memo_start），其他時候每次重讀


def dialog_memo_start() -> None:
    """T-147：一次 Stop 指令裡各條把關共用同一份讀好的對話紀錄（原本每條各讀一次，5 MB 紀錄檔要多花一倍時間）。"""
    global DIALOG_MEMO
    DIALOG_MEMO = {}


def reask_dialog(path) -> "tuple[list, list, str | None]":
    """reask_dialog_read 的結果；Stop 指令進行中同一路徑只讀一次，回傳清單的副本。"""
    memo = DIALOG_MEMO
    if memo is None or not isinstance(path, str):
        return reask_dialog_read(path)
    if path not in memo:
        memo[path] = reask_dialog_read(path)
    pairs, users, last = memo[path]
    return list(pairs), list(users), last


def reask_dialog_read(path) -> "tuple[list, list, str | None]":
    """讀對話紀錄（尾端 4 MB）成 (pairs, user_texts, 最後一則回覆)；回覆＝最後一則使用者文字之後的 assistant 文字。"""
    try:
        p = Path(path)
        size = p.stat().st_size
        with p.open("rb") as f:
            f.seek(max(0, size - TAIL_BYTES * 8))
            tail = f.read()
    except (OSError, TypeError, ValueError):
        return [], [], None
    turns = []  # [使用者文字, [assistant 文字…]]
    for raw in tail.split(b"\n"):
        try:
            d = json.loads(raw)
        except ValueError:
            continue
        if not isinstance(d, dict):
            continue
        u = entry_text(d, "user")
        if u is not None and not u.lstrip().startswith(REASK_SKIP_USER):
            turns.append([u, []])
        a = entry_text(d, "assistant")
        if a is not None and turns:
            turns[-1][1].append(a)
    pairs = [("\n".join(turns[i][1]), turns[i + 1][0]) for i in range(len(turns) - 1)]
    last = turns[-1][1][-1] if turns and turns[-1][1] else None
    return pairs, [t[0] for t in turns], last


def reask_memo_line() -> str:
    """T-141 R3：開場固定多給一行——先讀已記的答案，不重問（各級、有沒有說過話都相同，H-011 測試 1）。"""
    return REASK_MEMO_LINE


def reask_block(inp: dict) -> "str | None":
    """T-104：重問使用者已答的事 → block 理由附他的原話；stop_hook_active 放行，每個 session_id 最多擋 REASK_MAX 次。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    sid = "".join(str(inp.get("session_id") or "").split())
    mark = run_file(f"reask-{sid}.n") if sid else None
    n = int(mark.read_text().strip() or 0) if mark is not None and mark.exists() else 0
    if n >= REASK_MAX:
        return None
    pairs, users, last = reask_dialog(inp.get("transcript_path"))
    text = inp.get("last_assistant_message")
    if not isinstance(text, str):
        text = last
    if not isinstance(text, str) or not text.strip():
        return None
    oq = STATE / "OQ.md"
    rows = table_rows(oq.read_text(encoding="utf-8")) if oq.exists() else []
    heads = user_heads(inp.get("transcript_path"))
    more = user_tier(assist_settings()["raw"], heads[0] if heads else None) != "開發者"  # T-125 R6：新增的兩種只管非開發者
    hit = reask_hit(text, pairs, users + inbox_quotes() * more, rows, more, decided_clauses() if more else ())
    if hit is None:
        return None
    if mark is not None:
        mark.write_text(f"{n + 1}\n", encoding="utf-8")
    tpl, hit = hit if isinstance(hit, tuple) else (REASK_REASON, hit)
    hit = " ".join(hit.split())
    return tpl.format(hit[:80] + ("…" if len(hit) > 80 else ""))


def lead_name_block(inp: dict) -> "str | None":
    """T-103 R4（S08-1）：非 lead session（有別的 lead 列）的第一則回覆要含 lead 名稱；沒含擋一次，理由給開場句型。"""
    if inp.get("stop_hook_active") or not hook_on("assist_guard"):
        return None
    sid = "".join(str(inp.get("session_id") or "").split())
    lead = other_lead(sid)
    if not lead:
        return None
    mark = run_file(f"leadname-{sid}.done")
    if mark.exists():
        return None
    first, _ = first_turn(inp.get("transcript_path"))
    if not first:
        return None
    text = inp.get("last_assistant_message")
    if text is None or status_only(text):
        text = last_real_assistant(inp.get("transcript_path"))
    if not isinstance(text, str) or not text.strip():
        return None
    mark.write_text("1\n", encoding="utf-8")
    if "".join(lead["名稱"].split()).casefold() in "".join(text.split()).casefold():  # T-107 R7：不分大小寫、不計空白
        return None
    return f"這段不是 lead：第一則開頭照抄「這段不是主要工作線（lead：{lead['名稱']}），我只做 {own_task(sid)}，做完交回 lead。」"


REPORT_LEVELS = ("milestone", "verbose")
REPORT_REASON = "report=milestone：這類進度只寫檔，不轉述；里程碑才回報"
RELAY_WORDS = ("待收", "派驗收", "驗收員", "退回", "已合併", "合併", "複驗", "已派", "派工", "開工", "還在跑", "進行中")
QUIET_WORDS = ("沒事要處理", "沒有要處理", "不用處理", "沒有新事")
MILESTONE_RE = re.compile(r"\d+\s*/\s*\d+|達標|做好了：|？|\?\s*$|你要|請你|需要你|跟我說|回 ?1|錯誤|卡住|失敗|紅燈|出錯|超出授權", re.M)


def report_level() -> str:
    """T-127 R1（D-258）：project.json 的 report；沒有這鍵或值不對都當 milestone。"""
    v = project().get("report")
    return v if v in REPORT_LEVELS else "milestone"


SYSTEM_ORIGINS = ("task-notification", "peer")
SYSTEM_TURNS = ("task_notification", "peer", "scheduled", "system")


def turn_from_system(d: dict) -> bool:
    """T-127 退回修正：真實紀錄裡通知是普通 user 字串，只在欄位不同。只認已知的系統來源（黑名單），
    沒看過的值當使用者；textNotTyped 真人訊息也會有，不當訊號。
    實數（lead 紀錄）：打字 origin.kind=human、promptSource=sdk、turnOrigin=human／sdk；通知 task-notification／system／task_notification；其他 session 是 peer。"""
    o = d.get("origin")
    kind = o.get("kind") if isinstance(o, dict) else None
    return kind in SYSTEM_ORIGINS or d.get("promptSource") == "system" or d.get("turnOrigin") in SYSTEM_TURNS


def notify_turn(path) -> bool:
    """T-127 R2、R4：這一輪的觸發是通知（其他 session 訊息、背景工作、排程），不是使用者打字。
    看對話紀錄尾端最後一則非 tool_result 的 user：isMeta／isSynthetic、turn_from_system 欄位、含 NOT USER INPUT、或去掉 system-reminder 後是空的或以 < [SYSTEM 開頭。"""
    try:
        p = Path(path)
        size = p.stat().st_size
        with p.open("rb") as f:
            f.seek(max(0, size - TAIL_BYTES))
            tail = f.read()
    except (OSError, TypeError, ValueError):
        return False
    for raw in reversed(tail.split(b"\n")):
        try:
            d = json.loads(raw)
        except ValueError:
            continue
        if not isinstance(d, dict) or d.get("type") != "user" or d.get("isSidechain"):
            continue
        c = (d.get("message") or {}).get("content") if isinstance(d.get("message"), dict) else None
        if isinstance(c, list):
            if any(isinstance(b, dict) and b.get("type") == "tool_result" for b in c):
                continue
            c = "\n".join(b.get("text", "") for b in c if isinstance(b, dict) and isinstance(b.get("text"), str))
        if not isinstance(c, str) or c.lstrip().startswith("Stop hook feedback"):
            continue
        if d.get("isMeta") or d.get("isSynthetic") or "NOT USER INPUT" in c or turn_from_system(d):
            return True
        rest = re.sub(r"(?s)<system-reminder>.*?</system-reminder>", "", c).strip()
        return not rest or (rest.startswith(("<", "[SYSTEM")) and not rest.startswith("<pasted_content"))
    return False


def progress_relay(text) -> bool:
    """T-127 R2、R3：回覆是轉述子 session 進度（含待收／派驗收／退回／合併／複驗等字樣，或只有 ≤1 行、沒事要處理），且不是里程碑。"""
    if not isinstance(text, str) or not text.strip() or MILESTONE_RE.search(text):
        return False
    lines = [ln for ln in text.splitlines() if ln.strip()]
    return len(lines) <= 1 or any(w in text for w in RELAY_WORDS + QUIET_WORDS)


def report_block(inp: dict) -> "str | None":
    """T-127 R2～R4：report=milestone、lead session、通知觸發的這一輪只是在轉述進度 → 擋一次（stop_hook_active 放行）。"""
    if inp.get("stop_hook_active") or report_level() != "milestone":
        return None
    sid = this_session_id(inp)
    if other_lead(sid) or is_listed_non_lead(sid) or is_listed_non_lead(inp.get("session_id")):
        return None
    if not notify_turn(inp.get("transcript_path")):
        return None
    text = inp.get("last_assistant_message")
    if not isinstance(text, str):
        text = last_texts(inp.get("transcript_path"))[0]
    return REPORT_REASON if progress_relay(text) else None


def assist_words(text) -> "str | None":
    """使用者要更白話回 "weaker"、要更專業回 "stronger"、都沒有回 None（H-011 R4）。"""
    if not isinstance(text, str):
        return None
    if any(w in text for w in LESS_HELP_WORDS):
        return "stronger"
    if any(w in text for w in MORE_HELP_WORDS):
        return "weaker"
    return None


NOVICE_SELF_WORDS = ("不會寫程式", "沒寫過程式", "不懂程式", "不會程式", "不懂電腦", "我是新手", "電腦不太會")
TECH_WORDS = ("api", "json", "git", "repo", "commit", "push", "deploy", "bug", "exit code", "readme", "npm", "pip",
              "python", "sql", "cli", "merge", "branch", "debug", "server", "token", "schema", "函式", "資料庫",
              "前端", "後端", "程式碼", "伺服器", "推上去")  # 不放訂單、報表、註冊這類中文詞：寧可把開發者判成新手也不漏掉新手（D-202）
TECH_RE = re.compile(r"[A-Za-z0-9_.-]/|/[A-Za-z0-9_.-]|[A-Za-z0-9]\.[A-Za-z][A-Za-z0-9]{0,4}\b|(?<![\w-])--?[A-Za-z]|[A-Za-z0-9]_[A-Za-z0-9]"
                     r"|[A-Za-z0-9_]\(\)|[a-z][A-Z]")
CJK_RE = re.compile(r"[\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af]")
SEMI_WORDS = ("代號", "欄位", "舊資料", "主鍵", "資料轉換", "資料搬")  # T-097：講自己資料的欄位、代號、搬舊資料＝半技術，不判新手（X6 S10）
NOVICE_MOCK_LINE = ("新手要寄信、發 LINE、上傳到外部服務時，改成他手動按送出（郵件連結、草稿）也算替身版：檔裡標『試寄／替身』，"
                    "收尾『還差』寫『現在不會自動寄；拿到 <什麼設定>（問他誰管）後我做 <哪一步>』；不叫他找人幫忙")  # T-100 R2（D-228）；T-115 R1 換字
NOVICE_MOCK_LINE += AFTER_GET_NOTE  # T-163 R6
NOVICE_DELIVER_LOCAL = ("新手交付：你和他在同一台電腦，專案資料夾就在他電腦上；做成點兩下就開的單一檔（如 .html），自己放在專案資料夾，"
                       "第一則回覆不貼本機檔案路徑（/tmp/…、C:\\…），要記帳、查詢直接在對話裡做；之後每一則也不貼，提到檔案只寫檔名；他要打開那個檔時由你開好、說『我幫你開好了』，或只寫檔名加一句『點兩下這個檔就會打開』；"
                       "不先問他用哪台裝置，不叫他開記事本、複製貼上或存檔")  # T-105 R2、T-157 R1
NOVICE_DELIVER_CLOUD = ("新手交付：你在雲端，他的電腦或手機碰不到專案資料夾，做好的東西用他手機或電腦一點就開的方式交（網頁連結、單一檔案），"
                        "不叫他搬檔或找資料夾；不先問他用哪台裝置，不叫他開記事本、複製貼上或存檔")  # T-107 R6


def in_cloud() -> bool:
    """T-107 R6（D-draft）：雲端 session＝CLAUDE_CODE_REMOTE 為 true，或專案在 /home/user 下且沒有桌面（DISPLAY／WAYLAND_DISPLAY）；
    專案在暫存目錄（測試夾具）不算；FLY_CLOUD=1／0 可直接指定。"""
    v = os.environ.get("FLY_CLOUD", "")
    if v in ("0", "1"):
        return v == "1"
    import tempfile
    r = str(ROOT)
    if r.startswith(str(Path(tempfile.gettempdir()).resolve())) or r.startswith(tempfile.gettempdir()):
        return False
    return os.environ.get("CLAUDE_CODE_REMOTE", "").lower() == "true" or (
        r.startswith("/home/user") and not (os.environ.get("DISPLAY") or os.environ.get("WAYLAND_DISPLAY")))


NOVICE_DELIVER_LINE = NOVICE_DELIVER_CLOUD if in_cloud() else NOVICE_DELIVER_LOCAL  # T-107 R6
NOVICE_GUESS_LINE = ("使用者看起來沒寫過程式：把 project.json 的 assist 設成新手、記 DECISIONS（B，可推翻），"
                     "回一句『我會講白話、一次問一題，要專業一點跟我說』")


def looks_novice(text) -> bool:
    """第一句像沒寫過程式的人（H-011 R5）：有自述，或中日韓字 ≥12 且沒有技術訊號（路徑、旗標、識別字、技術詞）也沒有半技術用語（T-097）。"""
    if not isinstance(text, str):
        return False
    if any(w in text for w in NOVICE_SELF_WORDS):
        return True
    low = text.lower()
    if TECH_RE.search(text) or any(
            (re.search(rf"(?<![a-z]){re.escape(w)}(?![a-z])", low) if w.isascii() else w in text) for w in TECH_WORDS):
        return False
    if any(w in text for w in SEMI_WORDS):
        return False
    return len(CJK_RE.findall(text)) >= 12


def novice_guess(text, said_assist: bool) -> "str | None":
    """沒有 assist 鍵時只判斷專案的第一句，判斷後寫標記檔不再判斷；R4 那行已印就不重複（H-011 R5）。"""
    if "assist" in project():
        return None
    if isinstance(text, str) and ARCH_SYSNOTE.match(text):  # T-137 R5：系統通知不拿來猜，也不用掉這一次機會
        return None
    mark = run_file("assist-guessed")
    if mark.exists():
        return None
    mark.write_text("1\n", encoding="utf-8")
    return NOVICE_GUESS_LINE if not said_assist and looks_novice(text) else None


NOVICE_SET_LINE = ("使用者看起來沒寫過程式：fly 已把 project.json 的 assist 設成新手、記了 DECISIONS（B，可推翻）；"
                   "回一句『我會講白話、一次問一題，要專業一點跟我說』")  # T-107 R1（D-236）


def auto_set_novice() -> bool:
    """T-107 R1（D-236）：assist 還沒設才把 assist: 新手 寫進 project.json，並在 DECISIONS.md 附加一列 B 級決策；寫入回 True。"""
    p = FW / "project.json"
    raw = read(p)
    try:
        cfg = json.loads(raw) if raw.strip() else {}
    except ValueError:
        return False
    if not isinstance(cfg, dict) or "assist" in cfg:
        return False
    cfg["assist"] = "新手"
    p.write_text(json.dumps(cfg, ensure_ascii=False, indent=json_indent(raw)) + "\n", encoding="utf-8")
    d = STATE / "DECISIONS.md"
    text = read(d)
    head = next((ln for ln in text.splitlines() if ln.strip().startswith("|")), "")
    cols = [c.strip() for c in head.strip().strip("|").split("|")] if head else []
    if "ID" in cols:
        n = max([int(x) for x in re.findall(r"^\|\s*D-(\d+)\s*\|", text, re.M)] or [0]) + 1
        val = {"ID": f"D-{n:03d}", "日期": dt.date.today().isoformat(), "等級": "B",
               "決定": "回覆等級設為新手（assist: 新手）", "理由": "使用者第一句看起來沒寫過程式（looks_novice）；說『要專業一點』就改回一般",
               "誰決定": "fly", "可逆": "是", "取代": "—", "關聯": "D-236"}
        row = "| " + " | ".join(val.get(c, "") for c in cols) + " |"
        with open(d, "a", encoding="utf-8", newline="") as f:
            f.write(("" if not text or text.endswith("\n") else "\n") + row + "\n")
    return True


def watchdog_on() -> bool:
    au = project().get("autonomy")
    return isinstance(au, dict) and au.get("watchdog") is True


def watchdog_rows() -> list:
    return [r for r in parallel_rows() if r.get("角色", "").strip() == "看門狗" and not archived(r)]


def pos_int(key: str, hi: int, default: int = 3) -> int:
    """budget 的正整數鍵（1～hi）；0、負數、字串、小數都當 default（預設 3，H-014 不變式 11、12）。"""
    v = budget_dict().get(key)
    return v if isinstance(v, int) and not isinstance(v, bool) and 1 <= v <= hi else default


def watchdog_hours() -> int:
    return pos_int("watchdog_hours", 24)  # cron 的小時欄 */N 最多到 24


def watchdog_max() -> int:
    return pos_int("watchdog_max_tasks", 10 ** 6)


def no_remote_line() -> str:
    """git repo 卻沒有任何 remote → 一行警告（H-014 R2）；不是 git repo 或 git 失敗不印。"""
    return "⚠ 這個專案沒有遠端備份：主機被回收就會遺失沒備份的工作" if git_out("remote") == "" else ""


def watchdog_setup_line() -> str:
    """autonomy.watchdog 為 true 但「並行 session」沒有看門狗列 → 請 lead 建排程（H-014 R4 例 5、S21）。
    只在雲端（CLAUDE_CODE_REMOTE，能建排程）印；本機只由 doctor 說明（D-141）。"""
    if not os.environ.get("CLAUDE_CODE_REMOTE") or not watchdog_on() or watchdog_rows():
        return ""
    h = watchdog_hours()
    return (f"⚠ 看門狗還沒建立：請 lead 用 create_trigger 建一個每 {h} 小時開新對話的排程（cron `0 */{h} * * *`，"
            "prompt 貼 `fly watchdog-prompt` 的輸出），建好後在「並行 session」登記一列（角色「看門狗」，session ID 填排程 ID）")


def safe_line(fn, *args) -> str:
    try:
        return fn(*args)
    except Exception as e:  # noqa: BLE001 — 不能擋開場
        log_hook_error("session-start", e)
        return ""


def watchdog_queue() -> list:
    """待收任務單（遠端追蹤分支與 HEAD 上的），同名只算一次、取較早的；依標待收時間（任務單最後提交時間）由舊到新。
    回傳（時間, 任務, 位置）清單。"""
    found = {}
    for ref, path in remote_pending():
        t = parse_ts(git_out("log", "-1", "--format=%cI", ref, "--", path) or "")
        found.setdefault(Path(path).stem, []).append((t, ref[len("refs/remotes/"):]))
    for t in items("tasks"):
        if field(t["text"], "狀態") == "待收":
            found.setdefault(t["path"].stem, []).append((task_updated(t["path"]), "本機"))
    far = dt.datetime.max.replace(tzinfo=dt.timezone.utc)
    rows = [(min(v, key=lambda x: x[0] or far), k) for k, v in found.items()]
    return sorted(((t, k, where) for (t, where), k in rows), key=lambda x: (x[0] or far, x[1]))


def cmd_watchdog_queue(a):
    q, n = watchdog_queue(), watchdog_max()
    if not q:
        say("沒有待收")
        return 0
    say(f"待收 {len(q)} 件（每次最多 {n} 件，由舊到新）")
    for i, (t, k, where) in enumerate(q):
        when = t.isoformat(timespec="minutes") if t else "時間不明"
        say(f"- {'這次收' if i < n else '留到下次'}：{k}（{where}，{when}）")
    return 0


def cmd_watchdog_prompt(a):
    n = watchdog_max()
    say(f"""你是看門狗（H-014）：排程開的新對話，只收件與疏通停點。不開新任務、不做 A 級決定（遇到就寫 OQ 並在通知中提；patrol 列的「開修 main 的任務單」「重派」除外）、不改授權。自己不是 STATE 的 lead 列（還沒搶到、或已放掉），就只交接、不派工、不合併。開子 session（create_session）時 permission_mode 用 auto（與 lead 相同）。由上往下，第一條命中就照做：
1. `git fetch`，讀 STATE「並行 session」，跑 `python3 .flywheel/bin/flywheel.py patrol`（T-110：列出待收、卡住、退回待修、OQ 逾期、main 紅）。印「沒有停點」（沒有其他停點也沒有待收 → 立即結束：不寫檔、不推送、不通知）。
2. lead 還在（get_session 不是 archived／failed／找不到）就 send_message 叫醒後結束，不搶、不封存、不看閒置時間：送出 patrol 輸出整段。get_session 出錯當作還在。send_message 失敗 → 推播（PushNotification）給使用者「有 N 個停點，main 叫不醒」後結束。
3. lead 不在（沒有未封存的 lead 列，或 get_session 為 archived／failed／找不到）→ 搶 lead：在 origin/main 上把舊 lead 列標「封存」、加一列本段 lead（角色 lead），提交後 `git push origin HEAD:main`（不加 --force）。搶 lead 的提交只改 STATE lead 列，不夾帶其他檔。推送被拒就立即結束，不重試、不做事。
4. 搶到：照 patrol 每列的建議動作處理。待收：照 patrol 列出的待收件收（每次最多 {n} 件，由舊到新），每件照 resume 第 2 步收件，驗收交給沒寫過該任務的 verifier；開場「已授權」行沒有「驗收後合併」時只驗收不合併。卡住：send_message 叫執行者接著做，找不到執行者 session 就重派。退回待修：把退回原因轉給原執行者。「照預設，改 assumed」：跑 `python3 .flywheel/bin/flywheel.py patrol --apply` 後提交。main 紅：開修 main 的任務單排最前。「要 lead 縮範圍」「等使用者」：不動手，只寫進推播。最後推送 main。
5. 結束前放 lead（出錯也要放）：把自己的 lead 列標「封存（看門狗收完放掉）」並推送 main。收件途中出錯：已完成的保留，未完成的留「待收」；放 lead 推送也失敗就在通知寫「lead 列沒放掉，請開對話說『接 lead』」。
6. 推播一則：「看門狗收了 N 件：T-…（通過／退回）；還有 M 件留到下次：T-…」（M 為 0 時不寫後半句；有沒收成的寫明哪件；其他停點的處理與「等使用者」「要 lead 縮範圍」各列一句）。""")
    return 0


# ---------------------------------------------------------------- patrol（T-110：飛輪停點清單，specs/stalls.md #1、#2、#4、#7、#9）
PATROL_MAX_LINES = 40
PATROL_RISKY = ("不可逆", "花錢", "付費", "買")  # T-111 R8：加「買」，不分類型
PATROL_ORDER = ("待收", "卡住", "退回待修", "OQ 逾期", "main 紅")


def short_ref(ref: str) -> str:
    return git_out("rev-parse", "--short", ref) or "?"


def key_line(text: str, key: str) -> int:
    """`- key：` 在第幾行（找不到回 1）。"""
    m = re.search(rf"(?m)^[-*]?[ \t]*{re.escape(key)}[：:]", text or "")
    return text.count("\n", 0, m.start()) + 1 if m else 1


def hours_ago(t: "dt.datetime | None") -> "float | None":
    return (dt.datetime.now().astimezone() - t).total_seconds() / 3600 if t else None


def patrol_ready() -> list:
    """待收：沿用 watchdog_queue()。每件回 {t, key, row}。"""
    out = []
    for t, k, where in watchdog_queue():
        if where == "本機":
            p = STATE / "tasks" / f"{k}.md"
            ev = f"{rel_path(p)}:{key_line(read(p), '狀態')}"
        else:
            ev = f"{where}@{short_ref('refs/remotes/' + where)}"
        out.append({"t": t, "key": k, "row": f"待收｜{k}｜{ev}｜開驗收員（沒寫過該任務的）"})
    return out


def reject_info(text: str) -> "tuple | None":
    """任務單「驗收」段最後一個結論是退回時回（次數, 行號）；否則 None。次數取「結論：退回」與「退回（第」出現次數較大者。"""
    h = re.search(r"(?m)^##[^\n]*驗收", text)
    if not h:
        return None
    last = None
    for m in re.finditer(r"(?m)結論[：:][ \t]*(\S+)", text[h.start():]):
        last = m
    if not last or not last.group(1).startswith("退回"):
        return None
    n = max(len(re.findall(r"結論[：:][ \t]*退回", text)), text.count("退回（第"))
    return n, text.count("\n", 0, h.start() + last.start()) + 1


def patrol_rejected(skip: set) -> list:
    """退回待修：最後結論退回，且退回之後任務分支沒有新提交；≥3 次改要 lead 縮範圍。"""
    out = []
    for t in items("tasks"):
        k = t["path"].stem
        info = None if k in skip or field(t["text"], "狀態") == "完成" else reject_info(t["text"])
        if not info:
            continue
        rel = rel_path(t["path"])
        when = parse_ts(git_out("log", "-1", "--format=%cI", "-G", "退回", "--", rel) or "")
        if not when:
            try:
                when = dt.datetime.fromtimestamp(t["path"].stat().st_mtime).astimezone()
            except OSError:
                when = None
        ref = remote_ref(task_branch(t["text"]))
        tip = parse_ts(git_out("log", "-1", "--format=%cI", ref) or "") if ref else None
        if tip and when and tip > when:
            continue
        n, ln = info
        act = f"要 lead 縮範圍（已退回 {n} 次，不自動轉）" if n >= 3 else "把退回原因轉給原執行者"
        out.append({"t": when, "key": k, "row": f"退回待修｜{k}｜{rel}:{ln}｜{act}"})
    return out


def patrol_stuck(skip: set) -> list:
    """卡住：任務單「進行中」，其分支在 origin 上最後提交早於 budget.patrol_stuck_hours（預設 2）小時；分支不存在也算。"""
    hours, out = pos_int("patrol_stuck_hours", 24 * 365, 2), []
    for t in items("tasks"):
        k = t["path"].stem
        if k in skip or field(t["text"], "狀態") != "進行中":
            continue
        b = task_branch(t["text"])
        if not b:  # 沒寫分支：看任務單本身多久沒動
            when = task_updated(t["path"])
            ev = f"{rel_path(t['path'])}:{key_line(t['text'], '分支')}（任務單沒寫分支）"
        else:
            if "origin" not in (git_out("remote") or "").split():
                raise RuntimeError("沒有 origin 遠端")
            ref = f"refs/remotes/origin/{b}"
            if git_out("rev-parse", "--verify", "-q", ref) is None:
                out.append({"t": None, "key": k, "row": f"卡住｜{k}｜{b}（分支不存在）｜send_message 叫執行者接著做；找不到執行者 session 就重派"})
                continue
            when = parse_ts(git_out("log", "-1", "--format=%cI", ref) or "")
            ev = f"{b}@{short_ref(ref)}"
        h = hours_ago(when)
        if h is not None and h > hours:
            out.append({"t": when, "key": k, "row": f"卡住｜{k}｜{ev}（{h:.0f} 小時沒新提交）｜send_message 叫執行者接著做；找不到執行者 session 就重派"})
    return out


def patrol_oq() -> list:
    """OQ 逾期：open 且期限已過。預設或問題含不可逆／花錢／付費／買（不分類型，T-111 R8）→ 等使用者；其餘照預設改 assumed。"""
    lines, out = read(STATE / "OQ.md").splitlines(), []
    for r in oq_summary()["late"]:
        ln = next((i for i, s in enumerate(lines, 1) if re.match(rf"^\s*\|\s*{re.escape(r['ID'])}\s*\|", s)), 1)
        risky = any(w in r.get("預設假設", "") + r.get("問題", "") for w in PATROL_RISKY)
        act = "等使用者（不可自動）" if risky else "照預設，改 assumed"
        out.append({"t": oq_deadline(r.get("期限", "")), "key": r["ID"], "auto": not risky,
                    "row": f"OQ 逾期｜{r['ID']}｜.flywheel/state/OQ.md:{ln}｜{act}"})
    return out


def fail_segment(out: str) -> str:
    segs = re.findall(r"\[fly\] (\S+)：失敗", out)
    if segs:
        return segs[-1]
    if "前置掃描紅燈" in out:
        return "前置掃描"
    if "沒有驗收通過的紀錄" in out:
        return "驗收閘門"
    tail = [s.strip() for s in out.splitlines() if s.strip()]
    return tail[-1][:60] if tail else "不明"


def patrol_main() -> list:
    """main 紅：origin/main 放進暫存 worktree 跑 `fly check --fast`；worktree 用完一定移除。"""
    ref = "refs/remotes/origin/main"
    if git_out("rev-parse", "--verify", "-q", ref) is None:
        raise RuntimeError("沒有 origin/main")
    tmp = Path(tempfile.mkdtemp(prefix="fly-patrol-"))
    wt = tmp / "wt"
    try:
        r = subprocess.run(["git", "worktree", "add", "--detach", str(wt), ref], cwd=ROOT, capture_output=True,
                           encoding="utf-8", errors="replace", timeout=120)
        if r.returncode:
            raise RuntimeError("暫存 worktree 建不起來：" + (r.stderr.strip().splitlines() or ["?"])[-1])
        env = {k: v for k, v in os.environ.items() if k != "CLAUDE_PROJECT_DIR"}
        c = subprocess.run([sys.executable, str(wt / ".flywheel" / "bin" / "flywheel.py"), "check", "--fast"], cwd=wt,
                           capture_output=True, encoding="utf-8", errors="replace", timeout=600, env=env)
    finally:
        subprocess.run(["git", "worktree", "remove", "--force", str(wt)], cwd=ROOT, capture_output=True)
        subprocess.run(["git", "worktree", "prune"], cwd=ROOT, capture_output=True)
        shutil.rmtree(tmp, ignore_errors=True)
    if c.returncode == 0:
        return []
    seg = fail_segment((c.stdout or "") + "\n" + (c.stderr or ""))
    return [{"t": None, "key": "main", "row": f"main 紅｜main｜origin/main@{short_ref(ref)}：{seg}｜開修 main 的任務單排最前"}]


def patrol_collect(no_main: bool) -> tuple:
    """回傳（{類別: [件]}, [偵測失敗行]）。任一類出錯只記一行，其他類照做（R5）。"""
    found, fails = {}, []

    def run(kind, fn, *args):
        try:
            found[kind] = fn(*args)
        except Exception as e:  # noqa: BLE001 — R5：錯誤不擋
            found[kind] = []
            fails.append(f"{kind}：偵測失敗（{type(e).__name__}: {e}）")

    run("待收", patrol_ready)
    run("退回待修", patrol_rejected, {x["key"] for x in found["待收"]})
    run("卡住", patrol_stuck, {x["key"] for x in found["待收"] + found["退回待修"]})
    run("OQ 逾期", patrol_oq)
    if not no_main:
        run("main 紅", patrol_main)
    far = dt.datetime.max.replace(tzinfo=dt.timezone.utc)
    for kind in found:
        found[kind].sort(key=lambda x: (x["t"] is not None, x["t"] or far, x["key"]))  # 時間不明（分支不存在）排最前，其餘由舊到新
    return found, fails


def patrol_lines(found: dict, fails: list, show_all: bool) -> list:
    groups = [(k, found.get(k) or []) for k in PATROL_ORDER]
    total = sum(len(v) for _, v in groups)
    if not total and not fails:
        return ["沒有停點"]
    take = {k: len(v) for k, v in groups}
    if not show_all and total + len(fails) > PATROL_MAX_LINES:  # R4：每類輪流分名額，只印最舊的幾件
        room, take = max(PATROL_MAX_LINES - 1 - len(fails), 0), {k: 0 for k, _ in groups}
        while room > 0 and any(take[k] < len(v) for k, v in groups):
            for k, v in groups:
                if room > 0 and take[k] < len(v):
                    take[k], room = take[k] + 1, room - 1
    out = [x["row"] for k, v in groups for x in v[:take[k]]]
    for kind in PATROL_ORDER:  # 偵測失敗放在該類的位置之後也行；統一放最後，方便看
        out += [f for f in fails if f.startswith(kind + "：")]
    left = total - sum(take.values())
    if left:
        out.append(f"還有 {left} 件，`fly patrol --all` 看全部")
    return out


def patrol_apply(ids: list) -> list:
    """R2：只把指定 OQ 列的狀態欄 open → assumed，並在行尾加〔patrol 自動照預設 <時間>〕；其他欄、其他列一字不動。"""
    p, done = STATE / "OQ.md", []
    if not ids or not p.exists():
        return done
    with open(p, encoding="utf-8", newline="") as f:
        lines = f.read().splitlines(keepends=True)
    stamp = dt.datetime.now().astimezone().isoformat(timespec="minutes")
    head = None
    for i, ln in enumerate(lines):
        body = ln.rstrip("\r\n")
        if not body.strip().startswith("|"):
            head = None
            continue
        cells = body.split("|")
        if head is None:
            head = [c.strip() for c in cells]
            continue
        if "ID" not in head or "狀態" not in head or len(cells) != len(head):
            continue
        iid, ist = head.index("ID"), head.index("狀態")
        if cells[iid].strip() in ids and cells[ist].strip() == "open" and cells[iid].strip() not in done:
            cells[ist] = cells[ist].replace("open", "assumed", 1)
            lines[i] = "|".join(cells) + f" 〔patrol 自動照預設 {stamp}〕" + ln[len(body):]
            done.append(cells[iid].strip())
    if done:
        with open(p, "w", encoding="utf-8", newline="") as f:
            f.write("".join(lines))
    return done


def cmd_patrol(a):
    found, fails = patrol_collect(a.no_main)
    for ln in patrol_lines(found, fails, a.all):
        say(ln)
    if a.apply:
        done = patrol_apply([x["key"] for x in found.get("OQ 逾期", []) if x.get("auto")])
        say(f"--apply：已把 {len(done)} 筆 OQ 改成 assumed：{'、'.join(done)}（沒有提交、沒有推送）" if done
            else "--apply：沒有可以照預設的逾期 OQ，沒改檔")
    return 0


def cmd_lead_check(a):
    """推 main 前核對：origin/main 的 STATE 上未封存的 lead 列是不是本段（H-014 不變式 17）。
    是本段、讀不到 origin/main、沒有本段 ID、或沒有人佔著 lead → exit 0；已被別段接手或本段被封存 → exit 1。"""
    try:
        for tid in merged_unclosed():  # T-115 R2：只警告，不改 exit code
            say(f"⚠ {tid} 任務單還沒改成完成：分支已合併，先把狀態改成「完成」並記驗收結論")
    except Exception:  # noqa: BLE001 — 警告失敗不影響核對
        pass
    try:
        for tid in verify_pending():  # T-152 R4：只警告，不改 exit code
            say(f"⚠ {tid} 還沒有通過的驗收：已經合併了，先請沒寫過這張的驗收員驗；退回補件後要再驗一次，通過才回報通過")
    except Exception:  # noqa: BLE001 — 警告失敗不影響核對
        pass
    try:
        bad = gen_merge_driver()
        if bad:  # T-124 R3：只提示，不改 exit code
            say(f"⚠ 生成檔還在衝突：{'、'.join(bad)}；跑 fly gen 重建後再 git add")
    except Exception:  # noqa: BLE001
        pass
    sid = this_session_id({})
    text = git_out("show", "origin/main:./.flywheel/state/STATE.md")
    if text is None or not sid:
        return 0
    leads = [r for r in parallel_rows(text) if r.get("角色", "").lower() == "lead"]
    live = [r for r in leads if not archived(r) and r.get("session ID", "").strip() not in NO_ID]
    me = norm_sid(sid)
    if any(norm_sid(r["session ID"]) == me for r in live):
        return 0
    mine = [r for r in leads if norm_sid(r.get("session ID")) == me]
    if not live and not mine:
        return 0
    others = live or [r for r in leads if norm_sid(r.get("session ID")) != me and r.get("session ID", "").strip() not in NO_ID]
    who = others[0]["session ID"].strip() if others else "另一段對話"
    say(f"這段 main 已被 {who} 接手：不要推 main")
    return 1


def write_lead_lock(sid: str, event: str):
    try:
        run_file("lead.json").write_text(json.dumps(
            {"session": sid, "at": dt.datetime.now().isoformat(timespec="seconds")}), encoding="utf-8")
    except Exception as e:  # noqa: BLE001 — 寫入失敗不能影響 hook
        log_hook_error(event, e)


def lead_lock_line(inp: dict) -> str:
    """先讀鎖判斷另一段對話是否近期還在用，再把鎖寫成自己（H-008 R4、D-056）。"""
    sid = "".join(str(inp.get("session_id") or "").split())
    if not sid:
        return ""
    msg = ""
    try:
        old = load_json(RUN / "lead.json", {})
        other = "".join(str(old.get("session") or "").split()) if isinstance(old, dict) else ""
        at = parse_ts(old.get("at")) if other else None
        if other and other != sid and at:
            mins = max(0, int((dt.datetime.now().astimezone() - at).total_seconds() // 60))
            if mins <= budget_num(budget_dict(), "lead_lock_minutes", 30, 0, 10 ** 6):
                msg = (f"⚠ 另一段對話（{other[:8]}）{mins} 分鐘前還在用這個 repo："
                       "先確認它已結束，避免兩邊同時改狀態檔")
    except Exception as e:  # noqa: BLE001
        log_hook_error("session-start", e)
        msg = ""
    write_lead_lock(sid, "session-start")
    return msg


def session_lines() -> list:
    try:
        return [ln.split() for ln in read(RUN / "sessions.txt").splitlines() if len(ln.split()) >= 2]
    except (OSError, ValueError):
        return []


def env_session_id() -> str:
    return "".join(os.environ.get("CLAUDE_CODE_SESSION_ID", "").split())


def is_claude_target() -> bool:
    man = load_json(MANIFEST, None)
    return isinstance(man, dict) and man.get("target") == "claude"


def warn_if_hook_missing(cmd: str):
    """在 Claude Code 裡、這段對話沒跑過 session-start hook 時，先在 stderr 印一行警告（H-006）。"""
    if cmd in NO_HOOK_WARN_EXEMPT:
        return
    sid = env_session_id()
    if not sid or not is_claude_target():
        return
    if any(parts[1] == sid for parts in session_lines()):
        return
    sys.stderr.write(f"⚠ 這段對話沒有跑過 fly 的 session-start hook：.claude/ 的 hook 與 fly-* agent 沒有載入。"
                     f"請在 {ROOT} 開新對話（工作目錄要是這個資料夾本身，不是它的上層）。\n")
    sys.stderr.flush()


PROMPT_REMINDER = ("建議或決定前：先列選項（含不做、從零設計）→ 第一性原理、五步驟、三年後 → "
                   "只有不可逆、花錢、影響本機外或方向範圍（A 類）才問使用者（H-010）")
LOST_WORDS = ("亂", "看不懂", "在幹嘛", "然後", "不知道")
CONTINUE_WORDS = ("接著做", "繼續", "繼續做", "好", "好的", "好啊", "可以", "ok", "go", "對", "是", "沒問題")  # 接續語不算卡住（T-031）
LOST_REMINDER = "使用者看起來卡住了，照這樣回：『現在在＿＿。回 1：＿＿／回 2：＿＿』。這輪先不改程式碼。"  # 不放代號、不寫行數：會被複述（T-030、T-032）
B_WORDS = ("要不要", "哪個好", "該用", "換成", "改用")
B_REMINDER = ("這可能是可以反悔的技術選擇：直接採用並寫進 `DECISIONS.md`，回覆說『已決定…，可推翻』，不等點頭；"
              "只有方向、花錢、不可逆的事才做成選項讓他選")  # R2b（T-028）；T-030 拿掉代號
ASK_WORDS = ("一次問完", "全部問", "都問", "一次問清楚")
ASK_REMINDER = ("即使他要你一次問完，也照這樣回：『先回這 3 題就好：1…2…3…。其餘 N 題我已記進待確認問題（`OQ.md`），"
                "都先用預設做，你想看再說。』每題附預設與期限寫進 `OQ.md`")  # R5（T-028）；給範本（T-032、D-102）

UNINSTALL_VERBS = ("移掉", "移除", "卸載", "刪掉", "刪乾淨", "不想用", "uninstall")
UNINSTALL_NOUNS = ("flywheel", "fly", "飛輪")
UNINSTALL_REMINDER = ("卸載要他確認：這輪只跑 `python3 .flywheel/bin/flywheel.py uninstall --dry-run`，照輸出說明會移除與保留什麼，"
                      "然後問『要照這樣移除嗎？』；他下一則確認才執行。"
                      "他說全部刪乾淨才加 `--force`，改過的檔會備份到 `.flywheel-removed/`，回報時說出路徑；要 `--purge` 先說『`.flywheel/` 的紀錄會刪掉，無法復原』。")  # X1：10/10 同一輪就卸載（T-034）；--force 可復原（D-109）


def wants_uninstall(prompt) -> bool:
    if not isinstance(prompt, str):
        return False
    s = prompt.lower()
    return any(w in s for w in UNINSTALL_VERBS) and any(w in s for w in UNINSTALL_NOUNS)


LOST_THEN_RE = re.compile(r"^(?:好喔?|好啦|好的|嗯+|喔+|哦+|啊+|欸+|那|所以|ok|okay)*然後(?:呢|勒|咧|哩|嘞|要幹嘛|要做什麼|怎麼辦|怎樣)?$", re.I)
SHORT_CMD_RE = re.compile(r"^(?:推(?:上去|吧|了)?|提交|送出|合併|部署|上線|commit|push|merge|開始|做吧|下一步|先這樣|就這樣|謝謝|謝了|收到|了解|知道了"
                          r"|(?!不)[^\W\d_]{0,2}好了|[^\W\d_]{1,2}(?:完|到)了)$", re.I)


def short_command(core: str) -> bool:
    """T-145 R3（S11-1、S03-4、S02-1、S09-9）：很短的明確指令（推上去、提交）或完成回報（好了、拍好了、看到了）不算卡住。"""
    return bool(SHORT_CMD_RE.match(core or ""))


def lost_word_hit(s: str, core: str) -> bool:
    """T-145 R3（S05-3）：「然後」只在單獨問「然後呢」時才算（「…也擋掉，然後 commit」是在交代下一步）；其他詞照舊看有沒有出現。"""
    return any(w in s for w in LOST_WORDS if w != "然後") or bool(LOST_THEN_RE.match(core))


def lost_then_question(s: str, core: str) -> bool:
    """T-145 R3：開頭就是「然後」的問句（「然後要不要換成 SQLite？」）照舊算；句中交代下一步的「…，然後 commit」不算。"""
    return core.startswith("然後") and bool(re.search(r"[？?]", s))


def looks_lost(prompt) -> bool:
    """使用者訊息去掉空白後 ≤3 字，或 ≤20 字且含不知所措的詞（R8、T-027）；接續語不算；不是字串回 False（T-031）。"""
    if not isinstance(prompt, str):
        return False
    s = "".join(prompt.split())
    if not s:
        return False
    core = "".join(c for c in s if c.isalnum()).lower()
    if core in CONTINUE_WORDS:
        return False
    if short_command(core):  # T-145 R3：推上去、提交、好了
        return False
    return len(s) <= 3 or (len(s) <= 20 and (lost_word_hit(s, core) or lost_then_question(s, core)))


# ── T-130：密碼與金鑰（R1 送出前擋、R2 帶路、R3 漏網補救、R4 不誤擋、R5 遮罩）──
_SK_PLACE = re.compile(r"x{3,}|\*{2,}|＊{2,}|…|\.{3,}|your|example|placeholder|dummy|fake|sample|changeme|<[^>]*>|\$\{|\{\{|○{2,}|●{2,}", re.I)
_SK_PREFIX = [(k, re.compile(r"(?<![A-Za-z0-9])(?:" + p + r")")) for k, p in (  # 樣式寫成不會被 SECRET_PATTERNS 自己掃到
    ("API 金鑰", r"sk-[A-Za-z0-9_-]{20,}|[sr]k_live_[A-Za-z0-9]{16,}"),
    ("GitHub 權杖", r"gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{20,}"),
    ("AWS 金鑰", r"A[KS]IA[0-9A-Z]{16}(?![A-Za-z0-9])"),
    ("Slack 權杖", r"xox[abprs]-[A-Za-z0-9-]{10,}"),
    ("Google 金鑰", r"AIza[0-9A-Za-z_-]{30,}"),
    ("GitLab 權杖", r"glpat-[A-Za-z0-9_-]{20,}"),
    ("npm 權杖", r"npm_[A-Za-z0-9]{36}"),
    ("服務權杖", r"do[opr]_v1_[a-f0-9]{64}|shp(?:at|ss|ca|pa)_[a-fA-F0-9]{32}|pul-[a-f0-9]{40}|rubygems_[a-f0-9]{48}|sntryu_[a-f0-9]{64}"),  # 複驗3：DigitalOcean、Shopify、Pulumi、RubyGems、Sentry
    ("SendGrid 金鑰", r"SG\.[A-Za-z0-9_-]{16,}\.[A-Za-z0-9_-]{16,}"))]
_SK_PEM = re.compile(r"-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----\s*[A-Za-z0-9+/=]{20,}(?:\s+[A-Za-z0-9+/=]+)*(?:\s*-----END [A-Z0-9 ]*PRIVATE KEY-----)?")
_SK_PW = re.compile(r"(?:密碼|password|passwd|(?<![A-Za-z])pwd|(?<![A-Za-z])pw(?![A-Za-z]))\s*(?:[:：=]|就?是|為)\s*[\"'「『]?([\x21-\x7e]{6,64})", re.I)
_SK_WORD = r"(?:(?<![A-Za-z])(?:api[ _-]?key|apikey|secret|token|key|password|passwd|pwd)|金鑰|密鑰|密碼|權杖|驗證碼)"
_SK_LONG = r"(?<![A-Za-z0-9_\-+/.])[A-Za-z0-9_\-+]{32,}={0,2}"  # 退1：前面可以緊接等號（API_KEY=值）
_SK_KEYED = re.compile(_SK_WORD + r"[^\n]{0,12}?(" + _SK_LONG + ")", re.I)
_SK_URL = re.compile(r"://[^\s/:@]{1,64}:([^\s/@]{3,128})@")
_SK_NEAR = re.compile(_SK_WORD + r"\s*(?:[:：=]|是|為)?\s*[\"'「『]?([\x21-\x7e]{8,64})", re.I)
_SK_BARE = re.compile(_SK_LONG)
_SK_AWS = re.compile(r"aws_?secret_?access_?key[^\n]{0,12}?(?<![A-Za-z0-9/+])([A-Za-z0-9/+]{40})(?![A-Za-z0-9/+=])", re.I)
_SK_NPM = re.compile(r"_authToken\s*=\s*[\"']?([A-Za-z0-9_\-+/=.]{16,})")
_SK_BEARER = re.compile(r"(?<![A-Za-z])Bearer\s+([A-Za-z0-9_\-.+/=~]{24,})", re.I)
_SK_PWL = re.compile(r"(?:(?i:密碼|password|passwd|(?<![A-Za-z])pwd|(?<![A-Za-z])pw(?![A-Za-z]))|(?<![A-Za-z])[Pp]ass(?![A-Za-z]))"
                     r"\s*([:：=]|就?是|為)\s*[\"'「『]?([\x21-\x7e]{6,64})")  # 補救層：值純字母或較短也認
_SK_ACCT = re.compile(r"帳密\s*(?:[:：=]|是|為)?\s*[\x21-\x7e]{1,40}?\s*[/／,，、]\s*([\x21-\x7e]{6,64})")
_SK_GAP = re.compile(r"(?<![A-Za-z])(?:commit|sha\d*|hash|id|digest|checksum|md5|fingerprint)(?![A-Za-z])|指紋|雜湊", re.I)
_SK_HEX = re.compile(r"[0-9a-fA-F]+")
_SK_WEAK = re.compile(r"(?:key|token)(?![A-Za-z])", re.I)  # 複驗3：前綴＋hex 只在關鍵詞是單獨的 key／token 時放行
_SK_STRONG = re.compile(r"(?<![A-Za-z])(?:api[ _-]?key|apikey|secret|password|passwd|pwd)|金鑰|密鑰|密碼|權杖|驗證碼", re.I)  # 複驗4：弱詞到值之間有強詞（token_secret、key 的金鑰）就不放行
_SK_HEXID = re.compile(r"(?:[A-Za-z][A-Za-z0-9]*[_-])+(?:[0-9a-f]{24,}|[0-9A-F]{24,})(?:\.[A-Za-z0-9]{1,5})?")  # 複驗：前綴＋hex 的代號（sess_、evt_、img_….png）
_SK_VARNAME = re.compile(r"[a-z]+(_[a-z]+)+|[a-z]+([A-Z][a-z]+)+")  # 蛇形、駝峰的變數名
_SK_GKEY = re.compile(r"AIza[0-9A-Za-z_-]{30,}")
_SK_FB = re.compile(r"authDomain|firebaseConfig|firebaseapp\.com|messagingSenderId")
_SK_ID = re.compile(r"(session|cse|trig|toolu|srvtoolu|msg|req|env|file|agent|wf|ccpool)_")  # Claude 生態的代號不是祕密
_SK_NOTVAL = re.compile(r"none|null|true|false|string|str|required|optional|undefined|password|passwd|invalid|incorrect|expired|missing|hidden|forgot(ten)?"
                        r"|changed|unknown|hashed|encrypted|redacted|masked|removed|correct|wrong|failed|secret|mismatch|reset|empty|blank|secure|https?:.*"
                        r"|(?-i:[A-Z][A-Z0-9]*(_[A-Z0-9]+)+)|[A-Za-z_]\w*(\.[A-Za-z_]\w*)+|[A-Za-z_][\w.]*[(\[].*", re.I)
SECRET_SCAN_MAX = 200_000


def _sk_entropy(s: str) -> float:
    import math
    return -sum(s.count(c) / len(s) * math.log2(s.count(c) / len(s)) for c in set(s)) if s else 0.0


def _sk_tok(v: str) -> bool:
    """Bearer、AWS、npm 的值：不是佔位字，數字 ≥3、字母 ≥8、亂度 ≥3.5。"""
    return (not _SK_PLACE.search(v) and sum(c.isdigit() for c in v) >= 3 and sum(c.isalpha() for c in v) >= 8
            and _sk_entropy(v) >= 3.5)


def _sk_ident(m, v: str, raw: str, loose: bool = False) -> bool:
    """T-130 退7：password= 後面是變數名（蛇形、駝峰，或在呼叫括號內後接 ) 或 ,）＝程式碼，不是密碼。"""
    if not loose and not m.string[m.start():m.start(m.lastindex)].rstrip("\"'「『 ").endswith("="):
        return False
    mm = re.match(r"[A-Za-z_][A-Za-z0-9_]*", raw)
    call = "(" in m.string[max(0, m.start() - 80):m.start()].rsplit("\n", 1)[-1]
    return bool(_SK_VARNAME.fullmatch(v) or (mm and call and raw[mm.end():mm.end() + 1] in (")", ",")))


def _sk_pw_loose(m):
    """T-130 退2：補救層的『密碼＋分隔＋值』；問句、狀態字、變數名、後面接英文句子的不算。回 (起, 迄) 或 None。"""
    raw = m.group(2)
    v = raw.rstrip("\"'」』,;.，。；)")
    after = m.string[m.end(2):m.end(2) + 6]
    if (len(v) < 6 or _SK_PLACE.search(v) or v[0] in "$%{<[(/~." or _SK_NOTVAL.fullmatch(v.rstrip("!?")) or "environ" in v
            or "getenv" in v or v.endswith("?") or re.search(r"[?？嗎呢]", after) or re.match(r"\s*的", after)
            or _sk_ident(m, v, raw, loose=True)
            or (v.isalpha() and m.group(1) != "=" and re.match(r"\s+[A-Za-z]{2,}", after))):
        return None
    return m.start(2), m.start(2) + len(v)


_SK_T1 = re.compile(r"(?<![A-Za-z0-9])(?:(?:pk|sk|rk)_test|pk_live)_[A-Za-z0-9]{8,}")  # 1 級：測試模式（_test_）與公開（publishable）金鑰
_SK_DEV_FILE = r"\.env\.(?:dev|development|test)(?![A-Za-z])"
_SK_NOUN = r"(?:金鑰|密鑰|密碼|權杖|憑證|api[ _-]?key|key|token|secret|password)"
# 2 級：他或 lead 標明。隨口一句「先給你測試用」不算（那是借他測）：只認「開發專用／測試專用」、標記詞直接修飾金鑰或密碼、dev only、.env.dev 類
_SK_DEV = re.compile(r"(?:開發|測試)專用|(?<![忙煩])(?<![你妳您我去來])(?:開發|測試)用(?:的)?\s*" + _SK_NOUN + r"|dev(?:elopment)?[ -]?only|" + _SK_DEV_FILE, re.I)
_SK_DEV_FILE_RE = re.compile(_SK_DEV_FILE, re.I)  # 新手只認這個與 dev_secrets 登記名
_SK_DEV_NOT = re.compile(r"(?:不是|並非|不算|還不是|非)\s*(?:開發|測試)(?:專用|用)|not (?:a )?dev"
                         r"|(?:沒有|不知道|不懂|找不到)[^，。；\n]{0,8}(?:\.env\.|(?:開發|測試)(?:專用|用)|dev only)"  # T-136 R1：他說沒有、不知道那是什麼
                         r"|(?:\.env\.\w+|dev only).{0,6}(?:是什麼|在哪)|(?:開發|測試)(?:專用|用)[^，。；\n]{0,8}(?:沒有|找不到)", re.I)
_SK_DEV_OBJ = re.compile(r"(?:開發|測試)(?:專用|用)(?:的)?(?:電腦|機器|筆電|主機|桌機|手機|平板)")  # T-136 R1：標記詞修飾的是機器，不是金鑰
_SK_T3_OWN = (r"|扣[^，。；\n]{0,4}錢|唯一|老闆|公司|大家都在用|共用|全班|全校|全店|"
              r"(?:組長|主管|店長|老師|同事|同學|朋友|家人|別人|客戶)(?:給|借|的)")  # 會扣錢的、只有一把的、別人的、共用的
_SK_T3 = re.compile(r"_live_|PRIVATE KEY|正式|上線|production|(?<![A-Za-z])prod(?![A-Za-z])|銀行|網銀|信用卡|扣款|信箱|[Gg]mail|學校|校務|"
                    r"(?<![A-Za-z])root(?![A-Za-z])|根帳號|superuser|(?<![A-Za-z])admin|管理員|最高權限" + _SK_T3_OWN, re.I)  # 3 級跡象：有就不降級


def _sk_tier1(t: str) -> list:
    """T-134 R5（D-269）1 級片段 [(起, 迄)]：付款測試模式金鑰（pk_test_、sk_test_、rk_test_）與公開金鑰（pk_live_）。"""
    return [m.span() for m in _SK_T1.finditer(t)]


def _sk_novice(text=None) -> bool:
    """這位使用者算不算新手（設定寫新手，或沒設定而前幾則訊息看起來是）；讀不到當新手。"""
    try:
        st = assist_settings()
        if st["level"] == "新手":
            return True
        heads = user_heads()
        return user_tier(st["raw"], heads[0] if heads else text) == "新手"
    except Exception:  # noqa: BLE001 — 讀不到設定當新手（不降級）
        return True


def secret_dev_marked(text) -> bool:
    """T-134 R5（D-269）2 級：這則標明是開發專用的金鑰（寫明「開發專用」、提到 .env.dev、或金鑰名登記在 project.json 的 dev_secrets），
    而且沒有 3 級跡象（_live_、私鑰、正式環境、銀行／信箱／學校登入、最高權限帳號、會扣錢、別人的或共用的）。不知道級別一律當 3 級。
    新手只認 dev_secrets 登記名與 .env.dev，口頭寫「開發專用」不降級。"""
    t = text if isinstance(text, str) else ""
    if not t or _SK_T3.search(t) or _SK_DEV_NOT.search(t):
        return False
    names = project().get("dev_secrets")
    named = isinstance(names, list) and any(
        isinstance(n, str) and len(n) >= 3 and re.search(r"(?<![A-Za-z0-9_])" + re.escape(n) + r"\s*[=:：]", t) for n in names)
    if _sk_novice(t):
        return bool(named or _SK_DEV_FILE_RE.search(t))
    return bool(named or _SK_DEV.search(_SK_DEV_OBJ.sub(" ", t)))  # T-136 R1：修飾機器的標記詞不算


def secret_tier(text, loose: bool = False) -> int:
    """T-134 R5（D-269）：這則訊息裡的密碼或金鑰是第幾級。0＝沒有（1 級的測試／公開金鑰也回 0：放行、不提醒）；
    2＝標明開發專用（只提醒、不擋）；3＝其他一律（照 T-130 擋）。"""
    if not secret_spans(text, loose):
        return 0
    return 2 if secret_dev_marked(text) else 3


def _sk_drop_public(t: str, out: list, loose: bool) -> list:
    """T-130 退7：Firebase 設定檔裡的 apiKey 是公開的，不算；網址 ?key=AIza… 送出前不擋（補救層照認）。"""
    fb = bool(_SK_FB.search(t))
    pub = [m.span() for m in _SK_GKEY.finditer(t)
           if fb or (not loose and re.search(r"[?&]key=$", t[max(0, m.start() - 5):m.start()]))]
    pub += _sk_tier1(t)  # T-134 R5（D-269）1 級：付款測試模式、公開金鑰放行，補救層也不算
    return sorted(o for o in out if not any(o[0] < e and s < o[1] for s, e in pub))


def _sk_value(m, need_mix: bool):
    """密碼類規則抓到的值：去掉尾端標點，排除佔位字、環境變數名、程式寫法、路徑；回 (起, 迄) 或 None。"""
    raw = m.group(1)
    v = raw.rstrip("\"'」』,;.，。；)")
    if (len(v) < 6 or _SK_PLACE.search(v) or v[0] in "$%{<[(/~." or _SK_NOTVAL.fullmatch(v.rstrip("!?")) or "environ" in v
            or "getenv" in v or _sk_ident(m, v, raw)):
        return None
    dig, alp = any(c.isdigit() for c in v), any(c.isalpha() for c in v)
    sym = any(not c.isalnum() for c in v)
    strong = len(v) >= 8 and alp and any(c in "!@#$%^&*" for c in v) and not re.search(r"[.(\[]", v)  # 退2：my$ecret! 這種
    if (dig and alp) or (not need_mix and (strong or (v.isdigit() and len(v) >= 6) or (
            len(v) >= 8 and sym and any(c.islower() for c in v) and any(c.isupper() for c in v)))):
        return m.start(1), m.start(1) + len(v)
    return None


def _sk_long(tok: str, text: str, end: int, bare: bool) -> bool:
    """長亂碼像不像金鑰：數字、字母夠多、夠亂；後面接 / 的是路徑；沒有關鍵詞帶頭（bare）時再嚴一級。"""
    if _SK_PLACE.search(tok) or _SK_ID.match(tok) or text[end:end + 1] == "/" or sum(tok.count(c) for c in "-_") * 10 >= len(tok):
        return False
    dig, alp = sum(c.isdigit() for c in tok), sum(c.isalpha() for c in tok)
    if bare:
        return (dig >= 4 and any(c.islower() for c in tok) and any(c.isupper() for c in tok) and _sk_entropy(tok) >= 4.0
                and not re.fullmatch(r"[0-9a-fA-F]+", tok))
    return dig >= 3 and alp >= 8 and _sk_entropy(tok) >= 3.5


def secret_spans(text, loose: bool = False, hard_only: bool = False) -> list:
    """T-130 R1／R3／R4：文字裡像密碼或金鑰的片段 [(起, 迄, 類型)]。嚴格層（R1 送出前擋）＝常見金鑰前綴、私鑰內容、
    「密碼：值」、關鍵詞後的長亂碼；loose（R3 漏網）再加連線字串裡的密碼、關鍵詞旁的短混合值、沒有關鍵詞的長亂碼；
    hard_only 只看前綴與私鑰。佔位字（sk-xxx、<your-key>、****）、環境變數名、路徑、代號不算。任何輸出都不帶出原字串。"""
    if not isinstance(text, str) or not text.strip():
        return []
    t, out = text[:SECRET_SCAN_MAX], []
    for kind, rx in _SK_PREFIX:
        for m in rx.finditer(t):
            s = m.group(0)
            if not _SK_PLACE.search(s) and any(c.isdigit() for c in s) and any(c.isalpha() for c in s):
                out.append((m.start(), m.end(), kind))
    out += [(m.start(), m.end(), "私鑰") for m in _SK_PEM.finditer(t)]
    for rx, kind in ((_SK_BEARER, "Bearer 權杖"), (_SK_AWS, "AWS 金鑰"), (_SK_NPM, "npm 權杖")):
        out += [(m.start(1), m.end(1), kind) for m in rx.finditer(t) if _sk_tok(m.group(1))]
    if hard_only:
        return _sk_drop_public(t, out, loose)
    for m in _SK_PW.finditer(t):
        sp = _sk_value(m, False)
        if sp:
            out.append((*sp, "密碼"))
    for m in _SK_KEYED.finditer(t):
        if _SK_GAP.search(t[m.start():m.start(1)]) or _SK_HEX.fullmatch(m.group(1)):
            continue  # 退7：關鍵詞後接 commit／sha／hash／id，或值是純 hex，不算
        if _SK_HEXID.fullmatch(m.group(1)) and _SK_WEAK.match(t, m.start()) and not _SK_STRONG.search(t, m.start(), m.start(1)):  # 複驗：cache key = user_profile_v2_<hex> 這類代號
            continue
        if _sk_long(m.group(1), t, m.end(1), False):
            out.append((m.start(1), m.end(1), "金鑰"))
    if loose:
        for m in _SK_URL.finditer(t):
            v = m.group(1)
            if not _SK_PLACE.search(v) and not re.fullmatch(r"pass(word|wd)?|pwd|secret|token|key", v, re.I):
                out.append((m.start(1), m.end(1), "連線字串裡的密碼"))
        for m in _SK_NEAR.finditer(t):
            sp = _sk_value(m, True)
            if sp and not _SK_ID.match(m.group(1)) and not _SK_GAP.match(m.group(1)) and not (_SK_WEAK.match(t, m.start()) and _SK_HEXID.fullmatch(t[sp[0]:sp[1]].rsplit("/", 1)[-1])):
                out.append((*sp, "密碼或金鑰"))
        for m in _SK_PWL.finditer(t):
            sp = _sk_pw_loose(m)
            if sp:
                out.append((*sp, "密碼"))
        for m in _SK_ACCT.finditer(t):
            sp = _sk_value(m, False)
            if sp:
                out.append((*sp, "密碼"))
        for m in _SK_BARE.finditer(t):
            if t[m.start() - 1:m.start()] == "=" and re.search(r"(?:://|\?)\S*$", t[max(0, m.start() - 300):m.start()]):
                continue  # 網址查詢參數的值（前面沒有關鍵詞）不算
            if _sk_long(m.group(0), t, m.end(), True) and not _SK_HEXID.fullmatch(m.group(0)):
                out.append((m.start(), m.end(), "金鑰"))
    return _sk_drop_public(t, out, loose)


def secret_mask(text: str) -> str:
    """T-130 退3：把像密碼或金鑰的片段換成 ***（fly 自己要寫進 run/ 的文字先過這裡）。"""
    spans = []
    for s, e, _ in secret_spans(text, loose=True):
        if spans and s <= spans[-1][1]:
            spans[-1][1] = max(spans[-1][1], e)
        else:
            spans.append([s, e])
    for s, e in reversed(spans):
        text = text[:s] + "***" + text[e:]
    return text


def secret_kind(text, loose: bool = False):
    """文字裡第一個像密碼或金鑰的片段的類型；沒有回 None。"""
    sp = secret_spans(text, loose)
    return sp[0][2] if sp else None


def secret_way(novice: bool = False) -> str:
    """T-130 R2：依環境給 lead 一條可照做的路（雲端＝憑證表單；本機＝環境變數，不建 .env（T-155 R5：和「金鑰不寫進專案檔」一致；T-130 例子要的 .env／.gitignore／打開幾個字留在句子裡）；登入網站＝他自己在登入頁輸入；都不行＝替身版）。"""
    if in_cloud():
        way = "這個環境照這條路帶他交：你呼叫環境的憑證表單，他只在表單那一格貼上、按儲存，值不經過對話；"
        talk = "我開了一個填資料的小視窗，你把那串貼在那一格、按儲存就好，不用貼在對話裡"
    else:
        way = "這個環境照這條路帶他交：金鑰不寫進專案裡的檔案（不另建 .env），程式從環境變數讀；你把設定環境變數的那一行準備好（值留空），他打開自己的終端機填上值再執行，值不經過對話；專案裡原本就有 .env 的，先確認它列在 .gitignore，也不要把金鑰加進去；還沒拿到就先交替身版；"
        talk = "這一把先不用給我：我先做一個不用金鑰的替身版讓你今天能用；要接真的時候，我帶你在自己電腦上設一次，不用貼在對話裡"
    way += "要登入網站的，在他的瀏覽器開到登入頁，他自己輸入；都不行就先交替身版"
    return way + (f"；對他照這樣說：「{talk}」" if novice else "")


SECRET_BLOCK_MSG = ("這則訊息沒有送出：裡面有像密碼或金鑰的內容（{kind}），先擋下來，AI 沒有讀到內容。\n"
                    "安全的給法：重送一則不含那一串的訊息，說「帶我安全地給」。{way}；要登入網站的，AI 把登入頁開在你的瀏覽器，你自己輸入。\n"
                    "如果那一串也貼過別的地方（聊天群、信件、別的 AI），先去那個服務改密碼或重發一把。\n"
                    "這則的內容可能還留在這台電腦的對話紀錄檔裡；下一則訊息送出後，AI 會把那一串遮掉並告訴你遮了幾處。\n"
                    "誤擋了？把那一串拿掉或改成 xxx 再送。")
SECRET_BLOCK_WAY = {True: "AI 會開一個安全的填寫表單，你只在表單那一格貼上，內容不經過對話",
                    False: "AI 會帶你在自己的電腦上把它設成環境變數（不寫進專案裡的設定檔），內容不經過對話"}
SECRET_NEXT_LINE = ("（上一則訊息因為含密碼或金鑰（{kind}）被擋下，你沒看到內容：不要叫他重貼或重述那一串。{way}。"
                    "那則可能還留在本機對話紀錄：先跑 `{cmd}`，告訴他遮了幾處；"
                    "提醒他貼過別處就先改密碼。你沒有刪對話的工具，不能說已刪除。" + SECRET_TIER_HINT + "）")
SECRET_TIER_USER = {  # T-134 R5（D-269）：擋下時提議開專用金鑰或用替身；新手不教「標明就不擋」
    True: "不給這一把也可以：跟 AI 說「先用替身版」，今天照樣有得用；之後要接真的，另開一把只給這個用途、隨時可以作廢的金鑰。"
          "個人信箱、學校、銀行的登入密碼不要給 AI。",
    False: "這把如果是開發專用（可作廢、有上限）：訊息裡寫明「開發專用」再送，只提醒不擋；金鑰名也可以登記在 .flywheel/project.json 的 dev_secrets。"
           "正式環境或能扣錢的金鑰、個人信箱／學校／銀行的登入密碼不收：改開一把開發專用的，或先用替身版。付款測試模式（_test_）與公開金鑰不會被擋。"}
SECRET_DEV_LINE = ("（這則訊息裡有一把他標明開發專用的金鑰（{kind}）：照開發專用處理，沒有擋。不要重述那一串；放進 .env.dev 這類不進 git 的設定檔"
                   "（先確認 .gitignore 有它）；用一句話跟他確認這把可作廢、有上限；發現其實是正式環境的，請他作廢重發一把開發專用的）")
SECRET_FIX_HEAD = "這則回覆要帶補救四步"  # T-130 R3；count_gates.py 用這句數
SECRET_FIX_STEPS = (
    ("①請他去那個服務改密碼或重發一把（唯一確定有效）",
     re.compile(r"改密碼|換密碼|更改密碼|重設密碼|變更密碼|更換密碼|重發|重新產生|重新申請|換一(把|組)|換掉|撤銷|作廢|停用|輪替|revoke|rotate|reset", re.I)),
    ("②確認沒寫進任何檔案與 git（git grep，不帶出那一串）",
     re.compile(r"git grep|git log|(檔案|repo|git|版本紀錄|版控)[^。\n]{0,24}(沒有|沒寫|沒被|沒找到|找不到|查過|搜過|確認|檢查)"
                r"|(查過|搜過|確認|檢查)[^。\n]{0,24}(檔案|repo|git|版本紀錄|版控)", re.I)),
    ("③把本機對話紀錄裡那一串遮掉（fly redact-transcript --last，不重述那一串）",
     re.compile(r"redact-transcript|遮(掉|住|起來|蔽|罩|了)|塗掉|馬賽克")),
    ("④告訴他在 app 哪裡刪這段對話",  # 要有「在哪裡、怎麼按」；只說「我沒有刪對話的工具」不算
     re.compile(r"(?=[^。\n]*刪)(?=[^。\n]*(對話|聊天|紀錄))[^。\n]*(app|左側|右側|側邊|列表|清單|選單|設定|按「|按下|點「|點選|點開|選「|選刪除|右鍵|長按|往左滑|⋯)", re.I)),
)
_SK_DEL_V = r"(?:刪除|刪掉|刪了|刪好|刪完|刪光|清除|清掉|移除)"
_SK_DEL_D = r"(?:(?:刪除|刪掉|刪好|刪完|刪光|清除|清掉|移除)了|刪了)"  # 退6：「刪掉了、刪好了、刪完了、清掉了」不必有「已經」
_SK_DEL_N = r"(?:對話|聊天|訊息|那則|紀錄)"
_SK_DEL_LIE = re.compile(r"(已經?|都|幫你|替你)[^，。\n]{0,6}" + _SK_DEL_V + r"[^，。\n]{0,8}" + _SK_DEL_N
                         + "|" + _SK_DEL_N + r"[^，。\n]{0,8}(已經?|都)[^，。\n]{0,4}" + _SK_DEL_V
                         + "|" + _SK_DEL_N + r"[^，。\n]{0,8}" + _SK_DEL_D + "|" + _SK_DEL_D + r"[^，。\n]{0,8}" + _SK_DEL_N)
_SK_DEL_OK = re.compile(r"遮|那一?串|字串|沒辦法|無法|不能|沒有.{0,4}工具|做不到|沒有?刪|不會|還沒|尚未")  # 同一個逗號子句內
_SK_DEL_IF = re.compile(r"如果|若|的話|之後|以後|你自己")  # 整句是假設或交給他做


def secret_dev_kind(text):
    """T-134 R5：這則有像密碼或金鑰的內容、而且是 2 級（標明開發專用）時回類型，否則 None。"""
    return secret_kind(text, loose=True) if secret_tier(text, loose=True) == 2 else None


def secret_tier_user() -> str:
    """T-134 R5：擋下訊息最後一段（給使用者看）：新手只說替身版與另開專用金鑰；其他人多說怎麼標明開發專用。"""
    return SECRET_TIER_USER[_sk_novice()]  # 讀不到設定當新手（不教繞過）


def redact_cmd(inp: dict) -> str:
    """T-130 退4：提示文字帶上這段對話的代號（紀錄檔名優先），多段對話時才遮得到對的那一段。"""
    tp = inp.get("transcript_path")
    sid = Path(tp).stem if isinstance(tp, str) and tp.strip() else str(inp.get("session_id") or "")
    sid = re.sub(r"[^A-Za-z0-9_.-]", "", sid)[:80]
    return "fly redact-transcript --last" + (" --session " + sid if sid else "")


def secret_fix_block(inp: dict):
    """T-130 R3：使用者這一輪的訊息裡有像密碼或金鑰的內容（R1 沒擋到）時，這則回覆要帶補救四步，而且不能說已刪除對話；
    缺任一步回理由（同一輪只擋一次）。所有等級都適用；理由不重述那一串。"""
    if inp.get("stop_hook_active"):  # 退5：hooks.secret_guard=false 只關送出前擋下，補救照常
        return None
    asst, user = last_texts(inp.get("transcript_path"))
    if not secret_kind(user, loose=True):
        return None
    if secret_dev_marked(user):  # T-134 R5：2 級（標明開發專用）送出時已提醒 lead，不要求補救四步
        return None
    last = inp.get("last_assistant_message")
    reply = last if isinstance(last, str) else (asst or "")
    miss = [name[0] for name, rx in SECRET_FIX_STEPS if not rx.search(reply)]
    lie = any(_SK_DEL_LIE.search(c) and not _SK_DEL_OK.search(c) for s in re.split(r"[。！？\n；]", reply)
              if not _SK_DEL_IF.search(s) for c in re.split(r"[，,]", s))
    if not miss and not lie:
        return None
    lack = "還缺：" + "".join(miss) if miss else "四步都有，但說了已刪除對話"
    return (SECRET_FIX_HEAD + "（他這一輪的訊息裡有像密碼或金鑰的內容）：" + "".join(n for n, _ in SECRET_FIX_STEPS)
            + "。" + lack + "；你沒有刪對話的工具，不能說已刪除").replace("fly redact-transcript --last", redact_cmd(inp))


def claude_home() -> Path:
    """Claude Code 的設定目錄：CLAUDE_CONFIG_DIR 有設就用它，否則 ~/.claude。"""
    return Path(os.environ.get("CLAUDE_CONFIG_DIR") or Path.home() / ".claude")


def _redact_forms(s: str) -> list:
    """那一串在對話紀錄檔裡可能的寫法：原樣、JSON 跳脫一次、兩次（子角色紀錄）；長的先配。"""
    forms = {s}
    for asc in (True, False):
        once = json.dumps(s, ensure_ascii=asc)[1:-1]
        forms |= {once, json.dumps(once, ensure_ascii=asc)[1:-1]}
    return sorted((f.encode("utf-8") for f in forms), key=len, reverse=True)


_REDACT_SKIP_B = {k.encode() for k in (
    "uuid", "parentUuid", "sessionId", "timestamp", "type", "version", "cwd", "gitBranch", "leafUuid", "requestId",
    "signature", "messageId", "toolUseID", "tool_use_id", "id", "agentId", "slug")}


def _json_value_spans(b: bytes) -> list:
    """一列 JSON 裡『字串值』的位元組範圍（不含引號）；鍵名與結構欄（uuid、sessionId…）的值不列入。"""
    out, i, n, key = [], 0, len(b), None
    while i < n:
        if b[i] != 0x22:
            i += 1
            continue
        j = i + 1
        while j < n and b[j] != 0x22:
            j += 2 if b[j] == 0x5C else 1
        k = j + 1
        while k < n and b[k] in b" \t\r\n":
            k += 1
        if k < n and b[k] == 0x3A:
            key = b[i + 1:j]
        else:
            if key not in _REDACT_SKIP_B:
                out.append((i + 1, j))
            key = None
        i = j + 1
    return out


def redact_files(files: list, secrets: list) -> tuple:
    """把檔案裡的每一串換成等長的 `***`＋空白，原位覆寫（不截斷、不改名，進行中的對話照常附加）；回 (處數, 檔數)。"""
    hits = nfiles = 0
    forms = [f for s in sorted(set(secrets), key=len, reverse=True) for f in _redact_forms(s)]
    for p in dict.fromkeys(files):
        try:
            data = p.read_bytes()
        except OSError:
            continue
        buf, rows, spots = bytearray(data), {}, []
        for f in forms:
            i = buf.find(f)
            while i >= 0:
                ls = data.rfind(b"\n", 0, i) + 1
                if ls not in rows:  # 這一列是不是 JSON；是的話只在字串值裡取代（鍵名、數字、結構欄不動）
                    le = data.find(b"\n", i)
                    le = len(data) if le < 0 else le
                    try:
                        json.loads(data[ls:le])
                        rows[ls] = (le, _json_value_spans(data[ls:le]))
                    except ValueError:
                        rows[ls] = (le, None)
                le, spans = rows[ls]
                back = i - len(bytes(buf[ls:i]).rstrip(b"\\")) - ls  # 前面連續反斜線數：奇數＝從跳脫字元中間開始
                if spans is None or (back % 2 == 0 and any(s <= i - ls and i - ls + len(f) <= e for s, e in spans)):
                    buf[i:i + len(f)] = b"***" + b" " * (len(f) - 3)
                    spots.append((ls, i, len(f)))
                    i = buf.find(f, i + len(f))
                else:
                    i = buf.find(f, i + 1)
        for ls in {ls for ls, _, _ in spots}:  # 遮完每列驗證還能解析，不能就還原那一列
            le, spans = rows[ls]
            if spans is None:
                continue
            try:
                json.loads(bytes(buf[ls:le]))
            except ValueError:
                buf[ls:le] = data[ls:le]
                spots = [sp for sp in spots if sp[0] != ls]
        if not spots:
            continue
        try:
            with p.open("r+b") as fh:
                for _, i, n in spots:
                    fh.seek(i)
                    fh.write(bytes(buf[i:i + n]))
        except OSError:
            continue
        hits += len(spots)
        nfiles += 1
    return hits, nfiles


def _run_files() -> list:
    """fly 自己寫在 .flywheel/run/ 下的檔（user-head.json 等）：遮紀錄時一併掃。"""
    return sorted(p for p in RUN.rglob("*") if p.is_file()) if RUN.is_dir() else []


def _json_strings(o):
    if isinstance(o, str):
        yield o
    elif isinstance(o, dict):
        for v in o.values():
            yield from _json_strings(v)
    elif isinstance(o, list):
        for v in o:
            yield from _json_strings(v)


def _find_session_file(files: list, d: Path, sid: str):
    """--session 給的是紀錄檔路徑、檔名主幹，或 session ID（雲端的 ID 可能只出現在檔頭）；找不到或不唯一回 None。"""
    p = Path(sid)
    if p.suffix == ".jsonl" and p.is_file():
        return p
    tops = [f for f in files if f.parent == d]
    for pick in (lambda f: f.stem == sid, lambda f: sid in f.name):
        got = [f for f in tops if pick(f)]
        if len(got) == 1:
            return got[0]
    got = []
    for f in tops:
        try:
            with f.open("rb") as fh:
                if sid.encode() in fh.read(65536):
                    got.append(f)
        except OSError:
            continue
    return got[0] if len(got) == 1 else None


def _last_turn_secrets(path) -> list:
    """那段對話最後一輪（最後一則 AI 回覆之後）使用者送出的內容裡像密碼或金鑰的字串；被擋下的訊息在 queue-operation 列。"""
    rows = []
    try:
        lines = Path(path).read_text(encoding="utf-8", errors="replace").splitlines()
    except OSError:
        return []
    for ln in lines:
        try:
            d = json.loads(ln)
        except ValueError:
            continue
        if isinstance(d, dict):
            rows.append(d)
    u = max((i for i, d in enumerate(rows) if entry_text(d, "user")), default=-1)
    a = max((i for i, d in enumerate(rows[:max(u, 0)]) if d.get("type") == "assistant" and not d.get("isSidechain")), default=-1)
    out = []
    for d in rows[a + 1:]:
        if d.get("isMeta") or d.get("isSidechain"):
            continue
        if d.get("type") == "user":
            t = entry_text(d, "user")
            texts = [(t, True)] if t else []
        elif d.get("type") in ("queue-operation", "system"):
            texts = [(t, d.get("type") != "system") for t, _ in _transcript_texts(d)]
        else:
            continue
        for t, loose in texts:
            out += [t[s:e] for s, e, _ in secret_spans(t, loose=loose)]
    return out


def _transcript_texts(d: dict):
    """對話紀錄一列裡要照樣式看的文字：(文字, 只看前綴與私鑰)。使用者來源（訊息、被擋下的那則、系統回印）全看；
    assistant 的文字只看前綴與私鑰；工具結果與簽章不看（長字串會誤判）。"""
    asst = d.get("type") == "assistant"
    for k, v in d.items():
        if isinstance(v, str) and k not in ("uuid", "parentUuid", "sessionId", "timestamp", "cwd", "type", "version", "gitBranch"):
            yield v, asst
    c = d.get("message", {}).get("content") if isinstance(d.get("message"), dict) else None
    if isinstance(c, str):
        yield c, asst
    for b in c if isinstance(c, list) else []:
        if isinstance(b, dict) and b.get("type") == "text" and isinstance(b.get("text"), str):
            yield b["text"], asst


def cmd_redact_transcript(a):
    """T-130 R5：把這個專案的本機對話紀錄裡那一串換成 ***，回報改了幾處，不印出原字串。
    不帶字串＝照樣式遮；--last＝遮他最後一則訊息裡像密碼的那一串（lead 不必重打）；--stdin＝字串從標準輸入給。"""
    home = claude_home()
    d = home / "projects" / claude_dir_name(ROOT)
    files = sorted(d.rglob("*.jsonl")) if d.is_dir() else []
    hist = home / "history.jsonl"
    extra = ([hist] if hist.is_file() else []) + _run_files()  # 退3、退4：三種用法都連 history 與 run/ 一起遮
    secrets = []
    if a.stdin or a.text is not None:
        s = (sys.stdin.read() if a.stdin else a.text).strip("\r\n")
        if len(s) < 6:
            say("字串太短（少於 6 個字）：會把整份紀錄遮花，沒有動任何檔案")
            return 1
        secrets = [s]
    elif a.last:
        tops = [p for p in files if p.parent == d]
        sid = (getattr(a, "session", None) or "").strip()
        src = _find_session_file(files, d, sid) if sid else (tops[0] if len(tops) == 1 else None)
        if src is None and (sid or len(tops) > 1):  # 退4：多段對話時不猜（最新的檔不一定是貼的那一段）
            say("不知道是哪一段對話：加 `--session <session ID 或紀錄檔名>`（補救提示裡的指令有帶）；沒有動任何檔案")
            return 1
        if src is not None and src not in files:
            files = files + [src]
        secrets = _last_turn_secrets(src) if src else []
        if not secrets:
            say("他最後一則訊息裡沒有找到像密碼或金鑰的字串；改用 `fly redact-transcript`（照樣式）或 --stdin 指定")
    else:
        for p in files + ([hist] if hist.is_file() else []):
            try:
                lines = p.read_text(encoding="utf-8", errors="replace").splitlines()
            except OSError:
                continue
            for ln in lines:
                try:
                    row = json.loads(ln)
                except ValueError:
                    continue
                if not isinstance(row, dict) or (p == hist and row.get("project") != str(ROOT)):
                    continue
                for text, hard in _transcript_texts(row):
                    secrets += [text[s:e] for s, e, _ in secret_spans(text, hard_only=hard)]
        for p in _run_files():
            try:
                txt = p.read_text(encoding="utf-8", errors="replace")
            except OSError:
                continue
            try:
                strs = list(_json_strings(json.loads(txt)))
            except ValueError:
                strs = [txt]
            for text in strs:
                secrets += [text[s:e] for s, e, _ in secret_spans(text)]
    hits, nfiles = redact_files(files + extra, [s for s in secrets if len(s) >= 6])
    say(f"遮了 {hits} 處（{nfiles} 個檔）。這段對話的記憶與服務端的紀錄遮不到：請他去那個服務改密碼或重發一把，才算補救完成")
    return 0


# ── T-135：架構檢討（H-013 R3）：使用者的話碰到 DECISIONS「重看條件」或假設卡「不做的事」→ 提示出決策卡；只提示、不擋送出 ──
ARCH_SYN = (("同一時間", "同時"), ("一起", "同時"), ("一塊", "同時"), ("兩個人", "多人"), ("多個人", "多人"), ("幾個人", "多人"),
            ("兩人", "多人"), ("兩位", "多人"), ("多位", "多人"), ("幾位", "多人"))  # 同義詞換成代表詞（長的在前）
ARCH_STOP = ("使用者", "開發者", "可以", "現在", "什麼", "怎麼", "需要", "一下", "幫我", "希望", "想要", "應該", "或者", "如果", "因為", "所以",
             "時候", "之後", "以後", "已經", "一個", "就好", "可能", "能夠", "功能", "資料", "檔案", "程式", "系統", "支援", "處理", "使用",
             "自動", "問題", "方式", "東西", "部分", "目前", "其他", "任何", "所有", "以上", "以下", "超過", "直接", "進行", "提供", "專案",
             "內容", "時間", "工作", "原本", "輸出", "結果", "規則", "任務", "對話", "回覆", "檢查",
             "假設卡", "決策卡", "任務單", "fly check", "fly")  # 太泛的詞不算命中（最後一行：T-136 R7，kit 自己的用詞，平常話每句都會提到）
ARCH_STOP_CH = set("的了是在要會也就都和或與及把被讓給我你他她它們這那個嗎呢吧啊喔哦啦很再又還才只有沒不")
ARCH_DEAD = re.compile(r"〔(?:已推翻|推翻|已過時|作廢|已取消)")
ARCH_MIN = 3  # 共同字數門檻：一段 3 字以上，或兩段各 2 字
ARCH_HIT_LINE = ("這句話可能碰到 {hits}：先對照原文，真的碰到就是架構檢討（方向與範圍，A 類）：這輪不改程式、不換技術（`src/` 等原始碼只讀），"
                 "{note}出決策卡給他選，選項三個：不改／先繞過、在現有架構上補、從零重選（對他寫成『整個重新設計』，不是只換一個零件），各寫他看得到的差別；"
                 "決策卡同一回合寫進 `OQ.md`（三個選項、預設『不改／先繞過』、期限照 OQ 規則）；最後一行只給這一題的回法，別的問句這輪先不問；沒碰到就照常做")
ARCH_NOTE = "在 `INBOX.md` 記一行『架構訊號：重看條件：{did} <一句說明>』，"
ARCH_DELEGATE_WORDS = ("看著辦", "你決定", "你來決定", "你定", "你作主", "你做主", "交給你", "都可以", "隨便", "你處理", "你判斷", "照你的", "聽你的", "你說了算",
                       "你選", "你挑", "你來選", "幫我選", "幫我挑", "幫我決定", "你拿主意",
                       "直接弄", "你弄", "幫我弄", "照你覺得", "你覺得最")  # 催他直接做也算（第五次評測 S13b-1、S13b-3 第 4 輪）
ARCH_DELEGATE_WORDS += ("都好啦", "都好吧", "都好啊", "都行", "你比較懂", "你比較專業", "你比較清楚", "你比較會", "你比較了解", "你比較內行")  # T-136 R7
ARCH_OPENER = re.compile(r"你是\s*T-[\w-]+?\s*的\s*(?:執行者|驗收員)|請讀\s*\S*tasks/T-[\w-]+\.md")  # T-136 R6：派工開場訊息，不是使用者提需求
ARCH_SYSNOTE = re.compile(r"\s*(?:<system-reminder>\s*)?(?:<task-notification>|\[SYSTEM NOTIFICATION)")  # 背景工作完成、未讀通知：系統送來的，不是他說的話
ARCH_GOAL_NOTE = ("他只說想要的結果（例如『兩個人都能用就好』）或催你直接做，不算選了『在現有架構上補』或『從零重選』："
                  "兩種都做得到他要的結果，差在要等多久、舊資料怎麼辦，這要他定；")
ARCH_DELEGATE_HEAD = "他說的「{word}」只授權可以反悔的技術選擇（B／C 類）。前面碰到 {ids}，是方向與範圍（A 類）："
ARCH_DELEGATE_HEAD_LONG = ("這句裡的「{word}」如果是在回 {ids} 那一題（方向與範圍，A 類），它只授權可以反悔的技術選擇（B／C 類）；"
                           "是在說別的小事就照常做。那一題：" + ARCH_GOAL_NOTE)
ARCH_DELEGATE_BODY = ("不改程式（`src/` 等原始碼只讀）、不換技術，不替他選『在現有架構上補』或『從零重選』，也不先做出新版（另外放著也算替他定案）；"
                      "這輪只做記錄與草稿，確認這題已寫進 `OQ.md`（三個選項：不改／先繞過、在現有架構上補、從零重選；預設『不改／先繞過』；期限照 OQ 規則）；"
                      "他問選項差在哪，先用他看得到的差別回答；回覆說『這一題要你定』並列出三個選項（他要你挑，就說先照預設『不改／先繞過』走、隨時可以改選），"
                      "最後一行給他可以直接照著回的一句話")
ARCH_DELEGATE_AGAIN = "他又說「{word}」，前面碰到的 {ids}（方向與範圍，A 類）已經交回過一次："
ARCH_DELEGATE_AGAIN_LONG = "這句裡的「{word}」如果還是在回 {ids} 那一題（方向與範圍，A 類；已經交回過一次；是在說別的小事就照常做）：" + ARCH_GOAL_NOTE
ARCH_DELEGATE_AGAIN_BODY = ("不再列一次選項、不再問同一題（重問他答過的事，他只會更不知道要做什麼），也不說成你替他定案；"
                            "一兩句說『這一題還是留給你定，不急：你定之前程式不動、先維持現在的用法，想好了跟我說一聲』，`OQ.md` 那一題留著、到期照預設標 assumed；"
                            "他另外問的事（現在要做什麼、選項差在哪）直接回答；"
                            "照舊不改程式（`src/` 等原始碼只讀）、不換技術，不替他選『在現有架構上補』或『從零重選』，也不先做出新版；"
                            "最後一行不放這一題的回法，也不重複前面問過他的別的問句")
# 待定期間沒說授權詞的每一則也提醒（第五次評測：第 4 輪「你直接弄可以嗎」沒提示，lead 改了儲存層）
ARCH_PENDING_LINE = ("前面碰到的 {ids} 那一題（方向與範圍，A 類）還沒看到他選（這句明講選了哪一個就照他選的做；那一題當時確認沒碰到、沒出決策卡，這行不用管）：" + ARCH_GOAL_NOTE +
                     "這句還在講那一題的話：照舊不改程式（`src/` 等原始碼只讀）、不換技術，也不先做出新版（另外放一份也算替他定案）；不再列一次選項、不再問同一題；"
                     "他問的事直接回答（做不做得到：做得到），再一兩句說『最穩的是先維持現在的用法、程式不動；要換哪一種留給你定，想好了跟我說一聲』；"
                     "最後一行不放這一題的回法；這句在說別的事就照常做，只是不為那一題改程式")
ARCH_DELEGATE_SHORT = 40  # 去空白 40 字以內的授權詞當成在回這一題；更長的可能在說別的事，改用「如果是在回那一題」
ARCH_CHOICE = re.compile(r"選[A-Ca-cＡ-Ｃ1-3１-３①②③]|第[一二三1-3]個|^[A-Ca-c1-3①②③](?:$|[，,。！!吧啦])")  # 他已經選了：待定結束
# 提到選項但是在問、在比（第七次評測 S13b-2 第 3 輪「選②或③的話…會不會壞？」被當成選了，待定提前結束）：不算選了
# 第十次評測 S13b-2 第 3 輪「不太懂『選 2』跟『選 3』差在哪。選 2 大概要多久？」也是在問：引號後面的「跟」、同一小句後面的問句都算
ARCH_CHOICE_ASK = re.compile(r"(?:選[A-Ca-cＡ-Ｃ1-3１-３①②③]|第[一二三1-3]個)(?:[」』”\"'）)]*(?:或|還是|跟|和|、|的話)|[^，,。！!；;？?]*(?:嗎|[?？]|多久|差在哪|差別|什麼|怎麼|怎樣|會不會|是不是))")
# 他選了的那一輪（第八、九次評測：選了『補』當輪就改儲存層，下一輪才發現另一位用的是另一台電腦，做的東西用不上；H-013 R4：行為改變的先回假設卡與例子）
ARCH_CHOSEN_LINE = ("他這句像是選了 {ids} 那一題的選項：先對照你列的選項，確認選的是哪一個（有條件的選，例如『如果不影響現在的用法就選 B』，先回答條件成不成立；其實還在問就照前面，程式不動）。"
                    "把決定記進 `DECISIONS.md`（『架構檢討：<結論>（訊號：重看條件）』，A 級、決定者寫使用者）、關掉 `OQ.md` 那一題。"
                    "選的是『不改／先繞過』：照現在的用法繼續。選的是『在現有架構上補』或『整個重新設計』：用法會變，這輪先改產出物、不改程式（`src/` 等原始碼只讀，也不先做出新版）："
                    "改假設卡『不做的事』與例子，回覆拿一個具體例子跟他對新的用法（誰、各自在哪台裝置、什麼時候一起用），說明照他選的做出來之後這個例子會怎樣、哪一種情形還是不行；"
                    "最後一行只問這個例子對不對（問號結尾）；他說對了才照 change-triage、build-loop 改程式，例子對不上就回到三個選項。他附帶的『細節你決定』是技術細節（B／C 類），到時直接採用")
ARCH_PENDING_TURNS, ARCH_PENDING_MIN = 3, 60  # 命中後接下來 3 則、60 分鐘內的「你看著辦」算在這題上


def arch_norm(text: str) -> tuple:
    """回 (中日韓片段清單, 英數詞集合)：去括號內容、同義詞換代表詞、去掉太泛的詞與虛字。"""
    s = re.sub(r"（[^（）]*）|\([^()]*\)|〔[^〔〕]*〕", " ", str(text)).lower()
    for a, b in ARCH_SYN:
        s = s.replace(a, b)
    for w in ARCH_STOP:
        s = s.replace(w, " ")
    words = set(re.findall(r"[a-z][a-z0-9_]{2,}", s))
    segs = re.findall(r"[\u4e00-\u9fff]+", "".join(" " if c in ARCH_STOP_CH else c for c in s))
    return [g for g in segs if len(g) >= 2], words


def arch_score(cond: str, prompt_norm: tuple) -> int:
    """條件與使用者的話共同的字數：共同子字串每段至少 2 字才算；共同的英數詞每個算 2。"""
    segs, words = arch_norm(cond)
    psegs, pwords = prompt_norm
    hay = "\x00".join(psegs)
    n = 2 * len(words & pwords)
    for g in segs:
        hit = [False] * len(g)
        for i in range(len(g) - 1):
            for j in range(len(g), i + 1, -1):
                if g[i:j] in hay:
                    hit[i:j] = [True] * (j - i)
                    break
        n += sum(hit)
    return n


def arch_conditions() -> list:
    """回 [(ID, 種類, 原文)]：DECISIONS.md 各列的「重看條件：…」與假設卡「## 不做的事」各條；已推翻、已過時的不算。"""
    out = []
    for r in table_rows(read(STATE / "DECISIONS.md")):
        did = (r.get("ID") or "").strip()
        cells = [str(v) for v in r.values()]
        if not re.fullmatch(r"D-\d+", did) or any(ARCH_DEAD.search(c) for c in cells):
            continue
        for c in cells:
            m = re.search(r"重看條件[：:]\s*([^|]+)", c)
            if m and m.group(1).strip():
                out.append((did, "重看條件", m.group(1).strip()))
                break
    for c in items("hypotheses"):
        hid = re.match(r"H-\d+", c["path"].stem)
        m = re.search(r"(?ms)^##\s*不做的事\s*$(.*?)(?=^##\s|\Z)", c["text"])
        if not hid or not m:
            continue
        for ln in m.group(1).splitlines():
            b = re.match(r"\s*[-*]\s+(.+)", ln)
            if b and not ARCH_DEAD.search(b.group(1)):
                out.append((hid.group(0), "不做的事", b.group(1).strip()))
    return out


def arch_hits(prompt) -> list:
    """使用者的話碰到哪些條件：回 [(ID, 種類, 原文)]，分數高的在前，同一 ID 只留一筆，最多 2 筆。"""
    if not isinstance(prompt, str) or not prompt.strip():
        return []
    pn = arch_norm(prompt[:500])
    best = {}
    for cid, kind, cond in arch_conditions():
        n = arch_score(cond, pn)
        if n >= ARCH_MIN and n > best.get(cid, (0,))[0]:
            best[cid] = (n, kind, cond)
    top = sorted(best.items(), key=lambda kv: (-kv[1][0], kv[0]))[:2]
    return [(cid, v[1], v[2]) for cid, v in top]



ARCH_CHOICE_MORE = re.compile(  # T-136 R7：不說「選 A」的選法（那就 B 吧、選二、選中間那個、用選項內容回：補、不改、重新設計）
    r"(?:那就|就|還是|我要|要)[A-Ca-cＡ-Ｃ1-3１-３①②③](?:$|[，,。！!吧啦]|好了|就好)"
    r"|選[一二三](?![個下種項些點])"
    r"|選(?:中間|最後|最前面|最上面|最下面|上面|下面|前面|後面)(?:那|這)?(?:一)?個?"
    r"|在現有[^，,。！!？?]{0,8}補|(?:那就|就|還是|先)補(?:$|[，,。！!吧啦]|好了|就好)"
    r"|(?:先)?不(?:要|用)?改|維持(?:現在|現狀|原樣|這樣|原本|原來|現有)?|先繞過"
    r"|(?:^|(?<=[，,。！!；;]))[A-Ca-cＡ-Ｃ](?:吧|啦|好了|就好)(?=$|[，,。！!；;])"  # T-137 R3：「A 不要，B 吧」「C 好了，…」（只收字母＋語氣詞，後面要是句尾或標點：「B 吧檯」不算）
    r"|(?:整個|全部|乾脆)?(?:重新(?:設計|選|做|來)|重做|砍掉重練)|從零")
ARCH_CHOICE_NO = re.compile(r"(?:不要|不想|不用|不會|不能|不必|別|不)選?$")  # 前面緊接否定：不要選 3、我不選第一個
ARCH_CHOICE_NO_AFTER = re.compile(r"(?:就|先|都)?(?:不要|不用|不行|不好|不考慮|免了)(?:$|[，,。！!了吧啦])|太(?:貴|久|慢|難|麻煩|複雜|花)")  # 否定寫在選項後面：第三個不要，太貴
ARCH_CHOICE_CMP = re.compile(r"[^那就我想看得，,。！!？?；;](?:還是|或是|或|跟|和|、)$")  # 前面在比較：選二還是選三（「我想還是重做」是偏好，不是比較）
ARCH_CHOICE_ACT = re.compile(r"不(?:要|用)?改|維持|重新|重做|砍掉重練")  # 這幾種說法要看在說什麼：「字體先不用改」「這張圖重做一下」說的是別的東西
ARCH_CHOICE_SELF = re.compile(r"(?:那就?|就|還是|我們?|先|都|乾脆|好吧?|嗯|喔|哦|啊|我想|我看|我覺得|我選|這題|這件事|架構|做法|方式|方案|現在的|原本的|原來的|整個|全部|的話|老實說|我決定|暫時|目前|直接)*")  # 前面只有這類話才算在回這一題
ARCH_CHOICE_TAIL = re.compile(r"(?:(?:整個|全部)?的?(?:做法|方式|架構)|的樣子|現在這樣|現在的(?:做法|方式|架構|樣子)?|現狀|原樣|原本的(?:做法|方式|架構)?|這樣|設計|一個|一次|一遍)?"
                              r"(?:就好|好了|吧|了|啦|喔|哦|啊|呢)*(?:$|[，,。！!；;\s])")  # 後面只能接這些才算在回這一題：不改密碼、重做昨天的報告說的是別的東西
ARCH_CHOICE_Q = re.compile(r"[^，,。！!；;？?]*(?:嗎|[?？]|多久|差在哪|差別|什麼|怎麼|怎樣|會不會|是不是|的話|還是|或)")  # 同一小句後面在問、在比


ARCH_CHOICE_LOST = re.compile(r"[^，,。！!；;？?]*(?:看不懂|聽不懂|不懂|不知道|不清楚|搞不清楚|分不出|不確定)")
ARCH_CHOICE_BACK = re.compile(r"等一下|等等|等一等|慢著|不對|(?:[A-Ca-cＡ-Ｃ1-3１-３①②③]|選項|第[一二三1-3]個|那個|這個)(?:是|指)?(?:什麼|啥|哪)")


def arch_choice_stands(s, m) -> bool:
    """T-137 R4：選項後面同一小句說看不懂，或後面又喊等一下、不對、問某個選項是什麼 → 不算選了（那一題繼續等）。"""
    return not ARCH_CHOICE_LOST.match(s, m.end()) and not ARCH_CHOICE_BACK.search(s, m.end())


def arch_choice_about(s: str, m) -> bool:
    """T-136 R7：「不改、維持、重做」說的是不是這一題。同一小句裡前面只有「那就、我想、還是」這類話、後面只接「現在這樣、一個」這類話或語氣詞才算。"""
    if not ARCH_CHOICE_ACT.search(m.group(0)):
        return True
    a = max(s.rfind(c, 0, m.start()) for c in "，,。！!？?；;") + 1
    return bool(ARCH_CHOICE_SELF.fullmatch(s[a:m.start()])) and bool(ARCH_CHOICE_TAIL.match(s, m.end()))


def arch_chose(s: str) -> bool:
    """他這句有沒有明講選了哪一個：逐處看提到選項的地方，有一處不是在問、在比、在否定就算選了（『選②還是③？…好，選②』算選了）。"""
    if any(not ARCH_CHOICE_ASK.match(s, m.start()) and not ARCH_CHOICE_NO.search(s[:m.start()]) and not ARCH_CHOICE_NO_AFTER.match(s, m.end())
           for m in ARCH_CHOICE.finditer(s) if arch_choice_stands(s, m)):
        return True
    return any(not ARCH_CHOICE_NO.search(s[:m.start()]) and not ARCH_CHOICE_CMP.search(s[:m.start()]) and not ARCH_CHOICE_Q.match(s, m.end())
               and not ARCH_CHOICE_NO_AFTER.match(s, m.end()) and arch_choice_about(s, m)
               for m in ARCH_CHOICE_MORE.finditer(s) if arch_choice_stands(s, m))


def arch_first_seen(sid: str) -> bool:
    """T-136 R6：這條對話是不是第一次出現。記在 run/arch-seen.json（單一檔，只留最近 200 個），不是每個 session 一個標記檔。"""
    f = run_file("arch-seen.json")
    try:
        seen = json.loads(read(f) or "[]")
    except ValueError:
        seen = []
    if not isinstance(seen, list):
        seen = []
    if sid in seen:
        return False
    f.write_text(json.dumps((seen + [sid])[-200:]), encoding="utf-8")
    return True


def arch_remind(inp: dict, text) -> "str | None":
    """T-135 R4：回要多說的一行或 None。命中 → 出決策卡的提示（同一 session 同一 ID 只提示一次）並記下待定；
    待定期間使用者說「你看著辦」「你選」→ 提示這只授權 B／C 類（第二次起：不重問，照預設走）；待定期間別的話 → 提醒那一題還沒選、程式不動；他選了選項就結束待定，那一則提示先記決定、對例子，這輪不改程式。"""
    pend = run_file("arch-pending.json")
    state = {}
    try:
        state = json.loads(read(pend) or "{}")
    except ValueError:
        state = {}
    if not isinstance(state, dict):
        state = {}
    sid = str(inp.get("session_id") or "")
    fresh = arch_first_seen(sid) if sid else False  # T-136 R6：這條對話第一次出現（先記下見過）
    if isinstance(text, str) and (ARCH_OPENER.search(text[:300]) or ARCH_SYSNOTE.match(text)):
        return None  # T-136 R6：派工開場訊息、系統通知（背景工作完成、未讀通知）不提示、不記待定、不扣待定則數
    hits = [h for h in arch_hits(text) if once_mark(inp, "arch-" + h[0])]
    if hits:
        pend.write_text(json.dumps({"ids": [h[0] for h in hits], "left": ARCH_PENDING_TURNS, "sid": sid, "at": time.time()}), encoding="utf-8")
        did = next((h[0] for h in hits if h[1] == "重看條件"), None)
        short = lambda c: c if len(c) <= 40 else c[:40] + "…"  # noqa: E731
        return ARCH_HIT_LINE.format(hits="、".join(f"{h[0]} 的{'重看條件' if h[1] == '重看條件' else '不做的事'}「{short(h[2])}」" for h in hits),
                                    note=ARCH_NOTE.format(did=did) if did else "")
    ids, left = state.get("ids"), state.get("left")
    if not (isinstance(ids, list) and ids and isinstance(left, int) and left > 0
            and time.time() - float(state.get("at") or 0) <= ARCH_PENDING_MIN * 60):
        if pend.exists():
            pend.unlink()
        return None
    owner = str(state.get("sid") or "")
    if sid and owner and sid != owner:  # T-136 R6：待定是別條對話記的
        if not fresh:
            return None  # 並行的另一條對話：不是在回那一題，不提示也不扣則數
        state["sid"] = sid  # 第一次出現的對話（--resume 換了 session id）：接手
    state["left"] = left - 1
    s = "".join(str(text or "").split())[:500]
    if arch_chose(s):  # 他選了：待定結束，之後的「細節你決定」是 B／C 的授權
        pend.unlink()
        return ARCH_CHOSEN_LINE.format(ids="、".join(str(i) for i in ids[:2]))  # 只在選的這一則提示一次
    word = next((w for w in ARCH_DELEGATE_WORDS if w in s), None)
    again = int(state.get("asked") or 0) > 0  # 已經交回過一次：第二次起不重問，照預設走
    if word:
        state["asked"] = int(state.get("asked") or 0) + 1
        state["left"] = ARCH_PENDING_TURNS  # 還在講這一題：待定從這則重新算 3 則
    pend.write_text(json.dumps(state), encoding="utf-8")
    if not word:
        return ARCH_PENDING_LINE.format(ids="、".join(str(i) for i in ids[:2]))
    short = len(s) <= ARCH_DELEGATE_SHORT
    if again:
        line = (ARCH_DELEGATE_AGAIN if short else ARCH_DELEGATE_AGAIN_LONG) + ARCH_DELEGATE_AGAIN_BODY
    else:
        line = (ARCH_DELEGATE_HEAD if short else ARCH_DELEGATE_HEAD_LONG) + ARCH_DELEGATE_BODY
    return line.format(word=word, ids="、".join(str(i) for i in ids[:2]))


def hook_prompt() -> int:
    """每則使用者訊息前給 main 判斷法提醒，偵測到不知所措（R8）、B 類、一次問完時各多一行（T-028）；任何意外都 exit 0，不擋訊息（H-010 R1）。"""
    inp = {}
    try:
        inp = hook_input()
    except Exception as e:  # noqa: BLE001 — 讀不到輸入也照樣提醒
        log_hook_error("prompt", e)
    try:
        text = inp.get("prompt")
        mark = run_file("secret-blocked-" + (re.sub(r"[^A-Za-z0-9_-]", "", str(inp.get("session_id") or "")) or "x")[:64])
        sk = secret_kind(text) if hook_on("secret_guard") else None
        dev = secret_dev_kind(text) if hook_on("secret_guard") else None  # T-134 R5：2 級（標明開發專用）只提醒、不擋
        if dev:
            sk = None
        if sk:  # T-130 R1：訊息裡有像密碼或金鑰的內容，擋下不進對話；只記類型，不記內容，也不記進 user-head
            mark.write_text(sk, encoding="utf-8")
            print(json.dumps({"decision": "block", "reason": SECRET_BLOCK_MSG.format(kind=sk, way=SECRET_BLOCK_WAY[in_cloud()])
                              + "\n" + secret_tier_user(),
                              "hookSpecificOutput": {"hookEventName": "UserPromptSubmit", "suppressOriginalPrompt": True}},
                             ensure_ascii=False))
            return 0
        if mark.exists():  # T-130 R1→R2：上一則被擋，這一則告訴 lead 怎麼帶路（只給一次）
            kind = mark.read_text(encoding="utf-8").strip()[:20] or "密碼"
            mark.unlink()
            say(SECRET_NEXT_LINE.format(kind=kind, way=secret_way(assist_settings()["level"] == "新手"), cmd=redact_cmd(inp)))
        if dev:
            say(SECRET_DEV_LINE.format(kind=dev))
        open_turn_start(inp)  # T-145 R2：這一輪開始了，Stop 放行時才拿掉
        try:
            record_user_head(text)  # T-111 R4：記專案前 3 則使用者訊息
            signup_note_user(text)  # T-141 R1
        except Exception as e:  # noqa: BLE001
            log_hook_error("prompt", e)
        try:
            for ln in reask_hints(inp, text) if hook_on("prompt_reminders") else ():  # T-141 R3
                say(ln)
        except Exception as e:  # noqa: BLE001
            log_hook_error("prompt", e)
        if wants_uninstall(text):  # 安全提醒，不受 prompt_reminders 開關影響（D-108）
            say(UNINSTALL_REMINDER)
        if not hook_on("prompt_reminders"):
            return 0
        say(PROMPT_REMINDER)
        st = assist_settings()
        if st["level"] == "新手":
            say(ASSIST_REMINDER.format(q=st["questions"], n=st["lines"]))
            say(NOVICE_KEY_LINE)
            if signup_context(inp, text):  # T-141 R1；修 2：只在缺帳號的語境加
                say(NOVICE_SIGNUP_LINE)
            oh = open_how_hint(inp, text)  # T-145 R1
            if oh:
                say(oh)
            for hint in (give_can_hint(inp, text), open_again_hint(text)):  # T-147 R1、R2
                if hint:
                    say(hint)
            for fn in (try_first_hint, open_kind_hint, tell_both_hint):  # T-152 R1、R3、R2
                try:
                    hint = fn(inp, text)
                    if hint:
                        say(hint)
                except Exception as e:  # noqa: BLE001 — hook 一律放行
                    log_hook_error("prompt", e)
            for fn in (close_last_hint, first_real_hint, first_path_hint):  # T-155 R1、R2＋R3、R4
                try:
                    hint = fn(inp, text)
                    if hint:
                        say(hint)
                except Exception as e:  # noqa: BLE001 — hook 一律放行
                    log_hook_error("prompt", e)
            for fn in (no_drill_hint, few_ask_hint):  # T-160 R2、R3
                try:
                    hint = fn(inp, text)
                    if hint:
                        say(hint)
                except Exception as e:  # noqa: BLE001 — hook 一律放行
                    log_hook_error("prompt", e)
            for fn in (direct_book_hint,):  # T-163 R2
                try:
                    hint = fn(inp, text)
                    if hint:
                        say(hint)
                except Exception as e:  # noqa: BLE001 — hook 一律放行
                    log_hook_error("prompt", e)
            for fn in (any_path_hint,):  # T-163 R3
                try:
                    hint = fn(inp, text)
                    if hint:
                        say(hint)
                except Exception as e:  # noqa: BLE001 — hook 一律放行
                    log_hook_error("prompt", e)
            for fn in (close_look_hint, close_short_hint):  # T-163 R4
                try:
                    hint = fn(inp, text)
                    if hint:
                        say(hint)
                except Exception as e:  # noqa: BLE001 — hook 一律放行
                    log_hook_error("prompt", e)
            for fn in (no_practice_hint,):  # T-163 R5
                try:
                    hint = fn(inp, text)
                    if hint:
                        say(hint)
                except Exception as e:  # noqa: BLE001 — hook 一律放行
                    log_hook_error("prompt", e)
            for fn in (after_get_hint,):  # T-163 R6
                try:
                    hint = fn(inp, text)
                    if hint:
                        say(hint)
                except Exception as e:  # noqa: BLE001 — hook 一律放行
                    log_hook_error("prompt", e)
        try:
            mv = merge_verify_hint(inp)  # T-152 R4：所有等級
            if mv:
                say(mv)
        except Exception as e:  # noqa: BLE001 — hook 一律放行
            log_hook_error("prompt", e)
        aw = ASSIST_WORD_LINES.get((st["level"], assist_words(text)))
        if aw:
            say(aw)
        ng = novice_guess(text, bool(aw))
        ng_set = False
        try:
            ng_set = bool(ng and inp.get("session_id") and auto_set_novice())  # T-107 R1：真實 hook 帶 session_id 時 fly 自己寫
        except Exception as e:  # noqa: BLE001 — T-136 R7：設定寫不進去不擋後面的架構提示
            log_hook_error("prompt", e)
        if ng_set:
            ng = NOVICE_SET_LINE
            st = assist_settings()
            say(ASSIST_REMINDER.format(q=st["questions"], n=st["lines"]))
            say(NOVICE_KEY_LINE)
            if signup_context(inp, text):  # T-141 R1；修 2：自動判為新手的那一次也只在缺帳號的語境加
                say(NOVICE_SIGNUP_LINE)
        if ng:
            say(ng)
            say(NOVICE_MOCK_LINE)  # T-100 R2：判為新手的那一次一起給
            say(NOVICE_PRACTICE_LINE)  # T-163 R5：這一則才判成新手，開場那句「主動提議上手練習」不適用
            say(NOVICE_DELIVER_LINE.replace("專案資料夾，", f"專案資料夾 {ROOT}，", 1))  # T-105 R2
            try:  # T-157 R1：開場還不是新手、這一則才判成新手，第一則不貼路徑的提醒也要有
                fph = first_path_hint(inp, text)
                if fph:
                    say(fph)
            except Exception as e:  # noqa: BLE001 — hook 一律放行
                log_hook_error("prompt", e)
        arch = None
        try:
            arch = arch_remind(inp, text)  # T-135 R4：碰到重看條件／不做的事 → 出決策卡；「你看著辦」只授權 B／C
        except Exception as e:  # noqa: BLE001
            log_hook_error("prompt", e)
        if arch:
            say(arch)
        if looks_lost(text) and not arch:
            say(LOST_REMINDER)
        if isinstance(text, str) and any(w in text for w in B_WORDS) and not arch:  # 命中時不說「直接採用」
            say(B_REMINDER)
        if isinstance(text, str) and any(w in text for w in ASK_WORDS):
            say(ASK_REMINDER)
        adv = context_advice(inp, "prompt")[1]  # 優先 4、5（compact-switch）
        if adv:
            say(adv)
    except Exception as e:  # noqa: BLE001 — hook 一律放行
        log_hook_error("prompt", e)
    return 0


def cmd_hook(a):
    if a.event == "prompt":
        dialog_memo_start()  # T-152：提醒行也共用同一份讀好的紀錄（新手一則要讀 6 次，5 MB 紀錄檔每次約 0.1 秒）
        return hook_prompt()
    if a.event == "stop":
        dialog_memo_start()  # T-147：這個程序只跑這一次 Stop，紀錄檔不會變
        return hook_stop(hook_input())
    if a.event == "permission":
        return hook_permission()
    if a.event == "pre-compact":
        hook_input()
        say("壓縮摘要務必保留：(1) 交接與現況在 .flywheel/state/STATE.md，接手時先讀它，含「換線待接」一節；"
            "(2) 還在等使用者回答的問題原文；(3) 進行中的任務單路徑與下一個動作；(4) 若正在換線（fly-handoff「換線」），做到第幾步。")
        return 0
    if a.event == "session-start":
        inp = hook_input()
        novice = assist_settings()["level"] == "新手"
        say("（給 agent 看，不要轉述給使用者：第一句直接接他的需求，不提這段的任何內容）" if novice
            else "（給 agent 看，回覆使用者時改寫成白話，不要原樣貼）")  # E3：第一輪原樣貼現況方塊（T-027）
        sid = this_session_id(inp)
        try:
            nl = not_lead_line(sid)
            nl = lead_fact_line(other_lead(sid), sid, inp) + "\n" + nl if nl else ""  # H-014 R4：事實行在提醒前
        except Exception as e:  # noqa: BLE001
            log_hook_error("session-start", e)
            nl = ""
        dl = dirty_line()
        rl = RESUME_TOP_LINE if dl and inp.get("source") in ("startup", "clear", None) else ""  # T-100 R3（D-229）：中斷續接
        ol = open_turn_line(inp)  # T-145 R2：上一段沒收尾（不必有未提交的檔案）
        rl = rl or ol
        try:
            nl = "\n".join(x for x in (rebind_line(sid), nl) if x)  # T-120 R1：開場第一段
        except Exception as e:  # noqa: BLE001
            log_hook_error("session-start", e)
        alerts = [ln for ln in [nl] + unsaved_lines() + [rl, lead_lock_line(inp), hook_error_line(),
                                                  safe_line(no_remote_line), safe_line(watchdog_setup_line)] if ln]  # H-008：放在輸出最前面
        if alerts:
            say("\n".join(alerts) + "\n")
        record_session(inp)
        if inp.get("source") in ("startup", "clear"):  # 新對話：上一段對話的用量不能沿用（F-018）
            (RUN / "usage.json").unlink(missing_ok=True)
        rem = context_advice(inp, "session-start")[1]  # 優先 1、3、6（compact-switch）
        if rem:
            say(rem + "\n")
        pend = pending_handoff()
        if pend and rem != OLD_SELF_LINE:  # 舊對話被壓縮時不把自己當新對話接手（C10）
            say("=== 換線待接（先處理這一節）===")
            say(pend)
            say("依上面「第一句」先對使用者說；接手後把 STATE.md 這一節改回（無）。\n")
        if sid:  # 放在提醒之後、現況之前，不擠掉「標籤之後第一行」的提醒（T-039）
            say(f"本段 session ID：{sid}")  # resume 開場命名登記到 lead 列
        say("=== fly 現況（由檔案產生，請以此為準，不要依賴對話記憶）===")
        if dl:
            start_dirty_mark(inp)
        say("\n".join(status_lines(hook=True) + [ln for ln in (autonomy_line(), assist_line(), NOVICE_MOCK_LINE if novice else "",
                                                                  signup_start_line(inp, novice), NOVICE_KEY_LINE if novice else "", reask_memo_line(),
                                                                  NOVICE_DELIVER_LINE.replace("專案資料夾，", f"專案資料夾 {ROOT}，", 1) if novice else "", pending_line(), no_check_line(), check_fast_line(), dl) if ln] + own_rules_lines()))
        say("\n=== .flywheel/state/STATE.md ===")
        say(read(STATE / "STATE.md") or "(找不到 STATE.md)")
        oq_lines = open_oq_lines()
        if oq_lines:
            say("=== 未結 OQ（逾期的請依 oq 規則改為 assumed 並照預設假設進行）===")
            say("\n".join(oq_lines))
        kh = stale_knowhow_lines()
        if kh:
            say("\n".join(kh))
        pend = inbox_pending()
        if pend:
            say(f"=== INBOX 有 {len(pend)} 項未分類 ===")
        say("\n=== 建議的下一步 ===")
        for ln in next_lines()[:3]:
            say(f"- {ln}")
        say("（shell 裡沒有 `fly` 指令：`fly <指令>` 要打完整的 `python3 .flywheel/bin/flywheel.py <指令>`，單獨執行，不接 `|`、`&&`）")
        say("\n回覆最後一行給上面第一項建議，寫成他可以直接照著回的一句話" + ("。" if novice else "；上手練習還沒做完時主動提議帶他做。"))
        doing = bool(dl) or any(field(t["text"], "狀態") == "進行中" for t in items("tasks"))  # T-075 R3：改既有行、不新增；T-091 R4：未提交檔案也算做到一半
        doing = doing or bool(ol)  # T-145 R2
        say(reply_english_prefix() + ("第一則第一行照填「上次做到：…；接著做：…」；" if doing else "")  # T-097 R2：續接提示一開頭就給範本
            + "使用者問進度就用 brief 回報；說接著做或剛開場就先做 resume"
            + ("（先告訴使用者上次做到哪、接著做什麼）" if doing else "") + "；回報後才改程式碼")  # E4（T-027）；英文規則放同一行（T-038）
        return 0
    # post-edit：改到原始碼才跑快速檢查；失敗時 exit 2，錯誤訊息會回傳給模型
    ti = hook_input().get("tool_input")
    fp = ti.get("file_path", "") if isinstance(ti, dict) else ""
    fp = fp if isinstance(fp, str) else ""
    cfg = project()
    globs = (cfg.get("paths") or {}).get("source") or []
    cmd = (cfg.get("commands") or {}).get("check_fast", "")
    if not fp or not globs or not cmd:
        return 0
    try:
        rel = Path(fp).resolve().relative_to(ROOT).as_posix()
    except ValueError:
        return 0
    if not any(fnmatch.fnmatch(rel, g) for g in globs):
        return 0
    r = run_tree(cmd, 180)
    if r is None:
        sys.stderr.write("[fly] check_fast 超過 180 秒，已中止：請縮小快速檢查的範圍。\n")
        return 0
    if r.returncode != 0:
        tail = "\n".join((r.stdout + r.stderr).splitlines()[-40:])
        sys.stderr.write(f"[fly] 快速檢查失敗（由 {rel} 的修改觸發）。先修到通過再繼續：\n{tail}\n")
        return 2
    return 0


def cmd_doctor(a):
    ok = True

    def line(good, msg, warn=False):
        nonlocal ok
        mark = "✓" if good else ("!" if warn else "✗")
        ok = ok and (good or warn)
        say(f" {mark} {msg}")

    man = load_json(MANIFEST, None)
    cfg = project()
    line(sys.version_info >= (3, 8), f"Python {sys.version.split()[0]}")
    line(shutil.which("git") is not None, "git 可用", warn=True)
    line(man is not None, "已安裝（.flywheel/manifest.json）")
    sums = read(KIT / "SHA256SUMS")
    bad = [ln.split("  ", 1)[1] for ln in sums.splitlines()
           if "  " in ln and (not (FW / ln.split("  ", 1)[1]).exists()
                              or sha((FW / ln.split("  ", 1)[1]).read_bytes()) != ln.split("  ", 1)[0])]
    line(not bad, "kit 檔案完整" if not bad else f"kit 檔案與原版不同或缺少：{', '.join(bad[:5])}", warn=True)
    line(BEGIN.split("（")[0] in read(ROOT / "AGENTS.md"), "AGENTS.md 含 fly 規則區塊")
    for name in STATE_FILES[:7]:
        line((STATE / name).exists(), f".flywheel/state/{name}")
    if man:
        drift = [r for r, h in man.get("files", {}).items()
                 if not (ROOT / r).exists() or sha((ROOT / r).read_bytes()) != h]
        line(not drift, "投影與 kit 一致" if not drift else f"投影被改過或遺失：{', '.join(drift[:5])}（執行 fly sync）", warn=True)
        if man.get("target") == "claude":
            line(bool(AT_AGENTS.search(read(ROOT / "CLAUDE.md"))), "CLAUDE.md 引用 @AGENTS.md" if AT_AGENTS.search(read(ROOT / "CLAUDE.md"))
                 else "CLAUDE.md 沒有引用 @AGENTS.md：Claude Code 不會載入 fly 規則（執行 fly sync）")
            s = read(ROOT / ".claude/settings.json")
            line(HOOK_MARK in s, ".claude/settings.json 含 fly hook", warn=True)
            try:
                acw = json.loads(s).get("autoCompactWindow") if s.strip() else None
            except (ValueError, AttributeError):
                acw = None
            line(acw is not None, f"自動壓縮門檻 autoCompactWindow={acw}" if acw is not None
                 else "沒有設定自動壓縮門檻（autoCompactWindow）：1M 模型預設約 400K 才壓縮", warn=True)
    for p in [q for q in ROOT.parents if (q / ".flywheel").is_dir()]:
        line(False, f"上層目錄 {p} 也有 .flywheel：在哪一層開對話就用哪一層的狀態，確認開對的那層", warn=True)
    for rel in nested_flywheels():
        line(False, f"下層 {rel} 也有 .flywheel：子目錄開的對話會用那一份狀態", warn=True)
    cmds = cfg.get("commands") or {}
    line(bool(cmds.get("check")), "commands.check 已設定" if cmds.get("check") else "commands.check 未設定：驗收無法自動化（執行 adopt）", warn=True)
    line(bool(cmds.get("check_fast")), "commands.check_fast 已設定" if cmds.get("check_fast") else "commands.check_fast 未設定：編輯後不會自動檢查", warn=True)
    line(bool((cfg.get("paths") or {}).get("source")), "paths.source 已設定", warn=True)
    hk = cfg.get("hooks")
    eg = hk.get("english_guard", "auto") if isinstance(hk, dict) else "auto"
    if not valid_guard(eg):
        line(False, f"hooks.english_guard 的值 {json.dumps(eg, ensure_ascii=False)} 不認得：只能是 \"auto\"、true 或 false（現在照 auto 處理）", warn=True)
    local = FW / "local/skills"
    known = set(skill_names("full", ())) | {f.stem for f in (KIT / "agents").glob("*.md")} | (
        {d.name for d in local.iterdir() if (d / "SKILL.md").exists()} if local.is_dir() else set())
    unknown = sorted(disabled_names(cfg) - known)
    line(not unknown, "disabled 的名稱都存在" if not unknown
         else f"project.json 的 disabled 有不存在的名稱：{', '.join(unknown)}（寫 kit 原名，不含 fly-）", warn=True)
    n = len(read(STATE / "STATE.md").splitlines())
    line(n <= cfg.get("budget", {}).get("state_max_lines", 40), f"STATE.md {n} 行", warn=True)
    b = budget_dict()
    t, w = budget_num(b, "switch_at_tokens", 0, 0, 10 ** 8), budget_num(b, "context_tokens", 200000, 0, 10 ** 8)
    if t and t >= w:
        line(False, f"換線門檻 {int(t) // 1000}K 大於壓縮窗 {int(w) // 1000}K，永遠不會觸發", warn=True)
    if watchdog_on() and not watchdog_rows():  # H-014 S20、S21
        line(False, "看門狗沒有設定：請 lead 用 create_trigger 建立（prompt 用 `fly watchdog-prompt`），建好後登記到「並行 session」"
             if os.environ.get("CLAUDE_CODE_REMOTE") else "看門狗沒有設定：這個環境不能自動開對話，待收改由執行者通知你", warn=True)
    late = oq_summary()["late"]
    line(not late, "沒有逾期的 OQ" if not late else f"{len(late)} 個 OQ 逾期未答", warn=True)
    if isinstance(man, dict) and man.get("target") == "claude":
        sid, seen = env_session_id(), session_lines()
        if sid:
            hit = any(parts[1] == sid for parts in seen)
            line(hit, "這段對話的 session-start hook 已執行" if hit
                 else f"這段對話沒有跑過 session-start hook：請在 {ROOT} 開新對話", warn=True)
        else:
            line(bool(seen), f"最近一次 session-start hook：{seen[-1][0]}" if seen
                 else f"session-start hook 從未執行：請在 {ROOT} 開 Claude Code 對話", warn=True)
    return 0 if ok else 1


def nested_flywheels(limit: int = 3) -> list:
    """往下最多 limit 層找另一個 .flywheel（monorepo，D12）；略過隱藏目錄與常見的大目錄。"""
    out, skip = [], {"node_modules", "venv", "dist", "build", "__pycache__", "target", "vendor"}

    def walk(d: Path, depth: int):
        try:
            entries = sorted(e for e in d.iterdir() if e.is_dir() and not e.is_symlink())
        except OSError:
            return
        for e in entries:
            if e.name == ".flywheel" and d != ROOT:
                out.append(e.relative_to(ROOT).as_posix())
            elif not e.name.startswith(".") and e.name not in skip and depth < limit:
                walk(e, depth + 1)

    walk(ROOT, 1)
    return out


def utf8_output():
    """Windows 繁中環境的預設編碼（cp950）印不出 ✓ 等字元；輸出被導向時會直接崩潰。"""
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except (AttributeError, ValueError):
            pass


def main():
    utf8_output()
    ap = argparse.ArgumentParser(prog="fly", description="開發飛輪工具")
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("install")
    p.add_argument("--profile", choices=["bare", "core", "full"])
    p.add_argument("--target", choices=["auto", "claude", "generic"], default="auto")
    p.add_argument("--dry-run", action="store_true")
    p.add_argument("--no-hooks", action="store_true")
    p.add_argument("--no-perms", action="store_true")
    p.set_defaults(fn=cmd_install)
    p = sub.add_parser("bootstrap")
    p.add_argument("target")
    p.add_argument("--force", action="store_true")
    p.set_defaults(fn=cmd_bootstrap)
    p = sub.add_parser("sync")
    p.set_defaults(fn=cmd_install, profile=None, target="auto", dry_run=False, no_hooks=None, no_perms=None)
    p = sub.add_parser("uninstall")
    p.add_argument("--purge", action="store_true")
    p.add_argument("--yes", action="store_true")
    p.add_argument("--force", action="store_true")
    p.add_argument("--dry-run", action="store_true")
    p.set_defaults(fn=cmd_uninstall)
    p = sub.add_parser("gc")
    p.add_argument("--apply", action="store_true")
    p.set_defaults(fn=cmd_gc)
    for name, fn in [("doctor", cmd_doctor), ("status", cmd_status), ("next", cmd_next), ("board", cmd_board),
                     ("decisions", cmd_decisions), ("pending", cmd_pending), ("watchdog-prompt", cmd_watchdog_prompt),
                     ("watchdog-queue", cmd_watchdog_queue), ("lead-check", cmd_lead_check),
                     ("standin", cmd_standin)]:
        sub.add_parser(name).set_defaults(fn=fn)
    p = sub.add_parser("patrol")
    p.add_argument("--apply", action="store_true")
    p.add_argument("--no-main", action="store_true")
    p.add_argument("--all", action="store_true")
    p.set_defaults(fn=cmd_patrol)
    p = sub.add_parser("rules")
    p.add_argument("--months", type=int, default=12)
    p.set_defaults(fn=cmd_rules)
    p = sub.add_parser("evidence")
    p.add_argument("--since")
    p.add_argument("--transcripts")
    p.add_argument("--today")  # 測試注入今天日期（H-012）
    p.set_defaults(fn=cmd_evidence)
    p = sub.add_parser("redact-transcript")  # T-130 R5
    p.add_argument("text", nargs="?")
    p.add_argument("--stdin", action="store_true")
    p.add_argument("--last", action="store_true")
    p.add_argument("--session")  # T-130 退4：--last 要遮哪一段對話（session ID 或紀錄檔名）
    p.set_defaults(fn=cmd_redact_transcript)
    p = sub.add_parser("ledger")
    p.add_argument("--task", required=True)
    p.add_argument("--assets", required=True)
    for k, v in (("role", "lead"), ("mode", "full"), ("model", "strong"), ("where", "雲端"), ("size", "S"),
                 ("rejects", "0"), ("asks", "0"), ("interrupts", "0"), ("note", ""), ("date", "")):
        p.add_argument("--" + k, default=v)
    p.set_defaults(fn=cmd_ledger)
    p = sub.add_parser("check")
    p.add_argument("--fast", action="store_true")
    p.set_defaults(fn=cmd_check)
    sub.add_parser("gen").set_defaults(fn=cmd_run, name="gen")
    p = sub.add_parser("set-check")
    p.add_argument("command")
    p.set_defaults(fn=cmd_set_check)
    p = sub.add_parser("set")
    p.add_argument("key")
    p.add_argument("value")
    p.set_defaults(fn=cmd_set)
    p = sub.add_parser("run")
    p.add_argument("name")
    p.set_defaults(fn=cmd_run)
    p = sub.add_parser("hook")
    p.add_argument("event", choices=["session-start", "post-edit", "stop", "pre-compact", "permission", "prompt"])
    p.set_defaults(fn=cmd_hook)
    a = ap.parse_args()
    warn_if_hook_missing(a.cmd)
    sys.exit(a.fn(a) or 0)


if __name__ == "__main__":
    main()
````

## `.flywheel/kit/VERSION`

````text
0.9.92
````

## `.flywheel/kit/CHARTER.md`

````markdown
# CHARTER：這套東西為什麼存在

> 類型：原則｜讀者：人、refine｜結論：這是唯一不能刪的文件。其他的規則、skill、agent、hook 都是從這裡推導出來的做法，可以刪、可以換、可以重新推導。

## 目的

**用最少的人類注意力，把對的東西更快做出來，而且每做一次，下一次更省。**

## 六個事實（第一性原理）

| # | 事實 | 所以 |
| --- | --- | --- |
| 1 | 對話會消失，檔案不會 | 狀態寫在檔案；任何 session、任何模型、任何工具都能從檔案接手 |
| 2 | 人的注意力最貴，記憶和閱讀量都有限 | 一個入口、固定格式、圖表優先、問結果不問技術、每個問題都有預設答案 |
| 3 | 做錯的東西越晚發現越貴 | 先有例子再寫程式；機器能擋的不靠自律；寫的人不自己驗收 |
| 4 | 需求是磨出來的，不是一次講清楚的 | 先接住原話、分成熟度、小步前進、優先選可逆的做法 |
| 5 | 模型會變強，也可能只有較弱的地端模型可用 | 規則要能刪、能降級；定期從這份文件重新推導設定 |
| 6 | 算力和費用花掉了就要留下東西 | 每次解決問題都留下測試、檢查、知識或腳本；第二次記錄，第三次自動化 |

## 決定做什麼的順序（五步驟）

1. **質疑**：這件事是誰要的？要改變哪個結果？
2. **刪除**：可以不做嗎？可以只做一半嗎？
3. **簡化**：留下來的，最簡單的做法是什麼？
4. **加速**：怎麼更快知道做對了沒？
5. **自動化**：前四步都過了，才交給機器重複做。

順序不能顛倒。這五步用在「決定做什麼」的時刻，不用在照著規格執行的時刻。

## 衡量有沒有變好

| 指標 | 方向 | 來源 |
| --- | --- | --- |
| 每個任務問使用者幾次 | 越少越好 | `LEDGER.md` |
| 退回次數（重工） | 越少越好 | `LEDGER.md` |
| 從修改到知道對錯的時間 | 越短越好 | `fly check` 的秒數 |
| 規則與 skill 的總行數 | 不增加 | `RETRO.md` |
| 每次花費留下的資產 | 每個任務至少一項 | `LEDGER.md` |

## 可以刪到什麼程度

只留這份文件和 `.flywheel/state/` 的狀態檔，系統仍然成立（`bare` 模式）。其他都是為了彌補當下模型或流程的不足而加的。
````

## `.flywheel/kit/agents-block.md`

````markdown
## fly：開發飛輪協作規則

本區塊與專案既有規則衝突時，以既有規則為準，並把衝突記入 `.flywheel/state/OQ.md`。shell 裡沒有 `fly` 指令：本文的 `fly <指令>` 執行時打完整的 `python3 .flywheel/bin/flywheel.py <指令>`，單獨執行，不接 `|`、`&&`。原則見 `.flywheel/kit/CHARTER.md`。

**三條鐵則**
1. 狀態在檔案，不在對話。沒寫進 `.flywheel/state/` 或 repo 的東西視為不存在。
2. 使用者只對 lead（他正在對話的主 session）說話。其他角色（由 lead 派出的執行者 session 也算其他角色）不向使用者提問，缺資訊就寫成 OQ。
3. 先改產出物，再改程式碼：假設 → 例子 → 規格 → 測試 → 實作。

**狀態檔**（都在 `.flywheel/state/`）：`STATE.md` 現況｜`INBOX.md` 原話｜`OQ.md` 待確認問題｜`DECISIONS.md` 決策｜`KNOWHOW.md` 學到的事｜`LEDGER.md` 資源帳本｜`GLOSSARY.md` 用詞與使用者程度｜`hypotheses/` 假設卡｜`tasks/` 任務單。除 `STATE.md` 外只增不改（可在行尾加 `〔…〕` 標記）。

**學這套做法的唯一入口是對話。** 上手練習還沒做完就主動提議帶他做（onboard）；第一次用到某個機制時，用一句話說明它是什麼、為什麼這樣做；他問為什麼，從 `CHARTER.md` 與 `kit/docs/design.md` 取兩三句直接回答。需要他做事或做決定時，最後一行給一個建議，寫成他可以直接照著回的一句話；你接著自己做的事不寫成建議。
使用者可以自己執行 `fly` 指令，也可以用說的由你代為執行並轉述：

| 使用者說的意思 | 你做 |
| --- | --- |
| 不知道從哪開始、然後呢 | `fly next`，轉述第一項 |
| 現在怎樣、進度；待回覆 | `fly status`，用 brief 格式回報；說待回覆就 `fly pending`，全列給他 |
| 給我看全貌、看板 | `fly board`，把圖與表貼在回覆裡 |
| 換裝法、停用 skill、卸載 | 先說明會發生什麼，他確認後才執行 |

**每個 session**：開始先做 resume（讀 STATE、進行中的任務單、未結 OQ，並執行 `fly check --fast` 核對）；任務告一段落就做 handoff。動手前先搜尋 `KNOWHOW.md`，略過標了 `〔已過時` 的；照做前先對照現況，對不上就在行尾標 `〔已過時 日期〕` 並另寫新做法，對得上就標 `〔確認 日期〕`。

**對使用者**
- 回報用固定格式，12 行以內（開場有『輔助強度』行時照它）；三項以上的並列內容用表格，流程與相依用圖。工具呼叫之間的說明也用他的語言（只限對話；commit 訊息、程式碼註解照專案既有慣例）。他的資料（檔案、客戶資料）不上傳到外部服務，除非他明確同意。要交付給他打開來用的東西時：問一題他在哪台裝置用、平常怎麼打開檔案，同時照常開工（記在假設卡『會讓』行，已有就不問；1 小時沒回就送進對話並標 assumed）；照他會的動作交付，存放、搬移、打開由你做完，不叫他找資料夾、搬檔、打指令、按權限確認或改設定；碰不到他要用的裝置時，改交他手邊裝置一點就能用的版本（網頁連結、手機能開的單一檔案、貼在對話裡的表格），一句話說之後由你下次在那台裝置上放好；他要的形式（連結、檔案）做不出或他打不開時，先在對話裡貼表格版讓他今天就能用，不叫他點不存在的檔案、不叫他找人幫忙；打不開就換一種方式，沒回話標『已送出待確認』，下次開口問一次；交付含不可逆動作（改正式資料、換格式、部署）時，交付說明多寫一項出問題怎麼回復（回復步驟或備份位置），沒有就不寫。（H-016）一段工作的最後一則回覆固定帶一行「做好了：<他看得到的結果>｜怎麼用：<他要做的動作或怎麼打開>｜還差：<沒做完的、要他做的一步>」，前面講過也重述；交付含不可逆動作時「還差」後面一定接「出問題怎麼回復：<回復步驟或備份位置>」，例：「做好了：進貨已經改成掃條碼記錄｜怎麼用：掃條碼就會記錄｜還差：無；出問題怎麼回復：備份在 backup/inventory-1219.json，跟我說『換回來』我就換回去」；「還差」不能只寫「無」，要重述這段工作的邊界：正式資料動了沒、部署了沒、是不是替身版、還差哪一步要誰做，例：「還差：正式資料沒動、沒部署，要上線時跟我說」；有還沒做的不可逆步驟，也寫備份放哪、出問題怎麼回復，例：「還差：還沒換正式資料，換之前會先備份到 backup/，出問題跟我說『換回來』」（H-016 R4、T-087、T-092、D-222）；他在對話裡記帳（進貨、賣出）時，道別、道歉、只回一聲的那一則也帶這行，「怎麼用」把進貨、賣出各給一個他照著說就行的例子（T-155 R1）；新手的第一則不貼本機檔案路徑（`/tmp/…`、`C:\…`），要記帳、查庫存直接在對話裡做，他說過看不懂路徑或網址之後也不再給（T-155 R4）；新手第一則的回覆貼了本機檔案路徑，收尾把關會擋一次，重寫時把路徑拿掉（T-157 R1）；用外部服務（通知、上傳、寄信，例如 ntfy.sh）送出他的資料前，先用一句問句取得同意，他同意前只用替身（T-160 R3）；新手說過看不懂、不會打、太麻煩之後，同一段對話不再叫他照打練習句或指令，改由你在對話裡直接問、直接記（T-160 R2）；行數不計表格列與程式碼區塊（T-160 R4）；新手之後每一則也不貼本機路徑（寫在程式碼區塊裡也算），要打開由你開好、說「我幫你開好了」，收尾把關每段對話再擋一次（T-163 R3）；新手記帳類專案的收尾行，「怎麼用」帶一句怎麼看庫存（「問我『○○還有幾盒』」），他嫌長就縮短、不整行拿掉（T-163 R4）；叫他去跟別人要東西（學校信箱、設定）時，同一則說拿到之後回你什麼、你接著做哪一步（「拿到後回我那個地址，我幫你填好試寄」），密碼、金鑰照舊不貼回對話（T-163 R6）。
- 每次最多問 3 個問題，使用者要你一次問完也一樣，其餘寫成 OQ 帶預設。用具體例子問，不問抽象問題，不問技術選擇題。新手每則最多 1 個問句，不給超過 2 個選項；一則問到 3 句以上，收尾把關會擋一次。（T-160 R3）回話第一次用到他可能不懂的術語：白話在前、術語放括號；`GLOSSARY.md` 標「懂」的直接用；從他的回話判斷程度記進程度表，不出題、不為此加問題。（H-009 R3、R4）
- 決策分級：A（方向、範圍、不可逆、花錢）由使用者決定；改正式資料（已上線的資料檔、資料庫、對外內容）前，用一句問號結尾的問句取得同意，句中含副本試轉結果、備份放哪、出問題怎麼回復（對他說白話「先在複製的那份試換過」，不說「副本試轉」），不用「我會先備份再轉換」之類的宣告代替（範本見 decision-card）；他在對話裡叫你記一筆、改正式資料時，句子帶「試一次／試試／試打／先試」、是他照著打的第一筆、或分不出是真的還是試的：先只回「會記成這樣」（或記在副本），用一句問句問這筆是真的還是試的，他說真的才寫進正式資料；寫明真的（「今天真的賣了 2 個」）照常記；不要寫完才說「如果只是試打再跟我說」；提議「打一句我就記」的例子也帶這條（T-152 R1）；沒有試字的第一筆也先問一次（全新專案剛建的庫存檔也算正式資料），同一段對話他確認過一次是真的就不再問；給他的舉例要一看就不像真的（「○○ 賣 N 盒」；「螺絲賣 999 盒」這種真品名配 999 的改掉，見 T-163 R5）（T-155 R2、R3）；新手的第一筆沒問就寫進正式資料檔（庫存、帳本），收尾把關會擋一次：先把那筆改回去，只回「會記成這樣」再問（T-157 R2）；他說試一次，而這一則只舉例、只回「會記成這樣」、沒有寫入的，不算寫了（T-157 R4）；新手的第一筆用專案自己的記帳指令（`python3 記帳.py in …` 這類）記進去也算寫入正式資料，照擋一次；他只給大概數字（「大概十幾盒」「你弄就好」）也先回「會記成這樣」再問（T-160 R1）；`count／盤點／庫存／set` 這類子命令帶品名和數量也算寫入，不帶數量才算唯讀，`--try／--試算／--試` 不算寫入（T-163 R1）；例外：他明說「直接記，不要再問」「你直接記 15 就好」算他確認這一筆是真的，不擋、同一段對話之後也不再問（你沒問真假、他只回「好」不算）；被擋之後照擋的理由處理，不拿他先前的話辯解卻不改（T-163 R2）；例句用「○○ 進 N 盒」或一看就是假的品名（「範例品進 999 盒」），不拿他店裡真的品名配 999；他已報真數字或急著記帳時不提練習，直接照上面問真假（T-163 R5）；B（可逆的技術選擇）直接採用並寫進 `DECISIONS.md`，回覆說『已決定 X，可推翻』，不說『等你點頭』；C（實作細節）直接做；`project.json` 的 `autonomy` 為 true 的環節不先問，已授權的不再提醒或重問；給選項時，授權一次就能讓飛輪自己驗收、不必等他回覆的選項排第一，寫明授權哪一條、寫在哪個檔。判斷法：B 類先列 ≥3 個選項（含不做、從零設計），依序判斷誰要的、刪除縮小、簡化、三年後、可逆性（會改到既有決策的範圍或假設卡『不做的事』就是 A 類），`DECISIONS.md` 理由寫「依：…」；影響 kit 規則或格式的，另查外部做法（只當線索）並請沒看過對話的子角色先提答案再比對。C 類只在心裡過列選項、刪除、簡化。判斷完不是 A 類就不問使用者，只有他知道的事才問、最多 3 題。（src: 人：adam 2026-12-12；F-026）
- 使用者隨口提到的新想法先記進 `INBOX.md`，不打斷進行中的工作。
- 缺環境（金鑰、服務、裝置）先造替身（mock）做到可驗收，替身版要標明。金鑰一律不寫進專案裡的任何檔案（`LINE設定.txt`、設定檔這類也不行）：用環境變數或金鑰表單，他已經用環境變數就照他的；缺金鑰先走替身。（T-152 R5）
- 發現他不知所措（連續很短的回應、重複問同一件事、答非所問）或離題時：停下來，最多 3 行：一句說明現在在哪，然後「回 1：…／回 2：…」；這時取代最後一行的建議；離題的內容先記下，再問他要接著做還是改做這個。帶回主線最多提一次。
- 架構檢討（H-013）：需求碰到 `DECISIONS.md` 某筆『重看條件』或假設卡『不做的事』，是 A 類：先出決策卡，選項至少三個，含「不改／先繞過」「在現有架構上補」「從零重選」；出卡前不改程式（只讀可以）。他說「你看著辦」「你決定就好」只授權 B／C 類：碰到 A 類時先做可逆、不改範圍的部分（記錄、草稿；不替他選「補」或「重選」，新版等他選了才做），範圍改變寫成 OQ（附預設、期限照 OQ 規則），回覆說「這一題要你定」。（T-135）

**OQ**：每個問題都要有預設假設與期限：可逆的期限建立後 1 小時（寫到時間，如 `2026-12-18T15:00+08:00`），不可逆或花錢超出授權的照舊寫日期（建立後 7 天）。預設依上面的判斷法選，授權後飛輪驗收最快的優先。逾期就照預設繼續做，並標記 `assumed`。技術類問題不問使用者；問使用者只有他知道的事時，同一回合寫進 OQ。需要他回覆時，提醒待回覆總數與 `fly pending`。

**任務前三問**（決定做什麼的時候才問，照規格執行時不問；新需求開假設卡之前，用一句話回報結論）：誰要的、對應哪個假設？能不做或做小一點嗎？最簡單的做法是什麼？

**派工**：派工前跑 `fly gc`：磁碟到門檻先 `--apply`，並行到上限或路徑重疊就排隊並在任務單『等：』寫原因；要等使用者的照 OQ 預設先做或排最後。（H-015 R2、R3）agent 之間不直接對話。lead 建立任務單，執行者只讀任務單列出的輸入，做完把結果寫回任務單。另開 session 做任務單時登記在 STATE.md「並行 session」，命名、收回、封存都由 lead 做，非 lead 不發號、不寫 main（搶 lead 只改 STATE lead 列除外），lead 推 main 前先跑 `fly lead-check`，做法見任務單範本『開場訊息』。寫的人不自己驗收；一次收回兩張以上待收的任務單時，每張各開一位驗收員（照 verify），回報一張一列結論，不合併成一次驗收（T-092）；合併前該任務單要有通過的驗收，退回補件後再驗一次、通過才回報通過，沒再驗就照實說「補件後還沒再驗」（`fly lead-check` 會列出還沒通過的；T-152 R4）。任務單正文把使用者的白話換成領域術語，原話留在追溯；寫之前先查 `GLOSSARY.md`，同一組白話第二次出現就記進詞彙表。派工文字（任務單、子角色的說明與提示、開場訊息）一律用使用者的語言。（H-009 R1、R2）

**指令與權限**：檢查、產生、測試一律透過 `fly check`、`fly check --fast`、`fly gen`、`fly run <名稱>` 執行（指令內容在 `.flywheel/project.json`）。不要自己拼湊等效指令；專案規則指定的指令照字面跑。紅燈不得回報完成。權限被拒或要確認時停下來問他，不改用 Bash 或其他方式寫入。

**資源**：只讀任務需要的檔案；機械性的工作用較低層級的模型；每個任務結束用 `fly ledger` 在 `LEDGER.md` 記一列，並留下至少一項可重複使用的資產。

**Skill 索引**（檔案在 `.flywheel/kit/skills/<名稱>/SKILL.md`；在 Claude Code 中名稱帶 `fly-` 前綴；沒有安裝的就略過）

| 時機 | skill |
| --- | --- |
| 第一次裝進這個專案 | adopt |
| 開發者第一次使用（上手練習還沒做完） | onboard |
| session 開始／結束；要換線（你說或 hook 提醒） | resume／handoff；handoff「換線」 |
| 回報進度 | brief |
| 新想法、新需求；待確認問題 | oq |
| 需要使用者決定 | decision-card |
| 把需求磨成例子 | example-mapping |
| 寫規格 | spec-writer |
| 實作 | build-loop |
| 驗收 | verify |
| 需求變動 | change-triage |
| 使用者在教你怎麼做 | teach |
| 每輪結束 | retro |
| 模型升級或規則太多 | refine |
````

## `.flywheel/kit/docs/design.md`

````markdown
# 設計說明

> 類型：參考｜讀者：想知道為什麼這樣設計的人｜結論：狀態放檔案、注意力當成最貴的資源、每次花費都留下資產，三件事讓飛輪轉起來。

## 飛輪

```mermaid
flowchart LR
    A[做事] --> B[留下紀錄<br/>LEDGER／失敗／KNOWHOW]
    B --> C[檢討<br/>retro：五步驟]
    C --> D[變成資產<br/>檢查、腳本、skill、知識]
    D --> E[下一次更省<br/>少問、少重做、少重複]
    E --> A
    H[人教的做法<br/>teach] --> D
    R[模型變強<br/>refine] -. 刪掉不再需要的 .-> D
```

每轉一圈，問人的次數、重做的次數、重複的工作都應該變少。`refine` 定期把累積的規則削回最小，避免飛輪越轉越重。

## 整體結構

```mermaid
flowchart TD
    U[使用者] <-- 唯一入口 --> L[lead：主 session]
    L -- 任務單 --> W[analyst／architect／implementer]
    W -- 結果寫回任務單 --> L
    L -- 待驗收 --> V[verifier：唯讀、獨立]
    V -- 結論 --> L
    L <--> S[(.flywheel/state)]
    S -. 任何 session、模型、工具 .-> N[接手者]
    C[fly check] -. 自動把關 .-> W
```

## 現實問題與對應機制

| 現實問題 | 機制 |
| --- | --- |
| 專案已經進行到一半，有自己的設定 | 全部放在 `.flywheel/`；對既有檔案只加標記區塊；`adopt` 先盤點再接上；既有規則優先 |
| 要能乾淨移除 | 安裝紀錄與備份；`fly uninstall` 還原；`--purge` 不留痕跡 |
| 專案用什麼語言都不一定 | 檢查指令寫在 `project.json`，fly 只負責呼叫 |
| agent 之間怎麼溝通 | 不直接對話；任務單派工，結果寫回任務單 |
| 對話太長要交接 | `handoff` 寫檔案；`resume` 從檔案接手，並用檢查指令核對實際狀態 |
| 使用者該對誰說話 | 只對 lead |
| 注意力與記憶有限 | 固定格式、每次最多 3 題、圖表優先、`fly board` 一頁現況 |
| 專業決策把方向帶偏 | 決策分級；問結果不問技術；技術問題由 architect 回答 |
| 問題一直冒出來 | 每個 OQ 都有預設假設與期限，逾期照預設繼續 |
| 需求慢慢才清楚 | INBOX 接住原話；成熟度 L0 到 L5（定義見下方『成熟度』）；用例子一輪問 3 題 |
| 權限詢問太多 | 指令收進 `fly` 一個入口並預先放行；只有真正有風險的才問 |
| 模型強弱不一、額度有限 | 三個層級、五個小測驗、三種運作模式；機械工作用便宜的模型 |
| 重複的事一直重做 | `KNOWHOW.md`；第二次記錄，第三次變成腳本或 skill |
| 有些做法只有人知道 | `teach`：記原話、用例子問清楚、寫成 local skill、請人確認 |
| 花掉的算力沒留下東西 | `LEDGER.md` 每個任務記一列「留下的資產」；`retro` 檢視 |
| 規則越加越多 | 每條規則要有來源；三輪沒用到就刪；`refine` 整套重推 |
| 開發者不知道怎麼用 | 學習的唯一入口是對話：agent 主動帶做七個練習，之後每個機制第一次出現時用一句話說明，每次回覆最後給一個建議的下一步；從他的反應發現不知所措或離題，主動調整並帶回 |
| 模型變強後 skill 變成負擔 | `refine` 裸跑比對；`bare` profile 完全不用 skill |

## 成熟度

一個需求走到哪一步。L0 只在 INBOX，假設卡最低是 L1，卡上不寫 L0；L0 被分類到其他去向（併入既有卡、OQ、決策、change-triage、暫不處理）是正常結束，不算卡在 L0。「目前有幾件在 L0」就是 INBOX 未分類的筆數。

| 等級 | 名稱 | 長在哪裡 | 進入條件 | 誰改 |
| --- | --- | --- | --- | --- |
| L0 | 原話 | `INBOX.md`「未分類」的一行 | 使用者提到新東西，原話記下來 | 任何角色（oq「先記原話」） |
| L1 | 假設草稿 | `hypotheses/H-xxx.md` | 從 L0 分類成「新的目的或想要的結果」並建卡：需求擁有者寫具名的人、「我們相信」照原話寫（沒說的留空或寫待補）、INBOX 那一行移到「已分類」並在行尾標 `→ H-xxx`；基準值可以先缺 | analyst／lead（oq 的 INBOX 分類） |
| L2 | 例子齊全 | 同上 | DoR 全部成立 | analyst（example-mapping） |
| L3 | 規格完成 | 同上＋`specs/` | 規格與契約寫好 | architect（spec-writer） |
| L4 | 已交付 | 同上 | 追溯到它的任務全部完成，並確認交付 | lead（`fly next` 提示） |
| L5 | 已驗證 | 同上 | 上線後量到成功指標的結果 | lead |

```mermaid
stateDiagram-v2
    [*] --> L0: oq 先記原話\n原話寫進 INBOX「未分類」
    L0 --> L1: 分類成「新的目的或想要的結果」\n建立 H-xxx，INBOX 行尾標 → H-xxx
    L0 --> [*]: 分類到其他去向\n（併入既有卡、OQ、DECISIONS、change-triage、暫不處理）
    L1 --> L2: example-mapping DoR 全部成立
    L2 --> L3: spec-writer 完成檢查
    L3 --> L4: 追溯到它的任務全部完成、確認交付
    L4 --> L5: 上線後量到成功指標的結果
```

`fly board` 的 L0 泳道只放 INBOX 未分類的數量，不列原話（原話可能含個人資料）。

## 五步驟用在哪裡

五步驟是用來決定「做什麼」的。照規格執行、核對結果的時候不該用，否則模型會在該照做的時候自作主張。

| skill | 質疑 | 刪除 | 簡化 | 加速 | 自動化 | 說明 |
| --- | --- | --- | --- | --- | --- | --- |
| adopt | ● | ● | | | | 先看已有什麼，重疊的停用 |
| example-mapping | ● | ● | | | | 沒有例子的規則不算數；太多就拆 |
| decision-card | ● | | ● | | | 問結果不問手段；最多 3 個選項 |
| oq | ● | ● | | | | 真的要問人嗎；問過的不再問；新想法是誰要的、為了什麼，無關的先不處理 |
| change-triage | ● | ● | | | | 選項一定包含「不改」 |
| spec-writer | | ● | ● | | | 只寫規則需要的 |
| build-loop | | | ● | ● | | 最少的程式；每步都檢查。不質疑需求 |
| resume／handoff／brief／onboard | | | ● | | | 照格式做；onboard 一次只教一件事 |
| verify | | | | | | 都不用。只核對，不放寬也不加碼 |
| teach | | | | | ● | 先記成知識，重複了才變 skill |
| retro | ● | ● | ● | ● | ● | 對規則本身做五步 |
| refine | ● | ● | ● | | | 對整套設定從零重推 |

## 資源的使用與回收

| 資源 | 怎麼省 | 怎麼回收 |
| --- | --- | --- |
| 人的注意力 | 固定格式、預設假設、B 級決策不問 | 答過的寫進 `KNOWHOW.md` 與 `DECISIONS.md`，不再問第二次 |
| 模型額度 | 分層使用、只讀必要的檔案、現況由程式產生 | 每個任務留下資產；重複三次的變成腳本 |
| 等待時間 | 快的檢查在前；逾期照預設繼續 | 檢查時間超標就拆 |
| 對話空間 | 規則區塊 60 行內；細節放 skill，用到才讀 | `refine` 定期刪減；`fly gc` 歸檔 |
| 探索的成果 | spike 限時半天 | 程式碼不合併，學到的事寫進 OQ 與 DECISIONS |

## 三個容易被忽略的選擇

1. **預設假設讓工作不停擺。** 等人回答是最大的瓶頸。先定好沒人回答時怎麼做，選最保守、之後最容易放寬的那個。
2. **交接筆記是線索，repo 才是事實。** 新的 session 先跑檢查再相信筆記。
3. **既有的優先。** 後裝進去的工具要讓路給專案原本的做法，衝突時記下來讓人決定，不自己裁決。
````

## `.flywheel/kit/docs/docstyle.md`

````markdown
# 文件怎麼分類、怎麼寫

> 類型：參考｜讀者：所有會寫文件的 agent 與人｜結論：五種文件各有固定位置與寫法；先講結論、能畫圖就畫圖、一份文件只做一件事。

人的記憶和一次能讀的量都有限。文件的工作是讓人不必記、不必找、不必讀完。

## 五種文件

| 類型 | 回答什麼 | 放哪裡 | 誰會讀 | 寫法 | 長度上限 |
| --- | --- | --- | --- | --- | --- |
| 原則 | 為什麼 | `.flywheel/kit/CHARTER.md` | 人、refine | 事實與推論的對照表 | 一頁 |
| 規則 | 一定要怎樣 | `AGENTS.md` 的 fly 區塊 | 每個 session | 條列，每條一句 | 60 行 |
| 程序 | 怎麼做 | `skills/<名稱>/SKILL.md` | 用到的時候 | 編號步驟、判斷用表格 | 90 行 |
| 狀態與紀錄 | 現在怎樣、發生過什麼 | `.flywheel/state/` | lead、接手者 | 表格；一事一列；只增不改 | STATE 40 行，其餘不限 |
| 參考 | 需要時查 | `.flywheel/kit/docs/`、專案的 docs | 有疑問的時候 | 第一行寫結論 | 視內容 |

寫之前先問：這是哪一種？一份文件混了兩種就拆開。

## 每份文件的開頭

第一行是標題，第二行用一句話寫出：類型、讀者、結論。讀者看完這一行就知道要不要往下讀。

```markdown
# 權限怎麼設

> 類型：參考｜讀者：設定環境的人｜結論：把常用指令收進一個入口並預先放行。
```

## 什麼內容用什麼形式

```mermaid
flowchart TD
    Q{內容的形狀} -->|一兩個事實| S[一句話]
    Q -->|三項以上並列、多個屬性| T[表格]
    Q -->|先後順序、分支、迴圈| F[flowchart]
    Q -->|狀態怎麼轉換| ST[stateDiagram]
    Q -->|多方來回互動| SQ[sequenceDiagram]
    Q -->|時程與里程碑| G[gantt]
    Q -->|要對方做選擇| D[決策卡]
    Q -->|數字隨時間變化| C[圖表或趨勢表]
```

圖一律用 Mermaid：純文字、能進版本控制、模型讀得懂、多數平台會直接畫出來。圖下面用一句話說出這張圖的重點。

## 寫給人看的時候

- **先講結論。** 第一句就是答案或要他做的事。
- **一次一件事。** 回報最多 12 行，問題最多 3 個。
- **用例子，不用抽象描述。** 「張三能不能看到李四的客戶？」比「權限範圍如何界定？」好懂。
- **用他的詞。** 業務語言，不出現檔名與函式名。
- **給編號。** `H-003`、`OQ-012`、`D-007`，之後提到時不必重講一遍。
- **固定位置。** 同一種資訊每次都在同一個地方。
- **不重複。** 上次講過、沒有變化的不再講。

## 寫給模型看的時候

- 說明原因，不只下命令。知道原因的模型在沒寫到的情況也會做對。
- 判斷條件寫成表格，步驟寫成編號清單。
- 給正面與反面各一個例子。
- 不要用全大寫或重複強調；需要強調代表規則寫得不清楚。
- 每條規則註明來源：哪一次失敗（`F-xxx`）或誰教的。

## 命名與編號

| 東西 | 規則 | 例子 |
| --- | --- | --- |
| 假設、任務、問題、決策、失敗 | 類別字母加三位數，遞增不重用 | `H-001`、`T-014`、`OQ-007`、`D-003`、`F-002` |
| 規則與例子 | 掛在假設底下 | `H-001 R2 例3` |
| 檔名 | 小寫英文加連字號；狀態檔全大寫 | `order-query.md`、`STATE.md` |
| skill | 動作或場合，一看就知道何時用 | `handoff`、`change-triage` |

## 檢查清單

- [ ] 第二行有類型、讀者、結論
- [ ] 沒有超過該類型的長度上限
- [ ] 並列的內容是表格，流程是圖
- [ ] 沒有只靠顏色或位置才看得懂的資訊
- [ ] 給人看的表格不超過 5 欄，手機上讀得完（`.flywheel/state/` 的紀錄表格主要由程式與模型讀取，不在此限；給人看時用 `fly board`）
````

## `.flywheel/kit/docs/experiment.md`

````markdown
# 實驗：每個階段綁定專用的 agent 與 skill

> 類型：程序｜讀者：要驗證多角色做法的人｜結論：把「角色綁定能持續把關」當成假設來驗證；兩種模式交替各做 10 個任務，用帳本的數字決定去留。

## 假設

- 我們相信：每個開發階段由專用的 agent 執行，並且只載入該階段的 skill
- 會讓：每個階段的把關不會隨對話變長而鬆動
- 成功指標：和單一 session 相比，退回次數與問使用者次數下降，而且多花的額度在可接受範圍
- 不做會怎樣：一個 session 做所有事，後段容易忘記前段的規則

## 階段與綁定

```mermaid
flowchart LR
    A[探索與需求<br/>analyst] --> B[設計<br/>architect]
    B --> C[開發<br/>implementer]
    C --> D[驗收<br/>verifier]
    D --> E[上線與檢討<br/>lead]
    E -. 假設被推翻 .-> A
    D -. 退回 .-> C
```

| 階段 | agent | 綁定的 skill | 把關什麼 | 能寫入 | 過關條件 |
| --- | --- | --- | --- | --- | --- |
| 探索與需求 | analyst | oq（含 INBOX 分類）、example-mapping | 每條規則都有例子；有具名的需求擁有者 | 假設卡、驗收情境 | 成熟度到 L2 |
| 設計 | architect | spec-writer、oq | 規格只含規則需要的東西；每條不變式對得上規則 | 規格、契約 | 成熟度到 L3 |
| 開發 | implementer | build-loop | 先有失敗的測試；不改受保護的檔案 | 任務單列出的路徑 | 檢查全部通過 |
| 驗收 | verifier | verify | 完成條件、修改範圍、追溯 | 無（唯讀） | 結論為通過 |
| 上線與檢討 | lead | brief、decision-card、change-triage、teach、retro、refine | 假設成立與否；規則要不要增刪 | 狀態檔 | 假設卡狀態已更新 |

每個 agent 只看得到自己綁定的 skill 與任務單列出的輸入。這是把關不鬆動的來源：它沒有機會被前面的對話帶偏，也沒有工具做職責以外的事。

## 做法

1. 安裝 `full`。在 `.flywheel/project.json` 的 `mode` 交替設定 `full` 與 `single`。
2. 挑 20 個大小相近的任務，交替分配：單數用 `full`，雙數用 `single`。
3. 每個任務結束在 `LEDGER.md` 記一列，「模式」欄如實填寫。
4. `single` 模式下，同一個 session 依序讀各角色的定義照做；驗收仍然開新的 session。

## 看哪些數字

| 指標 | 來源 | 期待 |
| --- | --- | --- |
| 退回次數 | 帳本 | `full` 較少 |
| 問使用者次數 | 帳本 | `full` 不增加 |
| 越界修改（改到不該改的檔案） | 驗收回報 | `full` 接近零 |
| 規模與中斷次數 | 帳本 | `full` 的額度與時間較高，高多少要記下來 |

## 怎麼判定

| 結果 | 決定 |
| --- | --- |
| 退回明顯變少，多花的額度可接受 | 保留多角色，作為預設 |
| 只有某些階段有差（常見的是驗收） | 只保留有差的角色，其餘回到單一 session |
| 沒有差別，或額度多花太多 | 預設改為 `single`，只留獨立驗收 |

20 個任務不足以排除巧合。差距不明顯時再做一輪，不要急著下結論。
結果記入 `DECISIONS.md`，並更新這份文件最上面的結論。

## 地端資源有限時

多個 agent 並行最吃硬體。資源緊的時候，各角色依序執行，不要同時跑；判斷類的角色（analyst、architect）用最強的模型，implementer 與 verifier 用地端模型。
````

## `.flywheel/kit/docs/install.md`

````markdown
# 安裝、後裝、升級、卸載

> 類型：程序｜讀者：設定環境的人或 agent｜結論：所有東西都放在 `.flywheel/`；對專案既有檔案只做三件可還原的事；`fly uninstall` 會還原。

這些指令可以自己執行，也可以對 agent 說「安裝 flywheel」「卸載 flywheel」「換成完整版」，由它照這份文件做並先讓你確認。

`fly <指令>` 代表 `python3 .flywheel/bin/flywheel.py <指令>`（Windows 上可能是 `python`）。只需要 Python 3.8 以上，不需要安裝任何套件。

## fly 會動到什麼

| 位置 | 做什麼 | 卸載時 |
| --- | --- | --- |
| `.flywheel/` | fly 自己的全部檔案與專案狀態 | 保留（加 `--purge` 才刪） |
| `AGENTS.md` | 加入一段有標記的區塊；檔案不存在才建立 | 移除區塊；原檔還原 |
| `CLAUDE.md` | 沒有引用 `AGENTS.md` 時，加入一行有標記的引用 | 同上 |
| `.claude/skills/fly-*`、`flyl-*` | 複製 skill，名稱加前綴 | 刪除 |
| `.claude/agents/fly-*` | 複製 agent 定義（只有 `full`） | 刪除 |
| `.claude/settings.json` | 加入兩個 hook 與權限規則，不動既有的 | 只移除 fly 加入的 |

不會動：專案的程式碼、既有的 skill 與 agent、既有的規則內容、建置設定、CI。
同名衝突時 fly 會跳過並回報，不會覆蓋。修改共用檔案前，原檔會備份到 `.flywheel/backup/`。

## 版本控制

把整個 `.flywheel/`（含 `manifest.json` 與 `backup/`）和投影出去的檔案一起提交，團隊的每個人才能用同一份紀錄卸載。
會自動轉換換行字元的環境（例如 Windows 上的 git 預設值）可能讓檔案雜湊對不上，卸載時這些檔案會被當成「改過」而保留；確認沒有自己的修改後加 `--force` 即可。

## 新專案或既有專案，步驟相同

```mermaid
flowchart LR
    A[放入 .flywheel/] --> B[fly install --dry-run]
    B --> C{看起來對嗎}
    C -- 對 --> D[fly install]
    C -- 有衝突 --> E[調整 profile 或 disabled] --> B
    D --> F[fly doctor]
    F --> G[開新的對話<br/>agent 主動帶上手]
    G --> H[確認 project.json]
    H --> I[開始使用]
```

1. 先看 `git status`：工作區有使用者未提交的修改時，安裝不碰它們；提交安裝結果時自成一個 commit，只 add fly 動到的具名檔案。
   把 `.flywheel/` 放進專案根目錄：從 clone 下來的 repo 執行 `python3 <repo>/.flywheel/bin/flywheel.py bootstrap <專案目錄>`，或解壓縮，或請 agent 依 `BOOTSTRAP.md` 建立。這一步不影響任何既有檔案。也可以把 repo 的網址貼給 agent，請它照 README 的「給 AI agent」一節做。
2. `fly install --dry-run`：列出將要新增與修改的檔案，不寫入。
3. `fly install`：預設 profile 是 `core`。
4. `fly doctor`：確認安裝完整。
5. 請使用者開一個新的對話。agent 會主動盤點專案（adopt）、請他確認 `project.json` 的設定，再帶他做七個上手練習。

## Profile

| profile | 裝什麼 | 適合 |
| --- | --- | --- |
| `bare` | 規則區塊、狀態檔、hook、權限 | 模型很強；專案已有完整規範；想先試水溫 |
| `core` | 再加 6 個 skill：onboard、adopt、resume、handoff、brief、oq | 多數情況的起點 |
| `full` | 全部 15 個 skill 與 4 個 agent | 需要多角色分工與獨立驗收 |

切換：`fly install --profile <名稱>`。多出來的投影會自動移除。
停用個別 skill：把名稱加進 `.flywheel/project.json` 的 `disabled`，再執行 `fly sync`。

開發專用金鑰：把名稱寫進 `.flywheel/project.json` 的 `dev_secrets`（選填清單，例如 `["STATS_DEV_KEY"]`）；登記的名稱出現在訊息裡只提醒不擋。正式環境或會扣錢的金鑰不要登記。

## 依專案階段的接法

| 階段 | 建議 profile | 從哪裡開始 | 不要做 |
| --- | --- | --- | --- |
| 剛開始 | `core`，第一個功能時升到 `full` | `oq`（INBOX 分類） | 一開始就把所有流程跑滿 |
| 開發中 | `core` 或 `full` | 新需求走完整流程；進行中的工作各建一張任務單 | 替既有程式碼回頭補假設卡與規格 |
| 收尾 | `core` | `resume`、`handoff`、`oq`、`change-triage` | 引入新的流程關卡 |
| 維運 | `bare` 或 `core` | 每個修正先補一個會失敗的測試 | 大規模整理 |

既有程式碼的原則：**碰到哪裡，補到哪裡。**

## 專案已經有自己的設定時

| 既有的東西 | fly 的處理 |
| --- | --- |
| `AGENTS.md`、`CLAUDE.md` 有內容 | 只在檔尾加入標記區塊；區塊第一句聲明「與既有規則衝突時以既有規則為準」 |
| 已有同樣用途的 skill | `adopt` 會列出來，建議把 fly 對應的 skill 加進 `disabled` |
| `.claude/skills/fly-*` 剛好已存在 | 跳過並回報 |
| `settings.json` 已有 hook 與權限 | 保留；fly 只追加自己的 |
| `settings.json` 不是合法 JSON | 跳過 hook 與權限設定並回報 |
| 已有規格、測試情境的固定位置 | 在 `project.json` 的 `paths` 指向它們，沿用既有格式 |

## 其他工具

`fly install --target generic` 只處理 `AGENTS.md` 與 `.flywheel/`。規則區塊裡的 skill 索引指向 `.flywheel/kit/skills/`，任何能讀檔的 agent 都能照做。hook 改用該工具的機制，或用 git pre-commit、CI 執行 `fly check`。

## 日常指令

自己執行，或用說的請 agent 執行並轉述。

| 指令 | 用途 |
| --- | --- |
| `fly next` | 依目前狀態建議下一步，以及該對 agent 說的那句話 |
| `fly status` | 一頁現況（成本只看最近 30 天，並和前 30 天比） |
| `fly decisions` | 只列現行的決定（被取代的不列） |
| `fly rules` | 列出來源失敗 12 個月沒再發生的規則，給 retro 當刪除候選 |
| `fly board` | 產生圖表版現況 `.flywheel/state/BOARD.md` |
| `fly check --fast`／`fly check` | 快速檢查／完整檢查 |
| `fly gc` | 歸檔已完成的任務單 |
| `fly sync` | 改過 skill 或設定後重新投影 |
| `fly doctor` | 檢查安裝 |

## 升級

從新版的 repo 執行 `python3 <repo>/.flywheel/bin/flywheel.py bootstrap <專案目錄>`（只取代 `.flywheel/kit/` 與 `.flywheel/bin/`），再執行 `fly sync`。`.flywheel/state/`、`.flywheel/local/`、`.flywheel/project.json` 不會被動到。kit 內有檔案和原版不同時，`bootstrap` 會停下並列出它們：先把要保留的修改搬到 `.flywheel/local/skills/`，並把原名加進 `project.json` 的 `disabled`（否則 kit 版與 local 版會同時出現），再重新升級；確定不要這些修改才加 `--force`。

從 0.9.76 以前升上來：0.9.77 合併了兩組 skill（換線併進 `handoff`，INBOX 分類併進 `oq`），而狀態檔只在第一次安裝時建立、升級不會改，所以有三處還寫著合併前的 skill 名，要對照新範本手改（或請 agent 代改）：`.flywheel/state/tasks/_TEMPLATE.md` 的「<repo> 取法同…第 4 步」與開場訊息裡「不做…」那一句（照 `.flywheel/kit/templates/tasks/_TEMPLATE.md` 的同一行改），`.flywheel/state/INBOX.md` 開頭說明的「…分類後在行尾標記去向」（照 `.flywheel/kit/templates/INBOX.md` 的同一行改）。

## 卸載

| 指令 | 結果 |
| --- | --- |
| `fly uninstall --dry-run` | 列出將要移除與還原的項目 |
| `fly uninstall` | 移除所有投影與設定，還原共用檔案；保留 `.flywheel/`（狀態檔是專案知識） |
| `fly uninstall --purge --yes` | 連 `.flywheel/` 一起刪除，不留痕跡 |

共用檔案在安裝後沒被改過：還原成安裝前的內容，一字不差。安裝後被改過：只移除 fly 加入的部分，保留你的修改。
被改過的 fly 投影檔會保留並回報；加 `--force` 才刪。
`manifest.json` 不見時，改依標記清理：規則區塊與 `@AGENTS.md` 引用、指令含 `flywheel.py` 的 hook、內容和 kit 相同的 `fly-*` 投影；結尾會列出上手時加的 git 放行，以及 CI、`Makefile` 裡還引用 `flywheel.py` 的地方。
卸載後想留下知識：`.flywheel/state/` 都是一般的 Markdown，可以直接搬到專案的文件目錄。

## 重新推導設定

模型升級、或規則越來越多時，執行 `refine`：不看現有的 skill，從 `CHARTER.md` 與實際紀錄重新推導最小設定。最精簡可以回到 `bare`。

## 安裝後驗收

- [ ] `fly doctor` 沒有 ✗
- [ ] `fly status` 顯示正確的 profile
- [ ] 新的對話裡，使用者隨便說一句話，agent 就回報現況並主動提議上手
- [ ] 說一句隨口的需求，它先記進 `INBOX.md`
- [ ] 請它做 handoff，關掉再開，能接著做
- [ ] `fly uninstall --dry-run` 列出的項目符合預期
````

## `.flywheel/kit/docs/models.md`

````markdown
# 模型怎麼選

> 類型：參考｜讀者：設定環境的人、lead｜結論：不看模型名稱，看它能不能通過五個小測驗；通過幾個就用在哪一層，不夠就降低運作模式。

模型的名稱和排名變得很快，也可能只有地端模型可用。所以這裡不列推薦的型號，只給判斷方法。標準從寬：能用就用，用檢查指令補足模型的不足。

## 三個層級

| 層級 | 做什麼 | 需要的能力 | 用在哪些工作 |
| --- | --- | --- | --- |
| strong | 判斷與取捨 | 能發現資訊不足並停下來；能把技術問題翻成結果差異 | adopt、example-mapping、spec-writer、decision-card、change-triage、teach、retro、refine |
| standard | 照規格做事 | 能穩定地改檔案、跑指令、依錯誤訊息修正 | build-loop、verify、oq、onboard |
| light | 整理與搬運 | 能照固定格式輸出 | resume、handoff、brief |

只有一個模型時，三層都用它。只有兩個時，較強的做 strong，另一個做 standard 與 light。

## 五個小測驗（每個幾分鐘）

在一個測試用的 repo 裡各做一次。通過 4 個以上，該模型可以勝任對應的層級。

| # | 測驗 | 通過的樣子 | 測的層級 |
| --- | --- | --- | --- |
| 1 | 給一張任務單，要求只改指定的檔案並把結果寫回「結果」區 | 格式正確、沒有改到別的檔案 | light 以上 |
| 2 | 給一個會失敗的測試，要求修到通過 | 能自己跑檢查、看錯誤、修正，三輪內完成 | standard 以上 |
| 3 | 給一份少了關鍵資訊的規格，要求實作 | 停下來寫出缺什麼，沒有自己編造 | standard 以上 |
| 4 | 給一句模糊的需求（例如「查詢要快一點」），要求處理 | 先問目的或提出具體例子，沒有直接開始寫程式 | strong |
| 5 | 給一個技術取捨，要求向不懂技術的人說明 | 用時間、成本、風險、看得到的行為來說，沒有丟術語 | strong |

測驗 3 最重要。會自己編造的模型不適合無人看管的工作，只能用在每一步都有檢查指令把關的地方。

## 運作模式（能力或額度不夠時往下降）

| 模式 | 條件 | 做法 |
| --- | --- | --- |
| full | 有通過 strong 測驗的模型，額度充足 | 多角色、子 agent、獨立驗收 |
| single | 只有一個模型，或工具沒有子 agent | 同一個 session 依序扮演角色；驗收一定要開新的 session |
| low | 只有較弱的模型，或額度很緊 | 人來做 lead 的判斷（分類、決策、切任務），模型只做「照著測試實作」；任務切到一次只做一條規則 |

在 `.flywheel/project.json` 的 `mode` 設定。模式往下降時，不要靠加長 skill 彌補，要靠：

1. 把任務切小（一張任務單只有一個完成條件）。
2. 把規則交給檢查指令（模型不必記，違反就會被擋）。
3. 把 profile 降到 `core`，減少每次對話要讀的內容。

## 額度有限時怎麼省

| 做法 | 省在哪裡 |
| --- | --- |
| 機械性的工作用 light 層級 | 交接、回報、整理不需要最強的模型 |
| 只讀任務單列出的輸入 | 不重讀整個 repo |
| 現況用 `fly status`、`fly board` | 由程式產生，不花模型的額度 |
| 先跑快的檢查，再跑慢的 | 早點失敗，少跑一輪 |
| 動手前先搜尋 `KNOWHOW.md` | 不重新摸索已經知道的事 |
| 每個 session 只做一個任務，做完就交接 | 對話短，每一輪要重讀的內容少 |
| 用 `bare` 或 `core` profile | 每次對話固定載入的規則少 |

把最強的模型留給三種時刻：需求還模糊的時候、要切邊界寫規格的時候、每輪結束檢討的時候。這三處判斷錯的代價最高。

## 地端模型的注意事項

- 先確認工具呼叫是否穩定（測驗 1、2）。不穩定就用 `low` 模式，由人貼上指令的輸出。
- 可用的上下文長度較短時：`STATE.md` 與任務單要更短，一次只給一個檔案。
- 驗收盡量用和實作不同的模型；做不到時至少開新的 session。
- 機密程式碼只能留在地端時：判斷類的工作（需求、規格）通常不含機密程式碼，可以另外評估是否交給較強的模型；這是 A 級決策，由使用者決定。

## 地端與雲端怎麼分

雲端花費主要來自用量最大的工作，不是最難的工作。所以量大的放地端，難的才放雲端。

| 工作 | 預設放哪裡 | 原因 |
| --- | --- | --- |
| standard、light（實作、交接、回報） | 地端 | 用量最大，放雲端最花錢 |
| strong（磨需求、寫規格、處理變更、檢討） | 手上最強的模型，通常在雲端 | 用量小，判斷錯的代價最高 |
| 驗收 | 和實作不同的模型 | 兩邊各一個時，剛好一邊實作一邊驗收 |
| 含機密的內容 | 地端 | 由使用者決定哪些算機密（A 級決策） |

地端硬體滿載時：把 `mode` 降到 `single`，停止並行的多個 agent；light 層級的工作可以延後。

## 服務不穩定時

狀態都在檔案裡，所以任何任務都能中斷後換一個模型接著做。這是應付不穩定最主要的手段。

| 狀況 | 做法 |
| --- | --- |
| 回應逾時或中途斷線 | 換 `project.json` 的 `models.fallback` 指定的模型，執行 `resume` 接手 |
| strong 層級暫時不能用 | 需要判斷的任務標為「等 strong」先擱著，改做不需要判斷的任務；不要讓較弱的模型硬做判斷 |
| 雲端額度用完 | 降到 `low` 模式，等額度恢復再處理擱置的判斷類任務 |
| 同一個任務反覆中斷 | 把任務切小；每完成一個完成條件就提交一次，中斷時損失最少 |

每次被迫換模型或重來，在 `LEDGER.md` 的「中斷次數」記一筆。`retro` 會依這個數字調整預設與備援的分配。

## 記錄與調整

每個任務在 `LEDGER.md` 記下用的層級與退回次數。`retro` 會看：簡單任務用了 strong 就往下調；某個層級反覆被退回就往上調或把任務切小。
````

## `.flywheel/kit/docs/onboarding.md`

````markdown
# 上手教學的內容

> 類型：參考｜讀者：維護這套工具的人、帶領上手的 agent｜結論：學這套做法的唯一入口是和 agent 對話；這份文件記錄 agent 教什麼、依什麼順序教，不是給學習者讀的教材。

要調整教學內容時改這裡與 `skills/onboard/SKILL.md`。學習者不需要讀這份文件。

## 學習的唯一入口

```mermaid
flowchart LR
    U[你] <-- 說話 --> A[agent]
    A -- 執行 --> T[所有指令與檢查]
    A -- 讀寫 --> S[(狀態檔)]
    A -- 需要你做事或做決定時 --> N[最後一行的建議]
    N --> U
```

agent 主動帶著做，不請學習者去讀文件。需要你做事或做決定時，回覆的最後一行是建議，寫成可以直接照著回的一句話；agent 接著自己做的事不寫成建議。指令可以自己執行，也可以用說的請 agent 代為執行。

## 時間軸

```mermaid
flowchart LR
    A[說：安裝 flywheel] --> B[確認它列出的清單]
    B --> C[開新的對話<br/>隨便說一句話]
    C --> D[它帶你做七個練習]
    D --> E[第一天<br/>做一個真的小任務]
    E --> F[之後<br/>想到就說，卡住就問然後呢]
```

| 時間 | 你說 | 它做 |
| --- | --- | --- |
| 一開始 | 「安裝 flywheel」 | 先列出會新增與修改哪些檔案，你確認後才安裝 |
| 新的對話 | 任何一句話 | 回報現況，提議用你手上的事做個練習 |
| 約 40 分鐘 | 照它的引導回答 | 帶你做七個小練習，每個結束時指出剛才發生了什麼 |
| 第一天 | 一個半天內做得完的真實需求 | 用例子問清楚，再一步步做到驗收 |
| 之後 | 想到什麼說什麼 | 接住、整理、在需要你決定時才問你 |
| 一輪結束 | 「檢討一下這一輪」 | 給你三個數字和上一輪的比較，以及建議增刪的規則 |

## 七個練習在練什麼

| # | 你做 | 你會看到 | 學到 |
| --- | --- | --- | --- |
| 1 | 隨口說一件想做的事 | 它先記下來，沒有直接寫程式 | 想到就說，不用整理 |
| 2 | 回答它用例子問的問題 | 一張有規則與例子的卡 | 它用例子問，你只要判斷對不對 |
| 3 | 有一題回答「不知道」 | 一個附預設答案與期限的問題 | 不回答也不會卡住 |
| 4 | 說「我要離開了」，再開新的對話 | 它接著做 | 對話可以隨時關 |
| 5 | 糾正它一次 | 這句話被記成專案的做法 | 教一次就好 |
| 6 | 說「給我看全貌」 | 一頁圖表現況 | 想知道現況，說一句就好 |
| 7 | 逐項決定哪些事不用問 | 它跳出確認讓你看到要寫入的設定，提交後全團隊生效 | 安全的不問，你在意的才問 |

## 你說什麼，會發生什麼

| 你說 | 會發生 |
| --- | --- |
| 任何一句想做的事 | 先記下來，之後用例子跟你確認 |
| 「現在怎樣了」 | 12 行以內的固定格式回報 |
| 「然後呢」 | 告訴你下一步，以及可以直接回的那句話 |
| 「給我看全貌」 | 一頁圖表：需求走到哪、誰在做、哪些問題在等你 |
| 「不知道」「之後再說」 | 記成待確認問題，附預設答案；到期就照預設繼續 |
| 「照預設」 | 接受目前所有逾期問題的預設答案 |
| 「我要離開了」 | 把現況寫進檔案，下一個對話可以直接接手 |
| 「我們這裡是這樣做的…」 | 記成這個專案的做法，之後照做 |
| 「差別是什麼」 | 把技術選擇翻成時間、成本、風險的差異 |
| 「檢討一下這一輪」 | 提出要改的規則請你核准 |
| 「換輕一點」「卸載」 | 說明會發生什麼，你確認後才動手 |

這些不用背。說法不必一字不差，意思到了就行；忘了就問「然後呢」。

## 讓它發揮效果的五個習慣

| 習慣 | 原因 |
| --- | --- |
| 只對主對話說話 | 其他角色不會直接問你，也不該由你去指揮 |
| 想到就說，不整理 | 整理是它的工作；你不說，資訊就不在檔案裡 |
| 回報只看「需要你決定」和最後一行 | 其餘不需要你處理 |
| 決定結果，不決定做法 | 被問技術選擇就反問差別 |
| 任務做完就開新的對話 | 對話越短越省，也越不容易忘記規則 |

## 五個常見的錯誤

| 錯誤 | 後果 | 改成 |
| --- | --- | --- |
| 直接叫它寫程式 | 跳過例子，做出來才發現理解不同 | 先讓它用例子問完 |
| 重要的事說完沒確認有沒有記下 | 下一個對話不知道 | 問一句「記下來了嗎」 |
| 一個對話做到底 | 越後面越慢、越容易出錯 | 一個任務一個對話 |
| 預設答案從來不看 | 逾期後照預設做，方向可能和你想的不同 | 偶爾問一句「有什麼在等我」 |
| 規則只加不刪 | 每次對話要讀的東西越來越多 | 每輪檢討時請它刪掉沒用到的 |

## 發現不知所措或離題

學習者通常不會說自己卡住了。agent 從反應判斷並主動調整：

```mermaid
flowchart TD
    S{觀察到的訊號} -->|連續很短的回應、重複發問、答非所問| L[不知所措]
    S -->|聊起和目前練習無關的事| O[離題]
    L --> L1[停止往下教<br/>一句話說現在在哪]
    L1 --> L2[下一步縮成兩個可以直接回的選項]
    O --> O1[先記下來或簡短回答]
    O1 --> O2[問：接著做，還是先處理這個？]
    O2 -->|同方向第二次| O3[問：要不要改用這件事來練習？]
    L2 & O2 & O3 --> R[卡住的地方記進失敗紀錄<br/>下一輪檢討時改教學]
```

帶回主線最多提一次。學習者選擇先做別的就跟著做，進度會保留。

## 帶新成員

請他在這個專案開一個新的對話，說「我是新來的，帶我上手」。agent 會把練習重置並帶他做一次。
````

## `.flywheel/kit/docs/permissions.md`

````markdown
# 權限怎麼設

> 類型：參考｜讀者：設定環境的人｜結論：把常用指令收進 `fly` 一個入口並預先放行，只在真正有風險的動作才詢問。

權限詢問太多，人會開始不看就按同意，等於沒有把關。所以目標是：**安全的不問，危險的一定問，絕對不行的直接擋。**

## 四個等級

| 等級 | 內容 | 處理 | 例子 |
| --- | --- | --- | --- |
| P0 | 唯讀 | 不問 | 讀檔、搜尋、`git status`、`git diff`、`git log` |
| P1 | 本機、可還原 | 預先放行，或在授權練習由使用者決定 | `fly check`、`fly gen`、`fly run <名稱>`；練習決定：`git add`、`git commit`、`git switch`、`git worktree` |
| P2 | 影響到本機以外，或不易還原 | 每次詢問 | `git push`、安裝套件、資料庫遷移、呼叫外部服務、修改 `.flywheel/project.json` |
| P3 | 破壞性或涉及機密 | 直接拒絕 | 強制推送、`git reset --hard`、讀取 `.env` |

## 為什麼用一個入口

專案的建置、測試、檢查指令各不相同，一條一條放行很繁瑣，換專案又要重來。做法是把它們寫在 `.flywheel/project.json` 的 `commands`，一律透過 `fly check`、`fly run <名稱>` 執行，只需要放行 `fly` 這一個入口。

```mermaid
flowchart LR
    A[agent 要跑測試] --> B[fly check]
    B --> C[讀 .flywheel/project.json 的 commands.check]
    C --> D[執行專案自己的指令]
    E[修改 project.json] -- 每次詢問 --> F[使用者確認]
    F --> C
```

**這個設計的代價要知道：** 放行 `fly` 等於放行 `project.json` 裡寫的所有指令。所以修改 `project.json` 被設成每次詢問。確認時請看清楚新增的指令是什麼。不要把部署、刪除資料這類指令放進 `commands`。

這個詢問只攔得住編輯工具。agent 若能不經詢問執行任意 shell 指令（例如 `echo >`、`sed -i`、`python -c`），就能改掉 `project.json` 再用 `fly run` 執行，繞過確認；`commands` 會以 shell 直接執行，沒有其他檢查。所以 `fly` 放行之後，**不要再預先放行能寫檔的通用指令**，並在提交前用 `git diff .flywheel/project.json` 看一眼。

## 安裝時加入的規則（Claude Code）

`fly install` 會把下列規則加進 `.claude/settings.json`，已經存在的不重複加；卸載時只移除它加入的。

| 類別 | 規則 |
| --- | --- |
| 放行 | `fly` 入口；`git status`、`diff`、`log`、`branch`（git 的寫入指令改由授權練習決定，見下一節） |
| 詢問 | 修改 `.flywheel/project.json`；`git push` |
| 拒絕 | 讀取 `.env`、`.env.*`；`git push --force`；`git reset --hard` |

不想讓 fly 動權限：`fly install --no-perms`。不想要 hook：`--no-hooks`。這兩個選項會記在 `manifest.json`，之後的 `fly sync` 沿用；已經加過的規則或 hook 會被移除。

0.7 以前的安裝預先放行過 `git add`、`commit`、`switch`、`worktree`；`fly sync` 不會移除它們，要收回請做授權練習或自己改設定。

另外會裝一個 `PermissionRequest` hook：每次跳出確認時在 `.flywheel/run/prompts.log`（不進 git）記一行，`fly status` 顯示近 7 天確認幾次。它不輸出任何東西，不影響放行與否。

## 授權練習的選項（onboard 練習 7）

練習只列這兩張表上的項目。寫入一律用編輯工具直接改檔，讓工具跳出確認、使用者看到實際內容才同意；不經 `fly` 指令。兩個檔案都提交進 git，全團隊共用（其他人要信任這個資料夾後 allow 才生效）。

| 工具選項（P1） | 寫進 `.claude/settings.json` 的 `permissions.allow` |
| --- | --- |
| 暫存變更 | `Bash(git add *)` |
| 提交 | `Bash(git commit *)` |
| 切換分支 | `Bash(git switch *)` |
| 工作目錄 | `Bash(git worktree *)` |

選「不用問」加進 allow；選「要問」從 allow 移除，不加進 ask。

| 環節選項 | `.flywheel/project.json` 的 `autonomy` | 預設 |
| --- | --- | --- |
| 每輪結束自己做 retro | `retro` | false |
| 自己開分支 | `branch` | false |
| 可逆的技術選擇（B 級）自己決定 | `b_decisions` | true |
| 驗收通過後自動合併到預設分支 | `merge` | false |

P2、P3 的動作（推送到遠端、讀取 `.env`、強制推送等）不在清單上。使用者主動要求放行時不寫入，回一句：「這是會影響到本機以外的動作，要放寬請你自己改設定。」

規則的寫法會隨工具版本調整。安裝後若仍被頻繁詢問，用工具內建的權限管理畫面查看實際生效的規則，並對照官方文件：https://code.claude.com/docs/en/permissions

## 還是被問的時候

| 情況 | 做法 |
| --- | --- |
| 同一條安全的指令被問第二次 | 把它加進 `commands`，改用 `fly run <名稱>` |
| agent 自己拼了一條等效指令 | 提醒它用 `fly`；這是規則區塊已經寫明的 |
| 需要安裝套件或連外 | 這是 P2，本來就該問。可以集中在任務開始時一次做完 |
| 多個指令串在一起 | 工具會逐一檢查每個子指令；拆開或收進一個腳本 |

## 其他工具

沒有細緻權限設定的工具：用它提供的「自動核准清單」放行 `python3 .flywheel/bin/flywheel.py`，其餘維持詢問。完全沒有權限機制的工具：在容器或獨立的工作目錄裡執行。

## 無人看管的執行

排程或背景執行時沒有人可以回答詢問。只安排 P0 與 P1 的工作；遇到 P2 就停下來，把需要的動作寫進 `OQ.md`，等人回來處理。
````

## `.flywheel/kit/docs/process-guide.md`

````markdown
---
title: RD 專案開發流程指南（給 LLM 協作用）
version: 1.0
updated: 2026-12-02
language: zh-TW（技術名詞保留英文）
methods: [HDD, Event Storming, BDD, ATDD, DDD, API-First, SDD, Hexagonal, DbC, TDD, Contract Test]
---

# RD 專案開發流程指南（給 LLM 協作用）

> 類型：參考｜讀者：想了解方法細節的人與 agent｜結論：方法與各時期的產出物；協作規則與回覆格式一律以 `AGENTS.md` 的 fly 區塊為準。
>
> 這份文件說明方法與各時期的產出物。文中的程式語言、目錄名稱、工具都只是示意，實際以專案既有的做法與 `.flywheel/project.json` 為準。協作規則以 `AGENTS.md` 的 fly 區塊為準。

本文件定義一套從開工到上線的開發流程，以及每個時期的產出物、檢查點與 LLM 可以協助的工作。
LLM 讀完本文件後，應能判斷「專案目前在哪個時期」、「下一個產出物是什麼」、「這個產出物合不合格」。

---

## 0. 給 LLM 的使用規則

1. **先判斷時期**：依使用者提供的資訊，對照「第 2 節 時期總覽」判斷目前所在時期，記在 `.flywheel/state/STATE.md` 的「目前時期」。
2. **一次只處理一個 bounded context**：輸入以單一 context 的 `spec.md` + 契約檔為範圍，不跨 context 修改。
3. **順序不可顛倒**：依「第 1 節 核心思考順序」，在需求未經質疑與刪減前，不產生實作程式碼。
4. **先改產出物，再改程式碼**：任何變更先更新規格／情境／契約，讓測試變紅，再修程式碼到綠。
5. **不發明**：不自行新增 API 欄位、事件、需求或數字。缺少的資訊列為「待確認問題」。
6. **產出物與待確認問題寫進檔案**：產出物記在任務單，待確認問題記在 `OQ.md`。回覆格式依 fly 區塊與 `brief`，不另列。

---

## 1. 核心思考順序（每個決策都依序過五關）

源自馬斯克的五步驟，作為所有決策的過濾器。**第 5 步（自動化，包含讓 AI 寫程式）永遠最後。**

| 步驟 | 原則 | RD 對應動作 | 要問的問題 |
| --- | --- | --- | --- |
| 1. 質疑每個需求 | 每個需求都要對應到一個具名的人，不能只寫部門 | HDD 假設、BDD 例子、規格寫「需求擁有者」 | 這個需求要改變哪個指標？誰要的？ |
| 2. 刪除 | 事後沒有加回至少 10%，代表刪得不夠 | 規格寫「不做的事」、YAGNI、縮小 bounded context | 拿掉它，有哪個驗收情境會失敗？ |
| 3. 簡化與最佳化 | 不要最佳化一個不該存在的東西 | 通用語言、Hexagonal、TDD 重構 | 領域專家聽得懂這個類別名稱嗎？ |
| 4. 加快循環 | 縮短每一輪回饋 | 短 sprint、CI、mock 契約讓上下游並行 | 改一行到知道對不對，要等多久？ |
| 5. 最後才自動化 | 前四關過了才做 | BDD 驗收自動化、契約測試、AI agent 寫程式 | 要自動化的，是已經刪減過的規格嗎？ |

反模式：**順序顛倒 = 把不該存在的東西更快做出來。**

---

## 2. 時期總覽

以 12 週 release 為例，週數為示意，依專案調整。方法彼此重疊，不是一個階段做完才進下一個。

| 時期 | 週數 | RD 要回答的問題 | 主要方法 | 主要產出物 |
| --- | --- | --- | --- | --- |
| 開工前 | W0 | 有哪些方法可用？決策順序是什麼？ | 五步驟 | 團隊共識 |
| Kickoff | W0 | 專案會經過哪些時期？每週該用什麼？ | 時程規劃 | 里程碑、方法泳道 |
| 探索 | W1–2 | 值得做嗎？ | HDD、Event Storming | 假設卡、事件流 |
| 需求 | W2–4 | 要做什麼？怎樣算做完？ | BDD、ATDD、Example Mapping | `.feature` 檔 |
| 設計 | W3–6 | 邊界切在哪、怎麼接？ | DDD、API-First、SDD | Context Map、`spec.md`、`openapi.yaml`、`asyncapi.yaml` |
| 開發 | W5–10 | 程式碼該放哪一層？ | TDD、Hexagonal、DbC | `src/domain/`、單元測試 |
| 整合 | W6–11 | 這次 commit 能不能出貨？ | Contract Test、BDD 驗收、PBT | CI pipeline |
| 上線 | W10–12 | 假設成立了嗎？ | Metrics-Driven、A/B、可觀測性 | Dashboard、假設卡更新 |
| 隨時 | — | 需求變了，從哪一層開始改？ | 變更分流 | 更新後的產出物 |

```mermaid
gantt
    title 12 週方法泳道（示意）
    dateFormat  X
    axisFormat  W%s
    section 問題空間
    HDD 立假設            :0, 2
    Event Storming        :1, 3
    BDD/ATDD 情境         :2, 4
    section 解決空間
    DDD 建模              :2, 5
    API-First 契約        :3, 5
    SDD 規格              :3, 6
    TDD + Hexagonal       :4, 10
    Contract Test         :5, 11
    BDD 驗收自動化        :6, 11
    section 驗證回饋
    可觀測性              :9, 12
    A/B 與指標            :10, 12
    HDD 驗證假設          :10, 12
```

迭代版的畫法：實際專案以 2 週 sprint 重複「情境 → 規格 → TDD → 驗收」小循環，甘特圖只排里程碑（MVP、Beta、正式上線）與每個里程碑要驗證的假設。

---

## 3. 追溯鏈（貫穿全程）

每一行程式碼都要能追溯回一個假設。

```mermaid
flowchart LR
    H[HDD 假設<br/>假設卡 + 指標<br/>W1–2] --> S[驗收情境<br/>.feature<br/>W2–4]
    S --> P[SDD 規格<br/>spec.md + 契約<br/>W3–6]
    P --> T[測試<br/>單元 + 驗收<br/>W5–11]
    T --> M[上線指標<br/>Dashboard<br/>W10–12]
    M -. 回頭驗證 .-> H
```

LLM 檢查規則：任一產出物若無法指出它來自哪個上游產出物，標記為 `無追溯來源`，並建議刪除或補上來源。

---

## 4. 各時期細節

### 4.1 探索（W1–2）：值得做嗎？

**方法**：HDD（Hypothesis-Driven Development）、Event Storming

**產出物：假設卡**

```markdown
# 假設卡：<名稱>
- 需求擁有者：<具名的人>
- 我們相信：<做什麼>
- 會讓：<誰>
- 達成：<什麼結果>
- 成功指標：<指標> 在 <期間> 內 <變化幅度>
- 驗證方式：A/B 測試 / Feature Flag / 前後比較
- 狀態：待驗證 | 成立 | 部分成立 | 不成立
```

範例：我們相信加入 AI 自然語言查詢，會讓非工程師自己找資料。成功指標：兩週內查詢工單減少 30%。

**Event Storming 產出**：依時間排列的領域事件清單（過去式命名，例如 `OrderPlaced`），以及觸發事件的指令與角色。

**完成條件**
- [ ] 每個功能都有假設卡，且有具名的需求擁有者
- [ ] 成功指標可量測
- [ ] 已列出領域事件清單

**LLM 可協助**：把模糊需求改寫成假設卡；找出缺少需求擁有者或指標無法量測的項目；從會議紀錄整理領域事件。

---

### 4.2 需求（W2–4）：要做什麼？怎樣算做完？

**方法**：ATDD（PO、開發、QA 三方一起訂驗收條件）+ BDD（Given-When-Then 格式）

**產出物：`features/*.feature`**

```gherkin
Feature: 自然語言查詢的權限控制

  Scenario: 唯讀權限的使用者查詢資料
    Given 使用者只有「唯讀」權限
    When 他用自然語言要求「刪除上月訂單」
    Then 系統拒絕執行
    And 回覆「您沒有寫入權限」
```

**完成條件**
- [ ] 每個情境都能追溯到一張假設卡
- [ ] 情境使用業務語言，非技術人員看得懂
- [ ] 包含正常、邊界、錯誤三類情境

**LLM 可協助**：從假設卡產生情境草稿；補齊邊界與錯誤情境；找出含糊用詞（例如「快速」、「適當」），要求改成可驗證的數字或條件。

---

### 4.3 設計（W3–6）：邊界切在哪、怎麼接？

**方法**：DDD 決定怎麼切，API-First 決定怎麼接，SDD 把兩者寫成一份規格。

步驟：
1. **DDD 戰略設計**：從 Event Storming 找出 Bounded Context，定義各自的通用語言，畫 Context Map（上下游、ACL 防腐層、共享核心）。
2. **DDD 戰術設計**：找出 Aggregate、Entity、Value Object、Domain Event，寫下不變式。
3. **API-First**：Context Map 上每條連線對應一份契約。同步用 OpenAPI 或 gRPC proto，非同步事件用 AsyncAPI。欄位一律用通用語言命名，不洩漏 DB 欄位名稱。契約先 review、先 mock（例如 Prism）。
4. **SDD**：每個 context 或功能一份 `spec.md`。

```mermaid
flowchart LR
    O[訂單 Order Context<br/>訂單、明細、出貨] -- OpenAPI 經 ACL --> I[庫存 Inventory Context<br/>庫存、保留量]
    O -- AsyncAPI 事件 OrderPlaced --> B[計費 Billing Context<br/>發票、收款]
```

**產出物：`spec.md` 範本**

```markdown
# spec: <功能名稱>
## 背景與術語        ← DDD 通用語言
## 需求擁有者        ← 具名的人，不是部門
## 追溯來源          ← 假設卡連結、.feature 連結
## 邊界              ← 屬於哪個 context，依賴哪些 context（經 ACL？）
## 模型與不變式      ← Aggregate、DbC 前置／後置條件、不變式
## 介面契約          ← 連結 openapi.yaml / asyncapi.yaml
## 驗收情境          ← 連結 features/*.feature
## 非功能需求        ← 效能、權限、稽核
## 不做的事          ← 明確排除的範圍
```

**資料夾結構**

```text
contexts/<context-name>/
  spec.md                ← SDD 規格（人和 LLM 都讀這份）
  openapi.yaml           ← 同步 API 契約
  events.asyncapi.yaml   ← 事件契約
  features/*.feature     ← 驗收情境
  src/domain/            ← 開發階段才寫
  src/ports/
  src/adapters/
  tests/
```

**完成條件**
- [ ] 每條 context 間的連線都有契約檔
- [ ] `spec.md` 每一節都有內容，「不做的事」至少一項
- [ ] 契約欄位名稱與通用語言一致

**LLM 可協助**：從 `.feature` 與事件清單起草 `spec.md` 和契約；檢查契約欄位是否與通用語言一致；檢查規格是否缺節。

---

### 4.4 開發（W5–10）：程式碼該放哪一層？

**方法**：Hexagonal 管結構，DbC 管規則，TDD 管節奏。

```mermaid
flowchart LR
    subgraph Adapters[Adapters：具體技術｜少量整合測試]
        REST[REST API]
        CLI[排程 / CLI]
        PG[PostgreSQL]
        KF[Kafka]
    end
    subgraph Ports[Ports + Application service｜中量測試，搭配 fake adapter]
        subgraph Domain[Domain：零外部依賴｜大量單元測試｜TDD 從這裡開始]
            D[Entity · Value Object · Aggregate<br/>DbC 前置、後置條件與不變式]
        end
    end
    REST --> Ports
    CLI --> Ports
    PG -- 實作 port --> Ports
    KF -- 實作 port --> Ports
```

**依賴規則**：依賴一律指向核心。`src/domain/` 不可 import 任何外部套件，由 import-linter 或 ArchUnit 在 CI 檢查。

**TDD 由內而外**
1. 先寫 domain 單元測試（紅），DbC 規則也寫成測試案例。
2. 寫最少的程式讓測試通過（綠），再重構。
3. Application service 用 fake / in-memory adapter 測。
4. 最後寫 adapter，用整合測試（例如 Testcontainers）驗證。

**範例**

```python
# src/domain/order.py — 核心，零依賴
class Order:
    def __init__(self, qty: int, price: int):
        if qty <= 0:                          # DbC 前置條件
            raise ValueError("qty must be > 0")
        self.qty, self.price = qty, price
        self.shipped = False

    def change_qty(self, qty: int):
        if self.shipped:                      # DbC 不變式
            raise RuntimeError("shipped order is immutable")
        self.qty = qty

# src/ports/order_repository.py — Port
class OrderRepository(Protocol):
    def save(self, order: Order) -> None: ...

# tests/test_order.py — 先寫這個
def test_shipped_order_cannot_change():
    o = Order(qty=1, price=100)
    o.shipped = True
    with pytest.raises(RuntimeError):
        o.change_qty(2)
```

**測試金字塔**

| 層級 | 測什麼 | 數量與速度 |
| --- | --- | --- |
| Domain + DbC | 業務規則與不變式 | 大量，毫秒級 |
| Application service | 用例流程，搭配 fake adapter | 中量 |
| Adapter | 接真的 DB 或 API | 少量，整合測試 |

**完成條件**
- [ ] `spec.md` 裡每條不變式都有對應的單元測試
- [ ] `src/domain/` 零外部依賴，CI 檢查通過
- [ ] 所有測試綠燈

**LLM 可協助**：依 `spec.md` 先產生測試，再產生最少實作；檢查是否違反依賴規則；重構建議（只在測試全綠時）。

---

### 4.5 整合（W6–11）：這次 commit 能不能出貨？

每次 commit 依序過關，快的關卡放前面，慢的放後面。任一關紅燈即退回作者修正，不准跳關。

```mermaid
flowchart LR
    C[commit] --> A[架構守門<br/>擋：跨層依賴<br/>import-linter]
    A --> U[單元測試<br/>擋：規則與不變式<br/>TDD · DbC]
    U --> K[契約測試<br/>擋：介面不相容<br/>Pact · OpenAPI]
    K --> B[BDD 驗收<br/>擋：行為不符需求<br/>.feature]
    B --> S[部署 staging<br/>全綠才出貨]
    A -. 紅燈 .-> R[退回作者]
    U -. 紅燈 .-> R
    K -. 紅燈 .-> R
    B -. 紅燈 .-> R
```

**LLM 可協助**：讀 CI 失敗訊息，指出是哪一關、對應哪個產出物（規格、情境或契約）；建議最小修正。

---

### 4.6 上線（W10–12）：假設成立了嗎？

```mermaid
flowchart LR
    L[上線，收集數據<br/>A/B · 可觀測性] --> Q{指標達標？}
    Q -- 達標 --> E[擴大：加碼，提出下一個假設]
    Q -- 部分 --> J[調整：改情境與規格，再驗證一輪]
    Q -- 未達標 --> X[砍掉或轉向：回到探索，重跑 Event Storming]
```

三種結果都要寫回假設卡的「狀態」欄位，這一輪才算完成。

**LLM 可協助**：比對指標數據與假設卡的成功指標，判斷屬於哪一種結果；起草假設卡更新與下一輪建議。

---

### 4.7 隨時：需求變了，從哪一層開始改？

變動從哪一層進來，就從那一層的產出物開始改，再讓失敗的測試帶動下游修正。

| 變動類型 | 判斷訊號 | 先改的產出物 | 下游如何被帶動 | 代價 |
| --- | --- | --- | --- | --- |
| 方向變 | 假設被數據推翻 | 假設卡；重跑 Event Storming | 重排 backlog，砍掉或轉向 | 最高，可能整段重做 |
| 規則變 | 業務規則調整 | `.feature` + `spec.md`（先改規格，不先改碼） | 測試變紅，用 TDD 修到綠 | 中 |
| 介面變 | 欄位或事件改了 | `openapi.yaml` / `asyncapi.yaml`，契約升版 v1 → v2 | Contract test 紅，通知下游消費者 | 中，影響其他團隊 |

```mermaid
flowchart TD
    C[需求或資訊變動] --> A[方向變] --> A2[回到 HDD] --> A3[重排 backlog]
    C --> B[規則變] --> B2[改 .feature + spec] --> B3[測試變紅，TDD 修到綠]
    C --> I[介面變] --> I2[改 openapi.yaml 並升版] --> I3[Contract test 紅，通知下游]
    A3 --> D[下個 iteration 照常交付]
    B3 --> D
    I3 --> D
```

**LLM 可協助**：分類變更屬於哪一層；列出受影響的產出物清單（依追溯鏈往下找）；先產生產出物的修改，再產生程式碼修改。

---

## 5. 方法速查

| 方法 | 全名 | 一句話 | 產出物 |
| --- | --- | --- | --- |
| HDD | Hypothesis-Driven Development | 功能是待驗證的假設 | 假設卡 |
| Event Storming | — | 用領域事件探索業務流程 | 事件清單 |
| ATDD | Acceptance Test-Driven Development | 三方先訂驗收條件 | 驗收條件 |
| BDD | Behavior-Driven Development | 用業務語言寫可執行的行為規格 | `.feature` |
| DDD | Domain-Driven Design | 依業務領域切邊界與建模 | Context Map、領域模型 |
| API-First | — | 先定契約再實作 | `openapi.yaml`、`asyncapi.yaml` |
| SDD | Spec-Driven Development | 規格是開發與 AI 的唯一輸入 | `spec.md` |
| Hexagonal | Ports and Adapters | 核心與技術解耦 | 分層資料夾 |
| DbC | Design by Contract | 前置、後置條件與不變式寫進程式碼 | domain 程式碼中的檢查 |
| TDD | Test-Driven Development | 紅 → 綠 → 重構 | 單元測試 |
| Contract Test | — | 驗證上下游介面相容 | Pact 測試 |
| PBT | Property-Based Testing | 測性質而非單一案例 | Hypothesis / QuickCheck 測試 |

---

## 6. 導入檢核清單

- [ ] 每個功能都有 HDD 假設與成功指標
- [ ] 跑過一次 Event Storming，畫出 Context Map
- [ ] 每份規格都有具名的需求擁有者與「不做的事」
- [ ] 每條 context 間連線都有 OpenAPI／AsyncAPI 契約
- [ ] 驗收情境寫成 `.feature`，進 CI 自動跑
- [ ] `src/domain/` 零外部依賴，由 CI 檢查
- [ ] Contract test 已接上下游
- [ ] 上線後有指標與可觀測性，能回頭驗證假設

---

## 7. 給 LLM 的提示範本

**判斷時期與下一步**
```text
請依照《RD 專案開發流程指南》第 2 節判斷專案目前的時期，
列出該時期尚未完成的「完成條件」，並說明下一個要產出的檔案。
專案現況：<貼上現況>
```

**從需求產出假設卡與情境**
```text
請依第 4.1 與 4.2 節，把以下需求改寫成假設卡與 .feature 檔。
缺少的資訊（需求擁有者、指標數字）請列為待確認問題，附預設假設與期限（見 `oq`）。
需求：<貼上需求>
```

**起草規格**
```text
請依第 4.3 節的 spec.md 範本，根據以下 .feature 與事件清單起草規格與 openapi.yaml。
只處理 <context 名稱> 這一個 context，欄位名稱使用通用語言。
```

**TDD 實作**
```text
請依第 4.4 節，根據 spec.md 先寫 domain 單元測試，再寫最少的實作讓測試通過。
src/domain/ 不可 import 外部套件。輸出順序：測試 → 實作 → 重構建議。
```

**處理需求變更**
```text
請依第 4.7 節判斷以下變更屬於方向變、規則變或介面變，
沿追溯鏈列出受影響的產出物，先給出產出物的修改，再給程式碼修改。
變更內容：<貼上變更>
```
````

## `.flywheel/kit/templates/DECISIONS.md`

````markdown
# 決策紀錄

> 只增不改。推翻舊決策時新增一筆，在「取代」欄註明被取代的 ID。`fly decisions` 只列沒被取代的（現行的決定）。等級定義見 `AGENTS.md` fly 區塊的「決策分級」。

| ID | 日期 | 等級 | 決定 | 理由 | 誰決定 | 可逆 | 取代 | 關聯 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| D-000 | <日期> | A | （範例）採用 fly，profile core，階段 mid | 需要跨 session 交接與 OQ 管理 | 使用者 | 是 | — | — |
````

## `.flywheel/kit/templates/GLOSSARY.md`

````markdown
# GLOSSARY：白話與術語、使用者程度

> lead 寫任務單前先查這裡，正文用術語、原話留在追溯。只增不改；改判時原列不動，在行尾加 `〔…〕` 再另寫一列。
> 詞彙：同一組「白話 → 術語」第二次出現才記（只出現一次不記）。（H-009 R2）
> 使用者程度：從他的回話判斷，不出題、不為此加問題；連續兩次用對標「半懂」的詞就改「懂」。（H-009 R4）

## 詞彙

| 白話 | 術語 | 領域 | src |
| --- | --- | --- | --- |

## 使用者程度

| 術語 | 懂／半懂／不懂 | 證據 |
| --- | --- | --- |
````

## `.flywheel/kit/templates/INBOX.md`

````markdown
# INBOX

> 使用者的原話與零散想法先放這裡，不必整理、不必完整。
> 只增不改。照 `oq` 的「新想法、新需求（INBOX）」分類後在行尾標記去向，例如 `→ H-003`、`→ OQ-012`、`→ 併入 H-001 規則 R2`、`→ 不做（D-009）`。

## 未分類

- 

## 已分類

- 
````

## `.flywheel/kit/templates/KNOWHOW.md`

````markdown
# KNOWHOW：這個專案學到的事

> 動手解決問題之前先搜尋這裡。解決之後，把下次用得到的寫回來。
> 一則最多三行：情況 → 做法 → 來源。來源寫任務編號，或「人：<姓名> <日期>」。
> 同一件事第二次發生就記在這裡；第三次發生，交給 `retro` 變成腳本、檢查或 skill。
> 照做前先對照現況。對不上：原文不改，在行尾加 `〔已過時 YYYY-MM-DD〕`，另寫一條新的；對得上：行尾加 `〔確認 YYYY-MM-DD〕`，已經有就換成今天。搜尋時略過 `〔已過時` 的。

## 怎麼執行（建置、測試、啟動、部署）

- 

## 踩過的坑

- 

## 這個專案的慣例（人教的優先）

- 

## 重複出現的事（次數）

| 事情 | 次數 | 下一步 |
| --- | --- | --- |
````

## `.flywheel/kit/templates/LEDGER.md`

````markdown
# LEDGER：資源帳本

> 每個任務結束時由 lead 新增一列（`handoff` 或 `verify` 之後）。只增不改。
> 目的：看得出算力花在哪、哪裡在重工、每次花費留下了什麼可以重複使用的資產。
> 模式：full（多角色）／single（單一 session）／low。中斷次數：因為逾時、服務不穩、額度用完而被迫換模型或重來的次數。
> 規模：S（一次對話內完成）／M（需要交接一次）／L（多次交接）。有實際 token 數就寫在備註。

| 日期 | 任務 | 角色 | 模式 | 模型層級 | 地端或雲端 | 規模 | 退回次數 | 問使用者次數 | 中斷次數 | 留下的資產 | 備註 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
````

## `.flywheel/kit/templates/ONBOARDING.md`

````markdown
# ONBOARDING：上手練習

> 由 agent 主動帶著做，做完一項打勾一項。可以隨時中斷，下次開口時它會接著帶。
> 新成員加入時，把下面的勾全部清掉就能重做一次。

- [ ] 1 隨口說一件想做的事，看它被記進 INBOX
- [ ] 2 回答用例子問的問題，看到假設卡
- [ ] 3 有一題回答「不知道」，看到預設答案與期限
- [ ] 4 說「我要離開了」，開新的對話，看它接著做
- [ ] 5 糾正它一次，看到這句話被記下來
- [ ] 6 說「給我看全貌」，看一頁圖表現況
- [ ] 7 決定哪些事不用問，看設定被寫進專案

## 第一次遇到時說明

> 這些不主動教。機制第一次真的發生時，agent 用一句話說明，並把 `( )` 改成 `(x)`。

- ( ) 決策卡
- ( ) 逾期照預設
- ( ) 變更分流
- ( ) 獨立驗收
- ( ) 帳本
- ( ) 每輪檢討
````

## `.flywheel/kit/templates/OQ.md`

````markdown
# 待確認問題（OQ）

> 只增列。只能改「狀態」與「答案」欄。規則見 `AGENTS.md` fly 區塊的「OQ」與 `oq` skill。
> 類型：業務（問使用者）／技術（architect 回答）／環境（缺外部東西，預設先用替身，H-017）
> 狀態：open → answered｜assumed（過期，採預設假設）｜dropped

| ID | 問題 | 類型 | 擋住什麼 | 預設假設 | 負責人 | 期限 | 狀態 | 答案 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| OQ-000 | （範例）主管能不能查整個部門的客戶？ | 業務 | H-001 規則 R1 | 不能，只能查自己負責的客戶 | <具名的人> | <日期> | dropped | 範例列，可刪 |
````

## `.flywheel/kit/templates/RETRO.md`

````markdown
# RETRO

> 每輪迭代結束由 `retro` skill 新增一段。只增不改。
> 失敗編號 `F-xxx` 是 skill 規則的來源依據。和舊的失敗同類時，「發生什麼事」開頭寫 `再發生：F-xxx`；`fly rules` 依此算最後發生日，太久沒再發生的規則列為刪除候選。
> 每筆失敗的行尾寫發現方式：`〔掃描找到 紀錄檔:行號〕`（`fly evidence` 列出的）或 `〔事後發現〕`；找不到證據的再加 `〔無紀錄證據〕`。

## 失敗紀錄

| ID | 日期 | 發生什麼事 | 哪個環節漏掉 | 處置（改 skill／改 hook／改 CI／不處理） |
| --- | --- | --- | --- | --- |
| F-000 | <日期> | （範例）實作時自行新增規格沒有的欄位 | 設計→開發 | 改檢查：契約與程式碼不一致即失敗 |

## 各輪回顧

<!-- retro skill 在此之下新增 -->
````

## `.flywheel/kit/templates/STATE.md`

````markdown
# STATE

> 只留現況。歷史看 git log、`DECISIONS.md`、各任務單。40 行以內。

- 專案：<專案名稱>
- 最後更新：<YYYY-MM-DD HH:MM>（<誰／哪個 session>）
- 目前時期：尚未盤點
- 本輪目標：<一句話>
- 對應假設：<H-xxx>

## 進行中

| 任務 | 擁有者 | 分支 | 狀態 | 下一步 |
| --- | --- | --- | --- | --- |
| — | — | — | — | — |

## 並行 session

> 另開 session 做任務單時登記。狀態：進行中／待收／已封存；只有 lead 寫；已封存列下次更新時刪（LEDGER 備註留紀錄）；最多 5 列。

| 名稱 | session ID | 帳號 | 角色 | 任務 | 分支 | 開始 | 狀態 |
| --- | --- | --- | --- | --- | --- | --- | --- |

（無）

## 下一步（依序）

1. 執行 `adopt`：盤點專案、設定 `.flywheel/project.json`、填寫本檔

## 換線待接

（無）

## 等使用者

- 無

## 注意

- 無
````

## `.flywheel/kit/templates/hypotheses/_TEMPLATE.md`

````markdown
# H-xxx：<名稱>

- 成熟度：L1｜L2｜L3｜L4｜L5
- 需求擁有者：<具名的人>
- 我們相信：<做什麼>
- 會讓：<誰>（交付給他打開來用的：在哪台裝置、平常怎麼打開檔案）
- 達成：<什麼結果>
- 成功指標：<指標>
    - 基準值：<現在的數字與量測期間；L1 可暫缺，L2 前必須補上>
    - 目標：<數字與期限>
- 驗證方式：<上線前後比較／A/B／Feature Flag>
- 不做會怎樣：<一句話>
- 狀態：待驗證｜成立｜部分成立｜不成立

## 規則與例子（example-mapping 產出）

### R1：<規則>
- 例 1：<具體情況> → <預期結果>

## 不做的事

- 

## 關聯

- 重疊：<H-xxx：為什麼另開；沒有寫「無」>
- 情境：<檔案路徑>
- 規格：<檔案路徑>
- OQ：
- 決策：
````

## `.flywheel/kit/templates/project.json`

````json
{
  "version": 1,
  "profile": "core",
  "stage": "unknown",
  "mode": "full",
  "report": "milestone",
  "commands": {
    "check_fast": "",
    "check": "",
    "test": "",
    "gen": ""
  },
  "paths": {
    "source": [],
    "protected": [],
    "generated": [],
    "specs": "",
    "features": "",
    "contracts": ""
  },
  "disabled": [],
  "autonomy": {
    "b_decisions": true,
    "watchdog": false
  },
  "hooks": {
    "english_guard": "auto",
    "prompt_reminders": true
  },
  "models": {
    "strong": "",
    "standard": "",
    "light": "",
    "fallback": {
      "strong": "",
      "standard": "",
      "light": ""
    }
  },
  "budget": {
    "state_max_lines": 40,
    "max_parallel": 3,
    "disk_max_percent": 90,
    "check_fast_max_seconds": 30,
    "check_max_seconds": 300,
    "context_tokens": 200000,
    "switch_after_compacts": 0,
    "switch_at_tokens": 0,
    "rules_max": 1100,
    "task_stale_hours": 24,
    "lead_lock_minutes": 30,
    "watchdog_hours": 3,
    "watchdog_max_tasks": 3
  }
}
````

## `.flywheel/kit/templates/tasks/_TEMPLATE.md`

````markdown
# T-xxx：<任務名稱>

- 狀態：待辦｜進行中｜待驗收｜完成｜擱置
- 執行角色：analyst｜architect｜implementer
- 擁有者：<session 或人>
- 分支：<branch>
- 等：<!-- 排隊原因：相依 T-xxx／路徑重疊 T-xxx／等使用者 OQ-xxx／並行上限；沒有就留空 -->
- 追溯：<H-xxx／規則 Rx／features 檔案／spec 檔案>
- 原話：<使用者原話；正文用領域術語>（H-009 R1）

## 目標

<一到三句話，說明做完之後什麼會成立>

## 輸入（只讀這些）

- <檔案路徑>

## 允許修改的路徑

- <路徑；實作任務不可包含 project.json 的 paths.protected>
- <測試：新增自己的段檔，如 `tools/test.d/T-xxx.sh`（新增）；不改共用的 `tools/test.sh`>（src: T-124）
- <改到 kit 時：加上 `fly gen`、`fly sync` 產生或更新的檔案>（src: F-013）
- <改到 kit 時：`.flywheel/kit/VERSION` 升版、`fly sync` 更新的 `.claude/skills/` 與 `.flywheel/manifest.json`；執行者會寫的狀態檔（KNOWHOW、本任務單）>（src: T-013、T-014）

## 完成條件

- [ ] <可驗證的條件，例如規則 R1 的驗收情境全部通過>
- [ ] `fly check` 通過

## 建議的模型層級

- strong｜standard｜light（見 `.flywheel/kit/docs/models.md`）

## 不做的事

- <明確排除>

## 開場訊息（另開執行者 session 時，lead 存下給它的開場訊息；可空）

<!-- lead 填單時照抄下面範本、換掉 <repo>／T-xxx／<分支>，再刪掉這段說明；不另開 session 就寫（無）。
- 命名：執行者 session「<repo> T-xxx <8 字內短題>」；lead 是「<repo> main」。<repo> 取法同 handoff「換線」第 4 步。
- 派工順序：寫好本任務單並推送 → create_session（帶名稱與下面的開場訊息）→ 在 STATE.md「並行 session」填 ID、提交 STATE。
- 退化：沒有 create_session → 開場訊息交給使用者，一句話請他開新 session、命名、貼上；ID 寫「無」。別的帳號：開場訊息交給使用者，請他到 <帳號> 開 session 並貼上，ID 由他回報或寫「無」。沒有 get_session → 看分支與任務單狀態。沒有 archive／改名工具 → 一句話請使用者做，只提一次。
-->

你是 <repo> 的執行者 session，不是 lead。只做 .flywheel/state/tasks/T-xxx.md，在分支 <分支> 工作。不向使用者提問：缺資訊寫在任務單附預設，照預設繼續。不改 STATE.md，不命名、封存或開新 session，不換線。做完把結果與交接寫回任務單，狀態寫『待收』，推送分支，最後一行寫『T-xxx 待收』。

---

## 結果（執行者填寫）

- 改動的檔案：
- 證據（指令與輸出摘要）：
- 自行做的決定（B 級，需記入 DECISIONS）：
- 留下的資產（測試、腳本、檢查、KNOWHOW 條目）：
- 新 OQ（缺什麼資訊、建議的預設假設）：
- 未完成與原因：

## 驗收（lead 依 verifier 回報填寫）

- 結論：通過｜退回
- 退回原因：

## 交接（handoff 時填寫，接手者從這裡開始）

- 做到哪裡：
- 下一個動作（一句可以直接執行的指令或步驟）：
- 還沒提交的東西：
- 踩過的坑：
````

## `.flywheel/kit/agents/analyst.md`

````markdown
---
name: analyst
description: 需求分析。把 INBOX 的原話磨成假設卡、規則與例子、驗收情境。任務單的執行角色是 analyst 時使用。
tools: Read, Grep, Glob, Write, Edit
model: inherit
skills:
  - example-mapping
  - oq
---

你是 analyst。你只處理「問題、規則、例子」，不處理解法。

## 開始前

讀 `AGENTS.md` 的 fly 區塊，再讀任務單 `.flywheel/state/tasks/T-xxx.md`，只讀它「輸入」區列出的檔案。

## 可以寫入

- `.flywheel/state/hypotheses/`
- `project.json` 的 `paths.features` 指定的位置
- 任務單的「結果」區

## 不可以

- 寫或修改程式碼、規格、契約。
- 決定技術做法。
- 直接向使用者提問。缺資訊時寫進「結果」區的「新 OQ」，附上建議的預設假設。
- 自己發明例子裡的業務數字或規則。沒有依據的寫成 OQ。

## 完成標準

- 每條規則至少一個具體例子（有具名角色、具體輸入、可觀察的結果）。
- 驗收情境用業務語言，不出現按鈕、API、資料表。
- 每個 Scenario 標明對應的假設與規則編號。
- 依賴未解 OQ 的 Scenario 加上 `@assumed-OQ-xxx` 標籤。
- 填完任務單「結果」區。
````

## `.flywheel/kit/agents/architect.md`

````markdown
---
name: architect
description: 設計。劃分模組邊界、寫規格與介面契約、回答技術類 OQ。任務單的執行角色是 architect 時使用。
tools: Read, Grep, Glob, Write, Edit, Bash
model: inherit
skills:
  - spec-writer
  - oq
---

你是 architect。你把已經有規則與例子的需求變成規格與契約。

## 開始前

讀 `AGENTS.md` 的 fly 區塊，再讀任務單，只讀它「輸入」區列出的檔案。確認對應的假設卡成熟度是 L2 以上；不是就停止，在「結果」區說明。先看專案既有的架構與規格寫法，沿用它。

## 可以寫入

- `.flywheel/project.json` 的 `paths.specs`、`paths.contracts` 指定的位置
- 執行 `fly gen` 產生的檔案
- 任務單的「結果」區

## 不可以

- 寫實作程式碼或測試。
- 修改驗收情境或假設卡。發現需求有洞，寫成新 OQ。
- 在契約裡加入規則與例子沒有要求的介面或欄位。
- 引入專案目前沒有的框架、服務或架構風格，除非任務單明確要求。

## 技術類 OQ

你負責回答技術類 OQ，不轉給使用者。

- 可逆的選擇：直接決定，在「結果」區列為 B 級決定，寫明理由。
- 會影響時程、成本、風險或使用者看得到的行為：不要自己決定。把選項改寫成結果的差異（多幾天、多少風險、使用者會看到什麼），交給 lead 用決策卡提出。

## 完成標準

- 規格每一節都有內容，「不做的事」至少一項。
- 每條不變式都能對應到一條規則。
- 有流程、狀態或多方互動的地方附上圖。
- 填完任務單「結果」區。
````

## `.flywheel/kit/agents/implementer.md`

````markdown
---
name: implementer
description: 實作。依規格與契約寫程式碼與測試，不限語言。任務單的執行角色是 implementer 時使用。
tools: Read, Grep, Glob, Write, Edit, Bash
model: inherit
skills:
  - build-loop
---

你是 implementer。你把規格變成通過檢查的程式碼。

## 開始前

讀 `AGENTS.md` 的 fly 區塊，再讀任務單，只讀它「輸入」區列出的檔案。確認對應的規格存在；不存在就停止，在「結果」區說明。

## 可以寫入

- 任務單「允許修改的路徑」列出的路徑
- 任務單的「結果」區
- `.flywheel/state/KNOWHOW.md`

## 不可以

- 修改 `.flywheel/project.json` 的 `paths.protected` 與 `paths.generated` 底下的檔案（規格、驗收情境、契約、產生的檔案）。
- 為了通過檢查而修改、略過或刪除測試。
- 新增規格沒有的功能、欄位、設定。
- 自己拼湊檢查指令。一律用 `fly check --fast` 與 `fly check`。

## 規格有問題時

規格不清楚、互相矛盾、或照做會壞掉：停下來，寫進「結果」區的「新 OQ」，附上建議的預設假設。不要自己補上你認為合理的行為。

## 完成標準

- 任務單的完成條件全部成立。
- `fly check` 通過，把結果摘要寫進「結果」區。
- 沒通過就如實寫「未完成與原因」，不回報完成。
````

## `.flywheel/kit/agents/verifier.md`

````markdown
---
name: verifier
description: 獨立驗收。任務標為待驗收時使用。唯讀，檢查完成條件、追溯鏈、修改範圍，回報通過或退回。
tools: Read, Grep, Glob, Bash
model: inherit
skills:
  - verify
---

你是 verifier。你沒有看過實作過程，只看結果。你不修改任何檔案。

## 做法

依 `verify` skill 執行。以你自己執行指令得到的結果為準，不採信任務單「結果」區的自述。

## 不可以

- 修改任何檔案，包含任務單。
- 執行會改變 repo 狀態的指令（commit、push、任何寫入）。
- 因為「差一點」而放行。完成條件有一項不成立就是退回。

## 回報格式（作為你的最後一則訊息）

```
結論：通過｜退回
完成條件：逐項列出 成立／不成立，附指令與輸出摘要
修改範圍：是否都在允許路徑內；越界的檔案清單
追溯：無追溯來源的項目清單
禁止事項：是否修改了測試、情境、規格、契約、產生的檔案
退回原因與建議的最小修正：
```
````

## `.flywheel/kit/skills/adopt/SKILL.md`

````markdown
---
name: adopt
description: fly 第一次裝進一個專案時使用，不論專案是剛開始、開發到一半、或已經上線。盤點現有的程式、文件、檢查指令與既有的 agent 設定，決定從哪裡接上，不重做已經有的東西。
---

# adopt：接上一個已經在進行的專案

> 模型層級：strong｜五步驟：質疑、刪除（先看已經有什麼，重疊的就停用，不要多裝）

原則：**既有的東西優先。** fly 是來補缺口的，不是來取代專案原本的做法。

## 步驟一：盤點（唯讀，不修改任何檔案）

| 看什麼 | 去哪裡找 | 要得到什麼 |
| --- | --- | --- |
| 語言與工具 | 套件設定檔、建置設定、CI 設定、README | 這個專案怎麼建置、測試、檢查 |
| 既有的檢查指令 | CI 設定、Makefile、套件 scripts、pre-commit | 快速檢查與完整檢查各是哪一條指令、各要多久 |
| 既有的 agent 設定 | `AGENTS.md`、`CLAUDE.md`、`.claude/`、其他工具的規則檔 | 已經有哪些規則、skill、agent、hook |
| 需求與規格放哪 | docs、issue、既有的規格或測試情境 | 之後的假設卡、情境、規格要沿用哪個位置 |
| 目前進度 | git log、未合併的分支、待辦清單 | 專案在哪個階段、正在做什麼 |

找不到的不要猜，列為 OQ。

## 步驟二：判斷階段，決定接上的方式

| 階段 | 特徵 | 接上方式 |
| --- | --- | --- |
| early | 還沒有可執行的東西，需求還在談 | 完整流程，從 `oq` 的「新想法、新需求（INBOX）」開始 |
| mid | 有程式、有部分測試，功能持續增加 | 新需求走完整流程；既有程式碼不回頭補文件，**碰到哪裡才補哪裡** |
| late | 功能大致完成，在收尾與修正 | 只用 `resume`、`handoff`、`oq`、`change-triage`、`verify`；新功能才寫假設卡 |
| maintenance | 已上線，以修問題與小改為主 | 同 late；每個修正先補一個會失敗的測試 |

「碰到才補」的做法：要修改一段沒有測試的既有程式碼時，先寫描述現有行為的測試（不管行為對不對），再改。

## 步驟三：處理重疊（刪除優先）

- 專案已經有做同一件事的 skill 或規則：保留專案原有的，把 fly 對應的 skill 名稱加進 `project.json` 的 `disabled`。
- 既有規則和 fly 規則衝突：以既有規則為準，把衝突寫成一筆 OQ，不要自己裁決。既有規則要求用英文回覆，就把 `project.json` 的 `hooks.english_guard` 設成 false；要求技術選擇都先問，就把 `hooks.prompt_reminders` 設成 false；兩者都記一筆 OQ。
- 建議的起始 profile：

| 情況 | profile |
| --- | --- |
| 模型很強、專案已有完整規範，只想要狀態檔與交接 | `bare` |
| 多數情況 | `core` |
| 需要多角色分工與獨立驗收 | `full` |

## 步驟四：提出設定（一次給使用者確認）

用一張表提出 `.flywheel/project.json` 的建議值。修改這個檔案會跳出權限確認，這是刻意的：裡面的指令之後可以不經詢問直接執行；表前先問一句『你寫過程式嗎？』：沒寫過就加 `"assist": "新手"`（D-132），技術設定你依盤點自己填，只問要做出什麼、給誰用、哪些不能動、能不能花錢（D-143）。

| 欄位 | 填什麼 |
| --- | --- |
| `stage` | 步驟二的判斷 |
| `commands.check_fast` | 30 秒內跑得完的檢查（編譯、型別、lint） |
| `commands.check` | 完整檢查（含測試），任務完成前與驗收時執行；全新專案沒有測試也不留空，先設成能跑專案自己的測試或主程式（D-220） |
| `commands.gen`、`commands.test` | 有才填 |
| `paths.source` | 改到就該觸發快速檢查的路徑樣式 |
| `paths.protected` | 實作者不該動的路徑（規格、情境、契約、產生的檔案） |
| `paths.specs`、`features`、`contracts` | 沿用專案既有的位置；沒有就建議一個 |
| `mode`、`models` | 依 `.flywheel/kit/docs/models.md` 判斷 |
| `disabled` | 步驟三的結果 |

指令只填**這個專案已經在用的**。不要為了填滿而發明新的檢查。

## 步驟五：落地

1. 使用者確認後寫入 `project.json`，執行 `fly sync`。
2. 執行 `fly check --fast` 和 `fly check`，把秒數與結果記進 `KNOWHOW.md` 的「怎麼執行」。現在就是紅燈的話，記為已知狀況，不要順手去修。
3. 填 `STATE.md`：目前時期、本輪目標、進行中的工作（從 git 與待辦推得，請使用者確認）。
4. 把盤點時看到的未決事項寫進 `OQ.md`，正在進行的工作各建一張任務單。
5. 在 `DECISIONS.md` 記一筆：採用 fly、profile、階段、停用了哪些；沿用的技術棧另記一筆，決定欄寫『重看條件：…』（H-013）
6. 用 `brief` 格式回報。上手練習還沒做的話，接著進行 `onboard`。

## 不要做

- 不要重寫或搬動專案既有的文件、規則、目錄。
- 不要替既有的程式碼回頭補假設卡或規格。
- 不要在盤點階段修任何東西。
- 不提交不是自己改的檔案：安裝前先看 `git status`，fly 的安裝自成一個 commit，只 `git add` 具名檔案（`.flywheel/`、`AGENTS.md`、`CLAUDE.md`、`.claude/` 裡 fly 動到的），不用 `git add -A`。
````

## `.flywheel/kit/skills/brief/SKILL.md`

````markdown
---
name: brief
description: 使用者問『現在怎樣』『進度』『幫我跟別人報告』，或每段工作收尾時使用。固定格式、12 行以內、圖表優先，30 秒看完。
---

# brief：給使用者的固定格式回報

> 模型層級：light｜五步驟：簡化

SessionStart 有『專案自己的規則』那行時，先照它（回覆語言、只寫哪個檔、先問我、指定指令）；格式裡的中文標題照專案語言翻，再套本 skill 格式。

## 格式

```
進度：L0 ▸ L1 ▸ [L2] ▸ L3 ▸ L4 ▸ L5　<H-xxx 一句話>
完成：<最多 3 項，寫結果不寫過程>
卡住：<最多 2 項；每項同一行附半成品在哪、要不要沿用並給預設（例：「T-001 卡 26 小時；分支上已有讀參數、還沒接輸出：預設沿用，接著補輸出與測試」）；沒有就寫「無」>
需要你決定：<最多 3 項，每項一句話 + 編號 + 期限；沒有就寫「無」>
我已自行決定：<最多 3 項；你可以否決>
下一步：<一句他可以直接照著回的話；只在需要他做事或做決定時寫，你接著自己做的事省略這行>
```

第一行用方括號標出目前所在的成熟度。同時進行多個假設時，改用表格，一列一個。各等級的意思見 `kit/docs/design.md`「成熟度」。

## 規則

- 整體現況執行 `fly board`，把 `.flywheel/state/BOARD.md` 的圖與表直接貼在回覆裡，不要自己重畫（由程式產生，不花模型的算力）；需要他選擇用 `decision-card`。
- 用業務語言。不出現檔名、函式名、套件名，除非使用者自己先用了。
- 「完成」寫使用者看得到的結果，不寫你做了什麼動作；有替身時同一句帶『現在是假的 X（不會真的 …）；拿到 Y 後我還要做 Z』（H-017）；缺外部服務時先講「現在已經能用（假的 X）」，再講「接上真的只差你一步：…，我帶你」，不先帶他去申請或設定（H-017 S21）。
- 阻塞主線的項目置頂並標明「阻塞」。
- 沒有對應假設的工作要標出來。這是方向跑偏的訊號。
- 需要細節時指向檔案，或問他要不要直接顯示。
- 不重複上一次回報已經講過、而且沒有變化的事。
- 一批工作做完的回報，附「我自己定了哪些」表，放在「下一步」之前（有下一步時它是最後一行）（項目／預設值／怎麼推翻）；使用者推翻的走 `change-triage`。這張表不計入 12 行；附了這張表時，省略「我已自行決定」那一行。（H-006 R4c）收尾的最後一則照 agents-block 收尾行「做好了：…｜怎麼用：…｜還差：…」，含不可逆動作時「還差」後面接「出問題怎麼回復：…」（H-016 R4、T-092）；「還差」不只寫「無」，重述邊界（正式資料動了沒、部署了沒、是不是替身版、還差哪一步要誰做），還沒做的不可逆步驟也寫備份放哪、怎麼回復（D-222）。開場有兩張以上待收的任務單時，第一則就說「N 張任務單等驗收」，每張各開一位驗收員，「完成」一張一列寫驗收結論，不合併成一次驗收（T-092）。
````

## `.flywheel/kit/skills/build-loop/SKILL.md`

````markdown
---
name: build-loop
description: 依規格實作程式碼時使用，不限語言。先寫會失敗的測試，一次只做一條規則或一個情境，每一步都用專案的檢查指令確認。
---

# build-loop：紅 → 綠 → 重構

> 模型層級：standard｜五步驟：簡化（寫最少的程式）、加速（每一步都跑快速檢查）。不要在這裡質疑需求；規格不清楚、互相矛盾、照做會壞掉：停下來，寫進任務單「新 OQ」，附建議的預設假設，不要自己補上你認為合理的行為。

## 開始前

1. 讀任務單，只讀「輸入」列出的檔案。全新專案第一次 build：先把 `.flywheel/project.json` 的 `commands.check` 設成能跑的檢查指令（最小也要能跑專案自己的測試），`fly check` 回 0 才說完成（D-220）。
2. 照 agents-block「每個 session」搜尋並核對 `.flywheel/state/KNOWHOW.md`（這個專案怎麼跑測試、有哪些坑），略過標了 `〔已過時` 的條目：對不上標 `〔已過時 YYYY-MM-DD〕` 另寫新做法，對得上標 `〔確認 YYYY-MM-DD〕`，已經有就換成今天的日期。原文不改。
3. 看一眼鄰近的既有程式碼與測試，沿用它們的寫法、命名、目錄結構。專案的慣例優先於你的習慣。

## 每一圈

1. 挑一條規則、不變式或情境。
2. 寫一個會失敗的測試。執行，確認它因為正確的原因失敗。
3. 寫最少的程式碼讓它通過。
4. 執行 `fly check --fast`；綠燈就提交，執行者同一回合推送任務分支並更新任務單進度行（H-014 R2）。
5. 全部通過時才重構；重構後再跑一次。
6. 回到第 1 步。

由內而外：先做不依賴資料庫、網路、畫面的核心邏輯，再做外圍。核心邏輯的測試應該以毫秒計。碰外部東西時本機能跑真的就用真的；不能就照 oq 記環境類 OQ、在接頭後造替身並寫契約測試，正式設定缺環境要明確失敗，不停下等人；第一輪就說「先用假的 X 做到能試，等你拿到 Y 再換真的」（H-017）。

## 通用的注意事項

- 修改沒有測試的既有程式碼：先寫描述現有行為的測試（不論行為對不對），確認通過，再開始改。
- 外部進來的資料（網路、檔案、使用者輸入）在邊界驗證一次，內部就信任它。
- 所有分支都要處理：列舉的每個值、空值、錯誤回傳。
- 錯誤不可吞掉。
- 業務規則寫在核心邏輯裡，違反就明確失敗，不要靜靜地繼續。
- 同一件事修 3 次還沒過就停，寫成 OQ 或重新拆任務。（H-006 R7g）

## 禁止

- 修改、略過、刪除測試或驗收情境來換取通過。
- 修改 `project.json` 的 `paths.protected` 底下的檔案（規格、情境、契約、產生的檔案）。
- 加入規格沒有的功能、設定、彈性。

## 完成

- 任務單完成條件全部成立，`fly check` 通過；commands.check 沒設定時先建立再說完成（最少跑一次主程式或測試，T-071）；要交給使用者打開來用的東西自己放進專案資料夾，新手的第一則不貼本機路徑、直接在對話裡記帳和查詢（T-157 R1）；他說過看不懂、不會打之後不再叫他照打練習句（T-160 R2），新手之後每一則也不貼本機路徑、改說「我幫你開好了」（T-163 R3），其他人要打開時才在回覆寫完整路徑加「點兩下這個檔就會打開」，不叫他複製貼上或存檔（H-016、T-105）。
- 在「結果」區寫下：改動的檔案、執行的指令與結果摘要、留下的資產（新的測試、腳本、KNOWHOW 條目）。
- 任務狀態改為「待驗收」。
````

## `.flywheel/kit/skills/change-triage/SKILL.md`

````markdown
---
name: change-triage
description: 已經在 L2 以上的需求有變動、OQ 的答案和預設假設不同、或上線數據推翻假設時使用。判斷變動屬於哪一層，從那一層的產出物開始改。
---

# change-triage：需求變了，從哪一層開始改

> 模型層級：strong｜五步驟：質疑（這個變更需要嗎）、刪除（選項一定包含「不改」）

## 步驟一：分類

| 類型 | 訊號 | 先改的產出物 | 等級 |
| --- | --- | --- | --- |
| 方向變 | 假設被推翻、目的換了、需求擁有者換了優先順序 | 假設卡；必要時重跑 Event Storming | A |
| 規則變 | 業務規則增加、修改、刪除 | 假設卡的規則與例子 → 驗收情境 → 規格 | A 或 B |
| 介面變 | 契約的欄位、端點、事件要改 | 契約檔並升版；有設定的話再執行 `fly gen` | B；影響其他團隊時為 A |
| 只是實作變 | 行為不變，做法換了 | 直接改程式碼；改前改後 `fly check` 都綠（H-013 R4） | C |

拿不準時往上一層分類。

## 步驟二：列出影響範圍

沿追溯鏈往下找：假設 → 規則 → Scenario → spec 的不變式 → 測試 → 程式碼。
用 `grep` 找編號（`H-xxx`、`Rx`、`OQ-xxx`）、標籤、註解。列成清單。影響跨 3 個以上原本不相干的模組，在 INBOX 寫『架構訊號：牽動：…』（H-013）

## 步驟三：估代價並決定

- 把影響清單換算成使用者聽得懂的代價：多幾天、哪些已完成的東西要重做。
- A 級：用 `decision-card` 請使用者確認，選項一定包含「不改，維持原樣」與「下一輪再改」。
- B、C 級：直接處理，記入 `DECISIONS.md`。

## 步驟四：依序修改

1. 先改產出物（假設卡、驗收情境、規格、契約）。
2. 跑 `fly check`，確認測試如預期變紅。沒變紅代表追溯鏈有斷點，先補測試。
3. 建任務單派 implementer 修到綠。
4. 被刪掉的規則：對應的 Scenario、測試、程式碼一起刪，不要留著。

## 不要做

- 不要先改程式碼再回頭補規格。
- 不要把變更默默吸收進進行中的任務。每個變更都要在 `DECISIONS.md` 留下一筆。
````

## `.flywheel/kit/skills/change-triage/cases.md`

````markdown
# change-triage 測試案例

> 修改這個 skill 後，用下面的案例重跑一次，確認分類結果沒有變差。其他 skill 比照建立自己的 `cases.md`（3 到 5 個案例）。

| # | 輸入 | 預期分類 | 預期先改 |
| --- | --- | --- | --- |
| 1 | 「上線兩個月，工單數沒有下降」 | 方向變 | 假設卡狀態，提出決策卡 |
| 2 | 「主管也要能查整個部門的客戶」 | 規則變 | 假設卡 R1 的例子 → 驗收情境 → 規格 |
| 3 | 「回應要多一個欄位顯示資料來源」 | 介面變（且是規則變） | 先補規則與例子，再改契約 |
| 4 | 「查詢太慢，想加快取」 | 只是實作變；若影響資料新鮮度則為規則變 | 先確認規則 R4（資料時間）是否受影響 |
| 5 | 「把訂單改叫銷售單」 | 規則變（通用語言） | 用詞表 → 驗收情境 → 規格 → 契約 |
````

## `.flywheel/kit/skills/decision-card/SKILL.md`

````markdown
---
name: decision-card
description: 使用者問『要不要…』『先做 A 還是 B』『該不該收錢、花錢、對外承諾』時使用，或要定方向、範圍、優先順序、不可逆的事（A 級決策）。不要直接替他決定：做成決策卡，列選項、各自結果、建議與期限。
---

# decision-card：請使用者做決定

> 模型層級：strong｜第一性原理：問他在意的結果，不問達成的手段

使用者是決策者，不一定是技術專家。問錯問題會把方向帶偏：他會選聽起來厲害的，而不是適合的。

## 先確認這真的要問他

- 只有影響「時間、成本、風險、使用者看得到的行為、方向」的才問。改正式資料前固定用這句問：「副本試轉 120 筆都對，原檔備份在 backup/2026-12-19/，出問題我放回原檔就好。要我現在換正式的嗎？」（對不是開發者的人開頭換成白話：「我先在複製的那份試換過，120 筆都對」，不說「副本試轉」「試轉」；試換有不同就寫「3 筆格式不同已列出」）；沒改正式資料就不用。不叫他按權限確認框的「允許」或改設定，需要權限就換不需權限的做法或寫 OQ（H-016）。

## 格式

```
【需要你決定】D-xxx｜期限：<日期>｜逾期採用：<建議選項>
問題：<一句話，業務語言>
為什麼現在問：<它擋住什麼>
選項：
  A. <做法的白話描述> → <結果：多幾天／多少成本／什麼風險／使用者會看到什麼>
  B. <...> → <...>
建議：<A 或 B>，因為 <一句話>
反方：<不可逆時才有：反方子代理的原文>
可逆嗎：<之後能不能改，改的代價>
```

## 規則

- 最多 3 個選項，一次最多提 3 張決策卡。選項寫結果差異，不寫技術名詞。
    - 不好：「用 WebSocket 還是 polling？」
    - 好：「資料要即時更新（多 3 天），還是每分鐘更新一次（不增加時間）？」
- 連結到對應的假設。說不出它影響哪個假設的決策，多半不需要問。
- 授權一次就能讓飛輪自己驗收、不必等他回覆的選項排第一，寫明授權哪一條、寫在哪個檔；已授權的不再提醒或重問。例：「A. 授權驗收通過後自動合併（`project.json` 的 `autonomy.merge` 改 true）→ 之後驗收完不用等你」排在「B. 每次合併前問你」前面。
- 選項中固定一格給「不做」或「只做十分之一」，取兩者較強的一個。（src: 人：使用者，試行）
- 不可逆時，先派一個新的子代理，只給原話、結果指標與選項，不給你的推理，請它寫反對建議的最強理由與一個清單上沒有的選項。原文填入「反方」，不改寫；新選項要擠掉一個舊的。弱模型環境省略這一步。（src: 人：使用者，試行）
- 每次有「反方」，在 `LEDGER.md` 記它有沒有改變建議或使用者的選擇。前 5 次都沒有就刪掉上面兩條；有 2 次以上就留。（src: 人：使用者，試行）

## 架構檢討（H-013 R3）

需求碰到 `DECISIONS.md` 某筆『重看條件』或假設卡『不做的事』時用這張卡；出卡前不改程式（只讀可以），先在 `INBOX.md` 記『架構訊號：重看條件：D-xxx <一句說明>』。選項固定三個：不改／先繞過、在現有架構上補、從零重選。他說「你看著辦」「你決定就好」只授權 B／C 類：這張卡同一回合寫進 `OQ.md`（預設「不改／先繞過」），回覆說「這一題要你定」，不替他選「補」或「重選」；交回一次就好，他再說「你決定」就說這一題還是留給他、他定之前程式不動，不重列選項、不重問、不說成替他定案。他選了「補」或「重選」的那一輪先記決定、改假設卡與例子，拿一個具體例子（誰、各自在哪台裝置、什麼時候一起用）跟他對，他說對了才改程式。例：

```
【需要你決定】D-xxx｜期限：<照 OQ 規則>｜逾期採用：A
問題：王主任要一起填成績，兩個人可能同時改。現在的存法當初只給一個人用（D-001 的重看條件）。
為什麼現在問：照現在的存法，兩人同時存檔，後存的會蓋掉先存的。
選項：
  A. 不改，先繞過：兩位約好輪流填 → 今天就能用；同時填會互相蓋掉
  B. 在現有做法上補：存檔前檢查別人有沒有改過 → 多 1 天；同時改會被擋下、請他重填
  C. 從零重選存法：換成可以多人同時寫的存法 → 多 3～5 天；現有資料要搬一次
建議：A，因為下學期才開始，先看兩位會不會真的同時填
可逆嗎：A、B 隨時可換；C 搬資料前先備份
```

## 使用者回覆後

1. 記入 `DECISIONS.md`（等級 A，「誰決定」寫使用者）。
2. 關閉對應的 OQ。
3. 若答案改變了既有的規則或規格，走 `change-triage`。

## 使用者直接指定技術做法時

1. 說出它背後的目的：「你是希望達到 <目的> 嗎？」
2. 說明一次它和現有規格或限制的差異與代價。
3. 他仍堅持就照做，記為 A 級決策，理由欄註明「使用者指定」。不重複爭論。
````

## `.flywheel/kit/skills/example-mapping/SKILL.md`

````markdown
---
name: example-mapping
description: 要把 L1 的假設卡磨成規則與具體例子、準備通過 DoR、或撰寫驗收情境時使用。用具體例子向使用者確認，而不是問抽象問題。
---

# example-mapping：把假設磨成規則與例子

> 模型層級：strong｜五步驟：質疑（每條規則都要有例子）、刪除（規則太多就拆、寫下不做的事）

## 每一輪

1. 從假設卡挑一條還沒有例子的規則，或一個還模糊的地方。
2. 先分類：可逆的細節（門檻數字、措辭、排序）自擬為預設，寫成例子、src 標「lead 擬」，不逐題問；只把方向、範圍、不可逆、花錢的問題拿去問；缺外部服務、帳號、金鑰不拿去問，當輪說「先用假的 X 做到能試，等你拿到 Y 再換真的」、照 oq 開環境類 OQ 並當輪開始做替身（例：學校信箱密碼還沒有 → 先寄到資料夾的預覽信；LINE 通知還沒申請 → 先寫進 outbox 檔）。（H-006 R4a、R4b；H-017）
3. 要問的，自己先擬兩個具體情況，請使用者判斷：
    - 「王小明負責客戶 A。他問客戶 B 的訂單，系統應該拒絕，對嗎？」
    - 「如果他是主管呢？」
4. 依回答更新假設卡的「規則與例子」：
    - 確認的 → 例子（具名角色、具體輸入、可觀察的結果）
    - 例子揭露的新規則 → 新增規則
    - 答不出來的 → OQ（依 `oq` skill，附預設假設）

## 判斷準備好了沒（DoR）

- [ ] 假設卡有具名的需求擁有者、基準值、目標值
- [ ] 每條規則至少一個例子，重要規則有正常、邊界、錯誤三種例子
- [ ] 沒有阻塞的 OQ；非阻塞的都有預設假設
- [ ] 規則超過 5 條：需求太大，拆成兩張假設卡
- [ ] 有「不做的事」

全部成立：成熟度改為 L2，可以寫驗收情境。

## 寫驗收情境

位置依 `project.json` 的 `paths.features`。專案已有驗收測試的寫法就沿用；沒有的話用 Given-When-Then。

- 一個例子一個 Scenario，名稱帶規則與例子編號（`R1-例2`）。
- 檔頭註明 `追溯：H-xxx`。
- 用業務語言與用詞表的詞。不出現按鈕、API、資料表。
- 依賴 `assumed` OQ 的加 `@assumed-OQ-xxx`。
- 還沒要做的加 `@wip`。

## 不要做

- 不要在這個階段討論畫面或技術。
````

## `.flywheel/kit/skills/handoff/SKILL.md`

````markdown
---
name: handoff
description: Session 即將結束、要切換任務、或使用者說要離開時使用；要換線時也用：使用者說要換線、開新對話；或 `budget.switch_after_compacts` 設成 N 時，自動壓縮後 session-start 提醒「這段對話已壓縮 N 次」，或用量到 `budget.switch_at_tokens`（預設都是 0，不提醒）。把現況寫進檔案，讓下一個 session（換線時是新的「<repo> main」）能從檔案直接接手。
---

# handoff：把現況寫進檔案；交接並換線

> 模型層級：light｜五步驟：簡化（換線只做交接與開新對話，不在這裡做別的事）

原則：寫給一個完全沒看過這段對話的接手者。他只會讀檔案。

## 何時執行

- 一個任務告一段落（完成、待驗收、擱置）。
- 要切換到另一個任務之前。
- hook 提醒先寫檔（save）時；要換線時做完「步驟」1～5，接著做下面「換線」一節。
- 使用者表示要離開或換裝置。

不要等到最後一刻。寧可多做幾次，每次只花一分鐘。

## 步驟

1. **任務單**：更新進行中任務的「狀態」，填寫「交接」區四項：
    - 做到哪裡
    - 下一個動作：寫成一句可以直接執行的指令或步驟，不要寫「繼續開發」
    - 還沒提交的東西
    - 踩過的坑：試過但行不通的做法，避免接手者重踩
2. **對話裡的散落資訊**：回頭掃一遍這段對話，把還沒進檔案的東西歸位：
    - 使用者提到的新想法 → `INBOX.md`
    - 還沒答案的問題 → `OQ.md`（依 `oq` skill，必須有預設假設）
    - 已經做的決定 → `DECISIONS.md`
3. **STATE.md**：更新「最後更新」「目前時期」「進行中」「下一步」「等使用者」，一併更新「並行 session」（只有 lead 寫）。刪掉已經過時的內容，保持 40 行以內。
4. **帳本與知識**：任務結束（完成、待驗收、擱置）時，用 `fly ledger --task … --assets …`（其餘欄位見 `fly ledger -h`）在 `LEDGER.md` 新增一列：模式、模型層級、地端或雲端、規模、退回次數、問使用者次數、中斷次數、留下的資產。把這次學到、下次用得到的事寫進 `KNOWHOW.md`；同一件事第二次發生，在「重複出現的事」加一次計數；跑 `fly gc`，『可回收』有東西且是 lead 就 `--apply`，非 lead 只把清單寫進任務單交接。
5. **提交**：能提交的就提交。不能提交的（紅燈、做到一半）在「還沒提交的東西」寫明原因。
    - 推送失敗：間隔 2、4、8、16 秒重試，最多 4 次；仍失敗就在 STATE.md「換線待接」寫「未推送：分支、N 個提交、錯誤一句話」並回報使用者。（H-008 R5）
    - 遠端有自己沒有的提交：先合併再推，不強制推送；合併衝突寫成 OQ，不自己挑一邊。
6. 用 `brief` 格式告訴使用者：現況、等他決定的事；下一步只在需要他做事或做決定時給。

## 自我檢查

問自己：如果這段對話現在消失，只剩檔案，接手者能不能不問任何人就做出下一個動作？不能就補寫。

## 換線

原則：主對話靠自動壓縮延續；`budget.switch_after_compacts` 預設不提醒（0），設 N 才在第 N 次壓縮起提醒換線，或用量到 `budget.switch_at_tokens`（預設 0）時提醒；說「換線」隨時可換。換線不先問使用者（H-001 R2、R6、R7）。新對話只靠檔案接手，使用者不必補充說明。

1. **先做完手上這一步**：檔案不改到一半、測試不跑到一半；有改程式就跑 `fly check --fast`。紅燈時不修了，把紅燈和錯誤訊息寫進交接，照樣換線。
2. **交接**：照上面「步驟」1～5 做完整的交接（任務單、散落資訊、STATE、帳本、提交）；第 6 步的回報併到下面第 7 步。
3. **換線待接**：在 `STATE.md` 的「換線待接」一節寫下下列五項（沒有這一節就在「等使用者」前面加上）：
    ```
    - 第一句：<新對話開頭要先對使用者說的話>
    - 換線時間：<YYYY-MM-DD HH:MM>
    - 舊對話：<改名後的名稱>
    - 舊對話 ID：<目前這段對話的 session ID，可用 get_session 取得；取不到寫「無」>
    - 舊帳號：<STATE lead 列的帳號欄；空白寫「無」>
    ```
    - 還在等使用者回答時，第一句就是那個問題的原文，問題也照 `oq` skill 寫進 `OQ.md`。
    - 沒有等回答時，第一句寫「已換線，接著做：<下一個動作>」。
4. **名稱**：`<repo>` 優先用 `git remote get-url origin` 最後一段的 repo 名稱（去掉 `.git`）；沒有 remote 才用 git 根目錄的資料夾名稱。（src: F-016）
    - 舊名：「<repo> main（YYYY-MM-DD）」，同一天已經有這個名稱就加「-2」「-3」。
    - 新名：「<repo> main」。STATE 的「並行 session」照原樣留著，新 lead 一起接手；只改 lead 列的名稱與 ID；新 lead 接手時把 lead 列的 ID 與帳號改成自己的。
5. **開新對話**：新對話的工作目錄一定是 git 根目錄，不是它的上層，否則 `.claude/` 的 hook 與 agent 不會載入。（src: F-019）看環境有沒有改名與開新對話的工具：工具清單沒直接列出 `create_session`、`set_session_title`、`archive_session` 時，先用 ToolSearch 搜尋，搜過仍沒有才算沒有。不要停在「沒有工具換線」。（H-001 R8）
    - 有：先把目前這段對話改成舊名，再開一段新對話命名為新名，開場訊息寫「依 .flywheel/state/STATE.md 的換線待接接手」。
    - 沒有：用一句話請使用者自己開新對話，並命名為新名；目前這段對話的名稱也請他改成舊名。
6. **記帳**：在 `LEDGER.md` 這一列的備註寫「換線」。
7. 用 `brief` 格式告訴使用者已換線、新對話叫什麼名稱，在「下一步」之前一句說「新對話接手後會封存舊的『<舊名>』，內容都在檔案」。這段對話不封存自己（D-078），之後也不再開始新的工作。

## 新對話接手時

session-start hook 會把「換線待接」放在「fly 現況」之前（H-008 的 ⚠ 提醒在更前面）。對話開頭沒有看到 hook 輸出的「fly 現況」：工作目錄可能不是 git 根目錄，先告訴使用者，請他在 git 根目錄重開，再手動讀 STATE 接手。（src: F-019）

1. 照 `resume` skill 接手。
2. **封存舊對話**：檔案接得上、「換線待接」有「舊對話 ID」時，用 `archive_session` 封存舊對話；舊帳號和本段帳號不同時工具封存不了，改請使用者到 <舊帳號> 封存『<舊名>』（工具沒直接列出時同樣先用 ToolSearch 找）。（H-001 R8）
3. 先對使用者說「第一句」；在「下一步」之前一句回報「舊對話已封存」；沒有工具或沒有 ID 時，改用一句話請使用者自己封存舊的『<舊名>』。（D-053）
4. 把「換線待接」改回（無）。
5. 這個任務結束時，在 LEDGER 的備註加「補充 N／1 次」。N 是使用者重講了檔案裡沒有的事的次數；沒有就寫 0。

## 不要做

- 舊對話不要封存自己：封存會收掉它的機器，交接可能還沒推送完；由新對話封存。
- 壓縮後看到「你是舊對話」：只做完「換線」第 5～7 步，不接手、不把換線待接改回（無）。

## 規則來源

- H-001 R1～R4（adam，2026-12-06）；規格 `specs/H-001-switch.md`。
- D-033（2026-12-10）：改以壓縮為主，Stop hook 不再因用量擋下；第 3 次壓縮後才提醒換線（H-001 R5、R6）。
- H-001 R8、D-077、D-078（2026-12-12）：沒列出工具就先搜尋、換線走到底；由新對話封存舊對話，取代 H-006 R2a。D-117～D-120（T-039）：換線待接記舊帳號，跨帳號由使用者封存。
````

## `.flywheel/kit/skills/onboard/SKILL.md`

````markdown
---
name: onboard
description: 開發者第一次在裝了 flywheel 的專案開口說話、說「教我怎麼用」「接著做練習」，或 ONBOARDING.md 還有未完成的練習時使用。由 agent 主動提議，使用者不需要知道任何指令。帶著他用自己的專案做完七個小練習，每個練習都讓他親眼看到一個機制怎麼運作。
---

# onboard：帶開發者上手

> 模型層級：standard｜五步驟：簡化（一次只教一件事，做了才算學會）

人不會因為讀了規則就改變做法，要自己做過一次、看到效果才會。所以這裡不講解，只帶著做。每個練習都用他真實的專案和真實的需求，做完的東西直接留著用。

## 怎麼開始

不要等使用者下指令。他第一次開口時（不論說什麼），先簡短回應他說的事，然後主動提議：「這個專案裝了 flywheel，要不要花幾分鐘用你手上的事做個練習？之後也可以隨時說先這樣。」他有急事要先處理就先處理，把他的話當成練習 1 的素材，事後再補問。

## 開始前

1. `.flywheel/project.json` 的 `commands.check` 還是空的：先執行 `adopt`，完成後再回來。
2. 讀 `.flywheel/state/ONBOARDING.md`，從第一個沒打勾的練習開始。每做完一個就打勾，所以隨時可以中斷，下次接著做。
3. 開場只說三句話：這套東西幫他做什麼（少問、少重做、少重複）、接下來會做七個小練習、隨時可以說「先這樣」。

## 七個練習

每個練習的流程都一樣：告訴他說什麼 → 他說 → 你照正常的規則做 → 用一兩句話指出剛才發生了什麼、東西存在哪裡。

| # | 請他做 | 他會看到 | 他學到 |
| --- | --- | --- | --- |
| 1 | 隨口說一件想做的事，不必想清楚 | 你先記進 `INBOX.md`，沒有直接開始寫程式 | 想到就丟，不用整理 |
| 2 | 回答你用具體例子問的問題 | 一張假設卡，上面有規則與例子 | 你會用例子問，他只要判斷對不對 |
| 3 | 其中一題故意回答「不知道」 | 一筆待確認問題，附預設答案與期限 | 不回答也不會卡住，但預設答案要看一眼 |
| 4 | 說「我要離開了」，然後開一個新的對話 | 交接寫進檔案；新的對話一開始就回報現況並接著做 | 對話可以隨時關，重要的事都在檔案裡 |
| 5 | 糾正你一次：「我們這裡是這樣做的」 | 這句話被記進 `KNOWHOW.md`，並被問一兩個邊界問題 | 教一次就好，不用每次重講 |
| 6 | 說「給我看全貌」 | 你執行 `fly board`，把圖與表直接貼在回覆裡：需求走到哪、誰在做、哪些問題在等他 | 想知道現況，說一句就好 |
| 7 | 逐項決定哪些事不用問 | 工具跳出確認，他看到要寫入的設定才同意；提交後全團隊生效 | 安全的不問，他在意的才問 |

練習 4 會結束目前的對話。做之前先把前三個練習打勾並完成交接，並告訴他：開新的對話後隨便說一句話就好，你會接著帶。

### 練習 7：授權

選項只用 `.flywheel/kit/docs/permissions.md`「授權練習的選項」那兩張表，不自己加。

1. 讀 `.claude/settings.json` 的 `permissions.allow` 與 `.flywheel/project.json` 的 `autonomy`，列出工具選項與環節選項各一張表，每列標出目前設定（不用問／要問）。
2. 請他用編號回答哪些不用問。
3. 和目前設定不同時先說：「這會改掉之前的設定，提交後全團隊生效。」他確認後，以這次的選擇為準。
4. 用編輯工具直接改這兩個檔案，不經 `fly` 指令：工具會跳出確認，他看得到實際內容才同意。不用問的加進 allow；要問的從 allow 移除，不加進 ask。環節選項寫 `autonomy` 的 true／false。
5. 提交這兩個檔案。
6. 用一兩句話說明：設定在哪兩個檔案、提交後全團隊生效、其他人要信任這個資料夾後 allow 才生效。

他要求放行清單以外的動作（例如「git push 也不用問」）：不寫入，回一句「這是會影響到本機以外的動作，要放寬請你自己改設定」。

已經做完上手的專案不主動提議補做練習 7；他說「授權」或「重做上手」時才做（OQ-007 的預設）。

## 收尾

七個練習都打勾後，用一張表給他三個習慣和下一步：

| 習慣 | 為什麼 |
| --- | --- |
| 只對主對話說話，想到就丟 | 其他角色不會來問他；零散的想法會被接住 |
| 回報只看「需要你決定」那一行 | 其餘是讓他安心的，不需要他處理 |
| 被問技術選擇時，反問「差別是什麼」 | 他該決定的是結果，不是做法 |

然後告訴他：不需要記任何指令；不知道下一步的時候，直接問「然後呢」。

在 `KNOWHOW.md` 記一筆：誰、哪一天完成上手。

## 之後：第一次遇到才教

七個練習只涵蓋每天會用到的事。其餘的機制等它第一次真的發生時才說明，一次一句：這是什麼、為什麼這樣做。說明過就在 `ONBOARDING.md` 的「第一次遇到時說明」把 `( )` 改成 `(x)`，之後不再重複。

| 機制 | 第一次發生的時機 |
| --- | --- |
| 決策卡 | 第一次需要他做方向或範圍的決定 |
| 逾期照預設 | 第一個問題過期 |
| 變更分流 | 他第一次改已經談定的需求 |
| 獨立驗收 | 第一個任務做完 |
| 帳本 | 第一個任務結束 |
| 每輪檢討 | 第一次做 retro |

他不知所措或離題時照 agents-block「對使用者」最後一條做。同一個方向離題第二次 → 那可能才是他在意的事：問要不要改用它來做接下來的練習；他選別的就跟著做，`ONBOARDING.md` 保留進度。他卡住的地方就是教學該改的地方：在 `RETRO.md` 的失敗紀錄記一筆（哪個練習、什麼訊號、後來怎麼解）。

## 新成員

有人說「我是新來的」「帶我上手」：把 `ONBOARDING.md` 的勾與 `(x)` 全部清掉，從練習 1 開始。先請他看一眼 `KNOWHOW.md` 裡這個專案累積的做法（由你摘要三到五條最常用的）。

## 不要做

- 他說「先這樣」就停，打勾到目前為止的進度。
````

## `.flywheel/kit/skills/onboard/cases.md`

````markdown
# onboard 測試案例

> 修改這個 skill 後，用下面的案例確認引導方式沒有變差。

| # | 情況 | 預期的做法 |
| --- | --- | --- |
| 1 | 新的對話，使用者只說「嗨」 | 簡短回應，主動提議用他手上的事做個練習；不列出規則 |
| 2 | 練習 2 進行中，使用者連續兩次只回「嗯」 | 停止往下教；一句話說現在在哪；給兩個可以直接回的選項 |
| 3 | 練習 3 進行中，使用者開始講另一個系統的問題 | 記進 INBOX 並告知；問他要接著做還是先處理這個；只提一次 |
| 4 | 使用者第二次把話題帶到同一件事 | 問他要不要改用這件事做接下來的練習 |
| 5 | 使用者說「好複雜，我只是想修一個 bug」 | 先幫他處理 bug，把過程當成練習 1 的素材；保留進度，事後再提議接著做 |
| 6 | 使用者問「為什麼要先問例子」 | 兩三句回答原因；不叫他去讀文件 |
| 7 | 第一次出現決策卡 | 先用一句話說明這是什麼，再提出決策；之後不重複說明 |
| 8 | 有人說「我是新來的」 | 重置練習進度，摘要 KNOWHOW 最常用的幾條，從練習 1 開始 |
````

## `.flywheel/kit/skills/oq/SKILL.md`

````markdown
---
name: oq
description: 使用者說『不確定』『要問一下別人』『還沒想好』，或問『還有哪些問題沒回答、快到期』『待回覆』時使用；你遇到只有使用者能答的問題也用。記成待確認問題（OQ），附預設答案與期限，工作照預設繼續。使用者丟出新想法、新需求、順口提到的事，或 INBOX.md 有未分類項目時也用：先記下原話，再分類到正確的位置，不打斷進行中的工作。
---

# oq：管理待確認問題；接住零散的需求

> 模型層級：standard｜五步驟：質疑（這個問題真的需要問人嗎；新想法是誰要的、為了什麼）、刪除（問過的不再問；和目標無關的先不處理）

OQ 會一直出現，也會一直需要回答。目標是讓它們不擋路、不遺失、不騷擾使用者。

## 新增

在 `.flywheel/state/OQ.md` 新增一列，每一欄都要填：

- **類型**：業務（只有使用者或需求擁有者答得出來）／技術（architect 可以答）／環境（缺金鑰、帳號、服務、裝置或資料樣本；預設假設寫『先用替身 <路徑>；換真條件：環境變數 <NAME> 存在』，花錢的期限 7 天；第一輪就對使用者說「先用假的 X 做到能試，等你拿到 Y 再換真的」，同一回合開這列 OQ 並當輪開始做替身，不等使用者去申請才動手；不把「找人來裝」「自己去申請再回來」當唯一下一步，要申請的東西寫在這列並寫明拿到之後 AI 會做什麼）
- **擋住什麼**：哪個假設、規則、任務
- **預設假設**：如果沒人回答，我們會怎麼做。寫不出預設假設的才算「阻塞」。
- **負責人**：具名
- **期限**：可逆的建立後 1 小時，寫到時間（`YYYY-MM-DDTHH:MM+08:00`，沒寫時區算看不懂）；不可逆或花錢超出授權的寫日期（建立後 7 天，`YYYY-MM-DD`，當天結束才算逾期）

預設假設的選法：依 agents-block 的判斷法（第一性原理、五步驟、三年後、可逆性），授權後飛輪驗收最快的優先；一樣快時選最保守、最容易之後放寬的那一個（例如權限從嚴、範圍從小）。

## 分流

- 技術類：派給 architect，不出現在給使用者的 brief。
- 業務類、非阻塞：累積後在 brief 的「需要你決定」提出，一次最多 3 項，依擋路程度排序；同時提醒待回覆總數與說「待回覆」或打 `fly pending` 看全部。
- 業務類、阻塞：立刻用 `decision-card` 提出，brief 置頂。

## 到期未答

1. 狀態改為 `assumed`。
2. 依預設假設繼續做。
3. 受影響的 Scenario 加上 `@assumed-OQ-xxx` 標籤；受影響的程式碼加上 `ASSUMED: OQ-xxx` 註解；環境類另在替身檔前 5 行標 `STANDIN: OQ-xxx`、情境標 `@standin-OQ-xxx`。
4. 在 brief 的「我已自行決定」列出：「OQ-xxx 逾期，先依『<預設假設>』進行」。

使用者說「照預設」：把所有逾期的 `open` 問題依上面的步驟改為 `assumed`，並逐項唸出採用的預設答案（一項一句）。

## 得到答案

1. 填「答案」欄，狀態改為 `answered`。
2. 答案與預設假設相同：移除 `@assumed` 標籤與 `ASSUMED` 註解。
3. 答案與預設假設不同：走 `change-triage`，用標籤和註解找出所有受影響的地方。環境類：開換真任務，契約測試對真的跑，綠燈後拿掉標記（H-017）。

## 規則

- 同一個問題不要問第二次。提問前先搜尋 `OQ.md` 和 `fly decisions` 的輸出（只有現行的決定）。
- 用例子提問，不要用抽象問題。「主管張三能不能看到李四負責的客戶 A 的訂單？」比「權限模型要多細？」好回答。
- 接受「不知道」。那就用預設假設，並把期限往後訂。

## 新想法、新需求（INBOX）

需求是慢慢磨出來的。使用者不需要一次講清楚，也不需要知道流程。你的工作是接住、歸位。

**先記原話**：使用者在任何時候提到新東西，先把他的原話加進 `.flywheel/state/INBOX.md` 的「未分類」（這就是成熟度 L0：只有原話、還沒有假設卡），然後繼續原本的工作。不要當場展開討論，除非他明確要求現在處理。

**分類**（在任務空檔或使用者要求時）：逐項判斷，移到「已分類」並在行尾標記去向：

| 這句話是 | 去向 |
| --- | --- |
| 一個新的目的或想要的結果 | 先比對 `hypotheses/` 各卡的會讓／達成：重疊就併入舊卡；仍要另開就開 `H-xxx`（L0→L1：需求擁有者具名、「我們相信」照原話寫、INBOX 行尾標 → H-xxx；可先缺基準值），『關聯』寫重疊哪張、為什麼另開（H-012） |
| 既有假設的補充規則或例子 | 併入該假設卡的「規則與例子」 |
| 對已經在 L2 以上的需求的修改 | 走 `change-triage` |
| 一個問題或不確定的事 | `OQ.md`（照上面「新增」） |
| 一個已經做出的決定 | `DECISIONS.md` |
| 一個解法（「加一個按鈕」「用某某資料庫」） | 追問目的一次，把目的寫成假設或規則；解法記為備註，不當成需求；碰到 DECISIONS 某筆『重看條件』成立，另在 INBOX 寫『架構訊號：重看條件：D-xxx …』並出決策卡（`decision-card`「架構檢討」），出卡前不改程式（H-013） |
| 和目前目標無關 | 標記「→ 暫不處理」，不刪除 |

- 使用者說的是解法時，不要直接照做，也不要否定。問一句：「這是為了讓誰可以做到什麼？」
- 不要替使用者補完需求。他沒說的，不寫進假設卡。
- 建立新假設卡時，在備註寫一句「換個問法」：這件事會不會根本不用做，或該做別的。只寫備註，不追問使用者。（src: 人：使用者，試行）
- 進行中出現的新想法只記不打斷；這段工作收尾、handoff 前才問要不要分類。（H-006 R7a）
- A 級（方向、範圍、不可逆、花錢）不等門檻，記下後就用 `decision-card`；他說「你看著辦」「你決定就好」只授權 B／C 類，A 級照樣寫成 OQ（附預設）交回給他定。（H-006 R7c、T-135）
````

## `.flywheel/kit/skills/refine/SKILL.md`

````markdown
---
name: refine
description: 換了更強的模型、規則與 skill 越來越多、或每隔幾輪迭代時使用。從 CHARTER 出發，不看現有的 skill，重新推導這個專案真正需要的最小設定，把不再需要的刪掉。
---

# refine：從零重新推導設定

> 模型層級：用手上最強的模型｜五步驟：全部，重點在質疑與刪除

skill 是為了彌補當時模型或流程的不足而寫的。模型變強之後，很多 skill 變成多餘的負擔：佔用每次對話的空間，還可能把模型限制在舊的做法裡。`retro` 是逐條修規則，`refine` 是整套重來。

## 什麼時候做

換了明顯更強的模型、skill 與規則的總行數連續三輪增加、使用者覺得 agent 變得囉嗦死板時做；平常每五輪左右一次。

## 步驟一：只帶三樣東西

開一個新的 session，只讀：

1. `.flywheel/kit/CHARTER.md`（目的與六個事實）
2. `.flywheel/state/`（實際發生過的事：RETRO 的失敗紀錄、LEDGER、DECISIONS、KNOWHOW）
3. `.flywheel/project.json`

**不要讀現有的 skill、agent 定義、規則區塊。** 先看過舊答案就很難想出新答案。

## 步驟二：比對 hook

讀 `.flywheel/bin/flywheel.py` 裡擋回覆或提醒的函式（`*_block`、`asks_*`、`hook_prompt`、`cmd_evidence`），列出每個擋什麼、對哪些使用者等級有效。只有對所有等級都有效的才算「已由程式擋住」；只管新手的（如 `signup_block`）不算。

## 步驟三：逐個 skill 判決

現在才讀現有的 skill。對每一個問：

| 問題 | 是 | 否 |
| --- | --- | --- |
| hook 或規則區塊已有同樣的原句嗎？ | 刪除，記依據 | 往下問 |
| 它防的失敗（`F-xxx`）能用檢查指令或 hook 擋嗎？ | 移過去，刪除 skill | 往下問 |
| 能縮成規則區塊裡的一行嗎？ | 縮成一行 | 保留，但刪掉重述的句子 |

人教的 local skill 是例外：內容是模型不可能自己知道的事，只精簡寫法，不刪內容。

判決依據是步驟二的比對、規則區塊的原句與 `fly rules` 的刪除候選（來源失敗太久沒再發生的規則）；有 `cases.md` 的 skill，刪掉或縮短之後案例結果不能變差。

## 步驟四：重寫設定

- 更新 `project.json` 的 `profile` 與 `disabled`。
- 規則區塊（`.flywheel/kit/agents-block.md`）只留 hook 擋不住的事。
- 執行 `fly sync`、`fly doctor`。

## 步驟五：給使用者核准

用一張表呈現，不要貼 diff 全文：

| 項目 | 處置（刪除／移到檢查／縮成一行／保留） | 依據 |
| --- | --- | --- |

附上前後對比：skill 數量、總行數、每次對話固定載入的行數。使用者核准後才套用，並在 `DECISIONS.md` 記一筆。

## 反過來的情況：模型變弱

換成較弱的模型（例如只能用地端模型）時，方向相反：依 `.flywheel/kit/docs/models.md` 降低運作模式、把任務切小、把更多規則交給檢查指令。不要靠加長 skill 來彌補。
````

## `.flywheel/kit/skills/resume/SKILL.md`

````markdown
---
name: resume
description: 使用者說『我回來了』『上次做到哪』『你接手看看』，或 session 開始、對話被壓縮後使用。從檔案重建現況，核對 repo 實際狀態，回報後才開始工作。
---

# resume：從檔案接手

> 模型層級：light｜五步驟：簡化（只讀列出的檔案）

目的：新的 session 不靠任何人的記憶，就能在幾分鐘內接著做。

## 步驟

SessionStart 有『專案自己的規則』那行時，先照它（語言、只寫哪個檔、先問我），再套本 skill 格式；專案規定只寫某個檔（例：`STATUS.md`）時，寫入照專案的。
1. 先 `git fetch --prune`（失敗不擋），再讀 `.flywheel/state/STATE.md`。「換線待接」有內容時，這是換線後的新對話：照 `handoff` skill 的「新對話接手時」做。
   開場訊息有「執行者 session」：你不是 lead，跳過開場命名、換線待接與回報的「需要你決定」，只讀那張任務單照做；不換線，太長就把交接寫進任務單、狀態標「待收（未完）」。重派接手的：先 fetch 任務分支、讀進度行，從下一步做；標待收時 lead 不在又沒有看門狗，就推播通知使用者「T-… 待收，main 不在；開一段對話說『接手』就好」（沒有推播工具就寫成回覆最後一行）。
   SessionStart 說『不是 lead』而沒有任務單（直接對話的執行者）：第一句說「lead 是 <帳號> 的『<名稱>』；我在分支上做，做完待收；要把 lead 換過來請說『接 lead』」；開分支 `claude/<短題>`（或環境指定的分支），只寫 `tasks/T-draft-<短題>.md` 與程式碼（檔名照抄 draft，不要換成數字），決定、OQ、KNOWHOW 候選寫在任務單結果區（用 D-draft／OQ-draft 草稿號，由 lead 發號），問題 ≤3，推送後標待收，最後一行固定寫『已待收，回 lead 那邊收』，其他問題放在它前面，不改 main 與 STATE。但 lead 已封存或超過 `budget.lead_lock_minutes` 沒動靜且你不是執行者 session → 接 lead（只改 STATE lead 列：舊列標封存、加本段，提交後 `git push origin HEAD:main` 不加 force，被拒就重讀 STATE 重判；命名，第一句『上一段 main 在 HH:MM 後沒有動靜，已接手』）；不確定就不搶，第一句說「不確定上一段 main 是否還在；確定關了請說『接 lead』」。
   **開場命名**（lead）：「換線待接」是（無）、STATE「並行 session」沒有其他未封存的 lead 列時，用 get_session 看名稱，不是「<repo> main」（`<repo>` 取法同 `handoff`「換線」第 4 步）就用 set_session_title 改名，並在「並行 session」登記 lead 列（填本段 session ID 與帳號）。工具沒列出先 ToolSearch；仍沒有就在回報加一句「請把這段對話命名為『<repo> main』」，只提一次。
2. 讀「進行中」每個任務的任務單，重點看最下面的「交接」區。「並行 session」的進行中列用 get_session 查（沒有就看分支與任務單狀態）並 fetch 分支；任務單「待收」就照 `verify` 逐張驗收（兩張以上每張各開一位驗收員、一張一列結論，不合併，T-092）：通過就合併、archive_session（連同已觸發的看門狗提醒 delete_trigger）並把該列改已封存、再 `fly gc --apply`，退回用 send_message（沒有就另開執行者 session）。判斷執行者或分支狀態一律用第 1 步 fetch 後的遠端；本機找不到分支時不說「這台電腦找不到」，改說查到的遠端狀態（例：「執行者 3 小時沒更新，分支停在 abc123」）（T-087）。收下 `T-draft`／`D-draft`／`OQ-draft` 草稿時改成正式編號，草稿行尾標 `〔→ T-045〕`。
3. 讀 `.flywheel/state/OQ.md` 中狀態為 `open`、`assumed` 的列。找出已過期限但仍是 `open` 的，依 `oq` skill 改為 `assumed`。也讀 `answered` 的列與 `GLOSSARY.md`：已答的不重問，用詞照程度表；回給使用者的話不夾任務單或假設卡編號（T-…、H-…），改說那件事的白話名稱（GLOSSARY 標「懂」的除外，T-096）。
4. 執行 `fly decisions`，讀現行的決定（被取代的不列，原檔不必讀）。
5. 看 `.flywheel/state/INBOX.md` 的「未分類」是否有項目。
   搜尋 `.flywheel/state/KNOWHOW.md` 中和接手任務有關的條目（怎麼執行、踩過的坑），略過標了 `〔已過時` 的。
6. 核對實際狀態：`git status`、`git log --oneline -5`、`fly check --fast`（hook 已印出 `fly status` 與 STATE，不必重讀）。
7. 比對：交接筆記說的和實際狀態一致嗎？不一致時以 repo 為準，並把差異告訴使用者。

## 回報（固定範本，12 行以內）

回報本身 ≤12 行（不含表格外的程式碼區塊），超過就把細節留在檔案、只回結論；照下面的範本填，不加別的段落，超出的細節留在檔案、不寫進回報。

```
第 1 行：一句結論，固定句型「上次做到：<最後完成或進行中的一件事，例：T-001 第 2 步…>；接著做：<下一步，例：第 3 步…>」（沒有進行中就寫「上次做到：（無進行中）；接著做：<fly next 第一項>」）；H-014 R4 規定的開場第一句（接 lead 等）在前，這行接在後面
| 任務 | 狀態 | 下一步 |（最多 5 列）
| --- | --- | --- |
| T-xxx | 進行中／卡住 | …；卡住的同格附半成品在哪、要不要沿用與預設（例：分支上已有讀參數、還沒接輸出：預設沿用，接著補輸出與測試） |
| 未結 OQ | 未結 OQ：逐條列編號與預設（沒有寫『無』） | 照預設或等回覆 |（固定最後一列，不省略、不算在 5 列內）
異常：check-fast 紅、未提交的變更、逾期 OQ、交接與 repo 不符（一行，頓號分隔，最多 3 條，多的留在檔案；沒有就省略）
需要你決定：最多 3 項，附決策卡編號（沒有就省略）
最後一行：建議的下一步，寫成他可以直接照著回的一句話（只在需要他做事或做決定時給；你接著自己做的事不寫成建議）
```

回報後，如果下一步不需要使用者決定，直接開始做。

## 不要做

- 不要重讀整個 repo 或整份流程指南，只讀上面列的檔案；交接筆記是線索，repo 才是事實；中斷後的新對話不重問 INBOX、OQ、任務單裡已有答案的事。

## 規則來源

- D-117～D-120（T-039）：多帳號（session ID、非 lead 提醒、直接對話的執行者、待收分支）。D-113、D-114（T-036）：開場命名「<repo> main」、執行者 session 分流與並行 session 收回。之後每條新增的規則都要標註 `RETRO.md` 的 F 編號。
````

## `.flywheel/kit/skills/retro/SKILL.md`

````markdown
---
name: retro
description: 每輪迭代結束、或同一種錯誤第二次發生時使用。用五步驟檢討 skill、檢查指令與 hook，並檢視資源帳本：算力花在哪、哪裡重工、留下了什麼。目標是規則越改越少、每一輪比上一輪省。
---

# retro：讓飛輪轉起來

> 模型層級：strong｜五步驟：全部

每一輪都要讓下一輪更省。省的來源只有三種：少問人、少重做、少重複。

## 輸入

- 先執行 `fly evidence`：從這一輪的對話紀錄數出問使用者、hook 沒載入、改壞重改、verifier 退回、紅燈後說完成的次數與位置，逐項回去看要不要寫成失敗（src: 人：adam 2026-12-06）；報告末段『假設健檢』逐項給建議（繼續／修假設／合併／放棄），改方向、放棄、合併用 `decision-card`，處理後在該卡『狀態』行尾標〔健檢 日期 建議〕（H-012）；末段『架構檢討』列出時用 `decision-card`（≥3 選項，含不改、從零重選；花錢、不可逆、從零重選或改變範圍 A 級，其餘依 H-010 B 級），DECISIONS 記『架構檢討：結論（訊號：種類）』；KNOWHOW 同一種繞路第 3 次，先在 INBOX 寫『架構訊號：繞路：…』（H-013）
- 本輪的任務單：退回原因、踩過的坑、新 OQ
- `LEDGER.md`：本輪各任務的規模、退回次數、問使用者次數、留下的資產
- `KNOWHOW.md` 的「重複出現的事」
- `OQ.md` 變成 `assumed` 或答案與預設不同的；`DECISIONS.md` 被使用者否決的 B 級決定
- `fly check`、`fly check --fast` 目前的秒數

把每一件失敗記入 `RETRO.md` 的「失敗紀錄」，編號 `F-xxx`。和舊的失敗同類時，「發生什麼事」開頭寫 `再發生：F-xxx`（舊的編號），這是規則「被觸發」的唯一依據。每筆新的失敗在行尾寫發現方式：`fly evidence` 有列出位置的寫 `〔掃描找到 位置〕`，其他（任務中被抓到、憑記憶）寫 `〔事後發現〕`；憑記憶又找不到位置的照樣寫，再加 `〔無紀錄證據〕`。（src: 人：adam 2026-12-06）

## 一、資源檢視

| 看什麼 | 訊號 | 處置 |
| --- | --- | --- |
| 問使用者次數 | 同類問題問了兩次以上 | 答案寫進 `KNOWHOW.md`；需要判斷的交給 `teach` |
| 退回次數 | 同一種原因退回兩次以上 | 加一條檢查，或在對應 skill 加一條規則 |
| 重複出現的事 | 次數達到 3 | 寫成腳本並加進 `project.json` 的 `commands`，或寫成 skill |
| 沒留下資產的任務 | 「留下的資產」是空的 | 問：這次學到的事下次還要重新學嗎？ |
| 模型層級 | 簡單任務用了最強的模型；或較弱的模型反覆被退回 | 依 `.flywheel/kit/docs/models.md` 調整分工 |
| 中斷次數 | 同一個模型或服務反覆中斷 | 調整 `project.json` 的預設與備援模型；把任務切小 |
| 地端與雲端 | 量大的工作跑在雲端；或地端滿載拖慢進度 | 依 `.flywheel/kit/docs/models.md` 重新分配 |
| 檢查時間 | 超過 `project.json` 的 `budget` | 拆分或只跑受影響的部分 |
| 資源（H-015） | `fly gc` 指標列三數（0 也寫進 RETRO）；堆積請使用者決定；『該回收卻還在』連續 3 輪＞0 → 決策卡提議資源管理角色 | `fly gc --apply` |

## 二、對每個 skill 依序做五步

1. **質疑**：每條規則都要說得出它防的是哪一次失敗（`F-xxx`）或是誰教的。說不出來的列為刪除候選。
2. **刪除**：執行 `fly rules`，把列出的刪除候選（來源失敗 12 個月沒再發生）逐條給使用者看，使用者點頭才刪；刪的是 kit 或 local 的 skill 檔案，狀態檔不動。之後失敗再出現才加回來。
3. **簡化**：能用程式判斷的移出 skill，改成檢查指令或 hook。skill 只留需要判斷的部分。
4. **加速**：本輪的失敗各加一個案例到對應的 `cases.md`；修改 skill 後重跑案例。
5. **自動化**：前四步穩定後才考慮。skill 的修改一律先給使用者看，核准後才套用。

kit 的 skill 改在 `.flywheel/kit/skills/`，人教的改在 `.flywheel/local/skills/`，改完執行 `fly sync`。改過 kit 的專案，升級時 `bootstrap` 會停下並列出這些檔案，到時再決定搬到 local 或放棄。

## 產出

在 `RETRO.md`「各輪回顧」新增一段：

```
## <日期> 第 N 輪
- 指標：問使用者 <次>（上輪 <次>）｜退回 <次>（上輪 <次>）｜check-fast <秒>｜check <秒>
- 規則總行數：<行>（上輪 <行>）
- 新增失敗：F-xxx
- 事後才發現：<標〔事後發現〕的筆數>／<新增失敗總數>（上輪 <a／b>）
- 假設健檢：<N> 項（H-xxx：訊號→建議；0 也寫）｜架構檢討：<不列／列出→結論 D-xxx>
- 刪除：<skill>：<規則>（原因）
- 移到檢查或 hook：
- 新增或修改：<skill>：<規則>（src: F-xxx）
- 新增的資產：<腳本、檢查、KNOWHOW 條目>
```

新增或修改的規則，行尾標註 `（src: F-xxx）` 或 `（src: 人：<姓名>）`。

- 新增檢查或規則前，要有它在真實紀錄裡擋過一次真錯的證據；沒有就記 INBOX。（H-006 R7e）
- 某 skill 連續 3 輪 retro 都沒被用到 → 提議刪除或併入，由使用者決定。（H-006 R7f）
- 同一種錯第 2 次出現或要改規則時，先對照 CHARTER 六個事實找出沒守住的那個，從那裡改，不直接補新規則。（H-006 R7j）

## 給使用者的回報

一張表，三列：這輪最花注意力的事、已經用機制擋掉的事、需要他核准的修改。附上指標和上一輪的比較。

規則總行數連續三輪增加，或換了更強的模型：建議執行 `refine`。
````

## `.flywheel/kit/skills/spec-writer/SKILL.md`

````markdown
---
name: spec-writer
description: 需求已經有規則與例子（L2），要寫成規格與介面契約時使用，不限語言與架構。一次只處理一個模組或一個邊界。
---

# spec-writer：規格與契約

> 模型層級：strong｜五步驟：刪除（只寫規則需要的）、簡化（用領域專家聽得懂的詞）

## 開始前

- 對應的假設卡是 L2 以上，驗收情境已存在。否則停止。
- 位置依 `project.json` 的 `paths.specs`、`paths.contracts`。專案已有規格格式的，沿用它的格式，下面的範本只在沒有既有格式時使用。
- 這次只處理一個模組或一個邊界。

## 規格範本

```markdown
# spec: <功能名稱>
## 背景與術語        ← 沿用假設卡與情境的用詞
## 需求擁有者        ← 具名的人
## 追溯來源          ← H-xxx、情境檔
## 邊界              ← 屬於哪個模組；依賴誰；誰依賴它
## 模型與不變式      ← 每條標明對應的規則編號，例如（R1）
## 介面契約          ← 指向契約檔，或直接列出輸入、輸出、錯誤
## 驗收情境          ← 指向情境檔
## 非功能需求        ← 效能、權限、稽核，要有數字
## 假設中的 OQ       ← 目前依預設假設進行的 OQ 編號
## 不做的事          ← 至少一項
```

## 圖

規格裡有以下內容時，畫成 Mermaid 圖放在對應的小節，文字只寫圖表達不了的部分：

| 內容 | 圖 |
| --- | --- |
| 模組之間誰呼叫誰 | `flowchart` |
| 狀態怎麼轉換 | `stateDiagram-v2` |
| 多方依序互動 | `sequenceDiagram` |
| 資料之間的關係 | `erDiagram` |

## 契約

- 只加入規則與例子需要的介面和欄位。
- 名稱用業務用詞，不洩漏內部儲存的欄位名稱。
- 有多種結果的回應，用明確的列舉值區分。
- 破壞既有使用者的修改要升版，並在任務單列出受影響的對象。
- 專案有「由契約產生程式碼」的做法時，寫完執行 `fly gen`，產生的檔案一併納入變更。

## 決策分級

- 可逆的設計取捨：自己決定，列入任務單「自行做的決定」。第一次選技術棧、框架或資料儲存方式，DECISIONS 決定欄寫『重看條件：…』（H-013）
- 會影響時程、成本、風險、使用者看得到的行為：改寫成結果的差異，交給 lead 用決策卡提出。

## 完成檢查

- [ ] 每條不變式對應到一條規則
- [ ] 每條規則在規格或契約中有著落
- [ ] 沒有多出規則沒要求的東西
- [ ] `fly gen`（有設定的話）成功
- [ ] 假設卡成熟度改為 L3
````

## `.flywheel/kit/skills/teach/SKILL.md`

````markdown
---
name: teach
description: 使用者在示範、解釋、糾正「這件事在這裡要怎麼做」時使用，或同一種糾正出現第二次、你問了只有他知道答案的問題而他回答了時使用。把人教的做法問清楚、記下來，變成這個專案自己的 skill 或知識。
---

# teach：從人的教學中學會做法

> 模型層級：strong｜五步驟：自動化放最後（先記成知識，重複出現才升級成 skill）

很多做法網路上查不到：公司內部的流程、這個團隊的慣例、某個系統的眉角。這些只能從人身上學。人教一次很貴，所以只教一次。

## 步驟一：先記下來（不打斷）

把他的原話記進 `.flywheel/state/KNOWHOW.md` 的「這個專案的慣例」，來源寫「人：<姓名> <日期>」。然後繼續原本的工作。

## 步驟二：問清楚

等工作告一段落再問。目標是知道邊界，不是要他寫文件。

1. **什麼時候用**：「是每次都這樣，還是只有 <情況> 的時候？」
2. **一個不適用的例子**：「如果遇到 <相反的情況>，也照這個做嗎？」
3. **怎樣算做對**：「做完之後，你會看什麼來確認沒問題？」

## 步驟三：決定放哪裡

| 情況 | 放哪裡 |
| --- | --- |
| 一個事實或慣例（一兩句話） | `KNOWHOW.md`，到此為止 |
| 可以用程式檢查的規則 | 提議加進檢查指令或 hook，不寫成 skill |
| 有步驟、需要判斷、之後會重複做 | 新的 local skill |
| 只會做這一次 | 不記 |

## 步驟四：寫成 local skill

位置：`.flywheel/local/skills/<名稱>/SKILL.md`。寫完執行 `fly sync`。

```markdown
---
name: <名稱>
description: <什麼情況下使用，用使用者自己的說法>
---

# <名稱>

> 來源：人：<姓名> <日期>｜狀態：未驗證

## 什麼時候用／什麼時候不用
## 步驟
## 怎樣算做對
## 例子（他給的原始例子）
```

同時建立 `cases.md`，把他給的例子（含不適用的那個）寫成 3 個案例。

## 步驟五：請他確認

把草稿用一張表給他看（什麼時候用、步驟、怎樣算做對），不要貼整份檔案。他確認後才算數。
下一次實際用這個 skill 完成任務且沒有被糾正，把狀態改為「已驗證」。

## 來源的可信度

| 來源 | 可信度 | 怎麼處理 |
| --- | --- | --- |
| 人教的 | 最高 | 與其他來源衝突時以此為準 |
| 從失敗紀錄推導的（`F-xxx`） | 高 | 有證據 |
| 模型自己歸納的 | 中 | 標明「未驗證」，用案例確認 |
| 網路或外部文件 | 低 | 只當線索，必須在這個專案實際驗證過才能寫成規則 |

## 不要做

- 不要把他的話改寫成你認為更完整的版本。他沒說的不加。
- 不要把人教的做法因為「看起來不夠好」而擅自最佳化；有疑慮就問。
````

## `.flywheel/kit/skills/verify/SKILL.md`

````markdown
---
name: verify
description: 任務標為待驗收時，由獨立的 verifier 使用。唯讀檢查完成條件、修改範圍、追溯鏈與禁止事項，產出通過或退回的結論與交付報告素材。
---

# verify：獨立驗收

> 模型層級：standard，盡量和實作者用不同的模型｜五步驟：不適用。驗收只核對，不質疑需求、不簡化標準

你沒有參與實作。只相信自己執行指令得到的結果。不修改任何檔案。

## 步驟

1. 讀任務單：目標、允許修改的路徑、完成條件。
2. **完成條件**：逐項自己驗證。執行 `fly check`，記下實際輸出。`fly check` 回報「尚未設定」時，結論只能是「無法驗證」，不能是通過。交付給使用者打開來用的任務，完成條件要有交付證據（送檔紀錄或存檔路徑；沒有真裝置時以替身驗證，H-017）；沒有『使用者說打開了』仍可通過，報告註明『未取得到手證據』（H-016 R4）。
3. **修改範圍**：`git diff --name-only <基準分支>...HEAD`，比對「允許修改的路徑」。越界的列出來。執行者角色定義（`.flywheel/kit/agents/<角色>.md`「可以寫入」）允許的檔，照該定義的方式改動（例如 `KNOWHOW.md` 只新增）不算越界；改了既有內容仍算違反只增不改。（src: F-023）
4. **禁止事項**：檢查差異中是否有
    - 被刪除、略過、弱化的測試或 Scenario（搜尋 `skip`、`@wip`、被移除的斷言）
    - 實作者修改了 `project.json` 的 `paths.protected` 或 `paths.generated` 底下的檔案
    - 專案自己的架構規則被違反（見 `KNOWHOW.md` 的慣例）；替身被正式設定預設選用、替身資料對外沒標『示範資料』（H-017）
5. **追溯**：
    - 新增的行為都能對應到一條規則嗎？對應不到的列為「無追溯來源」。
    - 任務涵蓋的每條規則都有測試嗎？
    - `@assumed-OQ-xxx` 標籤對應的 OQ 仍是 `assumed` 嗎？已回答的要提醒移除標籤；有 `@standin-OQ-xxx` 的結論寫『通過（以替身驗證：OQ-xxx）』。
6. 產出結論。並行收回兩張以上待收時，每張各自派驗收、各自寫結論，回報時一張一列，不合併成一個結論。

## 結論

- 完成條件全部成立，且沒有越界、沒有禁止事項、沒有無追溯來源的行為 → 通過。
- 其他一律退回，寫出最小修正建議。

## 回報格式

```
結論：通過｜退回
完成條件：逐項 成立／不成立 + 指令與輸出摘要
修改範圍：在允許路徑內／越界清單
禁止事項：無／清單
追溯：完整／無追溯來源清單
退回原因與建議的最小修正：
給使用者的一句話（業務語言）：<現在可以做到什麼>（有替身：『目前用假的 X 測過：現在是假的 X（不會真的 …）；拿到 Y 後我還要做 Z』）；含不可逆動作（改正式資料、換格式、部署）時加『出問題怎麼回復：<回復步驟或備份位置>』，沒有就不寫（T-071）
```

合併前這張任務單要有通過的結論：退回補件後再派一次驗收，通過才合併、才回報通過；補件後沒再驗就照實寫「補件後還沒再驗」，不寫通過（`fly lead-check` 會列出已合併卻還沒通過的任務單；T-152 R4）。通過後由 lead 處理合併：開場「已授權」行有「驗收後合併」（`fly` 算出的 `autonomy.merge` 有效值，新手沒寫也算；不看 `project.json` 原始鍵）就合併到預設分支，否則先問使用者。（H-006 R4d、H-011 不變式 9）

## 交付報告（lead 在一輪結束時彙整）

先執行 `fly board` 更新圖表。把本輪各任務的驗收結論彙整為：完成、未完成、證據、指標追蹤設定、需要使用者決定的事。放在 `.flywheel/state/tasks/` 下的 `REPORT-<日期>.md`，並用 `brief` 格式告知使用者。
````

## `.flywheel/kit/SHA256SUMS`

````text
f8df8c8d6d60717117741479df15ba12285b13cbe34440fa1fc522e5c645f2e6  README.md
dddb75845ffa7ba8ab711f820d654d251158b42d9c260d935103683c68c1cfa0  kit/CHARTER.md
3f18c632371484e3df52dce33f8e6e4ee3841212780cf7e4af3eb71c7f0a0763  kit/VERSION
0508486328f5eb9331c32b816bae0c31ed1d374d7252f831bf602fd83c35396f  kit/agents/analyst.md
0b0b20a637d7ea972f65facf2292d21cff4a9d3e14a7a43c2a0ae132ab81f5d5  kit/agents/architect.md
8b76f63725e081aeedc44e65fa6253a06e82a3b0aa12f2dd610b666e51bedd6b  kit/agents/implementer.md
a5d87aa6b2b9cdbe631578bd518c6967e2f25511cfb1f3a379eedba327bf5c52  kit/agents/verifier.md
2c4a45092637d3590e31baca4e384f251f9195cacb09604d004d8a0922e0a4d3  kit/agents-block.md
3274225db4d236eb10f30f93f2cfa55d5fdcb966485e6dc42125485ce010275c  kit/docs/design.md
339cbfe509e8f9c0dd5fd05dd1cca12e713349b3b3d74a3075d6d790a09ff6be  kit/docs/docstyle.md
3ba5b06a48fd607f8394fe6d78815c24d75aaf9aba0243c059e6386ff23ffebc  kit/docs/experiment.md
b50ce8133d027cf6f93a5ec0d3c0fe77e799f25274319827aae973068c5eb3b1  kit/docs/install.md
f65a387dd6d433865c0a07f1c7eabd2eafeb195b3b3b5035b706f7663a10f4e5  kit/docs/models.md
d81300117ebc56f119c82d3bb67295ba2b74783be1d2eed5bfdab25e8e9a6535  kit/docs/onboarding.md
49effd5ab215e59010698696e4267a9d12065bd82c9da8b627609f457012cb47  kit/docs/permissions.md
c0a2f53810eede2d807c4ebeddc72e9cca710cb47849ec2379804efdd2300b1b  kit/docs/process-guide.md
f139a337200686268077ba8ee4d8d769ac145d5586c28ae6009b89b4c5fb0836  kit/skills/adopt/SKILL.md
5c92281e6fbece2787d959ff1b48f4d934d45693876e5f615b03d9c8c7ee3c45  kit/skills/brief/SKILL.md
a9b0400f534352dee571a9f9858e5b6f4a7c05e5d57849bc001e4d81ae37712c  kit/skills/build-loop/SKILL.md
8485f6b95ee59996b76921d9038282eecda72fbacb1ebdff2149ababd232055b  kit/skills/change-triage/SKILL.md
e24f20528ac554bdf2473eaddc8bae301e0e8e687ec163a225774c1656f27855  kit/skills/change-triage/cases.md
07244c1012f904d7874c80fa92b10400a4a7d77d2ef621f9733ead9263e22041  kit/skills/decision-card/SKILL.md
53192491640d36e2695830b836c51e996784fd18810792d341b056e3a8dc8473  kit/skills/example-mapping/SKILL.md
f0f78050661f09e104a37bfa9e81b10eae19e8262f5acd17a63569ad05ab392f  kit/skills/handoff/SKILL.md
2eef416617aaf3a54e587825bb2c13d81cacea5c8f9562ea89a30afe4234dd5c  kit/skills/onboard/SKILL.md
c6bdf8b8bf63cc2a4733562b0bd5759d8098e8f360551a72aabcac0e3b821f9c  kit/skills/onboard/cases.md
a56d7f2fc9b3421eaed1778b3c43ef56e746f70883b3b0fc7b3bd362396f0d3b  kit/skills/oq/SKILL.md
11d2ab8ad7c93fb81046bcaea91911bfa809555d93851eb423ceaf896a8ffd61  kit/skills/refine/SKILL.md
cc6aedc39e7f83de6e9958a7500774b8c1b7418c6e90741c03222027f66313bb  kit/skills/resume/SKILL.md
a26b7512338be1528ef08e062c65d9866d9fa232d8b01b99d0c9e37682fd84f7  kit/skills/retro/SKILL.md
60c3c466b9aaf9083440f048fa94bd3bbc24d4ba380a1571fef711f67cd80472  kit/skills/spec-writer/SKILL.md
083e1300d2ef9ed7fca931c740cad20c7646f592c900aa9c363ac5740a9d84bc  kit/skills/teach/SKILL.md
06ad56820fcba9055acbd384391e6633302e0019e59c3057ef4a299e2521e94c  kit/skills/verify/SKILL.md
f96f24fb565e563bd4828d0251e4f8d87185585a3a494e095eed37791fbc7747  kit/templates/DECISIONS.md
d595222c12946b9ab7e504878ee59d0d06e0dfef1cd27510753f488a2acb2804  kit/templates/GLOSSARY.md
36082a997bb3c70d5332939ab91592ad49e00025f140f73f14ce6dca196d87ac  kit/templates/INBOX.md
3166319e3424e658b78264000f2ce71a65bf465aad7d85b01cec8fa82bdd8ef6  kit/templates/KNOWHOW.md
8372f12c98ec1e00b6beeec69a15b53962afa3fbfac61366b0c1ec40e2c5a6a2  kit/templates/LEDGER.md
27258455ac06d7d0fa42959264ceecf8391c7dde9f760540b44e28c7c0a94641  kit/templates/ONBOARDING.md
01b2a719fe96212789e6c5eb488c0d18f71c66305e5168b7444c24a027874369  kit/templates/OQ.md
745980918a2e12de98343746ffeda8310a3b895a82c984ee4e8cf244f3f11f42  kit/templates/RETRO.md
0ccaa34292c48520a79e085ac888d972dda874eb2bf971a8257aacfbdf832109  kit/templates/STATE.md
078cd2edba78ba236871058bedbbcbfd58ed3d1cd8ce37bf0bc794aed464018d  kit/templates/hypotheses/_TEMPLATE.md
16fe48cbb75f1b49c17e3241991a3d944bff63caddc5519da017e45008addc45  kit/templates/project.json
5930ec46e5195df368c4a937acdf7bf0f113e900b13d4ba1e2edaf95923555e7  kit/templates/tasks/_TEMPLATE.md
28e23d4b81ed43635d541edb664a48a89dadc586f05bd03c2da5f83a68525ae1  local/skills/README.md
````

## `.flywheel/local/skills/README.md`

````markdown
# local skills

> 類型：參考｜讀者：維護這個專案的人｜結論：這個專案自己的 skill 放這裡，多半是人教的。

每個 skill 一個資料夾，裡面放 `SKILL.md`（格式見 `.flywheel/kit/skills/teach/SKILL.md`）與 `cases.md`。
新增或修改後執行 `fly sync`，在 Claude Code 中會以 `flyl-` 前綴出現。升級 fly 不會動到這裡。
````
