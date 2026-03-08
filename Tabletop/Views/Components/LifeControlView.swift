import SwiftUI

struct LifeControlView: View {
    let title: String
    let value: Int
    let accent: Color
    let decreaseOne: () -> Void
    let decreaseFive: () -> Void
    let reset: (() -> Void)?
    let increaseOne: () -> Void
    let increaseFive: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)

            Text("\(value)")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(accent)

            HStack(spacing: 10) {
                ControlPill(label: "-5", action: decreaseFive)
                ControlPill(label: "-1", action: decreaseOne)
                if let reset {
                    Spacer(minLength: 4)
                    ControlPill(label: "Reset", action: reset)
                    Spacer(minLength: 4)
                } else {
                    Spacer()
                }
                ControlPill(label: "+1", action: increaseOne)
                ControlPill(label: "+5", action: increaseFive)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

private struct ControlPill: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(label, action: action)
            .font(.headline)
            .frame(minWidth: 48, minHeight: 44)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(.tertiarySystemBackground))
            )
    }
}

#Preview {
    LifeControlView(
        title: "Life",
        value: 37,
        accent: .green,
        decreaseOne: {},
        decreaseFive: {},
        reset: {},
        increaseOne: {},
        increaseFive: {}
    )
    .padding()
}
