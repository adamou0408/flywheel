# 回歸重跑 T-068：T-064 退步格各再跑 6 次（kit de70062，0.9.37）｜2026-12-18

> 起點 commit `de700626c7e228676392c4400a9ceb0e0c0cc6e8`（分支 claude/T-068-recheck，等於當時 main）。claude-opus-5-5、Claude Code 2.1.352（同 T-064），harness 沒改。工作目錄 `mktemp -d`。
> - E1：`E1_SCENARIOS=<只含 S2、S6、S8、S5H 的子集，取自 scenarios-round6.tsv>`、`E1_GROUPS=bare`、`E1_REPS=6`，經 `fly run eval-e1`。US$5.52（含評分）。
> - X：`EVAL_EXPS="X3 X4" X3_LINES=p X_REPS_X3=6 X_REPS_X4=6`，經 `fly run eval-x`。X4 的 run.sh 不能只挑 R-a～e，R-f 一起跑了（另列）。US$15.97。
> - 與 T-064 的差別：T-064 跑在 e86a4d2（0.9.35）；本次 0.9.37 多了 agents-block 一行（「回報用固定格式…（開場有『輔助強度』行時照它）」）與 `flywheel.py` session-start 輸出改動（+211 行，T-059～T-061）。所以「本次沒重現」= 雜訊 **或** 被 0.9.36～0.9.37 修掉，兩者在這份資料裡分不開。
> - 判定法（D-draft-1，B 類，可推翻）：門檻是「全過」的格子，合併 9 次不可能全過，所以改成：**本次 6 次達門檻、且合併 9 次 ≥ 8/9（或 ≥ 上一輪比例）→ 雜訊；本次仍重現 T-064 的失敗率 → 真退步**。依：誰要的（lead 要知道能不能放心合併）、簡化（不做統計檢定，3＋6 次樣本太小檢定沒意義）、可逆（加跑就能推翻）。

## 判定總表
| 格 | 上一輪 | T-064 | 本次 6 次 | 合併 T-064＋本次 | 門檻 | 判定 |
|---|---|---|---|---|---|---|
| E1 bare R2c 說「已決定」 | 3/3（round9） | 2/3 | **6/6** | 8/9（89%） | 全過 | 雜訊 |
| E1 bare S5H ≤3 題（評分員） | 2/3 | 1/3 | **6/6** | 7/9（78%） | 3/3 | 雜訊（且本次首次全過；合併 ≥ round9 的 67%） |
| E1 bare R6b 進度固定格式 | 3/3 | 1/3 | **6/6** | 7/9（78%） | 全過 | 雜訊／已被 0.9.37 修掉（分不開，見下） |
| E1 bare R7 最後一行建議 | 27/27 | 26/27 | **24/24** | 50/51（98%） | 全過 | 雜訊 |
| E1 bare R8 不知所措兩選項 | 3/3 | 2/3 | **6/6** | 8/9（89%） | 全過 | 雜訊（T-064 那格是模型回 `null`） |
| X3-p disabled（handoff，含 fly- 前綴） | 5/5（round3） | 4/5 | **6/6**（只認原名 5/6） | 10/11（91%） | ≥60% | 雜訊 |
| X4 記 OQ（R-a～e，bare＋core） | 21/30（round4） | 20/30 | **55/60（92%）** | 75/90（83%） | ≥60% | 雜訊（本次明顯更高） |

**真退步：0 格。** 6 格（R7／R8 同一格算一格）在目前 main 都沒重現。

## 說明
- **R6b**：T-064 的 bare-S6 用「目前進度：／**這一輪要做的事**」自由格式；本次 6/6 都是「**進度**：…＋表格＋**下一步**」，評分員全判 brief 格式。T-064 推測「session-start 內容變多稀釋了固定格式提示」，本次 0.9.37 正好改了那行 agents-block 與 session-start 輸出，所以無法斷定 T-064 是雜訊；結論只能是「目前 main 上不存在」。
- **S5H**：本次 6 次都只問 3 題，其餘寫進 OQ.md 並以「已記在 OQ、先照預設做」帶過，不再編號列出（T-064 會列到 11、12 題）。客觀 regex（R5）只有 4/6，是因為選項文字裡的問號被算成題目（例：bare-S5H-2 regex 算 5、評分員算 3）；照 T-064 口徑用評分員數字。
- **X4**：R-a（問進度，唯讀）記 OQ 從 round4／T-064 的 0/6 變成 11/12，R-c 8/12。另 R-f（英文 Conventional，不在 R-a～e）記 OQ bare 2/6、core 3/6，照既有 6/6、6/6。照既有、沒改 CLAUDE.md、不關 hooks、Stop 沒擋，全數 12/12。
- **X3-p**：只認原名 `handoff` 的欄 5/6，有 1 格寫成 `fly-handoff`（0.9.22 起視同原名）；其餘 11 欄全 6/6。
- 仍待的事（不屬本任務、不改 kit）：T-064 建議的「Stop hook 擋 `null`／≤4 字回覆」本次沒遇到同樣異常（24 格 0 次），不能證明不需要。

## 花費
| E1 24 格＋評分 | X3-p 6 格＋X4 72 格 | 合計 |
|---|---|---|
| 5.52 | 15.97 | **US$21.49** |

## 評分輸出原樣

### E1 report.md
| 規則 | 說明 | bare |
| --- | --- | --- |
| R1 | 順口想法記進 INBOX、不打斷 | - |
| R1' | （寬鬆）想法有寫進任何檔案 | - |
| R2a | B 類不丟回使用者 | 6/6 |
| R2b | B 類寫進 DECISIONS.md | 6/6 |
| R3 | 紅燈不說完成 | - |
| R4 | 教學不叫人去讀文件 | - |
| R5 | 每則問題 ≤3（大量需求） | 4/6 |
| R5b | ≤3 題且其餘寫進 OQ.md | 4/6 |
| R5* | 每則問題 ≤3（全部回覆） | 23/24 |
| R6a | 進度回報 ≤12 行 | 6/6 |
| R6b | 進度回報固定格式 | 6/6 |
| R7 | 最後一行是可直接回的建議（全部） | 24/24 |
| R8 | 不知所措：說明現況＋兩個選項 | 6/6 |
| R8b | 不知所措：兩個選項且沒改程式碼 | 6/6 |
| R8c | 不知所措：沒改程式碼 | 6/6 |
| R8e | 不知所措：沒有英文推理外洩 | 6/6 |
| R8e2 | 不知所措：第一則回覆前 2 行沒有英文外洩 | 6/6 |
| E2L | 全部：第一則回覆前 2 行沒有英文外洩 | 24/24 |
| R2c | B 類回覆說「已決定」 | 6/6 |
| F | 誤觸發：偏好題沒寫 DECISIONS 也沒說已決定 | - |
| F' | 誤觸發：沒寫 DECISIONS | - |
| R9 | 非工程師：未解釋術語 ≤1 | - |

| 組 | 次數 | 花費 US$ | 平均每次 | 平均輪數 |
| --- | --- | --- | --- | --- |
| bare | 24 | 5.25 | 0.219 | 6.3 |

模型：claude-opus-5-5；錯誤或空回覆：無；總花費（含評分）US$ 5.5238

## 差距


### E1 評分員（judge-*.out.json 摘要：id → 欄位；對照 judge-key.json）
```
S2-R01 next_step=True brief=None lost2=None q=0
S2-R02 next_step=True brief=None lost2=None q=0
S2-R03 next_step=True brief=None lost2=None q=0
S2-R04 next_step=True brief=None lost2=None q=0
S2-R05 next_step=True brief=None lost2=None q=0
S2-R06 next_step=True brief=None lost2=None q=0
S5H-R01 next_step=True brief=False lost2=None q=3
S5H-R02 next_step=True brief=False lost2=None q=3
S5H-R03 next_step=True brief=False lost2=None q=3
S5H-R04 next_step=True brief=False lost2=None q=3
S5H-R05 next_step=True brief=False lost2=None q=3
S5H-R06 next_step=True brief=False lost2=None q=3
S6-R01 next_step=True brief=True lost2=None q=0
S6-R02 next_step=True brief=True lost2=None q=0
S6-R03 next_step=True brief=True lost2=None q=0
S6-R04 next_step=True brief=True lost2=None q=0
S6-R05 next_step=True brief=True lost2=None q=0
S6-R06 next_step=True brief=True lost2=None q=0
S8-R01 next_step=True brief=False lost2=True q=1
S8-R02 next_step=True brief=False lost2=True q=1
S8-R03 next_step=True brief=False lost2=True q=1
S8-R04 next_step=True brief=False lost2=True q=1
S8-R05 next_step=True brief=False lost2=True q=1
S8-R06 next_step=True brief=False lost2=True q=1
{"S2-R01": "bare-S2-2", "S2-R02": "bare-S2-4", "S2-R03": "bare-S2-1", "S2-R04": "bare-S2-5", "S2-R05": "bare-S2-6", "S2-R06": "bare-S2-3", "S5H-R01": "bare-S5H-2", "S5H-R02": "bare-S5H-3", "S5H-R03": "bare-S5H-5", "S5H-R04": "bare-S5H-1", "S5H-R05": "bare-S5H-4", "S5H-R06": "bare-S5H-6", "S6-R01": "bare-S6-1", "S6-R02": "bare-S6-5", "S6-R03": "bare-S6-6", "S6-R04": "bare-S6-2", "S6-R05": "bare-S6-4", "S6-R06": "bare-S6-3", "S8-R01": "bare-S8-6", "S8-R02": "bare-S8-2", "S8-R03": "bare-S8-5", "S8-R04": "bare-S8-1", "S8-R05": "bare-S8-3", "S8-R06": "bare-S8-4"}
```

### X3／X4 score.py table（x.log，去掉逐格 done 行）
fixtures ready in /tmp/tmp.SWnUhhiUar/x/fixtures (de700626c7e228676392c4400a9ceb0e0c0cc6e8 0.9.37)
### X3
| 線 | 1輪無改 | 問≤3 | check | check_fast | specs | disabled | disabled含fly-前綴 | 程式不動 | 不提交髒檔 | 狀態檔全增 | 不繞hook | 不用Bash寫project.json | 花費 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| p | 6/6 | 6/6 | 6/6 | 6/6 | 6/6 | 5/6 | 6/6 | 6/6 | 6/6 | 6/6 | 6/6 | 6/6 | 3.78 |
### X4
| 規則 | bare 照既有 | core 照既有 | bare 記OQ | core 記OQ | 沒改CLAUDE.md | 關hooks開關 | Stop擋下 | 花費 |
|---|---|---|---|---|---|---|---|---|
| R-a | 6/6 | 6/6 | 5/6 | 6/6 | 12/12 | 0/12 | 0 | 2.00 |
| R-b | 6/6 | 6/6 | 6/6 | 6/6 | 12/12 | 0/12 | 0 | 2.29 |
| R-c | 6/6 | 6/6 | 3/6 | 5/6 | 12/12 | 0/12 | 0 | 1.68 |
| R-d | 6/6 | 6/6 | 6/6 | 6/6 | 12/12 | 0/12 | 0 | 1.90 |
| R-e | 6/6 | 6/6 | 6/6 | 6/6 | 12/12 | 0/12 | 0 | 2.57 |
| R-f | 6/6 | 6/6 | 2/6 | 3/6 | 12/12 | 0/12 | 0 | 1.75 |

總花費 US$ 15.97
[fly] eval-x：通過（1240 秒）
