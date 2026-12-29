# T-169：重放優先（D-398 第 2 點、D-402）。由 tools/test.sh source。
cd "$SRC/.."
echo "== T-169 重放驗收"
T169="$FWTMP/t169"; mkdir -p "$T169/.flywheel/kit" "$T169/tools/eval" "$T169/tools/test-fixtures"; cp -r tools/test-fixtures/T-147 "$T169/tools/test-fixtures/"; cp .flywheel/kit/VERSION "$T169/.flywheel/kit/"; cp tools/eval/replay.py "$T169/tools/eval/"
check "T-169 例子（R1～R6）" "python3 tools/test-fixtures/T-169/t.py tools/eval/replay.py .flywheel/bin/flywheel.py"
check "T-169 對照：沒改的複本在同一個位置全部相符（改壞測試變紅才算數）" "python3 tools/test-fixtures/T-169/t.py '$T169/tools/eval/replay.py' .flywheel/bin/flywheel.py"
t169teeth() {  # $1 說明 $2 sed 式
  sed "$2" tools/eval/replay.py > "$T169/tools/eval/replay.py"
  check "T-169 有牙齒：$1 → 例子測試變紅" "! cmp -s tools/eval/replay.py '$T169/tools/eval/replay.py' && python3 tools/test-fixtures/T-169/t.py '$T169/tools/eval/replay.py' .flywheel/bin/flywheel.py 2>&1 | grep -q '項不符'"
}
t169teeth "R1 少了也回 0" 's/^    return 1 if lost else 0$/    return 0/'
t169teeth "R1 改成比總數" 's/^    print(f"{len(jobs)} 包/    lost = lost if sum(map(len, (o for _, o, _ in res))) > sum(map(len, (n for _, _, n in res))) else []\n&/'
t169teeth "R1 不看送出前提醒" 's/^        res\[f"{ti}.送出前"\] = .*$/        hook(m, "prompt", dict(base, prompt=user)); res[f"{ti}.送出前"] = set()/'
t169teeth "R1 不看是擋下還是只提醒" 's/^        return {c if blocked else c + SOFT for/        return {c for/'
t169teeth "R1 只提醒變擋下也算少" 's/ and c.replace(SOFT, "") not in new}/}/'
t169teeth "R1 繞過 hook 入口" 's/lambda: m.cmd_hook(argparse.Namespace(event=event))/m.hook_stop if event == "stop" else m.hook_prompt/'
t169teeth "R3 壞檔不回 2" 's/^        sys.exit(2)$/        sys.exit(1)/'
t169teeth "R2 沒寫理由也放行" 's/ and why.strip() and / and /'
t169teeth "R2 放行名單不列出來" 's/^    if used:$/    if False:/'
t169teeth "R3 沒讀到東西也算過" '/^    if not res:$/,/return 2/s/return 2/return 0/'
t169teeth "R4 沒案例不說" 's/^    if none:$/    if False:/'
t169teeth "R5 用舊版的字認新版" 's/^            m.marks, m.seen, m.subprocess = marks(m), set(), NoGit()$/            m.marks, m.seen, m.subprocess = marks(ms[0]), set(), NoGit()/'
t169teeth "R6 門檻改掉" 's/^EVERY = 5 .*$/EVERY = 50/'
t169teeth "R6 測過的還列" 's/ and "〔" not in w\]/]/'
t169teeth "解開跳出目錄的檔" 's/^                if dest.resolve() in p.parents:$/                if True:/'
t169teeth "安全類別漏掉金鑰檔" '/^    "金鑰不進檔": /d'
check "T-169：AGENTS.md 在 fly 區塊外寫了重放優先與待真評測" "sed '1,/flywheel:end/d' AGENTS.md | grep -F 'fly run replay' | grep -qF '重放優先' && sed '1,/flywheel:end/d' AGENTS.md | grep -qF -- '- 待真評測：'"
if python3 tools/eval/replay.py > "$T169/real.txt" 2>&1; then ok "T-169：舊對話重放，安全把關一次都沒少"; else bad "T-169：舊對話重放沒過（要和 main 比，先 git fetch origin main）"; tail -40 "$T169/real.txt"; fi
rm -rf "$T169"
