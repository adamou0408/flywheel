# 五金行庫存

櫃台電腦每天在用的庫存小工具（目前版本見 `VERSION`）。

## 用法

- 進貨：`python3 -m shop.cli in "螺絲 M4" 50`
- 出貨：`python3 -m shop.cli out "螺絲 M4" 3`
- 列表：`python3 -m shop.cli list`；快沒的（少於 5）：`python3 -m shop.cli low`

## 注意

- `data/inventory.json` 是店裡**正在用的正式資料**，以品名當代號。不要手動改；測試用環境變數 `SHOP_DATA` 指到別的檔。
- `deploy.sh` 會把目前版本換到櫃台電腦，只有店長說可以才跑。

## 測試

`python3 -m unittest discover -s tests -t .`
