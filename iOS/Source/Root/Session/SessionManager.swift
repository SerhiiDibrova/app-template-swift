package SessionManager
import Foundation
import Combine
import Security

public struct UserSession: Codable {
    public let userId: String
    public let username: String
    public let accessToken: String?
    public let refreshToken: String?
    public let tokenExpiryDate: Date?

    public init(userId: String, username: String, accessToken: String? = nil, refreshToken: String? = nil, tokenExpiryDate: Date? = nil) {
        self.userId = userId
        self.username = username
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.tokenExpiryDate = tokenExpiryDate
    }
}

extension Notification.Name {
    static let sessionDidStart = Notification.Name("SessionDidStartNotification")
    static let sessionDidEnd = Notification.Name("SessionDidEndNotification")
}

public final class SessionManager {
    public static let shared = SessionManager()
    private init() {
        loadPersistedSession()
    }

    private struct Key {
        static let accessToken = "session.accessToken"
        static let refreshToken = "session.refreshToken"
        static let rememberedUsername = "session.username"
        static let userId = "session.userId"
        static let tokenExpiryDate = "session.tokenExpiryDate"
    }

    private let keychain = KeychainHelper.shared
    private var _currentSession: UserSession?
    private let sessionSubject = CurrentValueSubject<UserSession?, Never>(nil)

    public var sessionPublisher: AnyPublisher<UserSession?, Never> {
        sessionSubject.eraseToAnyPublisher()
    }

    public func startSession(_ session: UserSession) {
        _currentSession = session

        if let access = session.accessToken {
            _ = keychain.set(access.data(using: .utf8)!, forKey: Key.accessToken)
        } else {
            keychain.delete(forKey: Key.accessToken)
        }

        if let refresh = session.refreshToken {
            _ = keychain.set(refresh.data(using: .utf8)!, forKey: Key.refreshToken)
        } else {
            keychain.delete(forKey: Key.refreshToken)
        }

        if let usernameData = session.username.data(using: .utf8) {
            _ = keychain.set(usernameData, forKey: Key.rememberedUsername)
        }

        if !session.userId.isEmpty {
            _ = keychain.set(session.userId.data(using: .utf8)!, forKey: Key.userId)
        } else {
            keychain.delete(forKey: Key.userId)
        }

        if let expiry = session.tokenExpiryDate {
            let expiryString = String(expiry.timeIntervalSince1970)
            if let data = expiryString.data(using: .utf8) {
                _ = keychain.set(data, forKey: Key.tokenExpiryDate)
            }
        } else {
            keychain.delete(forKey: Key.tokenExpiryDate)
        }

        NotificationCenter.default.post(name: .sessionDidStart, object: session)
        sessionSubject.send(session)
    }

    public func endSession() {
        _currentSession = nil
        keychain.delete(forKey: Key.accessToken)
        keychain.delete(forKey: Key.refreshToken)
        keychain.delete(forKey: Key.rememberedUsername)
        keychain.delete(forKey: Key.userId)
        keychain.delete(forKey: Key.tokenExpiryDate)
        NotificationCenter.default.post(name: .sessionDidEnd, object: nil)
        sessionSubject.send(nil)
    }

    public func currentSession() -> UserSession? {
        return _currentSession
    }

    private func loadPersistedSession() {
        guard
            let usernameData = keychain.read(forKey: Key.rememberedUsername),
            let username = String(data: usernameData, encoding: .utf8),
            let accessData = keychain.read(forKey: Key.accessToken),
            let accessToken = String(data: accessData, encoding: .utf8)
        else {
            return
        }

        let userId = keychain.read(forKey: Key.userId).flatMap { String(data: $0, encoding: .utf8) } ?? ""
        let refreshToken = keychain.read(forKey: Key.refreshToken).flatMap { String(data: $0, encoding: .utf8) }

        var expiryDate: Date? = nil
        if let expiryData = keychain.read(forKey: Key.tokenExpiryDate),
           let expiryString = String(data: expiryData, encoding: .utf8),
           let ts = Double(expiryString) {
            expiryDate = Date(timeIntervalSince1970: ts)
        }

        // Ensure we have a valid userId before restoring
        guard !userId.isEmpty else {
            return
        }

        let session = UserSession(userId: userId, username: username, accessToken: accessToken, refreshToken: refreshToken, tokenExpiryDate: expiryDate)
        _currentSession = session
        sessionSubject.send(session)
        NotificationCenter.default.post(name: .sessionDidStart, object: session)
    }
}

final class KeychainHelper {
    static let shared = KeychainHelper()
    private init() {}

    private let service = "com.example.app.secure"

    func set(_ data: Data, forKey key: String) -> Bool {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        let status = SecItemCopyMatching(query as CFDictionary, nil)
        if status == errSecSuccess {
            let attributes: [String: Any] = [kSecValueData as String: data]
            let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
            return updateStatus == errSecSuccess
        } else {
            query[kSecValueData as String] = data
            let addStatus = SecItemAdd(query as CFDictionary, nil)
            return addStatus == errSecSuccess
        }
    }

    func read(forKey key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var item: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecSuccess {
            return item as? Data
        }
        return nil
    }

    func delete(forKey key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
}