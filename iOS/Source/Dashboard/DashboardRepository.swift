import Foundation

/**
 Represents the time period for which dashboard data should be fetched.
 
 This enum is used by the repository to request metrics, trend data, and
 activities for a specific timeframe. The custom case allows specifying an
 explicit date range.
 */
public enum DashboardPeriod {
    /// Represents today.
    case today
    /// Represents the current week.
    case thisWeek
    /// Represents the current month.
    case thisMonth
    /// Represents a custom date range.
    case custom(start: Date, end: Date)
}

/**
 Domain model that encapsulates the raw metrics data for the dashboard.
 
 This model is intended to be used by the UI layer after data is retrieved
 from various data sources. All properties are optional to support
 incomplete or unavailable data scenarios.
 */
public struct DashboardMetricsDomain: Equatable {
    public let totalUsers: Int?
    public let activeUsers: Int?
    public let revenue: Double?
    public let lastUpdated: Date?

    public init(totalUsers: Int? = nil,
                activeUsers: Int? = nil,
                revenue: Double? = nil,
                lastUpdated: Date? = nil) {
        self.totalUsers = totalUsers
        self.activeUsers = activeUsers
        self.revenue = revenue
        self.lastUpdated = lastUpdated
    }
}

/**
 Point in a time series representing a single data value for trend data.
 */
public struct TrendPointDomain: Equatable {
    public let timestamp: Date
    public let value: Double

    public init(timestamp: Date, value: Double) {
        self.timestamp = timestamp
        self.value = value
    }
}

/**
 Type of activity that can appear in the recent activities feed.
 */
public enum ActivityTypeDomain: String, Equatable {
    case login
    case purchase
    case update
    case other
}

/**
 Domain model representing a single activity entry in the dashboard.
 */
public struct ActivityDomain: Equatable {
    public let id: String
    public let title: String
    public let timestamp: Date
    public let type: ActivityTypeDomain

    public init(id: String, title: String, timestamp: Date, type: ActivityTypeDomain) {
        self.id = id
        self.title = title
        self.timestamp = timestamp
        self.type = type
    }
}

/**
 Protocol defining the dashboard data repository.

 The repository abstracts data access for dashboard metrics, trend data,
 and recent activities. Implementations may fetch data from network,
 local storage, or mock services. All methods are asynchronous and may
 throw to propagate errors to the caller, enabling the UI to render
 fallback views (e.g., N/A) while preserving the rest of the UI flow.
 
 This protocol is designed for dependency injection and testability within
 the iOS MVVM-C architecture.
 */
public protocol DashboardRepository {
    /**
     Fetches dashboard metrics for the specified period.

     - Parameter period: The time period for which metrics should be retrieved.
     - Returns: A DashboardMetricsDomain containing raw metric data. All fields are optional to allow graceful degradation when data is unavailable.
     - Throws: An error describing the failure to fetch metrics.
     */
    func fetchMetrics(for period: DashboardPeriod) async throws -> DashboardMetricsDomain

    /**
     Fetches trend data for the specified period.

     - Parameter period: The time period for which trend points should be retrieved.
     - Returns: An array of TrendPointDomain representing the time-series data. The array may be empty if no data is available.
     - Throws: An error describing the failure to fetch trend data.
     */
    func fetchTrendData(for period: DashboardPeriod) async throws -> [TrendPointDomain]

    /**
     Fetches recent activities for the specified period.

     - Parameter period: The time period for which activities should be retrieved.
     - Returns: An array of ActivityDomain representing recent activities. The array may be empty if no activities are available.
     - Throws: An error describing the failure to fetch activities.
     */
    func fetchRecentActivities(for period: DashboardPeriod) async throws -> [ActivityDomain]
}