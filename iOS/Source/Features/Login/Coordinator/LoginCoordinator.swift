package com.example.app.login.coordinator
import UIKit

// MARK: - Models

struct UserSession {
    let userId: String
    let token: String
}

// MARK: - Session Management

final class SessionManager {
    static let shared = SessionManager()
    private init() {}
    
    var currentSession: UserSession?
}

// MARK: - Protocols for View Controllers and Flows

class LoginViewModel {
    weak var interactionHandler: LoginInteractionHandler?
}

protocol LoginViewControllerProtocol: AnyObject {
    var interactionHandler: LoginInteractionHandler? { get set }
    var viewModel: LoginViewModel? { get set }
}

typealias LoginViewControllerType = UIViewController & LoginViewControllerProtocol

protocol LoginInteractionHandler: AnyObject {
    func loginSucceeded(with session: UserSession)
    func presentForgotPasswordFlow(from loginViewController: UIViewController)
}

protocol LoginViewControllerFactory {
    func makeLoginViewController() -> LoginViewControllerType?
}

protocol MainShellFactory {
    func makeMainShellViewController(with session: UserSession) -> UIViewController
}

protocol ForgotPasswordFlow {
    func start(from: UIViewController)
}

protocol ForgotPasswordFlowFactory {
    func makeForgotPasswordFlow() -> ForgotPasswordFlow
}

// MARK: - LoginCoordinator

final class LoginCoordinator: LoginInteractionHandler {
    
    // Dependencies
    private weak var navigationController: UINavigationController?
    private let loginViewControllerFactory: LoginViewControllerFactory
    private let mainShellFactory: MainShellFactory
    private let forgotPasswordFlowFactory: ForgotPasswordFlowFactory
    
    // State
    private weak var currentLoginViewController: UIViewController?
    
    init(navigationController: UINavigationController?,
         loginViewControllerFactory: LoginViewControllerFactory,
         mainShellFactory: MainShellFactory,
         forgotPasswordFlowFactory: ForgotPasswordFlowFactory) {
        self.navigationController = navigationController
        self.loginViewControllerFactory = loginViewControllerFactory
        self.mainShellFactory = mainShellFactory
        self.forgotPasswordFlowFactory = forgotPasswordFlowFactory
    }
    
    // Localization helpers
    private var loginScreenTitle: String {
        NSLocalizedString("Login_Title", tableName: nil, bundle: .main, value: "Login", comment: "Login screen title")
    }
    
    // Present the login screen
    func presentLogin(from presentingViewController: UIViewController? = nil) {
        guard let loginVC = loginViewControllerFactory.makeLoginViewController() else { return }
        
        // Inject dependencies into the login view controller
        loginVC.interactionHandler = self
        loginVC.viewModel = LoginViewModel()
        
        // Optional: set a localized title
        loginVC.title = loginScreenTitle
        currentLoginViewController = loginVC
        
        if let nav = navigationController {
            // Push onto navigation stack if not already on stack
            if !nav.viewControllers.contains(where: { $0 === loginVC }) {
                nav.pushViewController(loginVC, animated: true)
            }
        } else if let presenting = presentingViewController {
            presenting.present(loginVC, animated: true, completion: nil)
        }
    }
    
    // MARK: - LoginInteractionHandler
    
    func loginSucceeded(with session: UserSession) {
        // Persist session as the single source of truth
        SessionManager.shared.currentSession = session
        
        // Create main shell with session
        let mainShellVC = mainShellFactory.makeMainShellViewController(with: session)
        
        // Transition to main shell
        if let nav = navigationController {
            // Replace the stack with main shell to prevent back-navigation to login
            nav.setViewControllers([mainShellVC], animated: true)
        } else if let loginVC = currentLoginViewController {
            // If loginVC was presented modally, dismiss first, then present main shell
            loginVC.dismiss(animated: true) { [weak self] in
                guard let window = self?.activeKeyWindow(),
                      let root = window.rootViewController else {
                    // Fallback to presenting on root if available
                    self?.activeKeyWindow()?.rootViewController?.present(mainShellVC, animated: true, completion: nil)
                    return
                }
                root.present(mainShellVC, animated: true, completion: nil)
            }
        } else if let window = activeKeyWindow(),
                  let root = window.rootViewController {
            root.present(mainShellVC, animated: true, completion: nil)
        } else {
            // Final fallback: set as root
            activeKeyWindow()?.rootViewController = mainShellVC
            activeKeyWindow()?.makeKeyAndVisible()
        }
        
        // Cleanup
        currentLoginViewController = nil
    }
    
    func presentForgotPasswordFlow(from loginViewController: UIViewController) {
        let flow = forgotPasswordFlowFactory.makeForgotPasswordFlow()
        flow.start(from: loginViewController)
    }
    
    // MARK: - Helpers
    
    private func activeKeyWindow() -> UIWindow? {
        if #available(iOS 13.0, *) {
            return UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap { $0.windows }
                .first { $0.isKeyWindow }
        } else {
            return UIApplication.shared.keyWindow
        }
    }
}