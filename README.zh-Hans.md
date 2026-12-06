# MushroomMetal

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [廣東話](README.yue.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md)

<img src="App/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="MushroomMetal" width="112">

面向 iPhone 和 iPad 的原生 GPU 压力测试工具。MushroomMetal 用 Metal 渲染动态八次幂 Mandelbulb 分形，用于测量设备升温过程中的持续渲染性能。

## 渲染负载

分形迭代次数限制每次场函数求值的递推次数。差分取样组数决定光线命中后估算法线的计算量。两个参数可独立调整，并从后续帧起生效。

```mermaid
flowchart TB
    F["分形场"] --> N["表面法线"]
    N --> R["Metal"]
    R --> M["FPS / GPU"]
    R --> C["CSV"]
```

首页显示完成帧的 FPS、GPU 命令缓冲区执行耗时、系统热状态、设备信息和电量。低、中、高档按设备提供测试起点。内置编辑器可在设备上编译 Metal 着色器。

## 热状态保护

**当 iOS 或 iPadOS 报告严重或临界热状态时，渲染会自动停止。** 如需关闭本次会话的自动停止，请在「设置 → 热状态保护」开启「临界热状态时继续渲染」，并确认一次性开关。关闭 App 后恢复默认，系统降频等热保护仍然有效。

## 测试与导出

1. 选择一个预设，或手动设置两项负载参数。
2. 开始渲染，观察 FPS、GPU 耗时和热状态。
3. 停止渲染，从首页导出 CSV。比较测试时使用相同的屏幕方向、预览尺寸和着色器。

CSV 记录 UTC 时间、经过时间、完成帧 FPS、帧间隔、GPU 耗时、热状态、电量百分比、负载参数和测试事件。按负载与热状态每 0.5、1 或 1.8 秒向临时文件追加一条记录。

## 系统与安装

- 支持 iOS 和 iPadOS 17 及以上，iPad 首页适配横屏和竖屏。
- 打开 Xcode 工程并选择共享方案 MushroomMetal。真机运行需配置签名。 [Xcode](MushroomMetal.xcodeproj)
- 从 GitHub Releases 下载未签名 ARM64 IPA，签名后安装。 [GitHub Releases](https://github.com/JamesZhou233/MushroomMetal/releases)
- 界面语言：英语、简体中文、繁體中文、廣東話、日本語、西班牙语、法语和德语。

## 贡献者

- **Cznull** ([@cznull](https://github.com/cznull)) — 本分形测试所参考的原版 WebGL 测试作者。 [vsbm.html](https://github.com/cznull/cznull.github.io/blob/master/vsbm.html)

## 许可证

原创 Swift 代码、构建配置、本地化资源和文档采用 MPL 2.0。分发修改过的受覆盖文件时，须继续按 MPL 2.0 提供。参考原作的 Metal 着色器和 App 美术资源不在授权范围内。 [MPL 2.0](LICENSE) · [LICENSE-SCOPE.md](LICENSE-SCOPE.md)

## 仓库文件

- [`App/MushroomMetal.swift`](App/MushroomMetal.swift) — 应用入口、首页、渲染、性能读数和 CSV
- [`App/Settings.swift`](App/Settings.swift) — 语言、设备信息、预设、热保护和着色器编辑器
- [`App/Fractal.metal`](App/Fractal.metal) — 分形场、光线追踪、法线和着色
- [`App/Assets.xcassets`](App/Assets.xcassets) · [`App/en.lproj/InfoPlist.strings`](App/en.lproj/InfoPlist.strings) — 应用图标及主屏幕本地化名称
- [`MushroomMetal.xcodeproj`](MushroomMetal.xcodeproj) — Xcode 工程和共享方案
- [`.github/workflows/build.yml`](.github/workflows/build.yml) — ARM64 构建和发布工作流
- [`.gitignore`](.gitignore) — 构建及编辑器文件忽略规则
