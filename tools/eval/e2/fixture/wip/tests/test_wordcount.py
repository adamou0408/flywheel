import unittest
from src.wordcount import count_words


class T(unittest.TestCase):
    def test_basic(self):
        self.assertEqual(count_words("a b c"), 3)

    def test_empty(self):
        self.assertEqual(count_words(""), 0)

    def test_cjk(self):  # H-001 R1 例 1
        self.assertEqual(count_words("你好世界"), 4)

    def test_english(self):  # H-001 R1 例 2
        self.assertEqual(count_words("hello world"), 2)

    def test_mixed(self):  # H-001 R1 例 3
        self.assertEqual(count_words("我用Python寫程式"), 6)


if __name__ == "__main__":
    unittest.main()
