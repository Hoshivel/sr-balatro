<!-- hoshivel:agent-rules v1 -> https://github.com/Hoshivel/workspace -->

# AGENTS.md — sr-balatro（公開倉庫）

> 共通流程以 [workspace](https://github.com/Hoshivel/workspace) 的 `AGENTS.md`
> 為準；本檔只列本倉庫規則。外部貢獻者不需要 workspace，可略過 §0。

本倉庫是 `Hoshivel/sr-balatro`（「碎界星盤牌組 & 元素連鎖小丑包」v1.0.0），採 Apache-2.0 授權的公開 Balatro Steamodded `v1.0.0~BETA` 模組倉庫。

## 0. 開工前

1. 把 [workspace](https://github.com/Hoshivel/workspace) clone 到本倉庫的相鄰目錄，
   先讀其中的 `focus.md` 與 `AGENTS.md`；取不到就停止並說明。
2. 待辦與日誌寫在那個倉庫，不得在本倉庫另建副本。

## 開發規範

- **Lua 5.1 / LuaJIT 相容**：禁止使用 Lua 5.2+ 語法（`goto`、`//`、位元運算子 `& | ~ << >>`、`table.pack`、`table.unpack`、`\u{...}`）。
- **零 npm 相依**：`package.json` 不得新增 `dependencies`、`devDependencies` 或 `peerDependencies`；建置、像素圖集生成與驗證僅使用 Node.js 內建模組。
- **Steamodded 慣例**：前綴固定為 `srm`，模組資料透過 `SMODS.current_mod.SRM` 與 `assert(SMODS.load_file(...))()` 串接，不污染無關全域變數。`SMODS.ConsumableType` 使用模組範圍鍵 `srm_Astral` 並搭配 `SMODS.UndiscoveredSprite`；`SMODS.Blind` 使用 `ANIMATION_ATLAS`（`px = 34, py = 34, frames = 21`）。
- **四語對齊**：`localization/en-us.lua`、`zh_CN.lua`、`zh_TW.lua`、`ja.lua` 必須保持遞迴鍵名、陣列長度、`#N#` 佔位符數量（與 `loc_vars().vars` 一致）及合法平衡的 Balatro `{...}` 樣式標籤完全一致。
- **產品名稱**：繁體「碎界樹」、簡體「碎界树」、英文 `Shattered Realms Tree`、日文「碎界樹」；素材道具名「世界樹種子」屬合法例外。
- **公開邊界**：不得提交任何密鑰、憑證、私有位址、內部服務名稱、部署拓撲或非公開路徑。外部連結必須先加入 `src/ui_about.lua` 的 HTTPS 白名單。
- **文字風格**：文件以正體中文為主，程式碼註解使用英文。

## 驗證指令

```sh
npm run build
npm test
git diff --check
```

`npm run build` 會確定性產生 `assets/1x/*.png` 與 `assets/2x/*.png`（`sr_jokers`、`sr_decks`、`sr_consumables`、`sr_vouchers`、`sr_blinds`、`sr_icon`）、`dist/sr-balatro-1.0.0-smods.zip` 與 `dist/SHA256SUMS.txt`，並執行公開邊界掃描。
`npm test` 會執行 `luac5.1 -p` 語法檢查、`luajit` 與 `lua5.1` 雙執行時期測試、`sr_balatro.json` / `package.json` 驗證、全部 1x/2x PNG 標頭與 IDAT 檢查及 ZIP / SHA256 核對。

任何修改都必須誠實標記驗證範圍；自動化 mock 測試不等同於實機 Balatro 客戶端啟動驗收。
