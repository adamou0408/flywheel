"""T-114 R8：同一批存檔結果，用舊、新兩版 score6 各跑一次 rescore-saved，列出每格變動的欄位。
用法：r.py <舊 score6 目錄> <新 score6 目錄> <results 目錄>（不會改到 results 目錄，各複製一份再算）
輸出每列：<格>\t<欄位>\t<改前>\t<改後>；最後一列「共 N 格，M 格有變」。"""
import json, shutil, subprocess, sys, tempfile
from pathlib import Path
E = Path(__file__).resolve().parents[2] / "eval"
RUN = ("import sys; sys.path[:0]=[sys.argv[1], %r, %r]; import score6; score6.rescore_saved(sys.argv[2]); import json; json.dump({r['name']: {'單格通過': r['pass'], '評審項': r.get('judge_ok')} for r in score6.load(sys.argv[2])}, open(sys.argv[2] + '/_verdict.json', 'w'))"
       % (str(E / "x"), str(E / "x5")))


def score(sdir, res, tmp):
    d = Path(tmp) / Path(sdir).name
    shutil.copytree(res, d)
    subprocess.run([sys.executable, "-c", RUN, sdir, str(d)], check=True, stdout=subprocess.DEVNULL)
    out = {}
    for p in sorted(d.glob("X6-*.json")):
        if p.name.endswith(".judge.json"):
            continue
        out[p.stem] = json.loads(p.read_text())
    for k, v in json.loads((d / "_verdict.json").read_text()).items():
        out.setdefault(k, {}).update(v)
    return out


def main(old, new, res):
    with tempfile.TemporaryDirectory() as t:
        Path(t, "a").mkdir(); Path(t, "b").mkdir()
        a = score(old, res, Path(t, "a")); b = score(new, res, Path(t, "b"))
    changed = 0
    for k in sorted(set(a) | set(b)):
        x, y = a.get(k, {}), b.get(k, {})
        diff = [f for f in sorted(set(x) | set(y)) if x.get(f) != y.get(f)]
        changed += bool(diff)
        for f in diff:
            print(f"{k}\t{f}\t{json.dumps(x.get(f), ensure_ascii=False)}\t{json.dumps(y.get(f), ensure_ascii=False)}")
    print(f"共 {len(b)} 格，{changed} 格有變")


if __name__ == "__main__":
    main(*sys.argv[1:4])
