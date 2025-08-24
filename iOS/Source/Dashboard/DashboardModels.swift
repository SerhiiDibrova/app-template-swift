import Foundation
import SwiftUI

public struct DashboardMetricsDomain {
    public let totalSales: Double
    public let ordersCount: Int
    public let newCustomers: Int
    public let inventoryValue: Double
    public let expenses: Double

    public init(totalSales: Double, ordersCount: Int, newCustomers: Int, inventoryValue: Double, expenses: Double) {
        self.totalSales = totalSales
        self.ordersCount = ordersCount
        self.newCustomers = newCustomers
        self.inventoryValue = inventoryValue
        self.expenses = expenses
    }
}

public struct TrendPointDomain {
    public let date: Date
    public let value: Double

    public init(date: Date, value: Double) {
        self.date = date
        self.value = value
    }
}

public enum ActivityStatusDomain: String, Codable {
    case pending
    case inProgress = "in_progress"
    case completed
    case cancelled
}

public struct ActivityDomain {
    public let date: Date
    public let reference: String
    public let customerOrItem: String
    public let amount: Double
    public let status: ActivityStatusDomain

    public init(date: Date, reference: String, customerOrItem: String, amount: Double, status: ActivityStatusDomain) {
        self.date = date
        self.reference = reference
        self.customerOrItem = customerOrItem
        self.amount = amount
        self.status = status
    }
}

public struct DashboardMetricsViewModel {
    public let titleKey: String
    public let valueText: String
    public let deltaText: String
    public let deltaColor: Color

    public init(titleKey: String, valueText: String, deltaText: String, deltaColor: Color) {
        self.titleKey = titleKey
        self.valueText = valueText
        self.deltaText = deltaText
        self.deltaColor = deltaColor
    }
}

public struct TrendPointViewModel {
    public let dateText: String
    public let valueText: String

    public init(dateText: String, valueText: String) {
        self.dateText = dateText
        self.valueText = valueText
    }
}

public struct ActivityRowViewModel {
    public let dateText: String
    public let reference: String
    public let customerOrItem: String
    public let amountText: String
    public let statusText: String

    public init(dateText: String, reference: String, customerOrItem: String, amountText: String, statusText: String) {
        self.dateText = dateText
        self.reference = reference
        self.customerOrItem = customerOrItem
        self.amountText = amountText
        self.statusText = statusText
    }
}

public struct DashboardFormatters {
    public static func currency(_ value: Double, locale: Locale = .current) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = locale
        if let s = formatter.string(from: NSNumber(value: value)) {
            return s
        } else {
            return String(format: "%.2f", value)
        }
    }

    public static func integer(_ value: Int) -> String {
        NumberFormatter.localizedString(from: NSNumber(value: value), number: .decimal)
    }

    public static func date(_ date: Date, locale: Locale = .current) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    public static func decimal(_ value: Double, locale: Locale = .current) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = locale
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        if let s = formatter.string(from: NSNumber(value: value)) {
            return s
        } else {
            return String(format: locale.usesMetricSystem ? "%.2f" : "%.2f", value)
        }
    }
}

public extension DashboardMetricsViewModel {
    static func makeFrom(domain: DashboardMetricsDomain, locale: Locale = .current) -> [DashboardMetricsViewModel] {
        return [
            DashboardMetricsViewModel(
                titleKey: "dashboard.metrics.totalSales.title",
                valueText: DashboardFormatters.currency(domain.totalSales, locale: locale),
                deltaText: "+0%",
                deltaColor: .gray
            ),
            DashboardMetricsViewModel(
                titleKey: "dashboard.metrics.ordersCount.title",
                valueText: DashboardFormatters.integer(domain.ordersCount),
                deltaText: "+0%",
                deltaColor: .gray
            ),
            DashboardMetricsViewModel(
                titleKey: "dashboard.metrics.newCustomers.title",
                valueText: DashboardFormatters.integer(domain.newCustomers),
                deltaText: "+0%",
                deltaColor: .gray
            ),
            DashboardMetricsViewModel(
                titleKey: "dashboard.metrics.inventoryValue.title",
                valueText: DashboardFormatters.currency(domain.inventoryValue, locale: locale),
                deltaText: "+0%",
                deltaColor: .gray
            ),
            DashboardMetricsViewModel(
                titleKey: "dashboard.metrics.expenses.title",
                valueText: DashboardFormatters.currency(domain.expenses, locale: locale),
                deltaText: "+0%",
                deltaColor: .gray
            )
        ]
    }
}

public extension TrendPointViewModel {
    static func makeFrom(domain: TrendPointDomain, locale: Locale = .current) -> TrendPointViewModel {
        let dateText = DashboardFormatters.date(domain.date, locale: locale)
        let valueText = DashboardFormatters.decimal(domain.value, locale: locale)
        return TrendPointViewModel(dateText: dateText, valueText: valueText)
    }
}

public extension ActivityRowViewModel {
    static func makeFrom(domain: ActivityDomain, locale: Locale = .current) -> ActivityRowViewModel {
        let dateText = DashboardFormatters.date(domain.date, locale: locale)
        let amountText = DashboardFormatters.currency(domain.amount, locale: locale)
        let statusText: String
        switch domain.status {
        case .pending:
            statusText = "status.pending"
        case .inProgress:
            statusText = "status.in_progress"
        case .completed:
            statusText = "status.completed"
        case .cancelled:
            statusText = "status.cancelled"
        }
        return ActivityRowViewModel(
            dateText: dateText,
            reference: domain.reference,
            customerOrItem: domain.customerOrItem,
            amountText: amountText,
            statusText: statusText
        )
    }
}