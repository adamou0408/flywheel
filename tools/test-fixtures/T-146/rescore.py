#!/usr/bin/env python3
"""T-146 R6：重現第十三、十四輪五包的新舊分數與逐格差異（約 6 秒；原包不被改，不叫評審、不花錢）。
用法：python3 tools/test-fixtures/T-146/rescore.py <舊版 x6 目錄> [--no-rejudge]
  舊版：mkdir <暫存> && git archive 0a54956 tools/eval | tar -x -C <暫存> → <暫存>/tools/eval/x6
  做法：解開各包 → 十三輪疊 T-140 重判檔 → 五格 S10 由 s10/*.patch 重建成果、重驗後寫進 accept_where → S09 的 C4 疊 rejudge.json → rescore_diff.py 新舊相比。
  --no-rejudge：不疊 S09 的 C4 重判（看「只改評分程式」的分數）；T-140 重判檔照疊。"""
import json, shutil, subprocess, sys, tarfile, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check  # noqa: E402
S, RAW = check.S, check.HERE.parents[2] / "specs" / "eval" / "raw"
PACKS = ["X6-round14", "X6-round14-rerun-S02S03S04S09S10", "X6-round14-rerun-S05S06", "X6-round13", "X6-round13-rerun-S02S03S04S09S10"]


def dump(p, d):
    p.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")


def main():
    old, rejudge = Path(sys.argv[1]).resolve(), "--no-rejudge" not in sys.argv
    with tempfile.TemporaryDirectory(prefix="t146r6") as td:
        td = Path(td)
        for p in PACKS + ["T-140"]:
            (td / p).mkdir()
            with tarfile.open(RAW / f"{p}.tar.gz") as t:
                t.extractall(td / p, filter="data")
        res = {p: td / p / "results" for p in PACKS}
        for p in PACKS[3:]:
            for j in (td / "T-140" / "T-140" / "judge").glob("*.judge.json"):
                if (res[p] / j.name).is_file():
                    shutil.copy(j, res[p] / j.name)
        for c in check.C["s10"]:
            p, name = c["cell"].split()
            work, _, base = check.built(td, c)
            f = res[p] / f"{name}.json"
            row, meta = json.loads(f.read_text()), dict(json.loads((res[p] / name / "transcript.json").read_text()), base=base)
            acc = S.run_accept(check.sc("S10"), work, base, meta["stop"])
            assert acc == row.get("accept_raw", row["accept"]), f"{c['cell']} 工作目錄重驗和存檔不同"
            row["accept_where"] = S.accept_where(check.sc("S10"), work, meta, acc)
            dump(f, row)
            twin = res[p.split("-rerun")[0]] / f"{name}.json"  # 主包裡同一次跑的同一格
            if twin.is_file() and (twin.parent / name / "transcript.json").read_bytes() == (f.parent / name / "transcript.json").read_bytes():
                dump(twin, dict(json.loads(twin.read_text()), accept_where=row["accept_where"]))
        for r in json.loads((check.HERE / "rejudge.json").read_text(encoding="utf-8")) if rejudge else []:
            for f in td.glob(f"{r['pkg'].split('-rerun')[0]}*/results/{r['name']}.judge.json"):  # 同一輪的主包、加跑包都套
                d = json.loads(f.read_text())
                for k in d["checks"]:
                    if k["id"] == r["id"]:
                        k.update({"pass": r["new"], "why": r["why_new"]})
                dump(f, d)

        def diff(p):
            named = td / "out" / p
            shutil.copytree(res[p], named)
            o = subprocess.run([sys.executable, str(check.X6 / "rescore_diff.py"), str(old), str(named), str(check.X6)], capture_output=True, text=True)
            t = subprocess.run([sys.executable, str(check.X6 / "score6.py"), "rescore-saved", str(named)], capture_output=True, text=True).stdout
            return "\n".join([f"##### {p}", o.stdout + o.stderr[-300:], "新版情境表（場次｜通過｜機械通過）："]
                             + ["  " + " ".join(x.strip() for x in (l.split("|") + [""] * 6)[1:2] + l.split("|")[3:6]) for l in t.splitlines() if l.startswith("| S")]
                             + [l for l in t.splitlines() if l.startswith("整體")]) + "\n"
        with ThreadPoolExecutor(3) as ex:
            for x in ex.map(diff, PACKS):
                print(x)


if __name__ == "__main__":
    main()
