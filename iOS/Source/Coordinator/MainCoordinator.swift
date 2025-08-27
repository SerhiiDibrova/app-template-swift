package MainCoordinator
import UIKit

extension Notification.Name {
    static let localeDidChange = Notification.Name("MainCoordinatorLocaleDidChange")
}

protocol Coordinating: AnyObject {
    var coordinator: Coordinating? { get set }
    func presentMainContainer(from source: UIViewController)
    func presentLoginScreen()
}

final class MainCoordinator: Coordinating {
    private weak var window: UIWindow?

    init(window: UIWindow? = nil) {
        self.window = window
    }

    func presentMainContainer(from source: UIViewController) {
        let mainContainer = MainContainerViewController()
        if var coordinating = mainContainer as? Coordinating {
            coordinating.coordinator = self
        }
        let navigationController = UINavigationController(rootViewController: mainContainer)

        if let existingWindow = self.window {
            existingWindow.rootViewController = navigationController
            existingWindow.makeKeyAndVisible()
        } else if let windowScene = source.view.window?.windowScene {
            let newWindow = UIWindow(windowScene: windowScene)
            newWindow.rootViewController = navigationController
            newWindow.makeKeyAndVisible()
            self.window = newWindow
        } else {
            let newWindow = UIWindow(frame: UIScreen.main.bounds)
            newWindow.rootViewController = navigationController
            newWindow.makeKeyAndVisible()
            self.window = newWindow
        }
    }

    func presentLoginScreen() {
        let loginViewController = LoginViewController()
        if var coordinating = loginViewController as? Coordinating {
            coordinating.coordinator = self
        }
        let navigationController = UINavigationController(rootViewController: loginViewController)

        if let window = self.window {
            window.rootViewController = navigationController
            window.makeKeyAndVisible()
        } else if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let w = windowScene.windows.first {
            w.rootViewController = navigationController
            w.makeKeyAndVisible()
            self.window = w
        } else if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            let newWindow = UIWindow(windowScene: windowScene)
            newWindow.rootViewController = navigationController
            newWindow.makeKeyAndVisible()
            self.window = newWindow
        } else {
            let newWindow = UIWindow(frame: UIScreen.main.bounds)
            newWindow.rootViewController = navigationController
            newWindow.makeKeyAndVisible()
            self.window = newWindow
        }
    }

    func notifyLocaleDidChange(localeIdentifier: String = Locale.current.identifier) {
        NotificationCenter.default.post(name: .localeDidChange, object: self, userInfo: ["locale": localeIdentifier])
    }
}