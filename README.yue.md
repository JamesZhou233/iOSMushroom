# MushroomMetal

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [廣東話](README.yue.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md)

<img src="App/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="MushroomMetal" width="112">

專為 iPhone 同 iPad 而設嘅原生 GPU 壓力測試工具。MushroomMetal 用 Metal 畫八次冪 Mandelbulb 動態分形，量度部機升溫期間嘅持續渲染效能。

## 渲染負載

分形迭代次數限制每次計算分形場可以遞推幾多次。差分取樣組數控制光線命中之後估算法線嘅運算量。兩個參數可以分開調校，由之後嘅幀開始生效。

```mermaid
flowchart TB
    F["分形場"] --> N["表面法線"]
    N --> R["Metal"]
    R --> M["FPS / GPU"]
    R --> C["CSV"]
```

首頁顯示已完成幀嘅 FPS、GPU 命令緩衝區執行時間、系統熱狀態、裝置資料同電量。低、中、高三檔會按機款提供測試起點。內置編輯器可以喺部機度編譯 Metal 著色器。

## 過熱保護

**iOS 或 iPadOS 報嚴重或者臨界熱狀態，App 就會自動停低渲染。** 如果今次想關咗自動停止，去「設定 → 過熱保護」開「熱到臨界都繼續跑」，再確認一次性開關。關 App 就會恢復預設，系統降頻同其他過熱保護照常生效。

## 測試同匯出

1. 揀一個預設，或者手動校兩個負載參數。
2. 開始跑，睇 FPS、GPU 時間同熱狀態。
3. 停低之後喺首頁匯出 CSV。比較測試時用同一個螢幕方向、預覽尺寸同著色器。

CSV 會記錄 UTC 時間、已過時間、完成幀嘅 FPS、幀間隔、GPU 時間、熱狀態、電量百分比、負載參數同測試事件。按負載同熱狀態，每 0.5、1 或 1.8 秒寫一行落暫存檔。

## 系統同安裝

- 支援 iOS 同 iPadOS 17 或以上，iPad 首頁支援打直同打橫。
- 用 Xcode 開工程，揀共享 Scheme MushroomMetal。要喺真機跑就要設定簽名。 [Xcode](MushroomMetal.xcodeproj)
- 喺 GitHub Releases 下載未簽名 ARM64 IPA，簽咗先安裝。 [GitHub Releases](https://github.com/JamesZhou233/MushroomMetal/releases)
- 介面語言有英語、簡體中文、繁體中文、廣東話、日語、西班牙語、法語同德語。

## 貢獻者

- **Cznull** ([@cznull](https://github.com/cznull)) — 呢個分形測試參考嘅原版 WebGL 測試作者。 [vsbm.html](https://github.com/cznull/cznull.github.io/blob/master/vsbm.html)

## 授權

原創 Swift 程式碼、建置設定、本地化資源同文件用 MPL 2.0。分發改過嘅受涵蓋檔案時，要繼續按 MPL 2.0 提供。參考原作嘅 Metal 著色器同 App 美術資源唔喺授權範圍。 [MPL 2.0](LICENSE) · [LICENSE-SCOPE.md](LICENSE-SCOPE.md)

## 儲存庫檔案

- [`App/MushroomMetal.swift`](App/MushroomMetal.swift) — App 入口、首頁、渲染、效能讀數同 CSV
- [`App/Settings.swift`](App/Settings.swift) — 語言、裝置資料、預設、過熱保護同著色器編輯器
- [`App/Fractal.metal`](App/Fractal.metal) — 分形場、光線追蹤、法線同著色
- [`App/Assets.xcassets`](App/Assets.xcassets) · [`App/en.lproj/InfoPlist.strings`](App/en.lproj/InfoPlist.strings) — App 圖示同主畫面嘅本地化名稱
- [`MushroomMetal.xcodeproj`](MushroomMetal.xcodeproj) — Xcode 工程同共享 Scheme
- [`.github/workflows/build.yml`](.github/workflows/build.yml) — ARM64 建置同發佈流程
- [`.gitignore`](.gitignore) — 建置同編輯器檔案忽略規則
