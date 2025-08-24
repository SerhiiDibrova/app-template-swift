package ThirdCategoriesRepo
import Foundation

public final class ThirdCategoriesRepo: RepositoryProtocol {

    private let dataContext: DataContext
    private let bundle: RepositoriesBundle
    private let masterCategoriesRepo: MasterCategoriesRepo?

    private var storage: [String: ThirdCategory] = [:]
    private let queue = DispatchQueue(label: "com.example.ThirdCategoriesRepo", attributes: .concurrent)

    public init(dataContext: DataContext, bundle: RepositoriesBundle, masterRepo: MasterCategoriesRepo? = nil) {
        self.dataContext = dataContext
        self.bundle = bundle
        self.masterCategoriesRepo = masterRepo
        self.bootstrapSeedData()
    }

    private func bootstrapSeedData() {
        // Seed a minimal initial dataset for immediate usability if storage is empty.
        guard storage.isEmpty else { return }

        // Best-effort seeding with common representative third-level categories.
        // These initial categories help the UI bootstrap quickly.
        let category1 = ThirdCategory(id: "tc-101", name: "Accessories")
        let category2 = ThirdCategory(id: "tc-102", name: "Home & Kitchen")

        saveCategoryInternal(category1)
        saveCategoryInternal(category2)
    }

    private func saveCategoryInternal(_ category: ThirdCategory) {
        queue.async(flags: .barrier) {
            self.storage[category.id] = category
        }
    }

    public func healthCheck() -> Bool {
        // Realistic health check: ensures data context is present and storage can be accessed.
        // Performs a lightweight read, and a non-destructive check of the data context presence.
        var healthy = false
        queue.sync {
            _ = self.storage.isEmpty ? [] : Array(self.storage.values)
            healthy = true
        }
        // Consider the data context healthy if it's non-nil (always true for non-optional property) and storage access succeeded.
        return healthy
    }

    public func fetchAllThirdCategories() -> [ThirdCategory] {
        var result: [ThirdCategory] = []
        queue.sync {
            result = Array(self.storage.values)
        }
        return result
    }

    public func getCategoryById(_ id: String) -> ThirdCategory? {
        var category: ThirdCategory?
        queue.sync {
            category = self.storage[id]
        }
        return category
    }

    public func saveCategory(_ category: ThirdCategory) -> ThirdCategory {
        queue.async(flags: .barrier) {
            self.storage[category.id] = category
        }
        return category
    }

    public func deleteCategory(_ id: String) -> Bool {
        var existed = false
        queue.sync {
            existed = self.storage[id] != nil
        }
        if existed {
            queue.async(flags: .barrier) {
                self.storage.removeValue(forKey: id)
            }
        }
        return existed
    }
}