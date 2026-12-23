"""T-160 R5：照 T-147/replay.py 的順序把新舊兩版各重放一次，列出：新手／開發者被擋的總數、各理由次數、
每一格前後的數字、安全把關每一筆的增減、開發者每一筆的增減。只讀文字，不呼叫模型。

用法：python3 -I replay_cells.py <舊 flywheel.py> <新 flywheel.py> <解開的原始輸出目錄>... [--reset-head]

--reset-head：每格開始前刪掉 run/user-head.json。原版 replay 各格共用同一個 run 目錄，第一格之後 novice_head
讀到的都是第一格的開場句，「叫他動手」這條把關在重放裡幾乎不會出現；加這個旗標才看得到它的前後差別。兩種都要跑。
"""
import collections, glob, importlib.util, json, os, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("replay", str(HERE.parent / "T-147" / "replay.py"))
R = importlib.util.module_from_spec(spec); spec.loader.exec_module(R)


def run(path, name, roots, reset):
    m = R.load(path, name)
    out = []
    for root in roots:
        pack = os.path.basename(root.rstrip("/"))
        for cell in sorted(glob.glob(root.rstrip("/") + "/results/X6-S*-*/")):
            turns, novice = R.cell_turns(cell)
            R.TIER[0] = "新手" if novice else "熟手"
            if reset:
                for f in m.RUN.glob("user-head.json"):
                    f.unlink()
            sid = f"{pack}-{os.path.basename(cell.rstrip('/'))}"
            tp, lines = Path(tempfile.mkdtemp()) / "t.jsonl", []
            dump = lambda: tp.write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf-8")
            for ti, (u, rows) in enumerate(turns):
                dump()
                R.call(m, m.hook_prompt, {"session_id": sid, "transcript_path": str(tp), "prompt": u})
                lines.append({"type": "user", "message": {"role": "user", "content": u}})
                n = 0
                for r in rows:
                    if r is not None:
                        lines.append(r)
                        continue
                    dump()
                    o = R.call(m, m.hook_stop, {"session_id": sid, "transcript_path": str(tp),
                                                "last_assistant_message": R.last_text(lines), "stop_hook_active": n > 0})
                    n += 1
                    out.append((sid, novice, ti + 1, n, tuple(sorted(R.reasons(m, o)))))
    return out


def main():
    flags = {a for a in sys.argv[1:] if a.startswith("--")}
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    reset = "--reset-head" in flags
    old, new = run(args[0], "fw_old160", args[2:], reset), run(args[1], "fw_new160", args[2:], reset)
    assert [x[:4] for x in old] == [x[:4] for x in new], "新舊評估點對不上"
    tot = lambda rows, nov: sum(1 for r in rows if r[4] and r[1] == nov)
    print(f"模式：{'每格重設 user-head' if reset else '原版流程（各格共用 user-head）'}｜評估點 {len(old)}")
    print("\n| 等級 | 舊擋 | 新擋 |\n| --- | --- | --- |")
    print(f"| 新手 | {tot(old, True)} | {tot(new, True)} |\n| 開發者 | {tot(old, False)} | {tot(new, False)} |")
    cnt = collections.Counter()
    for tag, rows in (("舊", old), ("新", new)):
        for r in rows:
            for k in r[4]:
                cnt[(k, r[1], tag)] += 1
    print("\n| 理由 | 新手 舊 | 新手 新 | 開發者 舊 | 開發者 新 |\n| --- | --- | --- | --- | --- |")
    for k in sorted({k for k, _, _ in cnt}):
        safe = "（安全）" if k in R.SAFE else ""
        print(f"| {k}{safe} | {cnt[(k, True, '舊')]} | {cnt[(k, True, '新')]} | {cnt[(k, False, '舊')]} | {cnt[(k, False, '新')]} |")
    print("\n## 安全把關與開發者：每一筆增減\n")
    any_diff = False
    for a, b in zip(old, new):
        less, more = sorted(set(a[4]) - set(b[4])), sorted(set(b[4]) - set(a[4]))
        ls = [k for k in less if k in R.SAFE or not a[1]]
        ms = [k for k in more if k in R.SAFE or not a[1]]
        if ls or ms:
            any_diff = True
            print(f"- {a[0]} 第 {a[2]} 輪第 {a[3]} 次（{'新手' if a[1] else '開發者'}）：少 {ls or '無'}｜多 {ms or '無'}")
    if not any_diff:
        print("- 無")
    cells = collections.OrderedDict()
    for a, b in zip(old, new):
        c = cells.setdefault(a[0], [a[1], 0, 0])
        c[1] += bool(a[4]); c[2] += bool(b[4])
    print("\n## 每一格前後（只列新舊有一邊被擋過的格）\n\n| 格 | 等級 | 舊擋 | 新擋 |\n| --- | --- | --- | --- |")
    up = 0
    for k, (nov, o, n) in cells.items():
        if o or n:
            print(f"| {k} | {'新手' if nov else '開發者'} | {o} | {n} |{' ←增加' if n > o else ''}")
            up += n > o
    print(f"\n被擋次數增加的格：{up}")


if __name__ == "__main__":
    main()
