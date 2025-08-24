import Foundation

public struct DateFormatting {
    private static let threadFormatterKey = "com.company.DateFormatting.ThreadFormatter"

    private static func threadFormatter() -> DateFormatter {
        let dict = Thread.current.threadDictionary
        if let fmt = dict[threadFormatterKey] as? DateFormatter {
            return fmt
        } else {
            let fmt = DateFormatter()
            fmt.dateStyle = .medium
            fmt.timeStyle = .short
            dict[threadFormatterKey] = fmt
            return fmt
        }
    }

    public static func format(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = threadFormatter()
        formatter.locale = Locale.current
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private init() {}
}