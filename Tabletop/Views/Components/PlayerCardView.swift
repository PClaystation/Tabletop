import SwiftUI

struct PlayerCardView: View {
    let player: Player
    let isActive: Bool
    let largeLayout: Bool
    let onTapDetails: () -> Void
    let onLifeChange: (Int) -> Void
    let onResetLife: () -> Void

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

    private var poisonColor: Color {
        switch WarningLogic.poisonWarning(for: player.poisonCounters) {
        case .normal:
            return .secondary
        case .caution:
            return .orange
        case .danger:
            return .red
        }
    }

    private var totalTokens: Int {
        player.tokenEntries.reduce(0) { $0 + $1.count }
    }

    private var totalCustomCounterValue: Int {
        player.customCounters.reduce(0) { $0 + $1.value }
    }

    private var lifeFontSize: CGFloat {
        largeLayout ? 82 : 56
    }

    private var controlHeight: CGFloat {
        largeLayout ? 46 : 40
    }

    var body: some View {
        VStack(alignment: .leading, spacing: largeLayout ? 14 : 12) {
            HStack(spacing: 10) {
                Circle()
                    .fill(player.theme.color)
                    .frame(width: 10, height: 10)

                Text(player.name)
                    .font(largeLayout ? .title3.weight(.bold) : .headline)
                    .lineLimit(1)

                Spacer()

                if isActive {
                    Text("Turn")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule(style: .continuous)
                                .fill(player.theme.color)
                        )
                }

                Button(action: onTapDetails) {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open details for \(player.name)")
            }

            Button(action: onTapDetails) {
                Text("\(player.lifeTotal)")
                    .font(.system(size: lifeFontSize, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(lifeColor)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)

            HStack(spacing: 8) {
                QuickDeltaButton(label: "-5", height: controlHeight) { onLifeChange(-5) }
                QuickDeltaButton(label: "-1", height: controlHeight) { onLifeChange(-1) }
                QuickDeltaButton(label: "Reset", height: controlHeight, emphasized: true, action: onResetLife)
                QuickDeltaButton(label: "+1", height: controlHeight) { onLifeChange(1) }
                QuickDeltaButton(label: "+5", height: controlHeight) { onLifeChange(5) }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    StatPill(label: "Poison \(player.poisonCounters)", systemImage: "drop.fill", tint: poisonColor)

                    if totalTokens > 0 {
                        StatPill(label: "Tokens \(totalTokens)", systemImage: "person.2.fill", tint: .secondary)
                    }

                    if totalCustomCounterValue > 0 {
                        StatPill(label: "Counters \(totalCustomCounterValue)", systemImage: "plus.rectangle.on.rectangle", tint: .teal)
                    }
                }
            }
        }
        .padding(largeLayout ? 16 : 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(isActive ? player.theme.color : Color.clear, lineWidth: 2)
        )
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onTapGesture(perform: onTapDetails)
    }
}

private struct StatPill: View {
    let label: String
    let systemImage: String
    let tint: Color

    var body: some View {
        Label(label, systemImage: systemImage)
            .font(.footnote.weight(.bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                Capsule(style: .continuous)
                    .fill(tint.opacity(0.14))
            )
            .foregroundStyle(tint)
            .lineLimit(1)
    }
}

private struct QuickDeltaButton: View {
    let label: String
    let height: CGFloat
    var emphasized: Bool = false
    let action: () -> Void

    var body: some View {
        Button(label, action: action)
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(emphasized ? Color.accentColor.opacity(0.16) : Color(.tertiarySystemBackground))
            )
            .foregroundStyle(emphasized ? Color.accentColor : Color.primary)
    }
}

#Preview {
    PlayerCardView(
        player: Player(
            name: "Mia",
            lifeTotal: 33,
            theme: .emerald,
            poisonCounters: 2,
            customCounters: [CustomCounter(name: "Energy", value: 4)],
            tokenEntries: [TokenEntry(name: "Goblin", count: 3)]
        ),
        isActive: true,
        largeLayout: true,
        onTapDetails: {},
        onLifeChange: { _ in },
        onResetLife: {}
    )
    .padding()
}
