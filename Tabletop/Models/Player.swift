import Foundation

struct Player: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var lifeTotal: Int
    var theme: PlayerTheme
    var poisonCounters: Int
    var customCounters: [CustomCounter]
    var tokenEntries: [TokenEntry]

    init(
        id: UUID = UUID(),
        name: String,
        lifeTotal: Int,
        theme: PlayerTheme,
        poisonCounters: Int = 0,
        customCounters: [CustomCounter] = [],
        tokenEntries: [TokenEntry] = []
    ) {
        self.id = id
        self.name = name
        self.lifeTotal = lifeTotal
        self.theme = theme
        self.poisonCounters = poisonCounters
        self.customCounters = customCounters
        self.tokenEntries = tokenEntries
    }
}
