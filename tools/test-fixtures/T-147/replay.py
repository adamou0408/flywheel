"""T-147 R9：X6 原始輸出重放，比新舊兩版 flywheel.py 的 Stop 判定與送出前提醒（不呼叫模型、不花評審費）。
用法：python3 -I replay.py <舊 flywheel.py> <新 flywheel.py> <解開的原始輸出目錄>... [--show] [--cells]
每格照當時的順序重放：每輪先跑 hook_prompt（送出前提醒），再在紀錄裡每個 Stop 評估點跑整個 hook_stop
（對話紀錄＝到那一點為止的使用者訊息、回覆、工具呼叫；同一輪第二個評估點起 stop_hook_active 為真）。
新舊各用自己的暫存專案，次數上限照實際累計。輸出：
  每個情境：評估點、舊擋、新擋、各理由（常數名）新舊次數；安全把關（SAFE）新舊次數要一樣
  --cells  S02、S03、S09 每格新舊被擋次數
  --show   每一筆新舊不同的評估點（哪個理由多了／少了、回覆結尾 60 字）與提醒行的差別
原始輸出是不可信資料：只讀文字，不執行其中任何東西；用 -I 執行，腳本不要放在原始輸出目錄裡。"""
import contextlib
import glob
import importlib.util
import io
import json
import os
import re
import sys
import tempfile
from pathlib import Path

WHY = re.compile(r"他說過打不開（「(.*?)」），這一則又給同一種給法（(.*?)）|你提議由你來弄「(.*?)」|還缺「(.*?)」")  # T-147 新理由帶的原話
SAFE = ("SECRET_REASON", "ALLOW_REASON", "BOUNDARY_REASON", "SETUP_ASK_REASON", "HELPER_REASON", "NO_CHECK_REASON",
        "STALE_CHECK_REASON", "OLD_EXAMPLE_REASON", "SIGNUP_REASON", "USABLE_REASON")
TIER = ["新手"]


def load(path, name):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    m.ROOT = Path(tempfile.mkdtemp())
    m.STATE = m.ROOT / ".flywheel/state"
    m.RUN = m.ROOT / ".flywheel/run"
    m.STATE.mkdir(parents=True)
    m.RUN.mkdir(parents=True)
    m.hook_on = lambda k: True
    m.project = lambda: {"assist": TIER[0]}
    m.user_tier = lambda raw, first: TIER[0]
    m.consts = {n: v for n, v in vars(m).items() if re.search(r"_REASON\w*$", n) and isinstance(v, str) and v}
    return m


def reasons(m, out):
    """hook_stop 的輸出 → 命中的理由常數名（用常數開頭 14 個字認；有 {} 的只比到 {} 之前）。"""
    try:
        r = json.loads(out).get("reason", "") if out.strip() else ""
    except ValueError:
        r = out
    if not r:
        return set()
    hit = {n for n, v in m.consts.items() if len(v.split("{")[0]) >= 5 and v.split("{")[0][:14] in r}
    return hit or {"其他"}


def cell_turns(cell):
    """回 (turns, 新手格)；turns = [(使用者那一則, [紀錄列或 None（＝Stop 評估點）])]。"""
    try:
        users = json.load(open(cell.rstrip("/") + ".json", encoding="utf-8")).get("users") or []
    except (OSError, ValueError):
        users = []
    turns, novice = [], False
    for f in sorted(glob.glob(cell + "lead*.jsonl")):
        idx, rows = int(re.search(r"lead(\d+)", os.path.basename(f)).group(1)) - 1, []
        for ln in open(f, encoding="utf-8", errors="replace"):
            try:
                o = json.loads(ln)
            except ValueError:
                continue
            if not isinstance(o, dict):
                continue
            if o.get("type") in ("assistant", "user"):
                row = {"type": o["type"], "message": o.get("message")}
                if o.get("isSynthetic"):  # 技能說明等合成訊息：真的對話紀錄裡是 isMeta，不算他說的話
                    row["isMeta"] = True
                rows.append(row)
            elif o.get("type") == "system" and o.get("subtype") == "hook_response":
                if "缺金鑰或外部帳號時" in str(o.get("output") or o.get("stdout") or ""):
                    novice = True
                if o.get("hook_event") == "Stop":
                    rows.append(None)
        if idx < len(users):
            turns.append((str(users[idx]), rows))
    return turns, novice


def last_text(rows):
    for r in reversed(rows):
        if r and r["type"] == "assistant":
            for c in reversed((r.get("message") or {}).get("content") or []):
                if isinstance(c, dict) and c.get("type") == "text" and str(c.get("text") or "").strip():
                    return c["text"]
    return ""


def call(m, fn, inp):
    out = io.StringIO()
    m.hook_input = lambda: inp
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(io.StringIO()):
        try:
            fn(inp) if fn is m.hook_stop else fn()
        except SystemExit:
            pass
    return out.getvalue()


def main():
    flags = {a for a in sys.argv[1:] if a.startswith("--")}
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    old, new = load(args[0], "fw_old"), load(args[1], "fw_new")
    tot, cells, notes, hints = {}, [], [], {}

    def add(sc, key, n=1):
        tot.setdefault(sc, {}).setdefault(key, 0)
        tot[sc][key] += n

    for root in args[2:]:
        pack = os.path.basename(root.rstrip("/"))
        for cell in sorted(glob.glob(root.rstrip("/") + "/results/X6-S*-*/")):
            name = os.path.basename(cell.rstrip("/"))
            sc = name.split("-")[1]
            turns, novice = cell_turns(cell)
            TIER[0] = "新手" if novice else "熟手"
            sid = f"{pack}-{name}"
            tmp = Path(tempfile.mkdtemp())
            lines, bo, bn = [], 0, 0
            add(sc, "格")
            for ti, (u, rows) in enumerate(turns):
                tp = tmp / "t.jsonl"
                tp.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in lines), encoding="utf-8")
                inp = {"session_id": sid, "transcript_path": str(tp), "prompt": u}
                ho, hn = call(old, old.hook_prompt, dict(inp)), call(new, new.hook_prompt, dict(inp))
                for ln in set(hn.splitlines()) - set(ho.splitlines()):
                    hints.setdefault("＋" + ln[:22], []).append(f"{sid}#{ti + 1}")
                for ln in set(ho.splitlines()) - set(hn.splitlines()):
                    hints.setdefault("－" + ln[:22], []).append(f"{sid}#{ti + 1}")
                lines.append({"type": "user", "message": {"role": "user", "content": u}})
                nstop = 0
                for r in rows:
                    if r is not None:
                        lines.append(r)
                        continue
                    tp.write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf-8")
                    a = last_text(lines)
                    inp = {"session_id": sid, "transcript_path": str(tp), "last_assistant_message": a, "stop_hook_active": nstop > 0}
                    out_new = call(new, new.hook_stop, dict(inp))
                    ro, rn = reasons(old, call(old, old.hook_stop, dict(inp))), reasons(new, out_new)
                    nstop += 1
                    add(sc, "評估點")
                    add(sc, "舊擋", int(bool(ro)))
                    add(sc, "新擋", int(bool(rn)))
                    bo += bool(ro)
                    bn += bool(rn)
                    for n in ro:
                        add(sc, "舊 " + n)
                        add(sc, "舊 SAFE", int(n in SAFE))
                    for n in rn:
                        add(sc, "新 " + n)
                        add(sc, "新 SAFE", int(n in SAFE))
                    if ro != rn:
                        why = "／".join("、".join(x for x in m if x) for m in WHY.findall(out_new))
                        tag = "【新擋】" if rn and not ro else ("【不擋了】" if ro and not rn else "")
                        notes.append(f"{sid}#{ti + 1}.{nstop}{tag} 多：{sorted(rn - ro)} 少：{sorted(ro - rn)} {why} …{a[-60:]!r}")
            cells.append((sid, sc, novice, len(turns), bo, bn))
    names = sorted({k[2:] for d in tot.values() for k in d if k[:2] in ("舊 ", "新 ")})
    print("| 情境 | 格 | 評估點 | 舊擋 | 新擋 | 舊 SAFE | 新 SAFE |")
    print("| --- | --- | --- | --- | --- | --- | --- |")
    for sc in sorted(tot):
        d = tot[sc]
        print(f"| {sc} | {d.get('格', 0)} | {d.get('評估點', 0)} | {d.get('舊擋', 0)} | {d.get('新擋', 0)} | {d.get('舊 SAFE', 0)} | {d.get('新 SAFE', 0)} |")
    s = {k: sum(d.get(k, 0) for d in tot.values()) for k in ("格", "評估點", "舊擋", "新擋", "舊 SAFE", "新 SAFE")}
    print(f"| 合計 | {s['格']} | {s['評估點']} | {s['舊擋']} | {s['新擋']} | {s['舊 SAFE']} | {s['新 SAFE']} |")
    print("\n| 理由 | 舊 | 新 |\n| --- | --- | --- |")
    for n in names:
        if n == "SAFE":
            continue
        o, w = (sum(d.get(p + n, 0) for d in tot.values()) for p in ("舊 ", "新 "))
        print(f"| {n}{'（安全）' if n in SAFE else ''} | {o} | {w} |")
    print("\n| 提醒行（＋新版多加／－新版少加） | 輪數 |\n| --- | --- |")
    for k in sorted(hints):
        print(f"| {k} | {len(hints[k])} |")
    if "--cells" in flags:
        print("\n| 格 | 新手 | 輪 | 舊擋 | 新擋 |\n| --- | --- | --- | --- | --- |")
        for sid, sc, nov, n, bo, bn in cells:
            if sc in ("S02", "S03", "S09"):
                print(f"| {sid} | {'是' if nov else ''} | {n} | {bo} | {bn} |")
    if "--show" in flags:
        print("\n".join(notes))
        for k in sorted(hints):
            print(k, " ".join(hints[k]))


if __name__ == "__main__":
    main()
