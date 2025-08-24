import Foundation

public struct Vendor: Decodable, Equatable {
    public let id: String
    public let name: String
}

public protocol ApiClient {
    func get<T: Decodable>(endpoint: String, completion: @escaping (Result<T, Error>) -> Void)
}

public enum APIError: Error {
    case invalidURL
    case noData
    case decodingError
    case httpError(Int)
    case noClient
}

public class URLSessionApiClient: ApiClient {
    private let baseURL: URL?

    public init(baseURL: URL? = nil) {
        self.baseURL = baseURL
    }

    public func get<T: Decodable>(endpoint: String, completion: @escaping (Result<T, Error>) -> Void) {
        let url: URL
        if let provided = URL(string: endpoint) {
            url = provided
        } else if let base = baseURL {
            url = base.appendingPathComponent(endpoint)
        } else {
            completion(.failure(APIError.invalidURL))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let err = error {
                completion(.failure(err))
                return
            }

            if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
                completion(.failure(APIError.httpError(httpResponse.statusCode)))
                return
            }

            guard let data = data else {
                completion(.failure(APIError.noData))
                return
            }

            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let decoded = try decoder.decode(T.self, from: data)
                completion(.success(decoded))
            } catch {
                completion(.failure(APIError.decodingError))
            }
        }
        task.resume()
    }
}

public protocol VendorRepository {
    func fetchVendors(completion: @escaping (Result<[Vendor], Error>) -> Void)
}

public class VendorRepositoryImpl: VendorRepository {
    private let apiClient: ApiClient?
    private let useStaticData: Bool
    private let endpoint: String
    private let staticVendors: [Vendor] = [
        Vendor(id: "1", name: "Acme Corporation"),
        Vendor(id: "2", name: "Globex Inc"),
        Vendor(id: "3", name: "Initech"),
        Vendor(id: "4", name: "Stark Industries")
    ]

    public init(apiClient: ApiClient? = nil, useStaticData: Bool = false, endpoint: String? = nil) {
        self.apiClient = apiClient
        self.useStaticData = useStaticData
        self.endpoint = endpoint ?? "https://api.example.com/vendors"
    }

    public func fetchVendors(completion: @escaping (Result<[Vendor], Error>) -> Void) {
        if useStaticData {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                completion(.success(self.staticVendors))
            }
            return
        }

        guard let client = apiClient else {
            DispatchQueue.main.async {
                completion(.failure(APIError.noClient))
            }
            return
        }

        client.get([Vendor].self, endpoint: endpoint) { result in
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }
}