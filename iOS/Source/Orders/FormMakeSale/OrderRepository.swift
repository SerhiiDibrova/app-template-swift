package com.example.orders.formmakesale

import Foundation

public struct Order {
    public let id: String
    public let customerName: String
    public let date: Date
    public let lines: [OrderLine]
    
    public init(id: String, customerName: String, date: Date, lines: [OrderLine]) {
        self.id = id
        self.customerName = customerName
        self.date = date
        self.lines = lines
    }
}

public struct OrderLine {
    public let itemId: String
    public let quantity: Int
    public let price: Double
    
    public init(itemId: String, quantity: Int, price: Double) {
        self.itemId = itemId
        self.quantity = quantity
        self.price = price
    }
}

protocol OrdersRepository {
    func saveOrders(_ orders: [Order], completion: @escaping (Bool, Error?) -> Void)
    func getNextOrderBarCode() -> Int
}

enum OrderRepositoryError: Error {
    case validationFailed(String)
    case storageFailed(Error)
}

private struct OrderPayload: Codable {
    let id: String
    let customerName: String
    let dateISO: String
    let lines: [LinePayload]
}

private struct LinePayload: Codable {
    let itemId: String
    let quantity: Int
    let price: Double
}

final class OrderRepositoryImpl: OrdersRepository {
    private let storageKey = "StoredOrders"
    private let lastBarCodeKey = "LastOrderBarCode"
    private var barCode: Int
    private let queue = DispatchQueue(label: "com.example.orders.formmakesale.orderrepository.queue")
    
    init() {
        if let last = UserDefaults.standard.value(forKey: lastBarCodeKey) as? Int {
            barCode = last
        } else {
            barCode = 1000
            UserDefaults.standard.set(barCode, forKey: lastBarCodeKey)
        }
    }
    
    func getNextOrderBarCode() -> Int {
        var next = 0
        queue.sync {
            next = self.barCode
            self.barCode += 1
            UserDefaults.standard.set(self.barCode, forKey: self.lastBarCodeKey)
        }
        return next
    }
    
    func saveOrders(_ orders: [Order], completion: @escaping (Bool, Error?) -> Void) {
        queue.async {
            do {
                try self.validate(orders)
                let payloads = orders.map { self.mapToPayload($0) }
                var existing = try self.loadStoredPayloads()
                existing.append(contentsOf: payloads)
                let encoder = JSONEncoder()
                let data = try encoder.encode(existing)
                UserDefaults.standard.set(data, forKey: self.storageKey)
                DispatchQueue.main.async {
                    completion(true, nil)
                }
            } catch {
                Logger.log("OrderRepositoryImpl: Error saving orders: \(error)")
                DispatchQueue.main.async {
                    if let repoError = error as? OrderRepositoryError {
                        completion(false, repoError)
                    } else {
                        completion(false, error)
                    }
                }
            }
        }
    }
    
    private func validate(_ orders: [Order]) throws {
        for order in orders {
            if order.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                throw OrderRepositoryError.validationFailed("Order id is empty.")
            }
            if order.customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                throw OrderRepositoryError.validationFailed("Customer name is empty.")
            }
            if order.lines.isEmpty {
                throw OrderRepositoryError.validationFailed("Order has no lines.")
            }
            for line in order.lines {
                if line.itemId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    throw OrderRepositoryError.validationFailed("Line itemId is empty.")
                }
                if line.quantity <= 0 {
                    throw OrderRepositoryError.validationFailed("Line quantity must be greater than zero.")
                }
            }
        }
    }
    
    private func mapToPayload(_ order: Order) -> OrderPayload {
        let dateISO = isoString(from: order.date)
        let linesPayload = order.lines.map { LinePayload(itemId: $0.itemId, quantity: $0.quantity, price: $0.price) }
        return OrderPayload(id: order.id, customerName: order.customerName, dateISO: dateISO, lines: linesPayload)
    }
    
    private func isoString(from date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.string(from: date)
    }
    
    private func loadStoredPayloads() throws -> [OrderPayload] {
        if let data = UserDefaults.standard.data(forKey: storageKey) {
            let decoder = JSONDecoder()
            do {
                return try decoder.decode([OrderPayload].self, from: data)
            } catch {
                Logger.log("OrderRepositoryImpl: Failed to decode stored orders: \(error)")
                throw OrderRepositoryError.storageFailed(error)
            }
        }
        return []
    }
}

private final class Logger {
    static func log(_ message: String) {
        #if DEBUG
        print(message)
        #endif
    }
}