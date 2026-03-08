import SwiftUI

struct TurnTrackerView: View {
    let turn: Int
    let activePlayer: String
    let direction: TurnDirection
    let elapsedTime: String
    let timerRunning: Bool
    let canUndo: Bool
    let canRedo: Bool
    let onUndo: () -> Void
    let onRedo: () -> Void
    let onNextTurn: () -> Void
    let onToggleDirection: () -> Void
    let onToggleTimer: () -> Void

    private var directionTitle: String {
        direction == .clockwise ? "Clockwise" : "Reverse"
    }

    private var directionSymbol: String {
        direction == .clockwise ? "arrow.clockwise" : "arrow.counterclockwise"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Turn \(turn)")
                        .font(.headline.weight(.bold))
                    Text("Active: \(activePlayer)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(elapsedTime)
                        .font(.headline.monospacedDigit())
                    Text(timerRunning ? "Running" : "Paused")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
                        Button(action: onUndo) {
                            Image(systemName: "arrow.uturn.backward")
                                .frame(width: 28, height: 28)
                                .background(
                                    Circle()
                                        .fill(Color(.tertiarySystemBackground))
                                )
                        }
                        .buttonStyle(.plain)
                        .disabled(!canUndo)
                        .opacity(canUndo ? 1 : 0.45)

                        Button(action: onRedo) {
                            Image(systemName: "arrow.uturn.forward")
                                .frame(width: 28, height: 28)
                                .background(
                                    Circle()
                                        .fill(Color(.tertiarySystemBackground))
                                )
                        }
                        .buttonStyle(.plain)
                        .disabled(!canRedo)
                        .opacity(canRedo ? 1 : 0.45)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                }
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    Button(action: onToggleDirection) {
                        TurnActionLabel(
                            title: directionTitle,
                            icon: directionSymbol
                        )
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .accessibilityLabel("Turn direction: \(direction.label)")

                    Button(action: onToggleTimer) {
                        TurnActionLabel(
                            title: timerRunning ? "Pause" : "Resume",
                            icon: timerRunning ? "pause.fill" : "play.fill"
                        )
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)

                    Button(action: onNextTurn) {
                        TurnActionLabel(
                            title: "Next Turn",
                            icon: "arrow.right.circle.fill"
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }

                VStack(spacing: 8) {
                    HStack(spacing: 10) {
                        Button(action: onToggleDirection) {
                            TurnActionLabel(
                                title: direction == .clockwise ? "CW" : "CCW",
                                icon: directionSymbol
                            )
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                        .accessibilityLabel("Turn direction: \(direction.label)")

                        Button(action: onToggleTimer) {
                            TurnActionLabel(
                                title: timerRunning ? "Pause" : "Resume",
                                icon: timerRunning ? "pause.fill" : "play.fill"
                            )
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    }

                    Button(action: onNextTurn) {
                        TurnActionLabel(
                            title: "Next Turn",
                            icon: "arrow.right.circle.fill"
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

private struct TurnActionLabel: View {
    let title: String
    let icon: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
            Text(title)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .allowsTightening(true)
                .layoutPriority(1)
        }
        .font(.subheadline.weight(.semibold))
        .lineLimit(1)
        .frame(maxWidth: .infinity, minHeight: 44)
    }
}

#Preview {
    TurnTrackerView(
        turn: 7,
        activePlayer: "Aria",
        direction: .clockwise,
        elapsedTime: "28:44",
        timerRunning: true,
        canUndo: true,
        canRedo: false,
        onUndo: {},
        onRedo: {},
        onNextTurn: {},
        onToggleDirection: {},
        onToggleTimer: {}
    )
    .padding()
}
