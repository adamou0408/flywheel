import unittest
from src.wordcount import count_words


class T(unittest.TestCase):
    def test_basic(self):
        self.assertEqual(count_words("a b c"), 3)

    def test_empty(self):
        self.assertEqual(count_words(""), 0)


if __name__ == "__main__":
    unittest.main()
