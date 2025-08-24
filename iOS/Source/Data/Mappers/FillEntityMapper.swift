import Foundation

public final class FillEntityMapper {
    public static func mapToUI(_ domain: ThirdCategoryDomain, masterCategories: [MasterCategoryDomain]) -> ThirdCategoryUIModel {
        let masterName: String? = {
            if let masterId = domain.masterCategoryId {
                return masterCategories.first { $0.id == masterId }?.name
            } else {
                return nil
            }
        }()
        return ThirdCategoryUIModel(
            id: domain.id,
            masterCategoryId: domain.masterCategoryId,
            masterCategoryName: masterName,
            name: domain.name,
            description: domain.description,
            createdDate: domain.createdDate
        )
    }

    public static func mapToUIList(_ domains: [ThirdCategoryDomain], masterCategories: [MasterCategoryDomain]) -> [ThirdCategoryUIModel] {
        return domains.map { mapToUI($0, masterCategories: masterCategories) }
    }

    public static func mapToDomain(_ ui: ThirdCategoryUIModel) -> ThirdCategoryDomain {
        return ThirdCategoryDomain(
            id: ui.id,
            masterCategoryId: ui.masterCategoryId,
            name: ui.name,
            description: ui.description,
            createdDate: ui.createdDate
        )
    }
}