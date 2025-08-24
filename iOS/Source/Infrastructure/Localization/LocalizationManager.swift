import Foundation

final class LocalizationManager {
    static let shared = LocalizationManager()
    static let localizationChangedNotification = Notification.Name("LocalizationChanged")

    private var currentLocale: Locale
    private var translations: [String: [String: String]]

    private init() {
        let preferredLanguage = Locale.preferredLanguages.first ?? Locale.current.languageCode ?? "en"
        currentLocale = Locale(identifier: preferredLanguage)
        translations = [:]
        translations["en"] = [
            "greeting": "Hello",
            "farewell": "Goodbye",
            "welcome": "Welcome"
        ]
    }

    func localized(_ key: String) -> String {
        let localeId = currentLocale.identifier
        if let dict = translations[localeId], let value = dict[key] {
            return value
        }
        if let enDict = translations["en"], let value = enDict[key] {
            return value
        }
        return key
    }

    func setLocale(_ localeIdentifier: String) {
        currentLocale = Locale(identifier: localeIdentifier)
        if translations[localeIdentifier] == nil {
            translations[localeIdentifier] = [:]
        }
        NotificationCenter.default.post(name: LocalizationManager.localizationChangedNotification, object: nil)
    }

    func refreshUI() {
        NotificationCenter.default.post(name: LocalizationManager.localizationChangedNotification, object: nil)
    }

    func updateTranslations(forLocale localeIdentifier: String, with translationsDict: [String: String]) {
        translations[localeIdentifier] = translationsDict
        NotificationCenter.default.post(name: LocalizationManager.localizationChangedNotification, object: nil)
    }

    func currentLanguageCode() -> String {
        return Locale(identifier: currentLocale.identifier).languageCode ?? currentLocale.identifier
    }

    func availableLocales() -> [String] {
        return Array(translations.keys)
    }
}