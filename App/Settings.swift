import SwiftUI
import UIKit
import Combine

enum DisplayLanguage: String, CaseIterable, Identifiable {
    case simplified = "zh-Hans", traditional = "zh-Hant", cantonese = "yue-Hant", english = "en"

    var id: String { rawValue }
    var name: String { text("简体中文", "繁體中文", "廣東話", "English") }

    static var initial: DisplayLanguage {
        let tag = Locale.preferredLanguages.first ?? "en"
        if tag.hasPrefix("yue") { return .cantonese }
        if tag.hasPrefix("zh") {
            return ["Hant", "TW", "HK", "MO"].contains(where: { tag.contains($0) }) ? .traditional : .simplified
        }
        return .english
    }

    func text(_ simplified: String, _ traditional: String, _ cantonese: String, _ english: String) -> String {
        switch self {
        case .simplified: simplified
        case .traditional: traditional
        case .cantonese: cantonese
        case .english: english
        }
    }
}

struct LoadPreset {
    let iterations: Int
    let samples: Int
}

@MainActor
struct HardwareProfile {
    let identifier: String
    let device: String
    let chip: String?
    let memory: Double?
    let presets: [LoadPreset]

    init() {
        var info = utsname()
        uname(&info)
        let machine = withUnsafeBytes(of: &info.machine) {
            String(decoding: $0.prefix(while: { $0 != 0 }), as: UTF8.self)
        }
        #if targetEnvironment(simulator)
        identifier = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? machine
        memory = nil
        #else
        identifier = machine
        memory = Double(ProcessInfo.processInfo.physicalMemory) / 1_073_741_824
        #endif

        let spec = Self.models[identifier]
        device = spec?.name ?? UIDevice.current.model
        chip = spec?.chip
        let tier = spec?.tier ?? 0
        presets = [
            LoadPreset(iterations: tier >= 5 ? 4 : 3, samples: 1),
            LoadPreset(iterations: tier >= 5 ? 5 : 4, samples: 1),
            LoadPreset(iterations: tier >= 7 ? 7 : tier >= 3 ? 6 : 5,
                       samples: tier >= 3 ? 2 : 1)
        ]
    }

    // Hardware identifiers and marketing names checked against Apple Support and AppleDB.
    private static let models: [String: (name: String, chip: String, tier: Int)] = {
        let groups: [(String, String, Int, String)] = [
            ("iPhone 11", "A13 Bionic", 0, "iPhone12,1"),
            ("iPhone 11 Pro", "A13 Bionic", 0, "iPhone12,3"),
            ("iPhone 11 Pro Max", "A13 Bionic", 0, "iPhone12,5"),
            ("iPhone SE (2)", "A13 Bionic", 0, "iPhone12,8"),
            ("iPhone 12 mini", "A14 Bionic", 0, "iPhone13,1"),
            ("iPhone 12", "A14 Bionic", 0, "iPhone13,2"),
            ("iPhone 12 Pro", "A14 Bionic", 0, "iPhone13,3"),
            ("iPhone 12 Pro Max", "A14 Bionic", 0, "iPhone13,4"),
            ("iPhone 13 Pro", "A15 Bionic", 2, "iPhone14,2"),
            ("iPhone 13 Pro Max", "A15 Bionic", 2, "iPhone14,3"),
            ("iPhone 13 mini", "A15 Bionic", 1, "iPhone14,4"),
            ("iPhone 13", "A15 Bionic", 1, "iPhone14,5"),
            ("iPhone SE (3)", "A15 Bionic", 1, "iPhone14,6"),
            ("iPhone 14", "A15 Bionic", 2, "iPhone14,7"),
            ("iPhone 14 Plus", "A15 Bionic", 2, "iPhone14,8"),
            ("iPhone 14 Pro", "A16 Bionic", 3, "iPhone15,2"),
            ("iPhone 14 Pro Max", "A16 Bionic", 3, "iPhone15,3"),
            ("iPhone 15", "A16 Bionic", 3, "iPhone15,4"),
            ("iPhone 15 Plus", "A16 Bionic", 3, "iPhone15,5"),
            ("iPhone 15 Pro", "A17 Pro", 4, "iPhone16,1"),
            ("iPhone 15 Pro Max", "A17 Pro", 4, "iPhone16,2"),
            ("iPhone 16 Pro", "A18 Pro", 5, "iPhone17,1"),
            ("iPhone 16 Pro Max", "A18 Pro", 5, "iPhone17,2"),
            ("iPhone 16", "A18", 4, "iPhone17,3"),
            ("iPhone 16 Plus", "A18", 4, "iPhone17,4"),
            ("iPhone 16e", "A18", 3, "iPhone17,5"),
            ("iPhone 17 Pro", "A19 Pro", 6, "iPhone18,1"),
            ("iPhone 17 Pro Max", "A19 Pro", 6, "iPhone18,2"),
            ("iPhone 17", "A19", 5, "iPhone18,3"),
            ("iPhone Air", "A19 Pro", 5, "iPhone18,4"),
            ("iPhone 17e", "A19", 4, "iPhone18,5"),
            ("iPhone 18 Pro", "A20 Pro", 7, "iPhone19,2"),
            ("iPhone 18 Pro Max", "A20 Pro", 7, "iPhone19,3 iPhone19,7"),
            ("iPhone Duo", "A20 Pro", 7, "iPhone19,4"),
            ("iPad (10)", "A14 Bionic", 0, "iPad13,18 iPad13,19"),
            ("iPad (A16)", "A16", 2, "iPad15,7 iPad15,8"),
            ("iPad mini (6)", "A15 Bionic", 1, "iPad14,1 iPad14,2"),
            ("iPad mini (A17 Pro)", "A17 Pro", 3, "iPad16,1 iPad16,2"),
            ("iPad mini (A20 Pro)", "A20 Pro", 6, "iPad19,1 iPad19,2"),
            ("iPad Air (5)", "M1", 4, "iPad13,16 iPad13,17"),
            ("iPad Air 11″ (M2)", "M2", 5, "iPad14,8 iPad14,9"),
            ("iPad Air 13″ (M2)", "M2", 4, "iPad14,10 iPad14,11"),
            ("iPad Air 11″ (M3)", "M3", 6, "iPad15,3 iPad15,4"),
            ("iPad Air 13″ (M3)", "M3", 5, "iPad15,5 iPad15,6"),
            ("iPad Air 11″ (M4)", "M4", 7, "iPad16,8 iPad16,9"),
            ("iPad Air 13″ (M4)", "M4", 6, "iPad16,10 iPad16,11"),
            ("iPad Pro 11″ (4)", "M2", 6, "iPad14,3 iPad14,4"),
            ("iPad Pro 12.9″ (6)", "M2", 5, "iPad14,5 iPad14,6"),
            ("iPad Pro 11″ (M4)", "M4", 8, "iPad16,3 iPad16,4"),
            ("iPad Pro 13″ (M4)", "M4", 7, "iPad16,5 iPad16,6"),
            ("iPad Pro 11″ (M5)", "M5", 9, "iPad17,1 iPad17,2"),
            ("iPad Pro 13″ (M5)", "M5", 8, "iPad17,3 iPad17,4")
        ]
        var result: [String: (String, String, Int)] = [:]
        for (name, chip, tier, ids) in groups {
            for id in ids.split(separator: " ") { result[String(id)] = (name, chip, tier) }
        }
        return result
    }()
}

struct PresetButtons: View {
    let language: DisplayLanguage
    let hardware: HardwareProfile
    let iterations: Int
    let samples: Int
    let apply: (LoadPreset) -> Void

    var body: some View {
        let t = language.text
        VStack(alignment: .leading, spacing: 10) {
            let names = [t("低", "低", "低", "Low"),
                         t("中", "中", "中", "Medium"),
                         t("高", "高", "高", "High")]
            let lights: [Color] = [.green, .yellow, .red]

            Text(t("本机负载预设", "本機負載預設", "呢部機嘅負載預設", "Device presets"))
                .font(.headline)
            HStack(spacing: 12) {
                ForEach(hardware.presets.indices, id: \.self) { index in
                    let preset = hardware.presets[index]
                    let selected = preset.iterations == iterations && preset.samples == samples
                    let shape = RoundedRectangle(cornerRadius: 15)
                    let counts = t(
                        "\(preset.iterations) 次 · \(preset.samples) 组",
                        "\(preset.iterations) 次 · \(preset.samples) 組",
                        "\(preset.iterations) 次 · \(preset.samples) 組",
                        "\(preset.iterations) it. · \(preset.samples) sets"
                    )
                    Button {
                        apply(preset)
                    } label: {
                        VStack(spacing: 5) {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(lights[index])
                                    .frame(width: 8, height: 8)
                                    .accessibilityHidden(true)
                                Text(names[index]).font(.subheadline.weight(.semibold))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                            }
                            Text(counts)
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .frame(maxWidth: .infinity, minHeight: 63)
                        .padding(.horizontal, 3)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: shape)
                        .overlay { shape.strokeBorder(lights[index].opacity(selected ? 1 : 0.45), lineWidth: selected ? 2 : 1) }
                        .contentShape(shape)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(names[index])
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .accessibilityValue(counts)
                    .accessibilityHint(index == 1
                        ? t("推荐档位", "建議檔位", "建議檔位", "Recommended preset")
                        : "")
                }
            }
        }
    }
}

struct DevicePanels: View {
    let language: DisplayLanguage
    let hardware: HardwareProfile

    @State private var batteryLevel: Float = -1
    @State private var batteryState: UIDevice.BatteryState = .unknown
    @Environment(\.scenePhase) private var scenePhase
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        let t = language.text
        VStack(alignment: .leading, spacing: 12) {
            GroupBox(t("设备信息", "裝置資訊", "裝置資料", "Device")) {
                VStack(alignment: .leading, spacing: 9) {
                LabeledContent(t("机型", "機型", "機款", "Model"), value: hardware.device)
                LabeledContent(t("硬件标识", "硬體識別碼", "硬件識別碼", "Hardware ID"), value: hardware.identifier)
                LabeledContent("CPU / SoC", value: hardware.chip.map { "Apple " + $0 } ?? t("未知", "未知", "未能識別", "Unknown"))
                LabeledContent(t("统一内存（系统可见）", "統一記憶體（系統可見）", "統一記憶體（系統可見）", "Unified memory (system-visible)"),
                               value: hardware.memory.map { $0.formatted(.number.precision(.fractionLength(1))) + " GiB" } ?? "—")
                LabeledContent(t("电量", "電量", "電量", "Battery"),
                               value: batteryLevel >= 0 ? Double(batteryLevel).formatted(.percent.precision(.fractionLength(0))) : "—")
            LabeledContent(t("供电状态", "供電狀態", "供電狀態", "Power state"), value: powerState)
                }
                    .font(.subheadline)
        }


        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active {
                UIDevice.current.isBatteryMonitoringEnabled = true
                refreshBattery()
            }
        }
        .onReceive(timer) { _ in
            if scenePhase == .active { refreshBattery() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)) { _ in refreshBattery() }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification)) { _ in refreshBattery() }
    }

    private var powerState: String {
        let t = language.text
        switch batteryState {
        case .unplugged: return t("使用电池", "使用電池", "用緊電池", "On battery")
        case .charging: return t("充电中", "充電中", "充緊電", "Charging")
        case .full: return t("已充满", "已充滿", "充滿咗", "Full")
        default: return "—"
        }
    }

    private func refreshBattery() {
        batteryLevel = UIDevice.current.batteryLevel
        batteryState = UIDevice.current.batteryState
    }
}

struct BenchmarkSettings: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var language: DisplayLanguage
    @Binding var continueWhenHot: Bool
    let activeShader: String
    let applyShader: (String?) async throws -> Void

    @State private var confirmOverride = false

    var body: some View {
        let t = language.text
        NavigationStack {
            Form {
                Section {
                    Toggle(t("临界热状态时继续渲染", "臨界熱狀態時繼續算繪", "熱到臨界都繼續跑", "Keep rendering at critical thermal state"),
                           isOn: Binding(get: { continueWhenHot }, set: { enabled in
                               if enabled { confirmOverride = true } else { continueWhenHot = false }
                           }))
                } header: {
                    Text(t("热状态保护", "熱狀態保護", "過熱保護", "Thermal protection"))
                } footer: {
                    Text(t("默认在严重或临界状态暂停。允许继续仅对本次打开 App 生效。", "預設在嚴重或臨界狀態暫停。允許繼續只在本次開啟 App 有效。", "預設熱到嚴重或臨界就會暫停。繼續跑只會喺今次開 App 生效。", "Rendering pauses at serious or critical by default. The override applies until you quit the app."))
                }

                Section {
                    Picker(t("显示语言", "顯示語言", "顯示語言", "Display language"), selection: $language) {
                        ForEach(DisplayLanguage.allCases) { Text($0.name).tag($0) }
                    }
                    NavigationLink(t("编辑 Metal 着色器", "編輯 Metal 著色器", "改 Metal 著色器", "Edit Metal shader")) {
                        ShaderSourceView(language: language, activeSource: activeShader, apply: applyShader)
                    }
                }
            }
            .navigationTitle(t("设置", "設定", "設定", "Settings"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(t("完成", "完成", "完成", "Done")) { dismiss() }
                }
            }
            .confirmationDialog(t("允许高温下继续渲染？", "允許在高溫下繼續算繪？", "熱到臨界都照跑？", "Allow rendering at high thermal states?"), isPresented: $confirmOverride, titleVisibility: .visible) {
                Button(t("允许继续", "允許繼續", "照跑", "Allow rendering"), role: .destructive) { continueWhenHot = true }
                Button(t("取消", "取消", "取消", "Cancel"), role: .cancel) {}
            } message: {
                Text(t("设备可能进一步发热或降频。系统仍可能暂停或关闭设备。", "裝置可能進一步升溫或降頻。系統仍可能暫停運作或關閉裝置。", "部機可能會再熱啲或者降頻，系統仲係可以暫停運作或者熄機。", "The device may heat up further or throttle. The system can still suspend or shut down the device."))
            }
        }
    }
}

private struct ShaderSourceView: View {
    let language: DisplayLanguage
    let apply: (String?) async throws -> Void
    @State private var draft: String
    @State private var compiling = false
    @State private var error: String?
    @State private var applied = false
    @State private var confirmReset = false

    static let bundledSource = Bundle.main.url(forResource: "Fractal", withExtension: "metal.txt")
        .flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""

    init(language: DisplayLanguage, activeSource: String, apply: @escaping (String?) async throws -> Void) {
        self.language = language
        self.apply = apply
        _draft = State(initialValue: activeSource.isEmpty ? Self.bundledSource : activeSource)
    }

    var body: some View {
        let t = language.text
        VStack(alignment: .leading, spacing: 8) {
            TextEditor(text: $draft)
                .font(.system(.footnote, design: .monospaced))
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .disabled(compiling)
                .accessibilityLabel(t("着色器源码", "著色器原始碼", "著色器原始碼", "Shader source"))
                .onChange(of: draft) { _, _ in
                    if !compiling { applied = false; error = nil }
                }
            if let error {
                ScrollView {
                    Text(error).font(.caption.monospaced()).textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 125)
                .foregroundStyle(.red)
            } else if compiling {
                ProgressView(t("正在编译", "正在編譯", "編譯緊", "Compiling"))
            } else if applied {
                Text(t("已应用，下次启动渲染时生效。", "已套用，下次開始算繪時生效。", "套用咗，下次開始跑就會用。", "Applied for the next render run."))
                    .font(.footnote)
            }
            HStack {
                Button(t("恢复默认", "恢復預設", "還原預設", "Restore default")) { confirmReset = true }
                    .disabled(compiling)
                Spacer()
                Button(t("编译并应用", "編譯並套用", "編譯同套用", "Compile and apply")) { compile(draft) }
                    .buttonStyle(.borderedProminent)
                    .disabled(compiling || draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding()
        .navigationTitle(t("Metal 着色器", "Metal 著色器", "Metal 著色器", "Metal shader"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ShareLink(item: draft) {
                Label(t("分享源码", "分享原始碼", "分享原始碼", "Share source"), systemImage: "square.and.arrow.up")
            }
        }
        .confirmationDialog(t("恢复出厂着色器？", "恢復原始著色器？", "還原內置著色器？", "Restore the bundled shader?"), isPresented: $confirmReset) {
            Button(t("恢复默认", "恢復預設", "還原預設", "Restore default"), role: .destructive) { compile(nil) }
        }
    }

    private func compile(_ source: String?) {
        compiling = true
        applied = false
        error = nil
        Task { @MainActor in
            defer { compiling = false }
            do {
                try await apply(source)
                if source == nil { draft = Self.bundledSource }
                applied = true
            } catch {
                self.error = error.localizedDescription
            }
        }
    }
}
