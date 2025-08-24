import Foundation

public struct LoginDto: Codable {
    public let username: String
    public let password: String

    public init(username: String, password: String) {
        self.username = username
        self.password = password
    }
}

public struct UserModel: Codable {
    public let id: String
    public let username: String
    public let email: String?

    public init(id: String, username: String, email: String? = nil) {
        self.id = id
        self.username = username
        self.email = email
    }
}

public struct UserResponse: Codable {
    public let accessToken: String
    public let user: UserModel

    public init(accessToken: String, user: UserModel) {
        self.accessToken = accessToken
        self.user = user
    }
}

public enum APIError: Error {
    case networkError(Error)
    case serverError(statusCode: Int, message: String?)
    case decodingError(Error)
    case encodingError(Error)
    case unknown
}

public protocol NetworkService {
    func performRequest(_ request: URLRequest) async throws -> Data
}

public class URLSessionNetworkService: NetworkService {
    public init() {}

    public func performRequest(_ request: URLRequest) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.unknown
        }
        let statusCode = httpResponse.statusCode
        if (200...299).contains(statusCode) {
            return data
        } else {
            var message: String? = nil
            if let d = data, let m = String(data: d, encoding: .utf8) {
                message = m
            }
            throw APIError.serverError(statusCode: statusCode, message: message)
        }
    }
}

public protocol UserRepository {
    func login(dto: LoginDto) async throws -> UserResponse
    func getUserByUsername(username: String) async throws -> UserModel
}

public final class UserRepositoryImpl: UserRepository {
    private let baseURL: URL
    private let networkService: NetworkService

    public init(baseURL: URL, networkService: NetworkService) {
        guard baseURL.scheme?.lowercased() == "https" else {
            fatalError("Base URL must use HTTPS")
        }
        self.baseURL = baseURL
        self.networkService = networkService
    }

    public convenience init(baseURL: URL) {
        self.init(baseURL: baseURL, networkService: URLSessionNetworkService())
    }

    public func login(dto: LoginDto) async throws -> UserResponse {
        let loginURL = baseURL.appendingPathComponent("auth/login")
        var request = URLRequest(url: loginURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            let body = try JSONEncoder().encode(dto)
            request.httpBody = body
        } catch {
            throw APIError.encodingError(error)
        }

        let data = try await networkService.performRequest(request)
        do {
            let decoded = try JSONDecoder().decode(UserResponse.self, from: data)
            return decoded
        } catch {
            throw APIError.decodingError(error)
        }
    }

    public func getUserByUsername(username: String) async throws -> UserModel {
        let safeUsername = username.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? username
        let userPath = "users/\(safeUsername)"
        let userURL = baseURL.appendingPathComponent(userPath)

        var request = URLRequest(url: userURL)
        request.httpMethod = "GET"

        let data = try await networkService.performRequest(request)
        do {
            let decoded = try JSONDecoder().decode(UserModel.self, from: data)
            return decoded
        } catch {
            throw APIError.decodingError(error)
        }
    }
}