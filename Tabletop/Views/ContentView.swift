import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: GameViewModel

    @State private var showingSettings = false
    @State private var showingHistory = false

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.currentGame == nil {
                    GameSetupView(viewModel: viewModel)
                        .transition(.opacity)
                } else {
                    MainTableView(viewModel: viewModel)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: viewModel.currentGame?.id)
            .navigationTitle(viewModel.currentGame == nil ? "Game Setup" : "Table")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showingHistory = true
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                    }

                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
        }
        .sheet(isPresented: $showingSettings) {
            NavigationStack {
                SettingsView(viewModel: viewModel)
            }
        }
        .sheet(isPresented: $showingHistory) {
            NavigationStack {
                HistoryView(viewModel: viewModel)
            }
        }
    }
}

#Preview("Setup") {
    ContentView(viewModel: PreviewData.makeSetupViewModel())
}

#Preview("Active Game") {
    ContentView(viewModel: PreviewData.makeActiveGameViewModel())
}
