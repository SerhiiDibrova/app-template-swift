import Foundation

public protocol LocalizationProvider {
    func localize(key: String) -> String
}

public final class LocalizationManager: LocalizationProvider {
    private let baseBundle: Bundle
    private var bundle: Bundle
    public private(set) var currentLanguage: String

    public init(languageCode: String? = nil, resourceBundle: Bundle = .main) {
        self.baseBundle = resourceBundle
        if let code = languageCode,
           let path = resourceBundle.path(forResource: code, ofType: "lproj"),
           let langBundle = Bundle(path: path) {
            self.bundle = langBundle
            self.currentLanguage = code
        } else {
            self.bundle = resourceBundle
            self.currentLanguage = Locale.preferredLanguages.first ?? Locale.current.languageCode ?? "en"
        }
    }

    public func localize(key: String) -> String {
        bundle.localizedString(forKey: key, value: nil, table: nil)
    }

    public func setLanguage(_ languageCode: String) {
        if let path = baseBundle.path(forResource: languageCode, ofType: "lproj"),
           let langBundle = Bundle(path: path) {
            self.bundle = langBundle
            self.currentLanguage = languageCode
        } else {
            self.bundle = baseBundle
            self.currentLanguage = Locale.current.languageCode ?? "en"
        }
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .localizationLanguageDidChange, object: nil)
        }
    }
}

public extension Notification.Name {
    static let localizationLanguageDidChange = Notification.Name("LocalizationManager.languageDidChange")
}