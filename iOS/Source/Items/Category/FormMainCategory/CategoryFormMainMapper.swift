import Foundation

struct CategoryDomain {
    let id: String
    var name: String
    var description: String?
    var isActive: Bool
}

struct CategoryUIModel {
    let id: String
    var name: String
    var description: String?
    var isActive: Bool
}

struct CategoryInputModel {
    var id: String?
    var name: String
    var description: String?
    var isActive: Bool?
}

struct CategoryFormMainMapper {
    static func mapToUIModels(domains: [CategoryDomain]) -> [CategoryUIModel] {
        domains.map { mapToUIModel(domain: $0) }
    }

    static func mapToUIModel(domain: CategoryDomain) -> CategoryUIModel {
        CategoryUIModel(id: domain.id, name: domain.name, description: domain.description, isActive: domain.isActive)
    }

    static func mapToDomain(input: CategoryInputModel) -> CategoryDomain {
        let id = input.id ?? UUID().uuidString
        let name = input.name
        let description = input.description
        let isActive = input.isActive ?? true
        return CategoryDomain(id: id, name: name, description: description, isActive: isActive)
    }
}