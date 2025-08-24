import Foundation

public final class FillEntityMapper {
    public static func toUIModels(_ domains: [MasterCategoryDomain]) -> [MasterCategoryUIModel] {
        return domains.map { toUIModel($0) }
    }

    public static func toUIModel(_ domain: MasterCategoryDomain) -> MasterCategoryUIModel {
        let productName = domain.productName ?? ""
        let brandName = domain.brandName ?? ""
        let vendorName = domain.vendorName ?? ""
        let thirdCategoryName = domain.thirdCategoryName ?? ""
        let secondCategoryName = domain.secondCategoryName ?? ""
        let mainCategoryName = domain.mainCategoryName ?? ""

        return MasterCategoryUIModel(
            productName: productName,
            brandName: brandName,
            vendorName: vendorName,
            thirdCategoryName: thirdCategoryName,
            secondCategoryName: secondCategoryName,
            mainCategoryName: mainCategoryName
        )
    }
}