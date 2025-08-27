import UIKit

class FormStartViewController: UIViewController {
    private var role: String
    weak private var loginController: UIViewController?

    init(role: String, loginController: UIViewController) {
        self.role = role
        self.loginController = loginController
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.role = ""
        self.loginController = nil
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.numberOfLines = 0
        titleLabel.textAlignment = .center
        titleLabel.font = UIFont.systemFont(ofSize: 28, weight: .semibold)
        titleLabel.text = dashboardTitle(for: role)
        view.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16)
        ])

        if navigationController != nil {
            let logoutButton = UIBarButtonItem(title: NSLocalizedString("Logout", comment: "Logout button"),
                                               style: .plain, target: self, action: #selector(logoutTapped))
            navigationItem.rightBarButtonItem = logoutButton
        } else {
            let logoutInView = UIButton(type: .system)
            logoutInView.translatesAutoresizingMaskIntoConstraints = false
            logoutInView.setTitle(NSLocalizedString("Logout", comment: "Logout button"), for: .normal)
            logoutInView.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
            view.addSubview(logoutInView)
            NSLayoutConstraint.activate([
                logoutInView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
                logoutInView.centerXAnchor.constraint(equalTo: view.centerXAnchor)
            ])
        }
    }

    private func dashboardTitle(for role: String) -> String {
        switch role.lowercased() {
        case "admin":
            return NSLocalizedString("AdminDashboard", comment: "Admin dashboard title")
        case "cashier":
            return NSLocalizedString("CashierDashboard", comment: "Cashier dashboard title")
        case "salesman":
            return NSLocalizedString("SalesmanDashboard", comment: "Salesman dashboard title")
        default:
            return NSLocalizedString("Dashboard", comment: "Dashboard title")
        }
    }

    @objc private func logoutTapped() {
        performLogout()
    }

    private func performLogout() {
        guard let loginVC = loginController else { return }
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController = loginVC
            window.makeKeyAndVisible()
        } else {
            self.present(loginVC, animated: true, completion: nil)
        }
    }

    deinit {
        // cleanup if needed
    }
}