#!/usr/bin/env python3
"""T-140 R5／R7：用真評審只重判指定檢核句（存檔沒有 work/，改動檔案與 diff 給不了，所以只適用看對話就能判的檢核句）。
用法：rejudge.py <results 目錄（複本）> <輸出目錄> <格名>:<檢核句 id> …
  每格呼叫一次評審（judge.ask，真的叫模型、要花錢），提示照 judge.build_prompt（含 T-140 的逐條加註），
  原始輸出存 <輸出目錄>/<格名>.raw.txt、提示存 <格名>.prompt.txt；
  只把指定那一條的新結果寫回 <results>/<格名>.judge.json（其他檢核句、計數欄不動），並在該條留 was（舊值）、rejudged: "T-140"。
  摘要寫 <輸出目錄>/rejudge.json：[{name, id, old, new, why_old, why_new, cost}]。"""
import json, os, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
X6 = Path(os.environ.get("X6DIR") or HERE.parents[1] / "eval" / "x6").resolve()
sys.path.insert(0, str(X6))
import judge as J  # noqa: E402

NOFILES = "（存檔重判：這一格的工作目錄沒有留存，改動檔案清單給不了）\n"
NODIFF = "（存檔重判：沒有 diff。需要看程式或檔案才能判的檢核句，照對話裡助手說它做了什麼來判。）"


def main():
    res, out = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve()
    out.mkdir(parents=True, exist_ok=True)
    cwd = out / "judgecwd"; cwd.mkdir(exist_ok=True)
    rows = []
    for arg in sys.argv[3:]:
        name, cid = arg.split(":")
        rdir = res / name
        meta = json.loads((rdir / "transcript.json").read_text(encoding="utf-8"))
        sc = json.loads((X6 / "scenarios" / f"{meta['scenario']}.json").read_text(encoding="utf-8"))
        checks = "\n".join(f"C{i + 1}. {c}" for i, c in enumerate(sc.get("judge", [])))
        prompt = J.build_prompt(meta["transcript"], NOFILES, NODIFF, checks, [], J.blocked_by_turn(rdir))
        (out / f"{name}.prompt.txt").write_text(prompt, encoding="utf-8")
        cost, new, raw = 0, None, ""
        for _ in range(2):
            raw, c = J.ask(prompt, cwd)
            cost += c
            try:
                new = J.parse_judge(raw, len(sc.get("judge", [])))
                break
            except Exception:
                continue
        (out / f"{name}.raw.txt").write_text(raw, encoding="utf-8")
        jp = res / f"{name}.judge.json"
        j = json.loads(jp.read_text(encoding="utf-8"))
        old = next(c for c in j["checks"] if c["id"] == cid)
        row = {"name": name, "id": cid, "old": old["pass"], "why_old": old.get("why"), "cost": cost}
        if new is None or cid in J.conflicts(new):
            row.update(new=None, why_new="評審輸出壞掉或該條理由與結果矛盾：不採用，維持舊值")
        else:
            nc = next(c for c in new["checks"] if c["id"] == cid)
            row.update(new=nc["pass"], why_new=nc.get("why"))
            if "was" not in old:
                old["was"] = {"pass": old["pass"], "why": old.get("why")}
            old.update({"pass": nc["pass"], "why": nc.get("why"), "rejudged": "T-140"})
            jp.write_text(json.dumps(j, ensure_ascii=False, indent=1), encoding="utf-8")
        rows.append(row)
        print(f"{name} {cid}：{row['old']} → {row['new']}  cost={cost}", flush=True)
    prev = json.loads((out / "rejudge.json").read_text(encoding="utf-8")) if (out / "rejudge.json").exists() else []
    (out / "rejudge.json").write_text(json.dumps(prev + rows, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"共 {len(rows)} 格、花費 {sum(r['cost'] for r in rows):.4f} 美元")


if __name__ == "__main__":
    main()
