import XCTest
@testable import Tabletop

final class TabletopTests: XCTestCase {
    func testDurationFormatter() {
        XCTAssertEqual(DurationFormatter.string(from: 65), "1:05")
        XCTAssertEqual(DurationFormatter.string(from: 3665), "1:01:05")
    }

    func testLegacySettingsDecodeUsesDefaultsForNewKeys() throws {
        let legacyJSON = """
        {
          "defaultPlayerCount": 3,
          "defaultStartingLife": 20,
          "recentPlayerNames": ["A", "B", "C"]
        }
        """

        let decoded = try JSONDecoder().decode(AppSettings.self, from: Data(legacyJSON.utf8))

        XCTAssertEqual(decoded.defaultPlayerCount, 3)
        XCTAssertEqual(decoded.defaultStartingLife, 20)
        XCTAssertEqual(decoded.recentPlayerNames, ["A", "B", "C"])
        XCTAssertEqual(decoded.recentTokenTemplates, [])
        XCTAssertTrue(decoded.hapticsEnabled)
    }

    @MainActor
    func testUndoRedoLifeChange() {
        let store = InMemoryPersistenceStore(settings: .default, history: [], currentGame: nil)
        let viewModel = GameViewModel(persistence: store)
        viewModel.startGame()

        guard let playerID = viewModel.currentGame?.players.first?.id else {
            XCTFail("Missing active player")
            return
        }

        viewModel.adjustLife(playerID: playerID, delta: -4)
        XCTAssertEqual(viewModel.currentGame?.players.first?.lifeTotal, 16)
        XCTAssertTrue(viewModel.canUndo)

        viewModel.undoLastChange()
        XCTAssertEqual(viewModel.currentGame?.players.first?.lifeTotal, 20)
        XCTAssertTrue(viewModel.canRedo)

        viewModel.redoLastChange()
        XCTAssertEqual(viewModel.currentGame?.players.first?.lifeTotal, 16)
    }

    @MainActor
    func testRecentTokenTemplateIsSavedAfterAddingToken() {
        let store = InMemoryPersistenceStore(settings: .default, history: [], currentGame: nil)
        let viewModel = GameViewModel(persistence: store)
        viewModel.startGame()

        guard let playerID = viewModel.currentGame?.players.first?.id else {
            XCTFail("Missing active player")
            return
        }

        viewModel.addToken(playerID: playerID, name: "Angel", statLine: "4/4")

        XCTAssertEqual(viewModel.quickTokenTemplates.first?.name, "Angel")
        XCTAssertEqual(viewModel.quickTokenTemplates.first?.statLine, "4/4")
        XCTAssertTrue(viewModel.settings.recentTokenTemplates.contains(where: { $0.name == "Angel" && $0.statLine == "4/4" }))
    }

    @MainActor
    func testFocusRelativePlayerCyclesSeatsWithoutAdvancingTurn() {
        let store = InMemoryPersistenceStore(settings: .default, history: [], currentGame: nil)
        let viewModel = GameViewModel(persistence: store)
        viewModel.setSetupPlayerCount(4)
        viewModel.startGame()

        let startingTurn = viewModel.currentGame?.turnNumber
        let startingActiveID = viewModel.currentGame?.activePlayer?.id

        viewModel.focusRelativePlayer(step: 1)
        XCTAssertEqual(viewModel.currentGame?.turnNumber, startingTurn)
        XCTAssertNotEqual(viewModel.currentGame?.activePlayer?.id, startingActiveID)

        viewModel.focusRelativePlayer(step: -1)
        XCTAssertEqual(viewModel.currentGame?.activePlayer?.id, startingActiveID)
    }
}
