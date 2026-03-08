import Foundation

struct TokenTemplate: Codable, Hashable, Identifiable {
    var name: String
    var statLine: String?

    var id: String {
        let normalizedName = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let normalizedStats = (statLine ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return "\(normalizedName)|\(normalizedStats)"
    }

    var displayLabel: String {
        guard let statLine, !statLine.isEmpty else { return name }
        return "\(name) \(statLine)"
    }
}

struct AppSettings: Codable {
    var defaultPlayerCount: Int
    var defaultStartingLife: Int
    var recentPlayerNames: [String]
    var recentTokenTemplates: [TokenTemplate]
    var hapticsEnabled: Bool

    init(
        defaultPlayerCount: Int = 2,
        defaultStartingLife: Int = 20,
        recentPlayerNames: [String] = ["Player 1", "Player 2"],
        recentTokenTemplates: [TokenTemplate] = [],
        hapticsEnabled: Bool = true
    ) {
        self.defaultPlayerCount = defaultPlayerCount
        self.defaultStartingLife = defaultStartingLife
        self.recentPlayerNames = recentPlayerNames
        self.recentTokenTemplates = recentTokenTemplates
        self.hapticsEnabled = hapticsEnabled
    }

    private enum CodingKeys: String, CodingKey {
        case defaultPlayerCount
        case defaultStartingLife
        case recentPlayerNames
        case recentTokenTemplates
        case hapticsEnabled
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        defaultPlayerCount = try container.decodeIfPresent(Int.self, forKey: .defaultPlayerCount) ?? 2
        defaultStartingLife = try container.decodeIfPresent(Int.self, forKey: .defaultStartingLife) ?? 20
        recentPlayerNames = try container.decodeIfPresent([String].self, forKey: .recentPlayerNames) ?? ["Player 1", "Player 2"]
        recentTokenTemplates = try container.decodeIfPresent([TokenTemplate].self, forKey: .recentTokenTemplates) ?? []
        hapticsEnabled = try container.decodeIfPresent(Bool.self, forKey: .hapticsEnabled) ?? true
    }

    static let `default` = AppSettings(
        defaultPlayerCount: 2,
        defaultStartingLife: 20,
        recentPlayerNames: ["Player 1", "Player 2"],
        recentTokenTemplates: [],
        hapticsEnabled: true
    )
}
