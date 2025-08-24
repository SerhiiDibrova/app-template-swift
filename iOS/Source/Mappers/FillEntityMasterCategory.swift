import Foundation

public struct FillEntityMasterCategory {
    public static func toDomain(_ uiModel: MasterCategoryUIModel) -> MasterCategory {
        let id = uiModel.id ?? 0
        let name = uiModel.name ?? ""
        let description = uiModel.description ?? ""
        let isActive = uiModel.isActive ?? true
        return MasterCategory(id: id, name: name, description: description, isActive: isActive)
    }

    public static func toUI(_ domain: MasterCategory) -> MasterCategoryUIModel {
        return MasterCategoryUIModel(id: domain.id,
                                     name: domain.name,
                                     description: domain.description,
                                     isActive: domain.isActive)
    }
}