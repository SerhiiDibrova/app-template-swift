import Foundation

public struct MasterCategory: Decodable {
    public let id: String
    public let name: String
    public let description: String?
}

public protocol ApiClient {
    func get<T: Decodable>(endpoint: String, decodeTo type: T.Type, completion: @escaping (Result<T, Error>) -> Void)
}

public final class RESTApiClient: ApiClient {
    private let baseURL: URL

    public init(baseURL: URL) {
        self.baseURL = baseURL
    }

    public func get<T: Decodable>(endpoint: String, decodeTo type: T.Type, completion: @escaping (Result<T, Error>) -> Void) {
        let trimmedEndpoint = endpoint.hasPrefix("/") ? String(endpoint.dropFirst()) : endpoint
        let url = baseURL.appendingPathComponent(trimmedEndpoint)

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(URLError(.badServerResponse)))
                return
            }

            let statusCode = httpResponse.statusCode
            guard (200...299).contains(statusCode) else {
                completion(.failure(NSError(domain: "", code: statusCode, userInfo: nil)))
                return
            }

            guard let data = data else {
                completion(.failure(URLError(.badServerResponse)))
                return
            }

            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let value = try decoder.decode(type, from: data)
                completion(.success(value))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }
}

public protocol MasterCategoryRepository {
    func fetchMasterCategories(completion: @escaping (Result<[MasterCategory], Error>) -> Void)
}

public final class MasterCategoryRepositoryImpl: MasterCategoryRepository {
    private let apiClient: ApiClient
    private let useREST: Bool

    public init(apiClient: ApiClient, useREST: Bool = true) {
        self.apiClient = apiClient
        self.useREST = useREST
    }

    public func fetchMasterCategories(completion: @escaping (Result<[MasterCategory], Error>) -> Void) {
        if useREST {
            let endpoint = "master-categories"
            apiClient.get(endpoint: endpoint, decodeTo: [MasterCategory].self) { result in
                completion(result)
            }
        } else {
            let categories = [
                MasterCategory(id: "electronics", name: "Electronics", description: "Gadgets and devices"),
                MasterCategory(id: "books", name: "Books", description: "Literature and texts"),
                MasterCategory(id: "fashion", name: "Fashion", description: "Clothing and accessories")
            ]
            completion(.success(categories))
        }
    }
}