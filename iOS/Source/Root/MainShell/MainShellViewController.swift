package MainShell
import UIKit
import Combine

protocol SessionManager {
    func logout(completion: @escaping () -> Void)
    var sessionPublisher: AnyPublisher<UserSession, Never> { get }
}

protocol LoginCoordinator {
    func navigateToLogin()
}

enum Permission: String, Hashable {
    case viewSales
    case viewInventory
    case viewReports
}

struct UserSession {
    let userId: String
    let username: String
    let permissions: Set<Permission>
}

class KPIView: UIView {
    init(title: String) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = UIColor.systemBlue.withAlphaComponent(0.9)
        layer.cornerRadius = 8
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = title
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: centerXAnchor),
            label.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class DataModuleView: UIView {
    init(title: String) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = UIColor.systemGray5
        layer.cornerRadius = 8
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = title
        label.textColor = .label
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            label.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        // Provide a basic height to ensure consistent layout
        heightAnchor.constraint(equalToConstant: 120).isActive = true
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class MainShellViewController: UIViewController {
    private var currentSession: UserSession
    private let sessionManager: SessionManager
    private let loginCoordinator: LoginCoordinator
    
    private var cancellables = Set<AnyCancellable>()
    
    // UI
    private let headerLabel = UILabel()
    private let logoutButton = UIButton(type: .system)
    private let kpiStack = UIStackView()
    private let modulesStack = UIStackView()
    private let mainStack = UIStackView()
    
    init(session: UserSession,
         sessionManager: SessionManager,
         loginCoordinator: LoginCoordinator) {
        self.currentSession = session
        self.sessionManager = sessionManager
        self.loginCoordinator = loginCoordinator
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        setupBindings()
        renderModules(for: currentSession)
    }
    
    private func setupUI() {
        // Main vertical stack
        mainStack.axis = .vertical
        mainStack.alignment = .fill
        mainStack.distribution = .fill
        mainStack.spacing = 12
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainStack)
        
        // Header
        headerLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        headerLabel.textColor = .label
        headerLabel.text = "Welcome, \(currentSession.username)"
        
        logoutButton.setTitle("Logout", for: .normal)
        logoutButton.addTarget(self, action: #selector(onLogout), for: .touchUpInside)
        
        let headerStack = UIStackView(arrangedSubviews: [headerLabel, logoutButton])
        headerStack.axis = .horizontal
        headerStack.alignment = .center
        headerStack.distribution = .equalSpacing
        headerStack.translatesAutoresizingMaskIntoConstraints = false
        mainStack.addArrangedSubview(headerStack)
        
        // KPI stack
        kpiStack.axis = .horizontal
        kpiStack.alignment = .fill
        kpiStack.distribution = .fillEqually
        kpiStack.spacing = 12
        kpiStack.translatesAutoresizingMaskIntoConstraints = false
        mainStack.addArrangedSubview(kpiStack)
        
        // Modules stack
        modulesStack.axis = .vertical
        modulesStack.alignment = .fill
        modulesStack.distribution = .fill
        modulesStack.spacing = 12
        modulesStack.translatesAutoresizingMaskIntoConstraints = false
        mainStack.addArrangedSubview(modulesStack)
        
        // KPI placeholders
        let kpis = ["Revenue", "Active Users", "Orders", "Conversion"]
        for title in kpis {
            let kpiView = KPIView(title: title)
            kpiStack.addArrangedSubview(kpiView)
            kpiView.heightAnchor.constraint(equalToConstant: 100).isActive = true
        }
        
        // Layout constraints
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            mainStack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }
    
    private func setupBindings() {
        sessionManager.sessionPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newSession in
                self?.currentSession = newSession
                self?.updateUI(for: newSession)
            }
            .store(in: &cancellables)
    }
    
    private func updateUI(for session: UserSession) {
        headerLabel.text = "Welcome, \(session.username)"
        renderModules(for: session)
    }
    
    private func renderModules(for session: UserSession) {
        // Clear existing module views
        modulesStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        // Rebuild based on permissions
        if session.permissions.contains(.viewSales) {
            let salesModule = DataModuleView(title: "Sales")
            modulesStack.addArrangedSubview(salesModule)
            salesModule.heightAnchor.constraint(equalToConstant: 120).isActive = true
        }
        if session.permissions.contains(.viewInventory) {
            let inventoryModule = DataModuleView(title: "Inventory")
            modulesStack.addArrangedSubview(inventoryModule)
            inventoryModule.heightAnchor.constraint(equalToConstant: 120).isActive = true
        }
        if session.permissions.contains(.viewReports) {
            let reportsModule = DataModuleView(title: "Reports")
            modulesStack.addArrangedSubview(reportsModule)
            reportsModule.heightAnchor.constraint(equalToConstant: 120).isActive = true
        }
    }
    
    @objc private func onLogout() {
        sessionManager.logout { [weak self] in
            self?.loginCoordinator.navigateToLogin()
        }
    }
}