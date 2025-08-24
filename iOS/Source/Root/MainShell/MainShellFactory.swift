package MainShellFactory
import UIKit

public struct StartupContext {
    public let initialRoute: String?
    public let launchSource: String?
    public init(initialRoute: String? = nil, launchSource: String? = nil) {
        self.initialRoute = initialRoute
        self.launchSource = launchSource
    }
}

public protocol UserRepository {
    func fetchCurrentUser() -> User?
}

public protocol SettingsRepository {
    func fetchSettings() -> Settings?
}

public struct User {
    public let id: String
    public let name: String
    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct Settings {
    public let theme: String
    public init(theme: String) {
        self.theme = theme
    }
}

public struct UserViewModel {
    public let displayName: String
    public init(displayName: String) {
        self.displayName = displayName
    }
}

public struct RepositoriesBundle {
    public let userRepository: UserRepository
    public let settingsRepository: SettingsRepository
    public init(userRepository: UserRepository, settingsRepository: SettingsRepository) {
        self.userRepository = userRepository
        self.settingsRepository = settingsRepository
    }
}

public protocol UserViewModelMapper {
    func map(user: User?) -> UserViewModel
}

public protocol MainShell {
    var rootViewController: UIViewController { get }
}

public protocol MainShellFactoryProtocol {
    func createMainShell(
        startupContext: StartupContext,
        repositories: RepositoriesBundle,
        mapper: UserViewModelMapper,
        completion: @escaping (MainShell) -> Void
    )
}

public class MainViewController: UIViewController {
    public let startupContext: StartupContext
    public let repositories: RepositoriesBundle
    public let mapper: UserViewModelMapper
    public var userViewModel: UserViewModel?

    public init(startupContext: StartupContext, repositories: RepositoriesBundle, mapper: UserViewModelMapper) {
        self.startupContext = startupContext
        self.repositories = repositories
        self.mapper = mapper
        super.init(nibName: nil, bundle: nil)
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func prewarmData(completion: @escaping () -> Void) {
        DispatchQueue.global(qos: .utility).async {
            _ = self.repositories.userRepository.fetchCurrentUser()
            _ = self.repositories.settingsRepository.fetchSettings()
            DispatchQueue.main.async {
                completion()
            }
        }
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        let user = repositories.userRepository.fetchCurrentUser()
        self.userViewModel = mapper.map(user: user)
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = userViewModel?.displayName ?? "Guest"
        label.textAlignment = .center
        view.addSubview(label)

        let routeLabel = UILabel()
        routeLabel.translatesAutoresizingMaskIntoConstraints = false
        routeLabel.textAlignment = .center
        if let initial = startupContext.initialRoute {
            routeLabel.text = "InitialRoute: \(initial)"
        } else {
            routeLabel.text = ""
        }
        routeLabel.font = UIFont.systemFont(ofSize: 12)

        view.addSubview(routeLabel)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            routeLabel.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 8),
            routeLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
}

public final class MainViewShell: MainShell {
    public let rootViewController: UIViewController
    public init(viewController: UIViewController) {
        self.rootViewController = viewController
    }
}

public final class MainShellFactory: MainShellFactoryProtocol {
    public init() {}
    public func createMainShell(
        startupContext: StartupContext,
        repositories: RepositoriesBundle,
        mapper: UserViewModelMapper,
        completion: @escaping (MainShell) -> Void
    ) {
        let mainVC = MainViewController(startupContext: startupContext, repositories: repositories, mapper: mapper)
        mainVC.prewarmData {
            let shell = MainViewShell(viewController: mainVC)
            completion(shell)
        }
    }
}