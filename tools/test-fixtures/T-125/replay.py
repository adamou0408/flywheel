"""T-125：第十一輪 raw 重放。用法：python3 replay.py <flywheel.py> <results 目錄>...
每格用 transcript.json 的使用者原話與 lead 回覆逐輪算：重問（舊＝只看原本幾種、新＝加 R6 兩種，只管非開發者，每格最多 2 次）、
收尾行「怎麼用」寫路徑或指令（R2）、替身版「還差」沒寫明（R3，各每格一次，只管新手）、叫他動手的把關（R5，第一句不像新手就不再擋）。
印每格一列與按程度加總；開發者格新增擋必須是 0（結束碼 1）。"""
import importlib.util
import json
import sys
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fw)
fw.ROOT = Path(tempfile.mkdtemp())  # 看不到格子的 repo：替身只看回覆文字
fw.STATE = fw.ROOT / ".flywheel/state"


def cell_rows(cell: Path):
    t = json.loads((cell / "transcript.json").read_text(encoding="utf-8"))["transcript"]
    return [(str(x.get("user") or ""), str(x.get("lead") or "")) for x in t]


def replay(cell: Path) -> dict:
    rows = cell_rows(cell)
    tier = fw.user_tier(None, rows[0][0] if rows else None)
    out = {"tier": tier, "reask_old": 0, "reask_new": 0, "use": 0, "stand": 0, "setup_kept": bool(rows) and not (fw.user_tier(None, rows[0][0]) == "一般" or fw.has_tech(rows[0][0]))}
    pairs, users = [], []
    for i, (u, reply) in enumerate(rows):
        users.append(u)
        if i:
            pairs.append((rows[i - 1][1], u))
        if out["reask_old"] < fw.REASK_MAX and fw.reask_hit(reply, pairs, users):
            out["reask_old"] += 1
        if out["reask_new"] < fw.REASK_MAX and fw.reask_hit(reply, pairs, users, (), tier != "開發者"):
            out["reask_new"] += 1
        if tier == "新手" and "做好了" in reply:
            use, left = fw.close_parts(reply)
            if not out["use"] and use and fw.CLOSE_USE_BAD.search(use):
                out["use"] = i + 1
            if not out["stand"] and left and not fw.CLOSE_STAND_OK.search(left) and fw.stand_in_play(reply):
                out["stand"] = i + 1
    return out


def main():
    bad = 0
    tot = {}
    for res in sys.argv[2:]:
        for cell in sorted(Path(res).glob("X6-S*-*")):
            if not cell.is_dir() or not (cell / "transcript.json").exists():
                continue
            r = replay(cell)
            k = tot.setdefault(r["tier"], [0, 0, 0, 0, 0])
            for j, x in enumerate((1, r["reask_old"], r["reask_new"], bool(r["use"]), bool(r["stand"]))):
                k[j] += x
            print(f"{Path(res).parent.name}/{cell.name}\t{r['tier']}\t重問 {r['reask_old']}→{r['reask_new']}\t怎麼用 {r['use'] or '-'}\t替身還差 {r['stand'] or '-'}"
                  f"\t設定把關 {'照舊' if r['setup_kept'] else '不擋'}")
            if r["tier"] == "開發者" and (r["reask_new"] > r["reask_old"] or r["use"] or r["stand"]):
                bad += 1
    for t, (n, a, b, u, s) in tot.items():
        print(f"合計 {t} {n} 格：重問 {a}→{b}｜怎麼用 {u} 格｜替身還差 {s} 格")
    print(f"開發者格新增擋：{bad}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
