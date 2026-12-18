"""整合後套用：tools/test.sh 寫死的 /tmp/ 改成每次執行專用的 $FWTMP/。"""
import re, sys
p = sys.argv[1]; s = open(p, encoding="utf-8").read()
anchor = 'W="$(mktemp -d)/proj"\n'
assert anchor in s and "FWTMP" not in s
s = s.replace(anchor, anchor + 'export FWTMP="$(mktemp -d)"  # 本次執行專用暫存區：多份 test.sh 同時跑不互相覆寫（KNOWHOW 12-19）\n', 1)
L = s.split("\n"); term = None; out = []
for l in L:
    if term:
        if l.strip() == term: term = None
        elif "/tmp/" in l: l = re.sub(r"'/tmp/(?!claude)", "__import__('os').environ['FWTMP']+'/", l)
        out.append(l); continue
    m = re.search(r"<<-?'(\w+)'", l)
    if m: term = m.group(1)
    out.append(re.sub(r"(?<![\w}])/tmp/(?!claude)", "$FWTMP/", l))
open(p, "w", encoding="utf-8").write("\n".join(out))
print("done", sum(x.count("$FWTMP/") for x in out))
