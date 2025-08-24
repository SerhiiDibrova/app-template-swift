import Foundation

public struct DateRange {
    public let startDate: Date
    public let endDate: Date

    public init(startDate: Date, endDate: Date) {
        self.startDate = startDate
        self.endDate = endDate
    }
}

public struct Order {
    public let id: UUID
    public let date: Date
    public let customerName: String
    public let totalAmount: Double
    public let status: String?

    public init(id: UUID = UUID(), date: Date, customerName: String, totalAmount: Double, status: String? = nil) {
        self.id = id
        self.date = date
        self.customerName = customerName
        self.totalAmount = totalAmount
        self.status = status
    }
}

public struct OrdersTotals {
    public let totalAmount: Double
    public let totalOrders: Int

    public init(totalAmount: Double, totalOrders: Int) {
        self.totalAmount = totalAmount
        self.totalOrders = totalOrders
    }
}

public protocol FillEntityMapper {
    associatedtype Domain
    associatedtype Model
    func map(domain: Domain) -> Model
}

public protocol OrdersRepoProtocol {
    associatedtype OrderDomain
    associatedtype UIModel
    associatedtype Mapper: FillEntityMapper where Mapper.Domain == OrderDomain, Mapper.Model == UIModel

    func fetchAllOrders() async throws -> [OrderDomain]
    func fetchTotals(for range: DateRange) async throws -> OrdersTotals

    func create(order: OrderDomain) async throws -> OrderDomain
    func update(order: OrderDomain) async throws -> OrderDomain
    func delete(orderId: UUID) async throws

    func mapAll(orders: [OrderDomain], using mapper: Mapper) -> [UIModel]
    func fetchAllMapped(using mapper: Mapper) async throws -> [UIModel]
}