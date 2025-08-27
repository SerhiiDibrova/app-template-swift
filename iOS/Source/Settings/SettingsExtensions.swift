import Foundation

extension String {
    func localized(tableName: String? = nil, bundle: Bundle = .main, value: String? = nil, comment: String = "") -> String {
        return NSLocalizedString(self, tableName: tableName, bundle: bundle, value: value ?? self, comment: comment)
    }

    private static var displayToCodeMap: [String: String] {
        [
            "English": "en",
            "Español": "es",
            "Français": "fr",
            "Deutsch": "de",
            "日本語": "ja",
            "简体中文": "zh-Hans",
            "繁體中文": "zh-Hant",
            "Português": "pt",
            "Italiano": "it"
        ]
    }

    private static var codeToDisplayMap: [String: String] {
        Dictionary(uniqueKeysWithValues: displayToCodeMap.map { ($0.value, $0.key) })
    }

    func toLanguageCode() -> String? {
        String.displayToCodeMap[self]
    }

    func toLanguageDisplay() -> String? {
        String.codeToDisplayMap[self]
    }
}