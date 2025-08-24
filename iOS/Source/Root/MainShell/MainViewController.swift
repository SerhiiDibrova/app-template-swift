import UIKit

struct DashboardViewModel {
    let title: String
    let items: [String]
}

protocol StartupContext {
    var hasCompletedBootstrap: Bool { get }
    func markBootstrapComplete()
}

protocol Repositories {
    func fetchInitialDatasets(completion: @escaping ([String: Any]) -> Void)
}

protocol DataMapper {
    func mapDashboardData(_ data: [String: Any]) -> DashboardViewModel
}

protocol AppCoordinator {
    func showDashboard(with viewModel: DashboardViewModel)
    func showMasters()
    func showReports()
    func start()
}

class MainViewController: UIViewController {
    private let startupContext: StartupContext
    private let repositories: Repositories
    private let mapper: DataMapper
    private let coordinator: AppCoordinator

    private var initialDashboardViewModel: DashboardViewModel?

    private let dashboardButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Dashboard", for: .normal)
        return button
    }()

    private let mastersButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Masters", for: .normal)
        return button
    }()

    private let reportsButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Reports", for: .normal)
        return button
    }()

    init(startupContext: StartupContext, repositories: Repositories, mapper: DataMapper, coordinator: AppCoordinator) {
        self.startupContext = startupContext
        self.repositories = repositories
        self.mapper = mapper
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        bootstrapIfNeeded()
    }

    private func setupUI() {
        view.addSubview(dashboardButton)
        view.addSubview(mastersButton)
        view.addSubview(reportsButton)

        dashboardButton.addTarget(self, action: #selector(didTapDashboard), for: .touchUpInside)
        mastersButton.addTarget(self, action: #selector(didTapMasters), for: .touchUpInside)
        reportsButton.addTarget(self, action: #selector(didTapReports), for: .touchUpInside)

        NSLayoutConstraint.activate([
            dashboardButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dashboardButton.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),

            mastersButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            mastersButton.topAnchor.constraint(equalTo: dashboardButton.bottomAnchor, constant: 16),

            reportsButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            reportsButton.topAnchor.constraint(equalTo: mastersButton.bottomAnchor, constant: 16)
        ])
    }

    @objc private func didTapDashboard() {
        let viewModel = initialDashboardViewModel ?? mapper.mapDashboardData([:])
        coordinator.showDashboard(with: viewModel)
    }

    @objc private func didTapMasters() {
        coordinator.showMasters()
    }

    @objc private func didTapReports() {
        coordinator.showReports()
    }

    private func bootstrapIfNeeded() {
        if !startupContext.hasCompletedBootstrap {
            startupContext.markBootstrapComplete()
            repositories.fetchInitialDatasets { [weak self] data in
                guard let self = self else { return }
                let vm = self.mapper.mapDashboardData(data)
                self.initialDashboardViewModel = vm
                self.coordinator.start()
            }
        } else {
            // Bootstrap already completed; main shell takes control via AppCoordinator
        }
    }
}