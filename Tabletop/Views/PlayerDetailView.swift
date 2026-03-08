import SwiftUI

struct PlayerDetailView: View {
    @ObservedObject var viewModel: GameViewModel
    let playerID: UUID

    @Environment(\.dismiss) private var dismiss

    @State private var newCustomCounterName = ""

    var body: some View {
        Group {
            if let player = viewModel.player(for: playerID) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        warningBanner(for: player)

                        LifeControlView(
                            title: "Life Total",
                            value: player.lifeTotal,
                            accent: player.theme.color,
                            decreaseOne: { viewModel.adjustLife(playerID: player.id, delta: -1) },
                            decreaseFive: { viewModel.adjustLife(playerID: player.id, delta: -5) },
                            reset: { viewModel.resetLife(playerID: player.id) },
                            increaseOne: { viewModel.adjustLife(playerID: player.id, delta: 1) },
                            increaseFive: { viewModel.adjustLife(playerID: player.id, delta: 5) }
                        )

                        VStack(spacing: 10) {
                            SectionHeaderView(title: "Poison")

                            CounterRowView(
                                title: "Poison Counters",
                                value: player.poisonCounters,
                                tint: poisonColor(for: player.poisonCounters),
                                decrement: { viewModel.adjustPoison(playerID: player.id, delta: -1) },
                                increment: { viewModel.adjustPoison(playerID: player.id, delta: 1) }
                            )
                        }

                        VStack(spacing: 10) {
                            SectionHeaderView(
                                title: "Custom Counters",
                                subtitle: "Use this for Energy, charge, storm, and anything else"
                            )

                            HStack(spacing: 8) {
                                TextField("Add custom counter", text: $newCustomCounterName)
                                    .textInputAutocapitalization(.words)
                                    .autocorrectionDisabled()
                                    .padding(10)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(Color(.tertiarySystemBackground))
                                    )

                                Button("Add") {
                                    viewModel.addCustomCounter(playerID: player.id, name: newCustomCounterName)
                                    newCustomCounterName = ""
                                }
                                .buttonStyle(.borderedProminent)
                            }

                            if player.customCounters.isEmpty {
                                EmptyStateView(
                                    systemImage: "plus.rectangle.on.rectangle",
                                    title: "No Custom Counters",
                                    message: "Track Energy, treasure, storm count, charge, or any custom value."
                                )
                            } else {
                                ForEach(player.customCounters) { counter in
                                    HStack(spacing: 10) {
                                        Text(counter.name)
                                            .font(.title3.weight(.semibold))
                                            .lineLimit(1)

                                        Spacer()

                                        Button(action: {
                                            viewModel.adjustCustomCounter(playerID: player.id, counterID: counter.id, delta: -1)
                                        }) {
                                            Image(systemName: "minus")
                                                .font(.headline.weight(.bold))
                                                .frame(width: 44, height: 44)
                                                .background(
                                                    Circle()
                                                        .fill(Color.accentColor.opacity(0.16))
                                                )
                                        }
                                        .buttonStyle(.plain)

                                        Text("\(counter.value)")
                                            .font(.system(size: 32, weight: .bold, design: .rounded))
                                            .monospacedDigit()
                                            .frame(minWidth: 60)
                                            .padding(.vertical, 8)
                                            .background(
                                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                    .fill(Color.accentColor.opacity(0.16))
                                            )

                                        Button(action: {
                                            viewModel.adjustCustomCounter(playerID: player.id, counterID: counter.id, delta: 1)
                                        }) {
                                            Image(systemName: "plus")
                                                .font(.headline.weight(.bold))
                                                .frame(width: 44, height: 44)
                                                .background(
                                                    Circle()
                                                        .fill(Color.accentColor.opacity(0.16))
                                                )
                                        }
                                        .buttonStyle(.plain)

                                        Button(role: .destructive) {
                                            viewModel.removeCustomCounter(playerID: player.id, counterID: counter.id)
                                        } label: {
                                            Image(systemName: "trash")
                                                .font(.subheadline.weight(.bold))
                                                .frame(width: 38, height: 38)
                                                .background(
                                                    Circle()
                                                        .fill(Color.red.opacity(0.16))
                                                )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(Color(.secondarySystemBackground))
                                    )
                                }
                            }
                        }

                        VStack(spacing: 10) {
                            SectionHeaderView(title: "Tokens")

                            TokenTrackerView(
                                tokens: player.tokenEntries,
                                quickTokens: viewModel.quickTokenTemplates,
                                onAdd: { name, statLine in
                                    viewModel.addToken(playerID: player.id, name: name, statLine: statLine)
                                },
                                onAdjust: { tokenID, delta in
                                    viewModel.adjustToken(playerID: player.id, tokenID: tokenID, delta: delta)
                                },
                                onRemove: { tokenID in
                                    viewModel.removeToken(playerID: player.id, tokenID: tokenID)
                                }
                            )
                        }
                    }
                    .padding(16)
                }
                .background(Color(.systemGroupedBackground).ignoresSafeArea())
                .navigationTitle(player.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") {
                            dismiss()
                        }
                    }
                }
            } else {
                EmptyStateView(
                    systemImage: "person.crop.circle.badge.exclamationmark",
                    title: "Player Missing",
                    message: "This player is no longer part of the active game."
                )
            }
        }
    }

    @ViewBuilder
    private func warningBanner(for player: Player) -> some View {
        let lifeWarning = WarningLogic.lifeWarning(for: player.lifeTotal)
        let poisonWarning = WarningLogic.poisonWarning(for: player.poisonCounters)

        if lifeWarning == .danger || poisonWarning == .danger {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                Text(warningText(lifeWarning: lifeWarning, poisonWarning: poisonWarning))
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(.white)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.red)
            )
        }
    }

    private func warningText(lifeWarning: WarningLevel, poisonWarning: WarningLevel) -> String {
        if poisonWarning == .danger {
            return "Poison counters are at lethal"
        }
        return "Life total is critically low"
    }

    private func poisonColor(for value: Int) -> Color {
        switch WarningLogic.poisonWarning(for: value) {
        case .normal:
            return .green
        case .caution:
            return .orange
        case .danger:
            return .red
        }
    }
}

#Preview {
    let viewModel = PreviewData.makeActiveGameViewModel()
    return NavigationStack {
        if let id = viewModel.currentGame?.players.first?.id {
            PlayerDetailView(viewModel: viewModel, playerID: id)
        }
    }
}
