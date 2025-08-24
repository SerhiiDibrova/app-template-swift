import Foundation

public struct ThirdCategoryDomain: Identifiable, Equatable {
    public let id: UUID
    public var name: String
    public var masterCategoryId: UUID
    public var description: String?

    public init(id: UUID = UUID(), name: String, masterCategoryId: UUID, description: String? = nil) {
        self.id = id
        self.name = name
        self.masterCategoryId = masterCategoryId
        self.description = description
    }
}

public protocol ThirdCategoriesRepo {
    func getAllThirdCategories() -> [ThirdCategoryDomain]
    func getThirdCategory(byId id: UUID) -> ThirdCategoryDomain?
    func addThirdCategory(_ item: ThirdCategoryDomain) -> Bool
    func updateThirdCategory(_ item: ThirdCategoryDomain) -> Bool
    func deleteThirdCategory(byId id: UUID) -> Bool
    func isNameUnique(name: String, masterCategoryId: UUID) -> Bool
    func isNameUnique(name: String, masterCategoryId: UUID, excludingId excludeId: UUID) -> Bool
}

public final class InMemoryThirdCategoriesRepo: ThirdCategoriesRepo {
    private var storage: [UUID: ThirdCategoryDomain] = [:]
    private let queue = DispatchQueue(label: "InMemoryThirdCategoriesRepoQueue", attributes: .concurrent)

    public init(initialItems: [ThirdCategoryDomain] = []) {
        for item in initialItems {
            storage[item.id] = item
        }
    }

    public func getAllThirdCategories() -> [ThirdCategoryDomain] {
        return queue.sync {
            Array(storage.values)
        }
    }

    public func getThirdCategory(byId id: UUID) -> ThirdCategoryDomain? {
        return queue.sync {
            storage[id]
        }
    }

    public func addThirdCategory(_ item: ThirdCategoryDomain) -> Bool {
        return queue.sync(flags: .barrier) {
            let isUnique = !storage.values.contains {
                $0.masterCategoryId == item.masterCategoryId &&
                $0.name.compare(item.name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
            }
            if isUnique {
                storage[item.id] = item
                return true
            } else {
                return false
            }
        }
    }

    public func updateThirdCategory(_ item: ThirdCategoryDomain) -> Bool {
        return queue.sync(flags: .barrier) {
            guard storage[item.id] != nil else { return false }
            let isUnique = !storage.values.contains {
                $0.id != item.id &&
                $0.masterCategoryId == item.masterCategoryId &&
                $0.name.compare(item.name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
            }
            if isUnique {
                storage[item.id] = item
                return true
            } else {
                return false
            }
        }
    }

    public func deleteThirdCategory(byId id: UUID) -> Bool {
        return queue.sync(flags: .barrier) {
            storage.removeValue(forKey: id) != nil
        }
    }

    public func isNameUnique(name: String, masterCategoryId: UUID) -> Bool {
        return queue.sync {
            !storage.values.contains {
                $0.masterCategoryId == masterCategoryId &&
                $0.name.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
            }
        }
    }

    public func isNameUnique(name: String, masterCategoryId: UUID, excludingId excludeId: UUID) -> Bool {
        return queue.sync {
            !storage.values.contains {
                $0.id != excludeId &&
                $0.masterCategoryId == masterCategoryId &&
                $0.name.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
            }
        }
    }
}