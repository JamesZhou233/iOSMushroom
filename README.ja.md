# MushroomMetal

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [廣東話](README.yue.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md)

<img src="App/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="MushroomMetal" width="112">

iPhone と iPad 向けのネイティブ GPU 負荷試験ツールです。Metal で 8 乗の Mandelbulb を動画として描画し、端末が温まるにつれて持続描画性能がどう変化するかを測定します。

## 描画負荷

フラクタル反復回数は場の評価ごとの漸化式の反復上限です。差分サンプル組数は、光線の交点で法線を推定する処理量を調整します。両者は独立して変更でき、次に送信するフレームから反映されます。

```mermaid
flowchart TB
    F["フラクタル場"] --> N["表面法線"]
    N --> R["Metal"]
    R --> M["FPS / GPU"]
    R --> C["CSV"]
```

ホーム画面には描画完了フレームの FPS、GPU コマンドバッファの実行時間、システムの熱状態、端末情報、バッテリー状態を表示します。端末別に低・中・高のプリセットがあり、内蔵エディターで Metal シェーダーを端末上でコンパイルできます。

## 温度保護

**iOS または iPadOS の熱状態が重大または危機的になると、描画は自動停止します。** 今回のセッションだけ自動停止を無効にするには、「設定 → 温度保護」で「高温時も描画を続ける」をオンにして確認します。アプリ終了時に既定値に戻ります。システムの温度保護と性能制限は有効です。

## 試験と書き出し

1. プリセットを選ぶか、負荷の二つの項目を手動で指定します。
2. 描画を開始し、FPS、GPU 時間、熱状態を確認します。
3. 描画を停止し、ホーム画面から CSV を書き出します。比較時は画面の向き、プレビューの寸法、シェーダーを揃えてください。

CSV は UTC 時刻、経過時間、完了フレームの FPS、フレーム間隔、GPU 時間、熱状態、電池残量、負荷設定、試験イベントを記録します。負荷と熱状態に応じて 0.5、1、1.8 秒ごとに一時ファイルへ追記します。

## 対応環境とインストール

- iOS と iPadOS 17 以降に対応します。iPad は縦向きと横向きに対応します。
- Xcode プロジェクトを開き、共有スキーム MushroomMetal を選択します。実機で動かすには署名を設定します。 [Xcode](MushroomMetal.xcodeproj)
- GitHub Releases から未署名の ARM64 IPA をダウンロードし、署名してからインストールします。 [GitHub Releases](https://github.com/JamesZhou233/MushroomMetal/releases)
- 対応言語：英語、簡体字中国語、繁体字中国語、広東語、日本語、スペイン語、フランス語、ドイツ語。

## 貢献者

- **Cznull** ([@cznull](https://github.com/cznull)) — この試験が参考にしたオリジナル WebGL ベンチマークの作者。 [vsbm.html](https://github.com/cznull/cznull.github.io/blob/master/vsbm.html)

## ライセンス

独自の Swift コード、ビルド設定、翻訳リソース、文書は MPL 2.0 です。対象ファイルの改変版を配布する場合も MPL 2.0 で提供してください。原作を参考にした Metal シェーダーとアプリの画像素材は対象外です。 [MPL 2.0](LICENSE) · [LICENSE-SCOPE.md](LICENSE-SCOPE.md)

## リポジトリ構成

- [`App/MushroomMetal.swift`](App/MushroomMetal.swift) — アプリの入口、ホーム画面、描画、計測、CSV
- [`App/Settings.swift`](App/Settings.swift) — 言語、端末情報、プリセット、温度保護、シェーダー編集
- [`App/Fractal.metal`](App/Fractal.metal) — フラクタル場、レイ処理、法線、シェーディング
- [`App/Assets.xcassets`](App/Assets.xcassets) · [`App/en.lproj/InfoPlist.strings`](App/en.lproj/InfoPlist.strings) — アイコンとホーム画面の表示名
- [`MushroomMetal.xcodeproj`](MushroomMetal.xcodeproj) — Xcode プロジェクトと共有スキーム
- [`.github/workflows/build.yml`](.github/workflows/build.yml) — ARM64 のビルドとリリース
- [`.gitignore`](.gitignore) — ビルド・エディター生成物の除外設定
