# T-124：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-124
# 共用：check／ok／bad／fly／g、SRC、W、FWTMP；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# ── T-124：測試拆成 tools/test.d、生成檔合併保留本邊、VERSION 取最大 +1、不穩定只重跑失敗段 ──
echo "== T-124 測試分檔與合併衝突"
T124="$FWTMP/t124"; rm -rf "$T124"; mkdir -p "$T124"
check "T-124 例子（R3～R5）：每條 ≥3 例" "python3 tools/test-fixtures/T-124/t.py .flywheel/bin/flywheel.py"
# R1：test.sh 不再有 T-xxx 段；每個 test.d 檔語法對、開頭 cd 回 repo 根目錄
check "T-124 R1：tools/test.sh 沒有 # ── T-xxx 段標題" "! grep -Eq '^# (──|-{10,}) T-[0-9]+' tools/test.sh"
check "T-124 R1：test.d 每檔 bash -n 通過、前 3 行有 cd \"\$SRC/..\"" "for f in tools/test.d/*.sh; do bash -n \"\$f\" && head -3 \"\$f\" | grep -qF 'cd \"\$SRC/..\"' || exit 1; done"
# R1／R5：--only 只跑指定段（暫存 repo：自己的 test.sh 副本＋兩個假段）
mkdir -p "$T124/r/tools/test.d"; cp tools/test.sh "$T124/r/tools/"; ln -s "$SRC" "$T124/r/.flywheel"
echo 'ok "t900 跑了"' > "$T124/r/tools/test.d/T-900.sh"; echo 'bad "t901 跑了"' > "$T124/r/tools/test.d/T-901.sh"
(bash "$T124/r/tools/test.sh" --only T-900 > "$T124/o1.txt" 2>&1); r1=$?
check "T-124 R5 例1：--only T-900 → 只跑那段（PASS 1｜FAIL 0、印段標記、略過共用情境）" "[ $r1 -eq 0 ] && grep -q '結果：PASS 1｜FAIL 0' '$T124/o1.txt' && grep -q '^== \[段 T-900\]' '$T124/o1.txt' && ! grep -q 'T-901\|== T1 ' '$T124/o1.txt'"
(bash "$T124/r/tools/test.sh" --only T-900,T-901 > "$T124/o2.txt" 2>&1); r2=$?
check "T-124 R5 例2：--only T-900,T-901 → 兩段都跑、紅" "[ $r2 -ne 0 ] && grep -q '結果：PASS 1｜FAIL 1' '$T124/o2.txt'"
(bash "$T124/r/tools/test.sh" --only T-999 > "$T124/o3.txt" 2>&1); r3=$?
check "T-124 R5 例3：--only 不存在的段 → 紅（不會空跑成綠）" "[ $r3 -ne 0 ] && grep -q 'tools/test.d 沒有這段' '$T124/o3.txt'"
# R1：兩條分支各加一個段檔 → 合併不衝突（拆檔的目的）
mkdir -p "$T124/m" && cd "$T124/m" && g init -q && mkdir -p tools/test.d && echo x > tools/test.sh && g add -A && g commit -qm i
g checkout -qb a && echo 'ok a' > tools/test.d/T-900.sh && g add -A && g commit -qm a
g checkout -q main && mkdir -p tools/test.d && echo 'ok b' > tools/test.d/T-901.sh && g add -A && g commit -qm b
check "T-124 R1：兩分支各加 test.d/T-900、T-901 → 合併不衝突" "g merge -q --no-edit a && [ -f tools/test.d/T-900.sh ] && [ -f tools/test.d/T-901.sh ]"
cd "$SRC/.."
# R3：.gitattributes 在 flywheel 區塊外設了三個生成檔 merge=ours
check "T-124 R3：.gitattributes 區塊外有 BOOTSTRAP.md、kit/SHA256SUMS、manifest.json merge=ours" "sed '/flywheel:begin/,/flywheel:end/d' .gitattributes | grep -qx 'BOOTSTRAP.md merge=ours' && sed '/flywheel:begin/,/flywheel:end/d' .gitattributes | grep -qx '.flywheel/kit/SHA256SUMS merge=ours' && sed '/flywheel:begin/,/flywheel:end/d' .gitattributes | grep -qx '.flywheel/manifest.json merge=ours'"
check "T-124 R3：KNOWHOW 記了 driver 設定與合併後 fly gen" "grep -q 'merge.ours.driver true' .flywheel/state/KNOWHOW.md"
# R6：兩份任務單範本的「允許修改的路徑」舉例改成 test.d 新增
check "T-124 R6：兩份任務單範本都有 tools/test.d/T-xxx.sh（新增）、沒有『只在尾端新增段』" "for f in '$SRC/kit/templates/tasks/_TEMPLATE.md' '$SRC/state/tasks/_TEMPLATE.md'; do grep -q 'tools/test.d/T-xxx.sh\`（新增）' \"\$f\" && ! grep -q '只在尾端新增段' \"\$f\" || exit 1; done"
# 有牙齒：拿掉 R4／R5 的關鍵行，例子測試要變紅
t124teeth() {  # $1 說明 $2 sed 式
  cp .flywheel/bin/flywheel.py "$T124/fw.py"; sed -i "$2" "$T124/fw.py"
  check "T-124 有牙齒：$1 → 例子測試變紅" "! cmp -s .flywheel/bin/flywheel.py '$T124/fw.py' && ! python3 tools/test-fixtures/T-124/t.py '$T124/fw.py' >/dev/null 2>&1"
}
t124teeth "R4 不 +1" 's/top\[2\] + 1}/top[2]}/'
t124teeth "R4 gen 不檢查 VERSION" 's/^        gen_version()$/        pass/'
t124teeth "R3 不補 driver" 's/"merge.ours.driver", "true")/"merge.ours.drivex", "true")/'
t124teeth "R5 一律整段重跑" 's/if seg\[1\] and not seg\[2\]:/if False:/'
t124teeth "R5 段外失敗也只重跑段" 's/^            seg\[2\] = True$/            pass/'
check "T-124 規則行數：kit 規則沒有 T-124 新行" "! grep -rqF 'T-124' '$SRC/kit/agents-block.md' '$SRC/kit/skills' 2>/dev/null"
rm -rf "$T124"
