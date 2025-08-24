import Foundation
import Combine

// Domain models
struct DashboardMetricsDomainModel {
    let totalRevenue: Double?
    let activeUsers: Int?
}

struct TrendPointDomainModel {
    let timestamp: Date
    let value: Double
}

struct ActivityDomainModel {
    let id: String
    let title: String
    let timestamp: Date
}

// Repository protocol
protocol DashboardRepositoryProtocol {
    func fetchMetrics(for period: DashboardViewModel.Period, completion: @escaping (Result<(current: DashboardMetricsDomainModel, prior: DashboardMetricsDomainModel?), Error>) -> Void)
    func fetchTrend(for period: DashboardViewModel.Period, completion: @escaping (Result<[TrendPointDomainModel], Error>) -> Void)
    func fetchActivities(for period: DashboardViewModel.Period, completion: @escaping (Result<[ActivityDomainModel], Error>) -> Void)
}

// UI view models
struct DashboardMetricsViewModel {
    let totalRevenue: String
    let revenueDelta: String
    let activeUsers: String
    let usersDelta: String

    static func placeholder() -> DashboardMetricsViewModel {
        DashboardMetricsViewModel(totalRevenue: "N/A", revenueDelta: "N/A", activeUsers: "N/A", usersDelta: "N/A")
    }
}

struct TrendPointViewModel {
    let label: String
    let value: String
}

struct ActivityRowViewModel {
    let id: String
    let title: String
    let timestampLabel: String
}

// Mapper
final class DashboardMapper {
    private let dateFormatter: DateFormatter
    init() {
        dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short
    }

    func mapMetrics(_ current: DashboardMetricsDomainModel, prior: DashboardMetricsDomainModel?) -> DashboardMetricsViewModel {
        let revenueText: String
        if let revenue = current.totalRevenue {
            revenueText = String(format: "$%.2f", revenue)
        } else {
            revenueText = "N/A"
        }

        var revenueDeltaText = "N/A"
        if let cur = current.totalRevenue, let prev = prior?.totalRevenue {
            if prev != 0 {
                let delta = ((cur - prev) / prev) * 100
                revenueDeltaText = String(format: "%.1f%%", delta)
            }
        }

        let usersText: String
        if let users = current.activeUsers {
            usersText = "\(users)"
        } else {
            usersText = "N/A"
        }

        var usersDeltaText = "N/A"
        if let curUsers = current.activeUsers, let prevUsers = prior?.activeUsers {
            if prevUsers != 0 {
                let delta = (Double(curUsers - prevUsers) / Double(prevUsers)) * 100
                usersDeltaText = String(format: "%.1f%%", delta)
            }
        }

        return DashboardMetricsViewModel(
            totalRevenue: revenueText,
            revenueDelta: revenueDeltaText,
            activeUsers: usersText,
            usersDelta: usersDeltaText
        )
    }

    func mapTrend(_ domain: [TrendPointDomainModel]) -> [TrendPointViewModel] {
        domain.map { item in
            TrendPointViewModel(label: dateLabel(for: item.timestamp), value: String(format: "%.2f", item.value))
        }
    }

    func mapActivities(_ domain: [ActivityDomainModel]) -> [ActivityRowViewModel] {
        domain.map { item in
            ActivityRowViewModel(
                id: item.id,
                title: item.title,
                timestampLabel: timeLabel(for: item.timestamp)
            )
        }
    }

    private func dateLabel(for date: Date) -> String {
        dateFormatter.string(from: date)
    }

    private func timeLabel(for date: Date) -> String {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd HH:mm"
        return df.string(from: date)
    }
}

// ViewModel
final class DashboardViewModel: ObservableObject {
    enum Period {
        case Today
        case Last7Days
        case Last30Days
        case Custom(startDate: Date, endDate: Date)
    }

    @Published var metrics: DashboardMetricsViewModel
    @Published var trendPoints: [TrendPointViewModel]
    @Published var recentActivities: [ActivityRowViewModel]
    @Published var isLoading: Bool = false
    private(set) var currentPeriod: Period

    private let repository: DashboardRepositoryProtocol
    private let mapper: DashboardMapper
    private var currentLoadToken: UUID?

    init(repository: DashboardRepositoryProtocol, mapper: DashboardMapper, initialPeriod: Period = .Today) {
        self.repository = repository
        self.mapper = mapper
        self.currentPeriod = initialPeriod
        self.metrics = DashboardMetricsViewModel.placeholder()
        self.trendPoints = []
        self.recentActivities = []
    }

    // Public wrapper to satisfy naming requirement
    func LoadDashboardData() {
        loadDashboardData()
    }

    // Core data loading with cancellation guard and batched UI updates
    private func loadDashboardData() {
        // Prevent overlapping loads
        guard !isLoading else { return }
        isLoading = true

        // Token to cancel stale results
        let loadToken = UUID()
        currentLoadToken = loadToken

        var metricsCurrent: DashboardMetricsDomainModel?
        var metricsPrior: DashboardMetricsDomainModel?

        var trendDomain: [TrendPointDomainModel]?
        var trendError: Error?

        var activitiesDomain: [ActivityDomainModel]?
        var activitiesError: Error?

        let group = DispatchGroup()

        // Metrics
        group.enter()
        repository.fetchMetrics(for: currentPeriod) { result in
            switch result {
            case .success(let value):
                metricsCurrent = value.current
                metricsPrior = value.prior
            case .failure(let error):
                metricsCurrent = nil
                metricsPrior = nil
                // Errors for metrics will be handled by placeholders
            }
            group.leave()
        }

        // Trend
        group.enter()
        repository.fetchTrend(for: currentPeriod) { result in
            switch result {
            case .success(let value):
                trendDomain = value
            case .failure(let error):
                trendError = error
                trendDomain = nil
            }
            group.leave()
        }

        // Activities
        group.enter()
        repository.fetchActivities(for: currentPeriod) { result in
            switch result {
            case .success(let value):
                activitiesDomain = value
            case .failure(let error):
                activitiesError = error
                activitiesDomain = nil
            }
            group.leave()
        }

        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            // If another load started, discard results
            guard loadToken == self.currentLoadToken else {
                self.isLoading = false
                return
            }

            // Metrics
            if let cur = metricsCurrent {
                let vm = self.mapper.mapMetrics(cur, prior: metricsPrior)
                self.metrics = vm
            } else {
                self.metrics = DashboardMetricsViewModel.placeholder()
            }

            // Trend
            if let t = trendDomain {
                self.trendPoints = self.mapper.mapTrend(t)
            } else {
                self.trendPoints = []
            }

            // Activities
            if let a = activitiesDomain {
                self.recentActivities = self.mapper.mapActivities(a)
            } else {
                self.recentActivities = []
            }

            self.isLoading = false
        }
    }

    func refresh() {
        LoadDashboardData()
    }

    func updatePeriod(_ period: Period) {
        if !isSamePeriod(currentPeriod, period) {
            currentPeriod = period
            LoadDashboardData()
        }
    }

    private func isSamePeriod(_ lhs: Period, _ rhs: Period) -> Bool {
        switch (lhs, rhs) {
        case (.Today, .Today): return true
        case (.Last7Days, .Last7Days): return true
        case (.Last30Days, .Last30Days): return true
        case (.Custom(let ls, let le), .Custom(let rs, let re)):
            let tolerance: TimeInterval = 1.0
            let startEqual = abs(ls.timeIntervalSince1970 - rs.timeIntervalSince1970) < tolerance
            let endEqual = abs(le.timeIntervalSince1970 - re.timeIntervalSince1970) < tolerance
            return startEqual && endEqual
        default: return false
        }
    }
}