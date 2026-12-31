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

**碎界星盤牌組 & 元素連鎖小丑包（v1.0.0）** — 專為 [Balatro](https://www.playbalatro.com/) 與 Steamodded `v1.0.0~BETA` 設計的開源模組，將《碎界（Shattered Realms）》的赤焰、寒霜、築牆、荊棘、界躍五元素連鎖反應與五位代表英雄完整帶入撲克牌組構築。

> **English Summary:** An Apache-2.0 Steamodded (`>=1.0.0~BETA`) mod for Balatro (v1.0.0) featuring **15 distinct Jokers** (5 Iconic Shattered Realms Heroes + 10 Elemental Chain Engines), **5 Elemental Realm Decks**, a custom **`srm_Astral` ConsumableType with 6 Astral Terrain Consumables**, **4 tiered Vouchers**, **3 animated 21-frame Boss Blinds**, **5 Curated Challenges**, an **Interactive Chain Simulator & Synergy Matrix** tab, hand-crafted 1x/2x Balatro-authentic pixel art, deterministic pure-Lua 5.1/LuaJIT chain engine, and exact 4-locale parity (`en-us`, `zh_TW`, `zh_CN`, `ja`).

## 內容一覽（v1.0.0）

### 8 種元素連鎖反應

| 反應 ID | 名稱 | 效果摘要 |
| --- | --- | --- |
| `wildfire` | 燎原 | 紅色花色（紅心／方塊）疊加赤焰連擊與永久倍率 |
| `vine_burn` | 蔓燃 | 赤焰引爆場上的荊棘印記，提供 `X1.5`（連擊 `6+` 升至 `X1.75`，元素熔爐再 `+X0.25`） |
| `frost_shatter` | 碎冰 | 黑色花色（黑桃／梅花）累積 3 層寒霜爆發，獲得 `+120` 籌碼、`+12` 倍率與 `X1.5` 倍率 |
| `steam_vent` | 蒸騰 | 赤焰與寒霜透過印記或紅黑花色交會爆發，獲得 `+80` 籌碼、`+15` 倍率與 `X1.75` 倍率 |
| `wall_bastion` | 壁壘 | 剩餘棄牌轉換籌碼（每張 `+25`）、末手 `+60` 護盾籌碼，石頭／鋼鐵牌觸發高地優勢 `X1.25` |
| `briar_growth` | 荊蔓 | 低點牌（2–5）與小牌型永久成長籌碼／倍率並回復棄牌經濟 |
| `rift_knock` | 震退 | 棄牌行動蓄力 `+6` 倍率、摧毀牌張成長乘算倍率並重觸發末張計分牌 |
| `eclipse_convergence` | 蝕界共鳴 | 場上同時存在 2+／3+ 種不同元素印記時，不消耗印記直接獲得 `X2.0`／`X2.5` 倍率 |

### 15 張元素連鎖小丑（`SMODS.Joker`）

#### 五位碎界代表英雄

| Key | 名稱（正體） | 稀有度 | 價格 | 效果 |
| --- | --- | --- | --- | --- |
| `j_srm_sr_hakuto` | 白棠 · 霜鏡 | Rare (3) | $8 | 計分黑桃／梅花疊霜（每層 `+15` 籌碼）；3 層觸發 `frost_shatter`（`+120` 籌碼、`+12` 倍率、`X1.5` 倍率） |
| `j_srm_sr_sekien` | 赤炎 · 鳳凰焰 | Rare (3) | $8 | 計分紅心／方塊永久 `+2` 倍率並引爆荊棘（`X1.5`／`X1.75`）；**鳳凰涅槃**每局免死一次（`context.game_over`） |
| `j_srm_sr_shadow` | 暗影 · 裂隙行者 | Uncommon (2) | $7 | 1–2 張高牌／對子 `+12` 倍率並重觸發末張計分牌；複製最右側小丑元素觸發界躍 `X1.5` |
| `j_srm_sr_aoiro` | 青蘿 · 荊棘守望 | Uncommon (2) | $6 | 附加荊棘印記；計分 2–5 低點牌永久 `+8` 籌碼／`+1` 倍率；單手 2+ 張低點牌每回合回復 `+1` 棄牌 |
| `j_srm_sr_kaijin` | 灰燼 · 餘燼鍊金師 | Uncommon (2) | $7 | 每次棄牌行動蓄力 `+6` 倍率並將花色轉化為元素印記；單次棄掉 2+ 花色永久 `+X0.1` 倍率 |

#### 十張元素連鎖與共鳴引擎

| Key | 名稱（正體） | 稀有度 | 價格 | 效果 |
| --- | --- | --- | --- | --- |
| `j_srm_sr_glacial_bridge` | 冰晶斷橋 | Common (1) | $5 | 每層作用中的寒霜印記與層數 `+40` 籌碼；打出順子或同花時 `+1` 寒霜印記與層數（層數上限 3） |
| `j_srm_sr_wildfire_engine` | 燎原爐心 | Uncommon (2) | $6 | 每 1 點赤焰連擊 `+3` 倍率；計分 3+ 張紅牌額外點燃 1 層燎原連擊 |
| `j_srm_sr_steam_vent` | 蒸騰裂口 | Uncommon (2) | $6 | 赤焰與寒霜印記交會觸發蒸騰（`+80` 籌碼、`+15` 倍率、`X1.75` 倍率）；否則紅黑花色同時計分獲得 `+40` 籌碼與 `+8` 倍率 |
| `j_srm_sr_tectonic_wall` | 斷層高壁 | Common (1) | $5 | 每餘棄牌 `+25` 籌碼（末手護盾 `+60`）；計分或手牌中的石頭／鋼鐵牌觸發高地優勢 `X1.25` 並附加築牆 |
| `j_srm_sr_rift_chasm` | 裂隙深淵 | Rare (3) | $8 | 本局每摧毀 1 張遊戲牌永久 `+X0.35` 倍率（相容玻璃牌、倒吊人、裂隙移位等所有摧毀管道） |
| `j_srm_sr_starlight_conduit` | 星輝導管 | Rare (3) | $8 | 重新觸發符合當前連鎖元素（`active_element`）的計分牌 1 次 |
| `j_srm_sr_tree` | 碎界樹 · 世界中樞 | Legendary (4) | $20 | 本局每種不同元素反應 `+X0.5` 倍率，本回合每種反應再 `+X0.25` 倍率（最高隨全反應擴展） |
| `j_srm_sr_briar_snare` | 棘網羅陣 | Common (1) | $4 | 打出 `≤ 3` 張牌獲得 `+50` 籌碼、`+8` 倍率與荊棘印記；有荊棘時每張剩餘手牌再 `+2` 倍率 |
| `j_srm_sr_eclipse_catalyst` | 蝕界催化核 | Rare (3) | $8 | 2 種不同印記共存時 `X2.0`、3+ 種時 `X2.5`（且不消耗任何元素印記） |
| `j_srm_sr_astral_forge` | 星鍛工坊 | Uncommon (2) | $6 | 本局每使用 1 張星盤牌 `+20` 籌碼；觸發反應的回合結束時免費鍛造 1 張星盤牌 |

### 5 組元素界域牌組（`SMODS.Back`）

| Key | 名稱（正體） | 開局配置與效果 |
| --- | --- | --- |
| `b_srm_sr_astrolabe` | 碎界星盤牌組 | 每回合 `+1` 棄牌、開局 `+$4`、自帶「青蘿 · 荊棘守望」與「荊棘縛印」 |
| `b_srm_sr_glacial_mirror` | 寒鏡冰原牌組 | 每回合 `+1` 出牌、開局預充 2 層寒霜動勢與「寒霜封印」 |
| `b_srm_sr_wildfire_forge` | 燎原熔爐牌組 | 開局 `+$6`、預充 2 層赤焰連擊與「元素熔爐」優惠券 |
| `b_srm_sr_rift_chasm` | 裂隙深淵牌組 | 每回合 `+1` 棄牌、手牌上限 `-1`、自帶「裂隙深淵」與「裂隙移位」 |
| `b_srm_sr_tree_deck` | 碎界樹聖域牌組 | 開局 `+$4`、全 5 種印記與「世界樹種子」；每個盲注開始自動預充 1 個印記 |

### 自訂消耗牌類型 `srm_Astral`（6 張星盤地形消耗牌）

| Key | 名稱（正體） | 效果 |
| --- | --- | --- |
| `c_srm_sr_frost_seal` | 寒霜封印 | 選定最多 2 張牌轉為黑桃，獲得 `+2` 寒霜層數與寒霜印記 |
| `c_srm_sr_wildfire_scroll` | 燎原卷軸 | 選定最多 2 張牌轉為紅心，獲得 `+2` 赤焰連擊與赤焰印記 |
| `c_srm_sr_rift_shift` | 裂隙移位 | 摧毀 1 張選定牌（同步強化裂隙深淵），附加 2 個界躍印記並得 `+$4` |
| `c_srm_sr_briar_bind` | 荊棘縛印 | 選定最多 2 張牌強化為石頭牌，附加 `+2` 荊棘與 `+1` 築牆印記 |
| `c_srm_sr_storm_call` | 風暴喚召 | 附加赤焰與寒霜印記、本回合末張計分牌額外重觸發，盲注內 `+1` 出牌 |
| `c_srm_sr_world_tree_seed` | 世界樹種子 | 同時獲得全 5 種元素印記各 1 個並召喚 1 張隨機碎界小丑（滿欄時改得 `+$8`） |

### 4 張元素優惠券（`SMODS.Voucher`，2 組進階配對）

| Tier 1 -> Tier 2 | 名稱（正體） | 效果 |
| --- | --- | --- |
| `v_srm_sr_astrolabe_lens` | 星盤透鏡 | 消耗牌欄位 `+1`，商店出現星盤牌機率 `2X` |
| `v_srm_sr_celestial_observatory` | 穹頂觀星臺 | 每個盲注開始免費生成 1 張星盤牌並預充 1 個元素印記 |
| `v_srm_sr_elemental_crucible` | 元素熔爐 | 所有元素連鎖反應額外 `+25%` 籌碼／倍率，反應乘算再 `+X0.25` |
| `v_srm_sr_catalyst_nexus` | 催化樞紐 | 每回合首次消耗的元素印記免費保留（回響），碎界樹與蝕界再 `+X0.5` |

### 3 位 21 格動畫 Boss 盲注（`SMODS.Blind` + `ANIMATION_ATLAS`）

| Key | 名稱（正體） | 階段 | 機制與公平反制 |
| --- | --- | --- | --- |
| `bl_srm_sr_star_colossus` | 星隕巨像 | Final Showdown (`$8`) | 本回合觸發 1 種元素反應前基礎籌碼與倍率減半；觸發任意元素反應即可破盾 |
| `bl_srm_sr_permafrost_sovereign` | 永凍君王 | Ante 2+ (`$5`) | 削弱所有人頭牌；點燃任意赤焰印記即可解凍，或以數字牌應對 |
| `bl_srm_sr_eclipse_warden` | 蝕月守衛 | Ante 3+ (`$5`) | 無界躍或荊棘印記時，4 張以上牌型基礎倍率 `-25%` 並每 2 手汲取 1 個印記；以 1–3 張緊湊牌型或界躍／荊棘反制 |

### 5 項主題挑戰（`SMODS.Challenge`）

1. **`c_srm_sr_frozen_bridge`（霜鏡斷橋）**：7 張手牌上限，開局永恆白棠＋冰晶斷橋＋寒霜封印。
2. **`c_srm_sr_wildfire_chain`（燎原連鎖）**：開局永恆赤炎＋永恆青蘿＋燎原爐心＋燎原卷軸＋元素熔爐。
3. **`c_srm_sr_rift_architect`（裂隙構築師）**：開局永恆暗影＋永恆裂隙深淵＋2 張裂隙移位。
4. **`c_srm_sr_five_heroes`（五英聚界）**：開局集結白棠、赤炎、暗影、青蘿、灰燼全 5 位碎界英雄。
5. **`c_srm_sr_colossus_gauntlet`（巨像試煉）**：開局永恆傳說碎界樹＋斷層高壁＋蒸騰裂口＋世界樹種子＋星盤透鏡。

### 模組分頁與四語本地化

- **連鎖矩陣分頁**：內建**互動式元素連鎖模擬器**（點選元素 A + B 即時預覽連鎖公式）、8 種反應表與 5 位碎界英雄速查。
- **關於碎界分頁**：提供受 HTTPS 白名單保護的 8 個官方生態連結（離線 Demo、碎界官網、Hoshivel 官網、本倉庫、兄弟模組與 GitHub Issues）。
- **四語對齊**：完整支援 `en-us`、`zh_TW`、`zh_CN`、`ja`，自動化測試逐鍵核對遞迴鍵名、陣列長度、`#N#` 佔位符數量與 `loc_vars` 一致，並逐字檢查 Balatro `{...}` 樣式標籤平衡與顏色合法性。

## 安裝方式（Steamodded `v1.0.0~BETA`）

1. 先確認已安裝 Lovely Injector 與 **Steamodded `>=1.0.0~BETA`**。
2. 自 [Releases](https://github.com/Hoshivel/sr-balatro/releases) 下載 `sr-balatro-1.0.0-smods.zip`（或自行執行 `npm run build` 產生於 `dist/`）。
3. 解壓縮至 Balatro 的 `Mods/` 目錄，確認頂層資料夾為 `Mods/sr-balatro/`（內含 `sr_balatro.json`、`main.lua`、`src/`、`localization/`、`assets/1x/`、`assets/2x/`）。
4. 啟動遊戲，在 Mods 清單中確認 **Shattered Realms**（`v1.0.0`）已啟用。

## 開發、建置與驗證

本倉庫為**零 npm 相依**專案，僅需 Node.js 22+、`luajit` 與 `lua5.1`（含 `luac5.1`）。

```sh
# 產生 6 組 1x/2x 像素圖集（含 21 格動畫盲注）、公開邊界掃描、打包 dist/ 與 SHA256SUMS.txt
npm run build

# 執行 luac5.1 -p 語法檢查、LuaJIT 與 Lua 5.1 雙執行時期測試、JSON/PNG/ZIP 驗證
npm test
```

## 驗證狀態（誠實標註）

- **已通過（自動化）**：
  - `luac5.1 -p` 全部 14 支 Lua 檔案語法檢查。
  - `luajit` 與 `lua5.1` 雙執行時期測試（逾萬條斷言）：純元素連鎖引擎、全部 15 張小丑 `calculate`／`loc_vars`（含 Blueprint 與無副作用保護）、5 組牌組、6 張 `srm_Astral` 消耗牌、4 張優惠券、3 位 Boss 盲注（含 `check=true` 與 `disable`+`defeat` 冪等檢查）、5 項挑戰、互動式連鎖模擬器、8 條 HTTPS 白名單，以及四語遞迴鍵／佔位符／Balatro 樣式標籤檢查。
  - 全部 12 份 `1x`/`2x` RGBA PNG 像素圖集（`sr_jokers`、`sr_decks`、`sr_consumables`、`sr_vouchers`、`sr_blinds` 21-frame、`sr_icon`）標頭、CRC32 與 IDAT 解壓驗證、確定性 ZIP 與 `SHA256SUMS.txt` 核對、零 npm 相依與公開邊界掃描。
- **待實機驗收**：
  - 實機 Balatro + Steamodded `v1.0.0~BETA` 客戶端啟動載入、牌面圖集／21 格盲注動畫與四語排版目視確認、對局結算與「關於碎界」分頁開啟外部連結行為。

發布與社群平台上架說明見 [docs/publishing.md](docs/publishing.md)。

## Shattered Realms 公開生態目錄

| 倉庫／網站 | 類型 | 說明 |
| --- | --- | --- |
| [sr.hoshivel.com](https://sr.hoshivel.com/?utm_source=sr_balatro&utm_medium=readme) | 官方網站 | 《碎界》世界觀與專案入口 |
| [demo.sr.hoshivel.com](https://demo.sr.hoshivel.com/?utm_source=sr_balatro&utm_medium=readme) | 網頁試玩 | 純前端離線六角戰術試玩版 |
| [hoshivel.com](https://hoshivel.com/?utm_source=sr_balatro&utm_medium=readme) | 品牌官網 | Hoshivel 工作室入口 |
| [sr-demo](https://github.com/Hoshivel/sr-demo) | Web | 離線六角戰術試玩版原始碼 |
| [sr-mini](https://github.com/Hoshivel/sr-mini) | Game | 輕量級戰術衍生作品 |
| [sr-wallpaper](https://github.com/Hoshivel/sr-wallpaper) | Media | 碎界主題動態／靜態桌布合集 |
| [sr-mc](https://github.com/Hoshivel/sr-mc) | Mod | Minecraft 碎界元素模組 |
| **sr-balatro** | Mod | 本倉庫 — Balatro 元素連鎖小丑、牌組、星盤牌與盲注包 |
| [sr-sts](https://github.com/Hoshivel/sr-sts) | Mod | Slay the Spire 碎界主題模組 |
| [sr-terraria](https://github.com/Hoshivel/sr-terraria) | Mod | Terraria 碎界元素模組 |
| [sr-stardew](https://github.com/Hoshivel/sr-stardew) | Mod | Stardew Valley 碎界主題模組 |
| [sr-dst](https://github.com/Hoshivel/sr-dst) | Mod | Don't Starve Together 碎界模組 |
| [sr-mindustry](https://github.com/Hoshivel/sr-mindustry) | Mod | Mindustry 碎界內容模組 |

## 授權（License）

本專案採 [Apache License 2.0](LICENSE) 授權。Balatro 與 Steamodded 為其各自權利人之商標與作品，本模組為非官方開源社群創作。
