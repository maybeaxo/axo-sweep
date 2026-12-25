import SwiftUI
import SweepCore

enum Ink {
    static let base = Color(red: 0.057, green: 0.056, blue: 0.054)
    static let paper = Color(red: 0.96, green: 0.954, blue: 0.934)
    static let dim = Color(white: 0.68)
    static let hairline = Color.white.opacity(0.13)
    static let signal = Color(red: 0.75, green: 0.67, blue: 1)
    static let russian = Locale.preferredLanguages.first?.hasPrefix("ru") == true
}

func tr(_ english: String, _ russian: String) -> String {
    Ink.russian ? russian : english
}

func sizeLabel(_ bytes: Int64) -> String {
    if bytes == 0 { return tr("0 bytes", "0 байт") }
    return bytes.formatted(.byteCount(style: .file, allowedUnits: [.bytes, .kb, .mb, .gb, .tb]))
}

extension SweepCore.Category {
    var symbol: String {
        switch self {
        case .brew: "shippingbox"
        case .python: "circle.hexagongrid"
        case .go: "hammer"
        }
    }

    var description: String {
        switch self {
        case .brew: tr("Downloaded archives", "Загруженные архивы")
        case .python: tr("Cached pip wheels", "Пакеты pip")
        case .go: tr("Compiled objects", "Результаты сборки")
        }
    }
}

extension Pressure {
    var description: String {
        switch self {
        case .normal: tr("Normal", "В норме")
        case .warning: tr("Elevated", "Повышена")
        case .critical: tr("Critical", "Критическая")
        case .unknown: tr("Unavailable", "Нет данных")
        }
    }
}
