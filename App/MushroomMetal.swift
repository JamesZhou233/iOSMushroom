// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy was not distributed with this file, you can
// obtain one at https://mozilla.org/MPL/2.0/.

import SwiftUI
import MetalKit
import QuartzCore
import UIKit
import Combine

@main
struct MushroomMetalApp: App {
    var body: some Scene {
        WindowGroup { BenchmarkView() }
    }
}

struct BenchmarkView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var renderer = Renderer()
    @AppStorage("displayLanguage") private var language = DisplayLanguage.initial
    @AppStorage("christmasSkinEnabled") private var christmasSkinEnabled = true
    @AppStorage("christmasAppearance") private var christmasAppearance = ChristmasAppearance.light
    @State private var christmasSeason = ChristmasAppearance.isInSeason()
    private let seasonClock = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    private var christmasSkin: ChristmasAppearance? {
        christmasSkinEnabled && christmasSeason ? christmasAppearance : nil
    }

    private var panelColor: Color {
        christmasSkin?.panel ?? Color(uiColor: .secondarySystemGroupedBackground)
    }

    @State private var settingsOpen = false
    @State private var hardware = HardwareProfile()

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                let wide = geometry.size.width > 720 && geometry.size.width > geometry.size.height
                let layout = wide
                    ? AnyLayout(HStackLayout(alignment: .top, spacing: 20))
                    : AnyLayout(VStackLayout(spacing: 16))
                VStack(alignment: .leading, spacing: 16) {
                    header
                    layout {
                        preview(height: wide ? max(240, geometry.size.height - 100)
                                            : max(200, min(460, geometry.size.height * 0.43)))
                        controls.frame(width: wide ? 320 : nil)
                    }
                }
                .frame(maxWidth: 1380)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
            }
        }
        .background {
            if let christmasSkin {
                ChristmasBackdrop(appearance: christmasSkin)
            } else {
                Color(uiColor: .systemGroupedBackground).ignoresSafeArea()
            }
        }
        .tint(christmasSkin?.accent ?? .accentColor)
        .environment(\.locale, Locale(identifier: language.rawValue))
        .sheet(isPresented: $settingsOpen) {
            BenchmarkSettings(language: $language,
                              continueWhenHot: $renderer.continueWhenHot,
                              showChristmasSettings: christmasSeason,
                              christmasSkinEnabled: $christmasSkinEnabled,
                              christmasAppearance: $christmasAppearance,
                              activeShader: renderer.activeShader,
                              applyShader: renderer.applyShader)
        }
        .preferredColorScheme(christmasSkin?.colorScheme)
        .onChange(of: scenePhase, initial: true) { _, phase in
            renderer.setActive(phase == .active)
            if phase == .active { refreshChristmasSeason() }
        }
        .onReceive(seasonClock) { _ in
            if scenePhase == .active { refreshChristmasSeason() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            refreshChristmasSeason()
        }
    }

    private func refreshChristmasSeason() {
        christmasSeason = ChristmasAppearance.isInSeason()
    }

    private var header: some View {
        HStack(spacing: 10) {
            if let christmasSkin {
                Image(systemName: "snowflake")
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(christmasSkin.accent)
                    .frame(width: 42, height: 42)
                    .background(christmasSkin.accent.opacity(0.13), in: Circle())
                    .accessibilityHidden(true)
            }
            Text(language.text("毒蘑菇测试", "毒蘑菇測試", "毒蘑菇測試", "Toxic Mushroom Test"))
                .font(.title2.weight(.heavy))
                .minimumScaleFactor(0.73)
                .lineLimit(1)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button { settingsOpen = true } label: {
                Label(language.text("设置", "設定", "設定", "Settings"), systemImage: "gearshape")
                    .labelStyle(.iconOnly)
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .background(panelColor, in: RoundedRectangle(cornerRadius: 13))
            }
            .buttonStyle(.plain)
        }
    }

    private func preview(height: CGFloat) -> some View {
        MetalSurface(renderer: renderer)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(.black)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(christmasSkin?.trim ?? .white.opacity(0.12),
                                  lineWidth: christmasSkin == nil ? 1 : 2)
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .topTrailing) {
                if let christmasSkin {
                    Image(systemName: "snowflake")
                        .foregroundStyle(.white, christmasSkin.trim)
                        .padding(10)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .accessibilityLabel(language.text("GPU 分形渲染画面", "GPU 碎形算繪畫面", "GPU 分形畫面", "GPU fractal preview"))
    }

    private var controls: some View {
        let t = language.text
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                metric("FPS", renderer.fps.map { $0.formatted(.number.precision(.fractionLength(1))) } ?? "—")
                metric(t("GPU 帧耗时", "GPU 單幀時間", "GPU 每幀時間", "GPU frame"), renderer.gpuMS.map { $0.formatted(.number.precision(.fractionLength(2))) + " ms" } ?? "—")
                metric(t("热状态", "熱狀態", "熱狀態", "Thermal"), renderer.thermalLabel(language))
            }
            VStack(spacing: 10) {
                LoadField(label: t("分形迭代 i", "碎形迭代 i", "分形迭代 i", "Fractal iterations i"), language: language, value: $renderer.iterations, range: 1...64)
                LoadField(label: t("差分采样组数", "差分取樣組數", "差分取樣組數", "Difference sample sets"), language: language, value: $renderer.samples, range: 1...128, sliderMaximum: 4)
            }
            .padding(13)
            .background(panelColor, in: RoundedRectangle(cornerRadius: 16))
            Button {
                if renderer.running { renderer.stop() } else { renderer.start() }
            } label: {
                Text(renderer.running
                    ? t("立即停止渲染", "立即停止算繪", "即刻停低", "Stop rendering")
                    : t("开始渲染", "開始算繪", "開始跑", "Start rendering"))
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 30)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.roundedRectangle(radius: 13))
            .tint(renderer.running ? .red : (christmasSkin?.accent ?? .accentColor))
            .disabled(!renderer.running && !renderer.canStart)
            PresetButtons(language: language, hardware: hardware,
                          iterations: renderer.iterations, samples: renderer.samples) { preset in
                renderer.iterations = preset.iterations
                renderer.samples = preset.samples
            }
            if let csv = renderer.csvURL, !renderer.running {
                ShareLink(item: csv) {
                    Label(t("导出运行 CSV", "匯出測試 CSV", "匯出今次 CSV", "Export run CSV"),
                          systemImage: "square.and.arrow.up")
                }
            }
            if let message = renderer.message {
                Text(message.text(language)).font(.footnote).foregroundStyle(.secondary)
            }
            DevicePanels(language: language, hardware: hardware)
        }
    }

    private func metric(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.headline.monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.68)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 11)
        .background(panelColor, in: RoundedRectangle(cornerRadius: 13))
        .accessibilityElement(children: .combine)
    }
}

private struct ChristmasBackdrop: View {
    let appearance: ChristmasAppearance

    var body: some View {
        ZStack {
            LinearGradient(colors: appearance.background, startPoint: .topLeading, endPoint: .bottomTrailing)
            Canvas { context, size in
                for index in 0..<42 {
                    let x = size.width * CGFloat((index * 53 + 11) % 107) / 107
                    let y = size.height * CGFloat((index * 73 + 19) % 113) / 113
                    let diameter = CGFloat(index % 4 + 2)
                    let dot = Path(ellipseIn: CGRect(x: x, y: y, width: diameter, height: diameter))
                    let color = index.isMultiple(of: 5) ? appearance.trim : appearance.accent
                    context.fill(dot, with: .color(color.opacity(0.24)))
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct LoadField: View {
    let label: String
    let language: DisplayLanguage
    @Binding var value: Int
    let range: ClosedRange<Int>
    var sliderMaximum: Int? = nil
    @State private var input = ""
    @FocusState private var editing: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(label).font(.subheadline)
                Slider(value: Binding(
                    get: { Double(min(value, sliderMaximum ?? range.upperBound)) },
                    set: { newValue in
                        value = Int(newValue)
                        input = String(value)
                    }
                ), in: Double(range.lowerBound)...Double(sliderMaximum ?? range.upperBound), step: 1)
                .accessibilityLabel(label)
            }
            TextField(label, text: $input)
                .labelsHidden()
                .accessibilityLabel(label + language.text("数字输入", "數字輸入", "輸入數字", " number entry"))
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .multilineTextAlignment(.trailing)
                .frame(width: 62)
                .focused($editing)
                .onAppear { input = String(value) }
                .onChange(of: input) { _, str in
                    if let number = Int(str), range.contains(number) { value = number }
                }
                .onChange(of: value) { _, number in
                    if !editing { input = String(number) }
                }
                .onChange(of: editing) { _, focused in
                    if !focused { input = String(value) }
                }
            if editing {
                Button(language.text("完成", "完成", "完成", "Done")) { editing = false }
                    .font(.footnote)
            }
        }
    }
}

private struct MetalSurface: UIViewRepresentable {
    let renderer: Renderer

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
        view.colorPixelFormat = .bgra8Unorm
        view.autoResizeDrawable = true
        view.clearColor = MTLClearColorMake(0, 0, 0, 1)
        view.isPaused = true
        renderer.attach(view)
        return view
    }

    func updateUIView(_ view: MTKView, context: Context) {}
}

@MainActor
private final class Renderer: NSObject, ObservableObject, MTKViewDelegate {
    private struct Uniforms {
        var width: Float
        var height: Float
        var angle: Float
        var iterations: UInt32
        var samples: UInt32
    }

    @Published var iterations = 4
    @Published var samples = 1
    @Published private(set) var running = false
    @Published private(set) var fps: Double?
    @Published private(set) var gpuMS: Double?
    @Published private(set) var thermal = ProcessInfo.processInfo.thermalState
    enum Status {
        case setup(String), stopped(String?), thermal, csv

        func text(_ language: DisplayLanguage) -> String {
            let t = language.text
            switch self {
            case let .setup(detail):
                return t("Metal 初始化失败", "Metal 初始化失敗", "開唔到 Metal", "Metal setup failed") + " · " + detail
            case let .stopped(detail):
                let label = t("GPU 已停止", "GPU 已停止", "GPU 停咗", "GPU stopped")
                return detail.map { label + " · " + $0 } ?? label
            case .csv:
                return t("无法写入 CSV。", "無法寫入 CSV。", "寫唔到 CSV。", "Could not write CSV.")
            case .thermal:
                return t("因高温暂停。降温后可手动恢复。", "因高溫暫停。降溫後可手動恢復。", "太熱所以停咗。凍返就可以手動再跑。", "Paused due to heat. Resume manually after cooling.")
            }
        }
    }

    @Published private(set) var message: Status?
    @Published var continueWhenHot = false {
        didSet { checkThermal() }
    }

    private weak var view: MTKView?
    private var queue: MTLCommandQueue?
    private var pipeline: MTLRenderPipelineState?
    private var bundledPipeline: MTLRenderPipelineState?
    private(set) var activeShader = ""
    @Published private var compilingShader = false
    private var observer: NSObjectProtocol?
    @Published private var active = false
    @Published private var ready = false
    private var inFlight = false
    private var generation = 0
    private var startTime = 0.0
    private var windowStart = 0.0
    private var frames = 0
    private var gpuFrames = 0
    private var gpuTotal = 0.0
    @Published private(set) var csvURL: URL?
    private var csvFile: FileHandle?
    private var csvTimer: Timer?
    private var csvWindowStart = 0.0
    private var csvFrames = 0
    private var previousFrame: Double?
    private var frameIntervalMS: Double?
    private var lastGPUFrameMS: Double?
    private var csvEvent = ""
    private let csvDate = ISO8601DateFormatter()

    override init() {
        super.init()
        csvDate.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        observer = NotificationCenter.default.addObserver(
            forName: ProcessInfo.thermalStateDidChangeNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.checkThermal() }
        }
    }

    deinit {
        if let observer { NotificationCenter.default.removeObserver(observer) }
        csvTimer?.invalidate()
        try? csvFile?.close()
    }

    func thermalLabel(_ language: DisplayLanguage) -> String {
        let t = language.text
        switch thermal {
        case .nominal: return t("正常", "正常", "正常", "Normal")
        case .fair: return t("升温", "升溫", "暖咗", "Elevated")
        case .serious: return t("严重", "嚴重", "好熱", "Serious")
        case .critical: return t("临界", "臨界", "熱到臨界", "Critical")
        @unknown default: return t("未知", "未知", "未知", "Unknown")
        }
    }

    private var thermalAllowsRendering: Bool {
        switch thermal {
        case .nominal, .fair: return true
        case .serious, .critical: return continueWhenHot
        @unknown default: return false
        }
    }
    var canStart: Bool { active && thermalAllowsRendering && ready && !compilingShader }

    func attach(_ view: MTKView) {
        self.view = view
        view.delegate = self
        view.preferredFramesPerSecond = UIScreen.main.maximumFramesPerSecond
        do {
            guard let device = view.device,
                  let queue = device.makeCommandQueue(),
                  let library = device.makeDefaultLibrary(),
                  let vertex = library.makeFunction(name: "fullscreenVertex"),
                  let fragment = library.makeFunction(name: "fractalFragment") else {
                throw CocoaError(.featureUnsupported)
            }
            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = vertex
            descriptor.fragmentFunction = fragment
            descriptor.colorAttachments[0].pixelFormat = view.colorPixelFormat
            pipeline = try device.makeRenderPipelineState(descriptor: descriptor)
            bundledPipeline = pipeline
            self.queue = queue
            DispatchQueue.main.async { [weak self] in self?.ready = true }
        } catch {
            let description = error.localizedDescription
            DispatchQueue.main.async { [weak self] in
                self?.message = .setup(description)
            }
        }
        view.isPaused = !running
    }

    enum ShaderError: LocalizedError {
        case missingEntryPoints

        var errorDescription: String? { "Metal: fullscreenVertex / fractalFragment required." }
    }

    func applyShader(_ source: String?) async throws {
        guard !compilingShader, let view, let device = view.device, let bundledPipeline else {
            throw CocoaError(.featureUnsupported)
        }
        compilingShader = true
        defer { compilingShader = false }
        if let source {
            let options = MTLCompileOptions()
            options.fastMathEnabled = false
            let library = try await device.makeLibrary(source: source, options: options)
            guard let vertex = library.makeFunction(name: "fullscreenVertex"),
                  let fragment = library.makeFunction(name: "fractalFragment") else {
                throw ShaderError.missingEntryPoints
            }
            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = vertex
            descriptor.fragmentFunction = fragment
            descriptor.colorAttachments[0].pixelFormat = view.colorPixelFormat
            let newPipeline = try await device.makeRenderPipelineState(descriptor: descriptor)
            if running { stop(reason: "shader_changed") }
            pipeline = newPipeline
        } else {
            if running { stop(reason: "shader_changed") }
            pipeline = bundledPipeline
        }
        activeShader = source ?? ""
    }

    func setActive(_ active: Bool) {
        self.active = active
        if active { UIDevice.current.isBatteryMonitoringEnabled = true }
        if !active { stop() }
        checkThermal()
    }

    func start() {
        checkThermal()
        guard canStart else { return }
        generation += 1
        startTime = CACurrentMediaTime()
        resetWindow(at: startTime)
        message = nil
        running = true
        startCSV()
        view?.isPaused = false
    }

    func stop() { stop(reason: "stopped") }

    private func stop(reason: String) {
        view?.isPaused = true
        if running {
            generation += 1
            csvEvent = reason
            sampleCSV(reschedule: false)
        }
        csvTimer?.invalidate()
        csvTimer = nil
        try? csvFile?.close()
        csvFile = nil
        running = false
        fps = nil
        gpuMS = nil
    }

    private func checkThermal() {
        thermal = ProcessInfo.processInfo.thermalState
        if !thermalAllowsRendering && running {
            stop(reason: "thermal_pause")
            message = .thermal
        }
    }

    private func startCSV() {
        csvWindowStart = CACurrentMediaTime()
        csvFrames = 0
        previousFrame = nil
        frameIntervalMS = nil
        lastGPUFrameMS = nil
        let id = UUID().uuidString
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("MushroomMetal-\(id).csv")
        do {
            let header = "timestamp_utc,elapsed_s,fps,frame_interval_ms,gpu_frame_ms,thermal_state,battery_percent,iterations,difference_sample_sets,completed_frames,event\n"
            try Data(header.utf8).write(to: url)
            csvFile = try FileHandle(forWritingTo: url)
            try csvFile?.seekToEnd()
            csvURL = url
            csvEvent = "started"
            sampleCSV()
        } catch {
            message = .csv
        }
    }

    private func sampleCSV(reschedule: Bool = true) {
        guard let csvFile else { return }
        let now = CACurrentMediaTime()
        let elapsed = now - csvWindowStart
        let frameRate = csvEvent == "started" || elapsed < 0.05 ? nil : Double(csvFrames) / elapsed
        let battery = UIDevice.current.batteryLevel
        let heat: String
        switch ProcessInfo.processInfo.thermalState {
        case .nominal: heat = "nominal"
        case .fair: heat = "fair"
        case .serious: heat = "serious"
        case .critical: heat = "critical"
        @unknown default: heat = "unknown"
        }

        func number(_ value: Double?) -> String {
            guard let value else { return "" }
            return String(format: "%.3f", locale: Locale(identifier: "en_US_POSIX"), value)
        }

        let columns = [
            csvDate.string(from: Date()), number(now - startTime), number(frameRate),
            number(csvFrames > 0 ? frameIntervalMS : nil),
            number(csvFrames > 0 ? lastGPUFrameMS : nil), heat,
            (0...1).contains(battery) ? String(Int((Double(battery) * 100).rounded())) : "",
            String(iterations), String(samples), String(csvFrames), csvEvent
        ]
        do {
            try csvFile.write(contentsOf: Data((columns.joined(separator: ",") + "\n").utf8))
        } catch {
            self.csvFile = nil
            try? csvFile.close()
            message = .csv
            return
        }
        csvWindowStart = now
        csvFrames = 0
        csvEvent = ""
        guard reschedule else { return }
        let load = (lastGPUFrameMS ?? 0) * (frameRate ?? 0) / 1000
        let interval: TimeInterval
        if heat == "serious" || heat == "critical" || load >= 0.8 || (frameRate ?? 60) < 15 {
            interval = 0.5
        } else if load >= 0.4 {
            interval = 1
        } else {
            interval = 1.8
        }
        let timer = Timer(timeInterval: interval, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.sampleCSV() }
        }
        csvTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private func resetWindow(at time: Double) {
        windowStart = time
        frames = 0
        gpuFrames = 0
        gpuTotal = 0
    }

    nonisolated func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    nonisolated func draw(in view: MTKView) {
        MainActor.assumeIsolated { drawFrame(in: view) }
    }

    private func drawFrame(in view: MTKView) {
        guard running, !inFlight else { return }
        if ProcessInfo.processInfo.thermalState != thermal { checkThermal() }
        guard running, let pipeline, let command = queue?.makeCommandBuffer(),
              let pass = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable,
              let encoder = command.makeRenderCommandEncoder(descriptor: pass) else { return }

        let time = CACurrentMediaTime() - startTime
        var uniforms = Uniforms(width: Float(drawable.texture.width),
                                height: Float(drawable.texture.height),
                                angle: Float(time.truncatingRemainder(dividingBy: 62.831853)) * 0.1,
                                iterations: UInt32(iterations),
                                samples: UInt32(samples))
        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentBytes(&uniforms, length: MemoryLayout<Uniforms>.stride, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()

        let submittedGeneration = generation
        inFlight = true
        command.addCompletedHandler { [weak self] result in
            let completed = result.status == .completed
            let error = result.error?.localizedDescription
            let gpuDuration = result.gpuStartTime > 0 ? result.gpuEndTime - result.gpuStartTime : 0
            let now = CACurrentMediaTime()
            DispatchQueue.main.async {
                self?.finishFrame(generation: submittedGeneration, completed: completed,
                                  error: error, gpuDuration: gpuDuration, now: now)
            }
        }
        command.present(drawable)
        command.commit()
    }

    private func finishFrame(generation: Int, completed: Bool, error: String?,
                             gpuDuration: Double, now: Double) {
        inFlight = false
        guard generation == self.generation, running else { return }
        guard completed else {
            stop(reason: "gpu_error")
            message = .stopped(error)
            return
        }
        frames += 1
        csvFrames += 1
        frameIntervalMS = previousFrame.map { (now - $0) * 1000 }
        previousFrame = now
        lastGPUFrameMS = gpuDuration > 0 ? gpuDuration * 1000 : nil
        if gpuDuration > 0 {
            gpuFrames += 1
            gpuTotal += gpuDuration
        }
        let elapsed = now - windowStart
        if elapsed >= 0.5 {
            fps = Double(frames) / elapsed
            gpuMS = gpuFrames > 0 ? 1000 * gpuTotal / Double(gpuFrames) : nil
            resetWindow(at: now)
        }
    }
}
