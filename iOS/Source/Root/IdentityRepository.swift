import Foundation

/// Represents the known user roles within the application.
public enum UserRole: String {
    case Admin
    case Cashier
    case Salesman
}

/// Identity boundary used by the UI to validate credentials and resolve a user role.
/// The boundary is synchronous and returns nil when credentials are invalid or the
/// user cannot be resolved. Implementations should strictly return one of the known
/// roles (Admin, Cashier, Salesman) or nil, preventing arbitrary string values.
/// This protocol is consumed by AppHost.shared.identityRepository as the single
/// source of truth for identity resolution.
public protocol IdentityRepository {
    /// Resolve the user role for the given credentials.
    /// - Parameters:
    ///   - userId: The identifier of the user.
    ///   - password: The password for the user.
    /// - Returns: A UserRole if credentials are valid and the user can be resolved; otherwise nil.
    func resolveUserRole(userId: String, password: String) -> UserRole?
}

/// In-memory mock implementation of IdentityRepository for demos and testing.
public final class MockIdentityRepository: IdentityRepository {
    private var store: [String: (password: String, role: UserRole)]

    /// Creates a mock repository with an optional custom store.
    /// By default, seeds with sample credentials for Admin, Cashier, and Salesman.
    public init(store: [String: (String, UserRole)]? = nil) {
        if let providedStore = store {
            self.store = providedStore
        } else {
            self.store = [
                "admin":   (password: "admin123", role: .Admin),
                "cashier": (password: "cash123",  role: .Cashier),
                "sales":   (password: "sales123", role: .Salesman)
            ]
        }
    }

    /// Resolves the user role for the given credentials if valid.
    public func resolveUserRole(userId: String, password: String) -> UserRole? {
        guard let entry = store[userId], entry.password == password else {
            return nil
        }
        return entry.role
    }
}

/// Production-backed implementation of IdentityRepository.
/// In production, this would perform network calls or secure storage lookups
/// to validate credentials and resolve the user role. The current synchronous
/// placeholder returns nil to indicate that credential resolution should be
/// implemented with real production logic.
public final class ProductionIdentityRepository: IdentityRepository {
    public init() {}

    /// Resolves the user role for the given credentials.
    /// NOTE: This method should be implemented with production authentication logic
    /// (e.g., API call to auth service or secure local storage). Returning nil here
    /// indicates that credentials cannot be resolved in the current production context.
    public func resolveUserRole(userId: String, password: String) -> UserRole? {
        // Production implementation should replace this stub.
        return nil
    }
}