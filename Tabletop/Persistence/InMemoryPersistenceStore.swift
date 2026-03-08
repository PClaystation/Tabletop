import Foundation

final class InMemoryPersistenceStore: PersistenceProviding {
    var settings: AppSettings
    var history: [MatchRecord]
    var currentGame: GameState?

    init(
        settings: AppSettings = .default,
        history: [MatchRecord] = [],
        currentGame: GameState? = nil
    ) {
        self.settings = settings
        self.history = history
        self.currentGame = currentGame
    }

    func loadSettings() -> AppSettings {
        settings
    }

    func saveSettings(_ settings: AppSettings) {
        self.settings = settings
    }

    func loadHistory() -> [MatchRecord] {
        history
    }

    func saveHistory(_ records: [MatchRecord]) {
        history = records
    }

    func loadCurrentGame() -> GameState? {
        currentGame
    }

    func saveCurrentGame(_ game: GameState?) {
        currentGame = game
    }
}
