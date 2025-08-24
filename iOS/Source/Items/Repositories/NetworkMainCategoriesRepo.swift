package com.example.app
import Foundation

protocol MainCategoriesRepository {
    func fetchAll() async throws -> [MainCategory]
    func fetchById(_ id: String) async throws -> MainCategory?
    func create(_ category: MainCategory) async throws -> MainCategory
    func update(_ category: MainCategory) async throws -> MainCategory
    func delete(byId id: String) async throws
    func existsCode(_ code: String) async throws -> Bool
}

struct MainCategory: Identifiable {
    let id: String?
    let code: String
    let name: String
    let description: String?
}

private struct MainCategoryDTO: Codable {
    var id: String?
    var code: String
    var name: String
    var description: String?
}

private struct MainCategoryCreationPayload: Codable {
    var code: String
    var name: String
    var description: String?
}

private struct MainCategoryUpdatePayload: Codable {
    var id: String
    var code: String
    var name: String
    var description: String?
}

private struct Mapper {
    func toDomain(_ dto: MainCategoryDTO) -> MainCategory {
        return MainCategory(id: dto.id, code: dto.code, name: dto.name, description: dto.description)
    }
    
    func toDTO(_ domain: MainCategory) -> MainCategoryDTO {
        return MainCategoryDTO(id: domain.id, code: domain.code, name: domain.name, description: domain.description)
    }
    
    func toCreationPayload(_ domain: MainCategory) -> MainCategoryCreationPayload {
        return MainCategoryCreationPayload(code: domain.code, name: domain.name, description: domain.description)
    }
    
    func toUpdatePayload(_ domain: MainCategory) -> MainCategoryUpdatePayload? {
        guard let id = domain.id else { return nil }
        return MainCategoryUpdatePayload(id: id, code: domain.code, name: domain.name, description: domain.description)
    }
}

enum NetworkError: LocalizedError {
    case httpError(statusCode: Int, message: String)
    case decodingError
    case invalidURL
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .httpError(let code, let message):
            return "Server error \(code): \(message)"
        case .decodingError:
            return "Failed to decode server response."
        case .invalidURL:
            return "Invalid URL."
        case .unknown:
            return "Unknown network error."
        }
    }
    
    var isNotFound: Bool {
        switch self {
        case .httpError(let code, _):
            return code == 404
        default:
            return false
        }
    }
}

public final class NetworkMainCategoriesRepo: MainCategoriesRepository {
    private let baseURL: URL
    private let session: URLSession
    private let mapper = Mapper()
    
    public init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }
    
    public func fetchAll() async throws -> [MainCategory] {
        try Task.checkCancellation()
        let dtoList: [MainCategoryDTO] = try await performRequest(path: "mainCategories", method: "GET", body: nil)
        return dtoList.map { mapper.toDomain($0) }
    }
    
    public func fetchById(_ id: String) async throws -> MainCategory? {
        try Task.checkCancellation()
        let path = "mainCategories/\(id)"
        do {
            let dto: MainCategoryDTO = try await performRequest(path: path, method: "GET", body: nil)
            return mapper.toDomain(dto)
        } catch let error as NetworkError {
            if error.isNotFound {
                return nil
            } else {
                throw error
            }
        }
    }
    
    public func create(_ category: MainCategory) async throws -> MainCategory {
        try Task.checkCancellation()
        let payload = mapper.toCreationPayload(category)
        let data = try JSONEncoder().encode(payload)
        let createdDTO: MainCategoryDTO = try await performRequest(path: "mainCategories", method: "POST", body: data)
        return mapper.toDomain(createdDTO)
    }
    
    public func update(_ category: MainCategory) async throws -> MainCategory {
        try Task.checkCancellation()
        guard let id = category.id else {
            throw NSError(domain: "NetworkMainCategoriesRepo", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid category ID for update."])
        }
        guard let updatePayload = mapper.toUpdatePayload(category) else {
            throw NSError(domain: "NetworkMainCategoriesRepo", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid update payload."])
        }
        let path = "mainCategories/\(id)"
        let data = try JSONEncoder().encode(updatePayload)
        let updatedDTO: MainCategoryDTO = try await performRequest(path: path, method: "PUT", body: data)
        return mapper.toDomain(updatedDTO)
    }
    
    public func delete(byId id: String) async throws {
        try Task.checkCancellation()
        let path = "mainCategories/\(id)"
        try await performVoidRequest(path: path, method: "DELETE")
    }
    
    public func existsCode(_ code: String) async throws -> Bool {
        try Task.checkCancellation()
        let all = try await fetchAll()
        return all.contains { $0.code.compare(code, options: .caseInsensitive) == .orderedSame }
    }
    
    // MARK: - Networking
    
    private func performRequest<T: Decodable>(path: String, method: String, body: Data?) async throws -> T {
        let url = baseURL.appendingPathComponent(path)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body = body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = body
        }
        
        let (data, response) = try await session.data(for: request)
        guard let httpResp = response as? HTTPURLResponse else {
            throw NetworkError.unknown
        }
        guard (200...299).contains(httpResp.statusCode) else {
            throw NetworkError.httpError(statusCode: httpResp.statusCode, message: HTTPURLResponse.localizedString(forStatusCode: httpResp.statusCode))
        }
        do {
            let decoded = try JSONDecoder().decode(T.self, from: data)
            return decoded
        } catch {
            throw NetworkError.decodingError
        }
    }
    
    private func performVoidRequest(path: String, method: String) async throws {
        let url = baseURL.appendingPathComponent(path)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await session.data(for: request)
        guard let httpResp = response as? HTTPURLResponse else {
            throw NetworkError.unknown
        }
        guard (200...299).contains(httpResp.statusCode) else {
            throw NetworkError.httpError(statusCode: httpResp.statusCode, message: HTTPURLResponse.localizedString(forStatusCode: httpResp.statusCode))
        }
        _ = data
    }
}