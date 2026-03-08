import SwiftUI

struct MainTableView: View {
    @ObservedObject var viewModel: GameViewModel

    @State private var selectedPlayerID: UUID?
    @State private var showingDiceRoller = false
    @State private var showingEndGameDialog = false
    @State private var showSeatDetails = false

    var body: some View {
        Group {
            if let game = viewModel.currentGame {
                VStack(spacing: 10) {
                    TurnTrackerView(
                        turn: game.turnNumber,
                        activePlayer: viewModel.activePlayerName,
                        direction: game.direction,
                        elapsedTime: viewModel.formattedElapsedTime,
                        timerRunning: game.isTimerRunning,
                        canUndo: viewModel.canUndo,
                        canRedo: viewModel.canRedo,
                        onUndo: viewModel.undoLastChange,
                        onRedo: viewModel.redoLastChange,
                        onNextTurn: viewModel.nextTurn,
                        onToggleDirection: viewModel.toggleDirection,
                        onToggleTimer: viewModel.toggleTimer
                    )

                    if let activePlayer = game.activePlayer {
                        ActiveTurnPanel(
                            player: activePlayer,
                            onOpenDetails: { selectedPlayerID = activePlayer.id },
                            onLifeChange: { delta in viewModel.adjustLife(playerID: activePlayer.id, delta: delta) },
                            onResetLife: { viewModel.resetLife(playerID: activePlayer.id) },
                            onPoisonChange: { delta in viewModel.adjustPoison(playerID: activePlayer.id, delta: delta) },
                            quickTokens: viewModel.quickTokenTemplates,
                            onAddToken: { name, statLine in
                                viewModel.addToken(playerID: activePlayer.id, name: name, statLine: statLine)
                            },
                            onTokenChange: { tokenID, delta in
                                viewModel.adjustToken(playerID: activePlayer.id, tokenID: tokenID, delta: delta)
                            },
                            onRemoveToken: { tokenID in
                                viewModel.removeToken(playerID: activePlayer.id, tokenID: tokenID)
                            },
                            onAddCustomCounter: { viewModel.addCustomCounter(playerID: activePlayer.id, name: $0) },
                            onCustomCounterChange: { counterID, delta in
                                viewModel.adjustCustomCounter(playerID: activePlayer.id, counterID: counterID, delta: delta)
                            },
                            onRemoveCustomCounter: { counterID in
                                viewModel.removeCustomCounter(playerID: activePlayer.id, counterID: counterID)
                            }
                        )
                        .gesture(
                            DragGesture(minimumDistance: 28)
                                .onEnded { value in
                                    guard abs(value.translation.width) > abs(value.translation.height) else { return }
                                    guard abs(value.translation.width) > 52 else { return }
                                    viewModel.focusRelativePlayer(step: value.translation.width < 0 ? 1 : -1)
                                }
                        )
                        .frame(maxHeight: .infinity)
                        .layoutPriority(2)
                    }

                    let otherPlayers = game.players.filter { $0.id != game.activePlayer?.id }
                    if !otherPlayers.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            SeatSwitcherBar(
                                players: otherPlayers,
                                showSeatDetails: showSeatDetails,
                                onToggleSeatDetails: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        showSeatDetails.toggle()
                                    }
                                },
                                onSelectPlayer: { playerID in
                                    viewModel.setActivePlayer(playerID: playerID)
                                }
                            )

                            if showSeatDetails {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(otherPlayers) { player in
                                            CompactSeatCard(
                                                player: player,
                                                onTap: { viewModel.setActivePlayer(playerID: player.id) },
                                                onDetail: { selectedPlayerID = player.id }
                                            )
                                        }
                                    }
                                }
                                .frame(height: 118)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                            }
                        }
                    }

                    HStack(spacing: 10) {
                        Button {
                            showingDiceRoller = true
                        } label: {
                            Label("Dice / Coin", systemImage: "dice.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.regular)

                        Button {
                            showingEndGameDialog = true
                        } label: {
                            Label("End Game", systemImage: "flag.checkered")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                        .controlSize(.regular)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .background(Color(.systemGroupedBackground).ignoresSafeArea())
                .sheet(isPresented: playerSheetBinding) {
                    if let selectedPlayerID {
                        NavigationStack {
                            PlayerDetailView(viewModel: viewModel, playerID: selectedPlayerID)
                        }
                    }
                }
                .sheet(isPresented: $showingDiceRoller) {
                    NavigationStack {
                        DiceRollerView(viewModel: viewModel)
                    }
                }
                .confirmationDialog("End game and save to history", isPresented: $showingEndGameDialog) {
                    ForEach(game.players) { player in
                        Button("\(player.name) won") {
                            viewModel.endGame(winnerID: player.id)
                        }
                    }

                    Button("No winner") {
                        viewModel.endGame(winnerID: nil)
                    }

                    Button("Cancel", role: .cancel) {}
                }
            } else {
                EmptyStateView(
                    systemImage: "table.furniture",
                    title: "No Active Game",
                    message: "Start a game from setup to open the table dashboard."
                )
            }
        }
    }

    private var playerSheetBinding: Binding<Bool> {
        Binding(
            get: { selectedPlayerID != nil },
            set: { isPresented in
                if !isPresented {
                    selectedPlayerID = nil
                }
            }
        )
    }
}

private struct ActiveTurnPanel: View {
    let player: Player
    let onOpenDetails: () -> Void
    let onLifeChange: (Int) -> Void
    let onResetLife: () -> Void
    let onPoisonChange: (Int) -> Void
    let quickTokens: [TokenTemplate]
    let onAddToken: (String, String?) -> Void
    let onTokenChange: (UUID, Int) -> Void
    let onRemoveToken: (UUID) -> Void
    let onAddCustomCounter: (String) -> Void
    let onCustomCounterChange: (UUID, Int) -> Void
    let onRemoveCustomCounter: (UUID) -> Void

    @State private var newTokenName = ""
    @State private var newTokenStats = ""
    @State private var newCustomCounterName = ""
    private let quickCounterSuggestions = ["Energy", "Charge", "Storm", "Loyalty"]

    private var lifeColor: Color {
        switch WarningLogic.lifeWarning(for: player.lifeTotal) {
        case .normal:
            return .primary
        case .caution:
            return .orange
        case .danger:
            return .red
        }
    }

    private var poisonTint: Color {
        switch WarningLogic.poisonWarning(for: player.poisonCounters) {
        case .normal:
            return .green
        case .caution:
            return .orange
        case .danger:
            return .red
        }
    }

    private var visibleCustomCounters: [CustomCounter] {
        player.customCounters.filter { $0.value > 0 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Circle()
                    .fill(player.theme.color)
                    .frame(width: 12, height: 12)

                Text(player.name)
                    .font(.title2.weight(.bold))

                Text("Current Turn")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule(style: .continuous)
                            .fill(player.theme.color)
                    )

                Spacer()

                Button("Details", action: onOpenDetails)
                    .buttonStyle(.bordered)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("\(player.lifeTotal)")
                        .font(.system(size: 104, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(lifeColor)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    HStack(spacing: 8) {
                        SpotlightControlButton(label: "-5") { onLifeChange(-5) }
                        SpotlightControlButton(label: "-1") { onLifeChange(-1) }
                        SpotlightControlButton(label: "Reset", emphasized: true, action: onResetLife)
                        SpotlightControlButton(label: "+1") { onLifeChange(1) }
                        SpotlightControlButton(label: "+5") { onLifeChange(5) }
                    }

                    HStack(spacing: 10) {
                        Text("Poison")
                            .font(.headline)

                        Spacer()

                        Button(action: { onPoisonChange(-1) }) {
                            Image(systemName: "minus")
                                .font(.headline.weight(.bold))
                                .frame(width: 36, height: 36)
                                .background(Circle().fill(poisonTint.opacity(0.14)))
                        }
                        .buttonStyle(.plain)

                        Text("\(player.poisonCounters)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(poisonTint)
                            .frame(minWidth: 56)

                        Button(action: { onPoisonChange(1) }) {
                            Image(systemName: "plus")
                                .font(.headline.weight(.bold))
                                .frame(width: 36, height: 36)
                                .background(Circle().fill(poisonTint.opacity(0.14)))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color(.tertiarySystemBackground))
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Board Snapshot")
                            .font(.headline)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                if player.tokenEntries.isEmpty {
                                    SnapshotChip(text: "No tokens", tint: .secondary)
                                } else {
                                    ForEach(player.tokenEntries) { token in
                                        SnapshotChip(
                                            text: tokenSnapshotLabel(token),
                                            tint: player.theme.color
                                        )
                                    }
                                }
                            }
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                SnapshotChip(
                                    text: "Poison \(player.poisonCounters)",
                                    tint: poisonTint
                                )

                                if visibleCustomCounters.isEmpty {
                                    SnapshotChip(text: "No custom counters", tint: .secondary)
                                } else {
                                    ForEach(visibleCustomCounters) { counter in
                                        SnapshotChip(
                                            text: "\(counter.name) \(counter.value)",
                                            tint: .teal
                                        )
                                    }
                                }
                            }
                        }
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color(.tertiarySystemBackground))
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Quick Tokens")
                            .font(.headline)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(quickTokens) { token in
                                    Button {
                                        onAddToken(token.name, token.statLine)
                                    } label: {
                                        Label(token.displayLabel, systemImage: "plus")
                                            .font(.footnote.weight(.semibold))
                                            .lineLimit(1)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 8)
                                            .background(
                                                Capsule(style: .continuous)
                                                    .fill(Color.accentColor.opacity(0.16))
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        HStack(spacing: 8) {
                            TextField("Token name", text: $newTokenName)
                                .textInputAutocapitalization(.words)
                                .autocorrectionDisabled()
                                .submitLabel(.done)
                                .onSubmit { addTokenFromInput() }
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(Color(.tertiarySystemBackground))
                                )

                            TextField("P/T", text: $newTokenStats)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .multilineTextAlignment(.center)
                                .frame(width: 68)
                                .submitLabel(.done)
                                .onSubmit { addTokenFromInput() }
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(Color(.tertiarySystemBackground))
                                )

                            Button("+1") {
                                addTokenFromInput()
                            }
                            .buttonStyle(.borderedProminent)

                            Button("+3") {
                                addTokenFromInput(multiplier: 3)
                            }
                            .buttonStyle(.bordered)
                        }

                        if player.tokenEntries.isEmpty {
                            Text("No tokens yet")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            VStack(spacing: 8) {
                                ForEach(player.tokenEntries) { token in
                                    SpotlightTokenRow(
                                        name: token.name,
                                        statLine: token.statLine,
                                        count: token.count,
                                        onMinus: { onTokenChange(token.id, -1) },
                                        onPlus: { onTokenChange(token.id, 1) },
                                        onRemove: { onRemoveToken(token.id) }
                                    )
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Custom Counters")
                            .font(.headline)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(quickCounterSuggestions, id: \.self) { counterName in
                                    Button {
                                        onAddCustomCounter(counterName)
                                    } label: {
                                        Label(counterName, systemImage: "plus")
                                            .font(.footnote.weight(.semibold))
                                            .lineLimit(1)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 8)
                                            .background(
                                                Capsule(style: .continuous)
                                                    .fill(Color.teal.opacity(0.16))
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        HStack(spacing: 8) {
                            TextField("Add custom counter", text: $newCustomCounterName)
                                .textInputAutocapitalization(.words)
                                .autocorrectionDisabled()
                                .submitLabel(.done)
                                .onSubmit {
                                    onAddCustomCounter(newCustomCounterName)
                                    newCustomCounterName = ""
                                }
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(Color(.tertiarySystemBackground))
                                )

                            Button("Add") {
                                onAddCustomCounter(newCustomCounterName)
                                newCustomCounterName = ""
                            }
                            .buttonStyle(.borderedProminent)
                        }

                        if player.customCounters.isEmpty {
                            Text("No custom counters")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(player.customCounters) { counter in
                                        SpotlightCounterChip(
                                            name: counter.name,
                                            value: counter.value,
                                            onMinus: { onCustomCounterChange(counter.id, -1) },
                                            onPlus: { onCustomCounterChange(counter.id, 1) },
                                            onRemove: { onRemoveCustomCounter(counter.id) }
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(player.theme.color.opacity(0.8), lineWidth: 2)
        )
    }

    private func tokenSnapshotLabel(_ token: TokenEntry) -> String {
        if let statLine = token.statLine {
            return "\(token.count)x \(token.name) \(statLine)"
        }
        return "\(token.count)x \(token.name)"
    }

    private func addTokenFromInput(multiplier: Int = 1) {
        let trimmed = newTokenName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let normalizedStats = newTokenStats.trimmingCharacters(in: .whitespacesAndNewlines)
        let statLine = normalizedStats.isEmpty ? nil : normalizedStats

        for _ in 0..<max(1, multiplier) {
            onAddToken(trimmed, statLine)
        }

        newTokenName = ""
        newTokenStats = ""
    }
}

private struct SnapshotChip: View {
    let text: String
    let tint: Color

    var body: some View {
        Text(text)
            .font(.footnote.weight(.semibold))
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                Capsule(style: .continuous)
                    .fill(tint.opacity(0.16))
            )
            .foregroundStyle(tint)
    }
}

private struct SeatSwitcherBar: View {
    let players: [Player]
    let showSeatDetails: Bool
    let onToggleSeatDetails: () -> Void
    let onSelectPlayer: (UUID) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(players) { player in
                        Button {
                            onSelectPlayer(player.id)
                        } label: {
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(player.theme.color)
                                    .frame(width: 8, height: 8)
                                Text(player.name)
                                    .lineLimit(1)
                                Text("\(player.lifeTotal)")
                                    .monospacedDigit()
                                    .foregroundStyle(.secondary)
                            }
                            .font(.footnote.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(Color(.secondarySystemBackground))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Button {
                onToggleSeatDetails()
            } label: {
                Image(systemName: showSeatDetails ? "rectangle.compress.vertical" : "rectangle.expand.vertical")
                    .font(.subheadline.weight(.bold))
                    .frame(width: 34, height: 34)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(showSeatDetails ? "Hide seat details" : "Show seat details")
        }
    }
}

private struct SpotlightControlButton: View {
    let label: String
    var emphasized: Bool = false
    let action: () -> Void

    var body: some View {
        Button(label, action: action)
            .font(.headline)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(emphasized ? Color.accentColor.opacity(0.16) : Color(.tertiarySystemBackground))
            )
            .foregroundStyle(emphasized ? Color.accentColor : Color.primary)
    }
}

private struct SpotlightTokenRow: View {
    let name: String
    let statLine: String?
    let count: Int
    let onMinus: () -> Void
    let onPlus: () -> Void
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text(name)
                    .font(.headline.weight(.semibold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.84)

                if let statLine {
                    Text(statLine)
                        .font(.caption.weight(.bold).monospacedDigit())
                        .foregroundStyle(Color.accentColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule(style: .continuous)
                                .fill(Color.accentColor.opacity(0.16))
                        )
                }

                Spacer()

                Button(role: .destructive, action: onRemove) {
                    Image(systemName: "trash")
                        .font(.footnote.weight(.bold))
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Color.red.opacity(0.16)))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 10) {
                Button(action: onMinus) {
                    Image(systemName: "minus")
                        .font(.subheadline.weight(.bold))
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Color.accentColor.opacity(0.16)))
                }
                .buttonStyle(.plain)

                Text("\(count)")
                    .font(.title3.weight(.bold).monospacedDigit())
                    .frame(minWidth: 34)

                Button(action: onPlus) {
                    Image(systemName: "plus")
                        .font(.subheadline.weight(.bold))
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Color.accentColor.opacity(0.16)))
                }
                .buttonStyle(.plain)

                Spacer()
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(.tertiarySystemBackground))
        )
    }
}

private struct SpotlightCounterChip: View {
    let name: String
    let value: Int
    let onMinus: () -> Void
    let onPlus: () -> Void
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Text(name)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)

            Button(action: onMinus) {
                Image(systemName: "minus.circle.fill")
            }
            .buttonStyle(.plain)

            Text("\(value)")
                .font(.headline.monospacedDigit())
                .frame(minWidth: 26)

            Button(action: onPlus) {
                Image(systemName: "plus.circle.fill")
            }
            .buttonStyle(.plain)

            Button(role: .destructive, action: onRemove) {
                Image(systemName: "trash")
                    .font(.footnote.weight(.bold))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            Capsule(style: .continuous)
                .fill(Color(.tertiarySystemBackground))
        )
    }
}

private struct CompactSeatCard: View {
    let player: Player
    let onTap: () -> Void
    let onDetail: () -> Void

    private var lifeColor: Color {
        switch WarningLogic.lifeWarning(for: player.lifeTotal) {
        case .normal:
            return .primary
        case .caution:
            return .orange
        case .danger:
            return .red
        }
    }

    private var tokenCount: Int {
        player.tokenEntries.reduce(0) { $0 + $1.count }
    }

    private var topTokenSummaries: [TokenEntry] {
        Array(player.tokenEntries.prefix(2))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Circle()
                    .fill(player.theme.color)
                    .frame(width: 9, height: 9)

                Text(player.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)

                Spacer()

                Button(action: onDetail) {
                    Image(systemName: "slider.horizontal.3")
                }
                .buttonStyle(.plain)
            }

            Text("\(player.lifeTotal)")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(lifeColor)

            HStack(spacing: 8) {
                Label("\(player.poisonCounters)", systemImage: "drop.fill")
                if tokenCount > 0 {
                    Label("\(tokenCount)", systemImage: "person.2.fill")
                }
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)

            if !topTokenSummaries.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(topTokenSummaries) { token in
                        HStack(spacing: 4) {
                            Text(token.name)
                                .font(.caption2.weight(.semibold))
                                .lineLimit(1)

                            if let statLine = token.statLine {
                                Text(statLine)
                                    .font(.caption2.weight(.bold).monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }

                            Spacer(minLength: 0)

                            Text("x\(token.count)")
                                .font(.caption2.weight(.bold).monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }

                    if player.tokenEntries.count > topTokenSummaries.count {
                        Text("+\(player.tokenEntries.count - topTokenSummaries.count) more")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(10)
        .frame(width: 164)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .onTapGesture(perform: onTap)
    }
}

#Preview {
    NavigationStack {
        MainTableView(viewModel: PreviewData.makeActiveGameViewModel())
    }
}
