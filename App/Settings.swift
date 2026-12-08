// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy was not distributed with this file, you can
// obtain one at https://mozilla.org/MPL/2.0/.

import SwiftUI
import UniformTypeIdentifiers
import UIKit
import Combine

enum DisplayLanguage: String, CaseIterable, Identifiable {
    case simplified = "zh-Hans", traditional = "zh-Hant", cantonese = "yue-Hant", english = "en"
    case japanese = "ja", spanish = "es", french = "fr", german = "de"

    var id: String { rawValue }
    var name: String {
        switch self {
        case .simplified: "简体中文"
        case .traditional: "繁體中文"
        case .cantonese: "廣東話"
        case .english: "English"
        case .japanese: "日本語"
        case .spanish: "Español"
        case .french: "Français"
        case .german: "Deutsch"
        }
    }

    static var initial: DisplayLanguage {
        let tag = Locale.preferredLanguages.first ?? "en"
        if tag.hasPrefix("yue") { return .cantonese }
        if tag.hasPrefix("zh") {
            return ["Hant", "TW", "HK", "MO"].contains(where: { tag.contains($0) }) ? .traditional : .simplified
        }
        return DisplayLanguage(rawValue: String(tag.prefix(2))) ?? .english
    }

    func text(_ simplified: String, _ traditional: String, _ cantonese: String, _ english: String) -> String {
        switch self {
        case .simplified: simplified
        case .traditional: traditional
        case .cantonese: cantonese
        case .english: english
        case .japanese, .spanish, .french, .german:
            Self.translations[self]?[english] ?? english
        }
    }

    func presetCounts(_ preset: LoadPreset) -> String {
        switch self {
        case .japanese: "\(preset.iterations) 回 · \(preset.samples) 組"
        case .spanish: "\(preset.iterations) iter. · \(preset.samples) gr."
        case .french: "\(preset.iterations) it. · \(preset.samples) gr."
        case .german: "\(preset.iterations) Iter. · \(preset.samples) Gr."
        default: text(
            "\(preset.iterations) 次 · \(preset.samples) 组",
            "\(preset.iterations) 次 · \(preset.samples) 組",
            "\(preset.iterations) 次 · \(preset.samples) 組",
            "\(preset.iterations) it. · \(preset.samples) sets"
        )
        }
    }

    private static let translations: [DisplayLanguage: [String: String]] = [
        .japanese: [
            "Christmas skin": "クリスマステーマ",
            "Christmas appearance": "クリスマスの外観",
            "Light": "ライト",
            "Dark": "ダーク",
            "Active from December 1 until January 3 at midnight, local time.": "端末の現地時刻で12月1日から1月3日午前0時まで有効です。",
            "Low": "低",
            "Medium": "中",
            "High": "高",
            "Device presets": "デバイス別プリセット",
            "Recommended preset": "推奨プリセット",
            "Device": "デバイス",
            "Model": "モデル",
            "Hardware ID": "ハードウェア ID",
            "Unknown": "不明",
            "Unified memory (system-visible)": "ユニファイドメモリ（システム認識分）",
            "Battery (system API)": "バッテリー（システムAPI）",
            "Compare battery reading": "バッテリー残量を比較",
            "Status bar": "ステータスバー",
            "External diagnostic": "外部診断",
            "Enter a reading from 0 to 100%.": "0〜100%の値を入力してください。",
            "Remove reference": "参照値を削除",
            "Reference is a snapshot, not a live reading.": "参照値は記録時点の値です。",
            "Battery": "バッテリー",
            "Power state": "電源状態",
            "On battery": "バッテリー駆動",
            "Charging": "充電中",
            "Full": "充電完了",
            "Keep rendering at critical thermal state": "高温時も描画を続ける",
            "Thermal protection": "温度保護",
            "Rendering pauses at serious or critical by default. The override applies until you quit the app.": "通常は熱状態が重大または危機的になると描画を停止します。設定の変更はアプリを終了するまで有効です。",
            "Display language": "表示言語",
            "Edit Metal shader": "Metal シェーダーを編集",
            "Settings": "設定",
            "Done": "完了",
            "Allow rendering at high thermal states?": "高温時の描画を許可しますか？",
            "Allow rendering": "描画を許可",
            "Cancel": "キャンセル",
            "The device may heat up further or throttle. The system can still suspend or shut down the device.": "デバイスの温度がさらに上がり、性能が制限される場合があります。システムが動作を中断または停止することもあります。",
            "Shader source": "シェーダーのソース",
            "Compiling": "コンパイル中",
            "Applied for the next render run.": "次回の描画から適用されます。",
            "Restore default": "既定に戻す",
            "Compile and apply": "コンパイルして適用",
            "Metal shader": "Metal シェーダー",
            "Share source": "ソースを共有",
            "Restore the bundled shader?": "標準シェーダーに戻しますか？",
            "Toxic Mushroom Test": "毒キノコテスト",
            "GPU fractal preview": "GPU フラクタルプレビュー",
            "GPU frame": "GPU 時間",
            "Thermal": "熱状態",
            "Fractal iterations i": "フラクタル反復回数 i",
            "Difference sample sets": "差分サンプル組数",
            "Stop rendering": "描画を停止",
            "Start rendering": "描画を開始",
            "Export run CSV": "CSV を書き出す",
            " number entry": " の数値入力",
            "Metal setup failed": "Metal の初期化に失敗",
            "GPU stopped": "GPU 停止",
            "Could not write CSV.": "CSV を書き込めませんでした。",
            "Paused due to heat. Resume manually after cooling.": "高温のため停止しました。冷却後に手動で再開してください。",
            "Normal": "正常",
            "Elevated": "上昇",
            "Serious": "重大",
            "Critical": "危機的",
        ],
        .spanish: [
            "Christmas skin": "Tema navideño",
            "Christmas appearance": "Aspecto navideño",
            "Light": "Claro",
            "Dark": "Oscuro",
            "Active from December 1 until January 3 at midnight, local time.": "Se activa el 1 de diciembre y termina el 3 de enero a las 00:00, hora local.",
            "Low": "Baja",
            "Medium": "Media",
            "High": "Alta",
            "Device presets": "Perfiles del dispositivo",
            "Recommended preset": "Perfil recomendado",
            "Device": "Dispositivo",
            "Model": "Modelo",
            "Hardware ID": "ID de hardware",
            "Unknown": "Desconocido",
            "Unified memory (system-visible)": "Memoria unificada (visible para el sistema)",
            "Battery (system API)": "Batería (API del sistema)",
            "Compare battery reading": "Comparar nivel de batería",
            "Status bar": "Barra de estado",
            "External diagnostic": "Diagnóstico externo",
            "Enter a reading from 0 to 100%.": "Introduce un valor entre 0 y 100 %.",
            "Remove reference": "Borrar referencia",
            "Reference is a snapshot, not a live reading.": "La referencia es una lectura puntual, no en directo.",
            "Battery": "Batería",
            "Power state": "Estado de alimentación",
            "On battery": "Con batería",
            "Charging": "Cargando",
            "Full": "Carga completa",
            "Keep rendering at critical thermal state": "Seguir renderizando con temperatura crítica",
            "Thermal protection": "Protección térmica",
            "Rendering pauses at serious or critical by default. The override applies until you quit the app.": "El renderizado se detiene en estado térmico grave o crítico. La excepción dura hasta que cierres la app.",
            "Display language": "Idioma de la interfaz",
            "Edit Metal shader": "Editar el shader de Metal",
            "Settings": "Ajustes",
            "Done": "OK",
            "Allow rendering at high thermal states?": "¿Permitir el renderizado a alta temperatura?",
            "Allow rendering": "Permitir renderizado",
            "Cancel": "Cancelar",
            "The device may heat up further or throttle. The system can still suspend or shut down the device.": "El dispositivo puede calentarse más o reducir su rendimiento. El sistema aún puede suspenderlo o apagarlo.",
            "Shader source": "Código del shader",
            "Compiling": "Compilando",
            "Applied for the next render run.": "Se aplicará en la próxima prueba.",
            "Restore default": "Restablecer",
            "Compile and apply": "Compilar y aplicar",
            "Metal shader": "Shader de Metal",
            "Share source": "Compartir código",
            "Restore the bundled shader?": "¿Restaurar el shader incluido?",
            "Toxic Mushroom Test": "Test de hongo tóxico",
            "GPU fractal preview": "Vista previa del fractal",
            "GPU frame": "Tiempo de GPU",
            "Thermal": "Estado térmico",
            "Fractal iterations i": "Iteraciones del fractal i",
            "Difference sample sets": "Grupos de diferencias",
            "Stop rendering": "Detener renderizado",
            "Start rendering": "Iniciar renderizado",
            "Export run CSV": "Exportar CSV",
            " number entry": " (entrada numérica)",
            "Metal setup failed": "Error al inicializar Metal",
            "GPU stopped": "GPU detenida",
            "Could not write CSV.": "No se pudo escribir el CSV.",
            "Paused due to heat. Resume manually after cooling.": "Prueba detenida por calor. Reanúdala cuando el dispositivo se enfríe.",
            "Normal": "Normal",
            "Elevated": "Elevado",
            "Serious": "Grave",
            "Critical": "Crítico",
        ],
        .french: [
            "Christmas skin": "Thème de Noël",
            "Christmas appearance": "Apparence de Noël",
            "Light": "Clair",
            "Dark": "Sombre",
            "Active from December 1 until January 3 at midnight, local time.": "S’active le 1er décembre et se termine le 3 janvier à minuit, heure locale.",
            "Low": "Faible",
            "Medium": "Moyenne",
            "High": "Élevée",
            "Device presets": "Préréglages de l’appareil",
            "Recommended preset": "Préréglage recommandé",
            "Device": "Appareil",
            "Model": "Modèle",
            "Hardware ID": "ID matériel",
            "Unknown": "Inconnu",
            "Unified memory (system-visible)": "Mémoire unifiée (visible par le système)",
            "Battery (system API)": "Batterie (API système)",
            "Compare battery reading": "Comparer le niveau de batterie",
            "Status bar": "Barre d’état",
            "External diagnostic": "Diagnostic externe",
            "Enter a reading from 0 to 100%.": "Saisissez une valeur entre 0 et 100 %.",
            "Remove reference": "Effacer la référence",
            "Reference is a snapshot, not a live reading.": "La référence est un relevé ponctuel, pas une valeur en direct.",
            "Battery": "Batterie",
            "Power state": "État de l’alimentation",
            "On battery": "Sur batterie",
            "Charging": "En charge",
            "Full": "Charge complète",
            "Keep rendering at critical thermal state": "Continuer le rendu en état thermique critique",
            "Thermal protection": "Protection thermique",
            "Rendering pauses at serious or critical by default. The override applies until you quit the app.": "Le rendu s’arrête en état thermique grave ou critique. La dérogation prend fin à la fermeture de l’app.",
            "Display language": "Langue de l’interface",
            "Edit Metal shader": "Modifier le shader Metal",
            "Settings": "Réglages",
            "Done": "Terminé",
            "Allow rendering at high thermal states?": "Autoriser le rendu à haute température ?",
            "Allow rendering": "Autoriser le rendu",
            "Cancel": "Annuler",
            "The device may heat up further or throttle. The system can still suspend or shut down the device.": "L’appareil peut chauffer davantage ou réduire ses performances. Le système peut encore le suspendre ou l’éteindre.",
            "Shader source": "Code source du shader",
            "Compiling": "Compilation en cours",
            "Applied for the next render run.": "S’appliquera au prochain rendu.",
            "Restore default": "Rétablir par défaut",
            "Compile and apply": "Compiler et appliquer",
            "Metal shader": "Shader Metal",
            "Share source": "Partager le code",
            "Restore the bundled shader?": "Rétablir le shader intégré ?",
            "Toxic Mushroom Test": "Test du champignon toxique",
            "GPU fractal preview": "Aperçu de la fractale GPU",
            "GPU frame": "Temps GPU",
            "Thermal": "État thermique",
            "Fractal iterations i": "Itérations fractales i",
            "Difference sample sets": "Groupes de différences",
            "Stop rendering": "Arrêter le rendu",
            "Start rendering": "Lancer le rendu",
            "Export run CSV": "Exporter le CSV",
            " number entry": " (saisie numérique)",
            "Metal setup failed": "Échec de l’initialisation de Metal",
            "GPU stopped": "GPU arrêté",
            "Could not write CSV.": "Impossible d’écrire le CSV.",
            "Paused due to heat. Resume manually after cooling.": "Rendu arrêté à cause de la chaleur. Relancez-le après refroidissement.",
            "Normal": "Normal",
            "Elevated": "Élevé",
            "Serious": "Grave",
            "Critical": "Critique",
        ],
        .german: [
            "Christmas skin": "Weihnachtsdesign",
            "Christmas appearance": "Weihnachtsdarstellung",
            "Light": "Hell",
            "Dark": "Dunkel",
            "Active from December 1 until January 3 at midnight, local time.": "Aktiv vom 1. Dezember bis zum 3. Januar um 00:00 Uhr Ortszeit.",
            "Low": "Niedrig",
            "Medium": "Mittel",
            "High": "Hoch",
            "Device presets": "Geräteprofile",
            "Recommended preset": "Empfohlenes Profil",
            "Device": "Gerät",
            "Model": "Modell",
            "Hardware ID": "Hardware-ID",
            "Unknown": "Unbekannt",
            "Unified memory (system-visible)": "Gemeinsamer Speicher (für das System sichtbar)",
            "Battery (system API)": "Akku (System-API)",
            "Compare battery reading": "Akkustand vergleichen",
            "Status bar": "Statusleiste",
            "External diagnostic": "Externe Diagnose",
            "Enter a reading from 0 to 100%.": "Wert zwischen 0 und 100 % eingeben.",
            "Remove reference": "Vergleichswert entfernen",
            "Reference is a snapshot, not a live reading.": "Der Vergleichswert ist eine Momentaufnahme, kein Live-Wert.",
            "Battery": "Akku",
            "Power state": "Stromversorgung",
            "On battery": "Akkubetrieb",
            "Charging": "Wird geladen",
            "Full": "Vollständig geladen",
            "Keep rendering at critical thermal state": "Bei kritischem Wärmezustand weiter rendern",
            "Thermal protection": "Wärmeschutz",
            "Rendering pauses at serious or critical by default. The override applies until you quit the app.": "Bei ernstem oder kritischem Wärmezustand stoppt das Rendering. Die Ausnahme gilt bis zum Beenden der App.",
            "Display language": "Anzeigesprache",
            "Edit Metal shader": "Metal-Shader bearbeiten",
            "Settings": "Einstellungen",
            "Done": "Fertig",
            "Allow rendering at high thermal states?": "Rendering bei hoher Temperatur zulassen?",
            "Allow rendering": "Rendering zulassen",
            "Cancel": "Abbrechen",
            "The device may heat up further or throttle. The system can still suspend or shut down the device.": "Das Gerät kann sich weiter erwärmen oder seine Leistung drosseln. Das System kann es weiterhin anhalten oder abschalten.",
            "Shader source": "Shader-Quellcode",
            "Compiling": "Kompilierung läuft",
            "Applied for the next render run.": "Gilt ab dem nächsten Lauf.",
            "Restore default": "Standard wiederherstellen",
            "Compile and apply": "Kompilieren und anwenden",
            "Metal shader": "Metal-Shader",
            "Share source": "Quellcode teilen",
            "Restore the bundled shader?": "Mitgelieferten Shader wiederherstellen?",
            "Toxic Mushroom Test": "Giftpilz-Test",
            "GPU fractal preview": "GPU-Fraktalvorschau",
            "GPU frame": "GPU-Zeit",
            "Thermal": "Wärmezustand",
            "Fractal iterations i": "Fraktaliterationen i",
            "Difference sample sets": "Differenzgruppen",
            "Stop rendering": "Rendering stoppen",
            "Start rendering": "Rendering starten",
            "Export run CSV": "CSV exportieren",
            " number entry": " (Zahleneingabe)",
            "Metal setup failed": "Metal-Initialisierung fehlgeschlagen",
            "GPU stopped": "GPU angehalten",
            "Could not write CSV.": "CSV konnte nicht geschrieben werden.",
            "Paused due to heat. Resume manually after cooling.": "Wegen hoher Temperatur angehalten. Nach dem Abkühlen manuell neu starten.",
            "Normal": "Normal",
            "Elevated": "Erhöht",
            "Serious": "Ernst",
            "Critical": "Kritisch",
        ],
    ]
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
                    let counts = language.presetCounts(preset)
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
    @State private var editingSource: BatteryReferenceSource?
    @State private var showReferenceEditor = false
    @State private var referenceInput = ""
    @State private var reference: BatteryReference?
    @State private var importingReference = false
    @State private var importFailed = false

    private enum BatteryReferenceSource {
        case statusBar, externalDiagnostic

        func label(_ language: DisplayLanguage) -> String {
            switch self {
            case .statusBar: return language.text("状态栏", "狀態列", "狀態列", "Status bar")
            case .externalDiagnostic: return language.text("外部诊断", "外部診斷", "外部診斷", "External diagnostic")
            }
        }
    }

    private struct BatteryReference {
        let source: BatteryReferenceSource
        let percent: Int
        let capturedAt: Date
    }
    @Environment(\.scenePhase) private var scenePhase
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private struct DiagnosticReading: Decodable {
        let percent: Int
        let capturedAt: Date
    }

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
                LabeledContent(t("电量（系统 API）", "電量（系統 API）", "電量（系統 API）", "Battery (system API)"),
                               value: batteryLevel >= 0 ? Double(batteryLevel).formatted(.percent.precision(.fractionLength(0))) : "—")
                LabeledContent(t("供电状态", "供電狀態", "供電狀態", "Power state"), value: powerState)
                if let reference {
                    LabeledContent(reference.source.label(language), value: "\(reference.percent)% · \(reference.capturedAt.formatted(date: .abbreviated, time: .standard))")
                    Text(t("对照值是当时的读数，不会实时更新。", "對照值是當時的讀數，不會即時更新。", "對照值係當時嘅讀數，唔會即時更新。", "Reference is a snapshot, not a live reading."))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Menu(t("对照电量", "對照電量", "對照電量", "Compare battery reading")) {
                    Button(BatteryReferenceSource.statusBar.label(language)) { beginReference(.statusBar) }
                    Button(BatteryReferenceSource.externalDiagnostic.label(language)) { beginReference(.externalDiagnostic) }
                    Button(t("导入诊断 JSON", "匯入診斷 JSON", "匯入診斷 JSON", "Import diagnostic JSON")) { importingReference = true }
                    if reference != nil {
                        Button(t("清除对照值", "清除對照值", "清除對照值", "Remove reference"), role: .destructive) { reference = nil }
                    }
                }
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
        .fileImporter(isPresented: $importingReference, allowedContentTypes: [.json]) { result in
            switch result {
            case .success(let url): importReference(from: url)
            case .failure: importFailed = true
            }
        }
        .alert(t("无法读取电量记录", "無法讀取電量記錄", "讀唔到電量記錄", "Couldn’t read battery sample"), isPresented: $importFailed) {
            Button("OK", role: .cancel) {}
        }
        .alert(editingSource?.label(language) ?? "", isPresented: $showReferenceEditor) {
            TextField("0–100", text: $referenceInput)
                .keyboardType(.numberPad)
            Button(t("取消", "取消", "取消", "Cancel"), role: .cancel) {}
            Button(t("保存", "儲存", "儲存", "Save")) {
                if let editingSource, let percent = parsedReference {
                    reference = BatteryReference(source: editingSource, percent: percent, capturedAt: Date())
                }
            }
            .disabled(parsedReference == nil)
        } message: {
            Text(t("请输入 0 到 100 的电量百分比。", "請輸入 0 至 100 的電量百分比。", "請輸入 0 至 100 嘅電量百分比。", "Enter a reading from 0 to 100%."))
        }
    }

    private func importReference(from url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        do {
            let file = try FileHandle(forReadingFrom: url)
            defer { try? file.close() }
            let data = try file.read(upToCount: 4097) ?? Data()
            guard data.count <= 4096 else { importFailed = true; return }
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let sample = try decoder.decode(DiagnosticReading.self, from: data)
            guard (0...100).contains(sample.percent) else { importFailed = true; return }
            reference = BatteryReference(source: .externalDiagnostic, percent: sample.percent, capturedAt: sample.capturedAt)
        } catch {
            importFailed = true
        }
    }

    private var parsedReference: Int? {
        let input = referenceInput.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: "%")))
        guard let value = Int(input), (0...100).contains(value) else { return nil }
        return value
    }

    private func beginReference(_ source: BatteryReferenceSource) {
        editingSource = source
        referenceInput = reference.flatMap { $0.source == source ? String($0.percent) : nil } ?? ""
        showReferenceEditor = true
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

enum ChristmasAppearance: String, CaseIterable, Identifiable {
    case light, dark

    var id: String { rawValue }
    var colorScheme: ColorScheme { self == .light ? .light : .dark }
    var accent: Color {
        self == .light ? Color(red: 0.10, green: 0.34, blue: 0.26) : Color(red: 0.52, green: 0.84, blue: 0.68)
    }
    var trim: Color {
        self == .light ? Color(red: 0.72, green: 0.37, blue: 0.17) : Color(red: 0.95, green: 0.73, blue: 0.39)
    }
    var panel: Color {
        self == .light ? Color(red: 1, green: 0.99, blue: 0.96) : Color(red: 0.09, green: 0.17, blue: 0.15)
    }
    var background: [Color] {
        switch self {
        case .light:
            [Color(red: 0.89, green: 0.95, blue: 0.91), Color(red: 0.99, green: 0.91, blue: 0.87)]
        case .dark:
            [Color(red: 0.05, green: 0.17, blue: 0.14), Color(red: 0.15, green: 0.05, blue: 0.09)]
        }
    }

    static func isInSeason(at date: Date = .now, timeZone: TimeZone = .autoupdatingCurrent) -> Bool {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        return month == 12 || (month == 1 && day < 3)
    }

    func title(_ language: DisplayLanguage) -> String {
        let t = language.text
        return switch self {
        case .light: t("浅色", "淺色", "淺色", "Light")
        case .dark: t("深色", "深色", "深色", "Dark")
        }
    }
}

struct BenchmarkSettings: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var language: DisplayLanguage
    @Binding var continueWhenHot: Bool
    let showChristmasSettings: Bool
    @Binding var christmasSkinEnabled: Bool
    @Binding var christmasAppearance: ChristmasAppearance
    let activeShader: String
    let applyShader: (String?) async throws -> Void

    @State private var confirmOverride = false

    var body: some View {
        let t = language.text
        NavigationStack {
            Form {
                if showChristmasSettings {
                    Section {
                        Toggle(t("圣诞皮肤", "聖誕佈景", "聖誕皮膚", "Christmas skin"), isOn: $christmasSkinEnabled)
                        Picker(t("圣诞外观", "聖誕外觀", "聖誕外觀", "Christmas appearance"), selection: $christmasAppearance) {
                            ForEach(ChristmasAppearance.allCases) { appearance in
                                Text(appearance.title(language)).tag(appearance)
                            }
                        }
                        .disabled(!christmasSkinEnabled)
                    } footer: {
                        Text(t("按本地时间，12 月 1 日启用，次年 1 月 3 日零点结束。", "依本地時間，12 月 1 日啟用，翌年 1 月 3 日零時結束。", "按本地時間，12 月 1 號開始，出年 1 月 3 號零點結束。", "Active from December 1 until January 3 at midnight, local time."))
                    }
                }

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
