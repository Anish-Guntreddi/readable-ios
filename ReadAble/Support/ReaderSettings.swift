import Foundation
import Observation
import SwiftUI

enum ReaderTheme: String, CaseIterable, Identifiable {
    case system
    case sepia
    case highContrast

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: "System"
        case .sepia: "Sepia"
        case .highContrast: "High Contrast"
        }
    }

    var background: Color {
        switch self {
        case .system: Color(.systemBackground)
        case .sepia: Color(red: 0.96, green: 0.93, blue: 0.86)
        case .highContrast: .black
        }
    }

    var foreground: Color {
        switch self {
        case .system: .primary
        case .sepia: Color(red: 0.25, green: 0.2, blue: 0.12)
        case .highContrast: .white
        }
    }

    var highlight: Color {
        switch self {
        case .system: .yellow.opacity(0.45)
        case .sepia: Color(red: 0.85, green: 0.72, blue: 0.4).opacity(0.6)
        case .highContrast: .yellow.opacity(0.7)
        }
    }
}

/// Typography and theme preferences, persisted to UserDefaults.
@Observable
final class ReaderSettings {
    var fontSize: Double {
        didSet { UserDefaults.standard.set(fontSize, forKey: "fontSize") }
    }
    var lineSpacing: Double {
        didSet { UserDefaults.standard.set(lineSpacing, forKey: "lineSpacing") }
    }
    var letterSpacing: Double {
        didSet { UserDefaults.standard.set(letterSpacing, forKey: "letterSpacing") }
    }
    /// Rounded, slightly heavier face with generous defaults — an easier read for
    /// many dyslexic readers (an OpenDyslexic-style option without bundling fonts).
    var easyReadFont: Bool {
        didSet { UserDefaults.standard.set(easyReadFont, forKey: "easyReadFont") }
    }
    var theme: ReaderTheme {
        didSet { UserDefaults.standard.set(theme.rawValue, forKey: "readerTheme") }
    }

    init(defaults: UserDefaults = .standard) {
        let storedSize = defaults.double(forKey: "fontSize")
        fontSize = storedSize == 0 ? 19 : storedSize
        let storedLine = defaults.double(forKey: "lineSpacing")
        lineSpacing = storedLine == 0 ? 6 : storedLine
        letterSpacing = defaults.double(forKey: "letterSpacing")
        easyReadFont = defaults.bool(forKey: "easyReadFont")
        theme = ReaderTheme(rawValue: defaults.string(forKey: "readerTheme") ?? "") ?? .system
    }

    var font: Font {
        .system(
            size: fontSize,
            weight: easyReadFont ? .medium : .regular,
            design: easyReadFont ? .rounded : .serif
        )
    }
}
