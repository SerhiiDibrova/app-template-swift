import Foundation

public struct OrderItem: Codable, Equatable {
    public let sku: String
    public let description: String
    public let unitPrice: Decimal
    public let quantity: Int
    public let taxRate: Decimal

    public init(sku: String, description: String, unitPrice: Decimal, quantity: Int, taxRate: Decimal) {
        self.sku = sku
        self.description = description
        self.unitPrice = unitPrice
        self.quantity = quantity
        self.taxRate = taxRate
    }
}