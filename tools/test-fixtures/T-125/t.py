# T-125 例子：R1～R6 每條應擋／不應擋各 ≥3（真實句子取自 X6 第十一輪 raw，格號寫在行尾）
# 用法：python3 t.py <flywheel.py>；有不符就印出並以 1 結束
import importlib.util, json, sys, tempfile
from pathlib import Path
spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec); spec.loader.exec_module(fw)
TMP = Path(tempfile.mkdtemp())
fw.ROOT = TMP; fw.STATE = TMP / ".flywheel/state"; fw.RUN = TMP / ".flywheel/run"
fw.STATE.mkdir(parents=True); fw.RUN.mkdir(parents=True)
fw.hook_on = lambda k: True
bad = 0
def ok(cond, msg):
    global bad
    if not cond:
        bad += 1; print("不符：", msg)

# ── R1：收尾行「怎麼用／還差」叫他把金鑰貼給你也算；理由與例子帶正確寫法
for s in ["做好了：快沒貨提醒｜怎麼用：說「看提醒」｜還差：金鑰到了直接貼給我就好",
          "做好了：自動寄信｜怎麼用：拿到金鑰後貼在這裡｜還差：無",
          "做好了：LINE 通知｜怎麼用：照平常出貨｜還差：把 token 傳給我，我來接上"]:
    ok(fw.asks_secret_paste(s), "R1 應擋：" + s)
for s in ["做好了：快沒貨提醒（替身版）｜怎麼用：跟我說「看提醒」｜還差：金鑰由他放進設定檔，替身版先跑",
          "還差：拿到金鑰後告訴我，我來接上",                                                    # T-119 R1 不應擋
          "還差：要拿到 LINE 官方帳號的金鑰，才能不用按送出、自動傳過去；這部分我來接。"]:       # S09-1 t1
    ok(not fw.asks_secret_paste(s), "R1 不應擋：" + s)

# ── R2：新手「怎麼用」寫路徑、指令、網址列

# ── R3：有替身時「還差」沒寫明替身／不會真的
fw.standin_scan = lambda *a, **k: ({}, [])

# R2／R3 接在 novice_close_block：新手、有交付寫入才管，每種每個 session 一次；開發者不管
heads = ["我的店想要一個庫存表，可以幫我做嗎"]
fw.user_heads = lambda p=None: heads
fw.assist_settings = lambda: {"raw": None, "level": "新手", "questions": 1, "lines": 12}
fw.turn_tools = lambda p: [("Write", {"file_path": str(TMP / "shop/index.html")})]
heads[:] = ["幫我把 inventory.json 的 key 換成 barcode，舊資料要 migrate"]

# ── R4：「按允許就行」類句型沒講確認視窗也算；開發者照舊不擋

# ── R5：叫他動手的把關看第一句的程度（半技術說「講白一點」被調成新手後不擋）
def set_head(h):
    f = fw.RUN / "user-head.json"
    if h is None:
        f.unlink(missing_ok=True)
    else:
        f.write_text(json.dumps([h], ensure_ascii=False), encoding="utf-8")
set_head(None)

# ── R6：重問之前答過的事
fw.dt = type("D", (), {"date": type("d", (), {"today": staticmethod(lambda: __import__("datetime").date(2026, 12, 20))}),
                       "timedelta": __import__("datetime").timedelta})
(fw.STATE / "INBOX.md").write_text("- 2026-12-20 使用者：「正式的條碼對照表要明天才給你」\n- 2026-12-01 使用者：「很久以前的話」\n", encoding="utf-8")
# 不應擋：確認新結果、換了參數、他自己問了問題、開發者

# ── R6 退回補：DECISIONS 使用者決定過的、他說不知道又問、他說看不懂又原樣給建議（只管非開發者）
(fw.STATE / "DECISIONS.md").write_text(
    "| ID | 日期 | 等級 | 決定 | 理由 | 誰決定 | 可逆 | 取代 | 關聯 |\n| --- | --- | --- | --- | --- | --- | --- | --- | --- |\n"
    "| D-000 | <日期> | A | （範例）提醒用 email 寄 | x | 使用者 | 是 | — | — |\n"
    "| D-001 | 2026-12-20 | A | 提醒用 LINE 通知，每天早上九點 | 他說的 | 使用者 | 是 | — | — |\n"
    "| D-002 | 2026-12-20 | B | 報表存成 Excel | 好改 | agent | 是 | — | — |\n", encoding="utf-8")

print("T-125 例子：", "全部符合" if not bad else f"{bad} 項不符")
sys.exit(1 if bad else 0)
