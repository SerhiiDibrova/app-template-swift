package com.example.app.repositories
import Foundation

public enum UserRole: String, Codable {
    case admin = "Admin"
    case standard = "User"
    case guest = "Guest"
}

public struct User: Identifiable, Codable {
    public let id: UUID
    public var username: String
    public var password: String
    public var role: UserRole
    public var isActive: Bool
    public let createdAt: Date
    public var updatedAt: Date

    public init(id: UUID = UUID(), username: String, password: String, role: UserRole, isActive: Bool = true, createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.username = username
        self.password = password
        self.role = role
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public enum RepoError: Error {
    case notAuthorized
    case notFound
    case usernameExists
    case invalidInput
}

public final class UsersRepoImpl {
    public static let shared = UsersRepoImpl()

    private var users: [UUID: User] = [:]
    private var currentUserId: UUID?

    private let accessQueue = DispatchQueue(label: "com.example.app.usersrepo.queue")

    public init() {
        ensureAdminExistsForDev()
    }

    public var currentUser: User? {
        return accessQueue.sync {
            guard let id = currentUserId else { return nil }
            return users[id]
        }
    }

    public func getAllUsers() -> [User] {
        return accessQueue.sync {
            Array(users.values).sorted(by: { $0.createdAt < $1.createdAt })
        }
    }

    public func getUser(byId id: UUID) -> User? {
        return accessQueue.sync {
            return users[id]
        }
    }

    public func getUser(byUsername username: String) -> User? {
        return accessQueue.sync {
            return users.values.first { $0.username.caseInsensitiveCompare(username) == .orderedSame }
        }
    }

    public func addUser(username: String, password: String, role: UserRole) -> Result<User, RepoError> {
        return accessQueue.sync {
            let uname = username.trimmingCharacters(in: .whitespacesAndNewlines)
            let pwd = password.trimmingCharacters(in: .whitespacesAndNewlines)

            if uname.isEmpty || pwd.isEmpty {
                return .failure(.invalidInput)
            }

            guard let current = self.currentUserId.flatMap({ self.users[$0] }) else {
                return .failure(.notAuthorized)
            }
            if current.role != .admin {
                return .failure(.notAuthorized)
            }

            if self.users.values.contains(where: { $0.username.lowercased() == uname.lowercased() }) {
                return .failure(.usernameExists)
            }

            let newUser = User(username: uname, password: password, role: role)
            self.users[newUser.id] = newUser
            return .success(newUser)
        }
    }

    public func updateUser(id: UUID, newUsername: String?, newPassword: String?, newRole: UserRole?) -> Result<User, RepoError> {
        return accessQueue.sync {
            guard var target = self.users[id] else {
                return .failure(.notFound)
            }

            guard let current = self.currentUserId.flatMap({ self.users[$0] }) else {
                return .failure(.notAuthorized)
            }

            let isAllowed = current.role == .admin || current.id == target.id
            if !isAllowed {
                return .failure(.notAuthorized)
            }

            // Username update
            if let uname = newUsername {
                let trimmed = uname.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    if trimmed.lowercased() != target.username.lowercased() {
                        if self.users.values.contains(where: { $0.username.lowercased() == trimmed.lowercased() && $0.id != id }) {
                            return .failure(.usernameExists)
                        }
                        target.username = trimmed
                    }
                } else {
                    return .failure(.invalidInput)
                }
            }

            // Password update
            if let pwd = newPassword {
                let trimmedPwd = pwd.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmedPwd.isEmpty {
                    return .failure(.invalidInput)
                }
                target.password = pwd
            }

            // Role update
            if let r = newRole {
                target.role = r
            }

            target.updatedAt = Date()
            self.users[id] = target
            return .success(target)
        }
    }

    public func deleteUser(id: UUID) -> Bool {
        return accessQueue.sync {
            guard let target = self.users[id] else { return false }
            guard let current = self.currentUserId.flatMap({ self.users[$0] }) else { return false }
            let canModify = current.role == .admin || current.id == target.id
            if !canModify { return false }

            self.users.removeValue(forKey: id)
            if self.currentUserId == id {
                self.currentUserId = nil
            }
            return true
        }
    }

    public func setCurrentUser(_ user: User) -> Bool {
        return accessQueue.sync {
            if self.users[user.id] != nil {
                self.currentUserId = user.id
                return true
            }
            return false
        }
    }

    public func setCurrentUser(byUsername username: String) -> Bool {
        return accessQueue.sync {
            if let user = self.users.values.first(where: { $0.username.caseInsensitiveCompare(username) == .orderedSame }) {
                self.currentUserId = user.id
                return true
            }
            return false
        }
    }

    public func ensureAdminExistsForDev() {
        accessQueue.sync {
            if self.users.values.contains(where: { $0.role == .admin }) {
                if self.currentUserId == nil {
                    if let admin = self.users.values.first(where: { $0.role == .admin }) {
                        self.currentUserId = admin.id
                    }
                }
                return
            }
            let admin = User(username: "admin", password: "admin", role: .admin)
            self.users[admin.id] = admin
            self.currentUserId = admin.id
        }
    }

    private func canCurrentUserModify(target: User) -> Bool {
        guard let current = currentUser else { return false }
        if current.role == .admin { return true }
        if current.id == target.id { return true }
        return false
    }
}