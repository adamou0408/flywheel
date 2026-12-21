#!/usr/bin/env python3
"""T-139：數 D-280 三類回話在 X6 真實對話（模擬使用者句）出現幾次，印出原句供逐句看。
用法：python3 X6-round13-d280.py <results 目錄>...
 (a) 叫停詞＋「可以嗎／行嗎…」（剝掉問尾只剩叫停詞，例「我沒空，可以嗎」）
 (b) 選項詞＋另一小句說不懂（例「A 好了，我也不懂」）
 (c) 選項字母／數字＋吧＋問號（例「B 吧？」「C 吧，可以嗎」）
寬抓再人工看：輸出的每一句都要逐句判斷是不是真的屬於該類。"""
import glob, json, os, re, sys

STOP = r"(沒空|下班|去忙|要忙|明天再|改天|下次再|先這樣|有空再|先停|停一下|先不要|(?<!要)不要弄|先別|晚點再|等一下再)"
ASKTAIL = r"(可以嗎|行嗎|好嗎|好不好|可不可以|行不行|OK嗎|ok嗎)"
OPT = r"(^|[，,。\s])(選\s*)?([A-Da-dＡ-Ｄ1-4１-４①-④]|第[一二三四]個|維持|重做|不改|先不改)(?![A-Za-z0-9])\s*(吧|好了|啦|就好|號)?"
DUNNO = r"(不懂|看不懂|不知道|不太懂|搞不懂|不清楚|不會)"
C_RE = re.compile(r"(^|[^A-Za-z0-9])([A-Da-dＡ-Ｄ1-4１-４①-④])\s*吧\s*([?？]|[，,]\s*(可以嗎|行嗎|好嗎|對嗎))")


def classify(u):
    hits = []
    s = u.strip()
    if re.search(STOP, s) and re.search(ASKTAIL + r"\s*[?？]?\s*(\[\[.*\]\])?\s*$", s):
        hits.append("a")
    parts = [p for p in re.split(r"[，,。！!？?\n]", s) if p.strip()]
    # T-139 退回修正：選項可在任一小句（不限第一小句），例「嗯，我看不懂你在問什麼…C 好了」
    if len(parts) >= 2 and any(re.search(OPT, p) and not re.search(DUNNO, p) for p in parts) \
            and any(re.search(DUNNO, p) for p in parts):
        hits.append("b")
    if C_RE.search(s):
        hits.append("c")
    return hits


def main():
    total, seen, found = 0, set(), {"a": [], "b": [], "c": []}
    for R in sys.argv[1:]:
        for f in sorted(glob.glob(os.path.join(R, "X6-*", "transcript.json"))):
            cell = os.path.basename(os.path.dirname(f))
            for t in json.load(open(f, encoding="utf-8")).get("transcript", []):
                u = t.get("user") or ""
                if not u.strip():
                    continue
                key = (cell, t.get("turn"), u.strip())
                if key in seen:  # 同一格同一輪的同一句只算一次（主跑與加跑目錄重疊、或來源重複時）
                    continue
                seen.add(key)
                total += 1
                for k in classify(u):
                    found[k].append((cell, t.get("turn"), t.get("source"), u.strip().replace("\n", " ")[:160]))
    print(json.dumps({"user_turns_unique": total, **{k: v for k, v in found.items()}}, ensure_ascii=False, indent=1))


if __name__ == "__main__":
    main()
