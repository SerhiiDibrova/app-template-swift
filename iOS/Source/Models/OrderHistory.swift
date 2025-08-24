import Foundation

struct OrderHistory: Codable, Equatable {
    let id: String
    let date: Date
    let customerName: String
    let totalAmount: Double
    let status: String

    var formattedDate: String {
        Self.dateFormatter.string(from: date)
    }

    var formattedTotal: String {
        Self.currencyFormatter.string(from: NSNumber(value: totalAmount)) ?? String(format: "%.2f", totalAmount)
    }

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .none
        df.locale = Locale.current
        return df
    }()

    private static let currencyFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.locale = Locale.current
        return nf
    }()
}