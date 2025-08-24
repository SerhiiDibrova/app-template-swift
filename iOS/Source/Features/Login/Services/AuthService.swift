package com.example.auth
import Foundation
import Security

struct LoginDto {
    let username: String
    let password: String
    let rememberMe: Bool
}

struct LoginResponse {
    let userId: String
    let username: String
    let token: String
    let expiresIn: Int?
}

struct UserSession {
    let id: String
    let username: String
    let token: String
    let rememberMe: Bool
    let expiresAt: Date?
}

protocol UserRepository {
    func login(dto: LoginDto) async -> Result<LoginResponse, APIError>
}

protocol LoginMapper {
    func map(dto: LoginDto, response: LoginResponse) -> UserSession
}

enum APIError: Error {
    case invalidCredentials(String?)
    case network(Error)
    case serverError(String?)
    case unknown
}

extension APIError {
    var localizedMessage: String {
        switch self {
        case .invalidCredentials(let message):
            return message ?? "Invalid username or password."
        case .network(let error):
            return error.localizedDescription
        case .serverError(let message):
            return message ?? "Server error. Please try again later."
        case .unknown:
            return "An unknown error occurred."
        }
    }
}

final class KeychainService {
    private init() {}

    static func saveToken(_ token: String, forKey key: String) {
        guard let data = token.data(using: .utf8) else { return }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    static func getToken(forKey key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanTrue!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecSuccess, let data = item as? Data, let token = String(data: data, encoding: .utf8) {
            return token
        }
        return nil
    }

    static func deleteToken(forKey key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}

final class DefaultLoginMapper: LoginMapper {
    func map(dto: LoginDto, response: LoginResponse) -> UserSession {
        // expiresAt will be computed in AuthService using expiresIn; temporarily set to nil here
        UserSession(id: response.userId, username: response.username, token: response.token, rememberMe: dto.rememberMe, expiresAt: nil)
    }
}

final class SessionManager {
    private let defaults = UserDefaults.standard
    private let sessionKey = "user_session"
    private let tokenKey = "com.app.token"

    func saveSession(_ session: UserSession) {
        var dict: [String: Any] = [
            "userId": session.id,
            "username": session.username,
            "rememberMe": session.rememberMe
        ]
        if let expiresAt = session.expiresAt {
            dict["expiresAt"] = expiresAt.timeIntervalSince1970
        } else {
            dict["expiresAt"] = 0
        }
        defaults.set(dict, forKey: sessionKey)
        KeychainService.saveToken(session.token, forKey: tokenKey)
    }

    func clearSession() {
        defaults.removeObject(forKey: sessionKey)
        KeychainService.deleteToken(forKey: tokenKey)
    }

    func getSession() -> UserSession? {
        guard let dict = defaults.dictionary(forKey: sessionKey) else { return nil }
        guard let userId = dict["userId"] as? String,
              let username = dict["username"] as? String else { return nil }
        let rememberMe = dict["rememberMe"] as? Bool ?? false
        let expiresAtTimestamp = dict["expiresAt"] as? TimeInterval
        var expiresAtDate: Date? = nil
        if let ts = expiresAtTimestamp, ts > 0 {
            expiresAtDate = Date(timeIntervalSince1970: ts)
        }

        // Check expiry
        if let exp = expiresAtDate, Date() >= exp {
            clearSession()
            return nil
        }

        guard let token = KeychainService.getToken(forKey: tokenKey) else { return nil }

        return UserSession(id: userId, username: username, token: token, rememberMe: rememberMe, expiresAt: expiresAtDate)
    }
}

final class AuthService {
    private let repository: UserRepository
    private let mapper: LoginMapper
    private let sessionManager: SessionManager
    private let tokenKeychainKey = "com.app.token"

    init(repository: UserRepository,
         mapper: LoginMapper = DefaultLoginMapper(),
         sessionManager: SessionManager = SessionManager()) {
        self.repository = repository
        self.mapper = mapper
        self.sessionManager = sessionManager
    }

    private func mapToUserFriendly(_ error: APIError) -> APIError {
        switch error {
        case .invalidCredentials:
            return .invalidCredentials("Incorrect username or password. Please verify your credentials and try again.")
        case .serverError:
            return .serverError("Our servers are currently unable to process the request. Please try again later.")
        default:
            return error
        }
    }

    func login(dto: LoginDto) async -> Result<UserSession, APIError> {
        let result = await repository.login(dto: dto)
        switch result {
        case .success(let response):
            var session = mapper.map(dto: dto, response: response)
            // Compute expiry if available
            if let expiresIn = response.expiresIn, expiresIn > 0 {
                session = UserSession(id: session.id,
                                      username: session.username,
                                      token: session.token,
                                      rememberMe: dto.rememberMe,
                                      expiresAt: Date().addingTimeInterval(TimeInterval(expiresIn)))
            } else {
                // If no expiry provided, keep as non-expiring
                session = UserSession(id: session.id,
                                      username: session.username,
                                      token: session.token,
                                      rememberMe: dto.rememberMe,
                                      expiresAt: nil)
            }
            if dto.rememberMe {
                sessionManager.saveSession(session)
            } else {
                // Do not persist sensitive data when Remember-Me is false
                // Still ensure in-memory session can be used for the app duration
            }
            return .success(session)
        case .failure(let error):
            return .failure(mapToUserFriendly(error))
        }
    }
}