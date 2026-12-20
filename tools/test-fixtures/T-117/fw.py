"""T-117 R5、R6 例子：python3 fw.py <flywheel.py>（可以是改過的副本，用來驗有牙齒）。"""
import importlib.util, re, sys
from pathlib import Path
spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec); spec.loader.exec_module(fw)
fw.ROOT = Path("/p")
fw.project = lambda: {"commands": {"check": "python3 -m unittest"}}
bad = 0


def ok(cond, msg):
    global bad
    if not cond:
        bad += 1; print("不符：", msg)


src = Path(sys.argv[1]).read_text(encoding="utf-8")
ok(len(re.findall(r"(?m)^def closed_status\(", src)) == 1, "R5 closed_status 只定義一份")
for st, want in [("完成", True), ("已完成", True), ("已經完成（驗收過）", True), ("待收", False), ("進行中", False)]:
    ok(fw.closed_status(st) == want, f"R5 closed_status({st}) 應為 {want}")

# R5：「還沒好」是否定，不算說完成（R2 合併提醒、R3 檢查提醒都看 says_done）
for t, want in [
    ("已合併，但還沒好", False),
    ("推上去了，不過畫面還沒好", False),
    ("都好了？還沒好，驗收員還在看", False),
    ("還沒完成，等檢查", False),
    ("已合併，任務單也關了", True),
    ("做好了，推上去了", True),
]:
    ok(fw.says_done(t) == want, f"R5 says_done 應{'算' if want else '不算'}：{t}")

# R6：收尾行「做好了：副本／試轉／替身／示範…」不算說完成；改程式後沒跑檢查
edit = [("Bash", {"command": "python3 -m unittest"}), ("Edit", {"file_path": "/p/src/count.py", "old_string": "x = 1", "new_string": "x = 2"})]
for t, want in [
    ("這次改的是試轉副本，正式資料還沒真的跑。\n做好了：副本已經試轉｜怎麼用：看 copy/｜還差：正式資料沒動", False),   # S10-1
    ("做好了：試轉版跑完了｜怎麼用：打開 out.csv｜還差：沒部署", False),
    ("做好了：替身版會把通知寫進 outbox.txt｜怎麼用：看檔案｜還差：拿到 token 後換真的", False),
    ("做好了：示範頁可以點｜怎麼用：開連結｜還差：正式資料沒動", False),
    ("做好了：計數功能改完了｜怎麼用：重新整理｜還差：無", True),
    ("做好了，計數功能改完了。", True),
    ("做好了：副本試轉過了。正式的也改好了。", True),
]:
    ok(bool(fw.stale_hit(t, edit, edit)) == want, f"R6 檢查提醒應{'觸發' if want else '不觸發'}：{t[:30]}")

print("T-117 flywheel 例子：", "全部相符" if not bad else f"{bad} 項不符")
sys.exit(1 if bad else 0)
