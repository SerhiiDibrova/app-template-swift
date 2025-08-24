import Foundation

enum OrderStatus: String, Codable {
    case pending
    case confirmed
    case shipped
    case delivered
    case canceled
}

struct OrderLine: Codable {
    let id: String
    let productId: String
    let quantity: Int
    let unitPrice: Double
}

struct Order: Codable, Identifiable {
    let id: String
    let customerId: String
    let date: Date
    var status: OrderStatus
    var lines: [OrderLine]
    var notes: String?
    
    var total: Double {
        lines.reduce(0.0) { acc, line in
            acc + (Double(line.quantity) * line.unitPrice)
        }
    }
}

extension Notification.Name {
    static let ordersRepoUpdated = Notification.Name("OrdersRepoUpdatedNotification")
}

class OrdersRepoImpl {
    static let shared = OrdersRepoImpl()
    
    private var orders: [Order] = []
    private let queue = DispatchQueue(label: "com.example.OrdersRepoImpl.queue", attributes: .concurrent)
    
    // Allow tests to opt-out of notifications
    public var notifyUpdates: Bool = true
    
    private init() {
        // Seed data with fixed IDs for determinism
        let lineA = OrderLine(id: "LINEA1", productId: "P100", quantity: 2, unitPrice: 19.99)
        let lineB = OrderLine(id: "LINEA2", productId: "P200", quantity: 1, unitPrice: 49.99)
        let order1 = Order(id: "ORD0001", customerId: "CUST1", date: Date().addingTimeInterval(-86400 * 2), status: .delivered, lines: [lineA, lineB], notes: "Fast delivery")
        
        let lineC = OrderLine(id: "LINEC1", productId: "P300", quantity: 3, unitPrice: 9.5)
        let order2 = Order(id: "ORD0002", customerId: "CUST2", date: Date().addingTimeInterval(-86400), status: .shipped, lines: [lineC], notes: nil)
        
        self.orders = [order1, order2]
        // next IDs start after seeded data
        OrdersRepoImpl.nextOrderNumber = 3
    }
    
    private static var nextOrderNumber = 3
    private static func generateOrderId() -> String {
        let id = String(format: "ORD%04d", nextOrderNumber)
        nextOrderNumber += 1
        return id
    }
    
    private func notifyChange() {
        if notifyUpdates {
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: .ordersRepoUpdated, object: self)
            }
        }
    }
    
    // Create
    func createOrder(customerId: String, lines: [OrderLine], status: OrderStatus = .pending, date: Date = Date(), notes: String? = nil) -> Order {
        let order = Order(id: OrdersRepoImpl.generateOrderId(), customerId: customerId, date: date, status: status, lines: lines, notes: notes)
        queue.async(flags: .barrier) {
            self.orders.append(order)
            self.notifyChange()
        }
        return order
    }
    
    // Read
    func getOrder(byId id: String) -> Order? {
        return queue.sync {
            self.orders.first { $0.id == id }
        }
    }
    
    func getAllOrders() -> [Order] {
        return queue.sync {
            self.orders.sorted { (a, b) -> Bool in
                if a.date != b.date {
                    return a.date < b.date
                }
                return a.id < b.id
            }
        }
    }
    
    // Update
    func updateOrder(_ order: Order) -> Bool {
        var updated = false
        let group = DispatchGroup()
        group.enter()
        queue.async(flags: .barrier) {
            if let index = self.orders.firstIndex(where: { $0.id == order.id }) {
                self.orders[index] = order
                updated = true
            }
            group.leave()
        }
        group.wait()
        if updated {
            notifyChange()
        }
        return updated
    }
    
    // Delete
    func deleteOrder(byId id: String) -> Bool {
        var removed = false
        let group = DispatchGroup()
        group.enter()
        queue.async(flags: .barrier) {
            if let index = self.orders.firstIndex(where: { $0.id == id }) {
                self.orders.remove(at: index)
                removed = true
            }
            group.leave()
        }
        group.wait()
        if removed {
            notifyChange()
        }
        return removed
    }
    
    // Query by range and optional filters
    func queryOrders(from startDate: Date, to endDate: Date, status: OrderStatus? = nil, customerId: String? = nil) -> [Order] {
        return queue.sync {
            self.orders.filter { order in
                order.date >= startDate &&
                order.date <= endDate &&
                (status == nil || order.status == status!) &&
                (customerId == nil || order.customerId == customerId!)
            }.sorted { $0.date < $1.date }
        }
    }
    
    // Aggregates
    func totalSales(from startDate: Date, to endDate: Date) -> Double {
        let ordersInRange = queryOrders(from: startDate, to: endDate, status: nil, customerId: nil)
        return ordersInRange.reduce(0.0) { acc, order in
            acc + order.total
        }
    }
    
    func revenue(from startDate: Date, to endDate: Date, status: OrderStatus? = nil, customerId: String? = nil) -> Double {
        let ordersInRange = queryOrders(from: startDate, to: endDate, status: status, customerId: customerId)
        return ordersInRange.reduce(0.0) { acc, order in
            acc + order.total
        }
    }
}