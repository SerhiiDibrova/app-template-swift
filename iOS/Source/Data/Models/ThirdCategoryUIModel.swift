import Foundation

public struct MasterCategoryDomain {
    public let id: UUID
    public let name: String

    public init(id: UUID, name: String) {
        self.id = id
        self.name = name
    }
}

public struct ThirdCategoryDomain {
    public let id: UUID
    public let masterCategoryId: UUID
    public let name: String
    public let description: String?
    public let createdDate: Date?

    public init(id: UUID, masterCategoryId: UUID, name: String, description: String?, createdDate: Date?) {
        self.id = id
        self.masterCategoryId = masterCategoryId
        self.name = name
        self.description = description
        self.createdDate = createdDate
    }
}

public struct ThirdCategoryUIModel {
    public let id: UUID
    public let masterCategoryId: UUID
    public let masterCategoryName: String
    public let name: String
    public let description: String?
    public let createdDate: Date?

    public init(id: UUID, masterCategoryId: UUID, masterCategoryName: String, name: String, description: String?, createdDate: Date?) {
        self.id = id
        self.masterCategoryId = masterCategoryId
        self.masterCategoryName = masterCategoryName
        self.name = name
        self.description = description
        self.createdDate = createdDate
    }

    public static func from(domain: ThirdCategoryDomain, masterCategories: [MasterCategoryDomain]) -> ThirdCategoryUIModel {
        let masterName = masterCategories.first { $0.id == domain.masterCategoryId }?.name ?? ""
        return ThirdCategoryUIModel(
            id: domain.id,
            masterCategoryId: domain.masterCategoryId,
            masterCategoryName: masterName,
            name: domain.name,
            description: domain.description,
            createdDate: domain.createdDate
        )
    }
}

public struct FillEntityMapper {
    public static func map(domain: ThirdCategoryDomain, masterCategories: [MasterCategoryDomain]) -> ThirdCategoryUIModel {
        return ThirdCategoryUIModel.from(domain: domain, masterCategories: masterCategories)
    }

    public init() {}
}