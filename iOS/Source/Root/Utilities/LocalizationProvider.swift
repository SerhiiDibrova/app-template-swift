import Foundation

public protocol LocalizationProviderProtocol {
    func localizedString(forKey key: String, fallback: String) -> String
    func setLocale(_ locale: Locale)
}

public final class LocalizationProvider: LocalizationProviderProtocol {
    private let baseBundle: Bundle
    private let tableName: String
    private var locale: Locale

    public init(bundle: Bundle = .main, tableName: String = "Localizable", locale: Locale = Locale.current) {
        self.baseBundle = bundle
        self.tableName = tableName
        self.locale = locale
    }

    public func localizedString(forKey key: String, fallback: String) -> String {
        let languageCode = locale.languageCode
        var lookupBundle = baseBundle
        if let code = languageCode, let path = baseBundle.path(forResource: code, ofType: "lproj"), let localizedBundle = Bundle(path: path) {
            lookupBundle = localizedBundle
        }
        return NSLocalizedString(key, tableName: tableName, bundle: lookupBundle, value: fallback, comment: "")
    }

    public func setLocale(_ locale: Locale) {
        self.locale = locale
    }
}