# 毒蘑菇测试 · MushroomMetal

面向 iPhone 和 iPad 的原生 GPU 压力测试工具。SwiftUI 负责界面，MetalKit 按预览区域的原生像素尺寸绘制，Metal 着色器以八次幂 Mandelbulb 分形作为测试负载。支持 iPad 横竖屏。

**当前版本** `0.1.2 Beta（Build 7）` · **系统要求** iOS / iPadOS 17 或更新 · **Bundle ID** `com.banjiyakk.mushroom`

## 开始测试

1. 打开 App，选择首页的低、中、高预设，或直接调整下表中的参数。初次测试可以从低档开始。
2. 点击「开始渲染」。首页显示已完成帧的 FPS、Metal 命令缓冲区的 GPU 帧耗时和系统热状态。设备资料区还会显示机型、硬件标识、CPU / SoC、系统可见的统一内存、电量和供电状态。App 在前台时每秒重新读取电量和供电状态。
3. 点击「立即停止渲染」结束测试，然后点击 CSV 导出按钮，通过系统分享菜单保存记录。

| 参数 | 滑条 | 数字输入 | 初始值 | 影响 |
| --- | --- | --- | --- | --- |
| 分形迭代 `i` | 1–64 | 1–64 | 4 | 限制每次分形场函数求值的迭代次数，满足逃逸条件时可提前结束。 |
| 差分取样组数 | 1–4 | 1–128 | 1 | 控制光线命中表面后用于估算表面法线的中心差分组数，每组进行六次场函数求值。 |

参数在下一次提交新帧时生效。预设按已识别的机型和芯片分档，中档是经验推荐值。未识别的设备会使用保守预设。

## 热状态与着色器

- App 默认在停止状态启动。系统报告严重或临界热状态时，默认暂停渲染。设置中可以为当前 App 会话开启高热继续渲染，iOS 的热管理仍然有效。
- 离开前台时暂停。停止后不再提交新帧，已经提交的最多一帧会继续到完成或失败。高负载可能触发 Metal 命令执行错误，App 会停止当前测试并显示错误。
- 设置支持简体中文、繁體中文、廣東話和英语。Metal 着色器编辑器支持查看、编辑、分享、编译并应用，以及恢复默认源码。编译成功后，下次启动渲染使用新着色器。

## CSV 字段

每次测试会将数据逐行追加到临时 CSV 文件。正常运行时，采样间隔按负载和热状态切换为 0.5、1 或 1.8 秒。测试停止后可导出本次记录。

| 列名 | 含义 |
| --- | --- |
| `timestamp_utc` / `elapsed_s` | UTC 时间戳和距本次测试开始的秒数。 |
| `fps` / `completed_frames` | 当前采样窗口内每秒完成的帧数和完成帧数。 |
| `frame_interval_ms` / `gpu_frame_ms` | 最近两次完成帧之间的时间，以及最近一帧的 GPU 执行时间，单位为毫秒。 |
| `thermal_state` | iOS 提供的离散热状态。 |
| `battery_percent` | iOS 提供的电量百分比。 |
| `iterations` / `difference_sample_sets` | 采样时界面中的分形迭代上限和差分取样组数。 |
| `event` | 开始、停止、热暂停、GPU 错误等事件。普通采样行为空。 |

缺少有效读数的字段会留空。CSV 记录系统热状态档位。

## 构建与安装

- **本地开发**：用 Xcode 打开 [MushroomMetal.xcodeproj](MushroomMetal.xcodeproj)，选择共享 Scheme `MushroomMetal`。真机运行前，在 Signing & Capabilities 配置自己的签名团队和预置描述文件。
- **GitHub Actions**：`main` 收到推送时自动构建，也支持在 [Actions](https://github.com/JamesZhou233/MushroomMetal/actions/workflows/build.yml) 手动运行。工作流在 macOS Runner 上编译 ARM64 Release 真机包，验证 Metal 库并打包。
- **产物**：`MushroomMetal-unsigned-arm64` 包含 `MushroomMetal-unsigned-arm64.ipa`，需用自己的证书签名后安装。`xcodebuild-log` 提供编译日志。

## 仓库文件说明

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

## 参考与授权

项目参考 cznull 的 [`vsbm.html`](https://github.com/cznull/cznull.github.io/blob/master/vsbm.html)。本仓库提供 SwiftUI / Metal 实现，参考了原版的分形数学和部分条带着色细节。原仓库未查到明确的代码复用许可证，原项目的授权范围应向原作者确认。机型识别参考 [Apple 支持](https://support.apple.com/en-us/108043)、[AppleDB](https://appledb.dev/device-selection/iPads.html) 和 [DeviceKit](https://github.com/devicekit/DeviceKit)。
