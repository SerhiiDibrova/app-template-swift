package com.example.app
import Foundation
import CryptoKit

public struct Role {
    public let id: String
    public let name: String
}

public struct Permission {
    public let id: String
    public let name: String
}

public struct User {
    public var id: String
    public var name: String
    public var email: String
    public var passwordHash: String
    public var roleIds: [String]
}

public final class DataContext {
    public var users: [String: User] = [:]
    public var roles: [Role] = []
    public var permissions: [Permission] = []
    public var currentUserId: String?

    public init() {}
}

public protocol RepositoryProtocol {
    func healthCheck() -> Bool
}

public protocol SettingsRepoProtocol {}

public protocol UsersRepoProtocol: RepositoryProtocol {
    func fetchAllUsers() -> [User]
    func getUserById(_ id: String) -> User?
    func saveUser(_ user: User) -> User
    func deleteUser(_ user: User) -> Bool
    func retrieveCurrentUser() -> User?
    func getRoles() -> [Role]
    func getPermissions() -> [Permission]
    func bootstrap()
}

public final class UsersRepo: UsersRepoProtocol {
    private let context: DataContext
    private let bootstrapSalt: String

    public init(context: DataContext) {
        self.context = context
        self.bootstrapSalt = UUID().uuidString
    }

    public func healthCheck() -> Bool {
        return true
    }

    public func bootstrap() {
        if context.permissions.isEmpty {
            context.permissions = [
                Permission(id: "users.read", name: "Read Users"),
                Permission(id: "users.write", name: "Write Users"),
                Permission(id: "roles.read", name: "Read Roles"),
                Permission(id: "roles.write", name: "Write Roles")
            ]
        }
        if context.roles.isEmpty {
            let adminRole = Role(id: "admin", name: "Admin")
            let userRole = Role(id: "user", name: "User")
            context.roles = [adminRole, userRole]
        }
        if context.users.isEmpty {
            let adminPassword = "admin123"
            let userPassword = "password"
            let adminUser = User(id: UUID().uuidString, name: "Admin User", email: "admin@example.com", passwordHash: hashPassword(adminPassword, withSalt: bootstrapSalt), roleIds: ["admin"])
            let normalUser = User(id: UUID().uuidString, name: "Jane Doe", email: "jane@example.com", passwordHash: hashPassword(userPassword, withSalt: bootstrapSalt), roleIds: ["user"])
            context.users[adminUser.id] = adminUser
            context.users[normalUser.id] = normalUser
            context.currentUserId = adminUser.id
        }
    }

    public func fetchAllUsers() -> [User] {
        return context.users.values.sorted { $0.id < $1.id }
    }

    public func getUserById(_ id: String) -> User? {
        return context.users[id]
    }

    public func saveUser(_ user: User) -> User {
        var toSave = user
        if toSave.id.isEmpty {
            toSave.id = UUID().uuidString
        }
        context.users[toSave.id] = toSave
        return toSave
    }

    public func deleteUser(_ user: User) -> Bool {
        if context.users.removeValue(forKey: user.id) != nil {
            if context.currentUserId == user.id {
                context.currentUserId = nil
            }
            return true
        }
        return false
    }

    public func retrieveCurrentUser() -> User? {
        if let id = context.currentUserId {
            return context.users[id]
        }
        return nil
    }

    public func getRoles() -> [Role] {
        return context.roles
    }

    public func getPermissions() -> [Permission] {
        return context.permissions
    }

    private func hashPassword(_ password: String, withSalt salt: String) -> String {
        let data = Data((salt + password).utf8)
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    private func hashPassword(_ password: String) -> String {
        return hashPassword(password, withSalt: bootstrapSalt)
    }
}

public final class RepositoriesBundle {
    public static let shared = RepositoriesBundle()
    private init() {}

    public var settingsRepo: SettingsRepoProtocol?
    public var usersRepo: UsersRepoProtocol?

    public func registerSettingsRepo(_ repo: SettingsRepoProtocol) {
        self.settingsRepo = repo
    }

    public func registerUsersRepo(_ repo: UsersRepoProtocol) {
        self.usersRepo = repo
    }

    public func ensureDefaultUsersRepo(with context: DataContext? = nil) -> UsersRepoProtocol {
        if let repo = usersRepo {
            return repo
        }
        let ctx = context ?? DataContext()
        let repo = UsersRepo(context: ctx)
        repo.bootstrap()
        self.usersRepo = repo
        return repo
    }

    public func ensureDefaultSettingsRepo() -> SettingsRepoProtocol {
        if let repo = settingsRepo {
            return repo
        }
        let repo: SettingsRepoProtocol = DummySettingsRepo()
        self.settingsRepo = repo
        return repo
    }
}

public struct DummySettingsRepo: SettingsRepoProtocol {}