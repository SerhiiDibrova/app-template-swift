import Foundation

final class LanguageManager {
    static let shared = LanguageManager()

    private var currentLanguageCode: String
    private var currentBundle: Bundle
    private let queue = DispatchQueue(label: "com.example.LanguageManager.serialQueue")

    private init() {
        let systemCode: String = Locale.current.languageCode ??
            Locale.preferredLanguages.first?.components(separatedBy: "-").first ??
            "en"
        self.currentLanguageCode = systemCode
        self.currentBundle = LanguageManager.bundleForLanguage(code: systemCode) ?? Bundle.main
    }

    func setLanguage(_ code: String) -> Bool {
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        var changed = false
        var newCode: String?

        queue.sync {
            if trimmed == self.currentLanguageCode {
                // No change needed
                changed = false
                return
            }
            if let bundle = LanguageManager.bundleForLanguage(code: trimmed) {
                self.currentLanguageCode = trimmed
                self.currentBundle = bundle
                changed = true
                newCode = trimmed
            } else {
                // Invalid language code; do not update in-memory state
                changed = false
            }
        }

        if changed, let codeToPost = newCode {
            if Thread.isMainThread {
                NotificationCenter.default.post(name: .languageDidChange, object: nil, userInfo: ["languageCode": codeToPost])
            } else {
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .languageDidChange, object: nil, userInfo: ["languageCode": codeToPost])
                }
            }
            return true
        } else {
            // No change occurred
            queue.sync {
                // check if the input matches the current code after potential no-change path
                // If it does, consider operation successful without posting
            }
            return trimmed == self.currentLanguageCode
        }
    }

    func localizedString(forKey key: String, tableName: String? = nil, bundle: Bundle? = nil) -> String {
        let targetBundle = bundle ?? currentBundle
        return targetBundle.localizedString(forKey: key, value: key, table: tableName)
    }

    private static func bundleForLanguage(code: String) -> Bundle? {
        if let path = Bundle.main.path(forResource: code, ofType: "lproj") {
            return Bundle(path: path)
        }
        let baseCode = code.components(separatedBy: "-").first
        if let base = baseCode, let path = Bundle.main.path(forResource: base, ofType: "lproj") {
            return Bundle(path: path)
        }
        return nil
    }
}

extension Notification.Name {
    static let languageDidChange = Notification.Name("LanguageDidChangeNotification")
}