package ios
import Foundation

struct Product: Codable {
    let id: String?
    let name: String
    let description: String?
    let price: Double

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case price
    }

    init(id: String? = nil, name: String, description: String? = nil, price: Double) {
        self.id = id
        self.name = name
        self.description = description
        self.price = price
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let id = try container.decodeIfPresent(String.self, forKey: .id)
        let name = try container.decode(String.self, forKey: .name)
        let description = try container.decodeIfPresent(String.self, forKey: .description)
        let price = try container.decode(Double.self, forKey: .price)
        self.id = id
        self.name = name
        self.description = description
        self.price = price
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(price, forKey: .price)
        try container.encodeIfPresent(id, forKey: .id)
        try container.encodeIfPresent(description, forKey: .description)
    }
}

protocol ApiClient {
    func perform(request: URLRequest, completion: @escaping (Result<(Data, URLResponse), Error>) -> Void)
}

struct ErrorResponse: Codable {
    let message: String?
    let errors: [String: [String]]?
}

struct AppError: LocalizedError {
    let message: String
    var errorDescription: String? { return message }
}

protocol ProductRepository {
    func addProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void)
}

class ProductRepositoryImpl: ProductRepository {
    private let apiClient: ApiClient
    private let baseURL: URL

    init(apiClient: ApiClient, baseURL: URL) {
        self.apiClient = apiClient
        self.baseURL = baseURL
    }

    func addProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void) {
        let url = baseURL.appendingPathComponent("api").appendingPathComponent("products")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            let encoder = JSONEncoder()
            request.httpBody = try encoder.encode(product)
        } catch {
            completion(.failure(AppError(message: NSLocalizedString("error.encoding_failed", comment: "Failed to encode product data."))))
            return
        }

        apiClient.perform(request: request) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure(let error):
                let mapped = self.mapError(error)
                completion(.failure(mapped))
            case .success(let (data, response)):
                guard let httpResponse = response as? HTTPURLResponse else {
                    completion(.failure(AppError(message: NSLocalizedString("error.invalid_server_response", comment: "Invalid server response."))))
                    return
                }

                switch httpResponse.statusCode {
                case 200...299:
                    do {
                        let decoder = JSONDecoder()
                        let createdProduct = try decoder.decode(Product.self, from: data)
                        completion(.success(createdProduct))
                    } catch {
                        completion(.failure(AppError(message: NSLocalizedString("error.decoding_failed", comment: "Failed to decode server response."))))
                    }
                default:
                    do {
                        let decoder = JSONDecoder()
                        let errorResponse = try decoder.decode(ErrorResponse.self, from: data)
                        if let message = errorResponse.message {
                            completion(.failure(AppError(message: message)))
                        } else if let errors = errorResponse.errors,
                                  let first = errors.values.flatMap({ $0 }).first {
                            completion(.failure(AppError(message: first)))
                        } else {
                            let generic = String(format: NSLocalizedString("error.server_error_with_status", comment: "Server returned an error (%d)."), httpResponse.statusCode)
                            completion(.failure(AppError(message: generic)))
                        }
                    } catch {
                        let generic = String(format: NSLocalizedString("error.server_error_with_status", comment: "Server returned an error (%d)."), httpResponse.statusCode)
                        completion(.failure(AppError(message: generic)))
                    }
                }
            }
        }
    }

    private func mapError(_ error: Error) -> AppError {
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet:
                return AppError(message: NSLocalizedString("error.no_internet", comment: "No internet connection. Please check your network and try again."))
            case .timedOut:
                return AppError(message: NSLocalizedString("error.timed_out", comment: "The request timed out. Please try again."))
            case .cannotFindHost, .cannotConnectToHost:
                return AppError(message: NSLocalizedString("error.server_unreachable", comment: "Cannot reach server. Please try again later."))
            case .networkConnectionLost:
                return AppError(message: NSLocalizedString("error.network_connection_lost", comment: "Network connection was lost. Please try again."))
            case .unsupportedURL:
                return AppError(message: NSLocalizedString("error.invalid_url", comment: "Invalid URL."))
            default:
                return AppError(message: error.localizedDescription)
            }
        }
        return AppError(message: error.localizedDescription)
    }
}