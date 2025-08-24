import UIKit

protocol FinalPojectCoordinatorProtocol: AnyObject {
    func start(from viewController: UIViewController)
    func finish(animated: Bool, completion: (() -> Void)?)
}

final class FinalPojectCoordinator: FinalPojectCoordinatorProtocol {
    private weak var presentingViewController: UIViewController?
    private var presentedController: UIViewController?
    private let formMakeSaleViewControllerFactory: () -> FinalPojectFormMakeSaleViewController

    init(formMakeSaleViewControllerFactory: @escaping () -> FinalPojectFormMakeSaleViewController = { FinalPojectFormMakeSaleViewController() }) {
        self.formMakeSaleViewControllerFactory = formMakeSaleViewControllerFactory
    }

    func start(from viewController: UIViewController) {
        presentingViewController = viewController
        let formVC = formMakeSaleViewControllerFactory()
        formVC.modalPresentationStyle = .fullScreen
        viewController.present(formVC, animated: true, completion: nil)
        presentedController = formVC
    }

    func finish(animated: Bool, completion: (() -> Void)?) {
        if let presented = presentedController {
            presented.dismiss(animated: animated, completion: completion)
            presentedController = nil
            presentingViewController = nil
        } else {
            completion?()
        }
    }
}