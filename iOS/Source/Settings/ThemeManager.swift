package ThemeManager
import UIKit

extension Notification.Name {
    static let themeChanged = Notification.Name("ThemeChangedNotification")
}

public enum Theme: String {
    case light = "Light"
    case dark = "Dark"
    case system = "System"
}

public final class ThemeManager {
    public static let shared = ThemeManager()

    private let userDefaultsKey = "com.app.theme.selected"
    private var _currentTheme: Theme

    private init() {
        if let saved = UserDefaults.standard.string(forKey: userDefaultsKey),
           let t = Theme(rawValue: saved) {
            _currentTheme = t
        } else {
            _currentTheme = .system
        }
        applyTheme(_currentTheme)
    }

    public func applyTheme(_ theme: Theme) {
        _currentTheme = theme
        UserDefaults.standard.set(theme.rawValue, forKey: userDefaultsKey)
        applyAppearance(for: theme)
        NotificationCenter.default.post(name: .themeChanged, object: nil, userInfo: ["theme": theme.rawValue])
    }

    public func currentTheme() -> Theme {
        return _currentTheme
    }

    public func subscribeToThemeChanges(_ observer: Any, selector: Selector) {
        NotificationCenter.default.addObserver(observer, selector: selector, name: .themeChanged, object: nil)
    }

    public func unsubscribeFromThemeChanges(_ observer: Any) {
        NotificationCenter.default.removeObserver(observer, name: .themeChanged, object: nil)
    }

    public func requestThemeOnLoad() {
        applyTheme(_currentTheme)
    }

    public func saveThemeIfNeeded(_ theme: Theme?) {
        guard let t = theme, t != _currentTheme else { return }
        applyTheme(t)
    }

    private static func uiStyle(for theme: Theme) -> UIUserInterfaceStyle {
        switch theme {
        case .light:
            return .light
        case .dark:
            return .dark
        case .system:
            return .unspecified
        }
    }

    private static func applyAppearance(for theme: Theme) {
        if #available(iOS 13.0, *) {
            let style = uiStyle(for: theme)
            for scene in UIApplication.shared.connectedScenes {
                if let windowScene = scene as? UIWindowScene {
                    for window in windowScene.windows {
                        window.overrideUserInterfaceStyle = style
                    }
                }
            }
        }

        switch theme {
        case .light:
            if #available(iOS 13.0, *) {
                let labelColor = UIColor.black
                UILabel.appearance().textColor = labelColor
                UIView.appearance().backgroundColor = UIColor.white
                UITextField.appearance().backgroundColor = UIColor.white

                let navAppearance = UINavigationBarAppearance()
                navAppearance.configureWithOpaqueBackground()
                navAppearance.backgroundColor = UIColor.white
                navAppearance.titleTextAttributes = [.foregroundColor: labelColor]
                navAppearance.largeTitleTextAttributes = [.foregroundColor: labelColor]
                UINavigationBar.appearance().standardAppearance = navAppearance
                UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
            } else {
                UILabel.appearance().textColor = UIColor.black
                UIView.appearance().backgroundColor = UIColor.white
                UITextField.appearance().backgroundColor = UIColor.white
                UINavigationBar.appearance().barTintColor = UIColor.white
                UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor.black]
            }
        case .dark:
            if #available(iOS 13.0, *) {
                let labelColor = UIColor.white
                UILabel.appearance().textColor = labelColor
                UIView.appearance().backgroundColor = UIColor.black
                UITextField.appearance().backgroundColor = UIColor.darkGray

                let navAppearance = UINavigationBarAppearance()
                navAppearance.configureWithOpaqueBackground()
                navAppearance.backgroundColor = UIColor.black
                navAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
                navAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
                UINavigationBar.appearance().standardAppearance = navAppearance
                UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
            } else {
                UILabel.appearance().textColor = UIColor.white
                UIView.appearance().backgroundColor = UIColor.black
                UITextField.appearance().backgroundColor = UIColor.darkGray
                UINavigationBar.appearance().barTintColor = UIColor.black
                UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor.white]
            }
        case .system:
            if #available(iOS 13.0, *) {
                UINavigationBar.appearance().barTintColor = nil
                UINavigationBar.appearance().tintColor = nil
                UINavigationBar.appearance().titleTextAttributes = nil
                UILabel.appearance().textColor = nil
                UIView.appearance().backgroundColor = nil
                UITextField.appearance().backgroundColor = nil
                UINavigationBar.appearance().standardAppearance = nil
                UINavigationBar.appearance().scrollEdgeAppearance = nil

                let style = UIUserInterfaceStyle.unspecified
                for scene in UIApplication.shared.connectedScenes {
                    if let windowScene = scene as? UIWindowScene {
                        for window in windowScene.windows {
                            window.overrideUserInterfaceStyle = style
                        }
                    }
                }
            } else {
                // Fallback for pre-iOS 13 if needed
            }
        }

        // No explicit synchronization; persistence is automatic
    }
}