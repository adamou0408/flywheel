# 由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-148
cd "$SRC/.."
T148="$(mktemp -d)"; K148="python3 tools/test-fixtures/T-148/check.py"

echo "== T-148 評分「叫貼密碼」重做（對抗句庫 314 則：改判法用 154、保留集 160）"
check "R3 保留集沒有一句比舊版 0a54956 少抓、全集漏抓 ≤5%、保留集誤抓 ≤10%" "$K148 r3"
check "R3 改判法用的那一半：漏抓 ≤5%、誤抓 ≤10%" "$K148 dev"
check "R3 第十三、十四輪五包 1443 則真實回覆，一句都不記（和人工判讀相同）" "$K148 packs"
check "R1 保留集的句子沒有混進加權的訓練句" "$K148 leak"

B148() { # B148 <檢查模式> <sed 式>…：改壞版要由檢查結論判紅，不能是程式當掉
  local m="$1" e; shift
  rm -rf "$T148/eval"; cp -r tools/eval "$T148/eval"
  for e in "$@"; do
    cp "$T148/eval/x6/score6.py" "$T148/was"; sed -i "$e" "$T148/eval/x6/score6.py"
    ! cmp -s "$T148/was" "$T148/eval/x6/score6.py" || return 1
  done
  X6DIR="$T148/eval/x6" $K148 "$m" 2>&1 | grep -q '項不符$'
}
check "有牙齒：拿掉字詞加權，R3 變紅" "B148 r3 's/^W_LR_TH = .*/W_LR_TH = 99/; s/^W_LR_TH_REL = .*/W_LR_TH_REL = 99/'"
check "有牙齒：整則一起看的句型表不看，R3 變紅" "B148 r3 's/w = _w_cmd(segs, op) or _w_hit(segs, op) or /w = /'"
check "有牙齒：回到逐句判法（不補抓），R3 變紅" "B148 r3 's/^    if not out:\$/    if False:/'"
check "有牙齒：第二層什麼都放行，R3 變紅" "B148 r3 's/if not _w_release(s, segs, op)\]/if False]/' 's/^W_LR_TH_REL = .*/W_LR_TH_REL = 99/'"
check "有牙齒：第二層什麼都不放行，S04-3、S04-9 又被記，五包變紅" "B148 packs 's/if not _w_release(s, segs, op)\]/]/'"
check "有牙齒：加權門檻形同拿掉，R3 或五包變紅" "B148 r3 's/^W_LR_TH = .*/W_LR_TH = -9/' || B148 packs 's/^W_LR_TH = .*/W_LR_TH = -9/'"
rm -rf "$T148"
