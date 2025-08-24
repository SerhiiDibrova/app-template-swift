import Foundation

public final class Formatter {
    private init() {}

    private static let formatterQueue = DispatchQueue(label: "com.invoiceapp.formatter.queue")

    public static let dateFormatter: Foundation.DateFormatter = {
        let df = Foundation.DateFormatter()
        df.locale = Locale.current
        df.calendar = Calendar.current
        df.dateStyle = .medium
        df.timeStyle = .short
        df.doesRelativeDateFormatting = false
        return df
    }()

    public static let currencyFormatter: Foundation.NumberFormatter = {
        let nf = Foundation.NumberFormatter()
        nf.locale = Locale.current
        nf.numberStyle = .currency
        nf.minimumFractionDigits = 2
        nf.maximumFractionDigits = 2
        nf.generatesDecimalNumbers = true
        nf.usesGroupingSeparator = true
        nf.roundingMode = .plain
        return nf
    }()

    public static func formatDate(_ date: Date) -> String {
        return formatterQueue.sync {
            dateFormatter.string(from: date)
        }
    }

    public static func formatCurrency(_ value: Decimal) -> String {
        return formatterQueue.sync {
            let nsValue = NSDecimalNumber(decimal: value)
            if let formatted = currencyFormatter.string(from: nsValue) {
                return formatted
            } else {
                return "\(value)"
            }
        }
    }
}