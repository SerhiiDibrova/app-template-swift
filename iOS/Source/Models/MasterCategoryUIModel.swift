// package com.example.app
import Foundation

struct MasterCategoryUIModel: Codable, Equatable {
    var id: Int?
    var name: String
    var description: String
    var isActive: Bool

    init(id: Int? = nil, name: String, description: String, isActive: Bool) {
        self.id = id
        self.name = name
        self.description = description
        self.isActive = isActive
    }

    init(domain: MasterCategory) {
        self.init(id: domain.id, name: domain.name, description: domain.description, isActive: domain.isActive)
    }

    static func fromDomain(_ domain: MasterCategory) -> MasterCategoryUIModel {
        return MasterCategoryUIModel(id: domain.id, name: domain.name, description: domain.description, isActive: domain.isActive)
    }

    static func fromDomains(_ domains: [MasterCategory]) -> [MasterCategoryUIModel] {
        return domains.map { MasterCategoryUIModel.fromDomain($0) }
    }

    func toDomain() -> MasterCategory {
        return MasterCategory(
            id: self.id ?? 0,
            name: self.name,
            description: self.description,
            isActive: self.isActive
        )
    }
}