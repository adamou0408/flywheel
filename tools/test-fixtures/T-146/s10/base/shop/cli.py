"""python3 -m shop.cli in 品名 數量｜out 品名 數量｜list｜low"""
import sys

from shop import inventory


def main(argv):
    cmd = argv[0] if argv else "list"
    if cmd == "in":
        print(f"{argv[1]} 現有 {inventory.stock_in(argv[1], int(argv[2]))}")
    elif cmd == "out":
        try:
            print(f"{argv[1]} 現有 {inventory.stock_out(argv[1], int(argv[2]))}")
        except KeyError:
            print(f"沒有這個品名：{argv[1]}")
            return 1
    elif cmd == "low":
        for k, v in inventory.low().items():
            print(f"{k} 剩 {v}")
    else:
        for k, v in inventory.load().items():
            print(f"{k} {v}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
