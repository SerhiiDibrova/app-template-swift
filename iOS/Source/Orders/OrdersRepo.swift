package com.example.orders
import Foundation

public struct OrderHistory {
    public let id: String
    public let customerName: String
    public let orderDate: Date
    public let totalAmount: Double
    public let status: String

    public init(id: String, customerName: String, orderDate: Date, totalAmount: Double, status: String) {
        self.id = id
        self.customerName = customerName
        self.orderDate = orderDate
        self.totalAmount = totalAmount
        self.status = status
    }
}

public protocol OrdersRepoProtocol {
    func getAllOrderHistory(searchKey: String?) -> [OrderHistory]
}

public class OrdersRepo: OrdersRepoProtocol {
    private let dataset: [OrderHistory]

    public init() {
        self.dataset = OrdersRepo.makeSampleData()
    }

    public init(dataset: [OrderHistory]) {
        self.dataset = dataset
    }

    public func getAllOrderHistory(searchKey: String?) -> [OrderHistory] {
        guard let key = searchKey?.trimmingCharacters(in: .whitespacesAndNewlines), !key.isEmpty else {
            return dataset
        }
        let lower = key.lowercased()
        return dataset.filter { order in
            if order.id.lowercased().contains(lower) { return true }
            if order.customerName.lowercased().contains(lower) { return true }
            if order.status.lowercased().contains(lower) { return true }
            if OrdersRepo.dateString(from: order.orderDate).lowercased().contains(lower) { return true }
            if String(format: "%.2f", order.totalAmount).contains(lower) { return true }
            return false
        }
    }

    private static func dateString(from date: Date) -> String {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        return df.string(from: date)
    }

    private static func makeSampleData() -> [OrderHistory] {
        let d1 = makeDate(year: 2024, month: 5, day: 12)
        let d2 = makeDate(year: 2024, month: 6, day: 1)
        let d3 = makeDate(year: 2024, month: 7, day: 23)
        let d4 = makeDate(year: 2025, month: 1, day: 15)
        let d5 = makeDate(year: 2025, month: 2, day: 7)

        return [
            OrderHistory(id: "ORD001", customerName: "Alice Johnson", orderDate: d1, totalAmount: 250.00, status: "Delivered"),
            OrderHistory(id: "ORD002", customerName: "Bob Smith", orderDate: d2, totalAmount: 89.99, status: "Processing"),
            OrderHistory(id: "ORD003", customerName: "Charlie Green", orderDate: d3, totalAmount: 430.50, status: "Shipped"),
            OrderHistory(id: "ORD004", customerName: "Diana Prince", orderDate: d4, totalAmount: 299.99, status: "Cancelled"),
            OrderHistory(id: "ORD005", customerName: "Eve Adams", orderDate: d5, totalAmount: 120.00, status: "Delivered")
        ]
    }

    private static func makeDate(year: Int, month: Int, day: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        return Calendar.current.date(from: components)!
    }
}