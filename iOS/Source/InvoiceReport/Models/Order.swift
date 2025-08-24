import Foundation

public struct Order: Codable, Equatable {
    public let orderId: String
    public let invoiceNumber: String
    public let invoiceDate: Date
    public let dueDate: Date?
    public let terms: String?
    public let items: [OrderItem]
    public let customer: Customer
    public let discountTotal: Decimal
    public let shipping: Decimal
    public let paymentStatus: String

    public init(
        orderId: String,
        invoiceNumber: String,
        invoiceDate: Date,
        dueDate: Date? = nil,
        terms: String? = nil,
        items: [OrderItem],
        customer: Customer,
        discountTotal: Decimal,
        shipping: Decimal,
        paymentStatus: String
    ) {
        self.orderId = orderId
        self.invoiceNumber = invoiceNumber
        self.invoiceDate = invoiceDate
        self.dueDate = dueDate
        self.terms = terms
        self.items = items
        self.customer = customer
        self.discountTotal = discountTotal
        self.shipping = shipping
        self.paymentStatus = paymentStatus
    }

    public var totalItemsAmount: Decimal {
        items.reduce(Decimal(0), { $0 + $1.total })
    }

    public var grandTotal: Decimal {
        totalItemsAmount - discountTotal + shipping
    }
}

public struct OrderItem: Codable, Equatable {
    public let itemId: String
    public let name: String
    public let quantity: Int
    public let unitPrice: Decimal

    public init(itemId: String, name: String, quantity: Int, unitPrice: Decimal) {
        self.itemId = itemId
        self.name = name
        self.quantity = quantity
        self.unitPrice = unitPrice
    }

    public var total: Decimal {
        unitPrice * Decimal(quantity)
    }
}

public struct Customer: Codable, Equatable {
    public let customerId: String
    public let name: String
    public let email: String?
    public let phone: String?
    public let address: String?

    public init(customerId: String, name: String, email: String? = nil, phone: String? = nil, address: String? = nil) {
        self.customerId = customerId
        self.name = name
        self.email = email
        self.phone = phone
        self.address = address
    }
}