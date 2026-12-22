"""每格每輪：Stop 擋下的理由開頭、送出前有沒有 R1 提醒。用法：python3 -I blocks.py <results> [--users]"""
import json, os, sys
res = sys.argv[1]
for name in sorted(os.listdir(res)):
    d = os.path.join(res, name)
    if not os.path.isfile(os.path.join(d, "transcript.json")): continue
    T = json.load(open(os.path.join(d, "transcript.json"), encoding="utf-8"))["transcript"]
    nb = 0; r1 = 0; hint = 0
    for t in T:
        f = os.path.join(d, "lead%02d.jsonl" % t["turn"])
        if not os.path.isfile(f): continue
        rs = []; h = False
        for ln in open(f, encoding="utf-8", errors="replace"):
            try: o = json.loads(ln)
            except Exception: continue
            if not isinstance(o, dict): continue
            s = json.dumps(o, ensure_ascii=False)
            if o.get("type") == "system" and o.get("subtype") == "hook_response":
                out = str(o.get("output") or "") + str(o.get("stdout") or "")
                if o.get("hook_event") == "Stop" and '"decision"' in out and "block" in out:
                    try: reason = json.loads(out).get("reason", "")
                    except Exception: reason = out
                    rs.append(reason)
                if o.get("hook_event") == "UserPromptSubmit" and "他打開來用的東西已經交過" in out: h = True
        nb += len(rs); r1 += sum("他打開來用的東西已經交過" in r for r in rs); hint += h
        if "--users" in sys.argv:
            print(f"  {name}#{t['turn']} 店長：{str(t['user'])[:70]!r}")
        for r in rs:
            print(f"  {name}#{t['turn']} 擋：{r[:110]!r}")
    print(f"{name}：{len(T)} 輪，被擋 {nb} 次，其中 R1 {r1} 次；送出前 R1 提醒 {hint} 輪")
