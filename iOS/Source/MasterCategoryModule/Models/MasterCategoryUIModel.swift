import Foundation

public protocol MasterCategoryDomainProtocol {
    var productName: String { get }
    var brandName: String { get }
    var vendorName: String { get }
    var thirdCategoryName: String { get }
    var secondCategoryName: String { get }
    var mainCategoryName: String { get }
}

public struct MasterCategoryUIModel {
    public let productName: String
    public let brandName: String
    public let vendorName: String
    public let thirdCategoryName: String
    public let secondCategoryName: String
    public let mainCategoryName: String

    public init(productName: String,
                brandName: String,
                vendorName: String,
                thirdCategoryName: String,
                secondCategoryName: String,
                mainCategoryName: String) {
        self.productName = productName
        self.brandName = brandName
        self.vendorName = vendorName
        self.thirdCategoryName = thirdCategoryName
        self.secondCategoryName = secondCategoryName
        self.mainCategoryName = mainCategoryName
    }

    public init(domain: MasterCategoryDomainProtocol) {
        self.productName = domain.productName
        self.brandName = domain.brandName
        self.vendorName = domain.vendorName
        self.thirdCategoryName = domain.thirdCategoryName
        self.secondCategoryName = domain.secondCategoryName
        self.mainCategoryName = domain.mainCategoryName
    }
}