package
import Foundation

struct MasterCategory: Codable {
    let id: String
    let name: String
}

protocol MasterCategoryRepository {
    func fetchAll(completion: @escaping (Result<[MasterCategory], Error>) -> Void)
}

enum MasterCategoryError: Error {
    case invalidResponse(HTTPURLResponse?)
    case network(Error)
    case decoding(Error)
}

final class RESTMasterCategoryRepository: MasterCategoryRepository {
    private let baseURL: URL
    private let session: URLSession

    init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    func fetchAll(completion: @escaping (Result<[MasterCategory], Error>) -> Void) {
        let endpoint = baseURL.appendingPathComponent("masterCategories")
        var request = URLRequest(url: endpoint)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let task = session.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(MasterCategoryError.network(error)))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(MasterCategoryError.invalidResponse(nil)))
                return
            }

            guard 200...299 ~= httpResponse.statusCode else {
                completion(.failure(MasterCategoryError.invalidResponse(httpResponse)))
                return
            }

            guard let data = data else {
                completion(.failure(MasterCategoryError.invalidResponse(httpResponse)))
                return
            }

            do {
                let decoder = JSONDecoder()
                let categories = try decoder.decode([MasterCategory].self, from: data)
                completion(.success(categories))
            } catch {
                completion(.failure(MasterCategoryError.decoding(error)))
            }
        }
        task.resume()
    }
}

final class InMemoryMasterCategoryRepository: MasterCategoryRepository {
    private let items: [MasterCategory]

    init(items: [MasterCategory]) {
        self.items = items
    }

    func fetchAll(completion: @escaping (Result<[MasterCategory], Error>) -> Void) {
        DispatchQueue.global().async {
            completion(.success(self.items))
        }
    }
}