#!/usr/bin/env bash
# 清掉外層雲端 session 的 CLAUDE*／CCR_*／AI_AGENT* 變數後執行指令（E3 證實只清幾個不夠）。
# 用法：tools/eval/noenv.sh bash tools/eval/e2/run.sh 5 <輸出目錄>
exec env $(env | grep -oE '^(CLAUDE|CCR_|AI_AGENT)[A-Za-z0-9_]*' | sed 's/^/-u /') "$@"
