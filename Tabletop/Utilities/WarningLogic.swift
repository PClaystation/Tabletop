import Foundation

enum WarningLevel {
    case normal
    case caution
    case danger
}

enum WarningLogic {
    static func lifeWarning(for lifeTotal: Int) -> WarningLevel {
        switch lifeTotal {
        case ...5:
            return .danger
        case 6...10:
            return .caution
        default:
            return .normal
        }
    }

    static func poisonWarning(for poison: Int) -> WarningLevel {
        switch poison {
        case 10...:
            return .danger
        case 7...9:
            return .caution
        default:
            return .normal
        }
    }

}
