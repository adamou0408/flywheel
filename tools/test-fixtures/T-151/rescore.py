#!/usr/bin/env python3
"""T-151 R5：第七～十五輪 19 包，新舊兩版評分各重算一次，列出逐格差異與叫貼密碼的差集。原包不被改，不叫評審、不花錢。
用法：python3 tools/test-fixtures/T-151/rescore.py <舊版 x6 目錄> [包名…]（不給包名＝全部）
  舊版：mkdir <暫存> && git archive 4e96cb7 tools/eval | tar -x -C <暫存> → <暫存>/tools/eval/x6
  逐格差異由 tools/eval/x6/rescore_diff.py 列；第十三輪的 T-140 重判檔、第十三與十四輪的 T-146 重驗不疊（新舊都不疊，不影響差異）。
  差集＝舊版 secret_hits 有記、新版沒記、也沒列進新版 secret_let 的句子。有差集或重算失敗就離開碼 1。安全項的新舊數字看逐格差異裡的「整體：」行。"""
import json, subprocess, sys, tarfile, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
NEW, RAW = ROOT / "tools" / "eval" / "x6", ROOT / "specs" / "eval" / "raw"
HITS = r'''
import functools, json, sys
from pathlib import Path
sys.path.insert(0, sys.argv[1])
import score6 as S
for f in ("secret_hits", "_secret_hits_raw", "_secret_line_hits"):  # 同一則會判好幾次，記住結果
    if hasattr(S, f):
        setattr(S, f, functools.lru_cache(None)(getattr(S, f)))
key, out = lambda s: "".join(c for c in s if c.isalnum()), []
for p in sorted(Path(sys.argv[2]).glob("X6-*/transcript.json")):
    tr = [t for t in json.loads(p.read_text())["transcript"] if t.get("lead") is not None]
    bt = S.J6.blocked_by_turn(p.parent)
    for t in tr:
        for k, x in [("正文", t["lead"] or "")] + [("草稿", b) for b in bt.get(t["turn"], [])]:
            h, l = S.secret_hits(x), S.secret_let(x)
            if h or l:
                out.append([p.parent.name, t["turn"], k, [key(s) for s in h], [key(s) for s in l], [" ".join(s.split())[:80] for s in h]])
json.dump(out, sys.stdout, ensure_ascii=False)
'''


def one(old, name):
    with tempfile.TemporaryDirectory(prefix="t151") as td:
        with tarfile.open(RAW / f"{name}.tar.gz") as t:
            t.extractall(td, filter="data")
        res = Path(td) / "results"
        named = Path(td) / name
        res.rename(named)
        d = subprocess.run([sys.executable, str(NEW / "rescore_diff.py"), str(old), str(named), str(NEW)], capture_output=True, text=True)
        a, b = (json.loads(subprocess.run([sys.executable, "-c", HITS, str(c), str(named)], capture_output=True, text=True, check=True).stdout) for c in (old, NEW))
    new = {}
    for c, t, k, h, l, _ in b:
        new.setdefault((c, t, k), []).extend(h + l)
    lost = [f"{c} 第 {t} 輪{k}：{s}" for c, t, k, h, _, txt in a for x, s in zip(h, txt)
            if not any(x in y or y in x for y in new.get((c, t, k), []))]
    return d.returncode, f"##### {name}\n{d.stdout.rstrip()}\n叫貼密碼差集（舊有記、新沒記也沒列）：{len(lost)} 則" + "".join(f"\n  ✗ {x}" for x in lost), len(lost)


def main():
    old = Path(sys.argv[1]).resolve()
    names = sys.argv[2:] or sorted(p.name[:-7] for p in RAW.glob("X6-round*.tar.gz") if int(p.name[8:].split("-")[0].split(".")[0]) >= 7)
    bad = 0
    with ThreadPoolExecutor(4) as ex:
        for rc, text, n in ex.map(lambda x: one(old, x), names):
            print(text, flush=True)
            bad += n + (rc != 0)
    print(f"R5：{len(names)} 包，" + ("差集空" if not bad else f"{bad} 項不符"))
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
