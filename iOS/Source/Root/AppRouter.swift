package com.example.app
import UIKit

public final class AppRouter {
    private init() {}

    public static func switchRootTo(viewController: UIViewController, animated: Bool) {
        DispatchQueue.main.async {
            guard let window = AppRouter.currentWindow() else {
                print("AppRouter: Unable to locate the active window to switch root view controller.")
                return
            }

            if animated {
                UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve, animations: {
                    window.rootViewController = viewController
                }, completion: { _ in
                    window.makeKeyAndVisible()
                })
            } else {
                window.rootViewController = viewController
                window.makeKeyAndVisible()
            }
        }
    }

    private static func currentWindow() -> UIWindow? {
        if #available(iOS 13.0, *) {
            if let window = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive })
                ?.windows
                .first(where: { $0.isKeyWindow }) {
                return window
            }
            if let window = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundInactive || $0.activationState == .foregroundActive })
                ?.windows
                .first(where: { $0.isKeyWindow }) {
                return window
            }
            if let window = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
                return window
            }
            print("AppRouter: Warning - No key window found among connected scenes.")
            return nil
        } else {
            if let window = UIApplication.shared.keyWindow {
                return window
            }
            print("AppRouter: Warning - No key window found in pre-iOS 13 environment.")
            return nil
        }
    }
}