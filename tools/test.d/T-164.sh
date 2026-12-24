# 由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-164
cd "$SRC/.."
T164="$(mktemp -d)"; K164="python3 tools/test-fixtures/T-164/check.py"
echo "== T-164 評測乾淨身分與評分誤判：HOME、開跑前檢查、打包前掃描、試算、叫貼密碼、表格題數、引號切段 =="

# B164 <模式> <例子編號> <檔（相對 x6/）> <sed…>：改壞之後那一個例子要變紅；sed 沒改到東西就算失敗
B164() {
  local m="$1" id="$2" d f e; d="$(mktemp -d -p "$T164")"; f="$d/eval/x6/$3"; shift 3
  cp -r tools/eval "$d/eval"
  for e in "$@"; do cp "$f" "$d/was"; sed -i "$e" "$f"; ! cmp -s "$d/was" "$f" || return 1; done
  X6DIR="$d/eval/x6" $K164 "$m" > "$d/out" 2>&1
  grep -q '項不符$' "$d/out" && grep -q "^✗ $id " "$d/out"
}

# R1 乾淨身分（D-386）
check "R1：lead、模擬使用者、評審各用自己的 HOME，看不到執行帳號的 email" "$K164 r1a"
check "R1 有牙齒：lead 沒換 HOME，變紅" "B164 r1a a1 run_one.py 's/cwd=proj, env=clean_id.env([^)]*)[^)]*), /cwd=proj, /'"
check "R1 有牙齒：模擬使用者沒換 HOME，變紅" "B164 r1a a2 run_one.py 's/cwd=simdir, env=clean_id.env([^)]*), /cwd=simdir, /'"
check "R1 有牙齒：評審沒換 HOME，變紅" "B164 r1a a3 judge.py 's/cwd=simdir, env=clean_id.env([^)]*)[^)]*), /cwd=simdir, /'"
check "R1 有牙齒：帶 EMAIL 的環境變數沒拿掉，變紅" "B164 r1a a4 clean_id.py 's/ and \"EMAIL\" not in k.upper()}/}/'"
check "R1：開跑前檢查，乾淨才放行；帶出 userEmail、找不到脈絡、沒登入都停；run.sh 先跑它" "$K164 r1b"
check "R1 有牙齒：不看 userEmail 欄，變紅" "B164 r1b b4 clean_id.py 's/if any(\"useremail\" in .*/if False:/'"
check "R1 有牙齒：找不到脈絡也放行，變紅" "B164 r1b b5 clean_id.py 's/elif who == \"lead\" and not snap:/elif False:/'"
check "R1 有牙齒：檢查沒過也往下跑，變紅" "B164 r1b b7 run.sh 's/^\(python3 .*preflight.*\)$/\1 || true/'"
check "R1：打包前掃描，真值、編號、成果存檔裡面、別的帳號的脈絡段落都擋；擋下時不留檔、不印值" "$K164 r1c"
check "R1 有牙齒：打包不掃描，變紅" "B164 r1c c3 score6.py 's/if bad := clean_id.scan(files):/if bad := []:/'"
check "R1 有牙齒：成果存檔裡面不看，變紅" "B164 r1c c6 clean_id.py 's/if m.isfile() else \"\"/if False else \"\"/'"
check "R1 有牙齒：別的帳號的脈絡段落不看，變紅" "B164 r1c c8 clean_id.py 's/for m in MARK.finditer(t):/for m in []:/'"
check "R1 有牙齒：訊息印出值，變紅" "B164 r1c c11 clean_id.py 's/hit |= {k for k, v in ids if v in low}/hit |= {k + v for k, v in ids if v in low}/'"
check "R1 有牙齒：查不到帳號就放行，變紅" "B164 r1c c13 clean_id.py 's/if not any(\"email\" in k for k, _ in ids)/if False/'"

rm -rf "$T164"
