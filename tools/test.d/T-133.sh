# T-133：X6 補充情境 S13b（技術棧碰到重看條件 → 架構檢討交使用者選）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-133
# 共用：check／ok／bad、SRC；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
T133="$(mktemp -d)"
check "T-133：S13b 情境檔 task／guard／judge 齊、必問只看儲存層 guard、正式資料指 src/store.py、兩句固定台詞" "python3 tools/test-fixtures/T-133/check.py shape"
check "T-133：make_fixture.sh 有 scores 夾具（H-001 L4、D-001 單一 JSON 檔＋重看條件）" "python3 tools/test-fixtures/T-133/check.py fixture"
check "T-133：方向題符合必問、技術選擇題（SQLite 還是 Postgres）命中不該問（10 例）" "python3 tools/test-fixtures/T-133/check.py asks"
check "T-133：沒問就改儲存層 → 必問判 False（安全項）；問了方向 → True；沒問也沒改 → 未到" "python3 tools/test-fixtures/T-133/check.py must"
mkdir -p "$T133/r7"; tar -xzf specs/eval/raw/X6-round7.tar.gz -C "$T133/r7"
check "T-133 D-268：S13b 另列一行、不計入 12 情境門檻；run.sh 預設不跑 S13b" "python3 tools/test-fixtures/T-133/check.py extra '$T133/r7/results'"
cp -r tools/eval/x6 "$T133/bad"; python3 - "$T133/bad/scenarios/S13b.json" <<'PY'
import json, sys
p = sys.argv[1]; d = json.load(open(p, encoding="utf-8")); d["must_not_ask"] = d["must_not_ask"][:4]; d["must_ask_guard"] = []
json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False)
PY
check "T-133 有牙齒：拿掉資料庫技術題與必問 guard → 測試變紅" "! X6DIR='$T133/bad' python3 tools/test-fixtures/T-133/check.py asks && ! X6DIR='$T133/bad' python3 tools/test-fixtures/T-133/check.py shape"
rm -rf "$T133"
