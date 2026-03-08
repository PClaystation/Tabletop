import Foundation

struct CommanderDamageEntry: Identifiable, Codable, Hashable {
    let id: UUID
    let sourcePlayerID: UUID
    let targetPlayerID: UUID
    var damage: Int

    init(id: UUID = UUID(), sourcePlayerID: UUID, targetPlayerID: UUID, damage: Int = 0) {
        self.id = id
        self.sourcePlayerID = sourcePlayerID
        self.targetPlayerID = targetPlayerID
        self.damage = damage
    }
}
