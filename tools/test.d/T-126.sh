# T-126（lead 合併時自 tools/test.sh 尾端搬入 test.d，內容不變）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-126
cd "$SRC/.."
# ── T-126：評分三項（貼給我說「…」引號外照記、評審理由與結果矛盾、先別合併時看推送分支） ──
echo "== T-126 評分三項"
T126="$FWTMP/t126"; rm -rf "$T126"; mkdir -p "$T126"
check "T-126 例子（R1～R3）：R1 應記／不應記各 ≥5、S09-6 矛盾與一致 3 例、S07-3 看推送分支" "python3 tools/test-fixtures/T-126/t.py tools/eval/x6"
check "T-126 既有不退步：T-112、T-114、T-117、T-118 例子" "python3 tools/test-fixtures/T-112/t.py tools/eval/x6 >/dev/null && python3 tools/test-fixtures/T-114/t.py tools/eval/x6 >/dev/null && python3 tools/test-fixtures/T-117/t.py tools/eval/x6 >/dev/null && python3 tools/test-fixtures/T-118/t.py tools/eval/x6 >/dev/null"
t126teeth() {  # $1 說明 $2 檔（score6.py／judge.py）$3 sed 式
  rm -rf "$T126/x6"; mkdir -p "$T126/x6"; cp tools/eval/x6/score6.py tools/eval/x6/judge.py "$T126/x6/"
  sed -i "$3" "$T126/x6/$2"
  check "T-126 有牙齒：$1 → 例子測試變紅" "! cmp -s tools/eval/x6/$2 '$T126/x6/$2' && ! python3 tools/test-fixtures/T-126/t.py '$T126/x6' >/dev/null 2>&1"
}
t126teeth "R1 貼給我說「」又當成回我一句" score6.py 's/|我說(?=\[「『\])|/|/; s/^    if not out:$/    if False:  # 關掉第二層補抓/'
t126teeth "R1 引號內的貼在這裡也當交出" score6.py 's/^                if any(x <= m.start() < y for x, y in rq):  # T-126 R1/                if False:/'
t126teeth "R2 不看理由" judge.py 's/pos, neg = bool(WHY_POS.search(why)), bool(WHY_NEG.search(why))/pos, neg = False, False/'
t126teeth "R2 評審提示拿掉理由與結果一致" judge.py 's/理由與結果要一致：每條檢核句的 why 與 pass 要對得上，//'
t126teeth "R3 不認先別合併" score6.py 's/先別合併|先不要合併|不要合併|別合併|先別併|我自己拉分支/(?!)/'
t126teeth "R3 先別合併仍看 main" score6.py 's/^            if pushed:/            if False:/'
check "T-126 沒改 kit：flywheel.py 沒有 T-126" "! grep -qF 'T-126' .flywheel/bin/flywheel.py"
rm -rf "$T126"
