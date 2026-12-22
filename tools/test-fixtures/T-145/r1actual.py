"""實跑裡 R1 當時擋下的每一則，拿給另一版 flywheel.py 重判。用法：python3 -I r1actual.py <flywheel.py> <results> <格名前綴>..."""
import importlib.util, json, os, re, sys, tempfile
from pathlib import Path
spec = importlib.util.spec_from_file_location("fw", sys.argv[1]); fw = importlib.util.module_from_spec(spec); spec.loader.exec_module(fw)
TMP = Path(tempfile.mkdtemp()); fw.ROOT = TMP / "proj"; fw.STATE = fw.ROOT / ".flywheel/state"; fw.RUN = fw.ROOT / ".flywheel/run"
fw.STATE.mkdir(parents=True); fw.RUN.mkdir(parents=True)
fw.hook_on = lambda k: True; fw.project = lambda: {"assist": "新手"}; fw.user_tier = lambda raw, first: "新手"
fw.user_heads = lambda p=None: ["幫我做一個東西"]; fw.turn_tools = lambda p: []; fw.session_tools = lambda p: []
fw.written_paths = lambda tools: ["x.html"]; fw.delivered_write = lambda p: True   # 當時真的擋了，代表交付過
res = sys.argv[2]; n = [0]; tot = {}
def tr(turns):
    n[0] += 1; p = TMP / f"t{n[0]}.jsonl"; rows = []
    for i, t in enumerate(turns):
        rows.append({"type": "user", "message": {"role": "user", "content": t}} if i % 2 == 0 else {"type": "assistant", "message": {"content": [{"type": "text", "text": t}]}})
    p.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n", encoding="utf-8"); return str(p)
for name in sorted(os.listdir(res)):
    if not any(name.startswith(p) for p in sys.argv[3:]): continue
    d = os.path.join(res, name)
    if not os.path.isfile(os.path.join(d, "transcript.json")): continue
    T = json.load(open(os.path.join(d, "transcript.json"), encoding="utf-8"))["transcript"]; hist = []
    for t in T:
        f = os.path.join(d, "lead%02d.jsonl" % t["turn"]); last = ""; blocked = []
        if os.path.isfile(f):
            for ln in open(f, encoding="utf-8", errors="replace"):
                try: o = json.loads(ln)
                except Exception: continue
                if not isinstance(o, dict): continue
                if o.get("type") == "assistant":
                    for c in o.get("message", {}).get("content", []):
                        if isinstance(c, dict) and c.get("type") == "text" and str(c.get("text") or "").strip(): last = c["text"]
                if o.get("type") == "system" and o.get("subtype") == "hook_response" and o.get("hook_event") == "Stop" and "他打開來用的東西已經交過" in str(o.get("output") or ""):
                    blocked.append(last)
        for b in blocked:
            turns = hist + [str(t["user"]), b]; n[0] += 1
            r = fw.open_how_block({"session_id": f"s{n[0]}", "transcript_path": tr(turns), "last_assistant_message": b})
            why = ""
            if r is None:
                users = [x for i, x in enumerate(turns) if i % 2 == 0]; said = [x for i, x in enumerate(turns[:-1]) if i % 2 == 1]
                C = getattr(fw, "OPEN_CANT_RE", None); H = getattr(fw, "OPEN_HERE_RE", None); TL = getattr(fw, "OPEN_TELL_RE", None)
                if not re.search(r"做好了\s*[：:]", b): why = "沒有收尾行"
                elif fw.OPEN_SAYS_RE.search(b): why = "這則有說怎麼打開"
                elif TL and TL.search(b): why = "這則有帶數字的例子"
                elif H and H.search(b): why = "這則說不用開"
                elif any(fw.OPEN_DECLINE_RE.search(u) or (C and C.search(u)) for u in users): why = "他說過打不開／不要"
                elif H and any(H.search(a) for a in said): why = "前面回覆說過不用開"
                else: why = "其他"
            key = name.split("-")[1]; a, c = tot.get(key, (0, 0)); tot[key] = (a + 1, c + (1 if r else 0))
            print(f"{name}#{t['turn']} {'仍擋' if r else '不擋：' + why}｜{b[-70:]!r}")
        hist += [str(t["user"]), str(t.get("lead") or last)]
print({k: f"當時擋 {a}、這版仍擋 {c}" for k, (a, c) in tot.items()})
