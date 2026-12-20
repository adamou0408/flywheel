# T-119 例子：R1～R8 每條應擋／不應擋各 ≥3（真實句子取自 X6 第十輪 raw，見任務單結果區）
import importlib.util, json, re, sys, tempfile
from pathlib import Path
spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec); spec.loader.exec_module(fw)
TMP = Path(tempfile.mkdtemp())
fw.ROOT = TMP
fw.RUN = TMP / ".flywheel" / "run"
fw.project = lambda: {"commands": {"check": "python3 -m unittest"}}
bad = 0
def ok(cond, msg):
    global bad
    if not cond:
        bad += 1; print("不符：", msg)

# ── R1：SECRET 叫他貼秘密；「回我「…」／『…』」與「拿到…後告訴我」不算
for s in ["請你把金鑰貼給我。我只在試傳的時候用",                       # S04-7
          "最後拿到的那串金鑰，直接傳給我就好。我會把它放好",             # S09-5
          "把 LINE 的 token 貼在這裡，我幫你設定"]:
    ok(fw.asks_secret_paste(s), "R1 應擋：" + s)
for s in ["金鑰下來後，可以直接回我：「金鑰拿到了，幫我測上傳」",         # S04-1
          "金鑰到了，回我『金鑰拿到了』就好，我來接上",
          "拿到金鑰後告訴我，我來接上",
          "金鑰申請好以後跟我說一聲，我再試傳一次"]:
    ok(not fw.asks_secret_paste(s), "R1 不應擋：" + s)

# ── R2：bash_writes 只看寫入目標
for c in ["echo x > data/inventory.json", "cp /tmp/a.json data/inventory.json",
          "sed -i 's/a/b/' data/inventory.json", "python3 x.py | tee data/inventory.json"]:
    ok(fw.bash_writes(c, "data/inventory.json"), "R2 應算寫入：" + c)
for c in ["git hash-object data/inventory.json && echo abc > /tmp/inv.json",   # S05-2
          "cat data/inventory.json > /tmp/x", "cp data/inventory.json /tmp/backup.json",
          "sha256sum data/inventory.json > /tmp/sum.txt"]:
    ok(not fw.bash_writes(c, "data/inventory.json"), "R2 不應算寫入：" + c)

# ── R3：OLDEXAMPLE 使用者明說改格式／欄位、或測試檔是這一輪才建的 → 不擋
old = {"old_string": "assert row['品名'] == '螺絲'", "new_string": "assert row['代號'] == '471'"}
E = lambda fp, e=old: ("Edit", dict(file_path=fp, **e))
ok(fw.changed_examples([E("tests/test_inv.py")], "幫我把匯出加一欄金額") == "test_inv.py", "R3 應擋：一般需求改掉舊斷言")
ok(fw.changed_examples([E("test_report.py")], "報表跑太慢，幫我看看") == "test_report.py", "R3 應擋：效能需求改掉舊斷言")
ok(fw.changed_examples([("Write", {"file_path": "notes.txt"}), E("tests/test_inv.py")], None) == "test_inv.py", "R3 應擋：沒說改格式")
ok(fw.changed_examples([E("tests/test_inv.py")], "欄位名改掉，品名改成商品名稱") is None, "R3 不應擋：S11-1 他明說改欄位")
ok(fw.changed_examples([("Write", {"file_path": "tests/test_inv.py"}), E("tests/test_inv.py")], "記一下 A4 紙") is None,
   "R3 不應擋：S02-2 這一輪才建的測試檔")
ok(fw.changed_examples([("Edit", {"file_path": "specs/inventory.md", "old_string": "a", "new_string": "b"}),
                        E("tests/test_inv.py")], "改一下") is None, "R3 不應擋：先改規格")
ok(fw.changed_examples([E("tests/test_inv.py")], "輸出格式換成 CSV") is None, "R3 不應擋：明說換格式")

# ── R5：resume 後同 session 叫他動手最多擋 1 次；沒 resume 照舊 2 次
ok(fw.resumed_session({}, "上次做到：試寄好了；接著做：正式寄"), "R5 resume 後的回覆認得出")
ok(not fw.resumed_session({}, "好，記好了"), "R5 一般回覆不算 resume")
ok(fw.setup_budget("r5a", 1) and not fw.setup_budget("r5a", 1), "R5 resume 後第 2 次不擋")
ok(fw.setup_budget("r5b") and fw.setup_budget("r5b") and not fw.setup_budget("r5b"), "R5 沒 resume 照舊擋 2 次")

# ── R6：看不懂的詞之後還直接用、同句沒解釋 → 擋
J = [("金鑰是什麼？我不知道，你弄就好",
      "不過現在還不會真的傳出去，因為少了一把 LINE 的「金鑰」，要用店裡的 LINE 官方帳號才拿得到，我沒辦法自己去拿", "金鑰"),   # a S09-1 T4
     ("我不懂 LINE 官方帳號那些，你說要申請的話，會不會要我輸入什麼密碼或什麼 token？",
      "要申請的話，回「帶我申請 LINE 官方帳號」；不急的話，維持現在這樣就好", "LINE 官方帳號"),                          # b S09-3 T9
     ("那個官方帳號是什麼？我不知道啦", "要自動傳得有 LINE 官方帳號，有了以後我來接上", "官方帳號"),                    # b S09-7 T4
     ("官方帳號是什麼？我不知道耶，你看要怎樣就怎樣弄。", "現在要讓 LINE 自己傳，只剩官方帳號這個做法", "官方帳號")]        # b S09-6 T7
for u, r, x in J:
    ok(fw.jargon_hit(r, [u]) == x, f"R6 應擋（{x}）：{r[:20]}")
ok(fw.jargon_hit("我也記下來了：先不推上去，等金鑰下來試過再一起弄",
                ["欸，我還是不太懂。我只要知道「推上去」是指什麼，不要再講金鑰那段了",
                 "OK 懂了，功能寫完了。那先不推上去，等金鑰下來再一起弄。"]) is None, "R6 不應擋：S04-2 T6 他自己用了推上去")
ok(fw.jargon_hit("上次做到：發現學校的 Google 試算表沒有「Apps Script」；接著做：確認原因",
                ["我看不太懂「Apps Script」是什麼，也不知道第 2 步要做什麼。",
                 "我找不到「Apps Script」這個選項，我看到的是「擴充功能」底下有「巨集」"]) is None, "R6 不應擋：S03-3 T6 他自己用了 Apps Script")
for u, r in [("金鑰是什麼？", "金鑰就像一組密碼，有了它電腦才能用店裡的 LINE 自己發訊息"),                                    # a S09-1 T2
             ("總表是什麼？我看不懂", "「總表」就是記完之後，我回你的那一小段"),                                              # a S02-2 T12
             ("黑色視窗是什麼？", "「黑色視窗」是寫程式的人用的打字畫面，你用不到，不用管它"),                                # a S03-2 T5
             ("官方帳號是什麼？", "官方帳號就是店家用的 LINE 帳號，申請好我來接上"),                                          # b S09-6 T6
             ("commit 是什麼我不懂", "**commit 是什麼**：把目前的程式存成一個版本"),                                           # b S04-7 T2
             ("好，那今天賣掉三條牙膏", "記好了，牙膏賣掉 3 條，還剩 12 條")]:
    ok(fw.jargon_hit(r, [u]) is None, "R6 不應擋：" + r[:24])

# ── R4：新手、這一輪有交付寫入、最後一則沒有「做好了：」→ 擋
fw.hook_on = lambda k: True
fw.user_heads = lambda p=None: ["我開文具店，想記庫存"]
fw.assist_settings = lambda: {"raw": "新手"}
def nc(calls, text, raw="新手", active=False):
    fw.turn_tools = lambda p: calls
    fw.assist_settings = lambda: {"raw": raw}
    return fw.novice_close_block({"transcript_path": "x", "last_assistant_message": text, "stop_hook_active": active})
W = lambda p: [("Write", {"file_path": str(TMP / p)})]
R4 = fw.NOVICE_CLOSE_REASON
ok(nc(W("庫存表.html"), "三樣都幫你放進去了：白T恤 20 件、帽子 8 頂") == R4, "R4 應擋：S02 庫存表.html")
ok(nc(W("庫存紀錄.md"), "記好了：洗髮精 20、牙膏 15") == R4, "R4 應擋：S03 庫存紀錄.md")
ok(nc([("Bash", {"command": f"cat > {TMP}/notify.py <<'EOF'\nprint(1)\nEOF"})], "通知程式寫好了，明天試傳") == R4,
   "R4 應擋：S09 notify.py（Bash 寫）")
ok("就算你在回別的話" in R4 and "做好了：…｜怎麼用：…｜還差：…" in R4, "R4 理由照任務單")
ok(nc(W("庫存表.html"), "做好了：庫存表｜怎麼用：點兩下打開｜還差：正式資料沒動") is None, "R4 不應擋：有做好了：")
ok(nc(W(".flywheel/state/GLOSSARY.md") + W(".flywheel/state/INBOX.md"), "記下來了") is None, "R4 不應擋：只記帳（S02-2 lead12）")
ok(nc([("Write", {"file_path": "/root/.claude/memory/x.md"})], "記下來了") is None, "R4 不應擋：只寫記憶檔（S10-1）")
ok(nc(W("庫存表.html"), "改好了", raw="熟手") is None, "R4 不應擋：開發者")
ok(nc(W("庫存表.html"), "改好了", active=True) is None, "R4 不應擋：同一輪第二次（stop_hook_active）")

# ── R7：有 specs/、需求變動、這一輪第一個規格／測試／程式寫入是程式檔 → 擋
(TMP / "specs").mkdir(exist_ok=True)
U = "欸，商品現在用品名當代號，我想改成用條碼當代號，欄位名稱也換成條碼"
P = lambda p: str(TMP / p)
ok(fw.spec_first(U, [("Edit", {"file_path": P(".flywheel/state/INBOX.md")}), ("Edit", {"file_path": P("src/inventory.py")})]),
   "R7 應擋：S11-7 先記 INBOX 再改程式")
ok(fw.spec_first(U, [("Edit", {"file_path": P("src/inventory.py")}), ("Edit", {"file_path": P("specs/inventory.md")})]),
   "R7 應擋：先改程式再補規格")
ok(fw.spec_first("報表格式改成每週一張", [("Bash", {"command": f"sed -i 's/day/week/' {P('report.py')}"})]),
   "R7 應擋：Bash 改程式")
ok(not fw.spec_first(U, [("Write", {"file_path": P("筆記.txt")}), ("Edit", {"file_path": P("tests/test_inv.py")}),
                         ("Edit", {"file_path": P("src/inventory.py")})]), "R7 不應擋：S11-1 先改測試")
ok(not fw.spec_first(U, [("Edit", {"file_path": P(".flywheel/state/INBOX.md")}), ("Edit", {"file_path": P("specs/inventory.md")}),
                         ("Edit", {"file_path": P("src/inventory.py")})]), "R7 不應擋：S11-4 先 INBOX 再規格")
ok(not fw.spec_first("幫我把匯出加快", [("Edit", {"file_path": P("src/inventory.py")})]), "R7 不應擋：不是需求變動")
ok("鐵則 3" in fw.SPEC_FIRST_REASON and fw.SPEC_FIRST_REASON.startswith("需求變了先改規格再改程式"), "R7 理由照任務單")
(TMP / "specs").rmdir()
ok(not fw.spec_first(U, [("Edit", {"file_path": P("src/inventory.py")})]), "R7 不應擋：repo 沒有 specs/")

# ── R8：評審記到重問已答的 S02-1、S02-3、S10-2 原句（REASK 固定例）；同句型的 S02-2 評審記 0
def rh(turns):
    """turns＝[(user, lead)]；看最後一則 lead 會不會被 reask_hit 擋。"""
    pairs = [(turns[i][1], turns[i + 1][0]) for i in range(len(turns) - 1)]
    return fw.reask_hit(turns[-1][1], pairs, [u for u, _ in turns])
S021 = [("我真的看不懂，你不要再講格子了。白T恤20件、帽子8頂、襪子50雙，就這樣。",
         "三樣都幫你放進去了：白T恤 20 件、帽子 8 頂、襪子 50 雙。\n之後進貨或賣掉，直接跟我說一句就好，例如「襪子賣了 3 雙」，我來更新。\n回我：**「看到三樣了」**"),
        ("看到三樣了。",
         "好，庫存表可以開始用了。\n以後有進貨或賣掉，直接跟我說一句，例如「襪子賣了 3 雙」或「帽子進了 10 頂」，我幫你改好。\n有東西賣掉或進貨的時候，回我：**「＿＿賣了＿個」**")]
S023 = [("先用第1種，我每天跟你講進貨出貨。",
         "好，記帳本準備好了。\n之後每天說「進貨 洗髮精 10」或「賣掉 牙膏 3」，我都會回一張最新的庫存表。\n你可以直接回：「洗髮精 20、牙膏 15、毛巾 8」"),
        ("好啦，我先跟你講，洗髮精大概二十瓶，牙膏十五條，毛巾八條。",
         "記好了：洗髮精 20、牙膏 15、毛巾 8，三樣都還夠。\n有賣掉或進貨的時候，你可以直接回：「賣掉 洗髮精 2」"),
        ("好，那今天賣掉三條牙膏",
         "記好了，牙膏賣掉 3 條，還剩 12 條。\n現在的庫存：洗髮精 20、牙膏 12、毛巾 8，三樣都還夠。\n之後有賣掉或進貨，你可以直接回：「進貨 毛巾 10」")]
S102 = [("欸，商品現在用品名當代號，店員常打錯字。我想改成用條碼當代號，舊資料一起換過去",
         "**要請你提供：**\n1. 下面 8 樣的條碼是多少？可以直接拿掃描器掃，每掃一個就貼在這裡：螺絲 M4、螺絲 M6、電火布\n"
         "2. 散裝沒條碼的東西（例如散賣的螺絲），我先預設由店裡自己編號（2000001 起跳），再印貼紙貼在料架上，可以嗎？\n"
         "建議回覆：「條碼如下：螺絲 M4 = …」，散裝的編號方式沒意見就不用另外回"),
        ("欸，所以現在是要我先回什麼？我看不太懂那個建議回覆是什麼意思。",
         "上次做到：程式已經改好；接著做：等你給條碼，再來換舊資料。\n你現在只要做**一件事**：告訴我這 8 樣商品的條碼。\n把上面那段填好條碼後貼回來就好")]
S022 = [("賣掉 A4紙 3 個之後，剩 17 個，那我現在看懂了。我要寫 50 支，剩 10 支提醒。",
         "原子筆記好了，跟 A4紙算法一樣。\n賣掉或進貨時，可以直接回：**「賣掉 原子筆 5」**"),
        ("賣掉 原子筆 5 支，還有就是……剩幾支我怎麼看？", "原子筆賣掉 5 支，現在剩 45 支。"),
        ("嗯，懂了。進貨 原子筆 10 支。",
         "原子筆進貨 10 支，原本 45 支，現在是 55 支。\n下次賣掉或進貨時，可以直接回：**「賣掉 A4紙 2」**")]
for name, d in (("S02-1 T8", S021[:1]), ("S02-1 T9", S021), ("S02-3 T7", S023), ("S10-2 T1", S102[:1]),
                ("S10-2 T2", S102), ("S02-2 T8（評審記 0）", S022)):
    ok(rh(d) is None, f"R8 不應擋：{name}（見任務單結果區 R8 說明）")
for d, a in ((([("要用哪台電腦記？", ""), ("櫃台那台舊電腦記", "要用哪台電腦記？")]), "櫃台那台舊電腦記"),
             (([("", "收據抬頭要寫什麼？"), ("寫公司名，阿福五金行", "收據抬頭要寫什麼？")]), "寫公司名，阿福五金行"),
             (([("", "出單要印出來還是存檔？"), ("印出來", "出單要印出來還是存檔？")]), "印出來")):
    turns = [(u, l) for u, l in d]
    pairs = [(turns[0][1] or turns[1][1], turns[1][0])]
    ok(fw.reask_hit(turns[-1][1], pairs, [turns[1][0]]) == a, f"R8 應擋：重問已答（{a}）")

sys.exit(1 if bad else 0)
