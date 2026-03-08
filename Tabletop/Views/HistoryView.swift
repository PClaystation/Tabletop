import SwiftUI

struct HistoryView: View {
    @ObservedObject var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    var body: some View {
        Group {
            if viewModel.history.isEmpty {
                EmptyStateView(
                    systemImage: "book.closed",
                    title: "No Match History",
                    message: "Finished games are saved here with winner and duration."
                )
            } else if filteredHistory.isEmpty {
                EmptyStateView(
                    systemImage: "magnifyingglass",
                    title: "No Matches Found",
                    message: "Try another player name or clear the search."
                )
            } else {
                List {
                    Section {
                        HistorySummaryRow(
                            label: "Games",
                            value: "\(filteredHistory.count)"
                        )
                        HistorySummaryRow(
                            label: "Average Duration",
                            value: DurationFormatter.string(from: averageDuration)
                        )
                        HistorySummaryRow(
                            label: "Top Winner",
                            value: topWinnerName ?? "No winner yet"
                        )
                    } header: {
                        Text("Summary")
                    }

                    if searchTextTrimmed.isEmpty {
                        ForEach(filteredHistory) { record in
                            recordRow(record)
                        }
                        .onDelete(perform: viewModel.deleteHistory)
                    } else {
                        ForEach(filteredHistory) { record in
                            recordRow(record)
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("History")
        .searchable(text: $searchText, prompt: "Search by player")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Done") {
                    dismiss()
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                if !viewModel.history.isEmpty {
                    Button("Clear", role: .destructive) {
                        viewModel.clearHistory()
                    }
                }
            }
        }
    }

    private var searchTextTrimmed: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var filteredHistory: [MatchRecord] {
        guard !searchTextTrimmed.isEmpty else { return viewModel.history }
        let query = searchTextTrimmed.lowercased()

        return viewModel.history.filter { record in
            record.playerNames.contains(where: { $0.lowercased().contains(query) }) ||
                (record.winnerName?.lowercased().contains(query) ?? false)
        }
    }

    private var averageDuration: TimeInterval {
        guard !filteredHistory.isEmpty else { return 0 }
        let total = filteredHistory.reduce(0) { $0 + $1.duration }
        return total / Double(filteredHistory.count)
    }

    private var topWinnerName: String? {
        var winsByPlayer: [String: Int] = [:]
        for record in filteredHistory {
            guard let winner = record.winnerName, !winner.isEmpty else { continue }
            winsByPlayer[winner, default: 0] += 1
        }

        return winsByPlayer.max(by: { lhs, rhs in
            if lhs.value == rhs.value {
                return lhs.key > rhs.key
            }
            return lhs.value < rhs.value
        })?.key
    }

    @ViewBuilder
    private func recordRow(_ record: MatchRecord) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(record.format.displayName)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )

                Spacer()

                Text(record.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(record.playerNames.joined(separator: " vs "))
                .font(.body.weight(.medium))
                .lineLimit(2)

            HStack {
                Text("Winner: \(record.winnerName ?? "None")")
                Spacer()
                Text(DurationFormatter.string(from: record.duration))
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }
}

private struct HistorySummaryRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.headline.monospacedDigit())
        }
    }
}

#Preview {
    NavigationStack {
        HistoryView(viewModel: PreviewData.makeActiveGameViewModel())
    }
}
