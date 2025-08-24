package swift
import Foundation

public struct MasterCategory: Identifiable, Codable {
    public let id: String
    public var name: String
    public var subcategories: [SubCategory]

    public init(id: String, name: String, subcategories: [SubCategory] = []) {
        self.id = id
        self.name = name
        self.subcategories = subcategories
    }
}

public struct SubCategory: Identifiable, Codable {
    public let id: String
    public var name: String
    public var parentId: String

    public init(id: String, name: String, parentId: String) {
        self.id = id
        self.name = name
        self.parentId = parentId
    }
}

public struct MasterCategoryUIModel: Identifiable, Codable {
    public let id: String
    public var title: String
    public var subcategories: [SubCategoryUIModel]

    public init(id: String, title: String, subcategories: [SubCategoryUIModel] = []) {
        self.id = id
        self.title = title
        self.subcategories = subcategories
    }
}

public struct SubCategoryUIModel: Identifiable, Codable {
    public let id: String
    public var title: String

    public init(id: String, title: String) {
        self.id = id
        self.title = title
    }
}

public protocol FillEntityMapper {
    associatedtype Domain
    associatedtype UI

    func map(_ domain: Domain) -> UI
    func mapBack(_ ui: UI) -> Domain
}

public protocol MasterCategoriesRepoProtocol {
    func fetchAllCategories() -> [MasterCategory]

    func fetchCategory(byId id: String) -> MasterCategory?
    func createCategory(_ category: MasterCategory) -> MasterCategory
    func updateCategory(_ category: MasterCategory) -> MasterCategory
    func deleteCategory(byId id: String) -> Bool

    func addSubcategory(_ sub: SubCategory, toParentId parentId: String) -> SubCategory?
    func updateSubcategory(_ sub: SubCategory, inParentId parentId: String) -> SubCategory?
    func deleteSubcategory(subId: String, fromParentId parentId: String) -> Bool

    func totalMasterCategoriesCount() -> Int
    func totalSubcategoriesCount() -> Int

    func mapAllCategories<Mapper: FillEntityMapper>(with mapper: Mapper) -> [MasterCategoryUIModel] where Mapper.Domain == MasterCategory, Mapper.UI == MasterCategoryUIModel

    func mapAllSubcategories<Mapper: FillEntityMapper>(with mapper: Mapper) -> [SubCategoryUIModel] where Mapper.Domain == SubCategory, Mapper.UI == SubCategoryUIModel
}

public final class InMemoryMasterCategoriesRepo: MasterCategoriesRepoProtocol {
    private var categories: [MasterCategory] = []
    private let queue = DispatchQueue(label: "com.example.InMemoryMasterCategoriesRepo")

    public init(initialCategories: [MasterCategory] = []) {
        self.categories = initialCategories
    }

    public func fetchAllCategories() -> [MasterCategory] {
        return queue.sync {
            categories
        }
    }

    public func fetchCategory(byId id: String) -> MasterCategory? {
        return queue.sync {
            categories.first { $0.id == id }
        }
    }

    public func createCategory(_ category: MasterCategory) -> MasterCategory {
        return queue.sync {
            var newCat = category
            if let idx = categories.firstIndex(where: { $0.id == newCat.id }) {
                categories[idx] = newCat
            } else {
                categories.append(newCat)
            }
            return newCat
        }
    }

    public func updateCategory(_ category: MasterCategory) -> MasterCategory {
        return queue.sync {
            if let idx = categories.firstIndex(where: { $0.id == category.id }) {
                categories[idx] = category
            } else {
                categories.append(category)
            }
            return category
        }
    }

    public func deleteCategory(byId id: String) -> Bool {
        return queue.sync {
            if let idx = categories.firstIndex(where: { $0.id == id }) {
                categories.remove(at: idx)
                return true
            }
            return false
        }
    }

    public func addSubcategory(_ sub: SubCategory, toParentId parentId: String) -> SubCategory? {
        return queue.sync {
            guard let pIndex = categories.firstIndex(where: { $0.id == parentId }) else {
                return nil
            }
            var category = categories[pIndex]
            var newSub = sub
            newSub.parentId = parentId
            category.subcategories.append(newSub)
            categories[pIndex] = category
            return newSub
        }
    }

    public func updateSubcategory(_ sub: SubCategory, inParentId parentId: String) -> SubCategory? {
        return queue.sync {
            guard let pIndex = categories.firstIndex(where: { $0.id == parentId }) else {
                return nil
            }
            var category = categories[pIndex]
            if let sIndex = category.subcategories.firstIndex(where: { $0.id == sub.id }) {
                var updatedSub = sub
                updatedSub.parentId = parentId
                category.subcategories[sIndex] = updatedSub
                categories[pIndex] = category
                return updatedSub
            }
            return nil
        }
    }

    public func deleteSubcategory(subId: String, fromParentId parentId: String) -> Bool {
        return queue.sync {
            guard let pIndex = categories.firstIndex(where: { $0.id == parentId }) else {
                return false
            }
            var category = categories[pIndex]
            if let sIndex = category.subcategories.firstIndex(where: { $0.id == subId }) {
                category.subcategories.remove(at: sIndex)
                categories[pIndex] = category
                return true
            }
            return false
        }
    }

    public func totalMasterCategoriesCount() -> Int {
        return queue.sync {
            categories.count
        }
    }

    public func totalSubcategoriesCount() -> Int {
        return queue.sync {
            categories.reduce(0) { $0 + $1.subcategories.count }
        }
    }

    public func mapAllCategories<Mapper: FillEntityMapper>(with mapper: Mapper) -> [MasterCategoryUIModel] where Mapper.Domain == MasterCategory, Mapper.UI == MasterCategoryUIModel {
        return queue.sync {
            categories.map { mapper.map($0) }
        }
    }

    public func mapAllSubcategories<Mapper: FillEntityMapper>(with mapper: Mapper) -> [SubCategoryUIModel] where Mapper.Domain == SubCategory, Mapper.UI == SubCategoryUIModel {
        return queue.sync {
            categories.flatMap { $0.subcategories }.map { mapper.map($0) }
        }
    }
}