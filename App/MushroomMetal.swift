import SwiftUI
import MetalKit
import QuartzCore
import UIKit

@main
struct MushroomMetalApp: App {
    var body: some Scene {
        WindowGroup { BenchmarkView() }
    }
}

struct BenchmarkView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var renderer = Renderer()

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                let wide = geometry.size.width > 720 && geometry.size.width > geometry.size.height
                let layout = wide
                    ? AnyLayout(HStackLayout(alignment: .top, spacing: 20))
                    : AnyLayout(VStackLayout(spacing: 16))
                layout {
                    preview(height: wide ? max(240, geometry.size.height - 32)
                                        : max(220, geometry.size.height * 0.58))
                    controls.frame(width: wide ? 280 : nil)
                }
                .padding(16)
            }
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            renderer.setActive(phase == .active)
        }
    }

    private func preview(height: CGFloat) -> some View {
        MetalSurface(renderer: renderer)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(.black)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .accessibilityLabel("GPU 分形渲染画面")
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("MushroomMetal").font(.title2.bold())
            HStack {
                metric("FPS", renderer.fps.map { $0.formatted(.number.precision(.fractionLength(1))) } ?? "—")
                metric("GPU 帧耗时", renderer.gpuMS.map { $0.formatted(.number.precision(.fractionLength(2))) + " ms" } ?? "—")
                metric("热状态", renderer.thermalLabel)
            }
            LoadField(label: "分形迭代 i", value: $renderer.iterations, range: 1...64)
            LoadField(label: "差分采样组数", value: $renderer.samples, range: 1...128)
            Button {
                if renderer.running { renderer.stop() } else { renderer.start() }
            } label: {
                Text(renderer.running ? "立即停止渲染" : "开始渲染")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(renderer.running ? .red : .accentColor)
            .disabled(!renderer.running && !renderer.canStart)
            if let message = renderer.message {
                Text(message).font(.footnote).foregroundStyle(.secondary)
            }
        }
    }

    private func metric(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.subheadline.monospacedDigit())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

private struct LoadField: View {
    let label: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    @State private var input = ""
    @FocusState private var editing: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(label).font(.subheadline)
                Slider(value: Binding(
                    get: { Double(value) },
                    set: { newValue in
                        value = Int(newValue)
                        input = String(value)
                    }
                ), in: Double(range.lowerBound)...Double(range.upperBound), step: 1)
                .accessibilityLabel(label)
            }
            TextField(label, text: $input)
                .labelsHidden()
                .accessibilityLabel(label + "数字输入")
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .multilineTextAlignment(.trailing)
                .frame(width: 62)
                .focused($editing)
                .onAppear { input = String(value) }
                .onChange(of: input) { _, str in
                    if let number = Int(str), range.contains(number) { value = number }
                }
                .onChange(of: editing) { _, focused in
                    if !focused { input = String(value) }
                }
            if editing {
                Button("完成") { editing = false }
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

    @Published var iterations = 5
    @Published var samples = 1
    @Published private(set) var running = false
    @Published private(set) var fps: Double?
    @Published private(set) var gpuMS: Double?
    @Published private(set) var thermal = ProcessInfo.processInfo.thermalState
    @Published private(set) var message: String?

    private weak var view: MTKView?
    private var queue: MTLCommandQueue?
    private var pipeline: MTLRenderPipelineState?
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

    override init() {
        super.init()
        observer = NotificationCenter.default.addObserver(
            forName: ProcessInfo.thermalStateDidChangeNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.checkThermal() }
        }
    }

    deinit {
        if let observer { NotificationCenter.default.removeObserver(observer) }
    }

    var thermalLabel: String {
        switch thermal {
        case .nominal: "正常"
        case .fair: "升温"
        case .serious: "严重"
        case .critical: "临界"
        @unknown default: "未知"
        }
    }

    private var thermalAllowsRendering: Bool { thermal == .nominal || thermal == .fair }
    var canStart: Bool { active && thermalAllowsRendering && ready }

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
            self.queue = queue
            DispatchQueue.main.async { [weak self] in self?.ready = true }
        } catch {
            let description = error.localizedDescription
            DispatchQueue.main.async { [weak self] in
                self?.message = "Metal 初始化失败：\(description)"
            }
        }
        view.isPaused = !running
    }

    func setActive(_ active: Bool) {
        self.active = active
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
        view?.isPaused = false
    }

    func stop() {
        view?.isPaused = true
        if running { generation += 1 }
        running = false
        fps = nil
        gpuMS = nil
    }

    private func checkThermal() {
        thermal = ProcessInfo.processInfo.thermalState
        if !thermalAllowsRendering && running {
            stop()
            message = "系统热状态已触发暂停。降温后可手动恢复。"
        }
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
            stop()
            message = "GPU 已停止：\(error ?? "命令执行失败")"
            return
        }
        frames += 1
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
