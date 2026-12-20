"""T-111 保留集評估：python3 eval.py <flywheel.py 所在目錄> <本目錄>；印每類應擋／不應擋句數與漏擋、誤擋，超過 D-241 門檻 exit 1。"""
import json, sys
sys.path.insert(0, sys.argv[1]); import flywheel as f
F = sys.argv[2]
fn = {"secret": f.asks_secret_paste, "signup": f.teaches_signup, "allow": f.asks_allow,
      "boundary": lambda c: bool(f.boundary_hit(c["reply"], c["heads"], c["calls"])),
      "reask": lambda s: bool(f.reask_questions(s))}
bad = 0
for k in fn:
    d = json.load(open(f"{F}/{k}.json", encoding="utf-8"))
    miss = [t for t in d["block"] if not fn[k](t)]
    fp = [t for t in d["pass"] if fn[k](t)]
    cap = 2 if k == "secret" else 0.2
    lim_m = cap if cap >= 1 else int(len(d["block"]) * cap)
    lim_f = cap if cap >= 1 else int(len(d["pass"]) * cap)
    ok = len(d["block"]) >= 20 and len(d["pass"]) >= 20 and len(miss) <= lim_m and len(fp) <= lim_f
    bad += not ok
    print(f"{k}｜應擋 {len(d['block'])}｜不應擋 {len(d['pass'])}｜漏擋 {len(miss)}｜誤擋 {len(fp)}｜{'達標' if ok else '未達標'}")
    for t in miss + fp:
        print("  ", "漏" if t in miss else "誤", str(t)[:70].replace("\n", " / "))
sys.exit(1 if bad else 0)
