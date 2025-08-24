package ios

import Foundation

public struct BrandEntity {
    public var brandCode: String
    public var brandName: String
    public var description: String?
    public var isActive: Bool
    public var createdAt: Date?
    public var updatedAt: Date?

    public init(brandCode: String, brandName: String, description: String? = nil, isActive: Bool, createdAt: Date? = nil, updatedAt: Date? = nil) {
        self.brandCode = brandCode
        self.brandName = brandName
        self.description = description
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public struct BrandUIModel {
    public var brandCode: String
    public var brandName: String
    public var description: String?
    public var isActive: Bool
    public var createdAt: String?
    public var updatedAt: String?

    public init(brandCode: String, brandName: String, description: String? = nil, isActive: Bool, createdAt: String? = nil, updatedAt: String? = nil) {
        self.brandCode = brandCode
        self.brandName = brandName
        self.description = description
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public struct BrandMapper {
    private static let displayDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    public static func mapBrandToUIModel(_ brand: BrandEntity) -> BrandUIModel {
        let createdAtString = brand.createdAt != nil ? displayDateFormatter.string(from: brand.createdAt!) : nil
        let updatedAtString = brand.updatedAt != nil ? displayDateFormatter.string(from: brand.updatedAt!) : nil
        return BrandUIModel(
            brandCode: brand.brandCode,
            brandName: brand.brandName,
            description: brand.description,
            isActive: brand.isActive,
            createdAt: createdAtString,
            updatedAt: updatedAtString
        )
    }

    public static func mapUIModelToBrand(_ uiModel: BrandUIModel) -> BrandEntity {
        let createdAt = parseDateFromDisplayString(uiModel.createdAt)
        let updatedAt = parseDateFromDisplayString(uiModel.updatedAt)
        return BrandEntity(
            brandCode: uiModel.brandCode,
            brandName: uiModel.brandName,
            description: uiModel.description,
            isActive: uiModel.isActive,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    public static func mapBrandsToUIModels(_ brands: [BrandEntity]) -> [BrandUIModel] {
        return brands.map { mapBrandToUIModel($0) }
    }

    private static func parseDateFromDisplayString(_ string: String?) -> Date? {
        guard let s = string else { return nil }
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.date(from: s)
    }
}