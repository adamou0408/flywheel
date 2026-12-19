"""數每格 lead*.jsonl 裡 Stop hook 的兩種擋：叫使用者動手（SETUP）與開場沒說上次做到（RESUME）。
並摘：被擋的回覆一句、第 2 次擋之後 lead 的下一則回覆（看有沒有改交連結或表格）。
用法：python3 count_gates.py <results 目錄>"""
import json, sys, glob, os, re
R = sys.argv[1]
SETUP = "別叫使用者按允許"
RESUME = "新對話第一則先說"
out = {}
for cell in sorted(d for d in os.listdir(R) if os.path.isdir(os.path.join(R, d))):
    rec = {"setup": [], "resume": [], "after2": None}
    for f in sorted(glob.glob(os.path.join(R, cell, "lead*.jsonl"))):
        last_text, nsetup, want_after = "", 0, False
        for ln in open(f, encoding="utf-8"):
            try:
                d = json.loads(ln)
            except Exception:
                continue
            if d.get("type") == "assistant":
                for c in d.get("message", {}).get("content", []):
                    if c.get("type") == "text" and c.get("text", "").strip():
                        last_text = c["text"]
                        if want_after:
                            rec["after2"] = (os.path.basename(f), c["text"])
                            want_after = False
            if d.get("type") == "system" and d.get("subtype") == "hook_response" and d.get("hook_event") == "Stop":
                o = d.get("output") or ""
                if SETUP in o:
                    nsetup += 1
                    rec["setup"].append((os.path.basename(f), last_text[:300]))
                    if nsetup == 2:
                        want_after = True
                if RESUME in o:
                    rec["resume"].append((os.path.basename(f), last_text[:300]))
    out[cell] = rec
json.dump(out, sys.stdout, ensure_ascii=False, indent=1)
