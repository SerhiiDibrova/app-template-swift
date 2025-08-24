import Foundation

public struct ThirdCategory: Identifiable, Equatable {
    public let id: String
    public var name: String
    public var parentId: String?

    public init(id: String, name: String, parentId: String? = nil) {
        self.id = id
        self.name = name
        self.parentId = parentId
    }
}

public protocol ThirdCategoriesRepoProtocol {
    func fetchAllThirdCategories() -> [ThirdCategory]
    func create(_ category: ThirdCategory) -> ThirdCategory
    func update(_ category: ThirdCategory) -> ThirdCategory?
    func delete(id: String) -> Bool
}

public final class InMemoryThirdCategoriesRepo: ThirdCategoriesRepoProtocol {
    private var categories: [ThirdCategory] = []

    public init(seed: [ThirdCategory]? = nil) {
        if let initial = seed {
            self.categories = initial
        } else {
            self.categories = [
                ThirdCategory(id: "1", name: "Electronics", parentId: nil),
                ThirdCategory(id: "2", name: "Computers", parentId: "1"),
                ThirdCategory(id: "3", name: "Laptops", parentId: "2"),
                ThirdCategory(id: "4", name: "Smartphones", parentId: "1"),
                ThirdCategory(id: "5", name: "Home Appliances", parentId: nil),
                ThirdCategory(id: "6", name: "Kitchen", parentId: "5")
            ]
        }
    }

    public func fetchAllThirdCategories() -> [ThirdCategory] {
        return categories
    }

    public func create(_ category: ThirdCategory) -> ThirdCategory {
        let conflict = categories.contains { $0.id == category.id } || category.id.isEmpty
        let idToUse = conflict ? UUID().uuidString : category.id
        let newCat = ThirdCategory(id: idToUse, name: category.name, parentId: category.parentId)
        categories.append(newCat)
        return newCat
    }

    public func update(_ category: ThirdCategory) -> ThirdCategory? {
        if let index = categories.firstIndex(where: { $0.id == category.id }) {
            categories[index] = category
            return category
        }
        return nil
    }

    public func delete(id: String) -> Bool {
        if let index = categories.firstIndex(where: { $0.id == id }) {
            categories.remove(at: index)
            return true
        }
        return false
    }
}