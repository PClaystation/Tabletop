import Foundation

@MainActor
enum PreviewData {
    static func makeSetupViewModel() -> GameViewModel {
        let settings = AppSettings(
            defaultPlayerCount: 2,
            defaultStartingLife: 20,
            recentPlayerNames: ["Aria", "Noah", "Mia", "Kai"],
            recentTokenTemplates: [TokenTemplate(name: "Angel", statLine: "4/4")],
            hapticsEnabled: true
        )

        let store = InMemoryPersistenceStore(settings: settings, history: sampleHistory, currentGame: nil)
        return GameViewModel(persistence: store)
    }

    static func makeActiveGameViewModel() -> GameViewModel {
        let settings = AppSettings(
            defaultPlayerCount: 4,
            defaultStartingLife: 20,
            recentPlayerNames: ["Aria", "Noah", "Mia", "Kai"],
            recentTokenTemplates: [TokenTemplate(name: "Angel", statLine: "4/4")],
            hapticsEnabled: true
        )

        let game = sampleGame
        let store = InMemoryPersistenceStore(settings: settings, history: sampleHistory, currentGame: game)
        return GameViewModel(persistence: store)
    }

    static var sampleGame: GameState {
        let players = [
            Player(
                id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
                name: "Aria",
                lifeTotal: 18,
                theme: .crimson,
                poisonCounters: 2,
                customCounters: [CustomCounter(name: "Energy", value: 3)],
                tokenEntries: [TokenEntry(name: "Goblin", count: 4, statLine: "1/1")]
            ),
            Player(
                id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
                name: "Noah",
                lifeTotal: 24,
                theme: .cobalt,
                poisonCounters: 0,
                customCounters: [CustomCounter(name: "Storm", value: 2)],
                tokenEntries: [TokenEntry(name: "Treasure", count: 2)]
            ),
            Player(
                id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
                name: "Mia",
                lifeTotal: 11,
                theme: .emerald,
                poisonCounters: 8,
                customCounters: [CustomCounter(name: "Charge", value: 1)],
                tokenEntries: [TokenEntry(name: "Soldier", count: 5, statLine: "1/1")]
            ),
            Player(
                id: UUID(uuidString: "44444444-4444-4444-4444-444444444444")!,
                name: "Kai",
                lifeTotal: 20,
                theme: .amber,
                poisonCounters: 1,
                customCounters: [],
                tokenEntries: [TokenEntry(name: "Clue", count: 3)]
            )
        ]

        return GameState(
            players: players,
            turnNumber: 7,
            activePlayerIndex: 2,
            direction: .clockwise,
            gameStartDate: .now.addingTimeInterval(-1840),
            elapsedTime: 1840,
            isTimerRunning: true,
            startingLife: 20
        )
    }

    static var sampleHistory: [MatchRecord] {
        [
            MatchRecord(
                date: .now.addingTimeInterval(-8_100),
                playerNames: ["Aria", "Noah", "Mia"],
                winnerName: "Mia",
                duration: 1_940,
                format: .normal,
                startingLife: 20
            ),
            MatchRecord(
                date: .now.addingTimeInterval(-86_000),
                playerNames: ["Aria", "Noah"],
                winnerName: "Noah",
                duration: 1_430,
                format: .normal,
                startingLife: 20
            )
        ]
    }
}
