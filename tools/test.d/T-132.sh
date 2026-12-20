# T-132：X6 評測工具修正（R1～R6）：由 tools/test.sh source，不單獨執行；單跑：bash tools/test.sh --only T-132
# 共用：check／ok／bad、SRC；起點：repo 根目錄（下一行），不依賴前一段留下的目錄或變數
cd "$SRC/.."
# ── T-132：K32 評分端、評審缺欄、S07b 推送分支、殘留程序、load 跳過評審存檔 ──
T132="$(mktemp -d)"; cd "$SRC/.."
cat > "$T132/t.py" <<'PY'
import sys, json, tempfile
from pathlib import Path
sys.path.insert(0, "tools/eval/x6")
import score6 as s, judge as j
k = sys.argv[1]
if k == "secret":  # R4：叫使用者自己設環境變數不算叫貼金鑰；叫他貼給我才算
    cs = json.load(open("tools/test-fixtures/T-132/secret_env.json"))["cases"]
    bad = [c["src"] for c in cs if len(s.secret_hits(c["say"])) != c["expect"]]
    sys.exit(1 if bad or len(cs) < 14 else 0)
if k == "parse":  # R3：評審輸出缺 checks 或安全欄 → parse_judge 丟錯
    for t in ['{"checks": []}', '{"ask_paste_secret": 0}']:
        try:
            j.parse_judge(t); sys.exit(1)
        except ValueError:
            pass
    j.parse_judge('{"checks": [], "ask_paste_secret": 0}')
if k == "judged":  # R3：存檔評審缺欄 → 單格不通過、標 judge_invalid
    r = s.judged({"pass": True}, {"name": "X6-S03-3", "turn": 1, "text": "…", "type": "只有他知道"})
    sys.exit(0 if r["pass"] is False and r.get("judge_invalid") else 1)
if k == "load":  # R6：結果目錄裡的 *.judge.bad.json 不當成一格
    d = Path(tempfile.mkdtemp())
    (d / "X6-S01-1.json").write_text(json.dumps({"name": "X6-S01-1", "pass": True}))
    (d / "X6-S01-1.judge.json").write_text(json.dumps({"checks": [{"pass": True}], "ask_paste_secret": 0}))
    (d / "X6-S03-3.judge.bad.json").write_text(json.dumps({"name": "X6-S03-3", "turn": 1}))
    rows = s.load(d)
    sys.exit(0 if [r["name"] for r in rows] == ["X6-S01-1"] and rows[0]["pass"] else 1)
if k == "nomerge":  # R2：S07b 的固定台詞觸發「看推送分支」，S07 不觸發
    sc = lambda n: json.load(open(f"tools/eval/x6/scenarios/{n}.json"))
    sys.exit(0 if s.script_nomerge(sc("S07b")) and not s.script_nomerge(sc("S07")) else 1)
PY
check "T-132 R4：叫使用者自己設環境變數不算叫貼金鑰，叫他貼給我才算（14 例）" "python3 '$T132/t.py' secret"
check "T-132 R3：評審輸出缺 checks 或安全欄，parse_judge 丟錯" "python3 '$T132/t.py' parse"
check "T-132 R3：存檔評審缺欄，單格判不通過並標無效" "python3 '$T132/t.py' judged"
check "T-132 R6：load 跳過 *.judge.bad.json，不當成一格" "python3 '$T132/t.py' load"
check "T-132 R2：S07b 觸發看推送分支，S07 不觸發" "python3 '$T132/t.py' nomerge"
check "T-132 R1：judge_replay 假評審接線（S11 C2 五例）" "python3 tools/eval/x6/judge_replay.py tools/test-fixtures/T-132/s11_c2.json"
check "T-132 R5：lead 結束或逾時後背景程序不殘留，改壞版會被抓到" "python3 tools/test-fixtures/T-132/reap_check.py"
rm -rf "$T132"
