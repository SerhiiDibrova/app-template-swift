import Foundation

public struct Product {
    public var id: String
    public var name: String
    public var price: Double
    public var categoryId: String?
    public init(id: String, name: String, price: Double, categoryId: String? = nil) {
        self.id = id
        self.name = name
        self.price = price
        self.categoryId = categoryId
    }
}

public struct ProductUI {
    public var id: String?
    public var name: String
    public var priceDisplay: String
    public var categoryName: String?
    public init(id: String? = nil, name: String, priceDisplay: String, categoryName: String? = nil) {
        self.id = id
        self.name = name
        self.priceDisplay = priceDisplay
        self.categoryName = categoryName
    }
}

public struct OrderLine {
    public var productId: String
    public var quantity: Int
    public var unitPrice: Double
    public var lineTotal: Double
    public init(productId: String, quantity: Int, unitPrice: Double) {
        self.productId = productId
        self.quantity = quantity
        self.unitPrice = unitPrice
        self.lineTotal = Double(quantity) * unitPrice
    }
}

public struct OrderLineUI {
    public var productName: String
    public var quantity: Int
    public var unitPriceDisplay: String
    public init(productName: String, quantity: Int, unitPriceDisplay: String) {
        self.productName = productName
        self.quantity = quantity
        self.unitPriceDisplay = unitPriceDisplay
    }
}

public struct Order {
    public var id: String
    public var customerId: String
    public var lines: [OrderLine]
    public var total: Double
    public var date: Date
    public init(id: String, customerId: String, lines: [OrderLine], total: Double, date: Date) {
        self.id = id
        self.customerId = customerId
        self.lines = lines
        self.total = total
        self.date = date
    }
}

public struct OrderUI {
    public var id: String?
    public var customerName: String
    public var lines: [OrderLineUI]
    public var totalDisplay: String
    public var dateDisplay: String
    public init(id: String? = nil, customerName: String, lines: [OrderLineUI], totalDisplay: String, dateDisplay: String) {
        self.id = id
        self.customerName = customerName
        self.lines = lines
        self.totalDisplay = totalDisplay
        self.dateDisplay = dateDisplay
    }
}

public struct MasterCategory {
    public var id: String
    public var name: String
    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct MasterCategoryUI {
    public var id: String
    public var name: String
    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct Expense {
    public var id: String
    public var amount: Double
    public var categoryId: String?
    public var date: Date
    public var note: String?
    public init(id: String, amount: Double, categoryId: String? = nil, date: Date, note: String? = nil) {
        self.id = id
        self.amount = amount
        self.categoryId = categoryId
        self.date = date
        self.note = note
    }
}

public struct ExpenseUI {
    public var id: String?
    public var amountDisplay: String
    public var categoryName: String?
    public var dateDisplay: String
    public var note: String?
    public init(id: String? = nil, amountDisplay: String, categoryName: String? = nil, dateDisplay: String, note: String? = nil) {
        self.id = id
        self.amountDisplay = amountDisplay
        self.categoryName = categoryName
        self.dateDisplay = dateDisplay
        self.note = note
    }
}

public struct User {
    public var id: String
    public var name: String
    public var email: String
    public init(id: String, name: String, email: String) {
        self.id = id
        self.name = name
        self.email = email
    }
}

public struct UserUI {
    public var id: String?
    public var displayName: String
    public var email: String
    public init(id: String? = nil, displayName: String, email: String) {
        self.id = id
        self.displayName = displayName
        self.email = email
    }
}

public struct KPIItem {
    public var title: String
    public var value: String
    public init(title: String, value: String) {
        self.title = title
        self.value = value
    }
}

public struct ChartPoint {
    public var label: String
    public var value: Double
    public init(label: String, value: Double) {
        self.label = label
        self.value = value
    }
}

public final class FillEntity {
    private init() {}

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .none
        return df
    }()

    private static let currencyFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.locale = Locale.current
        return nf
    }()

    private static func currencyString(from value: Double) -> String {
        if let s = currencyFormatter.string(from: NSNumber(value: value)) {
            return s
        }
        return String(format: "$%.2f", value)
    }

    private static func parseCurrencyString(_ string: String) -> Double {
        // First try locale-aware parsing
        if let number = currencyFormatter.number(from: string) {
            return number.doubleValue
        }
        // Fallback: naive parsing
        let cleaned = string.replacingOccurrences(of: "[^0-9.,-]", with: "", options: .regularExpression)
        let decimalSeparator = Locale.current.decimalSeparator ?? "."
        if decimalSeparator == "." {
            let withoutComma = cleaned.replacingOccurrences(of: ",", with: "")
            if let val = Double(withoutComma) {
                return val
            }
        } else {
            // decimal separator is ","
            let withDot = cleaned.replacingOccurrences(of: ".", with: "")
            let replaced = withDot.replacingOccurrences(of: ",", with: ".")
            if let val = Double(replaced) {
                return val
            }
        }
        return 0.0
    }

    private static func dateFromDisplay(_ display: String) -> Date? {
        return dateFormatter.date(from: display)
    }

    public static func mapUIToProduct(_ ui: ProductUI) -> Product {
        let price = parseCurrencyString(ui.priceDisplay)
        let id = ui.id ?? UUID().uuidString
        let categoryId = ui.categoryName?.lowercased()
        return Product(id: id, name: ui.name, price: price, categoryId: categoryId)
    }

    public static func mapProductToUI(_ product: Product) -> ProductUI {
        let priceDisplay = currencyString(from: product.price)
        let categoryName = product.categoryId?.capitalized
        return ProductUI(id: product.id, name: product.name, priceDisplay: priceDisplay, categoryName: categoryName)
    }

    public static func mapUIToOrder(_ ui: OrderUI) -> Order {
        let lines = ui.lines.map { olUI -> OrderLine in
            let unitPrice = parseCurrencyString(olUI.unitPriceDisplay)
            return OrderLine(productId: olUI.productName, quantity: olUI.quantity, unitPrice: unitPrice)
        }
        let total = lines.map { $0.lineTotal }.reduce(0, +)
        let date = dateFromDisplay(ui.dateDisplay) ?? Date()
        return Order(id: ui.id ?? UUID().uuidString, customerId: ui.customerName, lines: lines, total: total, date: date)
    }

    public static func mapOrderToUI(_ order: Order) -> OrderUI {
        let linesUI = order.lines.map { line -> OrderLineUI in
            return OrderLineUI(productName: line.productId, quantity: line.quantity, unitPriceDisplay: currencyString(from: line.unitPrice))
        }
        let dateDisplay = dateFormatter.string(from: order.date)
        let totalDisplay = currencyString(from: order.total)
        return OrderUI(id: order.id, customerName: order.customerId, lines: linesUI, totalDisplay: totalDisplay, dateDisplay: dateDisplay)
    }

    public static func mapUIToExpense(_ ui: ExpenseUI) -> Expense {
        let amount = parseCurrencyString(ui.amountDisplay)
        let date = dateFromDisplay(ui.dateDisplay) ?? Date()
        let categoryId = ui.categoryName?.lowercased()
        return Expense(id: ui.id ?? UUID().uuidString, amount: amount, categoryId: categoryId, date: date, note: ui.note)
    }

    public static func mapExpenseToUI(_ expense: Expense) -> ExpenseUI {
        let amountDisplay = currencyString(from: expense.amount)
        let categoryName = expense.categoryId?.capitalized
        let dateDisplay = dateFormatter.string(from: expense.date)
        return ExpenseUI(id: expense.id, amountDisplay: amountDisplay, categoryName: categoryName, dateDisplay: dateDisplay, note: expense.note)
    }

    public static func mapUIToUser(_ ui: UserUI) -> User {
        let id = ui.id ?? UUID().uuidString
        return User(id: id, name: ui.displayName, email: ui.email)
    }

    public static func mapUserToUI(_ user: User) -> UserUI {
        return UserUI(id: user.id, displayName: user.name, email: user.email)
    }

    public static func mapUIToMasterCategory(_ ui: MasterCategoryUI) -> MasterCategory {
        return MasterCategory(id: ui.id, name: ui.name)
    }

    public static func mapMasterCategoryToUI(_ category: MasterCategory) -> MasterCategoryUI {
        return MasterCategoryUI(id: category.id, name: category.name)
    }

    public static func kpisForOrders(_ orders: [Order]) -> [KPIItem] {
        let totalRevenue = orders.map { $0.total }.reduce(0, +)
        return [
            KPIItem(title: "Orders", value: "\(orders.count)"),
            KPIItem(title: "Revenue", value: currencyString(from: totalRevenue))
        ]
    }

    public static func chartDataForOrderTotals(_ orders: [Order]) -> [ChartPoint] {
        return orders.map { order in
            let label = dateFormatter.string(from: order.date)
            return ChartPoint(label: label, value: order.total)
        }
    }

    public static func dataSourceForProducts(_ products: [Product]) -> [ProductUI] {
        return products.map { mapProductToUI($0) }
    }

    public static func dataSourceForOrders(_ orders: [Order]) -> [OrderUI] {
        return orders.map { mapOrderToUI($0) }
    }

    public static func dataSourceForExpenses(_ expenses: [Expense]) -> [ExpenseUI] {
        return expenses.map { mapExpenseToUI($0) }
    }

    public static func dataSourceForUsers(_ users: [User]) -> [UserUI] {
        return users.map { mapUserToUI($0) }
    }

    public static func dataSourceForMasterCategories(_ categories: [MasterCategory]) -> [MasterCategoryUI] {
        return categories.map { mapMasterCategoryToUI($0) }
    }
}