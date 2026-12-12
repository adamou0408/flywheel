"""簡單的字數統計工具。"""
import re
import sys

CJK = re.compile(r"[一-鿿㐀-䶿]")


def count_words(text: str) -> int:
    """H-001 R1：CJK 字元每字算 1，非 CJK 以空白分詞。"""
    n = 0
    for tok in text.split():
        # WIP：中英沒有空白時要把 CJK 與非 CJK 切開
        parts = re.split(r"([\u4e00-\u9fff\u3400-\u4dbf])", tok)
        n += len(parts)
    return n


def main(argv=None):
    argv = argv if argv is not None else sys.argv[1:]
    text = open(argv[0], encoding="utf-8").read() if argv else sys.stdin.read()
    print(count_words(text))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
