import UIKit

public struct AppConfig {
    public let endpoint: String
    public init(endpoint: String) {
        self.endpoint = endpoint
    }
}

public struct MappingResult {
    public let version: String
    public init(version: String) {
        self.version = version
    }
}

public struct UserPreferences {
    public let theme: String
    public init(theme: String) {
        self.theme = theme
    }
}

public struct StartupContext {
    public var config: AppConfig?
    public var mapping: MappingResult?
    public var preferences: UserPreferences?
    public var userId: String?
    public init(config: AppConfig? = nil, mapping: MappingResult? = nil, preferences: UserPreferences? = nil, userId: String? = nil) {
        self.config = config
        self.mapping = mapping
        self.preferences = preferences
        self.userId = userId
    }
}

public protocol AppConfigLoader {
    func loadConfig(completion: @escaping (Result<AppConfig, Error>) -> Void)
}

public protocol LicensingManager {
    func validateLicense(completion: @escaping (Result<Void, Error>) -> Void)
}

public protocol RepositoryInitializer {
    func initializeRepositories(completion: @escaping (Result<Void, Error>) -> Void)
}

public protocol Mapper {
    func setupMapping(completion: @escaping (Result<MappingResult, Error>) -> Void)
}

public protocol PreferencesStore {
    func loadPreferences(completion: @escaping (Result<UserPreferences, Error>) -> Void)
}

public protocol ShellProvider {
    func createMainShell(with context: StartupContext) -> UIViewController
}

public protocol BootstrapUI: AnyObject {
    func updateStatus(message: String, progress: Float)
    func didFinish(with mainController: UIViewController)
    func didFail(with error: BootstrapError)
}

public enum BootstrapError: Error {
    case configLoadFailed(Error)
    case licenseValidationFailed(Error)
    case repositoryInitializationFailed(Error)
    case mappingSetupFailed(Error)
    case preferencesLoadFailed(Error)
    case shellPreparationFailed(Error)
}

extension BootstrapError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .configLoadFailed(let e):
            return "Failed to load configuration: \(e.localizedDescription)"
        case .licenseValidationFailed(let e):
            return "License validation failed: \(e.localizedDescription)"
        case .repositoryInitializationFailed(let e):
            return "Repository initialization failed: \(e.localizedDescription)"
        case .mappingSetupFailed(let e):
            return "Mapping setup failed: \(e.localizedDescription)"
        case .preferencesLoadFailed(let e):
            return "Failed to load user preferences: \(e.localizedDescription)"
        case .shellPreparationFailed(let e):
            return "Shell preparation failed: \(e.localizedDescription)"
        }
    }
}

public final class BootstrapCoordinator {
    private let configLoader: AppConfigLoader
    private let licensingManager: LicensingManager
    private let repoInitializer: RepositoryInitializer
    private let mapper: Mapper
    private let preferencesStore: PreferencesStore
    private let shellProvider: ShellProvider
    private weak var ui: BootstrapUI?

    public init(configLoader: AppConfigLoader,
                licensingManager: LicensingManager,
                repoInitializer: RepositoryInitializer,
                mapper: Mapper,
                preferencesStore: PreferencesStore,
                shellProvider: ShellProvider,
                ui: BootstrapUI? = nil) {
        self.configLoader = configLoader
        self.licensingManager = licensingManager
        self.repoInitializer = repoInitializer
        self.mapper = mapper
        self.preferencesStore = preferencesStore
        self.shellProvider = shellProvider
        self.ui = ui
    }

    public func start(completion: @escaping (Result<(StartupContext, UIViewController), BootstrapError>) -> Void) {
        ui?.updateStatus(message: "Loading configuration", progress: 0.05)
        configLoader.loadConfig { [weak self] configResult in
            guard let self = self else { return }
            switch configResult {
            case .success(let config):
                var context = StartupContext(config: config, mapping: nil, preferences: nil, userId: nil)
                self.ui?.updateStatus(message: "Validating license", progress: 0.15)
                self.licensingManager.validateLicense { licenseResult in
                    switch licenseResult {
                    case .success:
                        self.ui?.updateStatus(message: "Initializing repositories", progress: 0.35)
                        self.repoInitializer.initializeRepositories { repoResult in
                            switch repoResult {
                            case .success:
                                self.ui?.updateStatus(message: "Setting up mappings", progress: 0.55)
                                self.mapper.setupMapping { mapResult in
                                    switch mapResult {
                                    case .success(let mapping):
                                        context.mapping = mapping
                                        self.ui?.updateStatus(message: "Loading user preferences", progress: 0.75)
                                        self.preferencesStore.loadPreferences { prefResult in
                                            switch prefResult {
                                            case .success(let prefs):
                                                context.preferences = prefs
                                                self.ui?.updateStatus(message: "Preparing main interface", progress: 0.92)
                                                let mainShell = self.shellProvider.createMainShell(with: context)
                                                self.ui?.updateStatus(message: "Bootstrap complete", progress: 1.0)
                                                completion(.success((context, mainShell)))
                                                self.ui?.didFinish(with: mainShell)
                                            case .failure(let err):
                                                completion(.failure(.preferencesLoadFailed(err)))
                                                self.ui?.didFail(with: .preferencesLoadFailed(err))
                                            }
                                        }
                                    case .failure(let err):
                                        completion(.failure(.mappingSetupFailed(err)))
                                        self.ui?.didFail(with: .mappingSetupFailed(err))
                                    }
                                }
                            case .failure(let err):
                                completion(.failure(.repositoryInitializationFailed(err)))
                                self.ui?.didFail(with: .repositoryInitializationFailed(err))
                            }
                        }
                    case .failure(let err):
                        completion(.failure(.licenseValidationFailed(err)))
                        self.ui?.didFail(with: .licenseValidationFailed(err))
                    }
                }
            case .failure(let err):
                completion(.failure(.configLoadFailed(err)))
                self.ui?.didFail(with: .configLoadFailed(err))
            }
        }
    }
}