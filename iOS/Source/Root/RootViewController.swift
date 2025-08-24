// package Root
import UIKit

final class RootViewController {
    static func createRootNavigationController() -> UINavigationController {
        let rootViewController = DependencyContainer.makeFormSecondCategoryViewController()
        let navigationController = UINavigationController(rootViewController: rootViewController)
        return navigationController
    }
}