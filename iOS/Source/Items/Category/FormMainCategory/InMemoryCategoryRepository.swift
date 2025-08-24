import Foundation
import Dispatch

public final class InMemoryCategoryRepository: CategoryRepository {
    private var store: [CategoryDomain] = []
    private let queue = DispatchQueue(label: "InMemoryCategoryRepositoryQueue")

    public init() {
        seed()
    }

    private func seed() {
        let electronicsId = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
        let householdId = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!

        let electronics = CategoryDomain(id: electronicsId, name: "Electronics", parentId: nil)
        let household = CategoryDomain(id: householdId, name: "Household", parentId: nil)

        queue.sync {
            self.store = [electronics, household]
        }
    }

    public func create(_ category: CategoryDomain) -> CategoryDomain {
        var created = category
        queue.sync {
            self.store.append(created)
        }
        return created
    }

    public func fetchAll() -> [CategoryDomain] {
        queue.sync {
            return self.store
        }
    }

    public func fetch(byId id: UUID) -> CategoryDomain? {
        queue.sync {
            return self.store.first { $0.id == id }
        }
    }

    public func update(_ category: CategoryDomain) -> CategoryDomain? {
        var updated: CategoryDomain?
        queue.sync {
            if let index = self.store.firstIndex(where: { $0.id == category.id }) {
                self.store[index] = category
                updated = category
            }
        }
        return updated
    }

    public func delete(byId id: UUID) -> Bool {
        var removed = false
        queue.sync {
            if let index = self.store.firstIndex(where: { $0.id == id }) {
                self.store.remove(at: index)
                removed = true
            }
        }
        return removed
    }
}