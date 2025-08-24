import Foundation

public struct Order: Codable, Equatable {
    public var id: Int
    public var customerFullName: String
    public var customerAddress: String
    public var customerPhone: String
    public var customerEmail: String
    public var orderQuantity: Int
    public var date: Date
    public var totalAmount: Double
    public var orderStatus: String
    public var paymentMethod: String
    public var barCodeId: Int
    public var productId: Int
    public var productName: String
    public var productPerUnitPrice: Double

    public init(id: Int,
                customerFullName: String,
                customerAddress: String,
                customerPhone: String,
                customerEmail: String,
                orderQuantity: Int,
                date: Date,
                totalAmount: Double,
                orderStatus: String,
                paymentMethod: String,
                barCodeId: Int,
                productId: Int,
                productName: String,
                productPerUnitPrice: Double) {
        self.id = id
        self.customerFullName = customerFullName
        self.customerAddress = customerAddress
        self.customerPhone = customerPhone
        self.customerEmail = customerEmail
        self.orderQuantity = orderQuantity
        self.date = date
        self.totalAmount = totalAmount
        self.orderStatus = orderStatus
        self.paymentMethod = paymentMethod
        self.barCodeId = barCodeId
        self.productId = productId
        self.productName = productName
        self.productPerUnitPrice = productPerUnitPrice
    }

    public static func empty() -> Order {
        return Order(id: 0,
                     customerFullName: "",
                     customerAddress: "",
                     customerPhone: "",
                     customerEmail: "",
                     orderQuantity: 0,
                     date: Date(),
                     totalAmount: 0.0,
                     orderStatus: "",
                     paymentMethod: "",
                     barCodeId: 0,
                     productId: 0,
                     productName: "",
                     productPerUnitPrice: 0.0)
    }

    public func clone() -> Order {
        return self
    }

    public func withUpdated(id: Int? = nil,
                            customerFullName: String? = nil,
                            customerAddress: String? = nil,
                            customerPhone: String? = nil,
                            customerEmail: String? = nil,
                            orderQuantity: Int? = nil,
                            date: Date? = nil,
                            totalAmount: Double? = nil,
                            orderStatus: String? = nil,
                            paymentMethod: String? = nil,
                            barCodeId: Int? = nil,
                            productId: Int? = nil,
                            productName: String? = nil,
                            productPerUnitPrice: Double? = nil) -> Order {
        return Order(id: id ?? self.id,
                     customerFullName: customerFullName ?? self.customerFullName,
                     customerAddress: customerAddress ?? self.customerAddress,
                     customerPhone: customerPhone ?? self.customerPhone,
                     customerEmail: customerEmail ?? self.customerEmail,
                     orderQuantity: orderQuantity ?? self.orderQuantity,
                     date: date ?? self.date,
                     totalAmount: totalAmount ?? self.totalAmount,
                     orderStatus: orderStatus ?? self.orderStatus,
                     paymentMethod: paymentMethod ?? self.paymentMethod,
                     barCodeId: barCodeId ?? self.barCodeId,
                     productId: productId ?? self.productId,
                     productName: productName ?? self.productName,
                     productPerUnitPrice: productPerUnitPrice ?? self.productPerUnitPrice)
    }
}