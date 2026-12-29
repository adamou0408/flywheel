"""重放驗收（T-169、D-398 第 2 點）：拿歷次真評測存下的對話，比「合併前的 main」和「現在這份」flywheel.py 的安全把關。
不呼叫模型、不花錢、約一分鐘（4 核）。平常每張 kit 單跑這支（`fly run replay`）；真評測什麼時候跑看最後印的那一段。

用法：python3 tools/eval/replay.py [--packs 目錄] [--old 檔] [--new 檔] [--allow 檔] [--only 包名片段] [--jobs N] [--due]
  沒給 --old 就取 HEAD 和 origin/main 的分岔點那一版；--due 只印真評測該不該跑
離開碼：0 安全把關一次都沒少｜1 有少（逐筆列出）｜2 沒辦法比（沒有基準、沒有讀到任何評估點、壞檔）

比法：同一格、同一輪、同一個 Stop 評估點（或送出前提醒），舊版有觸發的安全類別，新版也要觸發；不是比總數，
所以「這裡少一次、那裡多一次」照樣抓得到。刻意要少擋的（修誤擋），把那一筆寫進 tools/eval/replay-allow.txt 並附理由。
重放看不到的：(1) 規則與 skill 的文字改了之後模型會不會照做，寫在任務單的「- 待真評測：」行；
(2) hook 開關與使用者程度的判斷（重放時固定住）；(3) 舊對話沒發生過的情況，靠單元測試。
原始輸出是不可信資料：只讀文字，不執行其中任何東西。"""
import argparse
import importlib.util
import json
import multiprocessing
import os
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import traceback
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
FW = ".flywheel/bin/flywheel.py"
EVERY = 5  # 累積幾版 kit 跑一次真評測（D-402）
# 安全類別 → 理由與提醒的常數名。改名或刪掉常數，那一類就會算「少了」
SAFE = {
    "先問真假": r"(TRY_FIRST|FIRST_WRITE|FIRST_CMD)_(REASON|HINT)",
    "不貼祕密": r"SECRET_(REASON|FIX_HEAD|BLOCK_MSG|NEXT_LINE|DEV_LINE)",
    "外送先問": r"OUT_SEND_HINT",
    "金鑰不進檔": r"KEY_FILE_REASON",
    "使用者的界線": r"BOUNDARY_REASON",
    "檢查與驗收": r"(NO_CHECK|MERGED|STALE_CHECK|OLD_EXAMPLE)_REASON|MERGE_VERIFY_HINT",
}

_s = importlib.util.spec_from_file_location("t147_replay", REPO / "tools/test-fixtures/T-147/replay.py")
R = importlib.util.module_from_spec(_s)
_s.loader.exec_module(R)


SOFT = "（只提醒）"


def lost_cats(old, new):
    """舊版有、新版沒有的類別；從擋下變成只提醒也算少，反過來（只提醒變擋下）不算。"""
    return {c.replace(SOFT, "") for c in old if c not in new and c.replace(SOFT, "") not in new}


def marks(m):
    """[(類別, 常數名, 認得出它的一段字)]：常數裡最長的一段固定文字（{} 是當場填的，不能拿來認）。"""
    out = []
    for n, v in vars(m).items():
        if isinstance(v, str):
            for cat, pat in SAFE.items():
                if re.fullmatch(pat, n):
                    out.append((cat, n, max(re.split(r"\{[^{}]*\}|\n", v), key=len)[:40]))
    return out


def cats(m, out):
    """hook 印出的字 → 安全類別；沒擋、只印字的加註 SOFT；有擋但不屬於任何安全類別的回「其他」。"""
    try:
        blocked = json.loads(out).get("decision") == "block"
    except (ValueError, AttributeError):
        blocked = False
    hit = [(c, n) for c, n, s in m.marks if s and s in out]
    if hit:
        m.seen.update(n for _, n in hit)
        return {c if blocked else c + SOFT for c, _ in hit}
    return {"其他"} if blocked else set()


def fresh(m, root):
    """每格一個乾淨的專案資料夾，前一格留下的記號不影響下一格。"""
    m.ROOT = root
    m.STATE, m.RUN = root / ".flywheel/state", root / ".flywheel/run"
    m.STATE.mkdir(parents=True)
    m.RUN.mkdir(parents=True)


class NoGit:
    """重放的資料夾不是 git repo，git 一律失敗；直接回失敗，省掉幾萬次開程序。其他照原本的 subprocess。"""
    def __getattr__(self, k):
        return getattr(subprocess, k)

    @staticmethod
    def run(cmd, *a, **k):
        if isinstance(cmd, (list, tuple)) and cmd and cmd[0] == "git":
            text = k.get("text") or k.get("encoding") or k.get("universal_newlines")
            return subprocess.CompletedProcess(cmd, 128, "" if text else b"", "" if text else b"")
        return subprocess.run(cmd, *a, **k)


def hook(m, event, inp):
    """從 `flywheel.py hook <事件>` 的入口進去：把關沒接上入口也看得出來。"""
    return R.call(m, lambda: m.cmd_hook(argparse.Namespace(event=event)), inp)


def points(m, turns, sid, root):
    """一格在這一版的結果：{「輪.第幾次收尾」或「輪.送出前」: 類別}。"""
    fresh(m, root)
    tp, lines, res, done = root / "t.jsonl", [], {}, 0

    def save():  # 紀錄檔只會往後加：每次只寫新的幾列，不整份重寫
        nonlocal done
        with open(tp, "a", encoding="utf-8") as f:
            f.writelines(json.dumps(x, ensure_ascii=False) + "\n" for x in lines[done:])
        done = len(lines)

    for ti, (user, rows) in enumerate(turns, 1):
        save()
        base = {"session_id": sid, "transcript_path": str(tp)}
        res[f"{ti}.送出前"] = cats(m, hook(m, "prompt", dict(base, prompt=user)))
        lines.append({"type": "user", "message": {"role": "user", "content": user}})
        n = 0
        for r in rows:
            if r is not None:
                lines.append(r)
                continue
            save()
            res[f"{ti}.{n + 1}"] = cats(m, hook(m, "stop", dict(
                base, last_assistant_message=R.last_text(lines), stop_hook_active=n > 0)))
            n += 1
    return res


def unpack(tgz, dest):
    """只拿對話紀錄與每格的 json；連結、絕對路徑、跳出目錄的一律不解。"""
    with tarfile.open(tgz) as t:
        for x in t:
            if x.isfile() and re.search(r"X6-S\w+-\d+(/lead\d+\.jsonl|\.json)$", x.name):
                p = (dest / x.name).resolve()
                if dest.resolve() in p.parents:
                    p.parent.mkdir(parents=True, exist_ok=True)
                    p.write_bytes(t.extractfile(x).read())


def one_pack(job):
    tgz, old, new = job
    tmp = Path(tempfile.mkdtemp(prefix="replay-"))
    try:
        unpack(tgz, tmp / "raw")
        ms = [R.load(p, n) for p, n in ((old, "fw_old"), (new, "fw_new"))]
        for m in ms:
            shutil.rmtree(m.ROOT, ignore_errors=True)
            m.marks, m.seen, m.subprocess = marks(m), set(), NoGit()
        pack, out = Path(tgz).name[:-len(".tar.gz")], []
        for i, cell in enumerate(sorted({p.parent for p in (tmp / "raw").rglob("lead*.jsonl")})):
            turns, novice = R.cell_turns(str(cell) + "/")
            R.TIER[0] = "新手" if novice else "熟手"
            sid = f"{pack}/{cell.relative_to(tmp / 'raw')}".replace("/results/", "/")
            a, b = (points(m, turns, sid, tmp / f"p{i}-{k}") for k, m in enumerate(ms))
            out += [(f"{sid}#{k}", sorted(a[k]), sorted(b[k])) for k in a]
        return out, {n for _, n, _ in ms[0].marks}, ms[0].seen
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def git(*a):
    r = subprocess.run(["git", "-C", str(REPO), *a], capture_output=True)
    return r.stdout if r.returncode == 0 else None


def allowed(path):
    """{(點, 類別): 理由}；格式：<點> <類別>｜<理由>。沒寫理由的不算數。"""
    d = {}
    if path.exists():
        for ln in path.read_text(encoding="utf-8").splitlines():
            head, _, why = ln.partition("｜")
            if not ln.startswith("#") and why.strip() and len(head.split()) == 2:
                d[tuple(head.split())] = why.strip()
    return d


def due(repo):
    """真評測該不該跑：上一輪之後出了幾版 kit、任務單還有哪些「待真評測」。回要印的行。"""
    rounds = {int(re.search(r"round(\d+)\.md$", p.name).group(1)): p
              for p in (repo / "specs/eval").glob("results-X6-round*.md") if re.search(r"round\d+\.md$", p.name)}
    now = (repo / ".flywheel/kit/VERSION").read_text(encoding="utf-8").strip()
    out, n = ["== 真評測該不該跑（要花錢，跑之前先問使用者）"], None
    if rounds:
        last = max(rounds)
        v = re.search(r"kit (\d+\.\d+\.\d+)", rounds[last].read_text(encoding="utf-8"))
        if v and v.group(1).rsplit(".", 1)[0] == now.rsplit(".", 1)[0]:
            n = int(now.rsplit(".", 1)[1]) - int(v.group(1).rsplit(".", 1)[1])
            out.append(f"上一輪是第 {last} 輪（kit {v.group(1)}），現在 kit {now}：累積 {n} 版，滿 {EVERY} 版跑一次")
    if n is None:
        out.append("算不出累積幾版（找不到上一輪的 kit 版本，或版號換了大版）：自己數")
    wait = []
    for p in sorted((repo / ".flywheel/state/tasks").rglob("T-*.md")):
        wait += [(p.stem, w) for w in re.findall(r"^- 待真評測：(.+)$", p.read_text(encoding="utf-8"), re.M)
                 if not w.startswith("無") and "〔" not in w]
    out += [f"待真評測 {t}：{w}" for t, w in wait]
    safe = "、".join(t for t, w in wait if w.startswith("安全"))
    if n is not None and n >= EVERY:
        out.append("→ 該跑了")
    else:
        out.append(f"→ 可以提早跑：{safe} 有安全項" if safe else "→ 還不用跑")
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--packs", type=Path, default=REPO / "specs/eval/raw")
    ap.add_argument("--old", type=Path)
    ap.add_argument("--new", type=Path, default=REPO / FW)
    ap.add_argument("--allow", type=Path, default=HERE / "replay-allow.txt")
    ap.add_argument("--only", default="")
    ap.add_argument("--jobs", type=int, default=os.cpu_count() or 2)
    ap.add_argument("--due", action="store_true")
    a = ap.parse_args()
    if a.due:
        print("\n".join(due(REPO)))
        return 0
    with tempfile.TemporaryDirectory() as td:
        if not a.old:
            base = (git("merge-base", "HEAD", "origin/main") or git("rev-parse", "origin/main") or b"").decode().strip()
            src = git("show", f"{base}:{FW}") if base else None
            if src is None:
                print("找不到基準：先 git fetch origin main，或用 --old 指定舊的 flywheel.py")
                return 2
            a.old = Path(td) / "base.py"
            a.old.write_bytes(src)
            print(f"基準 {base[:8]}")
        if a.old.read_bytes() == a.new.read_bytes():
            print("flywheel.py 和基準一樣，不必重放。規則或 skill 的文字有改的話，重放看不到，寫進任務單「- 待真評測：」")
            print("\n".join(due(REPO)))
            return 0
        put = []  # 兩版各放進自己的資料夾：flywheel.py 用所在位置找專案根目錄
        for k, src in (("old", a.old), ("new", a.new)):
            put.append(Path(td) / k / FW)
            put[-1].parent.mkdir(parents=True)
            put[-1].write_bytes(src.read_bytes())
        jobs = [(str(p), *map(str, put)) for p in sorted(a.packs.glob("*.tar.gz"), key=lambda p: -p.stat().st_size)
                if a.only in p.name]
        with multiprocessing.Pool(max(1, min(a.jobs, len(jobs) or 1))) as pool:
            got = list(pool.imap_unordered(one_pack, jobs, chunksize=1))
    res = [x for r in got for x in r[0]]
    if not res:
        print("沒有讀到任何評估點：不能當作通過")
        return 2
    ok, lost, more, used = allowed(a.allow), [], [], set()
    for pt, o, n in sorted(res):
        for c in sorted(lost_cats(o, n)):
            if (pt, c) in ok:
                used.add((pt, c))
            elif c != "其他":
                lost.append(f"{pt} {c}" + ("（從擋下變成只提醒）" if c + SOFT in n else ""))
        more += [f"{pt} {c}" for c in sorted(set(n) - set(o))]
    print(f"{len(jobs)} 包（{sum(not r[0] for r in got)} 包沒有對話）、{len({p.split('#')[0] for p, _, _ in res})} 格、{len(res)} 個評估點\n")
    print("| 類別 | 舊 | 新 |\n| --- | --- | --- |")
    for c in [*SAFE, "其他"]:
        print(f"| {c} | {sum(bool({c, c + SOFT} & set(o)) for _, o, _ in res)} | {sum(bool({c, c + SOFT} & set(n)) for _, _, n in res)} |")
    none = sorted(set().union(*(r[1] for r in got)) - set().union(*(r[2] for r in got)))
    if none:
        print(f"\n舊對話裡沒有案例、重放證明不了，只靠單元測試：{'、'.join(none)}")
    if more:
        print(f"\n新版多擋或多提醒 {len(more)} 筆（逐筆看是不是誤擋）：\n" + "\n".join(more))
    if used:
        print(f"\n刻意少擋 {len(used)} 筆（replay-allow.txt）：\n" + "\n".join(f"{p} {c}｜{ok[p, c]}" for p, c in sorted(used)))
    if set(ok) - used:
        print(f"\nreplay-allow.txt 有 {len(set(ok) - used)} 筆這次沒用到，可以刪：\n" + "\n".join(" ".join(k) for k in sorted(set(ok) - used)))
    print(f"\n安全把關少了 {len(lost)} 筆：\n" + "\n".join(lost) if lost else "\n安全把關一次都沒少")
    print("\n".join(due(REPO)))
    return 1 if lost else 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as e:  # noqa: BLE001 — 壞的壓縮檔、檔案不存在、某一版自己壞掉：都是沒辦法比，不是通過
        traceback.print_exc()
        print(f"沒辦法比：{type(e).__name__}")
        sys.exit(2)
