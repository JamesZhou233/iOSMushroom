# MushroomMetal

<img src="App/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="MushroomMetal application icon" width="112">

**A native GPU stress test for iPhone and iPad.** MushroomMetal renders an animated Mandelbulb fractal with Metal and tracks how rendering performance changes as the device warms up. It is designed for sustained-load measurements, comparisons between presets, and shader experiments.

[English](#mushroommetal) · [简体中文](#简体中文) · [繁體中文](#繁體中文) · [廣東話](#廣東話) · [日本語](#日本語) · [Español](#español) · [Français](#français) · [Deutsch](#deutsch)

## A controllable rendering workload

The fragment shader evaluates an eighth-power fractal field along each viewing ray, locates the visible surface, and estimates its normal for shading. **Fractal iterations** set the maximum number of recurrence steps per field evaluation. **Difference sample sets** control the work performed to estimate surface normals at ray hits. The two controls are independent and apply to subsequently submitted frames.

```mermaid
flowchart LR
    subgraph Workload
        I["Fractal iterations"] --> F["Fractal field"]
        S["Difference sample sets"] --> N["Surface normals"]
    end
    F --> R["Metal frame"]
    N --> R
    R --> M["FPS and GPU time"]
    R --> C["CSV log"]
```

The dashboard exposes completed-frame FPS, GPU execution time per command buffer, system thermal state, hardware identification, and battery status. Device presets provide low, medium, and high starting points. The app also bundles an editor for compiling and trying alternate Metal shaders on the device.

## Thermal protection

**Rendering stops automatically when iOS or iPadOS reports a serious or critical thermal state.** To disable the app’s automatic stop for the current session, open **Settings → Thermal protection**, enable **Keep rendering at critical thermal state**, then confirm the one-time override. It resets when the app is closed. System thermal protections, including throttling, remain active.

## Run and export

1. Select a device preset or set both workload controls manually.
2. Start rendering and track frame delivery, GPU time, and thermal state.
3. Stop the run and export its CSV from the dashboard. Compare runs with the same device orientation, preview dimensions, and shader.

The CSV records UTC time, elapsed time, completed-frame FPS, frame interval, GPU time, thermal state, battery percentage, workload settings, and run events. Samples are appended to a temporary file every 0.5, 1, or 1.8 seconds, depending on observed load and thermal state.

## Availability

- **Platforms:** iOS and iPadOS 17 or later. The iPad dashboard adapts to portrait and landscape.
- **Build:** open [MushroomMetal.xcodeproj](MushroomMetal.xcodeproj) in Xcode and select the shared `MushroomMetal` scheme. For a physical device, configure your own signing.
- **Download:** [GitHub Releases](https://github.com/JamesZhou233/MushroomMetal/releases) provides an unsigned ARM64 IPA. Sign it before installing.
- **Interface languages:** English, Simplified Chinese, Traditional Chinese, Cantonese, Japanese, Spanish, French, and German.

## Contributors

- **Cznull** ([@cznull](https://github.com/cznull)) — author of the [original WebGL benchmark](https://github.com/cznull/cznull.github.io/blob/master/vsbm.html) that informed the fractal test.

## License

The original Swift application code, Xcode and CI configuration, localization resources, and documentation are available under the [Mozilla Public License 2.0](LICENSE). Modified covered files must remain available under MPL 2.0 when distributed. See [license scope](LICENSE-SCOPE.md) for exclusions, including the reference-derived Metal shader and app artwork.

## 简体中文

**毒蘑菇测试**是面向 iPhone 和 iPad 的原生 GPU 压力测试工具。它通过 Metal 渲染八次幂 Mandelbulb 分形，可独立调节分形迭代次数和差分取样组数。首页显示 FPS、GPU 帧耗时、系统热状态、设备信息和电量。结束测试后可导出 CSV。设置内置 Metal 着色器编辑器。

**系统热状态达到严重或临界时，App 会自动停止渲染。** 如需关闭本次会话的自动停止，在「设置 → 热状态保护」开启「临界热状态时继续渲染」并确认一次性开关。退出 App 后恢复默认，系统热保护仍然有效。

支持 iOS / iPadOS 17 及以上。可从 GitHub Releases 获取未签名 ARM64 IPA，签名后安装。

## 繁體中文

**毒蘑菇測試**是供 iPhone 和 iPad 使用的原生 GPU 壓力測試工具。它以 Metal 算繪八次冪 Mandelbulb 碎形，可分別調整碎形迭代次數和差分取樣組數。首頁顯示 FPS、GPU 單幀時間、熱狀態、裝置資訊與電量。完成測試後可匯出 CSV，設定內提供 Metal 著色器編輯器。

**系統熱狀態達到嚴重或臨界時，App 會自動停止算繪。** 如需暫時關閉自動停止，請在「設定 → 熱狀態保護」開啟「臨界熱狀態時繼續算繪」並確認。結束 App 後會回復預設，系統熱保護仍然有效。

支援 iOS / iPadOS 17 或更新版本。GitHub Releases 提供未簽名 ARM64 IPA，簽名後即可安裝。

## 廣東話

**毒蘑菇測試**係 iPhone 同 iPad 嘅原生 GPU 壓力測試工具，用 Metal 畫出八次冪 Mandelbulb 分形。分形迭代次數同差分取樣組數可以分開調校。首頁睇到 FPS、GPU 每幀時間、熱狀態、裝置資料同電量。跑完可以匯出 CSV，亦可以喺設定改 Metal 著色器。

**系統報嚴重或者臨界熱狀態，App 就會自動停低。** 如果今次想關咗自動停止，去「設定 → 過熱保護」開「熱到臨界都繼續跑」，再確認一次。關 App 就會恢復預設，系統嘅過熱保護仍然生效。

支援 iOS / iPadOS 17 或以上。GitHub Releases 有未簽名 ARM64 IPA，簽名之後就可以裝。

## 日本語

**毒キノコテスト**は iPhone と iPad 向けのネイティブ GPU 負荷試験ツールです。Metal で 8 乗の Mandelbulb を描画し、反復回数と差分サンプルの組数を個別に調整できます。FPS、GPU 時間、熱状態、デバイス情報、バッテリー残量を表示します。試験結果は CSV に書き出せます。Metal シェーダーも編集できます。

**システムの熱状態が重大または危機的になると、描画は自動停止します。** 今回の試験で停止を無効にするには、「設定 → 温度保護 → 高温時も描画を続ける」を有効にして確認します。アプリを終了すると既定値に戻ります。システムの温度保護は引き続き動作します。

iOS / iPadOS 17 以降に対応。GitHub Releases の未署名 ARM64 IPA は、署名してからインストールしてください。

## Español

**Test de hongo tóxico** somete a la GPU del iPhone o iPad a una carga sostenida. Metal renderiza un fractal Mandelbulb de potencia ocho con controles independientes para las iteraciones y los grupos de diferencias. El panel muestra FPS, tiempo de GPU, estado térmico, datos del dispositivo y batería. Los resultados se exportan a CSV. La app incluye un editor de shaders Metal.

**El renderizado se detiene automáticamente cuando el sistema indica un estado térmico grave o crítico.** Para desactivar la parada durante la sesión, activa y confirma «Seguir renderizando con temperatura crítica» en Ajustes → Protección térmica. La excepción termina al cerrar la app. La protección térmica del sistema sigue activa.

Requiere iOS o iPadOS 17 o posterior. Firma el IPA ARM64 de GitHub Releases antes de instalarlo.

## Français

**Test du champignon toxique** applique une charge prolongée au GPU d’un iPhone ou d’un iPad. Metal affiche une fractale Mandelbulb de puissance huit. Les itérations et les groupes de différences se règlent séparément. Le tableau de bord affiche les FPS, le temps GPU, l’état thermique, les données de l’appareil et la batterie. Les résultats s’exportent en CSV. Un éditeur de shaders Metal est intégré.

**Le rendu s’arrête automatiquement lorsque le système signale un état thermique grave ou critique.** Pour désactiver l’arrêt pendant la session, activez et confirmez « Continuer le rendu en état thermique critique » dans Réglages → Protection thermique. La dérogation prend fin à la fermeture de l’app. La protection thermique du système reste active.

Compatible avec iOS et iPadOS 17 ou ultérieur. Signez l’IPA ARM64 disponible dans GitHub Releases avant l’installation.

## Deutsch

**Giftpilz-Test** erzeugt eine anhaltende GPU-Last auf iPhone und iPad. Metal berechnet einen Mandelbulb achter Potenz. Fraktaliterationen und Differenzgruppen lassen sich getrennt einstellen. Das Dashboard zeigt FPS, GPU-Zeit, Wärmezustand, Gerätedaten und Akkustand. Messdaten können als CSV exportiert werden. Ein Editor für Metal-Shader ist integriert.

**Das Rendering stoppt automatisch bei ernstem oder kritischem Wärmezustand.** Unter Einstellungen → Wärmeschutz lässt sich „Bei kritischem Wärmezustand weiter rendern“ für die aktuelle Sitzung aktivieren und bestätigen. Beim Beenden der App wird die Ausnahme aufgehoben. Der Wärmeschutz des Systems bleibt aktiv.

Für iOS und iPadOS ab Version 17. Die unsignierte ARM64-IPA aus GitHub Releases muss vor der Installation signiert werden.

## Repository map / 文件说明

| 文件或目录 | 用途 |
| --- | --- |
| [`App/MushroomMetal.swift`](App/MushroomMetal.swift) | App 入口和首页。负责 MetalKit 渲染、参数输入、FPS 和 GPU 耗时统计、热暂停及 CSV 记录与导出。 |
| [`App/Settings.swift`](App/Settings.swift) | 语言、机型识别、设备资料与电池读数、低中高预设、热状态设置和着色器编辑器。 |
| [`App/Fractal.metal`](App/Fractal.metal) | GPU 着色器。负责分形场求值、光线步进与求交、差分法线和着色。构建时还会复制一份源码供 App 内编辑器读取。 |
| [`App/Assets.xcassets/`](App/Assets.xcassets) | Xcode 资源目录。`AppIcon.appiconset/AppIcon.png` 是图标，两个 `Contents.json` 为资源目录和图标集提供索引。 |
| [`App/en.lproj/InfoPlist.strings`](App/en.lproj/InfoPlist.strings)、[`yue-Hant`](App/yue-Hant.lproj/InfoPlist.strings)、[`zh-Hans`](App/zh-Hans.lproj/InfoPlist.strings)、[`zh-Hant`](App/zh-Hant.lproj/InfoPlist.strings) | iOS 主屏幕使用的四种本地化 App 名称。App 内界面文字通过 Swift 视图中的语言选项切换。 |
| [`MushroomMetal.xcodeproj/project.pbxproj`](MushroomMetal.xcodeproj/project.pbxproj) | Xcode 工程配置，包含目标、源文件与资源引用、版本、Bundle ID 和构建阶段。 |
| [`MushroomMetal.xcscheme`](MushroomMetal.xcodeproj/xcshareddata/xcschemes/MushroomMetal.xcscheme) | 提供 Xcode 和 Actions 共用的构建与运行方案。 |
| [`.github/workflows/build.yml`](.github/workflows/build.yml) | GitHub Actions 的工具链检查、真机构建、未签名 IPA 打包和日志上传。 |
| [`.gitignore`](.gitignore) | 忽略本地构建输出和个人 Xcode 设置等文件。 |
| [`README.md`](README.md) | 使用、构建、CSV 字段与源码导航。 |

