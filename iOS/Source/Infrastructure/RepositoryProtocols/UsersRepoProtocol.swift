import Foundation

public struct User: Equatable {
    public let id: String
    public var name: String
    public var email: String?
    public var isActive: Bool
    public var lastLogin: Date?

    public init(id: String, name: String, email: String? = nil, isActive: Bool = true, lastLogin: Date? = nil) {
        self.id = id
        self.name = name
        self.email = email
        self.isActive = isActive
        self.lastLogin = lastLogin
    }
}

public protocol FillEntityMapper {
    associatedtype Domain
    associatedtype UIEntity

    func map(_ domain: Domain) -> UIEntity
    func map(_ domains: [Domain]) -> [UIEntity]
}

public protocol UsersRepoProtocol {
    // Data retrieval
    func fetchAllUsers() -> [User]
    func fetchActiveUserCount() -> Int
    func fetchTotalUserCount() -> Int
    func fetchInactiveUserCount() -> Int

    // CRUD
    func createUser(_ user: User) -> User
    func readUser(byId id: String) -> User?
    func updateUser(_ user: User) -> User?
    func deleteUser(byId id: String) -> Bool

    // UI mapping
    func fetchAllUsersUI<M: FillEntityMapper>(with mapper: M) -> [M.UIEntity] where M.Domain == User
}

public final class InMemoryUsersRepo: UsersRepoProtocol {
    private var storage: [String: User] = [:]
    private let queue = DispatchQueue(label: "com.example.InMemoryUsersRepo", qos: .utility, attributes: .concurrent)

    public init(seedInitialData: Bool = true) {
        if seedInitialData {
            seed()
        }
    }

    // Seed initial data
    private func seed() {
        let now = Date()
        let u1 = User(id: "u1", name: "Alice Smith", email: "alice@example.com", isActive: true, lastLogin: now)
        let u2 = User(id: "u2", name: "Bob Johnson", email: nil, isActive: false, lastLogin: nil)
        let u3 = User(id: "u3", name: "Carol Williams", email: "carol@example.com", isActive: true, lastLogin: now.addingTimeInterval(-3600 * 24))
        let u4 = User(id: "u4", name: "David Brown", email: "david@example.com", isActive: true, lastLogin: now.addingTimeInterval(-3600))
        let u5 = User(id: "u5", name: "Eve Davis", email: "eve@example.com", isActive: false, lastLogin: now.addingTimeInterval(-3600 * 7))

        storage = [
            u1.id: u1,
            u2.id: u2,
            u3.id: u3,
            u4.id: u4,
            u5.id: u5
        ]
    }

    // Helpers for thread-safe access
    private func read<T>(_ action: () -> T) -> T {
        return queue.sync { action() }
    }

    private func write<T>(_ action: @escaping () -> T) -> T {
        return queue.sync(flags: .barrier) { action() }
    }

    // Data retrieval
    public func fetchAllUsers() -> [User] {
        return read { Array(self.storage.values) }
    }

    public func fetchActiveUserCount() -> Int {
        return read { self.storage.values.filter { $0.isActive }.count }
    }

    public func fetchTotalUserCount() -> Int {
        return read { self.storage.count }
    }

    public func fetchInactiveUserCount() -> Int {
        return read { self.storage.values.filter { !$0.isActive }.count }
    }

    // CRUD
    public func createUser(_ user: User) -> User {
        return write {
            self.storage[user.id] = user
            return user
        }
    }

    public func readUser(byId id: String) -> User? {
        return read { self.storage[id] }
    }

    public func updateUser(_ user: User) -> User? {
        return write {
            guard self.storage[user.id] != nil else { return nil }
            self.storage[user.id] = user
            return user
        }
    }

    public func deleteUser(byId id: String) -> Bool {
        return write {
            if self.storage.removeValue(forKey: id) != nil {
                return true
            } else {
                return false
            }
        }
    }

    // UI mapping
    public func fetchAllUsersUI<M: FillEntityMapper>(with mapper: M) -> [M.UIEntity] where M.Domain == User {
        return read {
            let domains = Array(self.storage.values)
            return mapper.map(domains)
        }
    }
}