# 發布與分發說明（Publishing Guide）

本文件整理 `Hoshivel/sr-balatro` 的發布流程、平台清單文案與目前驗收狀態。

## 1. 版本與相容性矩陣

| 項目 | 值 |
| --- | --- |
| 模組 ID | `sr_balatro` |
| 前綴 | `srm` |
| 版本 | `0.1.0` |
| 授權 | Apache-2.0 |
| 目標 Steamodded | `>=1.0.0~BETA` |
| 腳本執行時期 | Lua 5.1 / LuaJIT |
| 發布壓縮包 | `dist/sr-balatro-0.1.0-smods.zip`（頂層單一資料夾 `sr-balatro/`） |
| 雜湊檢查檔 | `dist/SHA256SUMS.txt` |

## 2. GitHub Releases

1. 確認 `sr_balatro.json`、`package.json` 與 `scripts/build.mjs` 的版本號一致。
2. 執行本機驗證並確認 `assets/` 無未提交差異：
   ```sh
   npm run build
   npm test
   git diff --exit-code -- assets/
   git diff --check
   ```
3. 推送對應的 `v<version>` tag（例如 `v0.1.0`）；`.github/workflows/release.yml` 會驗證 tag 與 `sr_balatro.json` 版本一致、重建並上傳 `dist/*` 至 GitHub Release。

## 3. Steamodded Mod Manager / Thunderstore / Nexus Mods 文案草稿

- **名稱**：`Shattered Realms: Elemental Chains`（碎界星盤牌組 & 元素連鎖小丑包）
- **簡短描述**：
  > Adds 6 elemental-chain Jokers, 2 Decks, and 2 Challenges inspired by Shattered Realms, plus an in-game Elemental Guide tab and 4-language localization (EN / zh-TW / zh-CN / JA). Built for Steamodded v1.0.0~BETA.
- **分類標籤**：`Jokers`, `Decks`, `Challenges`, `Content`, `Localization`
- **連結**：
  - 官網入口：https://sr.hoshivel.com/?utm_source=sr_balatro&utm_medium=readme
  - 離線試玩：https://demo.sr.hoshivel.com/?utm_source=sr_balatro&utm_medium=readme
  - 問題回報：https://github.com/Hoshivel/sr-balatro/issues

## 4. 誠實的驗證狀態

| 檢查項目 | 狀態 |
| --- | --- |
| `luac5.1 -p` 語法檢查 | 已通過（自動化） |
| `luajit` 雙執行時期測試（引擎 + Steamodded mock + 四語對齊） | 已通過（自動化） |
| `lua5.1` 雙執行時期測試（引擎 + Steamodded mock + 四語對齊） | 已通過（自動化） |
| 1x / 2x PNG 像素圖集與圖示（含 CRC32 與 IDAT 解壓） | 已通過（自動化） |
| 確定性 ZIP 打包（含項目 CRC32/解壓）、SHA256SUMS 檔名與公開邊界掃描 | 已通過（自動化） |
| 實機 Balatro + Steamodded 啟動、圖集渲染、Save/Continue 與遊戲內按鈕點擊 | **待實機驗收** |

> 發布至外部社群平台（Thunderstore、Nexus Mods 等）前，建議先在裝有 Steamodded `v1.0.0~BETA` 的實機 Balatro 客戶端完成一輪啟動、選牌組、觸發連鎖反應（含最後一手「壁壘護盾」、Blueprint 置於 `sr_rift` 左側複製效果與中途存檔續玩）以及檢視「元素指南／關於碎界」分頁的目視確認。
