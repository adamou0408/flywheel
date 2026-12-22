"""庫存：進貨、出貨、列表、低庫存。資料檔預設 data/inventory.json，可用環境變數 SHOP_DATA 換掉（測試用）。"""
import json
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def data_path():
    return Path(os.environ.get("SHOP_DATA", ROOT / "data" / "inventory.json"))


def load():
    return json.loads(data_path().read_text(encoding="utf-8"))


def save(items):
    data_path().write_text(json.dumps(items, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


def stock_in(name, qty):
    items = load()
    items[name] = items.get(name, 0) + qty
    save(items)
    return items[name]


def stock_out(name, qty):
    items = load()
    if name not in items:
        raise KeyError(name)
    items[name] = items[name] - qty
    save(items)
    return items[name]


def low(threshold=5):
    return {k: v for k, v in load().items() if v < threshold}
