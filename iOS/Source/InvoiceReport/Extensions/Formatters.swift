import Foundation

public struct Formatters {
    public static func formatCurrency(value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        let nsValue = NSDecimalNumber(decimal: value)
        return formatter.string(from: nsValue) ?? "\(value)"
    }

    public static func formatDate(value: Date?) -> String {
        guard let date = value else { return "" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    public static func formatPercentage(value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .percent
        formatter.locale = Locale.current
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        let nsValue = NSDecimalNumber(decimal: value)
        return formatter.string(from: nsValue) ?? "\(value)"
    }
}