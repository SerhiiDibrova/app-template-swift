import Foundation
import UIKit

public protocol SettingsManagerProtocol {
    func saveLanguage(_ code: String)
    func getLanguage() -> String?
}

public final class SettingsManager: SettingsManagerProtocol {
    public static let shared = SettingsManager()

    private let languageKey = "AppLanguage"

    private init() {}

    public func saveLanguage(_ code: String) {
        UserDefaults.standard.set(code, forKey: languageKey)
        UserDefaults.standard.synchronize()
    }

    public func getLanguage() -> String? {
        return UserDefaults.standard.string(forKey: languageKey)
    }
}

public final class LocalizationManager {

    public static let shared = LocalizationManager()

    public static let languageDidChangeNotification = Notification.Name("LocalizationManagerLanguageDidChange")

    private var bundle: Bundle
    public private(set) var currentLanguageCode: String

    private init() {
        let savedLanguage = SettingsManager.shared.getLanguage()
        let initialLanguage = (savedLanguage?.isEmpty == false) ? savedLanguage! : (Locale.preferredLanguages.first ?? "en")
        self.currentLanguageCode = initialLanguage
        self.bundle = LocalizationManager.bundleForLanguage(initialLanguage)

        let isRTLValue = LocalizationManager.isRTL(initialLanguage)
        UIView.appearance().semanticContentAttribute = isRTLValue ? .forceRightToLeft : .forceLeftToRight
    }

    public func localize(key: String) -> String {
        return bundle.localizedString(forKey: key, value: key, table: nil)
    }

    public func applyLanguage(languageCode: String) {
        guard languageCode != currentLanguageCode else { return }

        DispatchQueue.main.async {
            self.currentLanguageCode = languageCode
            self.bundle = LocalizationManager.bundleForLanguage(languageCode)

            SettingsManager.shared.saveLanguage(languageCode)

            let isRTLValue = LocalizationManager.isRTL(languageCode)
            UIView.appearance().semanticContentAttribute = isRTLValue ? .forceRightToLeft : .forceLeftToRight

            NotificationCenter.default.post(name: LocalizationManager.languageDidChangeNotification, object: nil, userInfo: ["languageCode": languageCode])
        }
    }

    private static func bundleForLanguage(_ languageCode: String) -> Bundle {
        let code = LocalizationManager.languageCodeComponent(languageCode)
        if let path = Bundle.main.path(forResource: code, ofType: "lproj"), let langBundle = Bundle(path: path) {
            return langBundle
        }
        if let path = Bundle.main.path(forResource: "Base", ofType: "lproj"), let baseBundle = Bundle(path: path) {
            return baseBundle
        }
        return Bundle.main
    }

    private static func languageCodeComponent(_ languageCode: String) -> String {
        if let hyphenRange = languageCode.range(of: "-") {
            return String(languageCode[..<hyphenRange.lowerBound])
        }
        if let underscoreRange = languageCode.range(of: "_") {
            return String(languageCode[..<underscoreRange.lowerBound])
        }
        return languageCode
    }

    private static func isRTL(_ languageCode: String) -> Bool {
        let code = LocalizationManager.languageCodeComponent(languageCode).lowercased()
        let rtlLanguages: Set<String> = ["ar", "he", "fa", "ur"]
        return rtlLanguages.contains(code)
    }
}