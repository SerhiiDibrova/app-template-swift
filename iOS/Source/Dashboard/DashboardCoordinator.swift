import UIKit

final class DashboardCoordinator: Coordinator {

    private var navigationController: UINavigationController
    private var childCoordinators: [Coordinator] = []
    private let dependencies: Dependencies

    struct Dependencies {
        let repository: DashboardRepository
        let mapper: DashboardMapper
    }

    init(navigationController: UINavigationController,
         repository: DashboardRepository,
         mapper: DashboardMapper) {
        self.navigationController = navigationController
        self.dependencies = Dependencies(repository: repository, mapper: mapper)
    }

    func start() {
        let viewModel = DashboardViewModel(repository: dependencies.repository,
                                         mapper: dependencies.mapper)
        let dashboardViewController = DashboardViewController(viewModel: viewModel)
        dashboardViewController.title = NSLocalizedString("Dashboard", comment: "Dashboard screen")
        navigationController.setViewControllers([dashboardViewController], animated: false)
    }

    func showFormDashboard() {
        let formDashboardVC = FormDashboardViewController()
        formDashboardVC.modalPresentationStyle = .fullScreen
        navigationController.present(formDashboardVC, animated: true, completion: nil)
    }

    func didTapKPI(_ kpi: KPI) {
        let kpiDetailVC = KPIDetailViewController(kpi: kpi)
        navigationController.pushViewController(kpiDetailVC, animated: true)
    }

    func didSelectRecentActivity(_ activity: RecentActivity) {
        let activityDetailVC = ActivityDetailViewController(activity: activity)
        navigationController.pushViewController(activityDetailVC, animated: true)
    }

    // Lifecycle management helpers
    func finish() {
        navigationController.popToRootViewController(animated: true)
    }

    // Child coordinator management
    func addChild(_ child: Coordinator) {
        childCoordinators.append(child)
    }

    func removeChild(_ child: Coordinator) {
        childCoordinators.removeAll { $0 === child }
    }
}