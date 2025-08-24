import Foundation

public struct FinalPojectProduct: Identifiable, Equatable, Hashable {
    public let productId: Int
    public let productName: String
    public let productIdTag: String
    public let brandName: String
    public let productUnitStock: Int
    public let productPerUnitPrice: Double
    public let productDiscountRate: Double
    public let productMSRP: Double
    public let vendorName: String
    public let secondCategoryName: String
    public let thirdCategoryName: String

    public var id: Int { productId }

    public init(productId: Int,
                productName: String,
                productIdTag: String,
                brandName: String,
                productUnitStock: Int,
                productPerUnitPrice: Double,
                productDiscountRate: Double,
                productMSRP: Double,
                vendorName: String,
                secondCategoryName: String,
                thirdCategoryName: String) {
        self.productId = productId
        self.productName = productName
        self.productIdTag = productIdTag
        self.brandName = brandName
        self.productUnitStock = productUnitStock
        self.productPerUnitPrice = productPerUnitPrice
        self.productDiscountRate = productDiscountRate
        self.productMSRP = productMSRP
        self.vendorName = vendorName
        self.secondCategoryName = secondCategoryName
        self.thirdCategoryName = thirdCategoryName
    }

    public init() {
        self.productId = 0
        self.productName = ""
        self.productIdTag = ""
        self.brandName = ""
        self.productUnitStock = 0
        self.productPerUnitPrice = 0.0
        self.productDiscountRate = 0.0
        self.productMSRP = 0.0
        self.vendorName = ""
        self.secondCategoryName = ""
        self.thirdCategoryName = ""
    }

    public var formattedPerUnitPrice: String {
        Self.currencyFormatter.string(from: NSNumber(value: productPerUnitPrice)) ?? String(format: "%.2f", productPerUnitPrice)
    }

    public var msrpDisplay: String {
        Self.currencyFormatter.string(from: NSNumber(value: productMSRP)) ?? String(format: "%.2f", productMSRP)
    }

    public var discountDisplay: String {
        String(format: "%.0f%%", productDiscountRate * 100)
    }

    public var stockDisplay: String {
        "\(productUnitStock) in stock"
    }

    private static let currencyFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.maximumFractionDigits = 2
        nf.locale = Locale.current
        return nf
    }()
}