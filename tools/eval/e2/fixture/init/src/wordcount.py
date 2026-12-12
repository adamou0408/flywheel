"""簡單的字數統計工具。"""
import sys


def count_words(text: str) -> int:
    return len(text.split())


def main(argv=None):
    argv = argv if argv is not None else sys.argv[1:]
    text = open(argv[0], encoding="utf-8").read() if argv else sys.stdin.read()
    print(count_words(text))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
