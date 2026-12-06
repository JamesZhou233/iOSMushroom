# MushroomMetal

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [廣東話](README.yue.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md)

<img src="App/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="MushroomMetal" width="112">

A native GPU stress test for iPhone and iPad. MushroomMetal renders an animated eighth-power Mandelbulb fractal with Metal to measure sustained rendering performance as the device warms up.

## Rendering workload

Fractal iterations cap the number of recurrence steps per field evaluation. Difference sample sets control the work used to estimate surface normals at ray hits. The two controls are independent and apply to subsequent frames.

```mermaid
flowchart TB
    F["Fractal field"] --> N["Surface normals"]
    N --> R["Metal"]
    R --> M["FPS / GPU"]
    R --> C["CSV"]
```

The dashboard shows completed-frame FPS, GPU command-buffer execution time, system thermal state, hardware information, and battery status. Device-specific low, medium, and high presets provide starting points. The built-in editor compiles Metal shaders on the device.

## Thermal protection

**Rendering stops automatically when iOS or iPadOS reports a serious or critical thermal state.** To disable automatic stopping for this session, open Settings → Thermal protection, enable Keep rendering at critical thermal state, and confirm the one-time override. It resets when you close the app. System thermal protection, including throttling, remains active.

## Run and export

1. Select a preset or set both workload controls manually.
2. Start rendering and monitor FPS, GPU time, and thermal state.
3. Stop rendering and export the CSV from the dashboard. Keep the same orientation, preview size, and shader when comparing runs.

The CSV records UTC time, elapsed time, completed-frame FPS, frame interval, GPU time, thermal state, battery percentage, workload settings, and run events. Samples are appended to a temporary file every 0.5, 1, or 1.8 seconds according to load and thermal state.

## Availability

- iOS and iPadOS 17 or later. The iPad dashboard supports portrait and landscape.
- Open the Xcode project and select the shared MushroomMetal scheme. Configure signing to run on a physical device. [Xcode](MushroomMetal.xcodeproj)
- Download the unsigned ARM64 IPA from GitHub Releases and sign it before installation. [GitHub Releases](https://github.com/JamesZhou233/MushroomMetal/releases)
- Interface languages: English, Simplified Chinese, Traditional Chinese, Cantonese, Japanese, Spanish, French, and German.

## Contributors

- **Cznull** ([@cznull](https://github.com/cznull)) — Author of the original WebGL benchmark that informed the fractal test. [vsbm.html](https://github.com/cznull/cznull.github.io/blob/master/vsbm.html)

## License

The original Swift code, build configuration, localization resources, and documentation are licensed under MPL 2.0. Modified covered files must remain available under MPL 2.0 when distributed. The reference-derived Metal shader and app artwork are excluded. [MPL 2.0](LICENSE) · [LICENSE-SCOPE.md](LICENSE-SCOPE.md)

## Repository map

- [`App/MushroomMetal.swift`](App/MushroomMetal.swift) — App entry point, dashboard, rendering, metrics, and CSV
- [`App/Settings.swift`](App/Settings.swift) — Language settings, device information, presets, thermal controls, and shader editor
- [`App/Fractal.metal`](App/Fractal.metal) — Fractal field, ray tracing, normals, and shading
- [`App/Assets.xcassets`](App/Assets.xcassets) · [`App/en.lproj/InfoPlist.strings`](App/en.lproj/InfoPlist.strings) — App icon and localized Home Screen names
- [`MushroomMetal.xcodeproj`](MushroomMetal.xcodeproj) — Xcode project and shared scheme
- [`.github/workflows/build.yml`](.github/workflows/build.yml) — ARM64 build and release workflow
- [`.gitignore`](.gitignore) — Build and editor ignore rules
