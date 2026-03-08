import SwiftUI

struct DiceRollerView: View {
    @ObservedObject var viewModel: GameViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var customSides: Int = 12

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeaderView(title: "Dice", subtitle: "Quick rolls for table decisions")

                HStack(spacing: 10) {
                    rollButton(title: "d6", sides: 6)
                    rollButton(title: "d20", sides: 20)
                }

                HStack(spacing: 10) {
                    Stepper("Custom d\(customSides)", value: $customSides, in: 2...100)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color(.secondarySystemBackground))
                        )

                    Button("Roll") {
                        viewModel.rollDie(sides: customSides)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }

                SectionHeaderView(title: "Coin Flip")

                Button {
                    viewModel.flipCoin()
                } label: {
                    Label("Flip Coin", systemImage: "circle.lefthalf.filled")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

                if let last = viewModel.lastUtilityResult {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Latest")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(last)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )
                }

                if !viewModel.recentUtilityResults.isEmpty {
                    SectionHeaderView(title: "Recent Results")
                    ForEach(Array(viewModel.recentUtilityResults.enumerated()), id: \.offset) { _, result in
                        Text(result)
                            .font(.body.monospaced())
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color(.secondarySystemBackground))
                            )
                    }
                }
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationTitle("Dice & Coin")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") {
                    dismiss()
                }
            }
        }
    }

    private func rollButton(title: String, sides: Int) -> some View {
        Button {
            viewModel.rollDie(sides: sides)
        } label: {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
    }
}

#Preview {
    NavigationStack {
        DiceRollerView(viewModel: PreviewData.makeActiveGameViewModel())
    }
}
