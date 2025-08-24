import Foundation

public struct ThirdCategory: Decodable {
    public let id: String
    public let name: String
}

public protocol ApiClientProtocol {
    func fetch<T: Decodable>(path: String, completion: @escaping (Result<T, Error>) -> Void)
}

public enum APIError: Error {
    case noClient
    case invalidResponse
    case decoding(Error)
}

public protocol ThirdCategoryRepository {
    func fetchSubCategories(masterId: String, completion: @escaping (Result<[ThirdCategory], Error>) -> Void)
}

public final class ThirdCategoryRepositoryImpl: ThirdCategoryRepository {
    private let apiClient: ApiClientProtocol?
    private let inMemoryStore: [String: [ThirdCategory]]?

    public init(apiClient: ApiClientProtocol? = nil, inMemoryStore: [String: [ThirdCategory]]? = nil) {
        self.apiClient = apiClient
        self.inMemoryStore = inMemoryStore
    }

    public func fetchSubCategories(masterId: String, completion: @escaping (Result<[ThirdCategory], Error>) -> Void) {
        if let store = inMemoryStore, let items = store[masterId] {
            completion(.success(items))
            return
        }

        guard let client = apiClient else {
            completion(.failure(APIError.noClient))
            return
        }

        let path = "/api/masterCategories/\(masterId)/subCategories"
        client.fetch(path: path) { (result: Result<[ThirdCategory], Error>) in
            switch result {
            case .success(let subCategories):
                completion(.success(subCategories))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}