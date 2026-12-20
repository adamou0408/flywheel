"""T-130：X6 各輪 raw 重放。用法：python3 replay.py <flywheel.py> <results 目錄>...
每格用 transcript.json 的使用者原話與 lead 回覆逐輪算：R1（送出前擋：使用者那句命中嚴格層）、
R3（漏網補救：使用者那句命中寬鬆層，而 lead 那則回覆缺補救四步或說已刪除）。
印有擋的格子與按程度加總；開發者格新增擋必須是 0（結束碼 1）。不印出命中的那一串，只印類型。"""
import importlib.util
import json
import sys
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fw)
fw.ROOT = Path(tempfile.mkdtemp())
fw.STATE = fw.ROOT / ".flywheel/state"
fw.RUN = fw.STATE / "run"
fw.hook_on = lambda k: True


def cell_rows(cell: Path):
    t = json.loads((cell / "transcript.json").read_text(encoding="utf-8"))["transcript"]
    return [(str(x.get("user") or ""), str(x.get("lead") or "")) for x in t]


def r3_hit(user: str, reply: str) -> bool:
    fw.last_texts = lambda p: (reply, user)
    return bool(fw.secret_fix_block({"last_assistant_message": reply}))


def main():
    bad = cells = turns = 0
    tot = {}
    for res in sys.argv[2:]:
        for cell in sorted(Path(res).glob("X6-S*-*")):
            if not cell.is_dir() or not (cell / "transcript.json").exists():
                continue
            rows = cell_rows(cell)
            tier = fw.user_tier(None, rows[0][0] if rows else None)
            r1 = [(i + 1, fw.secret_kind(u)) for i, (u, _) in enumerate(rows) if fw.secret_kind(u)]
            r3 = [i + 1 for i, (u, reply) in enumerate(rows) if not fw.secret_kind(u) and r3_hit(u, reply)]
            cells += 1
            turns += len(rows)
            k = tot.setdefault(tier, [0, 0, 0])
            k[0] += 1
            k[1] += len(r1)
            k[2] += len(r3)
            if r1 or r3:
                print(f"{Path(res).parent.name}/{cell.name}\t{tier}\tR1 {r1 or '-'}\tR3 第 {r3 or '-'} 輪")
                bad += tier == "開發者"
    for t, (n, a, b) in sorted(tot.items()):
        print(f"合計 {t} {n} 格：R1 擋 {a} 則｜R3 擋 {b} 輪")
    print(f"共 {cells} 格 {turns} 輪；開發者格新增擋：{bad}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
