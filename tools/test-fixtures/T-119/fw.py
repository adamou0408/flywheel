# T-119 例子：R1～R3 每條應擋／不應擋各 ≥3（R4～R8 的把關已依 D-398 刪除，T-168）（真實句子取自 X6 第十輪 raw，見任務單結果區）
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

sys.exit(1 if bad else 0)
