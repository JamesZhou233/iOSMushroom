# MushroomMetal

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [廣東話](README.yue.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md)

<img src="App/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="MushroomMetal" width="112">

適用於 iPhone 和 iPad 的原生 GPU 壓力測試工具。MushroomMetal 使用 Metal 算繪動態八次冪 Mandelbulb 碎形，以量測裝置升溫期間的持續算繪效能。

## 算繪負載

碎形迭代次數限制每次場函式求值的遞迴次數。差分取樣組數控制光線命中後估算法線所需的運算量。兩項參數可獨立調整，並從後續畫格起生效。

```mermaid
flowchart TB
    F["碎形場"] --> N["表面法線"]
    N --> R["Metal"]
    R --> M["FPS / GPU"]
    R --> C["CSV"]
```

首頁顯示已完成畫格的 FPS、GPU 命令緩衝區執行時間、系統熱狀態、裝置資訊和電量。低、中、高預設依裝置提供測試起點。內建編輯器可在裝置上編譯 Metal 著色器。

## 熱狀態保護

**iOS 或 iPadOS 回報嚴重或臨界熱狀態時，算繪會自動停止。** 如需關閉本次工作階段的自動停止，在「設定 → 熱狀態保護」開啟「臨界熱狀態時繼續算繪」並確認一次性開關。結束 App 後恢復預設，系統降頻等熱保護仍然生效。

## 測試與匯出

1. 選擇預設，或手動設定兩項負載參數。
2. 開始算繪，觀察 FPS、GPU 時間及熱狀態。
3. 停止算繪，再從首頁匯出 CSV。比較測試時使用相同的螢幕方向、預覽尺寸及著色器。

CSV 記錄 UTC 時間、經過時間、完成畫格 FPS、畫格間隔、GPU 時間、熱狀態、電量百分比、負載參數及測試事件。依負載和熱狀態每 0.5、1 或 1.8 秒將一筆記錄附加至暫存檔。

## 系統與安裝

- 支援 iOS 和 iPadOS 17 或更新版本，iPad 首頁支援直向和橫向。
- 開啟 Xcode 工程並選取共享配置 MushroomMetal。實機執行需要設定簽署。 [Xcode](MushroomMetal.xcodeproj)
- 從 GitHub Releases 下載未簽署 ARM64 IPA，簽署後安裝。 [GitHub Releases](https://github.com/JamesZhou233/MushroomMetal/releases)
- 介面語言：英語、簡體中文、繁體中文、廣東話、日語、西班牙語、法語及德語。

## 貢獻者

- **Cznull** ([@cznull](https://github.com/cznull)) — 本碎形測試所參考的原版 WebGL 測試作者。 [vsbm.html](https://github.com/cznull/cznull.github.io/blob/master/vsbm.html)

## 授權

原創 Swift 程式碼、建置設定、在地化資源和文件採用 MPL 2.0。散佈修改過的涵蓋檔案時，須依 MPL 2.0 提供。參考原作的 Metal 著色器和 App 美術資源不在授權範圍內。 [MPL 2.0](LICENSE) · [LICENSE-SCOPE.md](LICENSE-SCOPE.md)

## 儲存庫檔案

- [`App/MushroomMetal.swift`](App/MushroomMetal.swift) — App 入口、首頁、算繪、效能讀數和 CSV
- [`App/Settings.swift`](App/Settings.swift) — 語言、裝置資料、預設、熱保護和著色器編輯器
- [`App/Fractal.metal`](App/Fractal.metal) — 碎形場、光線追蹤、法線及著色
- [`App/Assets.xcassets`](App/Assets.xcassets) · [`App/en.lproj/InfoPlist.strings`](App/en.lproj/InfoPlist.strings) — App 圖示及主畫面在地化名稱
- [`MushroomMetal.xcodeproj`](MushroomMetal.xcodeproj) — Xcode 工程和共享配置
- [`.github/workflows/build.yml`](.github/workflows/build.yml) — ARM64 建置與發佈流程
- [`.gitignore`](.gitignore) — 建置和編輯器檔案忽略規則
