import Foundation

struct TokenEntry: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var count: Int
    var statLine: String?

    init(id: UUID = UUID(), name: String, count: Int = 1, statLine: String? = nil) {
        self.id = id
        self.name = name
        self.count = count
        self.statLine = statLine
    }
}
