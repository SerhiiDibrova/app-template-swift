package com.example.fetcher

import Foundation

public struct Product: Codable {
    public var id: Int64?
    public var name: String
    public var description: String?
    public var price: Double?
    public var category: String?

    public init(id: Int64? = nil, name: String, description: String? = nil, price: Double? = nil, category: String? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.price = price
        self.category = category
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case price
        case category
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        if let id = id { try container.encode(id, forKey: .id) }
        try container.encode(name, forKey: .name)
        try container.encodeIfPresent(description, forKey: .description)
        try container.encodeIfPresent(price, forKey: .price)
        try container.encodeIfPresent(category, forKey: .category)
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(Int64.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
        self.price = try container.decodeIfPresent(Double.self, forKey: .price)
        self.category = try container.decodeIfPresent(String.self, forKey: .category)
    }
}

public enum FetcherError: Error {
    case serverError(message: String)
    case networkError(error: Error)
    case decodingError
    case invalidResponse
    case invalidURL
    case unknown
}

extension FetcherError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .serverError(let message):
            return message
        case .networkError(let error):
            return error.localizedDescription
        case .decodingError:
            return "Failed to decode the server response."
        case .invalidResponse:
            return "Invalid response from the server."
        case .invalidURL:
            return "Invalid request URL."
        case .unknown:
            return "An unknown error occurred."
        }
    }
}

public class Fetcher {
    private let baseURL: URL
    private let session: URLSession
    private let jsonDecoder: JSONDecoder
    private let jsonEncoder: JSONEncoder
    // Simple in-memory cache for UI responsiveness
    private var cache: [Int64: Product] = [:]
    private let cacheQueue = DispatchQueue(label: "com.example.fetcher.cacheQueue", attributes: .concurrent)

    public init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
        self.jsonDecoder = JSONDecoder()
        self.jsonEncoder = JSONEncoder()
        self.jsonEncoder.keyEncodingStrategy = .convertToSnakeCase
        self.jsonDecoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    // Public helper to build endpoint URL with optional query items
    public func buildURL(path: String, queryItems: [URLQueryItem]?) -> URL {
        do {
            return try buildURLThrow(path: path, queryItems: queryItems)
        } catch {
            // Fallback to a reasonable default to avoid crashes; callers can rely on the private method for strict error handling.
            return baseURL.appendingPathComponent(path)
        }
    }

    // Private throwing helper to surface invalidURL errors
    private func buildURLThrow(path: String, queryItems: [URLQueryItem]?) throws -> URL {
        let trimmedPath = path.hasPrefix("/") ? String(path.dropFirst()) : path
        let url = baseURL.appendingPathComponent(trimmedPath)
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems = queryItems
        if let final = components?.url, final.scheme != nil, final.host != nil {
            return final
        } else {
            throw FetcherError.invalidURL
        }
    }

    public func fetchProducts(search: String?, category: String?, completion: @escaping (Result<[Product], Error>) -> Void) {
        var queryItems: [URLQueryItem] = []
        if let s = search {
            queryItems.append(URLQueryItem(name: "search", value: s))
        }
        if let c = category {
            queryItems.append(URLQueryItem(name: "category", value: c))
        }

        let url: URL
        do {
            url = try buildURLThrow(path: "products", queryItems: queryItems)
        } catch {
            DispatchQueue.main.async {
                completion(.failure(error))
            }
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let task = session.dataTask(with: request) { data, response, error in
            func complete(_ result: Result<[Product], Error>) {
                DispatchQueue.main.async {
                    completion(result)
                }
            }

            if let error = error {
                complete(.failure(FetcherError.networkError(error: error)))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                complete(.failure(FetcherError.invalidResponse))
                return
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let message = self.extractErrorMessage(from: data) ?? "Failed to fetch products."
                complete(.failure(FetcherError.serverError(message: message)))
                return
            }

            guard let data = data else {
                complete(.failure(FetcherError.decodingError))
                return
            }

            do {
                let products = try self.jsonDecoder.decode([Product].self, from: data)
                // Update cache
                self.cacheQueue.async(flags: .barrier) {
                    for p in products {
                        if let id = p.id {
                            self.cache[id] = p
                        }
                    }
                }
                complete(.success(products))
            } catch {
                complete(.failure(FetcherError.decodingError))
            }
        }
        task.resume()
    }

    public func createProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void) {
        let url = buildURL(path: "products", queryItems: nil)
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            let data = try jsonEncoder.encode(product)
            request.httpBody = data
        } catch {
            DispatchQueue.main.async {
                completion(.failure(FetcherError.decodingError))
            }
            return
        }

        let task = session.dataTask(with: request) { data, response, error in
            func complete(_ result: Result<Product, Error>) {
                DispatchQueue.main.async {
                    completion(result)
                }
            }

            if let error = error {
                complete(.failure(FetcherError.networkError(error: error)))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                complete(.failure(FetcherError.invalidResponse))
                return
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let message = self.extractErrorMessage(from: data) ?? "Failed to create product."
                complete(.failure(FetcherError.serverError(message: message)))
                return
            }

            guard let data = data else {
                complete(.failure(FetcherError.decodingError))
                return
            }

            do {
                let created = try self.jsonDecoder.decode(Product.self, from: data)
                if let id = created.id {
                    self.cacheQueue.async(flags: .barrier) {
                        self.cache[id] = created
                    }
                }
                complete(.success(created))
            } catch {
                complete(.failure(FetcherError.decodingError))
            }
        }
        task.resume()
    }

    public func updateProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void) {
        guard let id = product.id else {
            DispatchQueue.main.async {
                completion(.failure(FetcherError.invalidURL))
            }
            return
        }

        let url = buildURL(path: "products/\(id)", queryItems: nil)
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            let data = try jsonEncoder.encode(product)
            request.httpBody = data
        } catch {
            DispatchQueue.main.async {
                completion(.failure(FetcherError.decodingError))
            }
            return
        }

        let task = session.dataTask(with: request) { data, response, error in
            func complete(_ result: Result<Product, Error>) {
                DispatchQueue.main.async {
                    completion(result)
                }
            }

            if let error = error {
                complete(.failure(FetcherError.networkError(error: error)))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                complete(.failure(FetcherError.invalidResponse))
                return
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let message = self.extractErrorMessage(from: data) ?? "Failed to update product."
                complete(.failure(FetcherError.serverError(message: message)))
                return
            }

            guard let data = data else {
                complete(.failure(FetcherError.decodingError))
                return
            }

            do {
                let updated = try self.jsonDecoder.decode(Product.self, from: data)
                if let updatedId = updated.id {
                    self.cacheQueue.async(flags: .barrier) {
                        self.cache[updatedId] = updated
                    }
                }
                complete(.success(updated))
            } catch {
                complete(.failure(FetcherError.decodingError))
            }
        }
        task.resume()
    }

    public func deleteProduct(_ productId: Int64, completion: @escaping (Result<Void, Error>) -> Void) {
        let url = buildURL(path: "products/\(productId)", queryItems: nil)
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"

        let task = session.dataTask(with: request) { data, response, error in
            func complete(_ result: Result<Void, Error>) {
                DispatchQueue.main.async {
                    completion(result)
                }
            }

            if let error = error {
                complete(.failure(FetcherError.networkError(error: error)))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                complete(.failure(FetcherError.invalidResponse))
                return
            }

            // 204 No Content or 200 OK are considered successful deletions
            if (200...299).contains(httpResponse.statusCode) {
                self.cacheQueue.async(flags: .barrier) {
                    self.cache.removeValue(forKey: productId)
                }
                complete(.success(()))
            } else {
                let message = self.extractErrorMessage(from: data) ?? "Failed to delete product."
                complete(.failure(FetcherError.serverError(message: message)))
            }
        }
        task.resume()
    }

    private func extractErrorMessage(from data: Data?) -> String? {
        guard let data = data else { return nil }
        if let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
            if let message = json["message"] as? String {
                return message
            }
            if let error = json["error"] as? String {
                return error
            }
        } else if let body = String(data: data, encoding: .utf8), !body.isEmpty {
            return body
        }
        return nil
    }
}