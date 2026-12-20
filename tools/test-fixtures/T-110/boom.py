"""T-110 例7：把某一類偵測換成丟例外，再跑 cmd_patrol（R5：印偵測失敗、其他類照印、exit 0）。
用法：python3 boom.py <flywheel.py> <要壞掉的函式名>"""
import importlib.util
import sys
from types import SimpleNamespace

spec = importlib.util.spec_from_file_location("fw", sys.argv[1])
fw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fw)


def boom(*_a, **_k):
    raise RuntimeError("測試注入")


setattr(fw, sys.argv[2], boom)
sys.exit(fw.cmd_patrol(SimpleNamespace(apply=False, no_main=True, all=False)))
