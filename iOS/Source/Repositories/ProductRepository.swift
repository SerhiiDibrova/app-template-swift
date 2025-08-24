import Foundation

public struct Product: Codable, Equatable {
    public let id: String
    public let name: String
    public let price: Double
    public let description: String?
    public let createdAt: Date?
    
    public init(id: String, name: String, price: Double, description: String? = nil, createdAt: Date? = nil) {
        self.id = id
        self.name = name
        self.price = price
        self.description = description
        self.createdAt = createdAt
    }
}

public protocol ProductRepository {
    func addProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void)
}

public enum RepositoryError: Error {
    case networkError(Error)
    case serverError(statusCode: Int, message: String?)
    case decodingError(Error)
    case unknown
    case validationError([String: String])
}

public final class InMemoryProductRepository: ProductRepository {
    private var products: [Product] = []
    
    public init() {}
    
    public func addProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void) {
        var storedProduct = product
        if storedProduct.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let newId = UUID().uuidString
            let createdAt = product.createdAt ?? Date()
            storedProduct = Product(id: newId, name: product.name, price: product.price, description: product.description, createdAt: createdAt)
        }
        var errors: [String: String] = [:]
        if storedProduct.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors["name"] = "Name is required"
        }
        if storedProduct.price < 0 {
            errors["price"] = "Price must be non-negative"
        }
        if !errors.isEmpty {
            completion(.failure(RepositoryError.validationError(errors)))
            return
        }
        products.append(storedProduct)
        completion(.success(storedProduct))
    }
}

public final class RESTProductRepository: ProductRepository {
    private let baseURL: URL
    private let session: URLSession
    
    public init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }
    
    public func addProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void) {
        let url = baseURL.appendingPathComponent("products")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        var payload: [String: Any] = [
            "name": product.name,
            "price": product.price
        ]
        if let description = product.description {
            payload["description"] = description
        }
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload, options: [])
        } catch {
            completion(.failure(error))
            return
        }
        let task = session.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(RepositoryError.networkError(error)))
                return
            }
            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(RepositoryError.unknown))
                return
            }
            if (200...299).contains(httpResponse.statusCode) {
                guard let data = data else {
                    completion(.failure(RepositoryError.unknown))
                    return
                }
                do {
                    let decoder = JSONDecoder()
                    decoder.dateDecodingStrategy = .iso8601
                    let serverProduct = try decoder.decode(ServerProduct.self, from: data)
                    let domainProduct = Product(id: serverProduct.id, name: serverProduct.name, price: serverProduct.price, description: serverProduct.description, createdAt: serverProduct.createdAt)
                    completion(.success(domainProduct))
                } catch {
                    completion(.failure(RepositoryError.decodingError(error)))
                }
            } else {
                if let data = data,
                   let serverError = try? JSONDecoder().decode(ServerErrorResponse.self, from: data) {
                    var fieldErrors: [String: String] = [:]
                    if let errors = serverError.errors {
                        for (field, messages) in errors {
                            if let first = messages.first {
                                fieldErrors[field] = first
                            }
                        }
                    } else if let message = serverError.message {
                        fieldErrors["server"] = message
                    }
                    if !fieldErrors.isEmpty {
                        completion(.failure(RepositoryError.validationError(fieldErrors)))
                    } else {
                        completion(.failure(RepositoryError.serverError(statusCode: httpResponse.statusCode, message: nil)))
                    }
                } else {
                    completion(.failure(RepositoryError.serverError(statusCode: httpResponse.statusCode, message: nil)))
                }
            }
        }
        task.resume()
    }
}

struct ServerProduct: Codable {
    let id: String
    let name: String
    let price: Double
    let description: String?
    let createdAt: Date?
}

struct ServerErrorResponse: Codable {
    let message: String?
    let errors: [String: [String]]?
}