import Foundation

final class UserDefaultsPersistenceStore: PersistenceProviding {
    private enum Key {
        static let settings = "tabletop.settings"
        static let history = "tabletop.history"
        static let currentGame = "tabletop.currentGame"
    }

    private let defaults: UserDefaults
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    func loadSettings() -> AppSettings {
        load(for: Key.settings, as: AppSettings.self) ?? .default
    }

    func saveSettings(_ settings: AppSettings) {
        save(settings, for: Key.settings)
    }

    func loadHistory() -> [MatchRecord] {
        load(for: Key.history, as: [MatchRecord].self) ?? []
    }

    func saveHistory(_ records: [MatchRecord]) {
        save(records, for: Key.history)
    }

    func loadCurrentGame() -> GameState? {
        load(for: Key.currentGame, as: GameState.self)
    }

    func saveCurrentGame(_ game: GameState?) {
        guard let game else {
            defaults.removeObject(forKey: Key.currentGame)
            return
        }
        save(game, for: Key.currentGame)
    }

    private func load<T: Decodable>(for key: String, as type: T.Type) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    private func save<T: Encodable>(_ value: T, for key: String) {
        guard let data = try? encoder.encode(value) else { return }
        defaults.set(data, forKey: key)
    }
}
