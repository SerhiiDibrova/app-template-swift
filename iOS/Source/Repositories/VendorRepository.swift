import Foundation

public struct Vendor: Codable {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public protocol VendorRepository {
    func fetchVendors(completion: @escaping (Result<[Vendor], Error>) -> Void)
}

public final class InMemoryVendorRepository: VendorRepository {
    private let vendors: [Vendor] = [
        Vendor(id: "1", name: "Acme Supplies"),
        Vendor(id: "2", name: "Globex Corp"),
        Vendor(id: "3", name: "Stark Industries")
    ]

    public init() {}

    public func fetchVendors(completion: @escaping (Result<[Vendor], Error>) -> Void) {
        DispatchQueue.main.async {
            completion(.success(self.vendors))
        }
    }
}

public enum NetworkError: Error {
    case invalidResponse
    case noData
}

public final class RESTVendorRepository: VendorRepository {
    private let baseURL: URL

    public init(baseURL: URL) {
        self.baseURL = baseURL
    }

    public func fetchVendors(completion: @escaping (Result<[Vendor], Error>) -> Void) {
        let url = baseURL.appendingPathComponent("vendors")
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            let result: Result<[Vendor], Error>
            if let error = error {
                result = .failure(error)
            } else if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
                result = .failure(NetworkError.invalidResponse)
            } else if let data = data {
                do {
                    let vendors = try JSONDecoder().decode([Vendor].self, from: data)
                    result = .success(vendors)
                } catch {
                    result = .failure(error)
                }
            } else {
                result = .failure(NetworkError.noData)
            }
            DispatchQueue.main.async {
                completion(result)
            }
        }
        task.resume()
    }
}