import Foundation

struct MasterCategory {
    let id: String
    var name: String
}

struct ThirdCategory {
    var id: String
    var name: String
    var code: String
    var masterCategoryId: String?
    var description: String?
    var isActive: Bool
}

struct Product {
    let id: String
    var name: String
    var thirdCategoryId: String
}

struct ThirdCategoryDisplay {
    let id: String
    let name: String
    let code: String
    let masterCategoryName: String?
    let productCount: Int
    let isActive: Bool
}

struct ThirdCategoryEditModel {
    var id: String?
    var name: String
    var code: String
    var masterCategoryId: String?
    var description: String?
    var isActive: Bool
}

protocol ThirdCategoriesRepo {
    func getAll() -> [ThirdCategory]
    func getById(_ id: String) -> ThirdCategory?
    func add(_ category: ThirdCategory) -> ThirdCategory
    func update(_ category: ThirdCategory) -> ThirdCategory?
    func delete(_ id: String) -> Bool
    func findByName(_ name: String) -> [ThirdCategory]
    func findByMasterCategoryId(_ masterCategoryId: String) -> [ThirdCategory]
    func getDisplayModels() -> [ThirdCategoryDisplay]
    func getEditModel(_ id: String) -> ThirdCategoryEditModel?
    func mapToDisplay(_ category: ThirdCategory) -> ThirdCategoryDisplay
    func mapToEdit(_ category: ThirdCategory) -> ThirdCategoryEditModel
    func getProductsForCategory(_ categoryId: String) -> [Product]
    func countForCategory(_ categoryId: String) -> Int
}

final class ThirdCategoriesRepoImpl: ThirdCategoriesRepo {
    private var categories: [ThirdCategory] = []
    private var masterCategories: [MasterCategory] = []
    private var products: [Product] = []

    init() {
        seedData()
    }

    private func seedData() {
        let mc1 = MasterCategory(id: "mc1", name: "Electronics")
        let mc2 = MasterCategory(id: "mc2", name: "Home & Kitchen")
        masterCategories = [mc1, mc2]

        categories = [
            ThirdCategory(id: "tc1", name: "Smartphones", code: "SP", masterCategoryId: mc1.id, description: "Mobile devices", isActive: true),
            ThirdCategory(id: "tc2", name: "Laptops", code: "LP", masterCategoryId: mc1.id, description: "Portable computers", isActive: true),
            ThirdCategory(id: "tc3", name: "Cookware", code: "CW", masterCategoryId: mc2.id, description: "Cookware sets and pans", isActive: true)
        ]

        products = [
            Product(id: "p1", name: "iPhone", thirdCategoryId: "tc1"),
            Product(id: "p2", name: "Galaxy S", thirdCategoryId: "tc1"),
            Product(id: "p3", name: "MacBook Pro", thirdCategoryId: "tc2")
        ]
    }

    func getAll() -> [ThirdCategory] {
        return categories
    }

    func getById(_ id: String) -> ThirdCategory? {
        return categories.first { $0.id == id }
    }

    func add(_ category: ThirdCategory) -> ThirdCategory {
        var newCat = category
        if newCat.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            newCat.id = UUID().uuidString
        }
        categories.append(newCat)
        return newCat
    }

    func update(_ category: ThirdCategory) -> ThirdCategory? {
        if let index = categories.firstIndex(where: { $0.id == category.id }) {
            categories[index] = category
            return category
        }
        return nil
    }

    func delete(_ id: String) -> Bool {
        if let index = categories.firstIndex(where: { $0.id == id }) {
            categories.remove(at: index)
            // Optionally remove associated products
            products.removeAll { $0.thirdCategoryId == id }
            return true
        }
        return false
    }

    func findByName(_ name: String) -> [ThirdCategory] {
        let lower = name.lowercased()
        return categories.filter { $0.name.lowercased().contains(lower) }
    }

    func findByMasterCategoryId(_ masterCategoryId: String) -> [ThirdCategory] {
        return categories.filter { $0.masterCategoryId == masterCategoryId }
    }

    func getDisplayModels() -> [ThirdCategoryDisplay] {
        return categories.map { mapToDisplay($0) }
    }

    func getEditModel(_ id: String) -> ThirdCategoryEditModel? {
        guard let category = getById(id) else { return nil }
        return mapToEdit(category)
    }

    func mapToDisplay(_ category: ThirdCategory) -> ThirdCategoryDisplay {
        let masterName = masterCategories.first { $0.id == category.masterCategoryId }?.name
        let count = products.filter { $0.thirdCategoryId == category.id }.count
        return ThirdCategoryDisplay(id: category.id, name: category.name, code: category.code, masterCategoryName: masterName, productCount: count, isActive: category.isActive)
    }

    func mapToEdit(_ category: ThirdCategory) -> ThirdCategoryEditModel {
        return ThirdCategoryEditModel(id: category.id, name: category.name, code: category.code, masterCategoryId: category.masterCategoryId, description: category.description, isActive: category.isActive)
    }

    func getProductsForCategory(_ categoryId: String) -> [Product] {
        return products.filter { $0.thirdCategoryId == categoryId }
    }

    func countForCategory(_ categoryId: String) -> Int {
        return products.filter { $0.thirdCategoryId == categoryId }.count
    }

}