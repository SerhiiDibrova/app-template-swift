import Foundation

public struct ThirdCategory: Codable {
    public let id: String
    public let name: String
}

public protocol ThirdCategoryRepository {
    func fetchSubcategories(for masterId: String, completion: @escaping (Result<[ThirdCategory], Error>) -> Void)
}

public final class NetworkThirdCategoryRepository: ThirdCategoryRepository {
    private let baseURL: URL
    private let session: URLSession

    public init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    public func fetchSubcategories(for masterId: String, completion: @escaping (Result<[ThirdCategory], Error>) -> Void) {
        let url = baseURL
            .appendingPathComponent("masters")
            .appendingPathComponent(masterId)
            .appendingPathComponent("subcategories")

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let task = session.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse, 200...299 ~= httpResponse.statusCode else {
                completion(.failure(URLError(.badServerResponse)))
                return
            }

            guard let data = data else {
                completion(.failure(URLError(.zeroByteResource)))
                return
            }

            do {
                let decoder = JSONDecoder()
                let categories = try decoder.decode([ThirdCategory].self, from: data)
                completion(.success(categories))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }
}