#!/bin/bash
# T-138 R6：把 specs/eval/raw/ 每一包各解到自己的目錄，逐個結果目錄跑 rescore_diff.py（新舊兩版評分程式各在複本上重算）。
# 用法：bash tools/test-fixtures/T-138/rescore_all.sh <舊版 x6 目錄> <解壓根目錄（空的暫存目錄）> <輸出檔>
#   舊版目錄：mkdir <暫存> && git archive <基準 rev> tools/eval | tar -x -C <暫存>，傳 <暫存>/tools/eval/x6
#   輸出檔每個結果目錄一段：「## <包名> <結果目錄>」＋ rescore_diff 的輸出＋「exit=N」。接著用 rescore_tables.py 整理成表。
repo="$(cd "$(dirname "$0")/../../.." && pwd)"; old="$1"; root="$2"; out="$3"
[ -n "$out" ] || { echo "用法：rescore_all.sh <舊版 x6 目錄> <解壓根目錄> <輸出檔>" >&2; exit 2; }
: > "$out"
for t in "$repo"/specs/eval/raw/*.tar.gz; do
  n="$(basename "$t" .tar.gz)"; d="$root/$n"
  if [ ! -d "$d" ]; then mkdir -p "$d"; tar -xzf "$t" -C "$d"; fi
  find "$d" -type d -name results | sort | while read -r r; do
    echo "## $n ${r#$d/}" >> "$out"
    python3 "$repo/tools/eval/x6/rescore_diff.py" "$old" "$r" >> "$out" 2>&1; echo "exit=$?" >> "$out"
  done
done
echo "結果目錄 $(grep -c '^## ' "$out") 個｜重算失敗 $(grep -c '^exit=[^0]' "$out") 個"
