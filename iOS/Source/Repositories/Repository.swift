import Foundation
import Combine

public enum RepositoryError: Error {
    case notFound
    case validationError(String)
    case conflict
    case unknown
    case network(Error)
    case serverError(Int)
    case unauthorized
}

public struct QueryFilter {
    public let field: String
    public let value: String

    public init(field: String, value: String) {
        self.field = field
        self.value = value
    }
}

public struct QueryParams {
    public let filters: [QueryFilter]?
    public let sortBy: String?
    public let page: Int?
    public let pageSize: Int?

    public init(filters: [QueryFilter]? = nil, sortBy: String? = nil, page: Int? = nil, pageSize: Int? = nil) {
        self.filters = filters
        self.sortBy = sortBy
        self.page = page
        self.pageSize = pageSize
    }
}

public protocol Repository {
    associatedtype Model
    associatedtype ID: Hashable

    func create(model: Model, completion: @escaping (Result<Model, RepositoryError>) -> Void)
    func read(id: ID, completion: @escaping (Result<Model, RepositoryError>) -> Void)
    func list(query: QueryParams?, completion: @escaping (Result<[Model], RepositoryError>) -> Void)
    func update(model: Model, completion: @escaping (Result<Model, RepositoryError>) -> Void)
    func delete(id: ID, completion: @escaping (Result<Void, RepositoryError>) -> Void)
}

public extension Repository {
    public func createAsync(model: Model) async throws -> Model {
        try await withCheckedThrowingContinuation { cont in
            create(model: model) { result in
                switch result {
                case .success(let m):
                    cont.resume(returning: m)
                case .failure(let error):
                    cont.resume(throwing: error)
                }
            }
        }
    }

    public func readAsync(id: ID) async throws -> Model {
        try await withCheckedThrowingContinuation { cont in
            read(id: id) { result in
                switch result {
                case .success(let m):
                    cont.resume(returning: m)
                case .failure(let error):
                    cont.resume(throwing: error)
                }
            }
        }
    }

    public func listAsync(query: QueryParams? = nil) async throws -> [Model] {
        try await withCheckedThrowingContinuation { cont in
            list(query: query) { result in
                switch result {
                case .success(let items):
                    cont.resume(returning: items)
                case .failure(let error):
                    cont.resume(throwing: error)
                }
            }
        }
    }

    public func updateAsync(model: Model) async throws -> Model {
        try await withCheckedThrowingContinuation { cont in
            update(model: model) { result in
                switch result {
                case .success(let m):
                    cont.resume(returning: m)
                case .failure(let error):
                    cont.resume(throwing: error)
                }
            }
        }
    }

    public func deleteAsync(id: ID) async throws {
        try await withCheckedThrowingContinuation { cont in
            delete(id: id) { result in
                switch result {
                case .success:
                    cont.resume()
                case .failure(let error):
                    cont.resume(throwing: error)
                }
            }
        }
    }

    public func createPublisher(model: Model) -> AnyPublisher<Model, RepositoryError> {
        Future { promise in
            self.create(model: model) { result in
                promise(result)
            }
        }
        .eraseToAnyPublisher()
    }

    public func readPublisher(id: ID) -> AnyPublisher<Model, RepositoryError> {
        Future { promise in
            self.read(id: id) { result in
                promise(result)
            }
        }
        .eraseToAnyPublisher()
    }

    public func listPublisher(query: QueryParams? = nil) -> AnyPublisher<[Model], RepositoryError> {
        Future { promise in
            self.list(query: query) { result in
                promise(result)
            }
        }
        .eraseToAnyPublisher()
    }

    public func updatePublisher(model: Model) -> AnyPublisher<Model, RepositoryError> {
        Future { promise in
            self.update(model: model) { result in
                promise(result)
            }
        }
        .eraseToAnyPublisher()
    }

    public func deletePublisher(id: ID) -> AnyPublisher<Void, RepositoryError> {
        Future { promise in
            self.delete(id: id) { result in
                promise(result)
            }
        }
        .eraseToAnyPublisher()
    }
}