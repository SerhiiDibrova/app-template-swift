import Foundation

enum LocalizationHelper {
    static func localized(_ key: String) -> String {
        let value = NSLocalizedString(key, comment: "")
        return value == key ? key : value
    }

    static func localized(_ key: String, _ args: CVarArg...) -> String {
        let format = localized(key)
        if args.isEmpty {
            return format
        } else {
            return String(format: format, locale: Locale.autoupdatingCurrent, arguments: args)
        }
    }
}