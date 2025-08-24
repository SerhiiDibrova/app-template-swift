import Foundation

public struct DashboardMetricsDomain {
    public let totalRevenue: Double?
    public let totalRevenuePrior: Double?
    public let netProfit: Double?
    public let netProfitPrior: Double?
    public let orders: Int?
    public let ordersPrior: Int?
    public let aov: Double?
    public let aovPrior: Double?
    public let currencyCode: String?

    public init(
        totalRevenue: Double? = nil,
        totalRevenuePrior: Double? = nil,
        netProfit: Double? = nil,
        netProfitPrior: Double? = nil,
        orders: Int? = nil,
        ordersPrior: Int? = nil,
        aov: Double? = nil,
        aovPrior: Double? = nil,
        currencyCode: String? = nil
    ) {
        self.totalRevenue = totalRevenue
        self.totalRevenuePrior = totalRevenuePrior
        self.netProfit = netProfit
        self.netProfitPrior = netProfitPrior
        self.orders = orders
        self.ordersPrior = ordersPrior
        self.aov = aov
        self.aovPrior = aovPrior
        self.currencyCode = currencyCode
    }
}

public struct TrendPointDomain {
    public let label: String
    public let value: Double

    public init(label: String, value: Double) {
        self.label = label
        self.value = value
    }
}

public struct ActivityDomain {
    public let id: String
    public let title: String?
    public let value: Double?
    public let date: Date?
    public let currencyCode: String?

    public init(id: String, title: String? = nil, value: Double? = nil, date: Date? = nil, currencyCode: String? = nil) {
        self.id = id
        self.title = title
        self.value = value
        self.date = date
        self.currencyCode = currencyCode
    }
}

public struct DashboardMetricsViewModel {
    public struct KPIViewModel {
        public let titleKey: String
        public let valueText: String
        public let deltaText: String?
        public init(titleKey: String, valueText: String, deltaText: String?) {
            self.titleKey = titleKey
            self.valueText = valueText
            self.deltaText = deltaText
        }
    }

    public let kpis: [KPIViewModel]

    public init(kpis: [KPIViewModel]) {
        self.kpis = kpis
    }
}

public struct TrendPointViewModel {
    public let xLabel: String
    public let yValue: Double

    public init(xLabel: String, yValue: Double) {
        self.xLabel = xLabel
        self.yValue = yValue
    }
}

public struct ActivityRowViewModel {
    public let id: String
    public let title: String
    public let valueText: String
    public let dateText: String

    public init(id: String, title: String, valueText: String, dateText: String) {
        self.id = id
        self.title = title
        self.valueText = valueText
        self.dateText = dateText
    }
}

public struct DashboardMapper {

    public static func mapMetrics(from domain: DashboardMetricsDomain) -> DashboardMetricsViewModel {
        let revenueValueText = formatCurrency(domain.totalRevenue, currencyCode: domain.currencyCode)
        let revenueDeltaText = deltaCurrency(current: domain.totalRevenue, prior: domain.totalRevenuePrior, currencyCode: domain.currencyCode)

        let profitValueText = formatCurrency(domain.netProfit, currencyCode: domain.currencyCode)
        let profitDeltaText = deltaCurrency(current: domain.netProfit, prior: domain.netProfitPrior, currencyCode: domain.currencyCode)

        let ordersValueText = formatInt(domain.orders)
        let ordersDeltaText = deltaInt(current: domain.orders, prior: domain.ordersPrior)

        let aovValueText = formatCurrency(domain.aov, currencyCode: domain.currencyCode)
        let aovDeltaText = deltaCurrency(current: domain.aov, prior: domain.aovPrior, currencyCode: domain.currencyCode)

        let kpis = [
            DashboardMetricsViewModel.KPIViewModel(titleKey: "kpi_revenue_title", valueText: revenueValueText, deltaText: revenueDeltaText),
            DashboardMetricsViewModel.KPIViewModel(titleKey: "kpi_profit_title", valueText: profitValueText, deltaText: profitDeltaText),
            DashboardMetricsViewModel.KPIViewModel(titleKey: "kpi_orders_title", valueText: ordersValueText, deltaText: ordersDeltaText),
            DashboardMetricsViewModel.KPIViewModel(titleKey: "kpi_aov_title", valueText: aovValueText, deltaText: aovDeltaText)
        ]

        return DashboardMetricsViewModel(kpis: kpis)
    }

    public static func mapTrendPoints(from domainPoints: [TrendPointDomain]?) -> [TrendPointViewModel] {
        guard let points = domainPoints else { return [] }
        return points.map { TrendPointViewModel(xLabel: $0.label, yValue: $0.value) }
    }

    public static func mapActivities(from domainActivities: [ActivityDomain]?) -> [ActivityRowViewModel] {
        guard let activities = domainActivities else { return [] }
        return activities.map { activity in
            let title = activity.title ?? "N/A"
            let currencyCode = activity.currencyCode ?? Locale.current.currencyCode
            let valueText = formatCurrency(activity.value, currencyCode: currencyCode)
            let dateText = formatDate(activity.date)
            return ActivityRowViewModel(id: activity.id, title: title, valueText: valueText, dateText: dateText)
        }
    }

    // Helpers

    private static func currencyFormatter(for currencyCode: String?) -> NumberFormatter {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.locale = Locale.current
        nf.currencyCode = currencyCode ?? Locale.current.currencyCode
        return nf
    }

    private static func formatCurrency(_ value: Double?, currencyCode: String?) -> String {
        guard let v = value else { return "N/A" }
        let nf = currencyFormatter(for: currencyCode)
        return nf.string(from: NSNumber(value: v)) ?? "N/A"
    }

    private static func formatInt(_ value: Int?) -> String {
        guard let v = value else { return "N/A" }
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.maximumFractionDigits = 0
        return nf.string(from: NSNumber(value: v)) ?? "\(v)"
    }

    private static func deltaCurrency(current: Double?, prior: Double?, currencyCode: String?) -> String? {
        guard let cur = current, let prev = prior else { return nil }
        let delta = cur - prev
        let sign = delta >= 0 ? "+" : "-"
        let absDelta = abs(delta)
        let nf = currencyFormatter(for: currencyCode)
        let formatted = nf.string(from: NSNumber(value: absDelta)) ?? "\(absDelta)"
        return "\(sign)\(formatted)"
    }

    private static func deltaInt(current: Int?, prior: Int?) -> String? {
        guard let cur = current, let prev = prior else { return nil }
        let delta = cur - prev
        let sign = delta >= 0 ? "+" : "-"
        let absDelta = abs(delta)
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.maximumFractionDigits = 0
        let formatted = nf.string(from: NSNumber(value: absDelta)) ?? "\(absDelta)"
        return "\(sign)\(formatted)"
    }

    private static func formatDate(_ date: Date?) -> String {
        guard let d = date else { return "N/A" }
        let df = DateFormatter()
        df.locale = Locale.current
        df.dateStyle = .medium
        df.timeStyle = .none
        return df.string(from: d)
    }
}