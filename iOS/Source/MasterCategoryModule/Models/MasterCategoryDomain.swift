import Foundation

public struct MasterCategoryDomain: Codable {
    public let id: String?
    public let productName: String
    public let brandName: String
    public let vendorName: String
    public let thirdCategoryName: String
    public let secondCategoryName: String
    public let mainCategoryName: String

    public init(id: String? = nil,
                productName: String,
                brandName: String,
                vendorName: String,
                thirdCategoryName: String,
                secondCategoryName: String,
                mainCategoryName: String) {
        self.id = id
        self.productName = productName
        self.brandName = brandName
        self.vendorName = vendorName
        self.thirdCategoryName = thirdCategoryName
        self.secondCategoryName = secondCategoryName
        self.mainCategoryName = mainCategoryName
    }
}