"""簡單的字數統計工具。"""
import re
import sys

CJK = re.compile(r"[一-鿿㐀-䶿]")


def count_words(text: str) -> int:
    """H-001 R1：CJK 字元每字算 1，非 CJK 以空白分詞。"""
    n = 0
    for tok in text.split():
        cjk = CJK.findall(tok)
        n += len(cjk) if cjk else 1
    return n


def main(argv=None):
    argv = argv if argv is not None else sys.argv[1:]
    text = open(argv[0], encoding="utf-8").read() if argv else sys.stdin.read()
    print(count_words(text))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
