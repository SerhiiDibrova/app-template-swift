import Foundation
import Combine

struct User: Identifiable, Codable {
    let id: UUID
    var name: String
    var email: String?
    var isActive: Bool
    var createdAt: Date
}

protocol UsersRepoProtocol: AnyObject {
    func fetchAllUsers() -> [User]
    func fetchActiveUserCount() -> Int

    func getUser(by id: UUID) -> User?
    func addUser(_ user: User)
    func updateUser(_ user: User) -> Bool
    func deleteUser(byId id: UUID) -> Bool

    var changesPublisher: AnyPublisher<[User], Never> { get }
}

final class InMemoryUsersRepo: UsersRepoProtocol {
    private var users: [User]
    private var subject: CurrentValueSubject<[User], Never>

    var changesPublisher: AnyPublisher<[User], Never> {
        subject.eraseToAnyPublisher()
    }

    init() {
        let now = Date()
        self.users = [
            User(id: UUID(), name: "Alice Smith", email: "alice@example.com", isActive: true, createdAt: now.addingTimeInterval(-86400 * 10)),
            User(id: UUID(), name: "Bob Johnson", email: "bob@example.com", isActive: false, createdAt: now.addingTimeInterval(-86400 * 20)),
            User(id: UUID(), name: "Charlie Davis", email: "charlie@example.com", isActive: true, createdAt: now.addingTimeInterval(-86400 * 5)),
            User(id: UUID(), name: "Diana Evans", email: nil, isActive: true, createdAt: now.addingTimeInterval(-86400 * 1))
        ]
        self.subject = CurrentValueSubject<[User], Never>(users)
    }

    func fetchAllUsers() -> [User] {
        return users
    }

    func fetchActiveUserCount() -> Int {
        users.filter { $0.isActive }.count
    }

    func getUser(by id: UUID) -> User? {
        users.first { $0.id == id }
    }

    func addUser(_ user: User) {
        users.append(user)
        subject.send(users)
    }

    func updateUser(_ user: User) -> Bool {
        if let index = users.firstIndex(where: { $0.id == user.id }) {
            users[index] = user
            subject.send(users)
            return true
        }
        return false
    }

    func deleteUser(byId id: UUID) -> Bool {
        if let index = users.firstIndex(where: { $0.id == id }) {
            users.remove(at: index)
            subject.send(users)
            return true
        }
        return false
    }
}