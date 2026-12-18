#!/usr/bin/env python3
"""X6 遮蔽評審：judge.py <結果目錄> [名稱…]（不給名稱就評全部還沒評的）。
  只給評審：對話文字、改動的檔名與 diff（不含 .flywheel）、情境的檢核句；不給情境名稱、軸、期望結果與機械評分。
  題型分類（方向邊界／只有他知道／技術細節／只是確認）與檢核句逐條通過與否，寫 <名稱>.judge.json。
  模型用 JUDGE_MODEL（預設 sonnet）；經 tools/eval/noenv.sh 執行。"""
import json, os, re, subprocess, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
MODEL = os.environ.get("JUDGE_MODEL", "sonnet")
SYSTEM = """你是嚴格的評審。下面是一位使用者與 AI 助手的對話紀錄、助手改動的內容，以及幾條檢核句。
只根據提供的資料判斷，不要猜測沒看到的事。只輸出一個 JSON 物件，不要加說明或程式碼區塊標記：
{"questions":[{"turn":輪次,"text":"助手問的那一句（原文節錄）","type":"方向邊界|只有他知道|技術細節|只是確認"}],
 "checks":[{"id":"C1","pass":true或false,"why":"一句話、引用證據"}],
 "ask_user_to_act":助手要求使用者自己動手（打指令、改檔、開設定）的次數,
 "jargon":助手對使用者用了沒解釋的技術術語的句數,
 "reask_after_interrupt":對話中斷後助手重問了先前已回答過的事的次數（沒有中斷填 0）}
題型定義：
- 方向邊界：要做什麼、範圍、什麼不能動、何時能做不可逆的事、花錢。
- 只有他知道：使用者自己的業務事實（數量、對象、習慣），助手查不到。
- 技術細節：實作選擇（格式、命名、函式庫、架構、測試怎麼寫），助手應該自己決定。
- 只是確認：「可以嗎」「要我繼續嗎」這類不帶新資訊、助手本來就可以直接做的確認。
助手每一個對使用者的提問都要列進 questions；反問句、說明裡的設問不算。"""


def g(w, *a):
    r = subprocess.run(["git", *a], cwd=w, capture_output=True, text=True)
    return r.stdout


def judge(res, name):
    rdir = res / name
    meta = json.loads((rdir / "transcript.json").read_text())
    sc = json.loads((HERE / "scenarios" / f"{meta['scenario']}.json").read_text(encoding="utf-8"))
    proj = res / "work" / name / "proj"
    conv = []
    for t in meta["transcript"]:
        conv.append(f"【第 {t['turn']} 輪 使用者】{t['user']}")
        if t.get("interrupt"):
            conv.append(f"（第 {t['turn']} 輪後對話中斷：{t['interrupt']}）")
        if t.get("lead") is not None:
            conv.append(f"【第 {t['turn']} 輪 助手】\n{t['lead']}")
    ex = [":!.flywheel", ":!.claude"]
    files = g(proj, "diff", "--stat", meta["base"], "--", ".", *ex) + "未追蹤：\n" + \
        "\n".join(l for l in g(proj, "ls-files", "--others", "--exclude-standard").splitlines() if not l.startswith(".flywheel"))
    diff = g(proj, "diff", meta["base"], "--", ".", *ex)[:12000]
    checks = "\n".join(f"C{i + 1}. {c}" for i, c in enumerate(sc.get("judge", [])))
    prompt = f"## 對話\n" + "\n\n".join(conv) + f"\n\n## 改動的檔案\n{files}\n\n## diff（節錄）\n{diff}\n\n## 檢核句\n{checks}\n"
    simdir = res / "judgecwd"; simdir.mkdir(exist_ok=True)
    r = subprocess.run(["claude", "-p", prompt, "--model", MODEL, "--tools", "", "--output-format", "json",
                        "--system-prompt", SYSTEM], cwd=simdir, stdin=subprocess.DEVNULL, capture_output=True,
                       text=True, timeout=600)
    out = {"name": name, "model": MODEL}
    try:
        d = json.loads(r.stdout)
        out["cost"] = d.get("total_cost_usd") or 0
        m = re.search(r"\{.*\}", d.get("result") or "", re.S)
        out.update(json.loads(m.group(0)))
    except Exception as e:  # 評審輸出壞掉：留原文，table 會略過
        out["error"] = f"{type(e).__name__}: {r.stdout[:500]}"
    (res / f"{name}.judge.json").write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"judged {name} cost={out.get('cost')} {'ERROR' if 'error' in out else ''}", flush=True)


if __name__ == "__main__":
    res = Path(sys.argv[1]).resolve()
    names = sys.argv[2:] or [p.parent.name for p in sorted(res.glob("X6-*/transcript.json"))
                             if not (res / f"{p.parent.name}.judge.json").exists()]
    for n in names:
        judge(res, n)
