import Foundation

public struct CategoryDomain: Equatable {
    public let id: String
    public var name: String

    public init(id: String = UUID().uuidString, name: String) {
        self.id = id
        self.name = name
    }
}

public enum CategoryRepositoryError: Error {
    case notFound
    case alreadyExists
    case invalidData
    case storageError(underlying: Error)
    case unknown
}

public protocol CategoryRepository {
    func fetchAll(completion: @escaping (Result<[CategoryDomain], CategoryRepositoryError>) -> Void)
    func create(_ category: CategoryDomain, completion: @escaping (Result<CategoryDomain, CategoryRepositoryError>) -> Void)
    func update(_ category: CategoryDomain, completion: @escaping (Result<CategoryDomain, CategoryRepositoryError>) -> Void)
    func delete(id: String, completion: @escaping (Result<Void, CategoryRepositoryError>) -> Void)
}

public final class CategoryMemoryRepository: CategoryRepository {
    private var storage: [String: CategoryDomain] = [:]
    private let queue = DispatchQueue(label: "com.yourapp.CategoryMemoryRepository", attributes: .concurrent)

    public init(initialCategories: [CategoryDomain] = []) {
        for category in initialCategories {
            storage[category.id] = category
        }
    }

    public func fetchAll(completion: @escaping (Result<[CategoryDomain], CategoryRepositoryError>) -> Void) {
        queue.async {
            let all = Array(self.storage.values).sorted { $0.id < $1.id }
            completion(.success(all))
        }
    }

    public func create(_ category: CategoryDomain, completion: @escaping (Result<CategoryDomain, CategoryRepositoryError>) -> Void) {
        queue.async(flags: .barrier) {
            guard self.storage[category.id] == nil else {
                completion(.failure(.alreadyExists))
                return
            }
            self.storage[category.id] = category
            completion(.success(category))
        }
    }

    public func update(_ category: CategoryDomain, completion: @escaping (Result<CategoryDomain, CategoryRepositoryError>) -> Void) {
        queue.async(flags: .barrier) {
            guard self.storage[category.id] != nil else {
                completion(.failure(.notFound))
                return
            }
            self.storage[category.id] = category
            completion(.success(category))
        }
    }

    public func delete(id: String, completion: @escaping (Result<Void, CategoryRepositoryError>) -> Void) {
        queue.async(flags: .barrier) {
            if self.storage.removeValue(forKey: id) == nil {
                completion(.failure(.notFound))
            } else {
                completion(.success(()))
            }
        }
    }

    // Synchronous helpers for in-memory testing
    public func fetchAllSync() -> [CategoryDomain] {
        return queue.sync {
            let all = Array(self.storage.values).sorted { $0.id < $1.id }
            return all
        }
    }

    public func createSync(_ category: CategoryDomain) -> Result<CategoryDomain, CategoryRepositoryError> {
        return queue.sync(flags: .barrier) {
            if self.storage[category.id] != nil {
                return .failure(.alreadyExists)
            }
            self.storage[category.id] = category
            return .success(category)
        }
    }

    public func updateSync(_ category: CategoryDomain) -> Result<CategoryDomain, CategoryRepositoryError> {
        return queue.sync(flags: .barrier) {
            guard self.storage[category.id] != nil else {
                return .failure(.notFound)
            }
            self.storage[category.id] = category
            return .success(category)
        }
    }

    public func deleteSync(id: String) -> Result<Void, CategoryRepositoryError> {
        return queue.sync(flags: .barrier) {
            if self.storage.removeValue(forKey: id) == nil {
                return .failure(.notFound)
            } else {
                return .success(())
            }
        }
    }
}