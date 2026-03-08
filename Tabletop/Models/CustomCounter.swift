import Foundation

struct CustomCounter: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var value: Int

    init(id: UUID = UUID(), name: String, value: Int = 0) {
        self.id = id
        self.name = name
        self.value = value
    }
}
