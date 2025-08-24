package OrdersRepo

import Foundation

public enum OrderStatus: String, Codable {
    case pending
    case confirmed
    case processing
    case shipped
    case delivered
    case canceled
}

public struct LineItem: Codable {
    public var id: UUID
    public var productName: String
    public var quantity: Int
    public var unitPrice: Double

    public var lineTotal: Double { Double(quantity) * unitPrice }

    public init(id: UUID = UUID(), productName: String, quantity: Int, unitPrice: Double) {
        self.id = id
        self.productName = productName
        self.quantity = quantity
        self.unitPrice = unitPrice
    }
}

public struct Order: Codable {
    public var id: UUID
    public var customerName: String
    public var date: Date
    public var status: OrderStatus
    public var items: [LineItem]

    public var totalAmount: Double { items.reduce(0) { $0 + $1.lineTotal } }

    public init(id: UUID = UUID(), customerName: String, date: Date = Date(), status: OrderStatus, items: [LineItem]) {
        self.id = id
        self.customerName = customerName
        self.date = date
        self.status = status
        self.items = items
    }
}

public struct OrderTotals {
    public let totalRevenue: Double
    public let totalOrders: Int

    public init(totalRevenue: Double, totalOrders: Int) {
        self.totalRevenue = totalRevenue
        self.totalOrders = totalOrders
    }
}

public final class DataContext {
    public var isReady: Bool
    public init(isReady: Bool = true) {
        self.isReady = isReady
    }
}

public protocol OrdersRepoProtocol {
    func healthCheck() async -> Bool
    func fetchAllOrders() async throws -> [Order]
    func getOrderById(_ id: UUID) async throws -> Order?
    func saveOrder(_ order: Order) async throws -> Order
    func deleteOrder(_ id: UUID) async throws
    func createOrder(customerName: String, status: OrderStatus, items: [LineItem]) async throws -> Order
    func totals() async throws -> OrderTotals
    func statusCounts() async throws -> [OrderStatus: Int]
}

public final class OrdersRepo: OrdersRepoProtocol {
    private let dataContext: DataContext
    private var storage: [UUID: Order] = [:]

    public init(dataContext: DataContext) {
        self.dataContext = dataContext
        bootstrapSampleData()
    }

    private func bootstrapSampleData() {
        let items1 = [
            LineItem(productName: "Widget A", quantity: 2, unitPrice: 10.0),
            LineItem(productName: "Widget B", quantity: 1, unitPrice: 20.0)
        ]
        let order1 = Order(customerName: "Acme Corp", date: Date(), status: .delivered, items: items1)

        let items2 = [
            LineItem(productName: "Widget C", quantity: 3, unitPrice: 15.0)
        ]
        let order2 = Order(customerName: "Globex", date: Date(), status: .processing, items: items2)

        storage[order1.id] = order1
        storage[order2.id] = order2
    }

    public func healthCheck() async -> Bool {
        dataContext.isReady
    }

    public func fetchAllOrders() async throws -> [Order] {
        Array(storage.values)
    }

    public func getOrderById(_ id: UUID) async throws -> Order? {
        storage[id]
    }

    public func saveOrder(_ order: Order) async throws -> Order {
        storage[order.id] = order
        return order
    }

    public func deleteOrder(_ id: UUID) async throws {
        storage.removeValue(forKey: id)
    }

    public func createOrder(customerName: String, status: OrderStatus, items: [LineItem]) async throws -> Order {
        let newOrder = Order(customerName: customerName, date: Date(), status: status, items: items)
        storage[newOrder.id] = newOrder
        return newOrder
    }

    public func totals() async throws -> OrderTotals {
        let revenue = storage.values.reduce(0) { $0 + $1.totalAmount }
        return OrderTotals(totalRevenue: revenue, totalOrders: storage.count)
    }

    public func statusCounts() async throws -> [OrderStatus: Int] {
        var counts: [OrderStatus: Int] = [:]
        for order in storage.values {
            counts[order.status, default: 0] += 1
        }
        return counts
    }
}

public final class RepositoriesBundle {
    public let dataContext: DataContext
    public let ordersRepo: OrdersRepoProtocol

    public init(dataContext: DataContext = DataContext()) {
        self.dataContext = dataContext
        self.ordersRepo = OrdersRepo(dataContext: dataContext)
    }
}