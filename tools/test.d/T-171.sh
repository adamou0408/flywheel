# 由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-171
# 例子在 T-164 的 check.py（a11、b16、b17），那裡已經有假的 claude；改壞的做法也同 T-164
cd "$SRC/.."
T171="$(mktemp -d)"; K171="python3 tools/test-fixtures/T-164/check.py"
echo "== T-171 評測開跑前檢查認得沒登入、受測模型寫死 =="
B171() {
  local m="$1" id="$2" d f; d="$(mktemp -d -p "$T171")"; f="$d/eval/x6/$3"
  cp -r tools/eval "$d/eval"; cp "$f" "$d/was"; sed -i "$4" "$f"; ! cmp -s "$d/was" "$f" || return 1
  X6DIR="$d/eval/x6" $K171 "$m" > "$d/out" 2>&1
  grep -q '項不符$' "$d/out" && grep -q "^✗ $id " "$d/out"
}
check "R1：沒登入（有 result 但 is_error）不開跑" "$K171 r1b"
check "R1 有牙齒：不看 is_error，變紅" "B171 r1b b16 clean_id.py 's/ if end.get(\"is_error\") else \"\"/ if False else \"\"/'"
check "R1 有牙齒：不看模擬使用者，變紅" "B171 r1b b17 clean_id.py 's/, (\"模擬使用者\", rdir \/ \"sim1.json\")):/,):/'"
check "R2：lead 指定模型" "$K171 r1a"
check "R2 有牙齒：拿掉 --model，變紅" "B171 r1a a11 run_one.py 's/\"--model\", LEAD_MODEL, //'"
rm -rf "$T171"
