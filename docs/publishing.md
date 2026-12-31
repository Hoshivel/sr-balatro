# 發布與分發說明（Publishing Guide）

本文件整理 `Hoshivel/sr-balatro` v1.0.0 的發布流程、平台清單文案與目前驗收狀態。

## 1. 版本與相容性矩陣

| 項目 | 值 |
| --- | --- |
| 模組 ID | `sr_balatro` |
| 前綴 | `srm` |
| 版本 | `1.0.0` |
| 授權 | Apache-2.0 |
| 目標 Steamodded | `>=1.0.0~BETA` |
| 腳本執行時期 | Lua 5.1 / LuaJIT |
| 圖集資源 | 6 組 1x / 2x RGBA PNG（`sr_jokers`、`sr_decks`、`sr_consumables`、`sr_vouchers`、`sr_blinds` 21-frame、`sr_icon`） |
| 發布壓縮包 | `dist/sr-balatro-1.0.0-smods.zip`（頂層單一資料夾 `sr-balatro/`） |
| 雜湊檢查檔 | `dist/SHA256SUMS.txt` |

## 2. GitHub Releases

1. 確認 `sr_balatro.json`、`package.json` 與 `main.lua` 的版本號皆為 `1.0.0`。
2. 執行本機驗證並確認 `assets/` 無未提交差異：
   ```sh
   npm run build
   npm test
   test -z "$(git status --porcelain -- assets/)"
   git diff --check
   ```
3. 推送對應的 `v1.0.0` tag；`.github/workflows/release.yml` 會驗證 tag 與 `sr_balatro.json` 版本一致、重建並上傳 `dist/*` 至 GitHub Release。

## 3. Steamodded Mod Manager / Thunderstore / Nexus Mods 文案草稿

- **名稱**：`Shattered Realms: Elemental Chains`（碎界星盤牌組 & 元素連鎖小丑包）
- **簡短描述**：
  > Adds 15 elemental-chain Jokers (5 iconic Shattered Realms Heroes + 10 chain engines), 5 Realm Decks, 6 custom Astral consumables (`srm_Astral`), 4 tiered Vouchers, 3 animated 21-frame Boss Blinds, and 5 Curated Challenges, plus an interactive Chain Simulator tab and exact 4-language localization (EN / zh-TW / zh-CN / JA). Built for Steamodded v1.0.0~BETA.
- **分類標籤**：`Jokers`, `Decks`, `Consumables`, `Vouchers`, `Blinds`, `Challenges`, `Content`, `Localization`
- **連結**：
  - 官網入口：https://sr.hoshivel.com/?utm_source=sr_balatro&utm_medium=readme
  - 離線試玩：https://demo.sr.hoshivel.com/?utm_source=sr_balatro&utm_medium=readme
  - Hoshivel 官網：https://hoshivel.com/?utm_source=sr_balatro&utm_medium=readme
  - 問題回報：https://github.com/Hoshivel/sr-balatro/issues

## 4. 誠實的驗證狀態

| 檢查項目 | 狀態 |
| --- | --- |
| `luac5.1 -p` 語法檢查（全部 14 支 Lua 檔案） | 已通過（自動化） |
| `luajit` 測試（引擎 + 15 小丑 + 5 牌組 + 6 消耗牌 + 4 優惠券 + 3 盲注 + 5 挑戰 + UI + 四語與標籤檢查） | 已通過（自動化） |
| `lua5.1` 測試（同上完整雙執行時期覆蓋） | 已通過（自動化） |
| 6 組 1x / 2x PNG 像素圖集與 21 格動畫盲注（含 CRC32 與 IDAT 解壓） | 已通過（自動化） |
| 確定性 ZIP 打包（含項目 CRC32/解壓）、SHA256SUMS 檔名與公開邊界掃描 | 已通過（自動化） |
| 實機 Balatro + Steamodded 啟動、圖集與 21 格盲注動畫渲染、Save/Continue 與外部連結點擊 | **待實機驗收** |

> 發布至外部社群平台（Thunderstore、Nexus Mods 等）前，建議先在裝有 Steamodded `v1.0.0~BETA` 的實機 Balatro 客戶端完成啟動載入、牌組開局、`srm_Astral` 消耗牌使用、優惠券兌換、Boss 盲注反制、赤炎鳳凰涅槃免死、Save/Continue 與「連鎖矩陣／關於碎界」分頁互動的實機目視確認。
