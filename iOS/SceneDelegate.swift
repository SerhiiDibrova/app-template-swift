import UIKit

extension Notification.Name {
    static let bootstrapCompleted = Notification.Name("BootstrapCompleted")
}

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private weak var bootstrapController: StartViewController?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)

        let bootstrapController = StartViewController()
        self.bootstrapController = bootstrapController

        preloadResources()

        NotificationCenter.default.addObserver(self, selector: #selector(handleBootstrapCompleted(_:)), name: .bootstrapCompleted, object: bootstrapController)

        window.rootViewController = bootstrapController
        self.window = window
        window.makeKeyAndVisible()
    }

    @objc private func handleBootstrapCompleted(_ notification: Notification) {
        guard let bootstrapTarget = notification.object as? StartViewController, bootstrapTarget === self.bootstrapController else {
            return
        }

        DispatchQueue.main.async { [weak self] in
            guard let self = self, let window = self.window else { return }
            let mainVC = MainShellFactory.shared.makeMainViewController()
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {
                window.rootViewController = mainVC
            }, completion: nil)
            self.bootstrapController = nil
        }

        NotificationCenter.default.removeObserver(self, name: .bootstrapCompleted, object: bootstrapTarget)
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        if let bootstrap = self.bootstrapController {
            NotificationCenter.default.removeObserver(self, name: .bootstrapCompleted, object: bootstrap)
        }
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
    }

    func sceneWillResignActive(_ scene: UIScene) {
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
    }

    private func preloadResources() {
        _ = Locale.current
        _ = UIImage(named: "BootstrapSplash")
    }

    deinit {
        if let bootstrap = self.bootstrapController {
            NotificationCenter.default.removeObserver(self, name: .bootstrapCompleted, object: bootstrap)
        }
        NotificationCenter.default.removeObserver(self)
    }
}