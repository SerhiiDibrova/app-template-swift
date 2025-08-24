package MasterCategoriesRepo
import Foundation

protocol RepositoryProtocol {
    init(dataContext: DataContext?)
    func healthCheck() -> Bool
}

protocol MasterCategoriesRepo: RepositoryProtocol {
    func fetchAllCategories() -> [MainCategory]
    func getCategoryById(_ id: String) -> MainCategory?
    func saveCategory(_ category: MainCategory) -> MainCategory
    func deleteCategory(byId id: String) -> Bool
    func countCategories() -> Int
    func totalUniqueProductReferences() -> Int
}

class DataContext {
    var categories: [String: MainCategory]
    var products: [String: Product]
    
    init(categories: [String: MainCategory] = [:], products: [String: Product] = [:]) {
        self.categories = categories
        self.products = products
    }
    
    static func createSeed() -> DataContext {
        var electronics = MainCategory(id: "electronics", name: "Electronics", description: "Electronic devices", relatedProductIds: [])
        var books = MainCategory(id: "books", name: "Books", description: "Printed and digital books", relatedProductIds: [])
        var clothing = MainCategory(id: "clothing", name: "Clothing", description: "Apparel and garments", relatedProductIds: [])
        
        let p1 = Product(id: UUID().uuidString, name: "Smartphone", categoryIds: [electronics.id])
        let p2 = Product(id: UUID().uuidString, name: "Laptop", categoryIds: [electronics.id])
        let p3 = Product(id: UUID().uuidString, name: "Novel", categoryIds: [books.id])
        let p4 = Product(id: UUID().uuidString, name: "T-Shirt", categoryIds: [clothing.id])
        
        electronics.relatedProductIds = [p1.id, p2.id]
        books.relatedProductIds = [p3.id]
        clothing.relatedProductIds = [p4.id]
        
        let categoryDict: [String: MainCategory] = [
            electronics.id: electronics,
            books.id: books,
            clothing.id: clothing
        ]
        let productDict: [String: Product] = [
            p1.id: p1,
            p2.id: p2,
            p3.id: p3,
            p4.id: p4
        ]
        
        return DataContext(categories: categoryDict, products: productDict)
    }
}

struct Product {
    let id: String
    let name: String
    var categoryIds: [String]
}

struct MainCategory {
    var id: String
    var name: String
    var description: String?
    var relatedProductIds: [String]
}

final class InMemoryMasterCategoriesRepo: MasterCategoriesRepo {
    private var dataContext: DataContext
    
    init(dataContext: DataContext?) {
        if let ctx = dataContext {
            self.dataContext = ctx
        } else {
            self.dataContext = DataContext.createSeed()
        }
    }
    
    func healthCheck() -> Bool {
        // Validate basic data context integrity
        // Ensure all related products exist
        for category in dataContext.categories.values {
            for pid in category.relatedProductIds {
                if dataContext.products[pid] == nil {
                    return false
                }
            }
        }
        // If there are any categories, ensure the dictionary is accessible
        _ = dataContext.categories
        return true
    }
    
    func fetchAllCategories() -> [MainCategory] {
        return dataContext.categories.values.sorted { a, b in
            if a.name == b.name {
                return a.id < b.id
            }
            return a.name < b.name
        }
    }
    
    func getCategoryById(_ id: String) -> MainCategory? {
        return dataContext.categories[id]
    }
    
    func saveCategory(_ category: MainCategory) -> MainCategory {
        var cat = category
        if cat.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            cat.id = UUID().uuidString
        }
        dataContext.categories[cat.id] = cat
        return cat
    }
    
    func deleteCategory(byId id: String) -> Bool {
        guard let _ = dataContext.categories[id] else { return false }
        // Validate that no products reference this category
        for product in dataContext.products.values {
            if product.categoryIds.contains(id) {
                return false
            }
        }
        // Safe take a snapshot and update
        var updatedCategories = dataContext.categories
        updatedCategories.removeValue(forKey: id)
        // Clean up relatedProductIds in other categories
        for (key, var cat) in updatedCategories {
            if let idx = cat.relatedProductIds.firstIndex(of: id) {
                cat.relatedProductIds.remove(at: idx)
                updatedCategories[key] = cat
            }
        }
        dataContext.categories = updatedCategories
        return true
    }
    
    func countCategories() -> Int {
        return dataContext.categories.count
    }
    
    func totalUniqueProductReferences() -> Int {
        var uniqueProductIds = Set<String>()
        for category in dataContext.categories.values {
            for pid in category.relatedProductIds {
                uniqueProductIds.insert(pid)
            }
        }
        return uniqueProductIds.count
    }
}

final class RepositoriesBundle {
    static let shared = RepositoriesBundle()
    private init() {}
    private(set) var masterCategoriesRepo: MasterCategoriesRepo?
    
    func register(_ repo: MasterCategoriesRepo) {
        self.masterCategoriesRepo = repo
    }
}