import Foundation

@MainActor
final class GameViewModel: ObservableObject {
    @Published private(set) var settings: AppSettings
    @Published private(set) var history: [MatchRecord]
    @Published private(set) var currentGame: GameState?

    @Published var setupPlayers: [SetupPlayer]
    @Published var setupPlayerCount: Int
    @Published var setupStartingLife: Int

    @Published var lastUtilityResult: String?
    @Published var recentUtilityResults: [String] = []

    private let persistence: PersistenceProviding
    private var timer: Timer?
    private var undoStack: [GameState] = []
    private var redoStack: [GameState] = []

    private let maxUndoDepth = 80

    init(persistence: PersistenceProviding = UserDefaultsPersistenceStore()) {
        self.persistence = persistence

        let loadedSettings = persistence.loadSettings()
        let loadedHistory = persistence.loadHistory()
        let loadedGame = persistence.loadCurrentGame()

        self.settings = loadedSettings
        self.history = loadedHistory
        self.currentGame = loadedGame

        self.setupPlayerCount = max(2, min(loadedSettings.defaultPlayerCount, 6))
        self.setupStartingLife = max(1, loadedSettings.defaultStartingLife)
        self.setupPlayers = GameViewModel.makeSetupPlayers(from: loadedSettings.recentPlayerNames)

        ensureSetupCapacity(for: setupPlayerCount)
        HapticsManager.isEnabled = loadedSettings.hapticsEnabled

        if loadedGame?.isTimerRunning == true {
            startTimerIfNeeded()
        }
    }

    deinit {
        timer?.invalidate()
    }

    var formattedElapsedTime: String {
        DurationFormatter.string(from: currentGame?.elapsedTime ?? 0)
    }

    var activePlayerName: String {
        currentGame?.activePlayer?.name ?? "-"
    }

    var canUndo: Bool {
        !undoStack.isEmpty
    }

    var canRedo: Bool {
        !redoStack.isEmpty
    }

    var quickTokenTemplates: [TokenTemplate] {
        var merged: [TokenTemplate] = settings.recentTokenTemplates
        for template in Self.defaultTokenTemplates where !merged.contains(template) {
            merged.append(template)
        }
        return Array(merged.prefix(10))
    }

    func setSetupPlayerCount(_ value: Int) {
        setupPlayerCount = max(2, min(value, 6))
        ensureSetupCapacity(for: setupPlayerCount)
    }

    func updateSetupPlayerName(id: UUID, name: String) {
        guard let index = setupPlayers.firstIndex(where: { $0.id == id }) else { return }
        setupPlayers[index].name = name
    }

    func applyLifePreset(_ value: Int) {
        setupStartingLife = max(1, value)
    }

    func applySetupPreset(playerCount: Int, startingLife: Int) {
        setSetupPlayerCount(playerCount)
        setupStartingLife = max(1, startingLife)
    }

    func shuffleSetupPlayers() {
        guard setupPlayerCount > 1 else { return }

        let shuffledNames = Array(setupPlayers.prefix(setupPlayerCount).map(\.name).shuffled())
        for index in 0..<setupPlayerCount {
            setupPlayers[index].name = shuffledNames[index]
        }
        HapticsManager.lightImpact()
    }

    func startGame() {
        let selectedPlayers = Array(setupPlayers.prefix(setupPlayerCount))
        let names = selectedPlayers.enumerated().map { index, setupPlayer -> String in
            let trimmed = setupPlayer.name.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? "Player \(index + 1)" : trimmed
        }

        var players: [Player] = []
        players.reserveCapacity(names.count)

        for (index, name) in names.enumerated() {
            players.append(
                Player(
                    name: name,
                    lifeTotal: setupStartingLife,
                    theme: PlayerThemePalette.theme(at: index)
                )
            )
        }

        let game = GameState(
            players: players,
            turnNumber: 1,
            activePlayerIndex: 0,
            direction: .clockwise,
            gameStartDate: .now,
            elapsedTime: 0,
            isTimerRunning: true,
            startingLife: setupStartingLife
        )

        undoStack.removeAll()
        redoStack.removeAll()
        currentGame = game
        persistence.saveCurrentGame(game)
        updateRecentNames(from: names)
        startTimerIfNeeded()
        HapticsManager.success()
    }

    func endGame(winnerID: UUID?) {
        guard let game = currentGame else { return }

        let winnerName = winnerID.flatMap { id in
            game.players.first(where: { $0.id == id })?.name
        }

        let record = MatchRecord(
            date: .now,
            playerNames: game.players.map(\.name),
            winnerName: winnerName,
            duration: game.elapsedTime,
            format: .normal,
            startingLife: game.startingLife
        )

        history.insert(record, at: 0)
        if history.count > 200 {
            history = Array(history.prefix(200))
        }
        persistence.saveHistory(history)

        stopTimer()
        undoStack.removeAll()
        redoStack.removeAll()
        currentGame = nil
        persistence.saveCurrentGame(nil)
    }

    func abandonCurrentGame() {
        stopTimer()
        undoStack.removeAll()
        redoStack.removeAll()
        currentGame = nil
        persistence.saveCurrentGame(nil)
    }

    func resetSetupFromDefaults() {
        setSetupPlayerCount(settings.defaultPlayerCount)
        setupStartingLife = settings.defaultStartingLife

        let names = settings.recentPlayerNames
        for index in setupPlayers.indices {
            if index < names.count {
                setupPlayers[index].name = names[index]
            } else {
                setupPlayers[index].name = "Player \(index + 1)"
            }
        }
    }

    func player(for id: UUID) -> Player? {
        currentGame?.players.first(where: { $0.id == id })
    }

    func isActivePlayer(_ id: UUID) -> Bool {
        currentGame?.activePlayer?.id == id
    }

    func setActivePlayer(playerID: UUID) {
        mutateGame { game in
            guard let index = game.players.firstIndex(where: { $0.id == playerID }) else { return }
            game.activePlayerIndex = index
        }
    }

    func focusRelativePlayer(step: Int) {
        mutateGame { game in
            guard !game.players.isEmpty else { return }
            let count = game.players.count
            let normalizedStep = ((step % count) + count) % count
            game.activePlayerIndex = (game.activePlayerIndex + normalizedStep) % count
        }
    }

    func adjustLife(playerID: UUID, delta: Int) {
        mutateGame { game in
            guard let index = game.players.firstIndex(where: { $0.id == playerID }) else { return }
            game.players[index].lifeTotal += delta
        }
        HapticsManager.lightImpact()
    }

    func resetLife(playerID: UUID) {
        mutateGame { game in
            guard let index = game.players.firstIndex(where: { $0.id == playerID }) else { return }
            game.players[index].lifeTotal = game.startingLife
        }
        HapticsManager.mediumImpact()
    }

    func adjustPoison(playerID: UUID, delta: Int) {
        mutateGame { game in
            guard let index = game.players.firstIndex(where: { $0.id == playerID }) else { return }
            game.players[index].poisonCounters = max(0, game.players[index].poisonCounters + delta)
        }
        HapticsManager.lightImpact()
    }

    func addCustomCounter(playerID: UUID, name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        mutateGame { game in
            guard let playerIndex = game.players.firstIndex(where: { $0.id == playerID }) else { return }

            if let existingIndex = game.players[playerIndex].customCounters.firstIndex(where: {
                $0.name.localizedCaseInsensitiveCompare(trimmed) == .orderedSame
            }) {
                game.players[playerIndex].customCounters[existingIndex].value += 1
            } else {
                game.players[playerIndex].customCounters.append(CustomCounter(name: trimmed))
            }
        }
    }

    func adjustCustomCounter(playerID: UUID, counterID: UUID, delta: Int) {
        mutateGame { game in
            guard let playerIndex = game.players.firstIndex(where: { $0.id == playerID }) else { return }
            guard let counterIndex = game.players[playerIndex].customCounters.firstIndex(where: { $0.id == counterID }) else { return }

            game.players[playerIndex].customCounters[counterIndex].value = max(
                0,
                game.players[playerIndex].customCounters[counterIndex].value + delta
            )
        }
    }

    func removeCustomCounter(playerID: UUID, counterID: UUID) {
        mutateGame { game in
            guard let playerIndex = game.players.firstIndex(where: { $0.id == playerID }) else { return }
            game.players[playerIndex].customCounters.removeAll(where: { $0.id == counterID })
        }
    }

    func addToken(playerID: UUID, name: String, statLine: String? = nil) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let normalizedStatLine = normalizedTokenStatLine(statLine)

        mutateGame { game in
            guard let playerIndex = game.players.firstIndex(where: { $0.id == playerID }) else { return }

            if let existingIndex = game.players[playerIndex].tokenEntries.firstIndex(where: {
                $0.name.localizedCaseInsensitiveCompare(trimmed) == .orderedSame &&
                    ($0.statLine ?? "").localizedCaseInsensitiveCompare(normalizedStatLine ?? "") == .orderedSame
            }) {
                game.players[playerIndex].tokenEntries[existingIndex].count += 1
            } else {
                game.players[playerIndex].tokenEntries.append(
                    TokenEntry(name: trimmed, count: 1, statLine: normalizedStatLine)
                )
            }
        }

        rememberRecentToken(name: trimmed, statLine: normalizedStatLine)
    }

    func adjustToken(playerID: UUID, tokenID: UUID, delta: Int) {
        mutateGame { game in
            guard let playerIndex = game.players.firstIndex(where: { $0.id == playerID }) else { return }
            guard let tokenIndex = game.players[playerIndex].tokenEntries.firstIndex(where: { $0.id == tokenID }) else { return }

            let nextCount = game.players[playerIndex].tokenEntries[tokenIndex].count + delta
            game.players[playerIndex].tokenEntries[tokenIndex].count = max(0, nextCount)
            if game.players[playerIndex].tokenEntries[tokenIndex].count == 0 {
                game.players[playerIndex].tokenEntries.remove(at: tokenIndex)
            }
        }
    }

    func removeToken(playerID: UUID, tokenID: UUID) {
        mutateGame { game in
            guard let playerIndex = game.players.firstIndex(where: { $0.id == playerID }) else { return }
            game.players[playerIndex].tokenEntries.removeAll(where: { $0.id == tokenID })
        }
    }

    func nextTurn() {
        mutateGame { game in
            guard !game.players.isEmpty else { return }
            let count = game.players.count
            let nextIndex = (game.activePlayerIndex + game.direction.step + count) % count
            game.activePlayerIndex = nextIndex
            game.turnNumber += 1
        }
        HapticsManager.lightImpact()
    }

    func toggleDirection() {
        mutateGame { game in
            game.direction = game.direction == .clockwise ? .counterClockwise : .clockwise
        }
        HapticsManager.lightImpact()
    }

    func toggleTimer() {
        mutateGame { game in
            game.isTimerRunning.toggle()
        }

        if currentGame?.isTimerRunning == true {
            startTimerIfNeeded()
        } else {
            stopTimer()
        }
    }

    func resetTimer() {
        mutateGame { game in
            game.elapsedTime = 0
            game.gameStartDate = .now
        }
    }

    func undoLastChange() {
        guard let currentGame else { return }
        guard let previous = undoStack.popLast() else { return }

        redoStack.append(currentGame)
        self.currentGame = previous
        persistence.saveCurrentGame(previous)
        syncTimerStateWithCurrentGame()
        HapticsManager.lightImpact()
    }

    func redoLastChange() {
        guard let currentGame else { return }
        guard let restored = redoStack.popLast() else { return }

        undoStack.append(currentGame)
        if undoStack.count > maxUndoDepth {
            undoStack.removeFirst(undoStack.count - maxUndoDepth)
        }

        self.currentGame = restored
        persistence.saveCurrentGame(restored)
        syncTimerStateWithCurrentGame()
        HapticsManager.lightImpact()
    }

    func rollDie(sides: Int) {
        let boundedSides = max(2, sides)
        let result = Int.random(in: 1...boundedSides)
        let message = "d\(boundedSides): \(result)"

        lastUtilityResult = message
        recentUtilityResults.insert(message, at: 0)
        recentUtilityResults = Array(recentUtilityResults.prefix(8))
        HapticsManager.mediumImpact()
    }

    func flipCoin() {
        let result = Bool.random() ? "Heads" : "Tails"
        let message = "Coin: \(result)"

        lastUtilityResult = message
        recentUtilityResults.insert(message, at: 0)
        recentUtilityResults = Array(recentUtilityResults.prefix(8))
        HapticsManager.mediumImpact()
    }

    func updateDefaultPlayerCount(_ count: Int) {
        settings.defaultPlayerCount = max(2, min(count, 6))
        persistSettings()
    }

    func updateDefaultStartingLife(_ life: Int) {
        settings.defaultStartingLife = max(1, life)
        persistSettings()
    }

    func updateHapticsEnabled(_ enabled: Bool) {
        settings.hapticsEnabled = enabled
        HapticsManager.isEnabled = enabled
        persistSettings()
    }

    func clearHistory() {
        history = []
        persistence.saveHistory([])
    }

    func deleteHistory(at offsets: IndexSet) {
        history.remove(atOffsets: offsets)
        persistence.saveHistory(history)
    }

    private func persistSettings() {
        persistence.saveSettings(settings)
    }

    private func updateRecentNames(from names: [String]) {
        var unique: [String] = []
        for name in names {
            if !unique.contains(where: { $0.localizedCaseInsensitiveCompare(name) == .orderedSame }) {
                unique.append(name)
            }
        }

        settings.recentPlayerNames = Array(unique.prefix(6))
        persistSettings()
    }

    private func mutateGame(recordUndo: Bool = true, _ mutate: (inout GameState) -> Void) {
        guard var game = currentGame else { return }
        let previous = game

        mutate(&game)
        game.normalizeActivePlayer()

        guard game != previous else { return }

        if recordUndo {
            undoStack.append(previous)
            if undoStack.count > maxUndoDepth {
                undoStack.removeFirst(undoStack.count - maxUndoDepth)
            }
            redoStack.removeAll()
        }

        currentGame = game
        persistence.saveCurrentGame(game)
    }

    private func ensureSetupCapacity(for count: Int) {
        if setupPlayers.count < count {
            let start = setupPlayers.count
            for index in start..<count {
                setupPlayers.append(SetupPlayer(name: "Player \(index + 1)"))
            }
        }

        if setupPlayers.count < 6 {
            let start = setupPlayers.count
            for index in start..<6 {
                setupPlayers.append(SetupPlayer(name: "Player \(index + 1)"))
            }
        }
    }

    private static func makeSetupPlayers(from recentNames: [String]) -> [SetupPlayer] {
        let names = recentNames.isEmpty ? ["Player 1", "Player 2"] : recentNames
        return names.enumerated().map { index, name in
            SetupPlayer(name: name.isEmpty ? "Player \(index + 1)" : name)
        }
    }

    private func startTimerIfNeeded() {
        guard timer == nil else { return }

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.mutateGame(recordUndo: false) { game in
                    guard game.isTimerRunning else { return }
                    game.elapsedTime += 1
                }
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func syncTimerStateWithCurrentGame() {
        if currentGame?.isTimerRunning == true {
            startTimerIfNeeded()
        } else {
            stopTimer()
        }
    }

    private func normalizedTokenStatLine(_ statLine: String?) -> String? {
        guard let statLine else { return nil }
        let trimmed = statLine.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private func rememberRecentToken(name: String, statLine: String?) {
        let template = TokenTemplate(name: name, statLine: statLine)
        settings.recentTokenTemplates.removeAll(where: { $0 == template })
        settings.recentTokenTemplates.insert(template, at: 0)
        settings.recentTokenTemplates = Array(settings.recentTokenTemplates.prefix(6))
        persistSettings()
    }

    private static let defaultTokenTemplates: [TokenTemplate] = [
        TokenTemplate(name: "Goblin", statLine: "1/1"),
        TokenTemplate(name: "Soldier", statLine: "1/1"),
        TokenTemplate(name: "Zombie", statLine: "2/2"),
        TokenTemplate(name: "Treasure", statLine: nil),
        TokenTemplate(name: "Clue", statLine: nil),
        TokenTemplate(name: "Food", statLine: nil)
    ]
}
