import Foundation

struct MasterCategory {
    var id: Int?
    var name: String
}

protocol MasterCategoriesRepo {
    func getAll() -> [MasterCategory]
    func getById(_ id: Int) -> MasterCategory?
    func add(_ category: MasterCategory) -> MasterCategory
    func update(_ category: MasterCategory) -> Bool
    func delete(_ id: Int) -> Bool
}

struct MasterCategoryUI {
    var id: Int
    var name: String
}

struct FillEntityMasterCategory {
    static func toUI(_ domain: MasterCategory) -> MasterCategoryUI {
        return MasterCategoryUI(id: domain.id ?? 0, name: domain.name)
    }
    static func toDomain(_ ui: MasterCategoryUI) -> MasterCategory {
        return MasterCategory(id: ui.id, name: ui.name)
    }
}

final class InMemoryMasterCategoriesRepo: MasterCategoriesRepo {
    private var storage: [MasterCategory] = []
    private var nextId: Int = 1

    init() {
        let electronics = MasterCategory(id: nextId, name: "Electronics")
        storage.append(electronics)
        nextId += 1

        let homeKitchen = MasterCategory(id: nextId, name: "Home & Kitchen")
        storage.append(homeKitchen)
        nextId += 1
    }

    func getAll() -> [MasterCategory] {
        return storage
    }

    func getById(_ id: Int) -> MasterCategory? {
        return storage.first { category in
            if let cid = category.id {
                return cid == id
            }
            return false
        }
    }

    func add(_ category: MasterCategory) -> MasterCategory {
        let newCategory = MasterCategory(id: nextId, name: category.name)
        storage.append(newCategory)
        nextId += 1
        return newCategory
    }

    func update(_ category: MasterCategory) -> Bool {
        guard let id = category.id else { return false }
        if let index = storage.firstIndex(where: { categoryItem in
            if let cid = categoryItem.id {
                return cid == id
            }
            return false
        }) {
            storage[index] = category
            return true
        }
        return false
    }

    func delete(_ id: Int) -> Bool {
        if let index = storage.firstIndex(where: { categoryItem in
            if let cid = categoryItem.id {
                return cid == id
            }
            return false
        }) {
            storage.remove(at: index)
            return true
        }
        return false
    }
}