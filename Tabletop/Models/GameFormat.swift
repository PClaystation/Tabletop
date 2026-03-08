import Foundation

enum GameFormat: String, Codable, CaseIterable, Identifiable {
    case normal
    case commander

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .normal:
            return "Casual"
        case .commander:
            return "Commander (Legacy)"
        }
    }
}
