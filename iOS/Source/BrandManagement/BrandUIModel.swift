import Foundation

struct BrandUIModel {
    var id: String?
    var code: String
    var name: String
    var description: String
    var isActive: Bool
    var createdAt: Date?
    var updatedAt: Date?

    init(id: String? = nil,
         code: String,
         name: String,
         description: String,
         isActive: Bool,
         createdAt: Date? = nil,
         updatedAt: Date? = nil) {
        self.id = id
        self.code = code
        self.name = name
        self.description = description
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(from entity: BrandEntity) {
        self.id = entity.id
        self.code = entity.code
        self.name = entity.name
        self.description = entity.description
        self.isActive = entity.isActive
        self.createdAt = entity.createdAt
        self.updatedAt = entity.updatedAt
    }

    func toEntity() -> BrandEntity {
        return BrandEntity(
            id: self.id,
            code: self.code,
            name: self.name,
            description: self.description,
            isActive: self.isActive,
            createdAt: self.createdAt,
            updatedAt: self.updatedAt
        )
    }
}