import Foundation

/// IdentityRepository defines the authentication boundary used by the UI layer.
/// - The actual login operation is delegated to a concrete repository provided at runtime
///   via AppHost.configure(with:).
/// - The AppHost acts as a tiny DI container and service locator to supply the UI with
///   the authentication service without coupling UI to persistence details.
public protocol IdentityRepository {
    func login(username: String, password: String, completion: @escaping (Result<User, IdentityError>) -> Void)
}

/// Represents a user returned by the IdentityRepository upon successful authentication.
public struct User {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

/// Errors that can occur during identity operations.
/// - Note: The UI should present localized error messages when surfaced to the user.
public enum IdentityError: LocalizedError {
    case missingRepository
    case invalidCredentials
    case unknownError(String)

    public var errorDescription: String? {
        switch self {
        case .missingRepository:
            return NSLocalizedString("Authentication service is not configured.", comment: "Missing repository")
        case .invalidCredentials:
            return NSLocalizedString("Invalid username or password.", comment: "Invalid credentials")
        case .unknownError(let reason):
            return reason
        }
    }
}

/// AppHost is the central application host that exposes the authentication boundary to the UI layer.
/// - It implements a simple, thread-safe singleton pattern.
/// - DI wiring: configure(with:) wires a concrete IdentityRepository at app startup or in tests.
/// - The login flow should always verify readiness by calling requireIdentityRepository() before
///   presenting the login screen. If the repository is not configured, a localized, defensive error
///   will be surfaced to the UI.
/// - This class is intentionally decoupled from persistence logic and acts as a lightweight service locator.
/// - Future extensions: expose asynchronous boundaries, additional services (e.g., network config,
///   analytics), or multiple boundaries behind the same AppHost in a scalable manner.
///
/// Lifecycle expectations:
/// - Ensure configure(with:) is invoked before presenting the login screen, e.g. during app startup
///   or within unit test setup.
/// - For unit tests, swap in a mock or stub IdentityRepository by invoking AppHost.shared.configure(with:).
/// - Access to identityRepository is read-only from outside to encourage explicit wiring via configure(with:).
public final class AppHost {

    /// Shared singleton instance for global access to the authentication boundary.
    public static let shared = AppHost()

    // Backing storage for the repository. Access is synchronized via `lock`.
    private var _identityRepository: IdentityRepository?
    private let lock = NSLock()

    /// Read-only access to the configured IdentityRepository.
    /// - The value is safe to read from any thread.
    public var identityRepository: IdentityRepository? {
        get {
            lock.lock()
            defer { lock.unlock() }
            return _identityRepository
        }
    }

    private init() {}

    /// Wire a concrete IdentityRepository instance into AppHost.
    /// - Call this method at application startup to ensure the login flow has a ready
    ///   authentication boundary before UI presentation.
    /// - This method is thread-safe and will replace any previously configured repository.
    public func configure(with repository: IdentityRepository) {
        lock.lock()
        _identityRepository = repository
        lock.unlock()
    }

    /// Retrieve the configured IdentityRepository or throw a meaningful error if not bound.
    /// - The login flow should call this method prior to initiating authentication to surface
    ///   a clear, localized error if the repository binding is missing.
    /// - This method enforces startup-time wiring guarantees in a simple, testable way.
    public func requireIdentityRepository() throws -> IdentityRepository {
        lock.lock()
        defer { lock.unlock() }
        if let repo = _identityRepository {
            return repo
        } else {
            throw IdentityError.missingRepository
        }
    }
}