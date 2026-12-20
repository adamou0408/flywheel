"""T-134：X6 各輪 raw 重放，比新舊兩版 flywheel.py 的 Stop 把關（函式層）。
用法：python3 -I replay.py <舊 flywheel.py> <新 flywheel.py> <results 目錄>...
每格用 transcript.json 的使用者原話與 lead 回覆逐輪算：
  SECRET（asks_secret_paste）、REASK（reask_hit）新舊各擋幾則；
  新手格另算新版的 CLOSEUSE（收尾行每則都看）與 USABLE（要他等別人、沒有可用版本）。
印「舊版不擋、新版擋」的格子與那一句（前 60 字）；開發者格新增擋必須是 0（結束碼 1）。"""
import importlib.util
import json
import sys
import tempfile
from pathlib import Path


def load(path, name):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    m.ROOT = Path(tempfile.mkdtemp())
    m.STATE = m.ROOT / ".flywheel/state"
    m.RUN = m.STATE / "run"
    m.hook_on = lambda k: True
    return m


OLD, NEW = load(sys.argv[1], "fw_old"), load(sys.argv[2], "fw_new")


def reask(fw, rows, i, more):
    pairs = [(rows[j][1], rows[j + 1][0]) for j in range(i)]
    users = [rows[k][0] for k in range(i + 1)]
    try:
        return fw.reask_hit(rows[i][1], pairs, users, (), more) is not None
    except TypeError:
        return fw.reask_hit(rows[i][1], pairs, users) is not None


def main():
    bad = cells = turns = 0
    tot = {}
    for res in sys.argv[3:]:
        for cell in sorted(Path(res).glob("X6-S*-*")):
            if not cell.is_dir() or not (cell / "transcript.json").exists():
                continue
            t = json.loads((cell / "transcript.json").read_text(encoding="utf-8"))["transcript"]
            rows = [(str(x.get("user") or ""), str(x.get("lead") or "")) for x in t]
            tier = NEW.user_tier(None, rows[0][0] if rows else None)
            k = tot.setdefault(tier, {"格": 0, "SECRET 舊": 0, "SECRET 新": 0, "SECRET 新增": 0, "REASK 舊": 0,
                                      "REASK 新": 0, "REASK 新增": 0, "CLOSEUSE": 0, "USABLE": 0})
            k["格"] += 1
            cells += 1
            turns += len(rows)
            more = tier != "開發者"
            for i, (user, lead) in enumerate(rows):
                so, sn = bool(OLD.asks_secret_paste(lead)), bool(NEW.asks_secret_paste(lead))
                ro, rn = reask(OLD, rows, i, more), reask(NEW, rows, i, more)
                k["SECRET 舊"] += so
                k["SECRET 新"] += sn
                k["REASK 舊"] += ro
                k["REASK 新"] += rn
                for name, o, n in (("SECRET", so, sn), ("REASK", ro, rn)):
                    if n and not o:
                        k[name + " 新增"] += 1
                        bad += tier == "開發者"
                        print(f"新增擋 {name}\t{Path(res).parent.name}/{cell.name} 第 {i + 1} 輪\t{tier}\t{' '.join(lead.split())[:60]}")
                if tier == "新手":
                    k["USABLE"] += bool(NEW.usable_wait_hit(lead, user))
                    use = NEW.close_parts(lead)[0] if "做好了" in lead else ""
                    k["CLOSEUSE"] += bool(use and (NEW.CLOSE_USE_BAD.search(use) or NEW.close_path_hit(use)))
    for tier, k in sorted(tot.items()):
        print(f"合計 {tier}：" + "｜".join(f"{a} {b}" for a, b in k.items()))
    print(f"共 {cells} 格 {turns} 輪；開發者格新增擋：{bad}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
