import UIKit

protocol ThirdCategoryCoordinatorDelegate: AnyObject {
    func thirdCategoryCoordinator(_ coordinator: ThirdCategoryCoordinator, didFinishWithUpdate updated: Bool)
}

protocol ThirdCategoryDetailViewControllerDelegate: AnyObject {
    func thirdCategoryDetailViewControllerDidFinish(_ controller: ThirdCategoryDetailViewController, updated: Bool)
}

class ThirdCategoryCoordinator: NSObject, ThirdCategoryDetailViewControllerDelegate {
    private let navigationController: UINavigationController
    weak var delegate: ThirdCategoryCoordinatorDelegate?

    init(navigationController: UINavigationController, delegate: ThirdCategoryCoordinatorDelegate? = nil) {
        self.navigationController = navigationController
        self.delegate = delegate
        super.init()
    }

    func start() {
        let listVC = ThirdCategoryListViewController()
        listVC.coordinator = self
        navigationController.setViewControllers([listVC], animated: false)
    }

    func showAddThirdCategory() {
        let detailVC = ThirdCategoryDetailViewController()
        detailVC.delegate = self
        detailVC.isNew = true
        navigationController.pushViewController(detailVC, animated: true)
    }

    func showEditThirdCategory(item: ThirdCategory) {
        let detailVC = ThirdCategoryDetailViewController()
        detailVC.delegate = self
        detailVC.isNew = false
        detailVC.item = item
        navigationController.pushViewController(detailVC, animated: true)
    }

    func thirdCategoryDetailViewControllerDidFinish(_ controller: ThirdCategoryDetailViewController, updated: Bool) {
        navigationController.popViewController(animated: true)
        delegate?.thirdCategoryCoordinator(self, didFinishWithUpdate: updated)
    }
}