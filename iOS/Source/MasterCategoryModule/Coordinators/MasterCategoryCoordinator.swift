package MasterCategoryModule

import UIKit

protocol MasterCategoryCoordinator {
    func start(from viewController: UIViewController)
    func presentAddProductFlow(from: UIViewController, onCompletion: @escaping () -> Void)
    func presentAddMainCategoryFlow(from: UIViewController, onCompletion: @escaping () -> Void)
    func presentAddVendorFlow(from: UIViewController, onCompletion: @escaping () -> Void)
    func presentAddBrandCategoryFlow(from: UIViewController, onCompletion: @escaping () -> Void)
    func presentAddSecondCategoryFlow(from: UIViewController, onCompletion: @escaping () -> Void)
    func presentAddThirdCategoryFlow(from: UIViewController, onCompletion: @escaping () -> Void)
}

protocol MasterCategoryFlow {
    var onCompletion: (() -> Void)? { get set }
}

typealias MasterCategoryFlowController = UIViewController & MasterCategoryFlow

protocol DependencyContainer {
    func makeAddProductFlowController() -> MasterCategoryFlowController
    func makeAddMainCategoryFlowController() -> MasterCategoryFlowController
    func makeAddVendorFlowController() -> MasterCategoryFlowController
    func makeAddBrandCategoryFlowController() -> MasterCategoryFlowController
    func makeAddSecondCategoryFlowController() -> MasterCategoryFlowController
    func makeAddThirdCategoryFlowController() -> MasterCategoryFlowController
}

final class MasterCategoryCoordinatorImpl: MasterCategoryCoordinator {
    private let container: DependencyContainer
    private weak var presentingViewController: UIViewController?

    init(container: DependencyContainer) {
        self.container = container
    }

    func start(from viewController: UIViewController) {
        self.presentingViewController = viewController
    }

    func presentAddProductFlow(from: UIViewController, onCompletion: @escaping () -> Void) {
        let flow = container.makeAddProductFlowController()
        flow.onCompletion = onCompletion
        present(flow, from: from)
    }

    func presentAddMainCategoryFlow(from: UIViewController, onCompletion: @escaping () -> Void) {
        let flow = container.makeAddMainCategoryFlowController()
        flow.onCompletion = onCompletion
        present(flow, from: from)
    }

    func presentAddVendorFlow(from: UIViewController, onCompletion: @escaping () -> Void) {
        let flow = container.makeAddVendorFlowController()
        flow.onCompletion = onCompletion
        present(flow, from: from)
    }

    func presentAddBrandCategoryFlow(from: UIViewController, onCompletion: @escaping () -> Void) {
        let flow = container.makeAddBrandCategoryFlowController()
        flow.onCompletion = onCompletion
        present(flow, from: from)
    }

    func presentAddSecondCategoryFlow(from: UIViewController, onCompletion: @escaping () -> Void) {
        let flow = container.makeAddSecondCategoryFlowController()
        flow.onCompletion = onCompletion
        present(flow, from: from)
    }

    func presentAddThirdCategoryFlow(from: UIViewController, onCompletion: @escaping () -> Void) {
        let flow = container.makeAddThirdCategoryFlowController()
        flow.onCompletion = onCompletion
        present(flow, from: from)
    }

    private func present(_ flow: MasterCategoryFlowController, from: UIViewController) {
        flow.modalPresentationStyle = .automatic
        if let nav = from.navigationController {
            if nav.topViewController === from {
                nav.pushViewController(flow, animated: true)
            } else {
                from.present(flow, animated: true, completion: nil)
            }
        } else {
            from.present(flow, animated: true, completion: nil)
        }
    }
}