import Foundation
import Combine

@MainActor
final class Store: ObservableObject {
    static let freeLimit = 12

    @Published var items: [Entry] = []
    @Published var isPro: Bool = false

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("pollenlog_items.json")
        load()
    }

    var canAddMore: Bool {
        isPro || items.count < Store.freeLimit
    }

    func add(_ item: Entry) {
        items.insert(item, at: 0)
        save()
    }

    func update(_ item: Entry) {
        if let idx = items.firstIndex(where: { $0.id == item.id }) {
            items[idx] = item
            save()
        }
    }

    func delete(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        save()
    }

    func delete(_ item: Entry) {
        items.removeAll { $0.id == item.id }
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([Entry].self, from: data) else {
            items = Store.seedData()
            save()
            return
        }
        items = decoded
    }

    func save() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    static func seedData() -> [Entry] {
        [
        Entry(date: Date().addingTimeInterval(-86400), trigger: "Ragweed", severity: "6", outdoorHours: "2"),
        Entry(date: Date().addingTimeInterval(-172800), trigger: "Fresh Cut Grass", severity: "4", outdoorHours: "1"),
        Entry(date: Date().addingTimeInterval(-259200), trigger: "Tree Pollen", severity: "7", outdoorHours: "3")
        ]
    }
}
