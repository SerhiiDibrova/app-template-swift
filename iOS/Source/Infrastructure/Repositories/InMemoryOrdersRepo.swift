package com.example.orders

import Foundation

public struct OrderItem: Identifiable {
    public let id: String
    public let productName: String
    public let quantity: Int
    public let unitPrice: Double
}

public struct Order: Identifiable {
    public let id: String
    public var customerName: String
    public var date: Date
    public var amount: Double
    public var status: String
    public var items: [OrderItem]?
}

public protocol OrdersRepoProtocol {
    func fetchTotalOrdersForPeriod(startDate: Date, endDate: Date) -> Int
    func fetchTotalRevenueForPeriod(startDate: Date, endDate: Date) -> Double
    func fetchAllOrders() -> [Order]
    func create(order: Order) -> Order
    func update(order: Order) -> Order?
    func delete(orderId: String) -> Bool
}

public final class InMemoryOrdersRepo: OrdersRepoProtocol {
    private var orders: [Order] = []
    private let queue = DispatchQueue(label: "InMemoryOrdersRepo.queue", attributes: .concurrent)

    public init() {
        seedData()
    }

    private func seedData() {
        let calendar = Calendar.current
        let now = Date()

        func o(_ id: String, _ customer: String, _ daysAgo: Int, _ items: [OrderItem], _ status: String) -> Order {
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: now)!
            let amount = items.reduce(0.0) { acc, it in acc + Double(it.quantity) * it.unitPrice }
            return Order(id: id, customerName: customer, date: date, amount: amount, status: status, items: items)
        }

        let i1 = OrderItem(id: "IT-01", productName: "Widget A", quantity: 2, unitPrice: 30)
        let i2 = OrderItem(id: "IT-02", productName: "Widget B", quantity: 1, unitPrice: 60)
        let i3 = OrderItem(id: "IT-03", productName: "Gadget C", quantity: 3, unitPrice: 20)
        let i4 = OrderItem(id: "IT-04", productName: "Gadget D", quantity: 2, unitPrice: 25)

        let order1 = o("ORD-001", "Alice Smith", 1, [i1, i2], "Completed")
        let order2 = o("ORD-002", "Bob Johnson", 3, [i3], "Completed")
        let order3 = o("ORD-003", "Carol Williams", 5, [i4, i1], "Pending")
        let order4 = o("ORD-004", "David Brown", 10, [i2, i3], "Cancelled")
        let order5 = o("ORD-005", "Eve Davis", 2, [i1, i3, i4], "Completed")

        self.orders = [order1, order2, order3, order4, order5]
    }

    public func fetchTotalOrdersForPeriod(startDate: Date, endDate: Date) -> Int {
        return queue.sync {
            orders.filter { $0.date >= startDate && $0.date <= endDate }.count
        }
    }

    public func fetchTotalRevenueForPeriod(startDate: Date, endDate: Date) -> Double {
        return queue.sync {
            orders.filter { $0.date >= startDate && $0.date <= endDate }.reduce(0.0) { $0 + $1.amount }
        }
    }

    public func fetchAllOrders() -> [Order] {
        return queue.sync { orders }
    }

    public func create(order: Order) -> Order {
        var created = order
        queue.sync(flags: .barrier) {
            self.orders.append(order)
            created = order
        }
        return created
    }

    public func update(order: Order) -> Order? {
        var updatedOrder: Order?
        queue.sync(flags: .barrier) {
            if let index = self.orders.firstIndex(where: { $0.id == order.id }) {
                self.orders[index] = order
                updatedOrder = order
            }
        }
        return updatedOrder
    }

    public func delete(orderId: String) -> Bool {
        var removed = false
        queue.sync(flags: .barrier) {
            if let index = self.orders.firstIndex(where: { $0.id == orderId }) {
                self.orders.remove(at: index)
                removed = true
            }
        }
        return removed
    }
}