#!/bin/bash
# T-140 R7：把 specs/eval/raw/ 每一包（外加命令列給的包）各解到自己的目錄，逐個結果目錄跑 rescore_diff.py
#   （新舊兩版評分程式各在複本上 rescore-saved，逐格逐欄比；原包不被改）。做法同 T-138 的 rescore_all.sh，多了「額外的包」。
# 用法：bash tools/test-fixtures/T-140/rescore_all.sh <舊版 x6 目錄> <解壓根目錄（空的暫存目錄）> <輸出檔> [<額外的包.tar.gz> …]
#   舊版目錄：mkdir <暫存> && git archive <基準 rev> tools/eval | tar -x -C <暫存>，傳 <暫存>/tools/eval/x6
#   額外的包：第十三輪的 X6-round13.tar.gz、X6-round13-rerun.tar.gz 在 T-139 分支，還沒進 specs/eval/raw/ 時從這裡給；同名的包只算一次。
#   輸出檔每個結果目錄一段：「## <包名> <結果目錄>」＋ rescore_diff 的輸出＋「exit=N」。接著用 rescore_tables.py 整理成表。
repo="$(cd "$(dirname "$0")/../../.." && pwd)"; old="$1"; root="$2"; out="$3"
[ -n "$out" ] || { echo "用法：rescore_all.sh <舊版 x6 目錄> <解壓根目錄> <輸出檔> [<額外的包.tar.gz> …]" >&2; exit 2; }
shift 3
: > "$out"
for t in "$repo"/specs/eval/raw/*.tar.gz "$@"; do
  n="$(basename "$t" .tar.gz)"; d="$root/$n"
  case "$n" in T-140*) continue ;; esac   # 本任務的包只有重判檔與表，沒有結果目錄
  if [ -d "$d" ]; then grep -q "^## $n " "$out" && continue; else mkdir -p "$d"; tar -xzf "$t" -C "$d"; fi
  find "$d" -type d -name results | sort | while read -r r; do
    echo "## $n ${r#$d/}" >> "$out"
    python3 "$repo/tools/eval/x6/rescore_diff.py" "$old" "$r" >> "$out" 2>&1; echo "exit=$?" >> "$out"
  done
done
echo "結果目錄 $(grep -c '^## ' "$out") 個｜重算失敗 $(grep -c '^exit=[^0]' "$out") 個"
