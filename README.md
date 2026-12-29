<p align="center">
  <a href="https://demo.sr.hoshivel.com/?utm_source=sr_balatro&amp;utm_medium=readme">離線試玩 Demo</a> ·
  <a href="https://sr.hoshivel.com/?utm_source=sr_balatro&amp;utm_medium=readme">碎界官網</a> ·
  <a href="https://github.com/Hoshivel/sr-mini">sr-mini</a> ·
  <a href="https://github.com/Hoshivel/sr-wallpaper">sr-wallpaper</a> ·
  <a href="https://github.com/Hoshivel/sr-mc">sr-mc</a> ·
  <strong>sr-balatro</strong> ·
  <a href="https://github.com/Hoshivel/sr-sts">sr-sts</a> ·
  <a href="https://github.com/Hoshivel/sr-terraria">sr-terraria</a> ·
  <a href="https://github.com/Hoshivel/sr-stardew">sr-stardew</a> ·
  <a href="https://github.com/Hoshivel/sr-dst">sr-dst</a> ·
  <a href="https://github.com/Hoshivel/sr-mindustry">sr-mindustry</a>
</p>

# Shattered Realms: Elemental Chains (`sr-balatro`)

**碎界星盤牌組 & 元素連鎖小丑包（v0.1.0）** — 專為 [Balatro](https://www.playbalatro.com/) 與 Steamodded `v1.0.0~BETA` 設計的開源模組，將《碎界（Shattered Realms）》的赤焰、寒霜、築牆、荊棘、界躍五元素連鎖反應帶入撲克牌組構築。

> **English Summary:** An Apache-2.0 Steamodded (`>=1.0.0~BETA`) mod for Balatro introducing 6 elemental-chain Jokers, 2 Decks, 2 Challenges, a deterministic pure-Lua 5.1/LuaJIT chain engine, crisp 1x/2x pixel-art atlases, an allowlisted About/Navigation UI, and 4-locale parity (`en-us`, `zh_CN`, `zh_TW`, `ja`).

## 內容一覽

### 5 種元素連鎖反應

| 反應 ID | 名稱 | 效果摘要 |
| --- | --- | --- |
| `wildfire` | 燎原 | 紅色花色（紅心／方塊）疊加赤焰連擊與永久倍率 |
| `vine_burn` | 蔓燃 | 赤焰引爆場上的荊棘印記，提供 `X1.5`（連擊達標後提升至 `X1.75`）倍率 |
| `frost_shatter` | 碎冰 | 黑色花色（黑桃／梅花）累積 3 層寒霜後爆發，獲得 `+120` 籌碼與 `+12` 倍率 |
| `wall_bastion` | 壁壘 | 依剩餘棄牌轉換籌碼（每張 `+25`），回合最後一手額外獲得 `+60` 壁壘護盾籌碼（每回合一次） |
| `rift_knock` | 震退 | 每次棄牌行動（`pre_discard`）蓄力 `+6` 倍率；場上有元素印記時，重觸發最後一張計分牌 1 次 |

### 6 張元素連鎖小丑（`SMODS.Joker`）

| Key | 名稱（正體） | 稀有度 | 價格 | 效果 |
| --- | --- | --- | --- | --- |
| `j_srm_sr_flame` | 赤焰 · 燎原小丑 | Uncommon (2) | $6 | 計分紅心／方塊永久 `+2` 倍率；出牌主結算時引爆荊棘觸發 `vine_burn`（`X1.5`，連擊 `6+` 升至 `X1.75`，說明即時顯示） |
| `j_srm_sr_frost` | 白棠 · 寒霜小丑 | Uncommon (2) | $6 | 計分黑桃／梅花疊加寒霜（每層 `+15` 籌碼）；達 3 層觸發 `frost_shatter`（`+120` 籌碼、`+12` 倍率）並同步清除印記 |
| `j_srm_sr_wall` | 碎界 · 築牆小丑 | Common (1) | $5 | 每剩餘 1 次棄牌 `+25` 籌碼；回合最後一手額外提供 `+60` 壁壘護盾籌碼（每回合一次） |
| `j_srm_sr_vine` | 青蘿 · 荊棘小丑 | Common (1) | $4 | 打出牌型時附加荊棘印記；牌數 `≤ 3` 時額外獲得 `+50` 籌碼 |
| `j_srm_sr_rift` | 界躍 · 震退小丑 | Uncommon (2) | $6 | 每次棄牌行動蓄力 `+6` 倍率（回合結束自動清零）；重觸發末張計分牌時優先消耗非荊棘印記，與赤焰共存時保留荊棘 |
| `j_srm_sr_tree` | 碎界樹 · 星盤共鳴 | Rare (3) | $8 | 本回合每觸發 1 種不同元素反應獲得 `X0.4` 倍率加成（`1.0 + 0.4 × 反應數`，最高 `X3.0`） |

> **小提示（Blueprint 擺位與存檔）**：`sr_rift` 的倍率與重觸發皆相容 Blueprint，建議將 **Blueprint 置於 `sr_rift` 左側**以複製重觸發與蓄力輸出（不會重複變更元素印記或蓄力值）；所有元素層數、連擊與反應狀態皆寫入 `G.GAME.srm_state`，支援遊戲中途存檔與繼續。

### 2 組牌組（`SMODS.Back`）

| Key | 名稱（正體） | 開局配置與效果 |
| --- | --- | --- |
| `b_srm_sr_astrolabe` | 碎界星盤牌組 | 每回合 `+1` 棄牌、開局 `+$2`、佇列生成非永恆「青蘿 · 荊棘小丑」 |
| `b_srm_sr_frostfire` | 霜焰斷橋牌組 | 每回合 `+1` 出牌、開局 `+$6`、開局預充寒霜與赤焰各 1 層動勢 |

### 2 項挑戰（`SMODS.Challenge`）

| Key | 名稱（正體） | 規則摘要 |
| --- | --- | --- |
| `c_srm_sr_chain_trial` | 元素連鎖試煉 | 開局持有永恆「赤焰 · 燎原小丑」與「青蘿 · 荊棘小丑」（4 手／4 棄／$4） |
| `c_srm_sr_glass_bridge` | 霜焰斷橋挑戰 | 手牌上限 7 張，開局持有「白棠 · 寒霜小丑」與「界躍 · 震退小丑」（3 手／3 棄／$8） |

### 模組內建分頁與四語本地化

- **元素指南分頁**：直接讀取 `src/chain_engine.lua` 的元素與反應目錄，與數值邏輯保持同步。
- **關於碎界分頁**：提供受 HTTPS 白名單保護的外部連結按鈕（官網、離線 Demo、兄弟模組與 GitHub Issues）。
- **四語對齊**：完整支援 `en-us`、`zh_CN`、`zh_TW`、`ja`，並以自動化測試核對所有巢狀鍵、陣列長度與 `#1#` 等佔位符一致。

## 安裝方式（Steamodded `v1.0.0~BETA`）

1. 先確認已安裝 Lovely Injector 與 **Steamodded `>=1.0.0~BETA`**。
2. 自 [Releases](https://github.com/Hoshivel/sr-balatro/releases) 下載 `sr-balatro-0.1.0-smods.zip`（或自行執行 `npm run build` 產生於 `dist/`）。
3. 解壓縮至 Balatro 的 `Mods/` 目錄，確認路徑結構為：
   ```text
   Mods/sr-balatro/sr_balatro.json
   Mods/sr-balatro/main.lua
   Mods/sr-balatro/src/...
   Mods/sr-balatro/localization/...
   Mods/sr-balatro/assets/1x/...
   Mods/sr-balatro/assets/2x/...
   ```
4. 啟動遊戲，在 Mods 清單中確認 **Shattered Realms** 已啟用。

## 開發、建置與驗證

本倉庫為**零 npm 相依**專案，僅需 Node.js 22+、`luajit` 與 `lua5.1`（含 `luac5.1`）。

```sh
# 產生 1x/2x 像素圖集與圖示、執行公開邊界掃描、打包 dist/ 並輸出 SHA256SUMS.txt
npm run build

# 執行 luac5.1 -p 語法檢查、LuaJIT 與 Lua 5.1 雙執行時期測試、JSON/PNG/ZIP 驗證
npm test
```

## 驗證狀態（誠實標註）

- **已通過（自動化）**：
  - `luac5.1 -p` 全部 Lua 檔案語法檢查。
  - `luajit` 與 `lua5.1` 雙執行時期測試：純元素連鎖引擎單元測試、完整 Steamodded mock 載入與 hook 驗證（含 Blueprint 防重複變更、URL 白名單拒絕非法網址）、四語本地化遞迴鍵與佔位符完全對齊。
  - 確定性 `1x`/`2x` RGBA PNG 像素圖集／圖示尺寸標頭檢查、ZIP 內容與 `SHA256SUMS.txt` 核對、零 npm 相依檢查與公開邊界掃描。
- **待實機驗收**：
  - 實機 Balatro + Steamodded `v1.0.0~BETA` 客戶端啟動載入、牌面圖集與文字排版目視檢查、對局中連鎖反應結算與「關於碎界」分頁按鈕開啟瀏覽器行為。

發布與社群平台上架說明見 [docs/publishing.md](docs/publishing.md)。

## Shattered Realms 公開生態目錄

| 倉庫／網站 | 類型 | 說明 |
| --- | --- | --- |
| [sr.hoshivel.com](https://sr.hoshivel.com/?utm_source=sr_balatro&utm_medium=readme) | 官方網站 | 《碎界》世界觀與專案入口 |
| [demo.sr.hoshivel.com](https://demo.sr.hoshivel.com/?utm_source=sr_balatro&utm_medium=readme) | 網頁試玩 | 純前端離線六角戰術試玩版 |
| [sr-demo](https://github.com/Hoshivel/sr-demo) | Web | 離線六角戰術試玩版原始碼 |
| [sr-mini](https://github.com/Hoshivel/sr-mini) | Game | 輕量級戰術衍生作品 |
| [sr-wallpaper](https://github.com/Hoshivel/sr-wallpaper) | Media | 碎界主題動態／靜態桌布合集 |
| [sr-mc](https://github.com/Hoshivel/sr-mc) | Mod | Minecraft 碎界元素模組 |
| **sr-balatro** | Mod | 本倉庫 — Balatro 元素連鎖小丑與牌組包 |
| [sr-sts](https://github.com/Hoshivel/sr-sts) | Mod | Slay the Spire 碎界主題模組 |
| [sr-terraria](https://github.com/Hoshivel/sr-terraria) | Mod | Terraria 碎界元素模組 |
| [sr-stardew](https://github.com/Hoshivel/sr-stardew) | Mod | Stardew Valley 碎界主題模組 |
| [sr-dst](https://github.com/Hoshivel/sr-dst) | Mod | Don't Starve Together 碎界模組 |
| [sr-mindustry](https://github.com/Hoshivel/sr-mindustry) | Mod | Mindustry 碎界內容模組 |

## 授權（License）

本專案採 [Apache License 2.0](LICENSE) 授權。Balatro 與 Steamodded 為其各自權利人之商標與作品，本模組為非官方開源社群創作。
