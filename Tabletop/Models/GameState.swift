import Foundation

enum TurnDirection: String, Codable {
    case clockwise
    case counterClockwise

    var step: Int {
        switch self {
        case .clockwise:
            return 1
        case .counterClockwise:
            return -1
        }
    }

    var label: String {
        switch self {
        case .clockwise:
            return "Clockwise"
        case .counterClockwise:
            return "Reverse"
        }
    }
}

struct GameState: Identifiable, Codable, Equatable {
    let id: UUID
    var players: [Player]
    var turnNumber: Int
    var activePlayerIndex: Int
    var direction: TurnDirection
    var gameStartDate: Date
    var elapsedTime: TimeInterval
    var isTimerRunning: Bool
    var startingLife: Int

    init(
        id: UUID = UUID(),
        players: [Player],
        turnNumber: Int = 1,
        activePlayerIndex: Int = 0,
        direction: TurnDirection = .clockwise,
        gameStartDate: Date = .now,
        elapsedTime: TimeInterval = 0,
        isTimerRunning: Bool = true,
        startingLife: Int
    ) {
        self.id = id
        self.players = players
        self.turnNumber = turnNumber
        self.activePlayerIndex = activePlayerIndex
        self.direction = direction
        self.gameStartDate = gameStartDate
        self.elapsedTime = elapsedTime
        self.isTimerRunning = isTimerRunning
        self.startingLife = startingLife
    }

    var activePlayer: Player? {
        guard players.indices.contains(activePlayerIndex) else { return nil }
        return players[activePlayerIndex]
    }

    mutating func normalizeActivePlayer() {
        if players.isEmpty {
            activePlayerIndex = 0
        } else {
            activePlayerIndex = max(0, min(activePlayerIndex, players.count - 1))
        }
    }
}
