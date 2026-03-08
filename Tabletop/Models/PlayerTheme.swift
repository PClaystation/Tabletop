import SwiftUI

enum PlayerTheme: String, Codable, CaseIterable, Identifiable {
    case crimson
    case cobalt
    case emerald
    case amber
    case rose
    case teal
    case slate
    case indigo

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .crimson:
            return Color(red: 0.78, green: 0.22, blue: 0.28)
        case .cobalt:
            return Color(red: 0.20, green: 0.44, blue: 0.82)
        case .emerald:
            return Color(red: 0.15, green: 0.62, blue: 0.40)
        case .amber:
            return Color(red: 0.88, green: 0.58, blue: 0.14)
        case .rose:
            return Color(red: 0.86, green: 0.34, blue: 0.56)
        case .teal:
            return Color(red: 0.16, green: 0.60, blue: 0.62)
        case .slate:
            return Color(red: 0.40, green: 0.45, blue: 0.52)
        case .indigo:
            return Color(red: 0.38, green: 0.34, blue: 0.78)
        }
    }
}
