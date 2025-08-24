import Foundation

public struct MainCategory: Identifiable, Equatable, Codable {
    public let id: String
    public var code: String
    public var name: String

    public init(id: String = UUID().uuidString, code: String, name: String) {
        self.id = id
        self.code = code
        self.name = name
    }
}

public enum MainCategoriesRepoError: LocalizedError {
    case networkError
    case databaseError
    case notFound
    case invalidData
    case codeNotUnique
    case underlying(Error)

    public var errorDescription: String? {
        switch self {
        case .networkError:
            return NSLocalizedString("Network error occurred. Please try again.", comment: "")
        case .databaseError:
            return NSLocalizedString("A database error occurred.", comment: "")
        case .notFound:
            return NSLocalizedString("Main category not found.", comment: "")
        case .invalidData:
            return NSLocalizedString("Invalid data provided.", comment: "")
        case .codeNotUnique:
            return NSLocalizedString("Code must be unique.", comment: "")
        case .underlying(let error):
            return error.localizedDescription
        }
    }
}

public protocol MainCategoriesRepo {
    func fetchAll(completion: @escaping (Result<[MainCategory], MainCategoriesRepoError>) -> Void)
    func add(category: MainCategory, completion: @escaping (Result<MainCategory, MainCategoriesRepoError>) -> Void)
    func update(category: MainCategory, completion: @escaping (Result<Void, MainCategoriesRepoError>) -> Void)
    func delete(byId id: String, completion: @escaping (Result<Void, MainCategoriesRepoError>) -> Void)
    func isCodeUnique(code: String, excludingId: String?, completion: @escaping (Result<Bool, MainCategoriesRepoError>) -> Void)

    func fetchAll() async throws -> [MainCategory]
    func add(category: MainCategory) async throws -> MainCategory
    func update(category: MainCategory) async throws
    func delete(byId id: String) async throws
    func isCodeUnique(code: String, excludingId: String?) async throws -> Bool
}

public extension MainCategoriesRepo {
    func fetchAll() async throws -> [MainCategory] {
        try await withCheckedThrowingContinuation { continuation in
            fetchAll { result in
                switch result {
                case .success(let items):
                    continuation.resume(returning: items)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func add(category: MainCategory) async throws -> MainCategory {
        try await withCheckedThrowingContinuation { continuation in
            add(category: category) { result in
                switch result {
                case .success(let cat):
                    continuation.resume(returning: cat)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func update(category: MainCategory) async throws {
        try await withCheckedThrowingContinuation { continuation in
            update(category: category) { result in
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func delete(byId id: String) async throws {
        try await withCheckedThrowingContinuation { continuation in
            delete(byId: id) { result in
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func isCodeUnique(code: String, excludingId: String?) async throws -> Bool {
        try await withCheckedThrowingContinuation { continuation in
            isCodeUnique(code: code, excludingId: excludingId) { result in
                switch result {
                case .success(let value):
                    continuation.resume(returning: value)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}