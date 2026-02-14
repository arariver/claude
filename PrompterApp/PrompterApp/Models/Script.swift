import Foundation

struct Script: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var content: String
    var targetMinutes: Int = 5
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
}
