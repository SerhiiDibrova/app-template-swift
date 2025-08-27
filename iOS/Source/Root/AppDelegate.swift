package ios.app

import UIKit

class ServiceLocator {
    static let shared = ServiceLocator()
    private init() {}

    private var registrations: [String: Any] = [:]

    func register<Service>(_ type: Service.Type, service: Service) {
        let key = String(describing: type)
        registrations[key] = service
    }

    func resolve<Service>(_ type: Service.Type) -> Service? {
        let key = String(describing: type)
        return registrations[key] as? Service
    }
}

protocol LoginDelegate: AnyObject {
    func didLoginSuccessfully()
}

protocol ThemeService {
    func applyTheme()
}

class ThemeManager {
    static func applyTheme() {
        if #available(iOS 13.0, *) {
            let navBarAppearance = UINavigationBarAppearance()
            navBarAppearance.configureWithOpaqueBackground()
            navBarAppearance.backgroundColor = UIColor.systemBlue
            navBarAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
            UINavigationBar.appearance().standardAppearance = navBarAppearance
            UINavigationBar.appearance().scrollEdgeAppearance = navBarAppearance
            UINavigationBar.appearance().tintColor = .white
        } else {
            UINavigationBar.appearance().barTintColor = UIColor.systemBlue
            UINavigationBar.appearance().tintColor = UIColor.white
        }
    }
}

class DefaultThemeService: ThemeService {
    func applyTheme() {
        ThemeManager.applyTheme()
    }
}

protocol DashboardService {
    func loadInitialData()
}

class DefaultDashboardService: DashboardService {
    func loadInitialData() {
        // Placeholder for initial data loading logic
    }
}

class LoginViewController: UIViewController {
    weak var loginDelegate: LoginDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        let button = UIButton(type: .system)
        button.setTitle("Login", for: .normal)
        button.addTarget(self, action: #selector(handleLogin), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = "Please log in"
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(label)
        view.addSubview(button)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            button.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 20)
        ])
    }

    @objc private func handleLogin() {
        loginDelegate?.didLoginSuccessfully()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        if #available(iOS 13.0, *) {
            return .darkContent
        } else {
            return .default
        }
    }
}

class MainContainerViewController: UIViewController {
    private let locator: ServiceLocator

    init(locator: ServiceLocator) {
        self.locator = locator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        setupUI()
    }

    private func setupUI() {
        let label = UILabel()
        label.text = "Main Container - Post Authentication Content"
        label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        if #available(iOS 13.0, *) {
            return .darkContent
        } else {
            return .default
        }
    }
}

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate, LoginDelegate {
    var window: UIWindow?
    private let serviceLocator = ServiceLocator.shared

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        // DI initialization
        serviceLocator.register(ThemeService.self, service: DefaultThemeService())
        serviceLocator.register(DashboardService.self, service: DefaultDashboardService())

        // Apply global theme
        serviceLocator.resolve(ThemeService.self)?.applyTheme()

        // Initial root: Login within a navigation controller
        let loginVC = LoginViewController()
        loginVC.loginDelegate = self

        let navController = UINavigationController(rootViewController: loginVC)
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = navController
        window?.makeKeyAndVisible()

        return true
    }

    func didLoginSuccessfully() {
        showMainContainer()
    }

    private func showMainContainer() {
        let mainContainer = MainContainerViewController(locator: serviceLocator)
        let mainNav = UINavigationController(rootViewController: mainContainer)

        if let window = window {
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {
                window.rootViewController = mainNav
            }, completion: { _ in
                mainNav.view.setNeedsLayout()
            })
        } else {
            NotificationCenter.default.post(name: NSNotification.Name("AppRootChangeToMainContainer"), object: mainNav)
        }
    }

    static func rootForLogin() -> UINavigationController {
        let loginVC = LoginViewController()
        // loginDelegate to be set by the host (SceneDelegate) when appropriate
        return UINavigationController(rootViewController: loginVC)
    }
}