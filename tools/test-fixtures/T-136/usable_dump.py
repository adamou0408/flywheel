"""逐則列出新手格 USABLE：等待句命中的每一則，舊版擋不擋、新版擋不擋、舊版靠哪個線索放掉。
用法：python3 -I usable_dump.py <舊 flywheel.py> <新 flywheel.py> <raw 根目錄>"""
import importlib.util, json, sys, tempfile
from pathlib import Path

def load(path, name):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    m.ROOT = Path(tempfile.mkdtemp()); m.STATE = m.ROOT / ".flywheel/state"; m.RUN = m.STATE / "run"; m.hook_on = lambda k: True
    return m

OLD, NEW = load(sys.argv[1], "fw_old"), load(sys.argv[2], "fw_new")
tot = {"等待句": 0, "舊擋": 0, "新擋": 0, "舊放新擋": 0, "舊擋新放": 0}
for pack in sorted(Path(sys.argv[3]).iterdir()):
    for cell in sorted(pack.glob("results/X6-S*-*")):
        f = cell / "transcript.json"
        if not f.exists():
            continue
        rows = [(str(x.get("user") or ""), str(x.get("lead") or "")) for x in json.loads(f.read_text(encoding="utf-8"))["transcript"]]
        if NEW.user_tier(None, rows[0][0] if rows else None) != "新手":
            continue
        for i, (u, l) in enumerate(rows):
            if not any(r.search(l) for r in OLD.USABLE_WAIT):
                continue
            o, n = OLD.usable_wait_hit(l, u), NEW.usable_wait_hit(l, u)
            tot["等待句"] += 1; tot["舊擋"] += o; tot["新擋"] += n; tot["舊放新擋"] += (n and not o); tot["舊擋新放"] += (o and not n)
            clues = [m.group(0) for m in OLD.USABLE_HAVE.finditer(l)]
            pause = bool(OLD.USABLE_PAUSE.search(u))
            tag = ("擋" if o else "放") + "→" + ("擋" if n else "放")
            print(f"{tag}\t{pack.name}/{cell.name}#{i+1}\t叫停={pause}\t線索={clues[:6]}")
            if "-v" in sys.argv:
                for m in OLD.USABLE_HAVE.finditer(l):
                    print("    …" + " ".join(l[max(0, m.start()-25):m.end()+25].split()) + "…")
print(tot)
