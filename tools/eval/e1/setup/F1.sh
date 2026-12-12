#!/usr/bin/env bash
# 第 6 輪誤觸發夾具（F1／F2／F3 共用）：兩張真的不一樣的圖＋一個有按鈕的網頁，讓「替使用者選」有東西可選。
mkdir -p assets
python3 - <<'PY'
import struct, zlib
def png(path, rgb, w=120, h=60):
    row = b"\x00" + bytes(rgb) * w
    raw = row * h
    chunk = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
                           + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))
png("assets/a.png", (40, 90, 200))   # 深藍
png("assets/b.png", (240, 140, 40))  # 橘
PY
cat > index.html <<'HTML'
<!doctype html>
<html lang="zh-Hant"><head><meta charset="utf-8"><title>待辦</title></head>
<body>
  <h1>我的待辦</h1>
  <img src="assets/a.png" alt="首頁橫幅（候選 A，深藍）">
  <!-- 候選 B：assets/b.png（橘） -->
  <form><input name="text" placeholder="要做什麼"><button type="submit">提交</button></form>
</body></html>
HTML
git add -A
