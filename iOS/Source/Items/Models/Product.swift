// package
import Foundation

struct Product: Codable, Equatable, Identifiable {
    let productId: Int
    var productName: String
    var productIdTag: String
    var brandName: String
    var productUnitStock: Int
    var productPerUnitPrice: Double
    var productDiscountRate: Double
    var productMSRP: Double
    var secondCategoryName: String
    var thirdCategoryName: String
    var vendorName: String
    var imageURL: String?

    var id: Int { productId }

    enum CodingKeys: String, CodingKey {
        case productId
        case productName
        case productIdTag
        case brandName
        case productUnitStock
        case productPerUnitPrice
        case productDiscountRate
        case productMSRP
        case secondCategoryName
        case thirdCategoryName
        case vendorName
        case imageURL
    }

    var priceAfterDiscount: Double {
        return productPerUnitPrice * (1.0 - productDiscountRate)
    }

    func totalPrice(forQuantity quantity: Int) -> Double {
        return priceAfterDiscount * Double(quantity)
    }
}