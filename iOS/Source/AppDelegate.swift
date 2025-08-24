// package ios
import UIKit

// MARK: - Repositories Protocols

protocol ExpenseRepo {
    func getAllExpenses() -> [String]
}
protocol OrdersRepo { }
protocol UsersRepo { }
protocol ProductsRepo { }
protocol MasterCategoriesRepo { }
protocol VendorsRepo { }
protocol ThirdCategoriesRepo { }

// MARK: - Fill Entity Mapper

protocol FillEntityMapper {
    func map<T>(_ entity: Any) -> T?
}

// MARK: - Auth Service

protocol AuthService {
    var isAuthenticated: Bool { get }
    func setAuthenticated(_ value: Bool)
}

class AuthServiceImpl: AuthService {
    var isAuthenticated: Bool {
        UserDefaults.standard.bool(forKey: "isAuthenticated")
    }
    func setAuthenticated(_ value: Bool) {
        UserDefaults.standard.set(value, forKey: "isAuthenticated")
    }
}

// MARK: - Dependency Container

final class DependencyContainer {
    static let shared = DependencyContainer()
    private init() {}

    private var factories: [String: () -> Any] = [:]

    func register<T>(_ type: T.Type, factory: @escaping () -> T) {
        let key = String(describing: type)
        factories[key] = factory
    }

    func resolve<T>(_ type: T.Type) -> T? {
        let key = String(describing: type)
        return factories[key]?() as? T
    }
}

// MARK: - Theme Management

struct ThemePalette {
    let primaryColor: UIColor
    let secondaryColor: UIColor
}

class ThemeManager {
    static let shared = ThemeManager()
    private init() {}

    func initialize(with palette: ThemePalette) {
        UINavigationBar.appearance().barTintColor = palette.primaryColor
        UINavigationBar.appearance().tintColor = .white
        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor.white]
        UITabBar.appearance().tintColor = palette.primaryColor
    }

    func resetToDefaults() {
        // Optional: Reset appearance proxies to defaults
    }
}

// MARK: - Localization Management

extension Notification.Name {
    static let LocalizationDidChange = Notification.Name("LocalizationDidChange")
}

// Lightweight localizer using per-language bundles to allow runtime language switching
class Localized {
    static var bundle: Bundle = Bundle.main

    static func setLanguage(_ language: String) {
        if let path = Bundle.main.path(forResource: language, ofType: "lproj"),
           let b = Bundle(path: path) {
            bundle = b
        } else {
            bundle = Bundle.main
        }
    }

    static func localized(_ key: String, comment: String) -> String {
        return NSLocalizedString(key, tableName: nil, bundle: bundle, value: key, comment: comment)
    }
}

class LocalizationManager {
    static let shared = LocalizationManager()
    private(set) var currentLanguage: String
    private(set) var baseLanguage: String

    private init() {
        // Default to English until resources are loaded
        baseLanguage = "en"
        currentLanguage = UserDefaults.standard.string(forKey: "AppLanguage") ?? baseLanguage
        Localized.setLanguage(currentLanguage)
    }

    func loadBaseLanguageFromResources() {
        if let url = Bundle.main.url(forResource: "BaseLanguage", withExtension: "txt"),
           let content = try? String(contentsOf: url, encoding: .utf8) {
            let lang = content.trimmingCharacters(in: .whitespacesAndNewlines)
            baseLanguage = lang.isEmpty ? "en" : lang
        } else {
            baseLanguage = "en"
        }

        // Initialize current language if not set
        if UserDefaults.standard.string(forKey: "AppLanguage") == nil {
            currentLanguage = baseLanguage
            UserDefaults.standard.set(currentLanguage, forKey: "AppLanguage")
        } else {
            currentLanguage = UserDefaults.standard.string(forKey: "AppLanguage") ?? baseLanguage
        }
        Localized.setLanguage(currentLanguage)
    }

    func applyTranslations() {
        NotificationCenter.default.post(name: .LocalizationDidChange, object: nil)
    }

    func switchLanguage(to language: String) {
        currentLanguage = language
        UserDefaults.standard.set(language, forKey: "AppLanguage")
        Localized.setLanguage(language)
        applyTranslations()
    }

    func localizedString(_ key: String, comment: String) -> String {
        return Localized.localized(key, comment: comment)
    }
}

// MARK: - Module Controller Protocol

protocol ModuleController {
    var viewController: UIViewController { get }
    func onAppear()
    func onDisappear()
}

// MARK: - Module Implementations

class DashboardModuleController: ModuleController {
    private let vc: UIViewController
    var viewController: UIViewController { vc }

    init() {
        vc = UIViewController()
        vc.view.backgroundColor = .systemBackground

        let label = UILabel()
        label.text = LocalizationManager.shared.localizedString("module.dashboard", comment: "Dashboard module")
        label.translatesAutoresizingMaskIntoConstraints = false
        vc.view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: vc.view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: vc.view.centerYAnchor)
        ])
    }

    func onAppear() { /* no-op for demo */ }
    func onDisappear() { /* no-op for demo */ }
}

class LoginModuleController: ModuleController {
    private let vc: UIViewController
    var viewController: UIViewController { vc }

    private let container: DependencyContainer
    private let onLoginSuccess: () -> Void
    init(container: DependencyContainer, onLoginSuccess: @escaping () -> Void) {
        self.container = container
        self.onLoginSuccess = onLoginSuccess
        vc = UIViewController()
        vc.view.backgroundColor = .systemBackground

        let button = UIButton(type: .system)
        button.setTitle(Localized.localized("action.login", comment: "Login"), for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false

        button.addTarget(self, action: #selector(doLogin), for: .touchUpInside)

        vc.view.addSubview(button)
        NSLayoutConstraint.activate([
            button.centerXAnchor.constraint(equalTo: vc.view.centerXAnchor),
            button.centerYAnchor.constraint(equalTo: vc.view.centerYAnchor)
        ])
    }

    @objc private func doLogin() {
        // Persist authentication state
        if let auth = container.resolve(AuthService.self) {
            auth.setAuthenticated(true)
        }
        onLoginSuccess()
    }

    func onAppear() { /* no-op */ }
    func onDisappear() { /* no-op */ }
}

// MARK: - Main Shell View Controller

class MainShellViewController: UIViewController {
    private let moduleViewer = UIView()
    private let topBar = UIView()
    private let sideBar = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        sideBar.backgroundColor = .secondarySystemBackground
        topBar.backgroundColor = .systemGray5
        moduleViewer.backgroundColor = .white

        sideBar.translatesAutoresizingMaskIntoConstraints = false
        topBar.translatesAutoresizingMaskIntoConstraints = false
        moduleViewer.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(sideBar)
        view.addSubview(topBar)
        view.addSubview(moduleViewer)

        NSLayoutConstraint.activate([
            sideBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            sideBar.topAnchor.constraint(equalTo: view.topAnchor),
            sideBar.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            sideBar.widthAnchor.constraint(equalToConstant: 80),

            topBar.leadingAnchor.constraint(equalTo: sideBar.trailingAnchor),
            topBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topBar.topAnchor.constraint(equalTo: view.topAnchor),
            topBar.heightAnchor.constraint(equalToConstant: 60),

            moduleViewer.leadingAnchor.constraint(equalTo: sideBar.trailingAnchor),
            moduleViewer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            moduleViewer.topAnchor.constraint(equalTo: topBar.bottomAnchor),
            moduleViewer.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    func loadModule(_ module: ModuleController) {
        // Remove existing child view controllers
        for child in children {
            child.willMove(toParent: nil)
            child.view.removeFromSuperview()
            child.removeFromParent()
        }

        let vc = module.viewController
        addChild(vc)
        vc.view.translatesAutoresizingMaskIntoConstraints = false
        moduleViewer.addSubview(vc.view)
        NSLayoutConstraint.activate([
            vc.view.leadingAnchor.constraint(equalTo: moduleViewer.leadingAnchor),
            vc.view.trailingAnchor.constraint(equalTo: moduleViewer.trailingAnchor),
            vc.view.topAnchor.constraint(equalTo: moduleViewer.topAnchor),
            vc.view.bottomAnchor.constraint(equalTo: moduleViewer.bottomAnchor)
        ])
        vc.didMove(toParent: self)
    }
}

// MARK: - Launch Screen

class LaunchScreenViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        let label = UILabel()
        label.text = Localized.localized("launch.loading", comment: "Launching...")
        label.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

// MARK: - Module Coordinator

class ModuleCoordinator {
    private let container: DependencyContainer
    private weak var shell: MainShellViewController?
    private(set) var currentModule: ModuleController?

    init(container: DependencyContainer, shell: MainShellViewController) {
        self.container = container
        self.shell = shell
        // Observe localization changes to refresh UI texts
        NotificationCenter.default.addObserver(self, selector: #selector(localizationChanged), name: .LocalizationDidChange, object: nil)
    }

    func startInitialModule() {
        let auth = container.resolve(AuthService.self)
        if auth?.isAuthenticated == true {
            let module = DashboardModuleController()
            loadModule(module)
        } else {
            let module = LoginModuleController(container: container) { [weak self] in
                self?.loadModule(DashboardModuleController())
            }
            loadModule(module)
        }
    }

    func loadModule(_ module: ModuleController) {
        currentModule = module
        shell?.loadModule(module)
    }

    @objc private func localizationChanged() {
        // Reload current module to apply localized strings where needed
        if let current = currentModule {
            loadModule(current)
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - App Delegate

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private let dependencyContainer = DependencyContainer.shared
    private var appShell: MainShellViewController?
    private var moduleCoordinator: ModuleCoordinator?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        // Theme initialization
        let palette = ThemePalette(primaryColor: .systemBlue, secondaryColor: .systemGray)
        ThemeManager.shared.initialize(with: palette)

        // Localization initialization
        LocalizationManager.shared.loadBaseLanguageFromResources()
        // Apply initial language to the Localized bundle
        Localized.setLanguage(LocalizationManager.shared.currentLanguage)
        LocalizationManager.shared.applyTranslations()

        // DI registrations
        registerDependencies()

        // Launch screen
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = LaunchScreenViewController()
        window?.makeKeyAndVisible()

        // Prepare shell and coordinator, then start initial module
        setupRootShell()

        // Start initial module after shell is ready
        moduleCoordinator?.startInitialModule()

        return true
    }

    private func registerDependencies() {
        // Repositories
        dependencyContainer.register(ExpenseRepo.self) { ExpenseRepoImpl() }
        dependencyContainer.register(OrdersRepo.self) { OrdersRepoImpl() }
        dependencyContainer.register(UsersRepo.self) { UsersRepoImpl() }
        dependencyContainer.register(ProductsRepo.self) { ProductsRepoImpl() }
        dependencyContainer.register(MasterCategoriesRepo.self) { MasterCategoriesRepoImpl() }
        dependencyContainer.register(VendorsRepo.self) { VendorsRepoImpl() }
        dependencyContainer.register(ThirdCategoriesRepo.self) { ThirdCategoriesRepoImpl() }

        // Mapper
        dependencyContainer.register(FillEntityMapper.self) { FillEntityMapperImpl() }

        // Auth
        dependencyContainer.register(AuthService.self) { AuthServiceImpl() }
    }

    private func setupRootShell() {
        let shell = MainShellViewController()
        self.appShell = shell
        self.window?.rootViewController = shell
        self.window?.makeKeyAndVisible()

        // Coordinator
        let coordinator = ModuleCoordinator(container: dependencyContainer, shell: shell)
        self.moduleCoordinator = coordinator

        // Localization change listener
        NotificationCenter.default.addObserver(self, selector: #selector(handleLocalizationChange), name: .LocalizationDidChange, object: nil)
    }

    @objc private func handleLocalizationChange() {
        // Propagate localization changes globally when requested
        if let coordinator = moduleCoordinator {
            coordinator.currentModule.map { coordinator.loadModule($0) }
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Lifecycle forwarders (placeholders for potential real logic)

    func applicationWillTerminate(_ application: UIApplication) {
        ThemeManager.shared.resetToDefaults()
        LocalizationManager.shared.applyTranslations()
    }

    func applicationWillResignActive(_ application: UIApplication) {
        // Potentially pause theme/locale observers if needed
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // Persist any needed state
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        // Prepare to resume
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        // Refresh UI if needed
    }
}

// MARK: - Concrete Repository Implementations (Minimal)

class ExpenseRepoImpl: ExpenseRepo {
    func getAllExpenses() -> [String] { [] }
}
class OrdersRepoImpl: OrdersRepo { }
class UsersRepoImpl: UsersRepo { }
class ProductsRepoImpl: ProductsRepo { }
class MasterCategoriesRepoImpl: MasterCategoriesRepo { }
class VendorsRepoImpl: VendorsRepo { }
class ThirdCategoriesRepoImpl: ThirdCategoriesRepo { }

// MARK: - Fill Entity Mapper Implementation

class FillEntityMapperImpl: FillEntityMapper {
    func map<T>(_ entity: Any) -> T? { nil }
}