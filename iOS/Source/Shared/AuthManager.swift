package ios

import Foundation

public struct User {
    public let id: String
    public let email: String?

    public init(id: String, email: String?) {
        self.id = id
        self.email = email
    }
}

public protocol SessionStorage {
    func set(_ value: String?, forKey key: String)
    func string(forKey key: String) -> String?
    func removeObject(forKey key: String)
}

public final class UserDefaultsStorage: SessionStorage {
    public init() { }

    public func set(_ value: String?, forKey key: String) {
        UserDefaults.standard.set(value, forKey: key)
    }

    public func string(forKey key: String) -> String? {
        UserDefaults.standard.string(forKey: key)
    }

    public func removeObject(forKey key: String) {
        UserDefaults.standard.removeObject(forKey: key)
    }
}

private enum UserStorageKey: String {
    case userId = "AuthManager.user.id"
    case userEmail = "AuthManager.user.email"
    case accessToken = "AuthManager.accessToken"
    case refreshToken = "AuthManager.refreshToken"
}

public final class AuthManager {
    public static let shared = AuthManager()
    public static let didSignOutNotification = Notification.Name("AuthManagerDidSignOut")

    private var storage: SessionStorage
    private var _currentUser: User?
    private var _accessToken: String?
    private var _refreshToken: String?

    private let queue = DispatchQueue(label: "com.app.authmanager.queue", attributes: .concurrent)

    private init() {
        self.storage = UserDefaultsStorage()
        restoreSessionFromStorage()
    }

    public func configureStorage(_ storage: SessionStorage) {
        queue.sync(flags: .barrier) {
            self.storage = storage
            self.restoreSessionFromStorage()
        }
    }

    public var currentUser: User? {
        var user: User?
        queue.sync { user = self._currentUser }
        return user
    }

    public var isSignedIn: Bool {
        var result = false
        queue.sync { result = (self._accessToken != nil) && (self._currentUser != nil) }
        return result
    }

    public func getAccessToken() -> String? {
        var token: String?
        queue.sync { token = self._accessToken }
        return token
    }

    public func getRefreshToken() -> String? {
        var token: String?
        queue.sync { token = self._refreshToken }
        return token
    }

    public func signIn(user: User, accessToken: String, refreshToken: String, completion: (() -> Void)? = nil) {
        queue.sync(flags: .barrier) {
            self._currentUser = user
            self._accessToken = accessToken
            self._refreshToken = refreshToken

            self.storage.set(user.id, forKey: UserStorageKey.userId.rawValue)
            self.storage.set(user.email, forKey: UserStorageKey.userEmail.rawValue)
            self.storage.set(accessToken, forKey: UserStorageKey.accessToken.rawValue)
            self.storage.set(refreshToken, forKey: UserStorageKey.refreshToken.rawValue)
        }
        completion?()
    }

    public func signOut() {
        queue.sync(flags: .barrier) {
            self._currentUser = nil
            self._accessToken = nil
            self._refreshToken = nil

            self.storage.removeObject(forKey: UserStorageKey.userId.rawValue)
            self.storage.removeObject(forKey: UserStorageKey.userEmail.rawValue)
            self.storage.removeObject(forKey: UserStorageKey.accessToken.rawValue)
            self.storage.removeObject(forKey: UserStorageKey.refreshToken.rawValue)

            DispatchQueue.main.async {
                NotificationCenter.default.post(name: AuthManager.didSignOutNotification, object: nil)
            }
        }
    }

    private func restoreSessionFromStorage() {
        if let userId = storage.string(forKey: UserStorageKey.userId.rawValue) {
            let email = storage.string(forKey: UserStorageKey.userEmail.rawValue)
            let user = User(id: userId, email: email)
            self._currentUser = user
            self._accessToken = storage.string(forKey: UserStorageKey.accessToken.rawValue)
            self._refreshToken = storage.string(forKey: UserStorageKey.refreshToken.rawValue)
        } else {
            let access = storage.string(forKey: UserStorageKey.accessToken.rawValue)
            let refresh = storage.string(forKey: UserStorageKey.refreshToken.rawValue)
            if access != nil || refresh != nil {
                storage.removeObject(forKey: UserStorageKey.accessToken.rawValue)
                storage.removeObject(forKey: UserStorageKey.refreshToken.rawValue)
            }
            self._currentUser = nil
            self._accessToken = nil
            self._refreshToken = nil
        }
    }
}