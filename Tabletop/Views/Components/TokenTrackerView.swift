import SwiftUI

struct TokenTrackerView: View {
    let tokens: [TokenEntry]
    let quickTokens: [TokenTemplate]
    let onAdd: (String, String?) -> Void
    let onAdjust: (UUID, Int) -> Void
    let onRemove: (UUID) -> Void

    @State private var newTokenName = ""
    @State private var newTokenStats = ""

    var body: some View {
        VStack(spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(quickTokens) { token in
                        Button {
                            onAdd(token.name, token.statLine)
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

            if tokens.isEmpty {
                EmptyStateView(
                    systemImage: "square.stack.3d.up",
                    title: "No Tokens",
                    message: "Track token type, stats, and count during the game."
                )
                .padding(.vertical, 6)
            } else {
                ForEach(tokens) { token in
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(token.name)
                                .font(.title3.weight(.semibold))
                                .lineLimit(1)

                            if let statLine = token.statLine {
                                Text(statLine)
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Spacer()

                        Button(action: { onAdjust(token.id, -1) }) {
                            TokenStepButton(systemImage: "minus")
                        }
                        .buttonStyle(.plain)

                        Text("\(token.count)")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .frame(minWidth: 60)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.accentColor.opacity(0.16))
                            )

                        Button(action: { onAdjust(token.id, 1) }) {
                            TokenStepButton(systemImage: "plus")
                        }
                        .buttonStyle(.plain)

                        Button(role: .destructive, action: { onRemove(token.id) }) {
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
    }

    private func addTokenFromInput(multiplier: Int = 1) {
        let trimmed = newTokenName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let normalizedStats = newTokenStats.trimmingCharacters(in: .whitespacesAndNewlines)
        let statLine = normalizedStats.isEmpty ? nil : normalizedStats

        for _ in 0..<max(1, multiplier) {
            onAdd(trimmed, statLine)
        }

        newTokenName = ""
        newTokenStats = ""
    }
}

private struct TokenStepButton: View {
    let systemImage: String

    var body: some View {
        Image(systemName: systemImage)
            .font(.headline.weight(.bold))
            .foregroundStyle(Color.accentColor)
            .frame(width: 44, height: 44)
            .background(
                Circle()
                    .fill(Color.accentColor.opacity(0.16))
            )
    }
}

#Preview {
    TokenTrackerView(
        tokens: [
            TokenEntry(name: "Zombie", count: 4, statLine: "2/2"),
            TokenEntry(name: "Treasure", count: 2)
        ],
        quickTokens: [
            TokenTemplate(name: "Goblin", statLine: "1/1"),
            TokenTemplate(name: "Soldier", statLine: "1/1"),
            TokenTemplate(name: "Treasure", statLine: nil)
        ],
        onAdd: { _, _ in },
        onAdjust: { _, _ in },
        onRemove: { _ in }
    )
    .padding()
}
