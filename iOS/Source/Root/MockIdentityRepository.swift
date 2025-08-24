import Foundation

/// MockIdentityRepository
/// 
/// An in-memory, synchronous implementation of IdentityRepository for testing and demonstration purposes.
/// 
/// Wiring into AppHost:
///   AppHost.shared.identityRepository = MockIdentityRepository()
///
/// Extending test dataset:
///   let mock = MockIdentityRepository()
///   mock.addTestUser(userId: "guest", password: "guest123", role: "Guest")
///   // Use mock in your tests or demos as needed.
/// 
/// Notes:
/// - This repository does not perform any persistence beyond in-memory storage.
/// - It is designed to be easily injectable for unit tests or demos.
final class MockIdentityRepository: IdentityRepository {

    private var credentials: [String: (password: String, role: String)]

    init() {
        credentials = [
            "admin": (password: "admin123", role: "Admin"),
            "cashier": (password: "cash123", role: "Cashier"),
            "sales": (password: "sales123", role: "Salesman")
        ]
    }

    /// Resolve the user role for the given credentials.
    /// - Parameters:
    ///   - userId: The user identifier.
    ///   - password: The user password.
    /// - Returns: The associated role string if credentials are valid; otherwise nil.
    func resolveUserRole(userId: String, password: String) -> String? {
        guard let entry = credentials[userId], entry.password == password else {
            return nil
        }
        return entry.role
    }

    /// Extend the in-memory dataset with a new test user.
    /// - Parameters:
    ///   - userId: The user identifier to add.
    ///   - password: The password for the new user.
    ///   - role: The role associated with the new user.
    func addTestUser(userId: String, password: String, role: String) {
        credentials[userId] = (password: password, role: role)
    }
}