import SwiftUI

struct CounterRowView: View {
    let title: String
    let value: Int
    var tint: Color = .accentColor
    let decrement: () -> Void
    let increment: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.title3.weight(.semibold))

            Spacer()

            Button(action: decrement) {
                CounterStepButton(systemImage: "minus", tint: tint)
            }
            .buttonStyle(.plain)

            Text("\(value)")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(tint)
                .frame(minWidth: 64)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(tint.opacity(0.16))
                )

            Button(action: increment) {
                CounterStepButton(systemImage: "plus", tint: tint)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

private struct CounterStepButton: View {
    let systemImage: String
    let tint: Color

    var body: some View {
        Image(systemName: systemImage)
            .font(.headline.weight(.bold))
            .foregroundStyle(tint)
            .frame(width: 44, height: 44)
            .background(
                Circle()
                    .fill(tint.opacity(0.16))
            )
    }
}

#Preview {
    CounterRowView(title: "Poison", value: 4, tint: .green, decrement: {}, increment: {})
        .padding()
}
