import Foundation

struct MasterCategory {
    var id: UUID
    var code: String
    var name: String
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
}

struct FillEntity {
    static func fillMasterCategory(from data: [String: Any]) -> MasterCategory? {
        var id: UUID
        if let idString = data["id"] as? String, let uuid = UUID(uuidString: idString) {
            id = uuid
        } else {
            id = UUID()
        }
        guard let name = data["name"] as? String else { return nil }
        let code = data["code"] as? String ?? ""
        let isActive = data["isActive"] as? Bool ?? true
        let createdAt = data["createdAt"] as? Date ?? Date()
        let updatedAt = Date()
        return MasterCategory(id: id, code: code, name: name, isActive: isActive, createdAt: createdAt, updatedAt: updatedAt)
    }
}

protocol MasterCategoriesRepo {
    func all() -> [MasterCategory]
    func get(byId id: UUID) -> MasterCategory?
    func create(from data: [String: Any]) -> MasterCategory?
    func update(id: UUID, with data: [String: Any]) -> MasterCategory?
    func delete(id: UUID) -> Bool
    func count() -> Int
    func search(byName name: String) -> [MasterCategory]
    func listActive() -> [MasterCategory]
}

final class MasterCategoriesRepoImpl: MasterCategoriesRepo {
    private var categories: [MasterCategory] = []
    private let queue = DispatchQueue(label: "com.example.MasterCategoriesRepoImpl.queue", attributes: .concurrent)

    init() {
        let now = Date()
        let thirtyDaysAgo = now.addingTimeInterval(-TimeInterval(30 * 24 * 60 * 60))
        let twentyDaysAgo = now.addingTimeInterval(-TimeInterval(20 * 24 * 60 * 60))
        let tenDaysAgo = now.addingTimeInterval(-TimeInterval(10 * 24 * 60 * 60))

        let id1 = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
        let id2 = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
        let id3 = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!

        categories = [
            MasterCategory(id: id1, code: "CAT001", name: "Electronics", isActive: true, createdAt: thirtyDaysAgo, updatedAt: now),
            MasterCategory(id: id2, code: "CAT002", name: "Books", isActive: true, createdAt: twentyDaysAgo, updatedAt: now),
            MasterCategory(id: id3, code: "CAT003", name: "Clothing", isActive: false, createdAt: tenDaysAgo, updatedAt: now)
        ]
    }

    func all() -> [MasterCategory] {
        queue.sync {
            categories
        }
    }

    func get(byId id: UUID) -> MasterCategory? {
        queue.sync {
            categories.first { $0.id == id }
        }
    }

    func create(from data: [String: Any]) -> MasterCategory? {
        queue.sync(flags: .barrier) {
            guard var newCat = FillEntity.fillMasterCategory(from: data) else { return nil }
            if categories.contains(where: { $0.id == newCat.id }) {
                newCat.id = UUID()
            }
            newCat.updatedAt = Date()
            categories.append(newCat)
            return newCat
        }
    }

    func update(id: UUID, with data: [String: Any]) -> MasterCategory? {
        queue.sync(flags: .barrier) {
            guard let idx = categories.firstIndex(where: { $0.id == id }) else { return nil }
            var existing = categories[idx]
            if let mappedName = data["name"] as? String { existing.name = mappedName }
            if let mappedCode = data["code"] as? String { existing.code = mappedCode }
            if let mappedActive = data["isActive"] as? Bool { existing.isActive = mappedActive }
            existing.updatedAt = Date()
            categories[idx] = existing
            return existing
        }
    }

    func delete(id: UUID) -> Bool {
        queue.sync(flags: .barrier) {
            if let idx = categories.firstIndex(where: { $0.id == id }) {
                categories.remove(at: idx)
                return true
            }
            return false
        }
    }

    func count() -> Int {
        queue.sync {
            categories.count
        }
    }

    func search(byName name: String) -> [MasterCategory] {
        queue.sync {
            if name.isEmpty {
                return categories
            }
            return categories.filter { $0.name.localizedCaseInsensitiveContains(name) }
        }
    }

    func listActive() -> [MasterCategory] {
        queue.sync {
            categories.filter { $0.isActive }
        }
    }
}