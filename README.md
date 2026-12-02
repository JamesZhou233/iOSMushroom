# MushroomMetal

原生 iOS/iPadOS 17+ GPU 压力测试。SwiftUI 提供参数和读数，MTKView 按渲染区域的原生像素大小绘制，Metal 着色器计算八次幂 Mandelbulb。默认处于停止状态。

| 参数 | 范围 | 默认 | 行为 |
| --- | --- | --- | --- |
| 分形迭代 i | 1–64 | 5 | 每次场函数求值的迭代上限，逃逸点提前结束 |
| 差分采样组数 | 1–128 | 1 | 每次命中执行的中心差分组数，每组包含六次场函数求值 |

滑块及有效整数在下一次提交的帧生效。FPS 按完成帧统计，GPU 帧耗时取 Metal 命令缓冲区的 GPU 时间戳差值。严重或临界热状态、应用离开前台时暂停。立即停止会停止提交新帧，已经提交的最多一帧会运行到结束。降温后手动启动。

## 与原版的关系

参考 cznull 的 [vsbm.html](https://github.com/cznull/cznull.github.io/blob/master/vsbm.html)。原仓库与该文件中未发现明确的代码复用许可证。此项目独立实现八次幂迭代、中心差分和半径条带颜色。光线步进、求交与光照独立编写，画面和性能数值可能与原版不同。原版末尾固定在三个轴各做一次中心差分，对应本软件的默认一组。

## 构建

在 Xcode 中打开 MushroomMetal.xcodeproj。仓库的 iOS ARM64 Release 工作流在 main 推送时执行，也支持在 Actions 手动运行。成功后从该次运行的 Artifacts 下载 MushroomMetal-unsigned-arm64，ZIP 内含未签名 IPA，需要重新签名后安装。xcodebuild-log 包含编译日志。

## 设备与设置

设置页显示硬件型号、标识、CPU / SoC、系统可见统一内存、电池电量与供电状态。电池数据来自 UIKit。设备机型映射依据 [Apple 的 iPad 识别资料](https://support.apple.com/en-us/108043)、[AppleDB](https://appledb.dev/device-selection/iPads.html) 和 DeviceKit 的硬件标识。无法识别的设备仍可测试，并使用保守预设。

低、中、高预设以芯片等级和屏幕尺寸分档。中档是推荐起点，预设是经验值。设置页还提供当前构建所用的 Metal 源码和四种显示语言。热状态覆盖默认关闭，确认后仅在本次运行期间生效。退到后台仍会暂停。

## CSV

每次测试自动记录，停止后点击导出。按负载每 0.5、1 或 1.8 秒采样。CSV 含 UTC 时间戳、窗口 FPS、最近帧间隔、最近 GPU 帧耗时、热状态、剩余电量和负载参数。iOS 公开接口不提供摄氏温度，temperature_c 保留为空。
