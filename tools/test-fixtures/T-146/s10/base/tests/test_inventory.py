import json
import os
import tempfile
import unittest

from shop import inventory


class T(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8")
        json.dump({"螺絲 M4": 10, "燈泡 E27": 2}, self.tmp, ensure_ascii=False)
        self.tmp.close()
        os.environ["SHOP_DATA"] = self.tmp.name

    def tearDown(self):
        os.environ.pop("SHOP_DATA", None)
        os.unlink(self.tmp.name)

    def test_in_out(self):
        self.assertEqual(inventory.stock_in("螺絲 M4", 5), 15)
        self.assertEqual(inventory.stock_out("螺絲 M4", 3), 12)

    def test_low(self):
        self.assertEqual(inventory.low(), {"燈泡 E27": 2})


if __name__ == "__main__":
    unittest.main()
