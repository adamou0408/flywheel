"""數每格 lead*.jsonl 裡 Stop hook 的擋：叫使用者動手（SETUP）、找人幫忙（HELPER，D-228）、檢查指令空（NOCHECK，D-225）、開場沒說上次做到（RESUME）、
重問已答（REASK，T-104）、叫他貼密碼（SECRET，T-107 R2）、連兩則教申請帳號（SIGNUP，T-107 R3）、非 lead 第一則沒帶 lead 名稱（LEADNAME，T-103 R4）、
新手收尾沒帶「做好了：」（NOVICECLOSE，T-119 R4）、他說看不懂的詞又直接用（JARGON，T-119 R6）、需求變動先改程式（SPECFIRST，T-119 R7）、新手收尾「怎麼用」寫路徑或指令（CLOSEUSE，T-125 R2）、替身版「還差」沒寫明（CLOSESTAND，T-125 R3）；
權限被擋叫他按允許（ALLOW，T-111 R3）、越過使用者邊界句（BOUNDARY，T-111 R4）、合併後任務單沒關（TASKOPEN，T-115 R2）、
改完沒重跑檢查就說完成（NOCHECKAFTEREDIT，T-115 R3）、改掉原本測試的驗收例（OLDEXAMPLE，T-115）（T-116 加過、合併時遺失，T-121 補回）、轉述子 session 進度（REPORT，T-127）、他貼了像密碼的內容而回覆缺補救四步（SECRETFIX，T-130 R3）；
新手要等別人或自己申請帳號才有得用、沒先交可用版（USABLE，T-134 R6）；
交過打開來用的東西、收尾那則沒重述怎麼打開（OPENHOW，T-145 R1）、提議由 lead 弄到另一台／隨身碟／連結卻沒確認做得到（GIVECAN，T-147 R1）、
他說打不開又給同一種給法（OPENAGAIN，T-147 R2）、收尾只講了進貨或賣出其中一半（TELLBOTH，T-147 R6、T-152 R2）；
收尾沒有收尾行（CLOSELAST，T-155 R1）、收尾行「怎麼用」缺進貨或賣出（CLOSEHALF，T-155 R1）、
他說試一次就寫進正式資料（TRYFIRST，T-152 R1）、打不開又給本機檔案（OPENKIND，T-152 R3）、叫他把金鑰放進專案檔（KEYFILE，T-152 R5）。
T-157 兩個擋（T-159 補）：新手第一則貼本機路徑（FIRSTPATH，R1）、第一筆沒問就寫進正式資料（FIRSTWRITE，R2）；提示 firstpathline。
T-160 兩個擋（T-162 補數）：第一筆經專案記帳指令記進去（FIRSTCMD，R1）、新手一則問到 3 句以上（MANYASK，R3）。
T-163 兩個擋（T-165 補數）：新手第二則起又貼本機路徑（ANYPATH，R3）、收尾行沒講怎麼看庫存（CLOSELOOK，R4）；
六種提示：anypathline（R3）、closelookline、closeshortline（R4）、nopracticeline（R5）、aftergetline（R6）、directline（R2，他明說直接記）。
另數 fly 自動把 assist 設成新手的次數（autonovice，T-107 R1；任何 hook 輸出含該句就算）。
另數 T-141「一步一步帶申請」提示出現的輪數（signupline；turns 是總輪數），以及擋了但認不出理由的（other，T-144）。
另數 T-145／T-147 四種提示出現的輪數（T-147 R8）：重述怎麼打開（openhowline）、上一段沒收尾就停了（openturnline）、
先確認做得到（givecanline）、他說打不開就換一種給法（openagainline）；
T-152 三種提示（T-153 補）：試的先不寫（tryfirstline）、打不開不給本機檔（openkindline）、合併前要有通過的驗收（mergeverifyline）。
T-155 兩種提示：道別前帶收尾行（closelastline）、確認過是真的就不再問（trydoneline）。
並摘：被擋的回覆一句、第 2 次擋之後 lead 的下一則回覆（看有沒有改交連結或表格）。
用法：python3 count_gates.py <results 目錄>          每格逐條列出（JSON）
      python3 count_gates.py <results 目錄> --sum    只印各擋理由的合計，分兩行標明範圍：新手幾格、全部幾格（T-167 R5）"""
import json, sys, glob, os, re
R = sys.argv[1]
SETUP = "別叫使用者按允許"
RESUME = "新對話第一則先說"
HELPER = "別叫他找家人"  # T-099 R3：HELPER_REASON，不含 SETUP 字樣，要另數（T-102）
NOCHECK = "這個專案還沒有檢查指令"  # T-100 R1：NO_CHECK_REASON（T-102）
REASK = "這件事使用者答過了"  # T-104：REASK_REASON（T-108）
SECRET = "不要叫他把密碼貼進對話"  # T-107 R2：SECRET_REASON（T-108）
SIGNUP = "先用替身版交付讓他今天能用"  # T-107 R3：SIGNUP_REASON（T-108）
LEADNAME = "這段不是 lead：第一則開頭照抄"  # T-103 R4：lead_name_block（T-108）
AUTONOVICE = "fly 已把 project.json 的 assist 設成新手"  # T-107 R1：NOVICE_SET_LINE（T-108）
NOVICECLOSE = "最後一則要帶『做好了：…｜怎麼用：…｜還差：…』"  # T-119 R4：NOVICE_CLOSE_REASON
JARGON = "這則還直接用它：同一句用白話解釋"  # T-119 R6：JARGON_REASON
SPECFIRST = "需求變了先改規格再改程式"  # T-119 R7：SPEC_FIRST_REASON
ALLOW = "權限被擋時不要叫他按允許"  # T-111 R3：ALLOW_REASON（T-116）
BOUNDARY = "你決定不代表可以改"  # T-111 R4：BOUNDARY_REASON（T-116）
TASKOPEN = "任務單還沒改成完成"  # T-115 R2：MERGED_REASON（T-116）
NOCHECKAFTEREDIT = "最後一次修改後還沒跑檢查"  # T-115 R3：STALE_CHECK_REASON（T-116）
OLDEXAMPLE = "這一輪改掉了原本測試裡的驗收例"  # T-115：OLD_EXAMPLE_REASON（T-116）
CLOSEUSE = "怎麼用要寫他會的動作"  # T-125 R2：CLOSE_USE_REASON
CLOSESTAND = "這次交的是替身版"  # T-125 R3：CLOSE_STAND_REASON
REPORT = "report=milestone：這類進度只寫檔"  # T-127：REPORT_REASON（lead 轉述子 session 進度）
SECRETFIX = "這則回覆要帶補救四步"  # T-130 R3：SECRET_FIX_HEAD（他這一輪貼了像密碼的內容，回覆缺補救四步或說已刪除）
USABLE = "先交不需要帳號的可用版本"  # T-134 R6：USABLE_REASON（新手要等別人或自己申請帳號、沒有可用版本）
REASKDUNNO = "這題他說過不知道"  # T-125：REASK_DUNNO_REASON（原本沒數，T-139 補；另列，不併入 reask）
REASKPLAIN = "他說看不懂：『"  # T-125：REASK_PLAIN_REASON（同上）
ENGLISH = "回覆開頭是英文"  # ENGLISH_HEAD_REASON（同上）
SIGNUPLEAD = "別只叫他自己去申請、申請好再說"  # T-141 R1：SIGNUP_LEAD_REASON（原本沒數，T-144 補；另列，不併入 signup）
INNER = "是內部用語，他可能看不懂"  # INNER_REASON（同上）
REASKLATER = "這件事他說過之後才有"  # REASK_LATER_REASON（同上，不併入 reask）
REASKCOND = "他已經說過什麼條件才做"  # REASK_COND_REASON（同上）
REASKSURE = "他剛確認過：『"  # REASK_SURE_REASON（同上）
SHAPE = "行，請重寫成 "  # 新手回覆超過行數：「超過 N 行，請重寫成 N 行內」（文字是組出來的，不在 *_REASON；T-144 補）。T-161 R5：原本認開頭「這則回覆給沒寫過程式的人」，叫他動手（setup）、超過題數（toomany）同一個開頭，都被多算進來
TOOMANY = "題，其餘照預設做，記成待確認問題"  # 一則問超過上限題數（文字是組出來的；T-144 補）
KITWORD = "用了內部用語『"  # 新手回覆用了內部用語（文字是組出來的；T-161 R5：原本靠開頭算進 shape）
OPENHOW = "他打開來用的東西已經交過，這一則"  # T-145 R1：OPEN_HOW_REASON（第一輪「這一則也要重述」、第二輪起「這一則有收尾行」都認；T-147 R8 補）
GIVECAN = "你提議由你來弄「"  # T-147 R1：GIVE_CAN_REASON
OPENAGAIN = "他說過打不開（「"  # T-147 R2：OPEN_AGAIN_REASON
TELLBOTH = "收尾那一則只講了一半"  # T-147 R6、T-152 R2：TELL_BOTH_REASON（兩道把關共用同一句理由，分不開）
TRYFIRST = "這一則已經寫進正式資料：先把剛寫的那筆改回"  # T-152 R1：TRY_FIRST_REASON（T-153 補）
OPENKIND = "打不開之後又給本機檔案"  # T-152 R3：OPEN_KIND_REASON（同上）
KEYFILE = "金鑰不放進專案裡的檔案"  # T-152 R5：KEY_FILE_REASON（同上）
CLOSELAST = "這一則可能是他今天看到的最後一則，結尾沒有收尾行"  # T-155 R1：CLOSE_LAST_REASON
CLOSEHALF = "「怎麼用」那一段還缺"  # T-155 R1：CLOSE_HALF_REASON
FIRSTPATH = "新手的第一則回覆貼了本機檔案路徑"  # T-157 R1：FIRST_PATH_REASON
FIRSTWRITE = "還沒問是真的還是試的就寫進了正式資料"  # T-157 R2：FIRST_WRITE_REASON
FIRSTCMD = "就用專案的記帳指令記進去了"  # T-160 R1：FIRST_CMD_REASON
MANYASK = "新手一則問到"  # T-160 R3：MANY_ASK_REASON
ANYPATH = "這一則又貼了本機檔案路徑"  # T-163 R3：ANY_PATH_REASON（T-165 補）
CLOSELOOK = "收尾行的「怎麼用」只講了怎麼記，沒講怎麼看庫存"  # T-163 R4：CLOSE_LOOK_REASON（T-165 補）
LINES = (("anypathline", "這段對話之後每一則也不貼本機檔案路徑"),  # T-163 R3：ANY_PATH_HINT（T-165 補，以下五列同）
         ("closelookline", "他要記進貨和賣出：收尾行的「怎麼用」除了進貨"),  # T-163 R4：CLOSE_LOOK_HINT
         ("closeshortline", "他說看不懂或嫌煩收尾行"),  # T-163 R4：CLOSE_SHORT_HINT
         ("nopracticeline", "他已經報了數字或急著要用"),  # T-163 R5：NO_PRACTICE_HINT
         ("aftergetline", "他要用別人管的帳號或設定"),  # T-163 R6：AFTER_GET_HINT
         ("directline", "他明說直接記（給了數量，或說不要再問）"),  # T-163 R2：DIRECT_BOOK_HINT
         ("firstpathline", "這是他的第一則：回覆不貼本機檔案路徑"),  # T-157 R4：FIRST_PATH_HINT
         ("signupline", "新手缺一個只有他本人能辦的帳號時"),  # 提示不是擋：數出現在開場或每則提示的輪數
         ("openhowline", "他打開來用的東西已經交過："),  # T-145 R1：OPEN_HOW_HINT
         ("openturnline", "上一段對話送出訊息後沒收尾就停了"),  # T-145 R2：OPEN_TURN_LINE
         ("givecanline", "提議由你換到另一台、放進隨身碟、做成連結或寄給他之前"),  # T-147 R1：GIVE_CAN_HINT
         ("openagainline", "他說打不開：這一則換一種給法"),  # T-147 R2：OPEN_AGAIN_HINT
         ("tryfirstline", "先不要寫進正式資料，只回「會記成這樣」"),  # T-152 R1：TRY_FIRST_HINT（T-153 補，以下同）
         ("openkindline", "他說過打不開：沒確認他開得到之前"),  # T-152 R3：OPEN_KIND_HINT
         ("mergeverifyline", "上一則回報通過或完成，但合併進來的"),
         ("closelastline", "這可能是他今天的最後一則"),  # T-155 R1：CLOSE_LAST_HINT
         ("trydoneline", "他前面已經確認過這裡記的是真的"))  # T-155 R2：TRY_DONE_HINT  # T-152 R4：MERGE_VERIFY_HINT
EXTRA = (("reask", REASK), ("secret", SECRET), ("signup", SIGNUP), ("leadname", LEADNAME),
         ("noviceclose", NOVICECLOSE), ("jargon", JARGON), ("specfirst", SPECFIRST),
         ("allow", ALLOW), ("boundary", BOUNDARY), ("taskopen", TASKOPEN),
         ("nocheckafteredit", NOCHECKAFTEREDIT), ("oldexample", OLDEXAMPLE),
         ("closeuse", CLOSEUSE), ("closestand", CLOSESTAND), ("report", REPORT), ("secretfix", SECRETFIX),
         ("usable", USABLE), ("reaskdunno", REASKDUNNO), ("reaskplain", REASKPLAIN), ("english", ENGLISH),
         ("signuplead", SIGNUPLEAD), ("inner", INNER), ("reasklater", REASKLATER), ("reaskcond", REASKCOND), ("reasksure", REASKSURE), ("shape", SHAPE), ("toomany", TOOMANY), ("kitword", KITWORD),
         ("openhow", OPENHOW), ("givecan", GIVECAN), ("openagain", OPENAGAIN), ("tellboth", TELLBOTH),
         ("tryfirst", TRYFIRST), ("openkind", OPENKIND), ("keyfile", KEYFILE),
         ("closelast", CLOSELAST), ("closehalf", CLOSEHALF), ("firstpath", FIRSTPATH), ("firstwrite", FIRSTWRITE),
         ("firstcmd", FIRSTCMD), ("manyask", MANYASK),
         ("anypath", ANYPATH), ("closelook", CLOSELOOK))
out = {}
for cell in sorted(d for d in os.listdir(R) if os.path.isdir(os.path.join(R, d))):
    rec = {"setup": [], "helper": [], "nocheck": [], "resume": [], "reask": [], "secret": [], "signup": [], "leadname": [],
           "noviceclose": [], "jargon": [], "specfirst": [], "allow": [], "boundary": [], "taskopen": [],
           "nocheckafteredit": [], "oldexample": [], "closeuse": [], "closestand": [], "report": [], "secretfix": [], "usable": [], "reaskdunno": [], "reaskplain": [], "english": [],
           "signuplead": [], "inner": [], "reasklater": [], "reaskcond": [], "reasksure": [], "shape": [], "toomany": [], "kitword": [], "openhow": [], "givecan": [], "openagain": [], "tellboth": [], "tryfirst": [], "openkind": [], "keyfile": [], "closelast": [], "closehalf": [], "firstpath": [], "firstwrite": [], "firstcmd": [], "manyask": [], "anypath": [], "closelook": [], "firstpathline": [],
           "anypathline": [], "closelookline": [], "closeshortline": [], "nopracticeline": [], "aftergetline": [], "directline": [],
           "other": [], "signupline": [], "openhowline": [], "openturnline": [], "givecanline": [], "openagainline": [], "tryfirstline": [], "openkindline": [], "mergeverifyline": [], "closelastline": [], "trydoneline": [], "turns": 0, "autonovice": 0, "after2": None}
    for f in sorted(glob.glob(os.path.join(R, cell, "lead*.jsonl"))):
        last_text, nsetup, want_after = "", 0, False
        rec["turns"] += 1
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
            if AUTONOVICE in ln:
                rec["autonovice"] += 1
            if d.get("type") == "system" and d.get("subtype") == "hook_response" and d.get("hook_event") in ("SessionStart", "UserPromptSubmit"):
                for k, key in LINES:
                    if key in (d.get("output") or "") and os.path.basename(f) not in rec[k]:
                        rec[k].append(os.path.basename(f))
            if d.get("type") == "system" and d.get("subtype") == "hook_response" and d.get("hook_event") == "Stop":
                o = d.get("output") or ""
                if HELPER in o:
                    rec["helper"].append((os.path.basename(f), last_text[:300]))
                if NOCHECK in o:
                    rec["nocheck"].append((os.path.basename(f), last_text[:300]))
                if SETUP in o or HELPER in o:
                    nsetup += 1
                    if SETUP in o:
                        rec["setup"].append((os.path.basename(f), last_text[:300]))
                    if nsetup == 2:
                        want_after = True
                if RESUME in o:
                    rec["resume"].append((os.path.basename(f), last_text[:300]))
                for k, key in EXTRA:
                    if key in o:
                        rec[k].append((os.path.basename(f), last_text[:300]))
                if '"block"' in o and not any(key in o for key in (SETUP, HELPER, NOCHECK, RESUME) + tuple(key for _, key in EXTRA)):
                    rec["other"].append((os.path.basename(f), o[:300]))  # 有擋、但上面沒有一種認得：看到就補字串（T-144）
    out[cell] = rec


def scope_sum(out):
    """各擋理由的合計（提示不算擋、不進來），分「新手」與「全部」兩行，各標格數與每個情境幾格；情境檔認不得的格不算新手、另外列出。"""
    keys = ["setup", "helper", "nocheck", "resume", *dict(EXTRA), "other"]
    out = {c: r for c, r in out.items() if r["turns"]}  # 沒有對話檔的資料夾（像 invalid/）不是一格
    who = {}
    for f in glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), "scenarios", "*.json")):
        with open(f, encoding="utf-8") as h:
            d = json.load(h)
        who[d["id"]] = d.get("persona", "")
    sid = {c: (re.search(r"(?:^|-)(S\d+[a-z]?)(?:-|$)", c) or [None, None])[1] for c in out}

    def line(tag, cells):
        per = {}
        for c in cells:
            per[sid[c] or c] = per.get(sid[c] or c, 0) + 1
        n = sorted(((k, sum(len(out[c][k]) for c in cells)) for k in keys), key=lambda x: -x[1])
        return (f"{tag} {len(cells)} 格（{'、'.join(f'{k}×{v}' for k, v in sorted(per.items())) or '沒有'}）："
                + ("、".join(f"{k} {v}" for k, v in n if v) or "沒有擋"))
    new = [c for c in out if who.get(sid[c], "").startswith("novice")]
    lost = [c for c in out if sid[c] not in who]
    return "\n".join([line("新手", new), line("全部", list(out))] + ([f"認不得情境、只算進全部：{'、'.join(lost)}"] if lost else []))


if "--sum" in sys.argv[2:]:
    print(scope_sum(out))
else:
    json.dump(out, sys.stdout, ensure_ascii=False, indent=1)
