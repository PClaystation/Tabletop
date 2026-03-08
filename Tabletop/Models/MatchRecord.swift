import Foundation

struct MatchRecord: Identifiable, Codable, Hashable {
    let id: UUID
    let date: Date
    let playerNames: [String]
    let winnerName: String?
    let duration: TimeInterval
    let format: GameFormat
    let startingLife: Int

    init(
        id: UUID = UUID(),
        date: Date = .now,
        playerNames: [String],
        winnerName: String? = nil,
        duration: TimeInterval,
        format: GameFormat,
        startingLife: Int
    ) {
        self.id = id
        self.date = date
        self.playerNames = playerNames
        self.winnerName = winnerName
        self.duration = duration
        self.format = format
        self.startingLife = startingLife
    }
}
