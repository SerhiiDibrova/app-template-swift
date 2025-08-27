package MainContainer
import UIKit

enum ActiveSection: Int {
    case dashboard = 0
    case exp
    case orders
    case logout
}

extension Notification.Name {
    static let localizationChanged = Notification.Name("LocalizationChanged")
}

class LeftMenuView: UIView {

    private let indicator = UIView()
    private var indicatorTopConstraint: NSLayoutConstraint!

    private let buttonDashboard = UIButton(type: .system)
    private let buttonExp = UIButton(type: .system)
    private let buttonOrders = UIButton(type: .system)
    private let buttonLogout = UIButton(type: .system)

    var onMenuItemSelected: ((ActiveSection) -> Void)?
    private(set) var currentSection: ActiveSection = .dashboard

    private let buttonHeight: CGFloat = 60.0

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = UIColor(white: 0.12, alpha: 1.0)
        isAccessibilityElement = true
        accessibilityLabel = "Left Menu"

        setupIndicator()
        setupButtons()
        setupLayout()
    }

    private func setupIndicator() {
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.backgroundColor = UIColor.systemBlue
        indicator.layer.cornerRadius = 3.0
        addSubview(indicator)

        indicator.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8).isActive = true
        indicator.widthAnchor.constraint(equalToConstant: 6).isActive = true
        indicator.heightAnchor.constraint(equalToConstant: 40).isActive = true
        indicatorTopConstraint = indicator.topAnchor.constraint(equalTo: topAnchor, constant: 40)
        indicatorTopConstraint.isActive = true
    }

    private func setupButtons() {
        buttonDashboard.translatesAutoresizingMaskIntoConstraints = false
        buttonExp.translatesAutoresizingMaskIntoConstraints = false
        buttonOrders.translatesAutoresizingMaskIntoConstraints = false
        buttonLogout.translatesAutoresizingMaskIntoConstraints = false

        buttonDashboard.setTitle(NSLocalizedString("Dashboard", comment: ""), for: .normal)
        buttonExp.setTitle(NSLocalizedString("Exp", comment: ""), for: .normal)
        buttonOrders.setTitle(NSLocalizedString("Orders", comment: ""), for: .normal)
        buttonLogout.setTitle(NSLocalizedString("Logout", comment: ""), for: .normal)

        [buttonDashboard, buttonExp, buttonOrders, buttonLogout].forEach { btn in
            btn.setTitleColor(.white, for: .normal)
            btn.contentHorizontalAlignment = .left
            btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .regular)
            btn.addTarget(self, action: #selector(menuItemTapped(_:)), for: .touchUpInside)
        }

        buttonDashboard.tag = ActiveSection.dashboard.rawValue
        buttonExp.tag = ActiveSection.exp.rawValue
        buttonOrders.tag = ActiveSection.orders.rawValue
        buttonLogout.tag = ActiveSection.logout.rawValue

        layer.cornerRadius = 0
    }

    private func setupLayout() {
        let stackView = UIStackView(arrangedSubviews: [buttonDashboard, buttonExp, buttonOrders, buttonLogout])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
        stackView.spacing = 0
        addSubview(stackView)

        stackView.leadingAnchor.constraint(equalTo: indicator.trailingAnchor, constant: 12).isActive = true
        stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12).isActive = true
        stackView.topAnchor.constraint(equalTo: topAnchor, constant: 40).isActive = true
        stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -40).isActive = true
    }

    @objc private func menuItemTapped(_ sender: UIButton) {
        guard let section = ActiveSection(rawValue: sender.tag) else { return }
        currentSection = section
        updateButtonHighlights()
        onMenuItemSelected?(section)
        moveIndicator(to: section)
    }

    func setActiveSection(_ section: ActiveSection) {
        currentSection = section
        updateButtonHighlights()
        moveIndicator(to: section)
    }

    func updateButtonHighlights() {
        let selectedColor = UIColor(white: 0.2, alpha: 1.0)
        let normalColor = UIColor.clear

        buttonDashboard.backgroundColor = (currentSection == .dashboard) ? selectedColor : normalColor
        buttonExp.backgroundColor = (currentSection == .exp) ? selectedColor : normalColor
        buttonOrders.backgroundColor = (currentSection == .orders) ? selectedColor : normalColor
        buttonLogout.backgroundColor = (currentSection == .logout) ? selectedColor : normalColor
    }

    func moveIndicator(to section: ActiveSection) {
        let targetButton: UIButton
        switch section {
        case .dashboard:
            targetButton = buttonDashboard
        case .exp:
            targetButton = buttonExp
        case .orders:
            targetButton = buttonOrders
        case .logout:
            targetButton = buttonLogout
        }

        let buttonCenterInSelf = targetButton.convert(targetButton.center, to: self)
        let indicatorHeight = indicator.bounds.height
        let newTop = buttonCenterInSelf.y - indicatorHeight / 2.0

        indicatorTopConstraint.constant = newTop
        UIView.animate(withDuration: 0.25, animations: {
            self.layoutIfNeeded()
        })
    }

    func reloadLocalizedTitles() {
        buttonDashboard.setTitle(NSLocalizedString("Dashboard", comment: ""), for: .normal)
        buttonExp.setTitle(NSLocalizedString("Exp", comment: ""), for: .normal)
        buttonOrders.setTitle(NSLocalizedString("Orders", comment: ""), for: .normal)
        buttonLogout.setTitle(NSLocalizedString("Logout", comment: ""), for: .normal)
    }
}

class DashboardViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        accessibilityLabel = "Dashboard View"
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = NSLocalizedString("Dashboard Content", comment: "")
        label.textColor = .label
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

class ExpViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        accessibilityLabel = "Exp View"
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = NSLocalizedString("Exp Content", comment: "")
        label.textColor = .label
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

class OrdersViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        accessibilityLabel = "Orders View"
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = NSLocalizedString("Orders Content", comment: "")
        label.textColor = .label
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

class LoginViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        accessibilityLabel = "Login Screen"
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = NSLocalizedString("Please login", comment: "")
        label.textColor = .label
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

class AuthManager {
    static let shared = AuthManager()
    func logout(completion: @escaping () -> Void) {
        DispatchQueue.main.async {
            completion()
        }
    }
}

class MainCoordinator {
    static let shared = MainCoordinator()

    func presentLoginScreenAsRoot() {
        let loginVC = LoginViewController()
        if let foregroundScene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
           let window = foregroundScene.windows.first {
            window.rootViewController = loginVC
            window.makeKeyAndVisible()
            return
        }

        if let window = UIApplication.shared.windows.first {
            window.rootViewController = loginVC
            window.makeKeyAndVisible()
        }
    }
}

class MainContainerViewController: UIViewController {

    private let leftMenuWidth: CGFloat = 260.0
    private var leftMenuView: LeftMenuView!
    private var contentHostView: UIView!

    private var contentNavController: UINavigationController!

    private var dashboardVC: DashboardViewController?
    private var expVC: ExpViewController?
    private var ordersVC: OrdersViewController?

    private var currentActiveSection: ActiveSection = .dashboard
    private var didLayoutInitially = false

    var coordinator: MainCoordinator?

    init(coordinator: MainCoordinator? = MainCoordinator.shared) {
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.coordinator = MainCoordinator.shared
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        setupSubviews()
        setupLocalizationObserver()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if !didLayoutInitially {
            didLayoutInitially = true
            setActiveSection(.dashboard)
            // Ensure indicator aligns after layout
            leftMenuView.setActiveSection(.dashboard)
        }
    }

    private func setupSubviews() {
        leftMenuView = LeftMenuView()
        leftMenuView.translatesAutoresizingMaskIntoConstraints = false
        leftMenuView.onMenuItemSelected = { [weak self] section in
            self?.handleMenuSelection(section)
        }
        view.addSubview(leftMenuView)

        contentHostView = UIView()
        contentHostView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(contentHostView)

        NSLayoutConstraint.activate([
            leftMenuView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            leftMenuView.topAnchor.constraint(equalTo: view.topAnchor),
            leftMenuView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            leftMenuView.widthAnchor.constraint(equalToConstant: leftMenuWidth),

            contentHostView.leadingAnchor.constraint(equalTo: leftMenuView.trailingAnchor),
            contentHostView.topAnchor.constraint(equalTo: view.topAnchor),
            contentHostView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentHostView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        contentNavController = UINavigationController()
        contentNavController.view.translatesAutoresizingMaskIntoConstraints = false
        addChild(contentNavController)
        contentHostView.addSubview(contentNavController.view)
        contentNavController.didMove(toParent: self)

        NSLayoutConstraint.activate([
            contentNavController.view.leadingAnchor.constraint(equalTo: contentHostView.leadingAnchor),
            contentNavController.view.topAnchor.constraint(equalTo: contentHostView.topAnchor),
            contentNavController.view.bottomAnchor.constraint(equalTo: contentHostView.bottomAnchor),
            contentNavController.view.trailingAnchor.constraint(equalTo: contentHostView.trailingAnchor)
        ])

        contentNavController.view.accessibilityLabel = "Content Area"
        leftMenuView.isAccessibilityElement = true
        leftMenuView.accessibilityLabel = "Left Menu"
    }

    private func setupLocalizationObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(localizationDidChange), name: .localizationChanged, object: nil)
    }

    @objc private func localizationDidChange() {
        leftMenuView.reloadLocalizedTitles()
    }

    private func handleMenuSelection(_ section: ActiveSection) {
        switch section {
        case .dashboard, .exp, .orders:
            setActiveSection(section)
        case .logout:
            performLogout()
        }
    }

    func setActiveSection(_ section: ActiveSection) {
        guard section != currentActiveSection else { return }
        currentActiveSection = section

        let vc: UIViewController
        switch section {
        case .dashboard:
            vc = getDashboardVC()
        case .exp:
            vc = getExpVC()
        case .orders:
            vc = getOrdersVC()
        case .logout:
            // Handled separately
            return
        }

        contentNavController.setViewControllers([vc], animated: true)
        leftMenuView.setActiveSection(section)
    }

    private func getDashboardVC() -> UIViewController {
        if let v = dashboardVC { return v } else {
            let v = DashboardViewController()
            dashboardVC = v
            return v
        }
    }

    private func getExpVC() -> UIViewController {
        if let v = expVC { return v } else {
            let v = ExpViewController()
            expVC = v
            return v
        }
    }

    private func getOrdersVC() -> UIViewController {
        if let v = ordersVC { return v } else {
            let v = OrdersViewController()
            ordersVC = v
            return v
        }
    }

    private func performLogout() {
        AuthManager.shared.logout { [weak self] in
            self?.coordinator?.presentLoginScreenAsRoot() ?? MainCoordinator.shared.presentLoginScreenAsRoot()
            // Reset active state to a neutral/default if needed
            self?.leftMenuView.setActiveSection(.dashboard)
            self?.currentActiveSection = .dashboard
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}