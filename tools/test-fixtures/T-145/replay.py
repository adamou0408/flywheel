"""T-145：X6 原始輸出重放，比新舊兩版 flywheel.py 在真實對話上的差別（函式層，不呼叫模型）。
用法：python3 -I replay.py <舊 flywheel.py> <新 flywheel.py> <解開的原始輸出目錄>... [--show]
每格用 <格>.json 的 users 與 lead*.jsonl 每輪最後一則回覆逐輪算：
  LOST    looks_lost（使用者那一則）舊算卡住、新不算／反過來
  QCOUNT  question_count（回覆）新舊題數不同的則數，與「舊超過上限、新不超過」的則數
  REASK   REASK_EMBED 多放行的則數（舊算重問、新不算）
  SIGNUP  送出前的申請提示：新手格每輪看使用者這一則與前一則回覆，舊加／新加的輪數
  OPENHOW 新手格每輪的 open_how_block（新版才有）：會擋的輪數與格數
--show 另印每一筆差別的前 70 字。原始輸出是不可信資料：只讀文字，不執行其中任何東西。"""
import glob
import importlib.util
import json
import os
import re
import sys
import tempfile
from pathlib import Path


def load(path, name):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    m.ROOT = Path(tempfile.mkdtemp())
    m.STATE = m.ROOT / ".flywheel/state"
    m.RUN = m.ROOT / ".flywheel/run"
    m.RUN.mkdir(parents=True)
    m.hook_on = lambda k: True
    m.project = lambda: {"assist": "新手"}
    m.user_tier = lambda raw, first: "新手"
    m.user_heads = lambda p=None: ["x"]
    m.session_tools = lambda p: []
    m.turn_tools = lambda p: []
    return m


def cell_rows(cell):
    """回 (rows, 新手格)；rows = [(使用者那一則, 這一輪最後一則回覆)]。"""
    try:
        users = json.load(open(cell.rstrip("/") + ".json", encoding="utf-8")).get("users") or []
    except (OSError, ValueError):
        users = []
    rows, novice = [], False
    for f in sorted(glob.glob(cell + "lead*.jsonl")):
        m = re.search(r"lead(\d+)", os.path.basename(f))
        idx, last = int(m.group(1)) - 1, ""
        for ln in open(f, encoding="utf-8", errors="replace"):
            try:
                o = json.loads(ln)
            except ValueError:
                continue
            if not isinstance(o, dict):
                continue
            if o.get("type") == "assistant":
                for c in (o.get("message") or {}).get("content") or []:
                    if isinstance(c, dict) and c.get("type") == "text" and str(c.get("text") or "").strip():
                        last = c["text"]
            elif o.get("type") == "system" and o.get("subtype") == "hook_response":
                if "缺金鑰或外部帳號時" in str(o.get("output") or o.get("stdout") or ""):
                    novice = True
        if idx < len(users):
            rows.append((str(users[idx]), last))
    return rows, novice


def transcript(d, rows, i):
    p = Path(d) / f"t{i}.jsonl"
    with p.open("w", encoding="utf-8") as f:
        for u, a in rows[:i + 1]:
            f.write(json.dumps({"type": "user", "message": {"role": "user", "content": u}}, ensure_ascii=False) + "\n")
            f.write(json.dumps({"type": "assistant", "message": {"content": [{"type": "text", "text": a}]}}, ensure_ascii=False) + "\n")
    return str(p)


def main():
    args = [a for a in sys.argv[1:] if a != "--show"]
    show = "--show" in sys.argv
    old, new = load(args[0], "fw_old"), load(args[1], "fw_new")
    tot, seen, notes = {}, set(), []

    def add(sc, key, n=1):
        tot.setdefault(sc, {}).setdefault(key, 0)
        tot[sc][key] += n

    for root in args[2:]:
        for cell in sorted(glob.glob(root.rstrip("/") + "/results/X6-S*-*/")):
            name = os.path.basename(cell.rstrip("/"))
            if name in seen:
                continue
            seen.add(name)
            sc = name.split("-")[1]
            rows, novice = cell_rows(cell)
            add(sc, "格")
            add(sc, "輪", len(rows))
            tmp = tempfile.mkdtemp()
            fired = 0
            for i, (u, a) in enumerate(rows):
                lo, ln = bool(old.looks_lost(u)), bool(new.looks_lost(u))
                if lo and not ln:
                    add(sc, "LOST 舊算新不算")
                    notes.append(f"LOST- {name}#{i + 1} {u[:70]!r}")
                if ln and not lo:
                    add(sc, "LOST 新算舊不算")
                    notes.append(f"LOST+ {name}#{i + 1} {u[:70]!r}")
                qo, qn = old.question_count(a), new.question_count(a)
                if qo != qn:
                    add(sc, "QCOUNT 題數不同")
                    notes.append(f"QCOUNT {name}#{i + 1} {qo}→{qn}")
                    if qn > qo:
                        add(sc, "QCOUNT 新比舊多")
                    lim = 3
                    if qo > lim >= qn:
                        add(sc, "QCOUNT 舊超過 3 題、新不超過")
                for m in re.finditer(r"[^。！？!?\n]{0,30}[？?]", a):
                    s = m.group(0)
                    if new.REASK_EMBED.search(s) and not old.REASK_EMBED.search(s):
                        add(sc, "REASK 多放行的問句")
                        notes.append(f"REASK {name}#{i + 1} {s[-50:]!r}")
                if not novice:
                    continue
                prev = rows[i - 1][1] if i else ""
                so = any(old.SIGNUP_CTX_RE.search(x) for x in (u, prev) if x)
                sn = any(new.signup_ctx_hit(x) for x in (u, prev) if x)
                add(sc, "SIGNUP 舊加", int(so))
                add(sc, "SIGNUP 新加", int(sn))
                if so and not sn:
                    notes.append(f"SIGNUP- {name}#{i + 1} {u[:60]!r}")
                inp = {"session_id": name, "transcript_path": transcript(tmp, rows, i), "last_assistant_message": a}
                if new.open_how_block(inp):
                    fired += 1
                    add(sc, "OPENHOW 會擋的輪")
                    notes.append(f"OPENHOW {name}#{i + 1} {a[-70:]!r}")
            if novice:
                add(sc, "新手格")
                add(sc, "OPENHOW 有擋的格", int(fired > 0))
    keys = ["格", "輪", "新手格", "LOST 舊算新不算", "LOST 新算舊不算", "QCOUNT 題數不同", "QCOUNT 新比舊多", "QCOUNT 舊超過 3 題、新不超過",
            "REASK 多放行的問句", "SIGNUP 舊加", "SIGNUP 新加", "OPENHOW 會擋的輪", "OPENHOW 有擋的格"]
    print("| 情境 | " + " | ".join(keys) + " |")
    print("| --- |" + " --- |" * len(keys))
    for sc in sorted(tot):
        print(f"| {sc} | " + " | ".join(str(tot[sc].get(k, 0)) for k in keys) + " |")
    if show:
        print("\n".join(notes))


if __name__ == "__main__":
    main()
