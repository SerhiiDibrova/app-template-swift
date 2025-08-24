import UIKit
import Foundation

public protocol AuthService {
    func recoverPassword(for identifier: String, completion: @escaping (Result<Void, Error>) -> Void)
}

public protocol LocalizationManager {
    func localizedString(forKey key: String) -> String
}

public protocol ForgotPasswordFlowCoordinator: AnyObject {
    func forgotPasswordFlowDidFinish(_ flow: ForgotPasswordFlow)
    func forgotPasswordFlowDidCancel(_ flow: ForgotPasswordFlow)
}

public final class LocalizedStrings: LocalizationManager {
    public init() {}
    public func localizedString(forKey key: String) -> String {
        return NSLocalizedString(key, comment: "")
    }
}

public final class ForgotPasswordFlow {
    private weak var coordinator: ForgotPasswordFlowCoordinator?
    private weak var presentingViewController: UIViewController?
    private let authService: AuthService
    private let localization: LocalizationManager
    private var loadingAlert: UIAlertController?
    private(set) var isActive: Bool = false

    public init(presentingViewController: UIViewController?,
                authService: AuthService,
                localization: LocalizationManager,
                coordinator: ForgotPasswordFlowCoordinator) {
        self.presentingViewController = presentingViewController
        self.authService = authService
        self.localization = localization
        self.coordinator = coordinator
    }

    public func start() {
        guard !isActive, let _ = presentingViewController else { return }
        isActive = true
        if let vc = presentingViewController {
            showForgotPasswordUI(in: vc)
        }
    }

    private func showForgotPasswordUI(in viewController: UIViewController) {
        let title = localization.localizedString(forKey: "ForgotPassword_Title")
        let message = localization.localizedString(forKey: "ForgotPassword_Message")
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)

        alert.addTextField { textField in
            textField.placeholder = self.localization.localizedString(forKey: "ForgotPassword_Placeholder")
            textField.keyboardType = .emailAddress
            textField.autocapitalizationType = .none
        }

        let cancelTitle = localization.localizedString(forKey: "ForgotPassword_Cancel")
        let recoverTitle = localization.localizedString(forKey: "ForgotPassword_Recover")

        alert.addAction(UIAlertAction(title: cancelTitle, style: .cancel, handler: { [weak self] _ in
            guard let self = self else { return }
            self.isActive = false
            self.coordinator?.forgotPasswordFlowDidCancel(self)
        }))

        alert.addAction(UIAlertAction(title: recoverTitle, style: .default, handler: { [weak self] _ in
            guard let self = self else { return }
            let identifier = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if identifier.isEmpty {
                self.presentValidationError(in: viewController)
                return
            }
            self.performRecovery(for: identifier)
        }))

        DispatchQueue.main.async {
            self.presentingViewController?.present(alert, animated: true, completion: nil)
        }
    }

    private func presentValidationError(in viewController: UIViewController) {
        let message = localization.localizedString(forKey: "ForgotPassword_ValidationError")
        let title = localization.localizedString(forKey: "ForgotPassword_Error")
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let okTitle = localization.localizedString(forKey: "ForgotPassword_OK")
        alert.addAction(UIAlertAction(title: okTitle, style: .default, handler: { [weak self] _ in
            guard let self = self, let vc = self.presentingViewController else { return }
            DispatchQueue.main.async {
                self.showForgotPasswordUI(in: vc)
            }
        }))
        DispatchQueue.main.async {
            viewController.present(alert, animated: true, completion: nil)
        }
    }

    private func performRecovery(for identifier: String) {
        showLoadingIndicator()
        authService.recoverPassword(for: identifier) { [weak self] result in
            guard let self = self else { return }
            self.hideLoadingIndicator()
            switch result {
            case .success:
                let title = self.localization.localizedString(forKey: "ForgotPassword_SuccessTitle")
                let message = self.localization.localizedString(forKey: "ForgotPassword_SuccessMessage")
                let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
                let okTitle = self.localization.localizedString(forKey: "ForgotPassword_OK")
                alert.addAction(UIAlertAction(title: okTitle, style: .default, handler: { _ in
                    self.isActive = false
                    self.coordinator?.forgotPasswordFlowDidFinish(self)
                }))
                DispatchQueue.main.async {
                    if let vc = self.presentingViewController {
                        vc.present(alert, animated: true, completion: nil)
                    } else if let top = self.currentTopViewController() {
                        top.present(alert, animated: true, completion: nil)
                    }
                }
            case .failure(let error):
                self.presentError(error)
            }
        }
    }

    private func showLoadingIndicator() {
        guard let baseVC = presentingViewController else { return }
        let loadingTitle = localization.localizedString(forKey: "ForgotPassword_Loading")
        let alert = UIAlertController(title: nil, message: loadingTitle, preferredStyle: .alert)

        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.isUserInteractionEnabled = false
        indicator.startAnimating()

        alert.view.addSubview(indicator)
        NSLayoutConstraint.activate([
            indicator.centerXAnchor.constraint(equalTo: alert.view.centerXAnchor),
            indicator.bottomAnchor.constraint(equalTo: alert.view.bottomAnchor, constant: -20)
        ])

        let targetVC = topMostViewController(from: baseVC)
        DispatchQueue.main.async {
            targetVC.present(alert, animated: true, completion: nil)
        }
        loadingAlert = alert
    }

    private func hideLoadingIndicator() {
        DispatchQueue.main.async { [weak self] in
            self?.loadingAlert?.dismiss(animated: true, completion: {
                self?.loadingAlert = nil
            })
        }
    }

    private func presentError(_ error: Error) {
        let title = localization.localizedString(forKey: "ForgotPassword_ErrorTitle")
        let errorMessageKey = "ForgotPassword_ErrorMessage"
        var message = localization.localizedString(forKey: errorMessageKey)
        if message == errorMessageKey {
            message = error.localizedDescription
        }
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let okTitle = localization.localizedString(forKey: "ForgotPassword_OK")
        alert.addAction(UIAlertAction(title: okTitle, style: .default, handler: nil))
        DispatchQueue.main.async { [weak self] in
            if let vc = self?.presentingViewController {
                vc.present(alert, animated: true, completion: nil)
            } else if let top = self?.currentTopViewController() {
                top.present(alert, animated: true, completion: nil)
            }
        }
    }

    private func topMostViewController(from vc: UIViewController) -> UIViewController {
        var top = vc
        while let presented = top.presentedViewController {
            top = presented
        }
        return top
    }

    private func currentTopViewController() -> UIViewController? {
        if let window = UIApplication.shared.windows.first(where: { $0.isKeyWindow }),
           let root = window.rootViewController {
            return topMostViewController(from: root)
        }
        return nil
    }

    private func topMostViewController() -> UIViewController? {
        if let root = UIApplication.shared.windows.first(where: { $0.isKeyWindow })?.rootViewController {
            return topMostViewController(from: root)
        }
        return nil
    }

    // Overloaded helper to reuse logic without requiring a specific VC
    private func topMostViewController(_ vc: UIViewController) -> UIViewController {
        var top = vc
        while let presented = top.presentedViewController {
            top = presented
        }
        return top
    }
}