import UIKit

protocol IdentityRepository {
    var currentUserRole: String? { get }
}

final class MainViewController: UIViewController {
    private let role: String
    private let identityRepository: IdentityRepository?

    init(role: String, identityRepository: IdentityRepository? = nil) {
        self.role = role
        self.identityRepository = identityRepository
        super.init(nibName: nil, bundle: nil)
        self.title = NSLocalizedString("Main Screen", comment: "Main screen title")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        let displayRole = identityRepository?.currentUserRole ?? role

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = NSLocalizedString("Main Screen", comment: "Main screen title")
        titleLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        titleLabel.textAlignment = .center
        view.addSubview(titleLabel)

        let roleLabel = UILabel()
        roleLabel.translatesAutoresizingMaskIntoConstraints = false
        roleLabel.text = "\(NSLocalizedString("Role:", comment: "Label for role")) \(displayRole)"
        roleLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        roleLabel.textAlignment = .center
        view.addSubview(roleLabel)

        let subLabel = UILabel()
        subLabel.translatesAutoresizingMaskIntoConstraints = false
        subLabel.text = String(format: NSLocalizedString("This is a placeholder main screen for the %@ role.", comment: "Placeholder description with role"), displayRole)
        subLabel.font = UIFont.systemFont(ofSize: 14)
        subLabel.textColor = .secondaryLabel
        subLabel.numberOfLines = 0
        subLabel.textAlignment = .center
        view.addSubview(subLabel)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),

            roleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            roleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),

            subLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            subLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            subLabel.topAnchor.constraint(equalTo: roleLabel.bottomAnchor, constant: 18)
        ])
    }

    static func presentTwoMainViews(window: UIWindow, withIdentityRepository repo: IdentityRepository? = nil) {
        let cashierVC = MainViewController(role: "Cashier", identityRepository: repo)
        let salesmanVC = MainViewController(role: "Salesman", identityRepository: repo)

        let cashierNav = UINavigationController(rootViewController: cashierVC)
        cashierNav.tabBarItem = UITabBarItem(title: NSLocalizedString("Cashier", comment: "Tab title for Cashier"), image: UIImage(systemName: "cart"), tag: 0)

        let salesmanNav = UINavigationController(rootViewController: salesmanVC)
        salesmanNav.tabBarItem = UITabBarItem(title: NSLocalizedString("Salesman", comment: "Tab title for Salesman"), image: UIImage(systemName: "person.2"), tag: 1)

        let tabBarController = UITabBarController()
        tabBarController.viewControllers = [cashierNav, salesmanNav]

        window.rootViewController = tabBarController
        window.makeKeyAndVisible()
    }
}