import Foundation

protocol PersistenceProviding {
    func loadSettings() -> AppSettings
    func saveSettings(_ settings: AppSettings)

    func loadHistory() -> [MatchRecord]
    func saveHistory(_ records: [MatchRecord])

    func loadCurrentGame() -> GameState?
    func saveCurrentGame(_ game: GameState?)
}
