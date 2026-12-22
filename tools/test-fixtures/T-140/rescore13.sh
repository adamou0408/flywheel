#!/bin/bash
# T-140 R7：重現第十三輪新分數。解第十三輪的包 → 疊上 T-140 包裡重判過的評審檔（只有該包有的格）→ 用本分支的評分程式 rescore-saved → 印表。
# 用法：bash tools/test-fixtures/T-140/rescore13.sh <X6-round13.tar.gz 或 X6-round13-rerun.tar.gz> <T-140.tar.gz> <空的暫存目錄> [--no-rejudge]
#   --no-rejudge：不疊重判檔（看「只改評分程式、評審結果照舊」的分數）。
#   輸出：rescore-saved 的每格一行＋情境表＋整體行；再印 cells 表。原包不被改。
repo="$(cd "$(dirname "$0")/../../.." && pwd)"; pack="$1"; mine="$2"; tmp="$3"
[ -n "$tmp" ] || { echo "用法：rescore13.sh <第十三輪的包> <T-140.tar.gz> <空的暫存目錄> [--no-rejudge]" >&2; exit 2; }
mkdir -p "$tmp/pack" "$tmp/mine" || exit 2
tar -xzf "$pack" -C "$tmp/pack" || exit 2
tar -xzf "$mine" -C "$tmp/mine" || exit 2
res="$tmp/pack/results"
if [ "$4" != "--no-rejudge" ]; then
  for j in "$tmp"/mine/T-140/judge/*.judge.json; do
    n="$(basename "$j")"
    [ -f "$res/$n" ] && cp "$j" "$res/$n" && echo "疊上重判檔：$n"
  done
fi
python3 "$repo/tools/eval/x6/score6.py" rescore-saved "$res" || exit 2
echo
python3 "$repo/tools/eval/x6/score6.py" cells "$res"
