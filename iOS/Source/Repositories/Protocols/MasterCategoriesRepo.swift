import Foundation

public struct MasterCategoryDomain: Equatable {
    public let id: UUID
    public let name: String

    public init(id: UUID, name: String) {
        self.id = id
        self.name = name
    }
}

public protocol MasterCategoriesRepo {
    func getAllMasterCategories() -> [MasterCategoryDomain]
    func findMasterCategoryName(by id: UUID) -> String?
}

public extension MasterCategoriesRepo {
    func findMasterCategoryName(by id: UUID) -> String? {
        return getAllMasterCategories().first { $0.id == id }?.name
    }
}

public final class InMemoryMasterCategoriesRepo: MasterCategoriesRepo {
    private var categories: [MasterCategoryDomain] = []

    public init(initialCategories: [MasterCategoryDomain] = []) {
        self.categories = initialCategories
    }

    public func getAllMasterCategories() -> [MasterCategoryDomain] {
        return categories
    }

    public func findMasterCategoryName(by id: UUID) -> String? {
        return categories.first { $0.id == id }?.name
    }
}