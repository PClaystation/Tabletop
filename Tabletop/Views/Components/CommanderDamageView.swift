import SwiftUI

struct CommanderDamageSource: Identifiable {
    let id: UUID
    let name: String
    let theme: PlayerTheme
    let damage: Int
}

struct CommanderDamageView: View {
    let sources: [CommanderDamageSource]
    let onAdjust: (UUID, Int) -> Void

    var body: some View {
        EmptyStateView(
            systemImage: "archivebox",
            title: "Legacy Component",
            message: "Commander damage tracking is disabled in this version."
        )
    }
}

#Preview {
    CommanderDamageView(sources: [], onAdjust: { _, _ in })
        .padding()
}
