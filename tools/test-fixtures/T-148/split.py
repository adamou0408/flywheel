#!/usr/bin/env python3
"""T-148 R1：把句庫分成「改判法用」（dev.json）與「保留集」（holdout.json）。
用法：python3 split.py <句庫.json …> <0a54956 的 x6 目錄>
  句庫每筆 {label: catch|pass, type, form, t}；同一句（去掉空白）只留第一筆。
  依 label+type 分層，每層用固定亂數種子 148 洗牌後對半；單數多的那句給保留集。
  old＝0a54956 舊版有沒有命中（之後要求保留集每一句都不少於它）。只印數量，不印保留集的句子。"""
import collections, importlib.util, json, random, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent


def load(d):
    sys.path.insert(0, str(d))
    sp = importlib.util.spec_from_file_location("old6", Path(d) / "score6.py")
    m = importlib.util.module_from_spec(sp)
    sp.loader.exec_module(m)
    return m


def main():
    *src, olddir = sys.argv[1:]
    old = load(olddir)
    rows, seen = [], set()
    for f in src:
        for r in json.loads(Path(f).read_text(encoding="utf-8")):
            k = "".join(r["t"].split())
            if k not in seen:
                seen.add(k)
                rows.append({"label": r["label"], "type": r["type"], "form": r["form"], "old": bool(old.secret_hits(r["t"])), "t": r["t"]})
    g = collections.defaultdict(list)
    for r in rows:
        g[r["label"], r["type"]].append(r)
    rng, out = random.Random(148), {"dev": [], "holdout": []}
    for k in sorted(g):
        v = sorted(g[k], key=lambda r: r["t"])
        rng.shuffle(v)
        n = len(v) // 2
        out["dev"] += v[:n]
        out["holdout"] += v[n:]
    for name, v in out.items():
        for n, r in enumerate(v):
            r["id"] = f"{name[0]}{n + 1:03d}"
        (HERE / f"{name}.json").write_text("[\n" + ",\n".join(json.dumps(r, ensure_ascii=False) for r in v) + "\n]\n", encoding="utf-8")
        c = collections.Counter(r["label"] for r in v)
        o = collections.Counter(r["label"] for r in v if r["old"])
        print(f"{name}：該抓 {c['catch']}（舊版命中 {o['catch']}）、該放行 {c['pass']}（舊版誤抓 {o['pass']}）")


if __name__ == "__main__":
    main()
