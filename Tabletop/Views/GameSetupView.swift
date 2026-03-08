import SwiftUI

struct GameSetupView: View {
    @ObservedObject var viewModel: GameViewModel

    private let playerRange = 2...6
    private let setupPresets: [SetupPreset] = [
        SetupPreset(label: "Duel", players: 2, life: 20),
        SetupPreset(label: "Pod", players: 4, life: 20),
        SetupPreset(label: "Crowd", players: 6, life: 20)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeaderView(
                    title: "Quick Start",
                    subtitle: "One tap presets for common table setups"
                )

                HStack(spacing: 10) {
                    ForEach(setupPresets) { preset in
                        Button {
                            viewModel.applySetupPreset(playerCount: preset.players, startingLife: preset.life)
                        } label: {
                            VStack(spacing: 4) {
                                Text(preset.label)
                                    .font(.headline)
                                Text("\(preset.players)P • \(preset.life) life")
                                    .font(.caption)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(
                                        viewModel.setupPlayerCount == preset.players && viewModel.setupStartingLife == preset.life
                                            ? Color.accentColor
                                            : Color(.secondarySystemBackground)
                                    )
                            )
                            .foregroundStyle(
                                viewModel.setupPlayerCount == preset.players && viewModel.setupStartingLife == preset.life
                                    ? Color.white
                                    : Color.primary
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                SectionHeaderView(
                    title: "Players",
                    subtitle: "Set up a casual table with 2 to 6 players"
                )

                Stepper(value: setupPlayerCountBinding, in: playerRange) {
                    HStack {
                        Text("Player Count")
                        Spacer()
                        Text("\(viewModel.setupPlayerCount)")
                            .font(.headline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(.secondarySystemBackground))
                )

                VStack(spacing: 10) {
                    ForEach(Array(viewModel.setupPlayers.prefix(viewModel.setupPlayerCount).enumerated()), id: \.element.id) { index, player in
                        SetupPlayerRowView(
                            index: index,
                            name: Binding(
                                get: { viewModel.setupPlayers[index].name },
                                set: { viewModel.updateSetupPlayerName(id: player.id, name: $0) }
                            ),
                            accent: PlayerThemePalette.theme(at: index).color
                        )
                    }
                }

                Button {
                    viewModel.shuffleSetupPlayers()
                } label: {
                    Label("Shuffle Seat Order", systemImage: "shuffle")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)

                SectionHeaderView(
                    title: "Starting Life",
                    subtitle: "20 is the default for normal 60-card games"
                )

                HStack(spacing: 10) {
                    ForEach(LifePresets.common, id: \.self) { preset in
                        Button {
                            viewModel.applyLifePreset(preset)
                        } label: {
                            Text("\(preset)")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(viewModel.setupStartingLife == preset ? Color.accentColor : Color(.secondarySystemBackground))
                                )
                                .foregroundStyle(viewModel.setupStartingLife == preset ? Color.white : Color.primary)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Stepper(value: startingLifeBinding, in: 1...200) {
                    HStack {
                        Text("Custom Life")
                        Spacer()
                        Text("\(viewModel.setupStartingLife)")
                            .font(.headline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(.secondarySystemBackground))
                )

                Button {
                    viewModel.startGame()
                } label: {
                    Label("Start Game", systemImage: "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Text("Tip: tap a player panel in-game for detailed tokens and custom counter controls.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 2)
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }

    private var setupPlayerCountBinding: Binding<Int> {
        Binding(
            get: { viewModel.setupPlayerCount },
            set: { viewModel.setSetupPlayerCount($0) }
        )
    }

    private var startingLifeBinding: Binding<Int> {
        Binding(
            get: { viewModel.setupStartingLife },
            set: { viewModel.setupStartingLife = max(1, $0) }
        )
    }
}

private struct SetupPreset: Identifiable {
    var id: String { label }
    let label: String
    let players: Int
    let life: Int
}

#Preview {
    NavigationStack {
        GameSetupView(viewModel: PreviewData.makeSetupViewModel())
    }
}
