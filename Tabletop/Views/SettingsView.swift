import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section("Defaults") {
                Stepper(value: playerCountBinding, in: 2...6) {
                    HStack {
                        Text("Default Players")
                        Spacer()
                        Text("\(viewModel.settings.defaultPlayerCount)")
                            .foregroundStyle(.secondary)
                    }
                }

                Stepper(value: startingLifeBinding, in: 1...200) {
                    HStack {
                        Text("Default Starting Life")
                        Spacer()
                        Text("\(viewModel.settings.defaultStartingLife)")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Feedback") {
                Toggle(
                    "Haptics",
                    isOn: Binding(
                        get: { viewModel.settings.hapticsEnabled },
                        set: { viewModel.updateHapticsEnabled($0) }
                    )
                )
            }

            Section("Recent Names") {
                if viewModel.settings.recentPlayerNames.isEmpty {
                    Text("No recent names yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.settings.recentPlayerNames, id: \.self) { name in
                        Text(name)
                    }
                }
            }

            Section("Recent Tokens") {
                if viewModel.settings.recentTokenTemplates.isEmpty {
                    Text("No recent tokens yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.settings.recentTokenTemplates) { token in
                        HStack {
                            Text(token.name)
                            if let statLine = token.statLine {
                                Text(statLine)
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                    }
                }
            }

            if viewModel.currentGame != nil {
                Section("Game") {
                    Button("Abandon Active Game", role: .destructive) {
                        viewModel.abandonCurrentGame()
                    }
                }
            }
        }
        .navigationTitle("Settings")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") {
                    dismiss()
                }
            }
        }
    }

    private var playerCountBinding: Binding<Int> {
        Binding(
            get: { viewModel.settings.defaultPlayerCount },
            set: { viewModel.updateDefaultPlayerCount($0) }
        )
    }

    private var startingLifeBinding: Binding<Int> {
        Binding(
            get: { viewModel.settings.defaultStartingLife },
            set: { viewModel.updateDefaultStartingLife($0) }
        )
    }
}

#Preview {
    NavigationStack {
        SettingsView(viewModel: PreviewData.makeActiveGameViewModel())
    }
}
