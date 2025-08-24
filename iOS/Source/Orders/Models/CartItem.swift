import Foundation

public protocol ProductProtocol {
    var productId: Int { get }
    var productIdTag: String { get }
    var productName: String { get }
    var brandName: String { get }
    var stock: Int { get }
    var unitPrice: Double { get }
    var discountRate: Double { get }
    var msrp: Double { get }
}

public struct CartItem: Identifiable {
    public var id: Int { productId }

    public let productId: Int
    public let productIdTag: String
    public let productName: String
    public let brandName: String
    public let stock: Int
    public let unitPrice: Double
    public let discountRate: Double
    public let msrp: Double
    public var quantity: Int

    public init(productId: Int,
                productIdTag: String,
                productName: String,
                brandName: String,
                stock: Int,
                unitPrice: Double,
                discountRate: Double,
                msrp: Double,
                quantity: Int = 1) {
        self.productId = productId
        self.productIdTag = productIdTag
        self.productName = productName
        self.brandName = brandName
        self.stock = stock
        self.unitPrice = unitPrice
        self.discountRate = discountRate
        self.msrp = msrp
        self.quantity = quantity
    }

    public init<T: ProductProtocol>(fromProduct product: T) {
        self.init(productId: product.productId,
                  productIdTag: product.productIdTag,
                  productName: product.productName,
                  brandName: product.brandName,
                  stock: product.stock,
                  unitPrice: product.unitPrice,
                  discountRate: product.discountRate,
                  msrp: product.msrp,
                  quantity: 1)
    }

    public mutating func updateQuantity(_ newQuantity: Int) {
        quantity = max(0, newQuantity)
    }
}