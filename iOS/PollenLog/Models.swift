import Foundation

struct Entry: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var date: Date = Date()
    var trigger: String
    var severity: String
    var outdoorHours: String
}
